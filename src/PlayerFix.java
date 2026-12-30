package com.xupertv.plus.tv;

import android.os.Handler;
import android.os.Looper;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.widget.FrameLayout;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.TimeUnit;
import org.videolan.libvlc.LibVLC;
import org.videolan.libvlc.Media;
import org.videolan.libvlc.MediaPlayer;

/**
 * Correcciones de ciclo de vida y búsqueda para MainActivity.NativeSlot:
 * - Libera LibVLC deteniendo primero el decodificador MediaCodec antes de desconectar y destruir
 *   la SurfaceView (evita errores de BufferQueue/MediaCodec/EGL al cerrar).
 * - Preserva seekTarget durante fallback y aplica seek directo en LibVLC cuando es posible.
 */
public final class PlayerFix {
    static final long DETACH_TIMEOUT_MS = 600L;

    private PlayerFix() {}

    public static void releaseVlc(
            final MainActivity host,
            final MediaPlayer mp,
            final Media media,
            final LibVLC engine,
            final FrameLayout viewport) {
        if (mp != null) {
            try {
                mp.setEventListener(null);
            } catch (RuntimeException ignored) {
            }
            try {
                mp.setVolume(0);
            } catch (RuntimeException ignored) {
            }
            try {
                mp.pause();
            } catch (RuntimeException ignored) {
            }
        }
        // Ocultar el viewport sin destruir la Surface todavía para que MediaCodec drene limpiamente.
        if (viewport != null) {
            viewport.setTranslationX(-10000f);
            viewport.setAlpha(0f);
        }

        final Runnable task = new Runnable() {
            @Override
            public void run() {
                if (mp != null) {
                    try {
                        mp.stop();
                    } catch (RuntimeException ignored) {
                    }
                }
                detachAndRemove(host, mp, viewport);
                if (mp != null) {
                    try {
                        mp.release();
                    } catch (RuntimeException ignored) {
                    }
                }
                if (media != null) {
                    try {
                        media.release();
                    } catch (RuntimeException ignored) {
                    }
                }
                if (engine != null) {
                    try {
                        engine.release();
                    } catch (RuntimeException ignored) {
                    }
                }
            }
        };

        ExecutorService exec = host == null ? null : host.decoderCleanup;
        if (exec != null) {
            try {
                exec.execute(task);
                return;
            } catch (RejectedExecutionException ignored) {
            }
        }
        Thread fallback = new Thread(task, "vlc-cleanup");
        fallback.setDaemon(true);
        fallback.start();
    }

    static void detachAndRemove(
            final MainActivity host,
            final MediaPlayer mp,
            final FrameLayout viewport) {
        if (mp == null && viewport == null) return;
        Handler ui = host == null ? null : host.ui;
        if (ui == null || Looper.myLooper() == Looper.getMainLooper()) {
            detachNow(mp, viewport);
            return;
        }
        final CountDownLatch latch = new CountDownLatch(1);
        boolean posted = ui.post(new Runnable() {
            @Override
            public void run() {
                try {
                    detachNow(mp, viewport);
                } finally {
                    latch.countDown();
                }
            }
        });
        if (!posted) {
            if (mp != null) {
                try {
                    mp.detachViews();
                } catch (RuntimeException ignored) {
                }
            }
            return;
        }
        try {
            latch.await(DETACH_TIMEOUT_MS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException ignored) {
            Thread.currentThread().interrupt();
        }
    }

    static void detachNow(MediaPlayer mp, FrameLayout viewport) {
        if (mp != null) {
            try {
                mp.detachViews();
            } catch (RuntimeException ignored) {
            }
        }
        if (viewport != null) {
            ViewParent parent = viewport.getParent();
            if (parent instanceof ViewGroup) {
                ((ViewGroup) parent).removeView(viewport);
            }
        }
    }

    public static void seekVlc(MainActivity.NativeSlot slot, double sec) {
        if (slot == null || slot.live) return;
        MediaPlayer mp = slot.player;
        if (mp == null) return;
        try {
            if (mp.isSeekable()) {
                slot.seekFrames = Math.max(0, slot.lastFrames);
                mp.setTime((long) (sec * 1000.0));
            }
        } catch (RuntimeException ignored) {
        }
    }

    public static double fallbackPosition(MainActivity.NativeSlot slot) {
        if (slot == null) return 0.0;
        if (slot.seekTarget > 0.0) return slot.seekTarget;
        return slot.position();
    }

    public static boolean isStallExpired(long nowMs, long lastAtMs, long thresholdMs) {
        return nowMs - lastAtMs > thresholdMs;
    }
}
