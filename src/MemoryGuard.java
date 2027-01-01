package com.xupertv.plus.tv;

import android.content.ComponentCallbacks2;
import android.content.Context;
import android.content.res.Configuration;
import android.graphics.Bitmap;
import android.util.LruCache;
import java.io.File;
import java.lang.ref.WeakReference;
import java.util.WeakHashMap;

/**
 * Gestión centralizada de cachés en memoria para dispositivos Fire TV con RAM ajustada.
 *
 * Responsabilidades:
 * - Responder a avisos del sistema (onTrimMemory / onLowMemory) mediante un único
 *   ComponentCallbacks2 registrado en Application con referencias débiles (sin fugas).
 * - Liberar la caché de portadas (Cinema.cache) al iniciar o cambiar de reproducción
 *   a pantalla completa, y vaciar miniaturas de FilmStrip al salir de la reproducción.
 */
public final class MemoryGuard {
    static final int ACTION_NONE = 0;
    static final int ACTION_TRIM_HALF = 1;
    static final int ACTION_EVICT_ALL = 2;
    static final int TRIM_FILMSTRIP_HALF = 4;

    private static final WeakHashMap<Cinema, String> playbackState = new WeakHashMap<>();
    private static final Object LOCK = new Object();
    private static volatile WeakReference<Cinema> activeCinema = new WeakReference<>(null);
    private static volatile WeakReference<File> activeCacheDir = new WeakReference<>(null);
    private static boolean callbackRegistered;

    private static final ComponentCallbacks2 SYSTEM_CALLBACK = new ComponentCallbacks2() {
        @Override
        public void onTrimMemory(int level) {
            handleTrimMemory(activeCinema.get(), activeCacheDir.get(), level);
        }

        @Override
        public void onConfigurationChanged(Configuration newConfig) {
        }

        @Override
        public void onLowMemory() {
            handleLowMemory(activeCinema.get(), activeCacheDir.get());
        }
    };

    private MemoryGuard() {}

    /**
     * Registra (una sola vez por proceso) el listener de memoria en Application
     * y actualiza la referencia débil al Cinema activo.
     */
    public static void attach(Cinema view) {
        if (view == null) return;
        activeCinema = new WeakReference<>(view);
        Context ctx = view.getContext();
        if (ctx == null) return;
        File dir = ctx.getCacheDir();
        if (dir != null) activeCacheDir = new WeakReference<>(dir);
        Context app = ctx.getApplicationContext();
        if (app == null) app = ctx;
        synchronized (LOCK) {
            if (!callbackRegistered) {
                try {
                    app.registerComponentCallbacks(SYSTEM_CALLBACK);
                    callbackRegistered = true;
                } catch (Throwable ignored) {
                }
            }
        }
    }

    static int classifyTrimLevel(int level) {
        if (level == ComponentCallbacks2.TRIM_MEMORY_RUNNING_MODERATE) {
            return ACTION_TRIM_HALF;
        }
        if (level == ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW
            || level == ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL
            || level == ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN
            || level == ComponentCallbacks2.TRIM_MEMORY_BACKGROUND
            || level == ComponentCallbacks2.TRIM_MEMORY_MODERATE
            || level == ComponentCallbacks2.TRIM_MEMORY_COMPLETE) {
            return ACTION_EVICT_ALL;
        }
        return ACTION_NONE;
    }

    static boolean isCriticalLevel(int level) {
        return level == ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL
            || level == ComponentCallbacks2.TRIM_MEMORY_COMPLETE;
    }

    static int handleTrimMemory(Cinema view, File cacheDir, int level) {
        int action = classifyTrimLevel(level);
        if (action == ACTION_TRIM_HALF) {
            trimCinemaHalf(view);
            FilmStrip.trimCache(TRIM_FILMSTRIP_HALF);
        } else if (action == ACTION_EVICT_ALL) {
            evictCinemaAll(view);
            FilmStrip.clearCache();
            if (isCriticalLevel(level)) {
                cleanupOrphansAsync(cacheDir);
                PosterLoader.pruneDiskCacheAsync(cacheDir);
            }
        }
        return action;
    }

    static int handleLowMemory(Cinema view, File cacheDir) {
        evictCinemaAll(view);
        FilmStrip.clearCache();
        cleanupOrphansAsync(cacheDir);
        PosterLoader.pruneDiskCacheAsync(cacheDir);
        return ACTION_EVICT_ALL;
    }

    /**
     * Reacciona únicamente a transiciones del estado de reproducción (nunca por frame):
     * - null -> reproduciendo, o cambio de título/canal: evacúa Cinema.cache.
     * - reproduciendo -> null: vacía FilmStrip.sharedCache.
     *
     * @return true si ejecutó alguna liberación de caché en esta transición.
     */
    public static boolean onPlaybackTransition(Cinema view, TvItem player) {
        return onPlaybackKeyTransition(view, playbackKey(player));
    }

    /**
     * Variante por clave explícita (cubre reproducción individual y Multivista "multi").
     *
     * @return true si ejecutó alguna liberación de caché en esta transición.
     */
    public static boolean onPlaybackKeyTransition(Cinema view, String key) {
        if (view == null) return false;
        String nextKey = key == null ? "" : key;
        String prevKey;
        synchronized (playbackState) {
            prevKey = playbackState.get(view);
            if (prevKey == null) prevKey = "";
            if (prevKey.equals(nextKey)) return false;
            playbackState.put(view, nextKey);
        }
        if (!nextKey.isEmpty()) {
            evictCinemaAll(view);
            return true;
        }
        if (!prevKey.isEmpty()) {
            FilmStrip.clearCache();
            return true;
        }
        return false;
    }

    static void cacheTitleLogo(Cinema view, String url, Bitmap bitmap) {
        synchronized (playbackState) {
            String key = playbackState.get(view);
            // A download that finishes after the playback transition must not refill the RAM cache.
            if (key == null || key.isEmpty()) PosterLoader.cacheBitmap(view, url, bitmap);
        }
    }

    static String playbackKey(TvItem player) {
        if (player == null) return "";
        String key = player.getKey();
        if (key != null && !key.isEmpty()) return key;
        String id = player.getId();
        if (id != null && !id.isEmpty()) return id;
        String name = player.getName();
        if (name != null && !name.isEmpty()) return name;
        return "active";
    }

    static void trimCinemaHalf(Cinema view) {
        if (view == null) return;
        LruCache cache = view.cache;
        if (cache == null) return;
        try {
            int max = cache.maxSize();
            if (max > 1) {
                int half = max / 2;
                if (cache.size() > half) {
                    cache.trimToSize(half);
                }
            }
        } catch (Throwable ignored) {
        }
    }

    static void evictCinemaAll(Cinema view) {
        if (view == null) return;
        LruCache cache = view.cache;
        if (cache == null) return;
        try {
            if (cache.size() > 0) {
                cache.evictAll();
            }
        } catch (Throwable ignored) {
        }
    }

    static void cleanupOrphansAsync(final File cacheDir) {
        if (cacheDir == null || !cacheDir.isDirectory()) return;
        try {
            FilmStrip.cancel.execute(new Runnable() {
                @Override
                public void run() {
                    FilmStrip.cleanupOrphanFrames(cacheDir, System.currentTimeMillis());
                }
            });
        } catch (Throwable ignored) {
        }
    }

    static void resetForTests() {
        synchronized (LOCK) {
            callbackRegistered = false;
        }
        synchronized (playbackState) {
            playbackState.clear();
        }
        activeCinema = new WeakReference<>(null);
        activeCacheDir = new WeakReference<>(null);
    }
}
