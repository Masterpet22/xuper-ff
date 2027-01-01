package com.xupertv.plus.tv;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.SystemClock;
import android.util.LruCache;
import android.view.View;
import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLConnection;
import java.net.UnknownHostException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Cargador resiliente de miniaturas y portadas para XUPER FF.
 *
 * Características:
 * - Normalización de URLs (espacios, esquemas relativos //host y rutas relativas TMDB).
 * - Descarga HTTP/HTTPS con seguimiento manual de hasta 4 redirecciones (incluyendo http <-> https),
 *   cabeceras compatibles (User-Agent + Accept), timeouts acotados (6s / 8s) y límite estricto de 5 MB.
 * - Recuperación automática de espejos /public/images/: cuando un host CDN rotado falla por DNS
 *   (UnknownHostException) o conexión, reintenta la misma ruta /public/images/... contra el host
 *   activo aprendido dinámicamente de las descargas exitosas del catálogo (sin dominios fijos).
 * - Decodificación segura con inSampleSize adaptado a Cinema.light y RGB_565 (JPEG) / ARGB_8888 (PNG/WebP).
 * - Caché en disco acotada en cacheDir/posters/<sha256>.img (máx. 24 MB / 300 archivos, poda LRU).
 * - Pool daemon de 4 hilos con cola acotada (24 pendientes) y backoff progresivo por URL.
 * - Placeholder visual limpio (sin asignaciones en onDraw) con iniciales del título.
 */
public final class PosterLoader {
    static final String TMDB_BASE = "https://image.tmdb.org/t/p/w500";
    static final String TMDB_HOST = "https://image.tmdb.org";
    static final String DISK_DIR_NAME = "posters";
    static final String PUBLIC_IMAGES_PREFIX = "/public/images/";
    static final String ORIGIN_CACHE_FILE = "_origins.txt";
    static final String USER_AGENT =
        "Mozilla/5.0 (Linux; Android 11; AFTSSS) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36";
    static final String ACCEPT_HEADER = "image/webp,image/*,*/*;q=0.8";

    static final int MAX_REDIRECTS = 4;
    static final int CONNECT_TIMEOUT_MS = 6000;
    static final int READ_TIMEOUT_MS = 8000;
    static final int MAX_IMAGE_BYTES = 5 * 1024 * 1024;
    static final long MAX_DISK_BYTES = 24L * 1024L * 1024L;
    static final int MAX_DISK_FILES = 300;
    static final int POOL_THREADS = 4;
    static final int MAX_PENDING = 24;
    static final int PRUNE_EVERY_WRITES = 16;
    static final long STALE_TMP_MS = 60_000L;
    static final int MAX_FAILURE_ENTRIES = 512;
    static final int MAX_INITIALS_CACHE = 512;
    static final int MAX_LIVE_ORIGINS = 4;
    static final long DEAD_ORIGIN_TTL_MS = 30L * 60_000L;

    static final long[] TRANSIENT_BACKOFF_MS = {8_000L, 25_000L, 90_000L};
    static final long PERMANENT_BACKOFF_MS = 180_000L;

    static final int STATUS_OK = 0;
    static final int STATUS_TRANSIENT = 1;
    static final int STATUS_NOT_FOUND = 2;
    static final int STATUS_INVALID = 3;
    static final int STATUS_HOST_DEAD = 4;

    private static final int[] BG_PALETTE = {
        0xFF1F2633,
        0xFF2B2028,
        0xFF1D2B2A,
        0xFF282334,
        0xFF2C251E,
        0xFF242428
    };
    private static final int BADGE_BG = 0x33FFFFFF;
    private static final int ACCENT_BAR = 0xCCE50914;
    private static final int INITIALS_COLOR = 0xFFEAEAEA;
    private static final char[] HEX = "0123456789abcdef".toCharArray();

    private static final Set<String> IN_FLIGHT = Collections.newSetFromMap(new ConcurrentHashMap<String, Boolean>());
    private static final ConcurrentHashMap<String, FailState> FAILURES = new ConcurrentHashMap<>();
    private static final ConcurrentHashMap<String, String> INITIALS_CACHE = new ConcurrentHashMap<>();
    private static final CopyOnWriteArrayList<String> LIVE_ORIGINS = new CopyOnWriteArrayList<>();
    private static final ConcurrentHashMap<String, Long> DEAD_ORIGINS = new ConcurrentHashMap<>();
    private static final AtomicBoolean ORIGINS_LOADED = new AtomicBoolean();
    private static final AtomicInteger WRITES_SINCE_PRUNE = new AtomicInteger();
    private static final AtomicBoolean PRUNING = new AtomicBoolean();
    private static final Object DISK_PRUNE_LOCK = new Object();
    private static final Object ORIGIN_LOCK = new Object();

    private static final ThreadPoolExecutor POOL = createDownloadPool();
    private static final ExecutorService PRUNE_POOL = Executors.newSingleThreadExecutor(new DaemonFactory("FF-Poster-Prune"));

    private PosterLoader() {}

    static final class FailState {
        final int attempts;
        final long retryAt;
        final boolean permanent;

        FailState(int attempts, long retryAt, boolean permanent) {
            this.attempts = attempts;
            this.retryAt = retryAt;
            this.permanent = permanent;
        }
    }

    static final class FetchResult {
        final int status;
        final byte[] bytes;

        FetchResult(int status, byte[] bytes) {
            this.status = status;
            this.bytes = bytes;
        }
    }

    private static final class DaemonFactory implements ThreadFactory {
        private final String prefix;
        private final AtomicInteger seq = new AtomicInteger(1);

        DaemonFactory(String prefix) {
            this.prefix = prefix;
        }

        @Override
        public Thread newThread(Runnable r) {
            Thread t = new Thread(r, prefix + seq.getAndIncrement());
            t.setDaemon(true);
            try {
                t.setPriority(Math.max(Thread.MIN_PRIORITY, Thread.NORM_PRIORITY - 1));
            } catch (Throwable ignored) {
            }
            return t;
        }
    }

    private static ThreadPoolExecutor createDownloadPool() {
        ThreadPoolExecutor exec = new ThreadPoolExecutor(
            POOL_THREADS,
            POOL_THREADS,
            30L,
            TimeUnit.SECONDS,
            new LinkedBlockingQueue<Runnable>(MAX_PENDING),
            new DaemonFactory("FF-Poster-")
        );
        exec.allowCoreThreadTimeOut(true);
        return exec;
    }

    /**
     * Normaliza URLs de portadas sin asignar nuevos Strings en la ruta rápida
     * (cuando ya viene limpia con http:// o https://).
     */
    public static String normalizeUrl(String raw) {
        if (raw == null) return null;
        int len = raw.length();
        if (len == 0) return null;

        // Ruta rápida sin asignaciones para URLs ya limpias (llamado desde onDraw).
        if (isCleanHttpUrl(raw, len)) {
            return raw;
        }

        String s = raw.trim();
        if (s.isEmpty()) return null;

        if (s.indexOf('\r') >= 0 || s.indexOf('\n') >= 0 || s.indexOf('\t') >= 0) {
            StringBuilder clean = new StringBuilder(s.length());
            for (int i = 0; i < s.length(); i++) {
                char c = s.charAt(i);
                if (c != '\r' && c != '\n' && c != '\t') clean.append(c);
            }
            s = clean.toString().trim();
            if (s.isEmpty()) return null;
        }

        if (s.startsWith("//")) {
            s = "https:" + s;
        } else if (s.startsWith("/")) {
            if (s.length() <= 1) return null;
            if (s.startsWith("/t/p/")) {
                s = TMDB_HOST + s;
            } else {
                s = TMDB_BASE + s;
            }
        } else if (s.regionMatches(true, 0, "https://", 0, 8)) {
            if (!s.startsWith("https://")) {
                s = "https://" + s.substring(8);
            }
        } else if (s.regionMatches(true, 0, "http://", 0, 7)) {
            if (!s.startsWith("http://")) {
                s = "http://" + s.substring(7);
            }
        } else {
            return null;
        }

        if (s.indexOf(' ') >= 0) {
            s = s.replace(" ", "%20");
        }

        int hostStart = s.indexOf("://") + 3;
        if (hostStart < 7 || hostStart >= s.length()) return null;
        char firstHost = s.charAt(hostStart);
        if (firstHost == '/' || firstHost == '?' || firstHost == '#' || firstHost == ':' || firstHost <= ' ') {
            return null;
        }
        return s;
    }

    private static boolean isCleanHttpUrl(String s, int len) {
        int hostStart;
        if (len > 8 && s.startsWith("https://")) {
            hostStart = 8;
        } else if (len > 7 && s.startsWith("http://")) {
            hostStart = 7;
        } else {
            return false;
        }
        char firstHost = s.charAt(hostStart);
        if (firstHost == '/' || firstHost == '?' || firstHost == '#' || firstHost == ':' || firstHost <= ' ') {
            return false;
        }
        for (int i = hostStart; i < len; i++) {
            if (s.charAt(i) <= ' ') return false;
        }
        return true;
    }

    static String extractPublicImagesPath(String normalizedUrl) {
        if (normalizedUrl == null) return null;
        int schemeEnd = normalizedUrl.indexOf("://");
        if (schemeEnd < 0) return null;
        int pathStart = normalizedUrl.indexOf('/', schemeEnd + 3);
        if (pathStart < 0) return null;
        if (!normalizedUrl.regionMatches(pathStart, PUBLIC_IMAGES_PREFIX, 0, PUBLIC_IMAGES_PREFIX.length())) {
            return null;
        }
        if (pathStart + PUBLIC_IMAGES_PREFIX.length() >= normalizedUrl.length()) {
            return null;
        }
        return normalizedUrl.substring(pathStart);
    }

    static String extractOrigin(String normalizedUrl) {
        if (normalizedUrl == null) return null;
        int schemeEnd = normalizedUrl.indexOf("://");
        if (schemeEnd < 0) return null;
        int pathStart = normalizedUrl.indexOf('/', schemeEnd + 3);
        return pathStart < 0 ? normalizedUrl : normalizedUrl.substring(0, pathStart);
    }

    static boolean isDeadOrigin(String origin, long now) {
        if (origin == null) return false;
        Long until = DEAD_ORIGINS.get(origin);
        if (until == null) return false;
        if (now >= until.longValue()) {
            DEAD_ORIGINS.remove(origin, until);
            return false;
        }
        return true;
    }

    static void markDeadOrigin(String origin, long now) {
        if (origin == null) return;
        DEAD_ORIGINS.put(origin, Long.valueOf(now + DEAD_ORIGIN_TTL_MS));
        synchronized (ORIGIN_LOCK) {
            LIVE_ORIGINS.remove(origin);
        }
    }

    static void recordLiveOrigin(File cacheDir, String url, boolean persist, Cinema notifyOnNew) {
        if (extractPublicImagesPath(url) == null) return;
        String origin = extractOrigin(url);
        if (origin == null) return;
        DEAD_ORIGINS.remove(origin);
        boolean added = false;
        boolean changed = false;
        synchronized (ORIGIN_LOCK) {
            int idx = LIVE_ORIGINS.indexOf(origin);
            if (idx < 0) {
                LIVE_ORIGINS.add(0, origin);
                while (LIVE_ORIGINS.size() > MAX_LIVE_ORIGINS) {
                    LIVE_ORIGINS.remove(LIVE_ORIGINS.size() - 1);
                }
                added = true;
                changed = true;
            } else if (idx > 0) {
                LIVE_ORIGINS.remove(idx);
                LIVE_ORIGINS.add(0, origin);
                changed = true;
            }
        }
        if (changed && persist) {
            saveLiveOrigins(cacheDir);
        }
        if (added) {
            if (clearDeadOriginFailures() && notifyOnNew != null) {
                notifyView(notifyOnNew);
            }
        }
    }

    private static boolean clearDeadOriginFailures() {
        boolean cleared = false;
        Iterator<Map.Entry<String, FailState>> it = FAILURES.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, FailState> e = it.next();
            String u = e.getKey();
            if (extractPublicImagesPath(u) == null) continue;
            String orig = extractOrigin(u);
            if (orig != null && DEAD_ORIGINS.containsKey(orig)) {
                it.remove();
                cleared = true;
            }
        }
        return cleared;
    }

    private static void ensureOriginsLoaded(File cacheDir) {
        if (cacheDir == null || !ORIGINS_LOADED.compareAndSet(false, true)) return;
        File dir = posterDir(cacheDir);
        if (dir == null || !dir.isDirectory()) return;
        File f = new File(dir, ORIGIN_CACHE_FILE);
        if (!f.isFile() || f.length() <= 0 || f.length() > 4096) return;
        BufferedReader br = null;
        try {
            br = new BufferedReader(new InputStreamReader(new FileInputStream(f), StandardCharsets.UTF_8));
            List<String> loaded = new ArrayList<>(MAX_LIVE_ORIGINS);
            String line;
            while ((line = br.readLine()) != null && loaded.size() < MAX_LIVE_ORIGINS) {
                String norm = normalizeUrl(line);
                if (norm != null) {
                    String orig = extractOrigin(norm);
                    if (orig != null && !loaded.contains(orig) && !DEAD_ORIGINS.containsKey(orig)) {
                        loaded.add(orig);
                    }
                }
            }
            if (!loaded.isEmpty()) {
                synchronized (ORIGIN_LOCK) {
                    for (int i = loaded.size() - 1; i >= 0; i--) {
                        String orig = loaded.get(i);
                        if (!LIVE_ORIGINS.contains(orig)) {
                            LIVE_ORIGINS.add(0, orig);
                        }
                    }
                    while (LIVE_ORIGINS.size() > MAX_LIVE_ORIGINS) {
                        LIVE_ORIGINS.remove(LIVE_ORIGINS.size() - 1);
                    }
                }
            }
        } catch (Throwable ignored) {
        } finally {
            if (br != null) {
                try { br.close(); } catch (Throwable ignored) {}
            }
        }
    }

    private static void saveLiveOrigins(File cacheDir) {
        if (cacheDir == null) return;
        File dir = posterDir(cacheDir);
        if (dir == null) return;
        if (!dir.isDirectory() && !dir.mkdirs() && !dir.isDirectory()) return;
        File target = new File(dir, ORIGIN_CACHE_FILE);
        File tmp = new File(dir, ORIGIN_CACHE_FILE + "." + Thread.currentThread().getId() + ".tmp");
        OutputStreamWriter w = null;
        try {
            w = new OutputStreamWriter(new FileOutputStream(tmp), StandardCharsets.UTF_8);
            for (String origin : LIVE_ORIGINS) {
                w.write(origin);
                w.write('\n');
            }
            w.flush();
            w.close();
            w = null;
            if (!tmp.renameTo(target)) {
                if (target.exists() && target.delete()) {
                    tmp.renameTo(target);
                }
            }
        } catch (Throwable ignored) {
        } finally {
            if (w != null) {
                try { w.close(); } catch (Throwable ignored) {}
            }
            if (tmp.exists()) {
                try { tmp.delete(); } catch (Throwable ignored) {}
            }
        }
    }

    static List<String> getLiveOriginsForTests() {
        return new ArrayList<>(LIVE_ORIGINS);
    }

    @SuppressWarnings("unchecked")
    static Bitmap getCached(Cinema view, String url) {
        LruCache cache = view.cache;
        Object cached = cache == null ? null : cache.get(url);
        return cached instanceof Bitmap ? (Bitmap) cached : null;
    }

    /**
     * Punto de entrada principal desde Cinema.art(String).
     * 1. Hit inmediato en Cinema.cache (O(1) en hilo UI).
     * 2. Miss: despacha al pool daemon (disco primero, luego red con respaldo de espejos).
     */
    public static Bitmap get(final Cinema view, String rawUrl) {
        return get(view, rawUrl, false);
    }

    static void requestTitleLogo(Cinema view, String url) {
        get(view, url, true);
    }

    private static Bitmap get(final Cinema view, String rawUrl, final boolean titleLogo) {
        if (view == null) return null;
        final String url = normalizeUrl(rawUrl);
        if (url == null) return null;

        Bitmap cached = getCached(view, url);
        if (cached != null && !cached.isRecycled()) return cached;

        if (IN_FLIGHT.contains(url)) {
            return null;
        }

        long now = SystemClock.uptimeMillis();
        FailState fail = FAILURES.get(url);
        if (fail != null && now < fail.retryAt) {
            return null;
        }

        if (IN_FLIGHT.size() >= POOL_THREADS + MAX_PENDING) {
            return null;
        }

        if (!IN_FLIGHT.add(url)) {
            return null;
        }

        Context ctx = view.getContext();
        final File cacheDir = ctx != null ? ctx.getCacheDir() : null;
        final boolean light = view.light;

        try {
            POOL.execute(new Runnable() {
                @Override
                public void run() {
                    loadInBackground(view, cacheDir, url, light, titleLogo);
                }
            });
        } catch (RejectedExecutionException ex) {
            IN_FLIGHT.remove(url);
        } catch (Throwable ex) {
            IN_FLIGHT.remove(url);
        }
        return null;
    }

    static void loadInBackground(Cinema view, File cacheDir, String url, boolean light) {
        loadInBackground(view, cacheDir, url, light, false);
    }

    private static void loadInBackground(Cinema view, File cacheDir, String url, boolean light, boolean titleLogo) {
        try {
            ensureOriginsLoaded(cacheDir);
            long now = SystemClock.uptimeMillis();

            // 1. Intentar lectura desde caché en disco (recarga instantánea tras MemoryGuard).
            byte[] diskBytes = readDisk(cacheDir, url);
            if (diskBytes != null) {
                Bitmap bmp = decodeBytes(diskBytes, light);
                if (bmp != null) {
                    putCache(view, url, bmp, titleLogo);
                    FAILURES.remove(url);
                    String diskOrigin = extractOrigin(url);
                    if (extractPublicImagesPath(url) != null && !isDeadOrigin(diskOrigin, now) && LIVE_ORIGINS.isEmpty()) {
                        recordLiveOrigin(cacheDir, url, false, view);
                    }
                    return;
                }
                deleteDiskFile(cacheDir, url);
            }

            // 2. Descarga HTTP/HTTPS con recuperación automática de espejos /public/images/.
            FetchResult res = fetchWithMirrorFallback(view, cacheDir, url, now);
            now = SystemClock.uptimeMillis();
            if (res.status == STATUS_OK && res.bytes != null) {
                Bitmap bmp = decodeBytes(res.bytes, light);
                if (bmp != null) {
                    putCache(view, url, bmp, titleLogo);
                    FAILURES.remove(url);
                    writeDisk(cacheDir, url, res.bytes);
                } else {
                    recordFailure(url, true, now);
                }
            } else if (res.status == STATUS_NOT_FOUND || res.status == STATUS_INVALID) {
                recordFailure(url, true, now);
            } else {
                recordFailure(url, false, now);
            }
        } catch (Throwable ignored) {
            recordFailure(url, false, SystemClock.uptimeMillis());
        } finally {
            IN_FLIGHT.remove(url);
            notifyView(view);
        }
    }

    static FetchResult fetchWithMirrorFallback(Cinema view, File cacheDir, String url, long now) {
        String pubPath = extractPublicImagesPath(url);
        String origOrigin = pubPath != null ? extractOrigin(url) : null;
        FetchResult res = null;

        boolean skipOriginal = origOrigin != null && isDeadOrigin(origOrigin, now) && !LIVE_ORIGINS.isEmpty();
        if (!skipOriginal) {
            res = fetchNetwork(url);
            if (res.status == STATUS_OK) {
                if (pubPath != null) {
                    recordLiveOrigin(cacheDir, url, true, view);
                }
                return res;
            }
            if (res.status == STATUS_HOST_DEAD && origOrigin != null) {
                markDeadOrigin(origOrigin, SystemClock.uptimeMillis());
            }
        }

        if (pubPath != null && (res == null || res.status == STATUS_HOST_DEAD || res.status == STATUS_TRANSIENT)) {
            int tried = 0;
            for (String mirrorOrigin : LIVE_ORIGINS) {
                if (tried >= 2) break;
                if (mirrorOrigin == null || mirrorOrigin.equals(origOrigin)) continue;
                if (isDeadOrigin(mirrorOrigin, SystemClock.uptimeMillis())) continue;
                tried++;
                String altUrl = mirrorOrigin + pubPath;
                FetchResult alt = fetchNetwork(altUrl);
                if (alt.status == STATUS_OK && alt.bytes != null) {
                    recordLiveOrigin(cacheDir, altUrl, true, view);
                    return alt;
                }
                if (alt.status == STATUS_HOST_DEAD) {
                    markDeadOrigin(mirrorOrigin, SystemClock.uptimeMillis());
                } else if (alt.status == STATUS_NOT_FOUND || alt.status == STATUS_INVALID) {
                    return alt;
                }
            }
        }

        return res != null ? res : new FetchResult(STATUS_HOST_DEAD, null);
    }

    private static void putCache(Cinema view, String url, Bitmap bmp, boolean titleLogo) {
        if (titleLogo) MemoryGuard.cacheTitleLogo(view, url, bmp);
        else cacheBitmap(view, url, bmp);
    }

    @SuppressWarnings("unchecked")
    static void cacheBitmap(Cinema view, String url, Bitmap bmp) {
        if (view == null || bmp == null) return;
        LruCache cache = view.cache;
        if (cache == null) return;
        try {
            cache.put(url, bmp);
        } catch (Throwable ignored) {
        }
    }

    private static void notifyView(final Cinema view) {
        if (view == null) return;
        try {
            ((View) view).post(new Runnable() {
                @Override
                public void run() {
                    if (!view.paused) {
                        ((View) view).postInvalidateOnAnimation();
                    }
                }
            });
        } catch (Throwable ignored) {
        }
    }

    static FetchResult fetchNetwork(String normalizedUrl) {
        try {
            URL current = new URL(normalizedUrl);
            for (int hop = 0; hop <= MAX_REDIRECTS; hop++) {
                HttpURLConnection conn = null;
                InputStream in = null;
                try {
                    URLConnection rawConn = current.openConnection();
                    if (!(rawConn instanceof HttpURLConnection)) {
                        return new FetchResult(STATUS_INVALID, null);
                    }
                    conn = (HttpURLConnection) rawConn;
                    conn.setInstanceFollowRedirects(false);
                    conn.setConnectTimeout(CONNECT_TIMEOUT_MS);
                    conn.setReadTimeout(READ_TIMEOUT_MS);
                    conn.setRequestMethod("GET");
                    conn.setRequestProperty("User-Agent", USER_AGENT);
                    conn.setRequestProperty("Accept", ACCEPT_HEADER);

                    int code = conn.getResponseCode();
                    if (isRedirect(code)) {
                        if (hop >= MAX_REDIRECTS) {
                            return new FetchResult(STATUS_TRANSIENT, null);
                        }
                        String loc = conn.getHeaderField("Location");
                        if (loc == null || loc.trim().isEmpty()) {
                            return new FetchResult(STATUS_TRANSIENT, null);
                        }
                        loc = loc.trim();
                        if (loc.indexOf(' ') >= 0) {
                            loc = loc.replace(" ", "%20");
                        }
                        URL next = new URL(current, loc);
                        String proto = next.getProtocol();
                        if (!"http".equalsIgnoreCase(proto) && !"https".equalsIgnoreCase(proto)) {
                            return new FetchResult(STATUS_INVALID, null);
                        }
                        current = next;
                        continue;
                    }

                    if (code == 404 || code == 410) {
                        return new FetchResult(STATUS_NOT_FOUND, null);
                    }
                    if (code != HttpURLConnection.HTTP_OK) {
                        return new FetchResult(STATUS_TRANSIENT, null);
                    }

                    long contentLength = conn.getContentLengthLong();
                    if (contentLength > MAX_IMAGE_BYTES) {
                        return new FetchResult(STATUS_INVALID, null);
                    }

                    in = conn.getInputStream();
                    int initCap = contentLength > 0 && contentLength <= 65536 ? (int) contentLength : 16384;
                    ByteArrayOutputStream out = new ByteArrayOutputStream(initCap);
                    byte[] buf = new byte[16384];
                    int total = 0;
                    int n;
                    while ((n = in.read(buf)) > 0) {
                        total += n;
                        if (total > MAX_IMAGE_BYTES) {
                            return new FetchResult(STATUS_INVALID, null);
                        }
                        out.write(buf, 0, n);
                    }
                    if (total <= 0) {
                        return new FetchResult(STATUS_INVALID, null);
                    }
                    return new FetchResult(STATUS_OK, out.toByteArray());
                } finally {
                    if (in != null) {
                        try { in.close(); } catch (Throwable ignored) {}
                    }
                    if (conn != null) {
                        try { conn.disconnect(); } catch (Throwable ignored) {}
                    }
                }
            }
            return new FetchResult(STATUS_TRANSIENT, null);
        } catch (UnknownHostException ex) {
            return new FetchResult(STATUS_HOST_DEAD, null);
        } catch (Throwable ex) {
            return new FetchResult(STATUS_TRANSIENT, null);
        }
    }

    private static boolean isRedirect(int code) {
        return code == 301 || code == 302 || code == 303 || code == 307 || code == 308;
    }

    static Bitmap decodeBytes(byte[] data, boolean light) {
        if (data == null || data.length == 0 || data.length > MAX_IMAGE_BYTES) {
            return null;
        }
        try {
            BitmapFactory.Options opts = new BitmapFactory.Options();
            opts.inJustDecodeBounds = true;
            BitmapFactory.decodeByteArray(data, 0, data.length, opts);
            if (opts.outWidth <= 0 || opts.outHeight <= 0) {
                return null;
            }
            opts.inSampleSize = computeSampleSize(opts.outWidth, opts.outHeight, light);
            opts.inJustDecodeBounds = false;
            opts.inPreferredConfig = preferredConfig(data, opts.outMimeType);
            return BitmapFactory.decodeByteArray(data, 0, data.length, opts);
        } catch (OutOfMemoryError oom) {
            return null;
        } catch (Throwable ignored) {
            return null;
        }
    }

    static int computeSampleSize(int outWidth, int outHeight, boolean light) {
        int maxDim;
        if (light) {
            maxDim = outWidth > outHeight ? 840 : 432;
        } else {
            maxDim = outWidth > outHeight ? 1390 : 850;
        }
        int largest = Math.max(outWidth, outHeight);
        int sample = 1;
        while (largest / sample > maxDim) {
            sample *= 2;
        }
        return sample;
    }

    static Bitmap.Config preferredConfig(byte[] data, String mime) {
        if (isOpaqueJpeg(data, mime)) {
            return Bitmap.Config.RGB_565;
        }
        return Bitmap.Config.ARGB_8888;
    }

    static boolean isOpaqueJpeg(byte[] data, String mime) {
        if (mime != null) {
            String m = mime.toLowerCase(Locale.ROOT);
            if (m.contains("png") || m.contains("webp") || m.contains("gif")) {
                return false;
            }
            if (m.contains("jpeg") || m.contains("jpg")) {
                return true;
            }
        }
        return data != null && data.length >= 3
            && (data[0] & 0xFF) == 0xFF
            && (data[1] & 0xFF) == 0xD8
            && (data[2] & 0xFF) == 0xFF;
    }

    static FailState recordFailure(String normalizedUrl, boolean permanent, long now) {
        if (normalizedUrl == null) return null;
        if (FAILURES.size() >= MAX_FAILURE_ENTRIES) {
            evictExpiredFailures(now);
        }
        FailState prev = FAILURES.get(normalizedUrl);
        int attempts = prev == null ? 1 : prev.attempts + 1;
        long delay;
        if (permanent) {
            delay = PERMANENT_BACKOFF_MS;
        } else {
            int idx = Math.min(attempts - 1, TRANSIENT_BACKOFF_MS.length - 1);
            delay = TRANSIENT_BACKOFF_MS[idx];
        }
        FailState next = new FailState(attempts, now + delay, permanent);
        FAILURES.put(normalizedUrl, next);
        return next;
    }

    private static void evictExpiredFailures(long now) {
        Iterator<Map.Entry<String, FailState>> it = FAILURES.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, FailState> e = it.next();
            FailState st = e.getValue();
            if (st == null || now >= st.retryAt) {
                it.remove();
            }
        }
        if (FAILURES.size() >= MAX_FAILURE_ENTRIES) {
            FAILURES.clear();
        }
    }

    static FailState getFailureState(String rawUrl) {
        String url = normalizeUrl(rawUrl);
        return url == null ? null : FAILURES.get(url);
    }

    /**
     * Indica si la portada está vacía/inválida o se encuentra en fallo activo.
     */
    public static boolean isUnavailable(String rawUrl) {
        String url = normalizeUrl(rawUrl);
        if (url == null) return true;
        FailState st = FAILURES.get(url);
        if (st == null) return false;
        return SystemClock.uptimeMillis() < st.retryAt;
    }

    /**
     * Indica si Cinema.tile debe dibujar el placeholder limpio con iniciales.
     */
    public static boolean shouldDrawPlaceholder(Cinema view, TvItem item) {
        if (item == null) return false;
        String url = normalizeUrl(item.getPoster());
        if (url == null) return true;
        if (view != null && view.cache != null && view.cache.get(url) != null) {
            return false;
        }
        return isUnavailable(url);
    }

    /**
     * Dibuja un placeholder limpio con fondo sutil e iniciales del título.
     * Cero asignaciones en estado estable de onDraw: usa solo v.box y v.text.
     */
    public static void drawPlaceholder(Cinema v, TvItem item, float x, float y, float w, float h) {
        if (v == null || w <= 0f || h <= 0f) return;
        String name = item != null ? item.getName() : null;
        int colorIdx = name != null && !name.isEmpty() ? (name.hashCode() & 0x7FFFFFFF) % BG_PALETTE.length : 0;
        v.box(x, y, w, h, BG_PALETTE[colorIdx], 5.0f);

        float badge = Math.min(w * 0.42f, h * 0.34f);
        if (badge < 28.0f) badge = 28.0f;
        if (badge > 72.0f) badge = 72.0f;
        float bx = x + (w - badge) * 0.5f;
        float by = y + (h * 0.42f) - badge * 0.5f;
        v.box(bx, by, badge, badge, BADGE_BG, 10.0f);
        v.box(bx + badge * 0.22f, by + badge - 4.0f, badge * 0.56f, 2.5f, ACCENT_BAR, 1.5f);

        String init = initials(name);
        float textSize = Math.max(16.0f, badge * 0.44f);
        float approxW = textSize * (init.length() <= 1 ? 0.62f : 1.24f);
        float tx = bx + Math.max(4.0f, (badge - approxW) * 0.5f);
        float ty = by + badge * 0.5f + textSize * 0.34f;
        v.text(init, tx, ty, textSize, INITIALS_COLOR, Math.max(12.0f, badge - 6.0f), true);
    }

    static String initials(String title) {
        if (title == null || title.isEmpty()) return "TV";
        String cached = INITIALS_CACHE.get(title);
        if (cached != null) return cached;
        String computed = computeInitials(title);
        if (INITIALS_CACHE.size() >= MAX_INITIALS_CACHE) {
            INITIALS_CACHE.clear();
        }
        INITIALS_CACHE.put(title, computed);
        return computed;
    }

    private static String computeInitials(String title) {
        char first = 0;
        char second = 0;
        char firstWordSecondChar = 0;
        boolean inWord = false;
        int words = 0;
        int len = title.length();
        for (int i = 0; i < len; i++) {
            char c = title.charAt(i);
            if (Character.isLetterOrDigit(c)) {
                char up = Character.toUpperCase(c);
                if (!inWord) {
                    inWord = true;
                    words++;
                    if (words == 1) {
                        first = up;
                    } else if (words == 2) {
                        second = up;
                        break;
                    }
                } else if (words == 1 && firstWordSecondChar == 0) {
                    firstWordSecondChar = up;
                }
            } else {
                inWord = false;
            }
        }
        if (first == 0) return "TV";
        if (second != 0) return new String(new char[]{first, second});
        if (firstWordSecondChar != 0) return new String(new char[]{first, firstWordSecondChar});
        return String.valueOf(first);
    }

    static File posterDir(File cacheDir) {
        if (cacheDir == null) return null;
        return new File(cacheDir, DISK_DIR_NAME);
    }

    static File diskFile(File cacheDir, String normalizedUrl) {
        File dir = posterDir(cacheDir);
        if (dir == null || normalizedUrl == null) return null;
        return new File(dir, sha256Hex(normalizedUrl) + ".img");
    }

    static byte[] readDisk(File cacheDir, String normalizedUrl) {
        File f = diskFile(cacheDir, normalizedUrl);
        if (f == null || !f.isFile()) return null;
        long len = f.length();
        if (len <= 0 || len > MAX_IMAGE_BYTES) {
            try { f.delete(); } catch (Throwable ignored) {}
            return null;
        }
        FileInputStream in = null;
        try {
            in = new FileInputStream(f);
            byte[] buf = new byte[(int) len];
            int off = 0;
            while (off < buf.length) {
                int n = in.read(buf, off, buf.length - off);
                if (n <= 0) break;
                off += n;
            }
            if (off != buf.length) return null;
            try { f.setLastModified(System.currentTimeMillis()); } catch (Throwable ignored) {}
            return buf;
        } catch (Throwable ignored) {
            return null;
        } finally {
            if (in != null) {
                try { in.close(); } catch (Throwable ignored) {}
            }
        }
    }

    static boolean writeDisk(File cacheDir, String normalizedUrl, byte[] data) {
        if (cacheDir == null || normalizedUrl == null || data == null || data.length == 0 || data.length > MAX_IMAGE_BYTES) {
            return false;
        }
        File dir = posterDir(cacheDir);
        if (dir == null) return false;
        if (!dir.isDirectory() && !dir.mkdirs() && !dir.isDirectory()) {
            return false;
        }
        String hash = sha256Hex(normalizedUrl);
        File target = new File(dir, hash + ".img");
        File tmp = new File(dir, hash + "." + Thread.currentThread().getId() + ".tmp");
        FileOutputStream out = null;
        try {
            out = new FileOutputStream(tmp);
            out.write(data);
            out.flush();
            out.close();
            out = null;

            boolean ok = tmp.renameTo(target);
            if (!ok) {
                if (target.exists() && target.delete()) {
                    ok = tmp.renameTo(target);
                }
            }
            if (ok && WRITES_SINCE_PRUNE.incrementAndGet() >= PRUNE_EVERY_WRITES) {
                WRITES_SINCE_PRUNE.set(0);
                pruneDiskCacheAsync(cacheDir);
            }
            return ok;
        } catch (Throwable ignored) {
            return false;
        } finally {
            if (out != null) {
                try { out.close(); } catch (Throwable ignored) {}
            }
            if (tmp.exists()) {
                try { tmp.delete(); } catch (Throwable ignored) {}
            }
        }
    }

    private static void deleteDiskFile(File cacheDir, String normalizedUrl) {
        File f = diskFile(cacheDir, normalizedUrl);
        if (f != null && f.exists()) {
            try { f.delete(); } catch (Throwable ignored) {}
        }
    }

    /**
     * Dispara la poda LRU de caché en disco en segundo plano sin bloquear el hilo llamador.
     */
    public static void pruneDiskCacheAsync(final File cacheDir) {
        if (cacheDir == null) return;
        if (!PRUNING.compareAndSet(false, true)) return;
        try {
            PRUNE_POOL.execute(new Runnable() {
                @Override
                public void run() {
                    try {
                        pruneDiskCache(cacheDir, MAX_DISK_FILES, MAX_DISK_BYTES);
                    } finally {
                        PRUNING.set(false);
                    }
                }
            });
        } catch (Throwable ignored) {
            PRUNING.set(false);
        }
    }

    static int pruneDiskCache(File cacheDir) {
        return pruneDiskCache(cacheDir, MAX_DISK_FILES, MAX_DISK_BYTES);
    }

    static int pruneDiskCache(File cacheDir, int maxFiles, long maxBytes) {
        File dir = posterDir(cacheDir);
        if (dir == null || !dir.isDirectory()) return 0;
        synchronized (DISK_PRUNE_LOCK) {
            File[] files = dir.listFiles();
            if (files == null || files.length == 0) return 0;
            long now = System.currentTimeMillis();
            ArrayList<File> imgs = new ArrayList<>(files.length);
            long totalBytes = 0L;
            for (File f : files) {
                if (f == null || !f.isFile()) continue;
                String name = f.getName();
                if (name.endsWith(".tmp")) {
                    if (now - f.lastModified() >= STALE_TMP_MS) {
                        try { f.delete(); } catch (Throwable ignored) {}
                    }
                    continue;
                }
                if (name.endsWith(".img")) {
                    imgs.add(f);
                    totalBytes += f.length();
                }
            }
            if (imgs.size() <= maxFiles && totalBytes <= maxBytes) {
                return 0;
            }
            Collections.sort(imgs, new Comparator<File>() {
                @Override
                public int compare(File a, File b) {
                    int cmp = Long.compare(a.lastModified(), b.lastModified());
                    return cmp != 0 ? cmp : a.getName().compareTo(b.getName());
                }
            });
            int deleted = 0;
            int remaining = imgs.size();
            for (int i = 0; i < imgs.size() && (remaining > maxFiles || totalBytes > maxBytes); i++) {
                File victim = imgs.get(i);
                long sz = victim.length();
                if (victim.delete()) {
                    deleted++;
                    remaining--;
                    totalBytes = Math.max(0L, totalBytes - sz);
                }
            }
            return deleted;
        }
    }

    static String sha256Hex(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(input.getBytes(StandardCharsets.UTF_8));
            char[] out = new char[digest.length * 2];
            for (int i = 0; i < digest.length; i++) {
                int v = digest[i] & 0xFF;
                out[i * 2] = HEX[v >>> 4];
                out[i * 2 + 1] = HEX[v & 0x0F];
            }
            return new String(out);
        } catch (Throwable ex) {
            return Integer.toHexString(input.hashCode());
        }
    }

    static void resetForTests() {
        IN_FLIGHT.clear();
        FAILURES.clear();
        INITIALS_CACHE.clear();
        LIVE_ORIGINS.clear();
        DEAD_ORIGINS.clear();
        ORIGINS_LOADED.set(false);
        WRITES_SINCE_PRUNE.set(0);
        PRUNING.set(false);
    }
}
