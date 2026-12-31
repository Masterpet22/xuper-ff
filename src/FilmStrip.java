package com.xupertv.plus.tv;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import com.arthenica.ffmpegkit.FFmpegKit;
import com.arthenica.ffmpegkit.FFmpegKitConfig;
import com.arthenica.ffmpegkit.FFmpegSession;
import java.io.File;
import java.io.IOException;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.ThreadFactory;

public final class FilmStrip {
    static final int QUANT_STEP = 5;
    static final int MAX_CACHE_NORMAL = 16;
    static final int MAX_CACHE_LITE = 8;
    static final int FAIL_THRESHOLD = 3;
    static final int MAX_BLOCKED_URLS = 10;
    static final long ORPHAN_AGE_MS = 30000L;

    static final ExecutorService worker = newDaemonExecutor("FF-FilmStrip-Worker");
    static final ExecutorService cancel = newDaemonExecutor("FF-FilmStrip-Cancel");

    private static ExecutorService newDaemonExecutor(final String name) {
        return Executors.newSingleThreadExecutor(new ThreadFactory() {
            @Override
            public Thread newThread(Runnable r) {
                Thread t = new Thread(r, name);
                t.setDaemon(true);
                return t;
            }
        });
    }
    static final Handler ui = new Handler(Looper.getMainLooper());

    static FilmStrip active;
    static String cachedUrl = "";
    static int consecutiveFails;
    static boolean cleanedTemp;
    static final LinkedHashMap<Integer, Bitmap> sharedCache = new LinkedHashMap<>(24, 0.75f, true);
    static final LinkedHashMap<String, Boolean> blockedUrls = new LinkedHashMap<String, Boolean>(16, 0.75f, true) {
        @Override
        protected boolean removeEldestEntry(Map.Entry<String, Boolean> eldest) {
            return size() > MAX_BLOCKED_URLS;
        }
    };

    final View view;
    final FastTV dialog;
    final boolean lite;
    final String url;
    final Paint brush = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    final RectF rect = new RectF();
    volatile int seq;
    volatile FFmpegSession job;
    int target = -1;
    int fail;

    final Runnable launch = new Runnable() {
        @Override
        public void run() {
            final int mark = seq;
            final int at = target;
            worker.execute(new Runnable() {
                @Override
                public void run() {
                    load(mark, at);
                }
            });
        }
    };

    FilmStrip(View view, FastTV dialog) {
        this.view = view;
        this.dialog = dialog;
        this.lite = dialog.host.getSharedPreferences("ff_ui", 0).getBoolean("light", true);
        String resolved = "";
        try {
            String s = dialog.slot.url();
            if (s != null) resolved = s;
        } catch (Exception ignored) {
        }
        this.url = resolved;
        prepareCacheForUrl(this.url, this.lite);
        scheduleOrphanCleanup(dialog.host.getCacheDir());
    }

    static void prepareCacheForUrl(String url, boolean lite) {
        synchronized (sharedCache) {
            if (!cachedUrl.equals(url)) {
                sharedCache.clear();
                cachedUrl = url == null ? "" : url;
                consecutiveFails = 0;
            } else {
                trimCacheLocked(lite ? MAX_CACHE_LITE : MAX_CACHE_NORMAL);
            }
        }
    }

    static void trimCacheLocked(int limit) {
        int cap = Math.max(0, limit);
        while (sharedCache.size() > cap) {
            Iterator<Integer> it = sharedCache.keySet().iterator();
            if (!it.hasNext()) break;
            it.next();
            it.remove();
        }
    }

    static void clearCache() {
        synchronized (sharedCache) {
            sharedCache.clear();
        }
    }

    static void trimCache(int maxEntries) {
        synchronized (sharedCache) {
            trimCacheLocked(maxEntries);
        }
    }

    static int cacheSize() {
        synchronized (sharedCache) {
            return sharedCache.size();
        }
    }

    static Bitmap getCached(String url, int sec) {
        synchronized (sharedCache) {
            if (!cachedUrl.equals(url)) return null;
            return sharedCache.get(sec);
        }
    }

    static boolean hasCached(String url, int sec) {
        synchronized (sharedCache) {
            return cachedUrl.equals(url) && sharedCache.containsKey(sec);
        }
    }

    static void putCached(String url, int sec, Bitmap bmp, boolean lite) {
        if (bmp == null) return;
        synchronized (sharedCache) {
            if (!cachedUrl.equals(url)) return;
            sharedCache.put(sec, bmp);
            trimCacheLocked(lite ? MAX_CACHE_LITE : MAX_CACHE_NORMAL);
        }
    }

    static boolean isBlocked(String url) {
        if (url == null || url.isEmpty()) return true;
        synchronized (blockedUrls) {
            return Boolean.TRUE.equals(blockedUrls.get(url));
        }
    }

    static void recordSuccess(String url) {
        synchronized (sharedCache) {
            if (cachedUrl.equals(url)) consecutiveFails = 0;
        }
    }

    static boolean recordFailure(String url) {
        if (url == null || url.isEmpty()) return true;
        boolean trip = false;
        synchronized (sharedCache) {
            if (cachedUrl.equals(url)) {
                consecutiveFails++;
                trip = consecutiveFails >= FAIL_THRESHOLD;
            }
        }
        if (trip) {
            synchronized (blockedUrls) {
                blockedUrls.put(url, Boolean.TRUE);
            }
        }
        return trip;
    }

    static int quantize(int sec, int duration) {
        if (duration <= 0) return Math.max(0, sec);
        int maxSec = Math.max(0, duration - 1);
        int clamped = Math.max(0, Math.min(sec, maxSec));
        int q = ((clamped + QUANT_STEP / 2) / QUANT_STEP) * QUANT_STEP;
        return Math.max(0, Math.min(q, maxSec));
    }

    static void scheduleOrphanCleanup(final File cacheDir) {
        if (cacheDir == null) return;
        synchronized (FilmStrip.class) {
            if (cleanedTemp) return;
            cleanedTemp = true;
        }
        cancel.execute(new Runnable() {
            @Override
            public void run() {
                cleanupOrphanFrames(cacheDir, System.currentTimeMillis());
            }
        });
    }

    static int cleanupOrphanFrames(File cacheDir, long now) {
        if (cacheDir == null || !cacheDir.isDirectory()) return 0;
        File[] files = cacheDir.listFiles();
        if (files == null) return 0;
        int deleted = 0;
        for (File f : files) {
            if (f == null || !f.isFile()) continue;
            String name = f.getName();
            if (name.startsWith("frame-") && name.endsWith(".jpg")) {
                long mod = f.lastModified();
                if (mod <= 0 || now - mod >= ORPHAN_AGE_MS) {
                    if (f.delete()) deleted++;
                }
            }
        }
        return deleted;
    }

    public static void draw(View view, Canvas canvas, FastTV dialog) {
        try {
            if (active == null || active.dialog != dialog) {
                if (active != null) active.abort();
                active = new FilmStrip(view, dialog);
            }
            active.show(canvas, dialog.target);
        } catch (Throwable ignored) {
        }
    }

    public static void stop(FastTV dialog) {
        if (active != null && active.dialog == dialog) {
            active.abort();
            active = null;
        }
    }

    void abort() {
        seq++;
        ui.removeCallbacks(launch);
        final FFmpegSession current = job;
        if (current != null) {
            cancel.execute(new Runnable() {
                @Override
                public void run() {
                    try {
                        if (job == current) FFmpegKit.cancel(current.getSessionId());
                    } catch (Throwable ignored) {
                    }
                }
            });
        }
    }

    static String[] args(int sec, String inputUrl, String outPath) {
        return new String[] {
            "-nostdin", "-hide_banner", "-loglevel", "error", "-y",
            "-rw_timeout", "4000000",
            "-ss", String.valueOf(sec),
            "-threads", "1",
            "-i", inputUrl,
            "-map", "0:v:0",
            "-an", "-sn", "-dn",
            "-frames:v", "1",
            "-vf", "scale=320:180:force_original_aspect_ratio=decrease,pad=320:180:(ow-iw)/2:(oh-ih)/2:black",
            "-threads", "1",
            "-q:v", "5",
            "-update", "1",
            outPath
        };
    }

    boolean needsFetch(int qSec) {
        if (isBlocked(url)) return false;
        int dur = dialog.duration;
        if (!hasCached(url, qSec)) return true;
        if (!lite) {
            int nextSec = qSec + 10;
            if (nextSec >= 0 && nextSec < dur && !hasCached(url, nextSec)) return true;
            int prevSec = qSec - 10;
            if (prevSec >= 0 && prevSec < dur && !hasCached(url, prevSec)) return true;
        }
        return false;
    }

    void show(Canvas canvas, int rawSec) {
        int dur = dialog.duration;
        int qSec = quantize(rawSec, dur);
        boolean blocked = isBlocked(url);
        if (target != qSec) {
            abort();
            target = qSec;
            fail = blocked ? 1 : 0;
            if (!blocked && needsFetch(qSec)) {
                ui.postDelayed(launch, 315L);
            }
        }
        int cx = Math.max(404, Math.min(876, rawSec * 1120 / Math.max(1, dur) + 80));
        for (int i = -1; i <= 1; i++) {
            if (lite && i != 0) continue;
            int sec = qSec + i * 10;
            if (sec < 0 || sec >= dur) continue;
            Bitmap bmp = getCached(url, sec);
            boolean center = (i == 0);
            int w = center ? 256 : 198;
            int h = center ? 144 : 111;
            int left = cx + i * 245 - w / 2;
            int top = 393 - h / 2;
            rect.set(left, top, left + w, top + h);
            brush.setColor(0xee131313);
            canvas.drawRoundRect(rect, 6.0f, 6.0f, brush);
            if (bmp != null) {
                brush.setColor(center ? 0xffffffff : 0xbaffffff);
                canvas.drawBitmap(bmp, null, rect, brush);
            }
            if (center) {
                brush.setColor(0xffffffff);
                brush.setStrokeWidth(3.0f);
                brush.setStyle(Paint.Style.STROKE);
                canvas.drawRoundRect(rect, 6.0f, 6.0f, brush);
                brush.setStyle(Paint.Style.FILL);
            }
            if (bmp == null) {
                brush.setColor(0xffffffff);
                brush.setTextSize(center ? 16.0f : 15.0f);
                brush.setTextAlign(Paint.Align.CENTER);
                String label;
                if (center) {
                    label = (fail > 0 || blocked) ? "Sin vista previa" : "Buscando escena\u2026";
                } else {
                    label = String.format(Locale.US, "%02d:%02d:%02d", sec / 3600, (sec / 60) % 60, sec % 60);
                }
                canvas.drawText(label, rect.centerX(), rect.centerY() + 6.0f, brush);
            }
        }
    }

    void load(final int mark, final int at) {
        if (isBlocked(url)) return;
        int[] secs = lite ? new int[] { at } : new int[] { at, at + 10, at - 10 };
        for (int idx = 0; idx < secs.length; idx++) {
            final int sec = secs[idx];
            if (seq != mark) return;
            if (sec < 0 || sec >= dialog.duration) continue;
            if (hasCached(url, sec)) continue;

            Bitmap result = null;
            File tmp = null;
            try {
                if (url.isEmpty() || isBlocked(url)) throw new IOException();
                tmp = File.createTempFile("frame-", ".jpg", dialog.host.getCacheDir());
                final FFmpegSession session = FFmpegSession.create(args(sec, url, tmp.getAbsolutePath()));
                job = session;
                if (seq != mark) return;
                Runnable timeout = new Runnable() {
                    @Override
                    public void run() {
                        if (job == session) {
                            cancel.execute(new Runnable() {
                                @Override
                                public void run() {
                                    try {
                                        if (job == session) FFmpegKit.cancel(session.getSessionId());
                                    } catch (Throwable ignored) {
                                    }
                                }
                            });
                        }
                    }
                };
                ui.postDelayed(timeout, 6500L);
                try {
                    FFmpegKitConfig.ffmpegExecute(session);
                } finally {
                    ui.removeCallbacks(timeout);
                    job = null;
                }
                if (seq != mark) return;
                if (tmp.length() > 0) {
                    result = BitmapFactory.decodeFile(tmp.getAbsolutePath());
                }
            } catch (Throwable ignored) {
            } finally {
                job = null;
                if (tmp != null) tmp.delete();
            }

            final Bitmap finalBmp = result;
            ui.post(new Runnable() {
                @Override
                public void run() {
                    if (mark != seq || active != FilmStrip.this) return;
                    if (finalBmp != null) {
                        putCached(url, sec, finalBmp, lite);
                        if (sec == at) recordSuccess(url);
                    } else if (sec == at) {
                        fail = 1;
                        recordFailure(url);
                    }
                    view.invalidate();
                }
            });
            if (result == null && sec == at) return;
        }
    }
}
