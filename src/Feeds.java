package rd;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.StringReader;
import java.io.Writer;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONArray;
import org.json.JSONObject;

public final class Feeds {
    static final String SOURCE_URL = "https://iptv-org.github.io/iptv/countries/do.m3u";
    static final String CACHE_FILE = "rd_feeds.m3u";
    static final String SIG_FILE = "rd_catalog.sig";
    static final String LIVE_CACHE_FILE = "xuper-get_live_streams.json";
    static final long SUCCESS_TTL_MS = 12L * 60L * 60L * 1000L;
    static final long[] BACKOFF_MS = { 2L * 60L * 1000L, 5L * 60L * 1000L, 15L * 60L * 1000L };
    static final int MAX_BYTES = 0x7d000;
    static final int MAX_LIVE_CACHE_BYTES = 32 * 1024 * 1024;

    static final Map<String, String> urls = new ConcurrentHashMap<>();
    static final Map<String, String> seeds = new LinkedHashMap<>();
    static final List<String> rows = new ArrayList<>();

    static long next;
    static long lastNetworkSuccess;
    static boolean refreshing;
    static int failures;
    static File cacheDir;
    static boolean cacheLoaded;

    static {
        String[][] items = Data.list();
        if (items != null) {
            for (String[] row : items) {
                if (row == null || row.length < 5) continue;
                String id = row[0];
                urls.put(id, row[2]);
                seeds.put(row[3], id);
                try {
                    String json = new JSONObject()
                        .put("stream_id", id)
                        .put("name", "RD: FF " + row[1])
                        .put("category_id", "79147")
                        .put("stream_icon", row[4])
                        .put("container_extension", "m3u8")
                        .put("xuper_id", "ffrd" + id)
                        .toString();
                    rows.add(json);
                } catch (Exception ignored) {
                }
            }
        }
    }

    public Feeds() {}

    public static void init(final File dir) {
        if (dir == null) return;
        boolean load = false;
        synchronized (Feeds.class) {
            if (cacheDir == null) cacheDir = dir;
            if (!cacheLoaded) {
                cacheLoaded = true;
                load = true;
            }
        }
        if (load) {
            new Thread(new Runnable() {
                @Override
                public void run() {
                    loadCache(dir);
                }
            }, "FF-RD-Cache").start();
        }
    }

    public static void mergeKind(String kind, JSONArray arr) {
        if ("live".equals(kind)) merge(arr);
    }

    static boolean isRdEntry(JSONObject obj) {
        if (obj == null) return false;
        String sid = obj.optString("stream_id");
        if (sid != null && sid.startsWith("87871")) return true;
        String xid = obj.optString("xuper_id");
        return xid != null && xid.startsWith("ffrd87871");
    }

    static void mergeRowsOnly(JSONArray arr) {
        if (arr == null) return;
        for (int i = arr.length() - 1; i >= 0; i--) {
            if (isRdEntry(arr.optJSONObject(i))) {
                arr.remove(i);
            }
        }
        HashSet<String> existing = new HashSet<>();
        for (int i = 0; i < arr.length(); i++) {
            JSONObject obj = arr.optJSONObject(i);
            if (obj != null) existing.add(obj.optString("stream_id"));
        }
        for (String row : rows) {
            try {
                JSONObject obj = new JSONObject(row);
                if (existing.add(obj.optString("stream_id"))) arr.put(obj);
            } catch (Exception ignored) {
            }
        }
    }

    public static void merge(JSONArray arr) {
        if (arr == null) return;
        mergeRowsOnly(arr);
        refresh();
    }

    static String catalogSignature() {
        long h = 0xcbf29ce484222325L;
        for (String row : rows) {
            for (int i = 0; i < row.length(); i++) {
                h ^= row.charAt(i);
                h *= 0x100000001b3L;
            }
        }
        return rows.size() + ":" + Long.toHexString(h);
    }

    public static synchronized boolean syncCatalogFiles(File cacheDir, File filesDir) {
        if (cacheDir == null || filesDir == null) return false;
        String sig = catalogSignature();
        File sigFile = new File(cacheDir, SIG_FILE);
        if (sig.equals(readSmallText(sigFile))) return false;

        List<File> targets = new ArrayList<>();
        File rootLive = new File(new File(filesDir, "catalog"), LIVE_CACHE_FILE);
        if (rootLive.isFile()) targets.add(rootLive);
        File[] children = filesDir.listFiles();
        if (children != null) {
            for (File child : children) {
                if (child != null && child.isDirectory()) {
                    File subLive = new File(new File(child, "catalog"), LIVE_CACHE_FILE);
                    if (subLive.isFile()) targets.add(subLive);
                }
            }
        }
        boolean patchedAny = false;
        for (File target : targets) {
            if (patchLiveCacheFile(target)) patchedAny = true;
        }
        writeAtomicText(sigFile, sig);
        return patchedAny;
    }

    static boolean patchLiveCacheFile(File target) {
        long len = target.length();
        if (len <= 0 || len > MAX_LIVE_CACHE_BYTES) return false;
        try {
            StringBuilder sb = new StringBuilder((int) len);
            try (BufferedReader r = new BufferedReader(new InputStreamReader(new FileInputStream(target), "UTF-8"))) {
                char[] buf = new char[8192];
                int n;
                while ((n = r.read(buf)) > 0) sb.append(buf, 0, n);
            }
            JSONArray arr = new JSONArray(sb.toString());
            mergeRowsOnly(arr);
            return writeAtomicText(target, arr.toString());
        } catch (Exception ignored) {
            return false;
        }
    }

    static String readSmallText(File file) {
        if (!file.isFile() || file.length() <= 0 || file.length() > 256) return "";
        try (BufferedReader r = new BufferedReader(new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            String line = r.readLine();
            return line == null ? "" : line.trim();
        } catch (Exception ignored) {
            return "";
        }
    }

    static boolean writeAtomicText(File target, String text) {
        File parent = target.getParentFile();
        if (parent != null && !parent.exists()) parent.mkdirs();
        File tmp = new File(parent, target.getName() + ".tmp");
        try {
            try (Writer w = new OutputStreamWriter(new FileOutputStream(tmp), "UTF-8")) {
                w.write(text);
            }
            if (!tmp.renameTo(target)) {
                if (target.exists()) target.delete();
                if (!tmp.renameTo(target)) {
                    tmp.delete();
                    return false;
                }
            }
            return true;
        } catch (Exception ignored) {
            tmp.delete();
            return false;
        }
    }

    public static String url(String kind, String streamId) {
        if (!"live".equals(kind) || streamId == null || !streamId.startsWith("87871")) return null;
        refresh();
        return urls.get(streamId);
    }

    static synchronized void refresh() {
        long now = System.currentTimeMillis();
        if (refreshing || now < next) return;
        refreshing = true;
        new Thread(new Runnable() {
            @Override
            public void run() {
                boolean ok = false;
                try {
                    ok = fetchAndUpdate();
                } catch (Exception ignored) {
                } finally {
                    finishRefresh(ok, System.currentTimeMillis());
                }
            }
        }, "FF-RD").start();
    }

    static synchronized void finishRefresh(boolean ok, long now) {
        refreshing = false;
        if (ok) {
            failures = 0;
            lastNetworkSuccess = now;
            next = now + SUCCESS_TTL_MS;
        } else {
            long delay = BACKOFF_MS[Math.min(failures, BACKOFF_MS.length - 1)];
            failures++;
            next = now + delay;
        }
    }

    static boolean fetchAndUpdate() {
        HttpURLConnection conn = null;
        try {
            conn = (HttpURLConnection) new URL(SOURCE_URL).openConnection();
            conn.setConnectTimeout(6000);
            conn.setReadTimeout(8000);
            conn.setInstanceFollowRedirects(false);
            if (conn.getResponseCode() != 200) return false;
            String body;
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream(), "UTF-8"))) {
                body = readLimited(reader);
            }
            if (body.isEmpty() || !body.contains("#EXTINF:")) return false;
            update(new BufferedReader(new StringReader(body)));
            File dir;
            synchronized (Feeds.class) {
                dir = cacheDir;
            }
            if (dir != null) saveCache(dir, body);
            return true;
        } catch (Exception ignored) {
            return false;
        } finally {
            if (conn != null) conn.disconnect();
        }
    }

    static String readLimited(BufferedReader reader) throws Exception {
        StringBuilder sb = new StringBuilder();
        String line;
        int total = 0;
        while ((line = reader.readLine()) != null) {
            int add = line.length() + 1;
            if (total + add >= MAX_BYTES) break;
            sb.append(line).append('\n');
            total += add;
        }
        return sb.toString();
    }

    static void loadCache(File dir) {
        File file = new File(dir, CACHE_FILE);
        if (!file.isFile()) return;
        long len = file.length();
        if (len <= 0 || len >= MAX_BYTES) return;
        long modified = file.lastModified();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            update(reader);
            long now = System.currentTimeMillis();
            synchronized (Feeds.class) {
                if (lastNetworkSuccess == 0 && modified > 0 && now >= modified && now - modified < SUCCESS_TTL_MS) {
                    long candidate = modified + SUCCESS_TTL_MS;
                    if (candidate > next) next = candidate;
                }
            }
        } catch (Exception ignored) {
        }
    }

    static void saveCache(File dir, String body) {
        File tmp = new File(dir, CACHE_FILE + ".tmp");
        File target = new File(dir, CACHE_FILE);
        try {
            if (!dir.exists()) dir.mkdirs();
            try (Writer w = new OutputStreamWriter(new FileOutputStream(tmp), "UTF-8")) {
                w.write(body);
            }
            if (!tmp.renameTo(target)) {
                if (target.exists()) target.delete();
                if (!tmp.renameTo(target)) tmp.delete();
            }
        } catch (Exception ignored) {
            tmp.delete();
        }
    }

    static void update(BufferedReader reader) throws Exception {
        String currentId = null;
        int total = 0;
        String line;
        while ((line = reader.readLine()) != null) {
            total += line.length() + 1;
            if (total >= MAX_BYTES) break;
            if (line.startsWith("#EXTINF:")) {
                int idx = line.indexOf("tvg-id=\"");
                int start = idx + 8;
                int end = idx >= 0 ? line.indexOf('"', start) : -1;
                if (idx >= 0 && end > start && !line.contains("http-") && !line.contains("Geo-blocked")) {
                    currentId = seeds.get(line.substring(start, end));
                } else {
                    currentId = null;
                }
            } else if (currentId != null) {
                if (line.startsWith("https://") && line.endsWith(".m3u8") && line.length() < 512) {
                    try {
                        String existing = urls.get(currentId);
                        if (existing != null) {
                            URI seedUri = new URI(existing);
                            URI nextUri = new URI(line);
                            String seedAuth = seedUri.getRawAuthority();
                            String nextAuth = nextUri.getRawAuthority();
                            if (seedAuth != null && seedAuth.equals(nextAuth)
                                && nextUri.getUserInfo() == null
                                && nextUri.getQuery() == null
                                && nextUri.getFragment() == null) {
                                urls.put(currentId, line);
                            }
                        }
                    } catch (Exception ignored) {
                    }
                }
                currentId = null;
            }
        }
    }
}
