package com.xupertv.plus.tv;

import android.app.Dialog;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
import android.os.SystemClock;
import android.view.KeyEvent;
import android.view.View;
import android.view.Window;
import java.util.WeakHashMap;
import static android.view.KeyEvent.*;

public final class FastTV extends Dialog {
    private static final int WHITE = 0xfff5f8ff;
    private static final int SOFT = 0xffbecbe4;
    private static final int RED = 0xffe50914;
    private static final int CARD = 0xfa0b0d16;
    private static final int MUTED = 0xff2b2b2b;
    private static final String[] LABELS = { "Horas", "Minutos", "Segundos" };

    static FastTV current;
    private static final WeakHashMap<MainActivity.NativeSlot, Boolean> seen = new WeakHashMap<>();

    public final MainActivity host;
    public final MainActivity.NativeSlot slot;
    private final boolean resume;
    private final boolean wasPaused;
    public int duration;
    public int target;
    private int origin;
    private int choice;
    private int step = 10;
    private int direction;
    private int edit;
    private int column;
    private boolean editing;
    private long last = -1000L;
    final Panel panel;

    @SuppressWarnings("deprecation")
    private FastTV(MainActivity host, MainActivity.NativeSlot slot, boolean resume, int startSec, int durationSec) {
        super(host, 0x0103022f);
        this.host = host;
        this.slot = slot;
        this.resume = resume;
        this.wasPaused = slot.pausedWanted;
        this.duration = durationSec;
        this.target = startSec;
        this.origin = startSec;

        Window w = getWindow();
        if (w != null) {
            w.setBackgroundDrawable(new ColorDrawable(0));
            w.clearFlags(2);
            w.addFlags(128);
            w.getDecorView().setSystemUiVisibility(0x1706);
        }
        setCanceledOnTouchOutside(false);
        this.panel = new Panel();
        setContentView(this.panel);
    }

    private static boolean valid(MainActivity host, MainActivity.NativeSlot slot) {
        return host != null
            && host.television
            && host.nativeTv != null
            && slot != null
            && host.single == slot
            && !slot.closed
            && !slot.live
            && !slot.preview
            && !host.isFinishing()
            && !host.isDestroyed();
    }

    public static void starting(final MainActivity host, final MainActivity.NativeSlot slot) {
        if (slot == null || host == null || slot.live || slot.preview || !host.television) return;
        if (seen.put(slot, Boolean.TRUE) != null) return;
        final int saved = slot.input == null ? 0 : (int) slot.input.optDouble("position", 0.0);
        if (saved <= 5) return;
        host.ui.post(new Runnable() {
            @Override
            public void run() {
                if (valid(host, slot) && current == null) {
                    open(host, slot, true, saved, 0, 0);
                }
            }
        });
    }

    public static void closing(MainActivity.NativeSlot slot) {
        if (current != null && current.slot == slot) {
            current.remove();
        }
    }

    public static boolean control(NativeTvController ctrl, String action, Object value) {
        if (!"seek".equals(action) || !(value instanceof Number)) return false;
        MainActivity host = ctrl.getHost();
        MainActivity.NativeSlot slot = host == null ? null : host.single;
        if (!valid(host, slot)) return false;
        int dur = (int) slot.duration();
        if (dur < 2) dur = (int) ctrl.getPlaybackDuration();
        if (dur < 2) return false;
        double curPos = ctrl.getPlaybackPosition();
        double reqPos = ((Number) value).doubleValue();
        int dir = reqPos > curPos ? 1 : (reqPos < curPos || reqPos == 0.0) ? -1 : 1;
        if (current != null && current.slot == slot) {
            if (!current.resume) current.move(dir, 0L);
            return true;
        }
        return open(host, slot, false, (int) slot.position(), dur, dir);
    }

    private static boolean open(MainActivity host, MainActivity.NativeSlot slot, boolean resume, int startSec, int durationSec, int dir) {
        FastTV dlg = null;
        try {
            if (current != null) current.remove();
            dlg = new FastTV(host, slot, resume, startSec, durationSec);
            current = dlg;
            dlg.show();
            Window w = dlg.getWindow();
            if (w != null) w.setLayout(-1, -1);
            host.nativeTv.setChrome(false);
            if (!dlg.wasPaused) slot.pause(true);
            if (!resume) dlg.move(dir, 0L);
            return true;
        } catch (RuntimeException ex) {
            if (dlg != null) {
                dlg.remove();
                if (!dlg.wasPaused) slot.pause(false);
            }
            return false;
        }
    }

    private void remove() {
        FilmStrip.stop(this);
        if (current == this) current = null;
        if (isShowing()) dismiss();
    }

    private void finish(boolean apply) {
        remove();
        if (!valid(host, slot)) return;
        if (apply && (!resume || choice == 1)) {
            int pos = resume ? 0 : target;
            slot.queueSeek((double) pos);
            host.nativeTv.setPlaybackPosition((double) pos);
        }
        slot.pause(!apply && wasPaused);
    }

    private void back() {
        if (editing) {
            editing = false;
            panel.invalidate();
        } else {
            finish(false);
        }
    }

    private void move(int dir, long holdMs) {
        direction = dir;
        step = Timeline.step(holdMs);
        target = Timeline.move(target, dir, holdMs, duration);
        last = SystemClock.uptimeMillis();
        panel.invalidate();
    }

    @Override
    public void onBackPressed() {
        back();
    }

    @Override
    public boolean dispatchKeyEvent(KeyEvent e) {
        int k = e.getKeyCode();
        if (k == KEYCODE_VOLUME_UP || k == KEYCODE_VOLUME_DOWN || k == KEYCODE_VOLUME_MUTE || k == KEYCODE_HOME) {
            return super.dispatchKeyEvent(e);
        }
        if (e.getAction() != ACTION_DOWN) return true;
        boolean first = e.getRepeatCount() == 0;
        boolean ok = k == KEYCODE_DPAD_CENTER || k == KEYCODE_ENTER || k == KEYCODE_NUMPAD_ENTER || k == KEYCODE_MEDIA_PLAY || k == KEYCODE_MEDIA_PLAY_PAUSE;
        boolean up = k == KEYCODE_DPAD_UP;
        boolean down = k == KEYCODE_DPAD_DOWN;
        int dx = (k == KEYCODE_DPAD_LEFT || k == KEYCODE_MEDIA_REWIND) ? -1
            : (k == KEYCODE_DPAD_RIGHT || k == KEYCODE_MEDIA_FAST_FORWARD) ? 1 : 0;

        if (k == KEYCODE_BACK || k == KEYCODE_ESCAPE || k == KEYCODE_MEDIA_PAUSE) {
            if (first) back();
            return true;
        }
        if (ok) {
            if (first) {
                if (editing) {
                    if (edit >= duration) return true;
                    target = edit;
                }
                finish(true);
            }
            return true;
        }
        if (resume) {
            if (up || dx < 0) choice = 0;
            if (down || dx > 0) choice = 1;
        } else if (editing) {
            if (dx != 0) column = Math.max(0, Math.min(2, column + dx));
            if (up || down) edit = Timeline.adjust(edit, column, up ? 1 : -1, duration);
        } else if ((up || down) && first) {
            editing = true;
            edit = target;
            column = 1;
            FilmStrip.stop(this);
        } else if (dx != 0) {
            if (first || SystemClock.uptimeMillis() - last >= 175L) {
                long hold = Math.max(0L, e.getEventTime() - e.getDownTime());
                move(dx, hold);
            }
        }
        panel.invalidate();
        return true;
    }

    final class Panel extends View {
        final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        final LinearGradient bottomFade = new LinearGradient(0f, 400f, 0f, 720f, 0, 0xff000000, Shader.TileMode.CLAMP);

        Panel() {
            super(host);
        }

        void text(Canvas canvas, String s, float x, float y, float size, int color, Paint.Align align, boolean bold) {
            paint.setColor(color);
            paint.setTextAlign(align);
            paint.setTextSize(size);
            paint.setTypeface(bold ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
            canvas.drawText(s, x, y, paint);
        }

        void center(Canvas canvas, String s, float y, float size, int color) {
            text(canvas, s, 640f, y, size, color, Paint.Align.CENTER, true);
        }

        void box(Canvas canvas, float x, float y, float w, float h, float r, int color) {
            paint.setColor(color);
            canvas.drawRoundRect(x, y, x + w, y + h, r, r, paint);
        }

        @Override
        protected void onDraw(Canvas canvas) {
            float scale = Math.min(getWidth() / 1280f, getHeight() / 720f);
            canvas.drawColor(resume ? 0x90000000 : 0x25000000);
            canvas.translate((getWidth() - 1280f * scale) / 2f, (getHeight() - 720f * scale) / 2f);
            canvas.scale(scale, scale);

            if (resume) {
                box(canvas, 327f, 219f, 626f, 282f, 24f, CARD);
                center(canvas, "¿Dónde quieres continuar?", 281f, 30f, WHITE);
                for (int i = 0; i < 2; i++) {
                    int dy = i * 78;
                    box(canvas, 375f, 311f + dy, 530f, 61f, 13f, choice == i ? RED : MUTED);
                    String label = i == 0 ? "Continuar desde " + Timeline.time(origin) : "Reproducir desde el principio";
                    center(canvas, label, 351f + dy, 23f, WHITE);
                }
                return;
            }

            if (editing) {
                box(canvas, 280f, 196f, 720f, 328f, 22f, CARD);
                center(canvas, "Ir al minuto", 249f, 30f, WHITE);
                String[] parts = Timeline.time(edit).split(":");
                for (int i = 0; i < 3; i++) {
                    float cx = 510f + i * 130f;
                    box(canvas, cx - 54f, 278f, 108f, 86f, 15f, column == i ? RED : MUTED);
                    text(canvas, parts[i], cx, 337f, 44f, WHITE, Paint.Align.CENTER, true);
                    text(canvas, LABELS[i], cx, 394f, 17f, column == i ? RED : SOFT, Paint.Align.CENTER, false);
                }
                boolean invalid = edit >= duration;
                String msg = invalid ? "Elige un tiempo anterior a " + Timeline.time(duration) : "← →  Elegir campo      ↑ ↓  Ajustar";
                center(canvas, msg, 446f, 21f, invalid ? 0xffffaa00 : WHITE);
                center(canvas, "OK  Reproducir      ·      Atrás  Volver a la barra", 488f, 18f, SOFT);
                return;
            }

            paint.setShader(bottomFade);
            canvas.drawRect(0f, 400f, 1280f, 720f, paint);
            paint.setShader(null);

            float px = 80f + (float) target * 1120f / Math.max(1, duration);
            float bubbleX = Math.max(151f, Math.min(1129f, px));
            box(canvas, bubbleX - 71f, 488f, 142f, 49f, 12f, RED);
            text(canvas, Timeline.time(target), bubbleX, 521f, 24f, WHITE, Paint.Align.CENTER, true);

            box(canvas, 80f, 556f, 1120f, 7f, 4f, 0x70ffffff);
            paint.setColor(RED);
            canvas.drawRoundRect(80f, 556f, px, 563f, 4f, 4f, paint);
            canvas.drawCircle(px, 559f, 11f, paint);
            paint.setColor(0xffffffff);
            canvas.drawCircle(px, 559f, 8f, paint);

            text(canvas, Timeline.time(origin), 80f, 601f, 21f, WHITE, Paint.Align.LEFT, true);
            String deltaLabel = (direction > 0 ? "+" : "−") + (step >= 60 ? (step / 60) + " min" : step + " s");
            center(canvas, deltaLabel, 601f, 21f, RED);
            text(canvas, Timeline.time(duration), 1200f, 601f, 21f, WHITE, Paint.Align.RIGHT, true);
            center(canvas, "← →  Desplazar     ·     ↑  Ir al minuto     ·     OK  Reproducir     ·     Atrás  Cancelar", 657f, 20f, WHITE);

            FilmStrip.draw(this, canvas, FastTV.this);
        }
    }
}
