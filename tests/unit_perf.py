"""Pruebas unitarias y de rendimiento para Panels, Feeds, Guide y FilmStrip.

Se ejecuta de forma independiente en Windows/Linux con JDK (javac + java) y
también desde build.sh sin requerir Android SDK ni dispositivo físico.
"""
from pathlib import Path
import importlib.util
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
CINEMA_SMALI = ROOT / "ui" / "com" / "xupertv" / "plus" / "tv" / "Cinema.smali"
CHANNELS_JSON = ROOT / "channels" / "rd" / "channels.json"
GEN_RD_DATA = ROOT / "scripts" / "gen_rd_data.py"

STUBS = {
    "android/app/AlertDialog.java": """
package android.app;
import android.content.Context;
import android.content.DialogInterface;
import android.view.View;
public class AlertDialog extends Dialog {
    public static CharSequence lastTitle;
    public static CharSequence lastNeutralLabel;
    public static CharSequence[] lastItems;
    public static DialogInterface.OnClickListener lastNeutralAction;
    public static DialogInterface.OnClickListener lastItemAction;
    public AlertDialog(Context c) { super(c); }
    public void show() {}
    public void dismiss() {}
    public void setMessage(CharSequence t) {}
    public static class Builder {
        public Builder(Context c) {
            lastNeutralLabel = null;
            lastNeutralAction = null;
            lastItems = null;
            lastItemAction = null;
        }
        public Builder setTitle(CharSequence t) { lastTitle = t; return this; }
        public Builder setMessage(CharSequence t) { return this; }
        public Builder setView(View v) { return this; }
        public Builder setPositiveButton(CharSequence t, DialogInterface.OnClickListener l) { return this; }
        public Builder setNegativeButton(CharSequence t, DialogInterface.OnClickListener l) { return this; }
        public Builder setNeutralButton(CharSequence t, DialogInterface.OnClickListener l) { lastNeutralLabel = t; lastNeutralAction = l; return this; }
        public Builder setItems(CharSequence[] t, DialogInterface.OnClickListener l) { lastItems = t; lastItemAction = l; return this; }
        public AlertDialog create() { return new AlertDialog(null); }
    }
}
""",
    "android/content/DialogInterface.java": """
package android.content;
public interface DialogInterface {
    interface OnClickListener { void onClick(DialogInterface d, int which); }
    interface OnDismissListener { void onDismiss(DialogInterface d); }
}
""",
    "android/text/InputType.java": """
package android.text;
public interface InputType {
    int TYPE_CLASS_TEXT = 1;
    int TYPE_TEXT_VARIATION_PASSWORD = 128;
}
""",
    "android/view/inputmethod/EditorInfo.java": """
package android.view.inputmethod;
public class EditorInfo {
    public static final int IME_ACTION_SEARCH = 3;
    public static final int IME_ACTION_DONE = 6;
}
""",
    "android/widget/TextView.java": """
package android.widget;
import android.content.Context;
import android.view.KeyEvent;
import android.view.View;
public class TextView extends View {
    public interface OnEditorActionListener { boolean onEditorAction(TextView v, int actionId, KeyEvent ev); }
    private CharSequence text = "";
    public TextView(Context c) { super(c); }
    public void setSingleLine(boolean b) {}
    public void setHint(CharSequence h) {}
    public void setImeOptions(int opt) {}
    public void setText(CharSequence t) { text = t == null ? "" : t; }
    public CharSequence getText() { return text; }
    public void setOnEditorActionListener(OnEditorActionListener l) {}
}
""",
    "android/widget/EditText.java": """
package android.widget;
import android.content.Context;
public class EditText extends TextView {
    public EditText(Context c) { super(c); }
    public void setSelection(int index) {}
    public void setInputType(int type) {}
}
""",
    "android/app/Activity.java": """
package android.app;
import android.content.Context;
public class Activity extends Context {
    public boolean isFinishing() { return false; }
    public boolean isDestroyed() { return false; }
}
""",
    "android/app/Dialog.java": """
package android.app;
import android.content.Context;
import android.content.DialogInterface;
import android.view.KeyEvent;
import android.view.View;
import android.view.Window;
public class Dialog {
    private boolean showing;
    private final Window win = new Window();
    public Dialog(Context c) {}
    public Dialog(Context c, int theme) {}
    public Window getWindow() { return win; }
    public void setCanceledOnTouchOutside(boolean b) {}
    public void setContentView(View v) {}
    public void show() { showing = true; }
    public void dismiss() { showing = false; }
    public boolean isShowing() { return showing; }
    public void setOnDismissListener(DialogInterface.OnDismissListener l) {}
    public void onBackPressed() {}
    public boolean dispatchKeyEvent(KeyEvent e) { return false; }
}
""",
    "android/view/Window.java": """
package android.view;
import android.graphics.drawable.Drawable;
public class Window {
    private final View decor = new View(null);
    public void setBackgroundDrawable(Drawable d) {}
    public void clearFlags(int f) {}
    public void addFlags(int f) {}
    public View getDecorView() { return decor; }
    public void setLayout(int w, int h) {}
}
""",
    "android/graphics/drawable/Drawable.java": """
package android.graphics.drawable;
public class Drawable {}
""",
    "android/graphics/drawable/ColorDrawable.java": """
package android.graphics.drawable;
public class ColorDrawable extends Drawable {
    public ColorDrawable(int c) {}
}
""",
    "android/graphics/Matrix.java": """
package android.graphics;
public class Matrix {
    public float sx = 1f, sy = 1f, tx = 0f, ty = 0f;
    public void setScale(float sx, float sy) { this.sx = sx; this.sy = sy; this.tx = 0f; this.ty = 0f; }
    public boolean postTranslate(float dx, float dy) { this.tx += dx; this.ty += dy; return true; }
}
""",
    "android/graphics/Shader.java": """
package android.graphics;
public class Shader {
    public enum TileMode { CLAMP }
    public void setLocalMatrix(Matrix m) {}
}
""",
    "android/graphics/LinearGradient.java": """
package android.graphics;
public class LinearGradient extends Shader {
    public LinearGradient(float x0, float y0, float x1, float y1, int c0, int c1, TileMode t) {}
    public LinearGradient(float x0, float y0, float x1, float y1, int[] colors, float[] positions, TileMode t) {}
}
""",
    "android/graphics/Typeface.java": """
package android.graphics;
public class Typeface {
    public static final Typeface DEFAULT = new Typeface();
    public static final Typeface DEFAULT_BOLD = new Typeface();
}
""",
    "android/graphics/Bitmap.java": """
package android.graphics;
public class Bitmap {
    public enum Config { RGB_565, ARGB_8888 }
    public final int width, height;
    public final Config config;
    private boolean recycled;
    public Bitmap() { this(100, 150, Config.ARGB_8888); }
    public Bitmap(int w, int h, Config c) { this.width = w; this.height = h; this.config = c; }
    public int getWidth() { return width; }
    public int getHeight() { return height; }
    public boolean isRecycled() { return recycled; }
    public void recycle() { recycled = true; }
}
""",
    "android/graphics/BitmapFactory.java": """
package android.graphics;
public class BitmapFactory {
    public static class Options {
        public boolean inJustDecodeBounds;
        public int outWidth;
        public int outHeight;
        public String outMimeType;
        public int inSampleSize = 1;
        public Bitmap.Config inPreferredConfig;
    }
    public static Bitmap decodeFile(String p) { return new Bitmap(); }
    public static Bitmap decodeStream(java.io.InputStream in) { return new Bitmap(); }
    public static Bitmap decodeByteArray(byte[] data, int offset, int length, Options opts) {
        if (data == null || length <= 0 || offset < 0 || offset + length > data.length) return null;
        int w = 0, h = 0;
        String mime = null;
        if (length >= 3 && (data[offset] & 0xFF) == 0xFF && (data[offset + 1] & 0xFF) == 0xD8 && (data[offset + 2] & 0xFF) == 0xFF) {
            w = 1200; h = 1800; mime = "image/jpeg";
        } else if (length >= 4 && (data[offset] & 0xFF) == 0x89 && data[offset + 1] == 'P' && data[offset + 2] == 'N' && data[offset + 3] == 'G') {
            w = 600; h = 400; mime = "image/png";
        } else {
            return null;
        }
        if (opts != null) {
            opts.outWidth = w;
            opts.outHeight = h;
            opts.outMimeType = mime;
            if (opts.inJustDecodeBounds) return null;
            int s = Math.max(1, opts.inSampleSize);
            Bitmap.Config cfg = opts.inPreferredConfig != null ? opts.inPreferredConfig : Bitmap.Config.ARGB_8888;
            return new Bitmap(Math.max(1, w / s), Math.max(1, h / s), cfg);
        }
        return new Bitmap(w, h, Bitmap.Config.ARGB_8888);
    }
}
""",
    "android/graphics/Rect.java": """
package android.graphics;
public class Rect {}
""",
    "android/graphics/RectF.java": """
package android.graphics;
public class RectF {
    public float left, top, right, bottom;
    public void set(float l, float t, float r, float b) { left = l; top = t; right = r; bottom = b; }
    public float centerX() { return (left + right) / 2f; }
    public float centerY() { return (top + bottom) / 2f; }
}
""",
    "android/graphics/Paint.java": """
package android.graphics;
public class Paint {
    public static final int ANTI_ALIAS_FLAG = 1, FILTER_BITMAP_FLAG = 2;
    public enum Style { FILL, STROKE }
    public enum Align { LEFT, CENTER, RIGHT }
    private float textSize;
    public Paint() {}
    public Paint(int f) {}
    public void setColor(int c) {}
    public void setStrokeWidth(float w) {}
    public void setStyle(Style s) {}
    public void setTextSize(float s) { textSize = s; }
    public float measureText(String text) { return text.length() * textSize / 2f; }
    public int breakText(String text, boolean forward, float width, float[] measuredWidth) {
        return Math.max(0, Math.min(text.length(), (int) (width / (textSize / 2f))));
    }
    public void setTextAlign(Align a) {}
    public void setTypeface(Typeface t) {}
    public Shader setShader(Shader s) { return s; }
}
""",
    "android/graphics/Canvas.java": """
package android.graphics;
public class Canvas {
    public int save() { return 1; }
    public void scale(float sx, float sy) {}
    public void translate(float dx, float dy) {}
    public void drawColor(int c) {}
    public void restoreToCount(int n) {}
    public void drawRect(float l, float t, float r, float b, Paint p) {}
    public void drawRoundRect(RectF r, float rx, float ry, Paint p) {}
    public void drawRoundRect(float l, float t, float r, float b, float rx, float ry, Paint p) {}
    public void drawCircle(float cx, float cy, float r, Paint p) {}
    public void drawBitmap(Bitmap b, Rect src, RectF dst, Paint p) {}
    public void drawText(String t, float x, float y, Paint p) {}
}
""",
    "android/os/Environment.java": """
package android.os;
import java.io.File;
public class Environment {
    public static final String DIRECTORY_MOVIES = "Movies";
    public static final String DIRECTORY_DOWNLOADS = "Download";
    public static File getExternalStoragePublicDirectory(String type) { return null; }
}
""",
    "android/os/Looper.java": """
package android.os;
public class Looper {
    private static final Looper MAIN = new Looper();
    public static Looper getMainLooper() { return MAIN; }
    public static Looper myLooper() { return null; }
}
""",
    "android/os/Handler.java": """
package android.os;
public class Handler {
    public Handler(Looper l) {}
    public boolean post(Runnable r) { if (r != null) r.run(); return true; }
    public boolean postDelayed(Runnable r, long ms) { return true; }
    public void removeCallbacks(Runnable r) {}
}
""",
    "android/os/SystemClock.java": """
package android.os;
public class SystemClock {
    public static long now = 10000L;
    public static long uptimeMillis() { return now; }
}
""",
    "android/util/Log.java": """
package android.util;
public class Log {
    public static int i(String tag, String msg) { return 0; }
    public static int w(String tag, String msg, Throwable tr) { return 0; }
}
""",
    "android/util/LruCache.java": """
package android.util;
import java.util.*;
public class LruCache<K, V> {
    private final int max;
    private final LinkedHashMap<K, V> map = new LinkedHashMap<>(16, 0.75f, true);
    public int evictCalls = 0;
    public int trimCalls = 0;
    public LruCache() { this(20); }
    public LruCache(int maxSize) { this.max = Math.max(1, maxSize); }
    public synchronized V put(K k, V v) {
        V prev = map.put(k, v);
        trimToSize(max);
        return prev;
    }
    public synchronized V get(K k) { return map.get(k); }
    public synchronized int size() { return map.size(); }
    public int maxSize() { return max; }
    public synchronized void trimToSize(int maxSize) {
        trimCalls++;
        int cap = Math.max(0, maxSize);
        while (map.size() > cap) {
            Iterator<K> it = map.keySet().iterator();
            if (!it.hasNext()) break;
            it.next();
            it.remove();
        }
    }
    public synchronized void evictAll() { evictCalls++; map.clear(); }
}
""",
    "android/content/res/Configuration.java": """
package android.content.res;
public class Configuration {}
""",
    "android/content/ComponentCallbacks.java": """
package android.content;
import android.content.res.Configuration;
public interface ComponentCallbacks {
    void onConfigurationChanged(Configuration newConfig);
    void onLowMemory();
}
""",
    "android/content/ComponentCallbacks2.java": """
package android.content;
public interface ComponentCallbacks2 extends ComponentCallbacks {
    int TRIM_MEMORY_RUNNING_MODERATE = 5;
    int TRIM_MEMORY_RUNNING_LOW = 10;
    int TRIM_MEMORY_RUNNING_CRITICAL = 15;
    int TRIM_MEMORY_UI_HIDDEN = 20;
    int TRIM_MEMORY_BACKGROUND = 40;
    int TRIM_MEMORY_MODERATE = 60;
    int TRIM_MEMORY_COMPLETE = 80;
    void onTrimMemory(int level);
}
""",
    "android/content/SharedPreferences.java": """
package android.content;
public interface SharedPreferences {
    interface Editor {
        Editor putBoolean(String k, boolean v);
        Editor putString(String k, String v);
        Editor remove(String k);
        void apply();
    }
    Editor edit();
    java.util.Map<String, ?> getAll();
    boolean getBoolean(String k, boolean def);
    String getString(String k, String def);
}
""",
    "android/content/pm/PackageInfo.java": """
package android.content.pm;
public class PackageInfo {
    public String versionName = "2.3p4";
}
""",
    "android/content/pm/PackageManager.java": """
package android.content.pm;
public class PackageManager {
    public PackageInfo getPackageInfo(String pkg, int flags) { return new PackageInfo(); }
}
""",
    "android/content/Context.java": """
package android.content;
import android.content.pm.PackageManager;
import java.io.File;
import java.util.*;
public class Context {
    final Map<String, Object> spMap = new HashMap<>();
    public final List<ComponentCallbacks> callbacks = new ArrayList<>();
    private final PackageManager pm = new PackageManager();
    public String getPackageName() { return "com.xupertv.ffpr.tv"; }
    public PackageManager getPackageManager() { return pm; }
    public Context getApplicationContext() { return this; }
    public void registerComponentCallbacks(ComponentCallbacks cb) { if (cb != null) callbacks.add(cb); }
    public File getCacheDir() { return null; }
    public File getFilesDir() { return null; }
    public File getExternalFilesDir(String type) { return null; }
    public android.content.res.AssetManager getAssets() { return new android.content.res.AssetManager(); }
    public SharedPreferences getSharedPreferences(String name, int mode) {
        return new SharedPreferences() {
            public Map<String, ?> getAll() { return new HashMap<>(spMap); }
            public Editor edit() {
                return new Editor() {
                    public Editor putBoolean(String k, boolean v) { spMap.put(k, v); return this; }
                    public Editor putString(String k, String v) { spMap.put(k, v); return this; }
                    public Editor remove(String k) { spMap.remove(k); return this; }
                    public void apply() {}
                };
            }
            public boolean getBoolean(String k, boolean def) {
                Object o = spMap.get(k);
                return o instanceof Boolean ? (Boolean) o : def;
            }
            public String getString(String k, String def) {
                Object o = spMap.get(k);
                return o instanceof String ? (String) o : def;
            }
        };
    }
}
""",
    "android/content/res/AssetManager.java": """
package android.content.res;
public class AssetManager {
    public java.io.InputStream open(String name) throws java.io.IOException {
        throw new java.io.FileNotFoundException(name);
    }
}
""",
    "android/view/KeyEvent.java": """
package android.view;
public class KeyEvent {
    public static final int ACTION_DOWN = 0;
    public static final int KEYCODE_HOME = 3;
    public static final int KEYCODE_MENU = 82;
    public static final int KEYCODE_DPAD_CENTER = 23;
    public static final int KEYCODE_VOLUME_UP = 24;
    public static final int KEYCODE_VOLUME_DOWN = 25;
    public static final int KEYCODE_VOLUME_MUTE = 164;
    public static final int KEYCODE_ENTER = 66;
    public static final int KEYCODE_NUMPAD_ENTER = 160;
    public static final int KEYCODE_BACK = 4;
    public static final int KEYCODE_ESCAPE = 111;
    public static final int KEYCODE_DPAD_LEFT = 21;
    public static final int KEYCODE_DPAD_RIGHT = 22;
    public static final int KEYCODE_DPAD_UP = 19;
    public static final int KEYCODE_DPAD_DOWN = 20;
    public static final int KEYCODE_SEARCH = 84;
    public static final int KEYCODE_MEDIA_PLAY_PAUSE = 85;
    public static final int KEYCODE_MEDIA_REWIND = 89;
    public static final int KEYCODE_MEDIA_FAST_FORWARD = 90;
    public static final int KEYCODE_MEDIA_PLAY = 126;
    public static final int KEYCODE_MEDIA_PAUSE = 127;
    public static final int KEYCODE_INFO = 165;
    public static final int KEYCODE_CHANNEL_UP = 166;
    public static final int KEYCODE_CHANNEL_DOWN = 167;
    public static final int KEYCODE_0 = 7;
    public static final int KEYCODE_9 = 16;
    public static final int KEYCODE_DEL = 67;
    private final int action, code, repeat;
    public KeyEvent(int action, int code) { this(action, code, 0); }
    public KeyEvent(int action, int code, int repeat) { this.action = action; this.code = code; this.repeat = repeat; }
    public int getKeyCode() { return code; }
    public int getAction() { return action; }
    public int getRepeatCount() { return repeat; }
    public long getEventTime() { return 1000L; }
    public long getDownTime() { return 1000L; }
}
""",
    "android/view/ViewParent.java": """
package android.view;
public interface ViewParent {}
""",
    "android/view/View.java": """
package android.view;
import android.content.Context;
public class View {
    public int invalidations = 0;
    public float tx = 0f;
    public float alpha = 1f;
    public ViewParent parent;
    private final Context ctx = new Context();
    public View(Context c) {}
    public Context getContext() { return ctx; }
    public void invalidate() { invalidations++; }
    public void postInvalidateOnAnimation() { invalidations++; }
    public boolean post(Runnable r) { if (r != null) r.run(); return true; }
    public int getWidth() { return 1280; }
    public int getHeight() { return 720; }
    public void setScaleX(float v) {}
    public void setScaleY(float v) {}
    public void setTranslationX(float v) { tx = v; }
    public void setTranslationY(float v) {}
    public void setAlpha(float v) { alpha = v; }
    public ViewParent getParent() { return parent; }
    public void setSystemUiVisibility(int v) {}
    protected void onDraw(android.graphics.Canvas c) {}
}
""",
    "android/view/ViewGroup.java": """
package android.view;
import android.content.Context;
public class ViewGroup extends View implements ViewParent {
    public ViewGroup(Context c) { super(c); }
    public void removeView(View v) { if (v != null && v.parent == this) v.parent = null; }
}
""",
    "android/widget/FrameLayout.java": """
package android.widget;
import android.content.Context;
import android.view.ViewGroup;
public class FrameLayout extends ViewGroup {
    public FrameLayout(Context c) { super(c); }
}
""",
    "org/json/JSONArray.java": """
package org.json;
import java.util.*;
public class JSONArray {
    final List<Object> list = new ArrayList<>();
    public JSONArray() {}
    public JSONArray(String raw) {
        Object parsed = JSONObject.parseVal(raw, new int[]{0});
        if (!(parsed instanceof JSONArray)) throw new RuntimeException("Bad JSONArray");
        list.addAll(((JSONArray) parsed).list);
    }
    public int length() { return list.size(); }
    public Object opt(int i) { return i >= 0 && i < list.size() ? list.get(i) : null; }
    public JSONObject optJSONObject(int i) {
        if (i < 0 || i >= list.size()) return null;
        Object o = list.get(i);
        return o instanceof JSONObject ? (JSONObject) o : null;
    }
    public String optString(int i) {
        if (i < 0 || i >= list.size()) return "";
        Object o = list.get(i);
        return o == null ? "" : String.valueOf(o);
    }
    public JSONArray put(Object o) { list.add(o); return this; }
    public Object remove(int i) { return (i >= 0 && i < list.size()) ? list.remove(i) : null; }
    public String toString() {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) sb.append(',');
            sb.append(JSONObject.encodeVal(list.get(i)));
        }
        return sb.append(']').toString();
    }
}
""",
    "org/json/JSONObject.java": """
package org.json;
import java.util.*;
public class JSONObject {
    final Map<String, Object> map = new LinkedHashMap<>();
    public JSONObject() {}
    public JSONObject(String raw) {
        Object parsed = parseVal(raw, new int[]{0});
        if (!(parsed instanceof JSONObject)) throw new RuntimeException("Bad JSONObject");
        map.putAll(((JSONObject) parsed).map);
    }
    static void skipWs(String s, int[] p) {
        while (p[0] < s.length() && Character.isWhitespace(s.charAt(p[0]))) p[0]++;
    }
    static String parseStr(String s, int[] p) {
        if (p[0] >= s.length() || s.charAt(p[0]) != '"') throw new RuntimeException("Expected string");
        p[0]++;
        StringBuilder sb = new StringBuilder();
        while (p[0] < s.length()) {
            char c = s.charAt(p[0]++);
            if (c == '"') return sb.toString();
            if (c == '\\\\' && p[0] < s.length()) {
                char n = s.charAt(p[0]++);
                if (n == 'n') sb.append('\\n');
                else if (n == 'r') sb.append('\\r');
                else if (n == 't') sb.append('\\t');
                else sb.append(n);
            } else sb.append(c);
        }
        throw new RuntimeException("Unterminated string");
    }
    static Object parseVal(String s, int[] p) {
        if (s == null) throw new RuntimeException("null");
        skipWs(s, p);
        if (p[0] >= s.length()) throw new RuntimeException("EOF");
        char c = s.charAt(p[0]);
        if (c == '{') {
            p[0]++;
            JSONObject obj = new JSONObject();
            skipWs(s, p);
            if (p[0] < s.length() && s.charAt(p[0]) == '}') { p[0]++; return obj; }
            while (true) {
                skipWs(s, p);
                String k = parseStr(s, p);
                skipWs(s, p);
                if (p[0] >= s.length() || s.charAt(p[0]++) != ':') throw new RuntimeException("Expected :");
                Object v = parseVal(s, p);
                obj.map.put(k, v);
                skipWs(s, p);
                if (p[0] >= s.length()) throw new RuntimeException("EOF");
                char sep = s.charAt(p[0]++);
                if (sep == '}') return obj;
                if (sep != ',') throw new RuntimeException("Expected ,");
            }
        }
        if (c == '[') {
            p[0]++;
            JSONArray arr = new JSONArray();
            skipWs(s, p);
            if (p[0] < s.length() && s.charAt(p[0]) == ']') { p[0]++; return arr; }
            while (true) {
                arr.list.add(parseVal(s, p));
                skipWs(s, p);
                if (p[0] >= s.length()) throw new RuntimeException("EOF");
                char sep = s.charAt(p[0]++);
                if (sep == ']') return arr;
                if (sep != ',') throw new RuntimeException("Expected ,");
            }
        }
        if (c == '"') return parseStr(s, p);
        int start = p[0];
        while (p[0] < s.length() && " ,}]\\r\\n\\t".indexOf(s.charAt(p[0])) < 0) p[0]++;
        String tok = s.substring(start, p[0]);
        if ("true".equals(tok)) return Boolean.TRUE;
        if ("false".equals(tok)) return Boolean.FALSE;
        if ("null".equals(tok)) return null;
        if (tok.contains(".")) return Double.valueOf(tok);
        return Long.valueOf(tok);
    }
    static String encodeVal(Object v) {
        if (v == null) return "null";
        if (v instanceof Boolean || v instanceof Number || v instanceof JSONObject || v instanceof JSONArray) return String.valueOf(v);
        return '"' + String.valueOf(v).replace("\\\\", "\\\\\\\\").replace("\\"", "\\\\\\"") + '"';
    }
    public int length() { return map.size(); }
    public boolean has(String k) { return map.containsKey(k); }
    public JSONObject put(String k, Object v) { map.put(k, v); return this; }
    public String optString(String k) { return optString(k, ""); }
    public String optString(String k, String def) {
        Object o = map.get(k);
        return o == null ? def : String.valueOf(o);
    }
    public boolean optBoolean(String k) { return optBoolean(k, false); }
    public boolean optBoolean(String k, boolean def) {
        Object o = map.get(k);
        return o instanceof Boolean ? (Boolean) o : def;
    }
    public int optInt(String k) {
        return optInt(k, 0);
    }
    public int optInt(String k, int def) {
        Object o = map.get(k);
        return o instanceof Number ? ((Number) o).intValue() : def;
    }
    public long optLong(String k) {
        Object o = map.get(k);
        return o instanceof Number ? ((Number) o).longValue() : 0L;
    }
    public double optDouble(String k, double def) {
        Object o = map.get(k);
        return o instanceof Number ? ((Number) o).doubleValue() : def;
    }
    public JSONArray optJSONArray(String k) {
        Object o = map.get(k);
        return o instanceof JSONArray ? (JSONArray) o : null;
    }
    public JSONObject optJSONObject(String k) {
        Object o = map.get(k);
        return o instanceof JSONObject ? (JSONObject) o : null;
    }
    public String toString() {
        StringBuilder sb = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<String, Object> e : map.entrySet()) {
            if (!first) sb.append(',');
            first = false;
            sb.append(encodeVal(e.getKey())).append(':').append(encodeVal(e.getValue()));
        }
        return sb.append('}').toString();
    }
}
""",
}

MOCK_DATA = """
package rd;
public class Data {
    public static String[][] list() {
        return new String[][] {
            { "87871000000001", "Canal Uno", "https://cdn.example.com/ch1/old.m3u8", "CanalUno.do@HD", "https://img.example.com/1.png" },
            { "87871000000002", "Canal Dos", "https://cdn.example.com/ch2/old.m3u8", "CanalDos.do@SD", "https://img.example.com/2.png" },
            { "87871000000003", "Canal Tres", "https://other.example.com/ch3/old.m3u8", "CanalTres.do@HD", "https://img.example.com/3.png" }
        };
    }
}
"""

SUITE_FEEDS = """
package rd;
import java.io.*;
import java.nio.file.Files;
import org.json.*;

public class SuiteFeeds {
    public static void run() throws Exception {
        Feeds.next = System.currentTimeMillis() + 60_000L;

        JSONArray arr = new JSONArray();
        arr.put(new JSONObject().put("stream_id", "10001").put("name", "ESPN HD"));
        arr.put(new JSONObject().put("stream_id", "87871000000002").put("name", "ExistingOld"));
        arr.put(new JSONObject().put("stream_id", "87871999999999").put("name", "RD: FF DeadChannel"));
        Feeds.mergeKind("movie", arr);
        assert arr.length() == 3;
        Feeds.mergeKind("live", arr);
        assert arr.length() == 4;
        assert "10001".equals(arr.optJSONObject(0).optString("stream_id"));
        assert "RD: FF Canal Uno".equals(arr.optJSONObject(1).optString("name"));
        assert "79147".equals(arr.optJSONObject(1).optString("category_id"));
        assert "RD: FF Canal Dos".equals(arr.optJSONObject(2).optString("name"));
        assert "RD: FF Canal Tres".equals(arr.optJSONObject(3).optString("name"));

        // Sincronización automática del caché en disco tras actualización en sitio
        File syncCache = Files.createTempDirectory("feeds_sync_cache").toFile();
        File syncFiles = Files.createTempDirectory("feeds_sync_files").toFile();
        try {
            File catDir = new File(syncFiles, "catalog");
            catDir.mkdirs();
            File liveFile = new File(catDir, Feeds.LIVE_CACHE_FILE);
            JSONArray stale = new JSONArray();
            stale.put(new JSONObject().put("stream_id", "10001").put("name", "ESPN HD"));
            stale.put(new JSONObject().put("stream_id", "87871999999999").put("name", "RD: FF DeadChannel"));
            Feeds.writeAtomicText(liveFile, stale.toString());
            assert Feeds.syncCatalogFiles(syncCache, syncFiles);
            assert !Feeds.syncCatalogFiles(syncCache, syncFiles);
            StringBuilder synced = new StringBuilder();
            try (BufferedReader br = new BufferedReader(new InputStreamReader(new java.io.FileInputStream(liveFile), "UTF-8"))) {
                String ln;
                while ((ln = br.readLine()) != null) synced.append(ln);
            }
            JSONArray reloaded = new JSONArray(synced.toString());
            assert reloaded.length() == 4;
            assert "10001".equals(reloaded.optJSONObject(0).optString("stream_id"));
            assert "RD: FF Canal Uno".equals(reloaded.optJSONObject(1).optString("name"));
        } finally {
            for (File f : syncCache.listFiles()) f.delete();
            syncCache.delete();
            File catDir = new File(syncFiles, "catalog");
            if (catDir.isDirectory()) {
                for (File f : catDir.listFiles()) f.delete();
                catDir.delete();
            }
            syncFiles.delete();
        }

        assert Feeds.url("movie", "87871000000001") == null;
        assert Feeds.url("live", "99999000000001") == null;
        assert "https://cdn.example.com/ch1/old.m3u8".equals(Feeds.url("live", "87871000000001"));

        String m3u = String.join("\\n",
            "#EXTM3U",
            "#EXTINF:-1 tvg-id=\\"CanalUno.do@HD\\",Canal Uno",
            "https://cdn.example.com/ch1/new.m3u8",
            "#EXTINF:-1 tvg-id=\\"CanalDos.do@SD\\",Canal Dos",
            "https://evil.example.net/ch2/hijack.m3u8",
            "#EXTINF:-1 tvg-id=\\"CanalDos.do@SD\\",Canal Dos",
            "https://cdn.example.com/ch2/new.m3u8?token=abc",
            "#EXTINF:-1 tvg-id=\\"CanalDos.do@SD\\" [Geo-blocked],Canal Dos",
            "https://cdn.example.com/ch2/geo.m3u8",
            "#EXTINF:-1 tvg-id=\\"CanalDos.do@SD\\",Canal Dos",
            "https://cdn.example.com/bad uri with spaces.m3u8",
            "#EXTINF:-1 tvg-id=\\"CanalTres.do@HD\\",Canal Tres",
            "https://other.example.com/ch3/new.m3u8"
        );
        Feeds.update(new BufferedReader(new StringReader(m3u)));
        assert "https://cdn.example.com/ch1/new.m3u8".equals(Feeds.urls.get("87871000000001"));
        assert "https://cdn.example.com/ch2/old.m3u8".equals(Feeds.urls.get("87871000000002"));
        assert "https://other.example.com/ch3/new.m3u8".equals(Feeds.urls.get("87871000000003"));

        Feeds.failures = 0;
        Feeds.refreshing = true;
        Feeds.finishRefresh(false, 1_000_000L);
        assert !Feeds.refreshing && Feeds.failures == 1 && Feeds.next == 1_000_000L + 120_000L;
        Feeds.finishRefresh(false, 2_000_000L);
        assert Feeds.failures == 2 && Feeds.next == 2_000_000L + 300_000L;
        Feeds.finishRefresh(false, 3_000_000L);
        assert Feeds.failures == 3 && Feeds.next == 3_000_000L + 900_000L;
        Feeds.finishRefresh(false, 4_000_000L);
        assert Feeds.failures == 4 && Feeds.next == 4_000_000L + 900_000L;
        Feeds.finishRefresh(true, 5_000_000L);
        assert Feeds.failures == 0 && Feeds.next == 5_000_000L + 43_200_000L;

        File tmpDir = Files.createTempDirectory("feeds_cache_test").toFile();
        try {
            String cachedM3u = "#EXTM3U\\n#EXTINF:-1 tvg-id=\\"CanalDos.do@SD\\",Canal Dos\\nhttps://cdn.example.com/ch2/cached.m3u8\\n";
            Feeds.saveCache(tmpDir, cachedM3u);
            File cacheFile = new File(tmpDir, Feeds.CACHE_FILE);
            assert cacheFile.isFile() && !new File(tmpDir, Feeds.CACHE_FILE + ".tmp").exists();

            Feeds.next = 0;
            Feeds.lastNetworkSuccess = 0;
            Feeds.loadCache(tmpDir);
            assert "https://cdn.example.com/ch2/cached.m3u8".equals(Feeds.urls.get("87871000000002"));
            assert Feeds.next > System.currentTimeMillis();

            Feeds.urls.put("87871000000002", "https://cdn.example.com/ch2/old.m3u8");
            cacheFile.setLastModified(System.currentTimeMillis() - Feeds.SUCCESS_TTL_MS - 60_000L);
            Feeds.next = 0;
            Feeds.loadCache(tmpDir);
            assert "https://cdn.example.com/ch2/cached.m3u8".equals(Feeds.urls.get("87871000000002"));
            assert Feeds.next == 0;
        } finally {
            for (File f : tmpDir.listFiles()) f.delete();
            tmpDir.delete();
        }
    }
}
"""

SUITE_TV = """
package com.xupertv.plus.tv;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.view.KeyEvent;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpServer;
import java.io.*;
import java.net.InetSocketAddress;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.zip.GZIPOutputStream;
import org.json.*;

class MockItem extends TvItem {
    String kind, name, key, poster, id = "", seriesId = "", category = "", quality = "", originalName = "";
    boolean episode, completed;
    int season, number, year;
    double duration, position;
    MockItem(String k, String n, String keyVal) { kind = k; name = n; key = keyVal; id = keyVal; }
    MockItem(String k, String n, String keyVal, boolean ep, int s, int num) {
        kind = k; name = n; key = keyVal; id = keyVal; episode = ep; season = s; number = num;
    }
    String getKind() { return kind; }
    String getName() { return name; }
    String getKey() { return key; }
    String getPoster() { return poster; }
    String getId() { return id; }
    String getSeriesId() { return seriesId; }
    boolean getEpisode() { return episode; }
    String getCategory() { return category; }
    String getQuality() { return quality; }
    String getOriginalName() { return originalName; }
    int getSeason() { return season; }
    int getNumber() { return number; }
    int getYear() { return year; }
    double getDuration() { return duration; }
    double getPosition() { return position; }
    boolean getCompleted() { return completed; }
}

class MockCtrl extends NativeTvController {
    TvItem detail, player, slot0, slot1;
    String modal = "", trailerId = "", state = "playing", sportsError = "";
    JSONObject prefs, meta, download;
    boolean multiActive = false;
    boolean detailLoading = false;
    int audioSlot = 0;
    double pos = 10.0, dur = 120.0;
    List<JSONObject> events = new ArrayList<>();
    List<String> controlCalls = Collections.synchronizedList(new ArrayList<String>());
    List<TvItem> recentLive = new ArrayList<>();
    List<TvItem> favLive = new ArrayList<>();
    List<TvItem> histItems = new ArrayList<>();
    HashSet<String> favKeys = new HashSet<>();
    List<String> settingCalls = new ArrayList<>();
    List<String> tunedCalls = new ArrayList<>();
    List<String> probeCalls = new ArrayList<>();
    List<String> playedCalls = new ArrayList<>();
    List<String> modalCalls = new ArrayList<>();
    List<String> hiddenKeys = new ArrayList<>();
    List<Integer> recordCalls = new ArrayList<>();
    List<Boolean> chromeCalls = new ArrayList<>();
    List<String> routeCalls = new ArrayList<>();
    List<String> profileCalls = new ArrayList<>();
    List<String> parentalCalls = new ArrayList<>();
    List<String> pinCalls = new ArrayList<>();
    List<String> unlockCalls = new ArrayList<>();
    List<String> recordingCalls = new ArrayList<>();
    List<String> trailerCalls = new ArrayList<>();
    String diagnostics = "", catalogMessage = "", sportsActiveTitle = "";
    boolean catalogReady = true;
    int networkTestCalls = 0;
    JSONObject server, account, playback, modalData;
    Map<String, List<JSONObject>> categoriesMap = new HashMap<>();
    Map<String, List<TvItem>> catalogsMap = new HashMap<>();
    List<TvItem> signalsList = new ArrayList<>();
    List<JSONObject> recordsList = new ArrayList<>();
    int logoutCalls = 0;
    List<TvItem> episodes = new ArrayList<>();
    int nextSeconds = 0;
    MainActivity host = new MainActivity() {
        public Object dispatch(String action, JSONObject payload) {
            controlCalls.add("dispatch:" + action);
            if ("download-cancel".equals(action)) return new JSONObject().put("running", false);
            if ("download-status".equals(action)) return download == null ? new JSONObject() : download;
            return Boolean.TRUE;
        }
    };

    void back() {}
    MainActivity getHost() { return host; }
    TvItem getDetail() { return detail; }
    boolean getDetailLoading() { return detailLoading; }
    TvItem getPlayer() { return player; }
    String getModal() { return modal; }
    String getTrailerId() { return trailerId; }
    JSONObject getPrefs() { return prefs; }
    JSONObject getMetadata() { return meta; }
    void setModal(String k) { modal = k == null ? "" : k; modalCalls.add(k); }
    void setModalData(JSONObject j) { modalData = j; }
    void setRoute(String s) { routeCalls.add(s); }
    void setting(String k, Object v) {
        settingCalls.add(k + "=" + v);
        if (prefs != null) prefs.put(k, v);
    }
    void navigate(String s) {}
    void openMultiScreen(TvItem t) {}
    void reloadLibrary() {}
    List<JSONObject> getSportsEvents() { return events; }
    List<JSONObject> getSportsChannels() { return Collections.emptyList(); }
    List<JSONObject> getSportsChannelGroups() { return Collections.emptyList(); }
    boolean getSportsLoading() { return false; }
    boolean getSportsChannelsLoading() { return false; }
    String getSportsError() { return sportsError; }
    void ensureSportsCatalog(boolean f, boolean s) {}
    void openSportsEvent(JSONObject j) {}
    void openSportsChannel(JSONObject j) {}
    void loadSportsChannelGroup(JSONObject j, boolean f) {}
    List<JSONObject> getRecords() { return recordsList; }
    void recording(String a, JSONObject j) { recordingCalls.add(a + ":" + (j == null ? "" : j.optString("title"))); }
    void random(String s, boolean b) {}
    void playRandomEpisodeOfSeries(TvItem t) {}
    List<TvItem> getEpisodes() { return episodes; }
    int getNextSeconds() { return nextSeconds; }
    void play(TvItem t, boolean a, boolean b) {
        if (t != null) {
            player = t;
            playedCalls.add(t.getKey());
        }
    }
    void setNotice(String s) { controlCalls.add("notice:" + s); }
    JSONObject getDownload() { return download; }
    void setDownload(JSONObject j) { download = j; }
    List<TvItem> randomSeriesPool() { return Collections.emptyList(); }
    void probeDownload(TvItem t) { probeCalls.add(t == null ? "" : t.getKey()); }
    void trailer(String s) { trailerCalls.add(s); }
    void control(String s, Object v) {
        controlCalls.add(s + "=" + v);
        if ("pause".equals(s) && v instanceof Boolean) state = ((Boolean) v) ? "paused" : "playing";
    }
    String getPlaybackState() { return state; }
    double getPlaybackPosition() { return pos; }
    double getPlaybackDuration() { return dur; }
    boolean getMultiActive() { return multiActive; }
    void setMultiActive(boolean b) { multiActive = b; }
    TvItem getMultiSlot0() { return slot0; }
    TvItem getMultiSlot1() { return slot1; }
    int getMultiAudioSlot() { return audioSlot; }
    void selectMultiAudio(int i) { audioSlot = i; }
    void swapMultiSlots() { TvItem tmp = slot0; slot0 = slot1; slot1 = tmp; }
    List<TvItem> recentLiveChannels() { return recentLive; }
    List<TvItem> favorites(String kind) { return "live".equals(kind) ? favLive : Collections.emptyList(); }
    List<TvItem> history() { return histItems; }
    void hide(TvItem t) { if (t != null) hiddenKeys.add(t.getKey()); }
    void logout() { logoutCalls++; }
    void record(int minutes) { recordCalls.add(minutes); }
    boolean favorite(TvItem t) { return t != null && favKeys.contains(t.getKey()); }
    void toggleFavorite(TvItem t) {
        if (t == null) return;
        if (!favKeys.add(t.getKey())) favKeys.remove(t.getKey());
    }
    void tuneMultiSlot(int slot, TvItem item) { tunedCalls.add(slot + ":" + (item == null ? "" : item.getKey())); }
    JSONObject rect() { return new JSONObject(); }
    void setPlayer(TvItem t) { player = t; }
    void setPlaybackPosition(double d) { pos = d; }
    void setPlaybackDuration(double d) { dur = d; }
    void setPlaybackState(String s) { state = s; }
    void setChrome(boolean b) { chromeCalls.add(b); }
    String getDiagnostics() { return diagnostics; }
    JSONObject getServer() { return server; }
    void testNetwork() {
        networkTestCalls++;
        modal = "network";
        diagnostics = "Servidor XUPER TV disponible · 42 ms";
    }
    boolean getCatalogReady() { return catalogReady; }
    String getCatalogMessage() { return catalogMessage; }
    JSONObject getAccount() { return account; }
    void selectProfile(JSONObject profile, String pin) {
        profileCalls.add("select:" + (profile == null ? "" : profile.optString("id")) + ":" + pin);
    }
    void profileAction(String action, String id, String name, int avatar, String pin) {
        profileCalls.add(action + ":" + id + ":" + name + ":" + avatar + ":" + pin);
    }
    void parentalEnabled(boolean enabled, String pin) {
        parentalCalls.add("enabled:" + enabled + ":" + pin);
    }
    void pin(String mode, String currentPin, String nextPin, String profileId) {
        pinCalls.add(mode + ":" + currentPin + "->" + nextPin + ":" + profileId);
    }
    void parentalBlock(TvItem item, String kind, String category, String pin) {
        parentalCalls.add("block:" + (item == null ? "" : item.getId()) + ":" + kind + ":" + category + ":" + pin);
    }
    void unlock(String pin) { unlockCalls.add(pin); }
    Map getCategories() { return categoriesMap; }
    Map getCatalogs() { return catalogsMap; }
    JSONObject getPlayback() { return playback; }
    List<TvItem> getSignals() { return signalsList; }
    List<JSONObject> getSportsActiveStreams() { return Collections.emptyList(); }
    String getSportsActiveTitle() { return sportsActiveTitle; }
    void playSportsItem(TvItem item, boolean force) { play(item, false, false); }
    JSONObject getModalData() { return modalData; }
}

class MockCinema extends Cinema {
    List<String> drawnTexts = new ArrayList<>();
    int boxCalls = 0;
    int barCalls = 0;
    float lastBarX, lastBarY, lastBarW;
    int prepareQueryCalls = 0;
    int gridDrawCalls = 0;
    int resultCount = 0;
    List<TvItem> mockList = Collections.emptyList();
    MockCinema(MockCtrl ctrl) { this.c = ctrl; this.page = "home"; this.query = ""; this.cache = new android.util.LruCache(); }
    TvItem item() { return null; }
    List<TvItem> list() { return mockList; }
    void brand() {}
    void sidebar() {}
    void detail() {}
    void gridDraw() { gridDrawCalls++; }
    void prepareQuery() { prepareQueryCalls++; }
    int count() { return resultCount; }
    String mode() { return page; }
    void tile(TvItem t, int x, int y, int w, int h, boolean focus) {}
    void title(String s, float x, float y, float w, float size) { drawnTexts.add(s); }
    void text(String s, float x, float y, float size, int color, float w, boolean bold) { drawnTexts.add(s); }
    void button(String s, int l, int top, int w, boolean f) { drawnTexts.add(s); }
    void box(float l, float y, float w, float h, int col, float radius) { boxCalls++; }
    void bar(TvItem t, float x, float y, float w) { barCalls++; lastBarX = x; lastBarY = y; lastBarW = w; }
    void fade(float x, float y, float w, float h, int a, int b, boolean vertical) {}
    void pic(String url, float x, float y, float w, float h, boolean fit) {}
    void plot(String s, int x, int y, int width) {}
    String profile() { return "Test"; }
}

public class SuiteTv {
    static byte[] gzip(String text) throws Exception {
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        try (GZIPOutputStream gz = new GZIPOutputStream(bos)) { gz.write(text.getBytes("UTF-8")); }
        return bos.toByteArray();
    }

    static String fmt(long ms) {
        SimpleDateFormat df = new SimpleDateFormat("yyyyMMddHHmmss Z", Locale.US);
        df.setTimeZone(TimeZone.getTimeZone("UTC"));
        return df.format(new Date(ms));
    }

    static void testPanels() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        MockCinema v = new MockCinema(ctrl);
        Canvas canvas = new Canvas();

        ctrl.player = new MockItem("movie", "Película", "m1");
        Panels.update(v);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        int inv = v.invalidations;
        ctrl.pos = 10.3; Panels.update(v);
        ctrl.pos = 10.9; Panels.update(v);
        assert v.invalidations == inv;
        ctrl.pos = 11.0; Panels.update(v);
        assert v.invalidations == inv + 1;
        ctrl.state = "paused"; Panels.update(v);
        assert v.invalidations == inv + 2;
        Panels.update(v);
        assert v.invalidations == inv + 2;

        ctrl.multiActive = true;
        ctrl.slot0 = new MockItem("live", null, "c1");
        ctrl.slot1 = null;
        Panels.update(v);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        int invMulti = v.invalidations;
        Panels.update(v);
        assert v.invalidations == invMulti;
        ctrl.audioSlot = 1;
        Panels.update(v);
        assert v.invalidations == invMulti + 1;
        assert Panels.draw(v, canvas);

        ctrl.multiActive = false;
        ctrl.player = null;
        Panels.of(v).controls(v);

        // Teclas multimedia dedicadas en reproducción individual
        ctrl.multiActive = false;
        ctrl.player = new MockItem("movie", "Película", "m1");
        ctrl.state = "playing";
        ctrl.pos = 25.0;
        ctrl.dur = 120.0;
        ctrl.controlCalls.clear();
        Panels.of(v).hud = false;
        Panels.of(v).until = 0;

        // Play/Pause alterna pausa y muestra banner breve sin abrir HUD completo
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE));
        assert "paused".equals(ctrl.state) && !Panels.of(v).hud && Panels.of(v).until > 0;
        // Repetición de Play/Pause debe ignorarse
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE, 1));
        assert "paused".equals(ctrl.state);
        // Play explícito y Pause explícito
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY));
        assert "playing".equals(ctrl.state);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PAUSE));
        assert "paused".equals(ctrl.state);

        // Info abre y cierra el HUD igual que Menú
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_INFO));
        assert Panels.of(v).hud;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_INFO));
        assert !Panels.of(v).hud;

        // Fast Forward y Rewind envían seek ±10s en VOD y cierran HUD
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_INFO));
        assert Panels.of(v).hud;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_FAST_FORWARD));
        assert !Panels.of(v).hud && ctrl.controlCalls.contains("seek=35.0");
        ctrl.pos = 4.0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_REWIND));
        assert ctrl.controlCalls.contains("seek=0.0");

        // En TV en vivo (dur == 0), FF/RW no interceptan
        ctrl.dur = 0.0;
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_FAST_FORWARD));
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_REWIND));
        ctrl.dur = 120.0;

        // En Multivista: sin HUD no pinta cabecera duplicada; con INFO abre HUD de 5 botones ("Ver en grande") y selector de canal
        ctrl.multiActive = true;
        ctrl.audioSlot = 0;
        ctrl.slot0 = new MockItem("live", "Canal A", "chA");
        ctrl.slot1 = new MockItem("live", "Canal B", "chB");
        ctrl.recentLive.clear();
        ctrl.favLive.clear();
        ctrl.tunedCalls.clear();
        ctrl.playedCalls.clear();
        ctrl.recentLive.add(ctrl.slot0);
        ctrl.recentLive.add(ctrl.slot1);
        ctrl.favLive.add(new MockItem("live", "Canal B", "chB")); // duplicado -> deduplicar
        ctrl.favLive.add(new MockItem("live", "Canal C", "chC"));
        Panels.update(v);
        assert !Panels.of(v).hud && !Panels.draw(v, canvas); // sin cabecera duplicada en Multivista
        Panels.of(v).multiPicker = false;
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE));
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_FAST_FORWARD));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_INFO));
        assert Panels.of(v).hud;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert v.drawnTexts.contains("Ver en grande") && v.drawnTexts.contains("Cambiar canal");
        // Mover al 4º botón ("Cambiar canal", índice 3) y pulsar OK
        for (int s = 0; s < 3; s++) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).action == 3;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert Panels.of(v).multiPicker && Panels.of(v).multiChannels.size() == 3;
        assert Panels.draw(v, canvas);
        // Elegir Pantalla 2 (derecha), bajar a Canal C (2 veces abajo) y sintonizar (OK)
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).multiTarget == 1;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.tunedCalls.contains("1:chC") && !Panels.of(v).multiPicker && !Panels.of(v).hud;
        // Probar 5º botón ("Ver en grande", índice 4) -> sale de Multivista y reproduce ranura activa
        ctrl.audioSlot = 1;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_INFO));
        for (int s = 0; s < 4; s++) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).action == 4;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !ctrl.multiActive && ctrl.playedCalls.contains("chB") && !Panels.of(v).hud;

        // Reproductor VOD oculta chrome nativo al iniciar y al abrir HUD; Live HUD muestra EN VIVO sin barra de búfer HLS
        ctrl.chromeCalls.clear();
        ctrl.player = new MockItem("movie", "Peli Chrome", "mov-ch");
        ctrl.dur = 5400.0;
        ctrl.pos = 120.0;
        Panels.update(v);
        assert ctrl.chromeCalls.contains(Boolean.FALSE);
        ctrl.chromeCalls.clear();
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        assert Panels.of(v).hud && ctrl.chromeCalls.contains(Boolean.FALSE);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));

        ctrl.player = new MockItem("live", "RD: FF Antena 7 HD", "live-hud-check");
        ctrl.dur = 23.0; // ventana de búfer HLS que NO debe mostrarse como duración VOD
        ctrl.pos = 2.0;
        Panels.update(v);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert v.drawnTexts.contains("EN VIVO") && !v.drawnTexts.contains("0:00:02  /  0:00:23");
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));

        // Zapping rápido en TV en vivo (CH+/CH- y DPAD UP/DOWN con HUD oculto) + mini-banner EPG
        MockItem z1 = new MockItem("live", "RD: FF Antena 7 HD", "z1");
        MockItem z2 = new MockItem("live", "RD: FF Color Vision", "z2");
        MockItem z3 = new MockItem("live", "RD: FF Telemicro", "z3");
        ctrl.favLive.clear();
        ctrl.recentLive.clear();
        v.rd = new ArrayList<TvItem>(Arrays.<TvItem>asList(z1, z2, z3));
        v.guide = new Guide();
        long nowWall = System.currentTimeMillis();
        v.guide.slots.put("colorvision", Collections.singletonList(new Guide.Show("Noticiero 9", nowWall - 600000L, nowWall + 1800000L)));
        ctrl.player = z1;
        ctrl.dur = 0.0;
        ctrl.playedCalls.clear();
        android.os.SystemClock.now = 60000L;
        Panels.update(v);
        assert Panels.of(v).zapBanner && "1 / 3".equals(Panels.of(v).zapCounter);

        // CH+ cambia de z1 -> z2 y muestra programa EPG
        android.os.SystemClock.now = 60400L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_CHANNEL_UP));
        assert "z2".equals(ctrl.player.getKey()) && Panels.of(v).zapBanner;
        assert "Noticiero 9".equals(Panels.of(v).zapProgram) && "2 / 3".equals(Panels.of(v).zapCounter);
        assert Panels.draw(v, canvas);

        // Debounce de 250ms ignora pulsación inmediata sin cambiar canal
        android.os.SystemClock.now = 60500L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_UP));
        assert "z2".equals(ctrl.player.getKey());

        // DPAD_DOWN tras pasar el debounce regresa a z1; CH- otra vez envuelve a z3
        android.os.SystemClock.now = 60800L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert "z1".equals(ctrl.player.getKey());
        android.os.SystemClock.now = 61100L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_CHANNEL_DOWN));
        assert "z3".equals(ctrl.player.getKey());

        // En película VOD (no live), DPAD_UP con HUD oculto NO hace zapping (retorna false)
        ctrl.player = new MockItem("movie", "El Grinch", "mov-z");
        ctrl.dur = 6000.0;
        Panels.of(v).hud = false;
        android.os.SystemClock.now = 62000L;
        Panels.update(v);
        assert !Panels.of(v).zapBanner;
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_UP));

        // Menú rápido del reproductor: Calidad (Auto <-> 720p) y Vídeo (Fluido <-> Compatible en caliente)
        final int[] slotStarts = {0};
        MainActivity.NativeSlot liveSlot = new MainActivity.NativeSlot() {
            public double position() { return 123.0; }
            public void start() { slotStarts[0]++; }
        };
        liveSlot.input = new JSONObject().put("position", 0.0);
        ctrl.host.single = liveSlot;
        ctrl.host.ui = new android.os.Handler(android.os.Looper.getMainLooper());
        ctrl.host.qualityHeight = PlayerControls.QUALITY_AUTO;
        ctrl.prefs = new JSONObject().put("renderMode", "smooth");
        ctrl.settingCalls.clear();
        ctrl.controlCalls.clear();

        int sigBefore = Panels.hudState(ctrl);
        android.os.SystemClock.now = 63000L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        assert Panels.of(v).hud && Panels.draw(v, canvas);
        // 3 pasos a la derecha -> Calidad (índice 3)
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).action == 3;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.host.qualityHeight == 720 && !Panels.of(v).hud;
        assert Panels.hudState(ctrl) != sigBefore;

        // Reabrir HUD y 4 pasos a la derecha -> Vídeo (índice 4), cambio de motor en caliente
        android.os.SystemClock.now = 64500L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        for (int s = 0; s < 4; s++) {
            assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        }
        assert Panels.of(v).action == 4;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.settingCalls.contains("renderMode=compatible");
        assert liveSlot.software && slotStarts[0] == 1;
        assert liveSlot.input.optDouble("position", 0.0) == 123.0;

        // Cooldown de 1200ms evita doble reinicio inmediato del motor
        android.os.SystemClock.now = 64900L;
        Panels.of(v).toggleVideoEngine(v, 64900L);
        assert slotStarts[0] == 1;
        ctrl.host.single = null;

        // Siguiente episodio en series: botón #6 en HUD + aviso en los últimos 45s + descarte con Atrás
        MockItem epA1 = new MockItem("series", "Cap 1", "ep-a1", true, 1, 1);
        MockItem epA2 = new MockItem("series", "Cap 2", "ep-a2", true, 1, 2);
        MockItem epA3 = new MockItem("series", "Cap 3", "ep-a3", true, 1, 3);
        ctrl.episodes = Arrays.<TvItem>asList(epA1, epA2, epA3);
        ctrl.player = epA1;
        ctrl.state = "playing";
        ctrl.dur = 1200.0;
        ctrl.pos = 1170.0;
        ctrl.nextSeconds = 0;
        ctrl.playedCalls.clear();
        Panels.of(v).hud = false;
        android.os.SystemClock.now = 70000L;
        Panels.update(v);
        assert Panels.of(v).nextPrompt && "T1\u00b7E02 Cap 2".equals(Panels.of(v).nextEpisodeLabel);
        // Incluso tras expirar until, draw() dibuja la tarjeta de siguiente episodio
        android.os.SystemClock.now = 75000L;
        Panels.update(v);
        assert Panels.of(v).until == 0 && Panels.of(v).nextPrompt && Panels.draw(v, canvas);
        // Atrás oculta el aviso y lo recuerda como descartado para ese episodio
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_BACK));
        assert !Panels.of(v).nextPrompt && "ep-a1".equals(Panels.of(v).dismissedNextKey);
        Panels.update(v);
        assert !Panels.of(v).nextPrompt;

        // Abrir HUD y usar el 6º botón ("Siguiente ep.") lanza epA2
        android.os.SystemClock.now = 76000L;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        assert Panels.draw(v, canvas);
        for (int s = 0; s < 5; s++) {
            assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        }
        assert Panels.of(v).action == 5;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert "ep-a2".equals(ctrl.player.getKey()) && !Panels.of(v).hud;

        // En epA2: si el reproductor base ya muestra su cuenta regresiva (nextSeconds > 0), no duplicar aviso
        ctrl.pos = 1175.0;
        ctrl.nextSeconds = 15;
        android.os.SystemClock.now = 77000L;
        Panels.update(v);
        assert !Panels.of(v).nextPrompt;
        // Sin cuenta regresiva base, el aviso aparece y OK lanza epA3 directamente
        ctrl.nextSeconds = 0;
        Panels.update(v);
        assert Panels.of(v).nextPrompt;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert "ep-a3".equals(ctrl.player.getKey());
        // En el último episodio (epA3), no aparece aviso
        android.os.SystemClock.now = 78000L;
        Panels.update(v);
        assert !Panels.of(v).nextPrompt;
        ctrl.episodes = Collections.emptyList();

        // Descargas: botones según estado, reintentar, limpiar error, escaneo de archivos y reproducción local
        ctrl.player = null;
        v.page = "downloads";
        Panels.of(v).lastDownloadItem = new MockItem("movie", "Película X", "movX");
        ctrl.download = new JSONObject().put("name", "Película X").put("running", false).put("error", "Red caída");
        Panels.update(v);
        String[] errBtns = Panels.of(v).downloadButtons(ctrl.download);
        assert errBtns.length == 3 && "Reintentar".equals(errBtns[0]) && "Limpiar error".equals(errBtns[1]);
        assert Panels.draw(v, canvas);
        // OK en botón 0 ("Reintentar") llama probeDownload(lastDownloadItem)
        ctrl.probeCalls.clear();
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.probeCalls.contains("movX");
        // Derecha -> botón 1 ("Limpiar error") limpia getDownload()
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.download.optString("error").isEmpty();
        // Estado descargando muestra "Cancelar descarga"
        ctrl.download = new JSONObject().put("name", "Película X").put("running", true).put("progress", 42);
        String[] runBtns = Panels.of(v).downloadButtons(ctrl.download);
        assert runBtns.length == 3 && "Cancelar descarga".equals(runBtns[0]);
        // Escaneo de archivos completados
        assert "Mi Pelicula".equals(Panels.cleanFileTitle("Mi_Pelicula.mp4"));
        File dlDir = Files.createTempDirectory("panels_dl_test").toFile();
        try {
            File f1 = new File(dlDir, "Pelicula_Uno.mp4");
            File f2 = new File(dlDir, "ignore.txt");
            try (FileOutputStream fos = new FileOutputStream(f1)) { fos.write(new byte[1024]); }
            try (FileOutputStream fos = new FileOutputStream(f2)) { fos.write(new byte[16]); }
            List<File> scanned = Panels.scanDownloadDirs(Collections.singletonList(dlDir));
            assert scanned.size() == 1 && scanned.get(0).getName().equals("Pelicula_Uno.mp4");
            Panels.of(v).downloadedFiles = scanned;
            Panels.of(v).dlOnList = false;
            assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
            assert Panels.of(v).dlOnList;
            assert Panels.draw(v, canvas);
            ctrl.controlCalls.clear();
            assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
            assert ctrl.player != null;
            for (int w = 0; w < 200 && !ctrl.controlCalls.contains("dispatch:native-playback"); w++) Thread.sleep(10);
            assert ctrl.controlCalls.contains("dispatch:native-playback");
            ctrl.player = null;
        } finally {
            for (File f : dlDir.listFiles()) f.delete();
            dlDir.delete();
        }

        // Búsquedas recientes y teclado del sistema en página de búsqueda
        assert "".equals(SearchHistory.normalize("a"));
        assert "Matrix Reloaded".equals(SearchHistory.normalize("  Matrix   Reloaded  "));
        assert SearchHistory.parse("{corrupt").isEmpty();
        List<String> hist = Collections.emptyList();
        for (int i = 1; i <= 10; i++) hist = SearchHistory.insert(hist, "Titulo " + i);
        assert hist.size() == SearchHistory.MAX_ITEMS && "Titulo 10".equals(hist.get(0));
        hist = SearchHistory.insert(hist, "titulo 8");
        assert "titulo 8".equals(hist.get(0)) && hist.size() == SearchHistory.MAX_ITEMS;
        hist = SearchHistory.removeItem(hist, "TITULO 8");
        assert !"titulo 8".equals(hist.get(0));

        SearchHistory.clear(v.getContext());
        SearchHistory.add(v.getContext(), "Dune");
        SearchHistory.add(v.getContext(), "Interstellar");
        v.page = "search";
        v.query = "";
        v.typing = true;
        v.key = 7; // borde derecho del teclado
        v.rail = false;
        v.r = 0;
        Panels.update(v);
        assert Panels.of(v).recentSearches.size() == 2;
        assert Panels.draw(v, canvas) && v.gridDrawCalls > 0;
        // Derecha desde el borde del teclado entra al panel de recientes/teclado del sistema
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).searchPanel && !v.typing && Panels.of(v).searchIdx == 0;
        // Bajar al primer término reciente ("Interstellar") y pulsar OK
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.of(v).searchIdx == 1;
        v.prepareQueryCalls = 0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert "Interstellar".equals(v.query) && v.prepareQueryCalls == 1 && !Panels.of(v).searchPanel;
        // Limpiar query, volver a entrar, marcar Eliminar con derecha y borrar "Interstellar"
        v.query = "";
        v.typing = true;
        v.key = 32; // última fila del teclado
        Panels.update(v);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.of(v).searchPanel;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).searchDelete;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert Panels.of(v).recentSearches.size() == 1 && "Dune".equals(Panels.of(v).recentSearches.get(0));
        // Atrás devuelve foco al teclado
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_BACK));
        assert !Panels.of(v).searchPanel && v.typing;

        // Desde searchPanel (searchIdx == 0), Arriba sube al selector Películas/Series (v.r = -1)
        v.key = 7;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.of(v).searchPanel && Panels.of(v).searchIdx == 0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_UP));
        assert !Panels.of(v).searchPanel && !v.typing && v.r == -1;

        // Con texto escrito, Abajo en la última fila del teclado enfoca el botón Teclado/Voz del sistema
        v.query = "Dune";
        v.r = 0;
        v.typing = true;
        v.key = 32;
        v.resultCount = 3;
        Panels.update(v);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.of(v).searchVoiceFocus && !v.typing;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert v.drawnTexts.contains("Teclado / Voz del sistema");
        // Derecha salta a resultados, Arriba vuelve al teclado y Izquierda abre rail
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert !Panels.of(v).searchVoiceFocus && !v.typing && v.x == 0;
        v.typing = true;
        v.key = 32;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.of(v).searchVoiceFocus;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_LEFT));
        assert !Panels.of(v).searchVoiceFocus && v.rail;
        v.rail = false;

        // Memoria de posición en Más, versión dinámica, Grabaciones vacía y contador en Episodio al azar
        v.page = "more";
        Panels.update(v);
        assert "2.3p4".equals(Panels.of(v).appVersion);
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert v.drawnTexts.contains("Test    /    XUPER FF 2.3p4");
        Panels.of(v).index = 4; // Descargas
        Panels.of(v).select(v);
        assert Panels.of(v).lastMoreIndex == 4;
        v.page = "downloads";
        Panels.update(v);
        v.page = "more";
        Panels.update(v);
        assert Panels.of(v).index == 4;

        v.page = "recordings";
        Panels.update(v);
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert v.drawnTexts.contains("←   Menú     ·     Atrás   Volver");

        v.page = "random";
        Panels.update(v);
        Panels.of(v).series = Arrays.<TvItem>asList(
            new MockItem("series", "Serie 1", "s1"),
            new MockItem("series", "Serie 2", "s2")
        );
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert v.drawnTexts.contains("1 / 2");

        // Respaldo de datos: serialización, escritura atómica, validación, importación idempotente y submenú Ajustes
        JSONObject samplePrefs = new JSONObject().put("renderMode", "compatible").put("autoplay", false).put("subtitlesOff", false);
        List<TvItem> fLive = Arrays.<TvItem>asList(new MockItem("live", "Canal 1", "k1"), new MockItem("live", "Canal 2", "k2"));
        List<TvItem> fHist = Collections.<TvItem>singletonList(new MockItem("movie", "Film 1", "m9"));
        List<String> fSearch = Arrays.asList("Batman", "Dune");
        JSONObject payload = Backup.buildPayload("com.xupertv.ff22.tv", false, true, samplePrefs, fLive, Collections.<TvItem>emptyList(), Collections.<TvItem>emptyList(), fHist, fSearch, 1767052800000L);

        File bkDir = Files.createTempDirectory("backup_suite_test").toFile();
        try {
            File bkFile = new File(bkDir, Backup.FILE_NAME);
            Backup.writeAtomic(bkFile, payload.toString());
            assert bkFile.isFile() && !new File(bkDir, Backup.FILE_NAME + ".tmp").exists();
            String raw = Backup.readLimited(bkFile);
            Backup.Parsed parsed = Backup.parsePayload(raw);
            assert parsed.hasLight && !parsed.light;
            assert !parsed.hasClassic && !parsed.classic;
            assert "compatible".equals(parsed.renderMode);
            assert parsed.hasAutoplay && !parsed.autoplay;
            assert parsed.hasSubtitlesOff && !parsed.subtitlesOff;
            assert parsed.totalFavorites == 2 && parsed.favoriteKeys.contains("k1") && parsed.favoriteKeys.contains("k2");
            assert parsed.searchHistory.size() == 2 && "Batman".equals(parsed.searchHistory.get(0));

            // Aplicar respaldo: k1 ya es favorito (no debe desmarcarse), k2 no lo es (debe marcarse)
            ctrl.settingCalls.clear();
            ctrl.recentLive.clear();
            ctrl.recentLive.addAll(fLive);
            ctrl.favKeys.clear();
            ctrl.favKeys.add("k1");
            int applied = Backup.applyParsed(v.getContext(), ctrl, parsed);
            assert applied == 4 : "Expected 4 applied settings, got " + applied;
            assert !v.getContext().getSharedPreferences("ff_ui", 0).getBoolean("classic22", true);
            assert ctrl.settingCalls.contains("renderMode=compatible");
            assert ctrl.settingCalls.contains("autoplay=false");
            assert ctrl.settingCalls.contains("subtitlesOff=false");
            assert ctrl.favKeys.contains("k1") && ctrl.favKeys.contains("k2");
            assert !v.getContext().getSharedPreferences("ff_ui", 0).getBoolean("light", true);

            // Respaldo heredado con "classic22": true debe importarse sin activar Vista clásica
            String legacyJson = "{\\"schemaVersion\\":1,\\"ffUi\\":{\\"light\\":false,\\"classic22\\":true},\\"prefs\\":{\\"renderMode\\":\\"smooth\\",\\"autoplay\\":true,\\"subtitlesOff\\":true}}";
            Backup.Parsed legacyParsed = Backup.parsePayload(legacyJson);
            assert legacyParsed.hasLight && !legacyParsed.light;
            assert !legacyParsed.hasClassic && !legacyParsed.classic;
            v.getContext().getSharedPreferences("ff_ui", 0).edit().putBoolean("classic22", true).apply();
            int legacyApplied = Backup.applyParsed(v.getContext(), ctrl, legacyParsed);
            assert legacyApplied == 4;
            assert !v.getContext().getSharedPreferences("ff_ui", 0).getBoolean("classic22", true);

            // Rechazar schemaVersion incompatible y tamaño excesivo
            boolean badSchema = false;
            try { Backup.parsePayload("{\\"schemaVersion\\":99}"); } catch (Exception expected) { badSchema = true; }
            assert badSchema;

            File bigFile = new File(bkDir, "big.json");
            try (FileOutputStream fos = new FileOutputStream(bigFile)) { fos.write(new byte[Backup.MAX_BYTES + 16]); }
            boolean tooBig = false;
            try { Backup.readLimited(bigFile); } catch (IOException expected) { tooBig = true; }
            assert tooBig;
        } finally {
            for (File f : bkDir.listFiles()) f.delete();
            bkDir.delete();
        }

        // Navegar a Ajustes -> Respaldo de datos (sub == 4) y volver
        v.page = "settings";
        Panels.update(v);
        assert Panels.of(v).menu(v).length == 10 && "Respaldo de datos".equals(Panels.of(v).menu(v)[6]) && "Cerrar sesión".equals(Panels.of(v).menu(v)[8]);
        assert "TMDB".equals(Panels.of(v).menu(v)[9]);
        Panels.of(v).index = 6;
        Panels.of(v).select(v);
        assert Panels.of(v).sub == 4 && Panels.of(v).menu(v).length == 3;
        assert Panels.draw(v, canvas);
        Panels.of(v).index = 2;
        Panels.of(v).select(v);
        assert Panels.of(v).sub == 0 && Panels.of(v).index == 6;

        // Navegar a Ajustes -> Cerrar sesión (sub == 5): Cancelar y luego confirmar
        ctrl.logoutCalls = 0;
        Panels.of(v).index = 8;
        Panels.of(v).select(v);
        assert Panels.of(v).sub == 5 && Panels.of(v).menu(v).length == 2;
        assert "Cancelar".equals(Panels.of(v).menu(v)[0]) && "Cerrar sesión".equals(Panels.of(v).menu(v)[1]);
        assert Panels.draw(v, canvas);
        Panels.of(v).index = 0;
        Panels.of(v).select(v);
        assert Panels.of(v).sub == 0 && Panels.of(v).index == 8 && ctrl.logoutCalls == 0;
        Panels.of(v).select(v);
        assert Panels.of(v).sub == 5;
        Panels.of(v).index = 1;
        Panels.of(v).select(v);
        assert Panels.of(v).sub == 0 && Panels.of(v).index == 0 && ctrl.logoutCalls == 1;

        // Quitar de Continuar viendo y abrir panel Cinema "Información y reparto" en opciones de detalle
        MockItem histMovie = new MockItem("movie", "Peli Historial", "mov-h1");
        ctrl.detail = histMovie;
        ctrl.histItems.clear();
        Panels.details(v);
        assert Panels.of(v).menu(v).length == 4 && Modals.INFO_CAST.equals(Panels.of(v).menu(v)[2]);
        Panels.of(v).index = 2;
        Panels.of(v).select(v);
        assert "info-cast".equals(Panels.of(v).modals.active);
        assert !Panels.of(v).details;
        Panels.of(v).modals.close(v);
        ctrl.histItems.add(histMovie);
        Panels.details(v);
        String[] detailMenu = Panels.of(v).menu(v);
        assert detailMenu.length == 5 && "Quitar de Continuar viendo".equals(detailMenu[2]);
        assert Modals.INFO_CAST.equals(detailMenu[3]);
        ctrl.hiddenKeys.clear();
        ctrl.controlCalls.clear();
        Panels.of(v).index = 2;
        Panels.of(v).select(v);
        assert !Panels.of(v).details;
        assert ctrl.hiddenKeys.contains("mov-h1");
        assert ctrl.controlCalls.contains("notice:Quitado de Continuar viendo.");
        ctrl.histItems.clear();

        // Menú rápido de TV en vivo: 6.º botón Grabar abre setModal("record") y diálogo muestra "Grabación"
        MockItem liveRec = new MockItem("live", "RD: FF Color Vision", "live-rec");
        ctrl.player = liveRec;
        ctrl.multiActive = false;
        ctrl.dur = 0.0;
        ctrl.modal = "";
        ctrl.modalCalls.clear();
        Panels.update(v);
        Panels.of(v).hud = false;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MENU));
        assert Panels.of(v).hud;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        boolean sawRecordBtn = false;
        for (String s : v.drawnTexts) if ("Grabar".equals(s)) sawRecordBtn = true;
        assert sawRecordBtn;
        for (int step = 0; step < 5; step++) {
            assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        }
        assert Panels.of(v).action == 5;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !Panels.of(v).hud && ctrl.modalCalls.isEmpty();
        assert "record".equals(Panels.of(v).modals.active);
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        boolean sawRecHeader = false;
        for (String s : v.drawnTexts) if ("Grabar TV en vivo".equals(s)) sawRecHeader = true;
        assert sawRecHeader;
        ctrl.recordCalls.clear();
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !Panels.of(v).modals.isOpen() && ctrl.recordCalls.contains(60);
        ctrl.player = null;

        // Fuera del reproductor, INFO y teclas multimedia no interceptan
        ctrl.player = null;
        v.page = "settings";
        Panels.update(v);
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_INFO));
        assert !Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE));

        ctrl.prefs = null;
        ctrl.meta = null;
        ctrl.detail = null;
        v.page = "settings";
        Panels.update(v);
        assert Panels.draw(v, canvas);
        Panels.details(v);
        assert Panels.of(v).menu(v).length == 3;
        Panels.of(v).drawOptions(v);
        Panels.of(v).select(v);
        assert !Panels.of(v).details;
        v.page = "home";
        Panels.update(v);
        Panels.details(v);
        assert !Panels.draw(v, canvas);
        assert !Panels.of(v).details;

        v.page = "sports";
        JSONObject ev = new JSONObject();
        ev.put("title", "Partido");
        ev.put("startMs", 1735516800000L);
        ev.put("categoryLabel", "Fútbol");
        ev.put("status", "live");
        ctrl.events.add(ev);
        v.drawnTexts.clear();
        Panels.update(v);
        assert Panels.draw(v, canvas);
        boolean foundDate = false;
        for (String s : v.drawnTexts) if (s != null && s.contains("Fútbol") && s.contains("·")) foundDate = true;
        assert foundDate;
    }

    static void testGuide() throws Exception {
        // Canales dominicanos: Guide.source(...) y Guide.channel(...)
        assert "antena7".equals(Guide.source("Canal.7.de.Antena.Latina.(República.Dominicana).do"));
        assert "antena7".equals(Guide.source("Antena.Latina.do"));
        assert "antena7".equals(Guide.channel("RD: FF Antena 7"));
        assert "antena7".equals(Guide.channel("RD: FF Antena 7 HD"));
        assert "antena7".equals(Guide.channel("DO - Canal 7 Antena Latina SD"));

        assert "telesistema11".equals(Guide.source("Canal.Telesistema.11.(República.Dominicana).do"));
        assert "telesistema11".equals(Guide.channel("RD: FF Telesistema HD"));
        assert "telesistema11".equals(Guide.channel("DO - Telesistema Canal 11 HD"));

        assert "telemicro".equals(Guide.source("Canal.5.de.República.Dominicana.(Telemicro).do"));
        assert "telemicro".equals(Guide.channel("RD: FF Telemicro HD"));
        assert "telemicro".equals(Guide.channel("RD | Telemicro Canal 5 FHD"));

        assert "colorvision".equals(Guide.source("Canal.9.de.Color.Visión.(República.Dominicana).do"));
        assert "colorvision".equals(Guide.channel("RD: FF Color Vision"));
        assert "colorvision".equals(Guide.channel("DO: Color Visión Canal 9 HD"));

        assert "cdn".equals(Guide.source("Canal.37.de.República.Dominicana.(CDN).do"));
        assert "cdn".equals(Guide.channel("RD: FF CDN HD"));
        assert "cdn".equals(Guide.channel("DO - CDN 37 FHD"));
        assert "cdn".equals(Guide.channel("DO - CDN 37 Noticias HD"));

        assert "cdndeportes".equals(Guide.source("Canal.CDN.Deportes.do"));
        assert "cdndeportes".equals(Guide.channel("RD: CDN SportsMax HD"));

        assert "teleantillas".equals(Guide.source("Canal.2.de.República.Dominicana.(Teleantillas).do"));
        assert "teleantillas".equals(Guide.channel("DO: Teleantillas Canal 2 HD"));

        assert "digital15".equals(Guide.source("Canal.15.(Digital.Quince.Telemicro).(República.Dominicana).do"));
        assert "digital15".equals(Guide.channel("RD: Digital Quince HD"));
        assert "digital15".equals(Guide.channel("RD: Canal 15 Digital"));

        assert "telecentro".equals(Guide.source("Canal.Telecentro.(13.de.República.Dominicana).do"));
        assert "telecentro".equals(Guide.channel("RD: Telecentro Canal 13 HD"));

        assert "teleuniverso".equals(Guide.source("Canal.29.de.TeleUniverso.(República.Dominicana).do"));
        assert "teleuniverso".equals(Guide.channel("RD: Teleuniverso Canal 29 HD"));

        assert "teleunion".equals(Guide.source("Canal.Teleunion.(República.Dominicana).do"));
        assert "teleunion".equals(Guide.channel("RD: Teleunión 16 TV"));

        assert "televisiondominicana".equals(Guide.source("Canal.Televisión.Dominicana.do"));
        assert "televisiondominicana".equals(Guide.channel("TV Dominicana HD"));

        // Canales de cable incluidos en epg_ripper_DO1.xml.gz
        assert "eentertainment".equals(Guide.source("Canal.E!.Entertainment.Television.(República.Dominicana).do"));
        assert "eentertainment".equals(Guide.channel("LAT: E! Entertainment HD"));
        assert "eentertainment".equals(Guide.channel("E! HD Latino"));
        assert "espn".equals(Guide.channel("ESPN 1 HD Norte"));
        assert "espn2".equals(Guide.channel("ESPN 2 (1080p) [Sur]"));
        assert "hbo".equals(Guide.channel("HBO HD Latino"));
        assert "tnt".equals(Guide.channel("TNT HD Sur"));
        assert "tntseries".equals(Guide.channel("TNT Series HD"));
        assert "tntnovelas".equals(Guide.channel("TNT Novelas HD"));
        assert "discoveryhomehealth".equals(Guide.channel("Discovery H&H HD"));
        assert "nationalgeographic".equals(Guide.channel("Nat Geo HD"));
        assert "history".equals(Guide.channel("History Channel HD"));
        assert "history2".equals(Guide.channel("H2 HD"));
        assert "warnertv".equals(Guide.channel("Warner Channel HD"));
        assert "sony".equals(Guide.channel("Canal Sony HD"));
        assert "universaltv".equals(Guide.channel("Universal Channel HD"));
        assert "nickjr".equals(Guide.channel("Nick Jr. HD"));
        assert "nickelodeon".equals(Guide.channel("Nick HD"));
        assert "ae".equals(Guide.channel("A&E Mundo HD"));

        // Guardas contra falsos positivos
        assert !"universaltv".equals(Guide.channel("RD: FF Imagen Universal TV"));
        assert !"televisiondominicana".equals(Guide.channel("RD: FF Tele Dominicana TV"));
        assert !"mtv".equals(Guide.channel("RD: FF Adoram TV"));
        assert !"mtv".equals(Guide.channel("RD: FF CromTV"));
        assert !"telemicro".equals(Guide.channel("Telemicro Internacional"));
        assert !"hbo".equals(Guide.channel("HBO 2 HD"));
        assert !"hbo".equals(Guide.channel("HBO Plus HD"));
        assert !"golden".equals(Guide.channel("Golden Edge HD"));
        assert !"universaltv".equals(Guide.channel("Universal Cinema HD"));
        assert !"telemicro".equals(Guide.channel("Canal 5"));
        assert !"colorvision".equals(Guide.channel("Canal 9"));
        assert !"telecentro".equals(Guide.channel("Canal 13"));
        assert !"tnt".equals(Guide.channel("TNT Sports HD"));
        assert !"espn".equals(Guide.channel("ESPN Deportes HD"));
        assert "".equals(Guide.channel(null));

        long now = 1767052800000L;
        String xml = "<?xml version=\\"1.0\\" encoding=\\"UTF-8\\"?>\\n<tv generator=\\"test\\">\\n"
            + "<programme start=\\"" + fmt(now - 1800_000L) + "\\" stop=\\"" + fmt(now + 1800_000L) + "\\" channel=\\"Antena.Latina.do\\"><title>Noticiero</title></programme>\\n"
            + "<programme start=\\"" + fmt(now - 4 * Guide.H) + "\\" stop=\\"" + fmt(now - 2 * Guide.H) + "\\" channel=\\"Antena.Latina.do\\"><title>Viejo</title></programme>\\n"
            + "</tv>";
        final byte[] validGz = gzip(xml);
        final byte[] xxeGz = gzip("<?xml version=\\"1.0\\"?><!DOCTYPE tv><tv></tv>");
        final AtomicInteger hits = new AtomicInteger(0);
        final int[] mode = { 0 };
        final String[] seenEtag = { null };

        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/epg.xml.gz", new HttpHandler() {
            @Override
            public void handle(HttpExchange ex) throws IOException {
                hits.incrementAndGet();
                seenEtag[0] = ex.getRequestHeaders().getFirst("If-None-Match");
                if (mode[0] == 1 && "\\"v1\\"".equals(seenEtag[0])) {
                    ex.sendResponseHeaders(304, -1);
                } else if (mode[0] == 2) {
                    ex.sendResponseHeaders(500, -1);
                } else if (mode[0] == 3) {
                    ex.sendResponseHeaders(200, xxeGz.length);
                    try (OutputStream os = ex.getResponseBody()) { os.write(xxeGz); }
                } else {
                    ex.getResponseHeaders().add("ETag", "\\"v1\\"");
                    ex.sendResponseHeaders(200, validGz.length);
                    try (OutputStream os = ex.getResponseBody()) { os.write(validGz); }
                }
                ex.close();
            }
        });
        server.start();
        String url = "http://127.0.0.1:" + server.getAddress().getPort() + "/epg.xml.gz";
        File cacheDir = Files.createTempDirectory("guide_suite_test").toFile();
        try {
            Guide g1 = Guide.download(cacheDir, url, now);
            assert hits.get() == 1 && g1.slots.get("antena7").size() == 1;
            Guide.download(cacheDir, url, now + Guide.H);
            assert hits.get() == 1;

            Guide.Meta m = Guide.readMeta(new File(cacheDir, Guide.META_FILE));
            m.timestamp = now - 4 * Guide.H;
            Guide.writeMeta(new File(cacheDir, Guide.META_FILE), m);
            mode[0] = 1;
            Guide g3 = Guide.download(cacheDir, url, now);
            assert hits.get() == 2 && "\\"v1\\"".equals(seenEtag[0]) && g3.slots.get("antena7").size() == 1;
            Guide.download(cacheDir, url, now + 60_000L);
            assert hits.get() == 2;

            m = Guide.readMeta(new File(cacheDir, Guide.META_FILE));
            m.timestamp = now - 5 * Guide.H;
            Guide.writeMeta(new File(cacheDir, Guide.META_FILE), m);
            mode[0] = 2;
            assert Guide.download(cacheDir, url, now).slots.get("antena7").size() == 1;

            mode[0] = 3;
            assert Guide.download(cacheDir, url, now).slots.get("antena7").size() == 1;
            assert !new File(cacheDir, Guide.CACHE_FILE + ".tmp").exists();

            boolean threw = false;
            try (InputStream lim = new Guide.LimitedInputStream(new ByteArrayInputStream(new byte[100]), 50)) {
                byte[] buf = new byte[64];
                while (lim.read(buf) > 0) {}
            } catch (IOException expected) { threw = true; }
            assert threw;
        } finally {
            server.stop(0);
            for (File f : cacheDir.listFiles()) f.delete();
            cacheDir.delete();
        }
    }

    static void testFilmStrip() throws Exception {
        assert FilmStrip.quantize(143, 3600) == 145;
        assert FilmStrip.quantize(147, 3600) == 145;
        assert FilmStrip.quantize(0, 3600) == 0;
        assert FilmStrip.quantize(3650, 3600) == 3599;

        String urlA = "https://cdn.example.com/a.mp4";
        String urlB = "https://cdn.example.com/b.mp4";
        FilmStrip.prepareCacheForUrl(urlA, false);
        for (int i = 0; i < 20; i++) FilmStrip.putCached(urlA, i * 10, new Bitmap(), false);
        assert FilmStrip.sharedCache.size() == FilmStrip.MAX_CACHE_NORMAL;
        FilmStrip.prepareCacheForUrl(urlA, true);
        assert FilmStrip.sharedCache.size() == FilmStrip.MAX_CACHE_LITE;
        FilmStrip.prepareCacheForUrl(urlB, false);
        assert FilmStrip.sharedCache.isEmpty();

        assert FilmStrip.isBlocked("") && !FilmStrip.isBlocked(urlB);
        assert !FilmStrip.recordFailure(urlB);
        assert !FilmStrip.recordFailure(urlB);
        FilmStrip.recordSuccess(urlB);
        assert !FilmStrip.recordFailure(urlB);
        assert !FilmStrip.recordFailure(urlB);
        assert FilmStrip.recordFailure(urlB);
        assert FilmStrip.isBlocked(urlB);

        File tmpDir = Files.createTempDirectory("fs_suite_test").toFile();
        try {
            long now = System.currentTimeMillis();
            File oldF = new File(tmpDir, "frame-old.jpg");
            File newF = new File(tmpDir, "frame-new.jpg");
            File keepF = new File(tmpDir, "other.jpg");
            oldF.createNewFile(); newF.createNewFile(); keepF.createNewFile();
            oldF.setLastModified(now - 60_000L);
            newF.setLastModified(now - 5_000L);
            keepF.setLastModified(now - 60_000L);
            assert FilmStrip.cleanupOrphanFrames(tmpDir, now) == 1;
            assert !oldF.exists() && newF.exists() && keepF.exists();
        } finally {
            for (File f : tmpDir.listFiles()) f.delete();
            tmpDir.delete();
        }

        FilmStrip.worker.shutdownNow();
        FilmStrip.cancel.shutdownNow();
    }

    static void testTimeline() {
        assert Timeline.step(0L) == 10 && Timeline.step(999L) == 10;
        assert Timeline.step(1000L) == 30 && Timeline.step(1999L) == 30;
        assert Timeline.step(2000L) == 60 && Timeline.step(3999L) == 60;
        assert Timeline.step(4000L) == 300 && Timeline.step(5999L) == 300;
        assert Timeline.step(6000L) == 600 && Timeline.step(15000L) == 600;
        assert Timeline.move(5, -1, 0L, 100) == 0;
        assert Timeline.move(95, 1, 0L, 100) == 99;
        assert Timeline.move(100, 1, 2000L, 7200) == 160;
        assert Timeline.move(700, -1, 6000L, 7200) == 100;
        assert "00:00:00".equals(Timeline.time(-5));
        assert "00:00:00".equals(Timeline.time(0));
        assert "01:55:00".equals(Timeline.time(6900));
        assert "02:05:09".equals(Timeline.time(7509));
        assert Timeline.adjust(6900, 0, 1, 7200) == 3300; // wrap hours (0..1)
        assert Timeline.adjust(3300, 0, -1, 7200) == 6900; // wrap hours backward
        assert Timeline.adjust(6900, 1, 1, 7200) == 6960; // +1 min
        assert Timeline.adjust(0, 1, -1, 7200) == 3540;   // wrap minutes 0 -> 59
        assert Timeline.adjust(0, 2, -1, 7200) == 59;     // wrap seconds 0 -> 59
        assert Timeline.adjust(59, 2, 1, 7200) == 0;      // wrap seconds 59 -> 0
    }

    static void testFastTV() {
        final double[] sought = { -1.0 };
        final Boolean[] pausedArg = { null };
        MockCtrl ctrl = new MockCtrl();
        ctrl.pos = 120.0;
        ctrl.dur = 7200.0;

        MainActivity host = new MainActivity();
        host.television = true;
        host.nativeTv = ctrl;
        host.ui = new android.os.Handler(android.os.Looper.getMainLooper());
        MainActivity.NativeSlot slot = new MainActivity.NativeSlot() {
            String url() { return ""; }
            public double duration() { return 7200.0; }
            public double position() { return 120.0; }
            public void queueSeek(double d) { sought[0] = d; }
            public void pause(boolean p) { pausedArg[0] = p; pausedWanted = p; }
        };
        slot.input = new JSONObject().put("position", 300.0);
        host.single = slot;
        ctrl.host = host;

        // 1. Acciones no-seek o canales live no abren FastTV
        assert !FastTV.control(ctrl, "pause", Boolean.TRUE);
        slot.live = true;
        assert !FastTV.control(ctrl, "seek", 130.0);
        slot.live = false;

        // 2. control("seek", ...) abre FastTV en modo timeline, pausa y avanza +10s
        assert FastTV.control(ctrl, "seek", 130.0);
        assert Boolean.TRUE.equals(pausedArg[0]);

        // Segundo seek en el mismo slot mueve target +10s adicionales (120 -> 130 -> 140)
        assert FastTV.control(ctrl, "seek", 150.0);

        // Obtener diálogo activo mediante closing y probar flujo completo con teclas
        // Primero abrimos con starting() (modo reanudación) en un nuevo slot con saved > 5
        FastTV.closing(slot);
        MainActivity.NativeSlot resumeSlot = new MainActivity.NativeSlot() {
            String url() { return ""; }
            public double duration() { return 7200.0; }
            public double position() { return 300.0; }
            public void queueSeek(double d) { sought[0] = d; }
            public void pause(boolean p) { pausedArg[0] = p; pausedWanted = p; }
        };
        resumeSlot.input = new JSONObject().put("position", 300.0);
        host.single = resumeSlot;
        pausedArg[0] = null;
        sought[0] = -1.0;
        FastTV.starting(host, resumeSlot);
        assert Boolean.TRUE.equals(pausedArg[0]); // pausado mientras se muestra el diálogo de reanudación
        // Segundo starting sobre el mismo slot se ignora (WeakHashMap seen)
        FastTV.closing(resumeSlot);
        pausedArg[0] = null;
        FastTV.starting(host, resumeSlot);
        assert pausedArg[0] == null;

        // Probar dispatchKeyEvent + Panel.onDraw en timeline, Ir al minuto y teclas multimedia
        host.single = slot;
        sought[0] = -1.0;
        pausedArg[0] = null;
        Canvas canvas = new Canvas();
        assert FastTV.control(ctrl, "seek", 130.0);
        FastTV dlg = FastTV.current;
        assert dlg != null && dlg.target == 130;
        dlg.panel.onDraw(canvas);
        // Volumen pasa sin interceptarse
        assert !dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_VOLUME_UP));
        // FF avanza +10s (130 -> 140), RW retrocede -10s (140 -> 130), FF avanza de nuevo (-> 140)
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_FAST_FORWARD));
        assert dlg.target == 140;
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_REWIND));
        assert dlg.target == 130;
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_FAST_FORWARD));
        assert dlg.target == 140;
        // Arriba entra a "Ir al minuto", ajusta +1 min, dibuja y MEDIA_PAUSE sale sin aplicar edición
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_UP));
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_UP));
        dlg.panel.onDraw(canvas);
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PAUSE));
        assert FastTV.current == dlg && dlg.target == 140;
        // Play/Pause confirma el seek en target=140 y reanuda reproducción
        assert dlg.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE));
        assert FastTV.current == null && sought[0] == 140.0 && Boolean.FALSE.equals(pausedArg[0]);

        // Verificar que saved <= 5 no dispara diálogo de reanudación
        MainActivity.NativeSlot shortSlot = new MainActivity.NativeSlot() {
            String url() { return ""; }
            public double duration() { return 7200.0; }
            public double position() { return 3.0; }
            public void queueSeek(double d) { sought[0] = d; }
            public void pause(boolean p) { pausedArg[0] = p; pausedWanted = p; }
        };
        shortSlot.input = new JSONObject().put("position", 3.0);
        host.single = shortSlot;
        pausedArg[0] = null;
        FastTV.starting(host, shortSlot);
        assert pausedArg[0] == null;
    }

    static void testPlayerFix() throws Exception {
        final java.util.List<String> log = java.util.Collections.synchronizedList(new java.util.ArrayList<String>());
        org.videolan.libvlc.MediaPlayer mp = new org.videolan.libvlc.MediaPlayer() {
            public void setEventListener(EventListener l) { log.add("listener:" + l); }
            public int setVolume(int v) { log.add("vol:" + v); return 0; }
            public void pause() { log.add("pause"); }
            public void stop() { log.add("stop"); }
            public void detachViews() { log.add("detach"); }
            public void release() { log.add("mp.release"); }
            public boolean isSeekable() { return true; }
            public long setTime(long t) { log.add("seek:" + t); return t; }
        };
        org.videolan.libvlc.Media media = new org.videolan.libvlc.Media() {
            public void release() { log.add("media.release"); }
        };
        org.videolan.libvlc.LibVLC engine = new org.videolan.libvlc.LibVLC() {
            public void release() { log.add("vlc.release"); }
        };
        final android.widget.FrameLayout root = new android.widget.FrameLayout(null) {
            public void removeView(android.view.View v) {
                log.add("removeView");
                super.removeView(v);
            }
        };
        android.widget.FrameLayout viewport = new android.widget.FrameLayout(null);
        viewport.parent = root;

        MainActivity host = new MainActivity();
        host.ui = new android.os.Handler(android.os.Looper.getMainLooper());
        host.decoderCleanup = java.util.concurrent.Executors.newSingleThreadExecutor();
        try {
            PlayerFix.releaseVlc(host, mp, media, engine, viewport);
            host.decoderCleanup.shutdown();
            assert host.decoderCleanup.awaitTermination(3, java.util.concurrent.TimeUnit.SECONDS);
        } finally {
            host.decoderCleanup.shutdownNow();
        }
        assert viewport.tx == -10000f && viewport.alpha == 0f;
        assert viewport.parent == null;
        int iPause = log.indexOf("pause");
        int iStop = log.indexOf("stop");
        int iDetach = log.indexOf("detach");
        int iRemove = log.indexOf("removeView");
        int iRel = log.indexOf("mp.release");
        int iMed = log.indexOf("media.release");
        int iVlc = log.indexOf("vlc.release");
        assert iPause >= 0 && iStop > iPause && iDetach > iStop && iRemove > iDetach
            && iRel > iRemove && iMed > iRel && iVlc > iMed : "Orden incorrecto: " + log;

        // fallbackPosition preserva seekTarget pendiente
        MainActivity.NativeSlot slot = new MainActivity.NativeSlot() {
            public double position() { return 46.0; }
        };
        slot.seekTarget = 178.0;
        assert PlayerFix.fallbackPosition(slot) == 178.0;
        slot.seekTarget = 0.0;
        assert PlayerFix.fallbackPosition(slot) == 46.0;

        // seekVlc ejecuta setTime inmediato cuando es seekable y marca seekFrames >= 0
        slot.player = mp;
        slot.lastFrames = 42;
        slot.seekFrames = -1;
        log.clear();
        PlayerFix.seekVlc(slot, 125.0);
        assert slot.seekFrames == 42 && log.contains("seek:125000");

        // seekVlc deja seekFrames = -1 cuando todavía no es seekable
        slot.player = new org.videolan.libvlc.MediaPlayer() {
            public boolean isSeekable() { return false; }
        };
        slot.seekFrames = -1;
        PlayerFix.seekVlc(slot, 125.0);
        assert slot.seekFrames == -1;

        // isStallExpired evalúa correctamente el umbral sobre lastAt
        assert !PlayerFix.isStallExpired(50000L, 48000L, 45000L);
        assert PlayerFix.isStallExpired(100000L, 50000L, 45000L);
    }

    static void testPlayerControls() throws Exception {
        MockItem ch1 = new MockItem("live", "RD: FF Antena 7 HD", "live-1");
        MockItem ch2 = new MockItem("live", "RD: FF Color Vision", "live-2");
        MockItem ch3 = new MockItem("live", "RD: FF Telemicro", "live-3");
        MockItem movie = new MockItem("movie", "El Grinch", "mov-1");

        // mergeZapChannels filtra no-live, deduplica y conserva orden
        List<TvItem> merged = PlayerControls.mergeZapChannels(
            ch3,
            Arrays.<TvItem>asList(ch1, movie, ch2),
            Arrays.<TvItem>asList(ch2),
            Arrays.<TvItem>asList(ch1),
            Collections.<TvItem>emptyList()
        );
        assert merged.size() == 3;
        assert "live-3".equals(merged.get(0).getKey()) && "live-1".equals(merged.get(1).getKey()) && "live-2".equals(merged.get(2).getKey());

        // Zapping circular adelante y atrás
        assert "live-1".equals(PlayerControls.stepChannel(merged, ch3, +1).getKey());
        assert "live-2".equals(PlayerControls.stepChannel(merged, ch3, -1).getKey());
        assert "live-3".equals(PlayerControls.stepChannel(merged, ch2, +1).getKey());
        assert PlayerControls.stepChannel(Collections.<TvItem>singletonList(ch1), ch1, +1) == null;
        assert !PlayerControls.allowZap(1100L, 1000L);
        assert PlayerControls.allowZap(1250L, 1000L);

        // Consulta de programa actual en Guide para múltiples formatos de nombre RD
        Guide g = new Guide();
        g.slots.put("antena7", Collections.singletonList(new Guide.Show("Noticias 7", 1000L, 5000L)));
        g.slots.put("cdn", Collections.singletonList(new Guide.Show("Despierta con CDN", 1000L, 5000L)));
        g.slots.put("colorvision", Collections.singletonList(new Guide.Show("Hoy Mismo", 1000L, 5000L)));
        g.slots.put("telemicro", Collections.singletonList(new Guide.Show("De Extremo a Extremo", 1000L, 5000L)));
        g.slots.put("telesistema11", Collections.singletonList(new Guide.Show("Telenoticias", 1000L, 5000L)));
        g.slots.put("digital15", Collections.singletonList(new Guide.Show("Show del Mediodía", 1000L, 5000L)));
        g.slots.put("universaltv", Collections.singletonList(new Guide.Show("Law & Order", 1000L, 5000L)));

        Guide.Show found = PlayerControls.currentShow(g, ch1, 3000L);
        assert found != null && "Noticias 7".equals(found.title);
        assert PlayerControls.currentShow(g, ch1, 6000L) == null;

        MockItem chCdn = new MockItem("live", "RD: FF CDN HD", "live-cdn", false, 0, 0);
        MockItem chColor = new MockItem("live", "RD: FF Color Vision", "live-color", false, 0, 0);
        MockItem chTelemicro = new MockItem("live", "RD: FF Telemicro HD", "live-t5", false, 0, 0);
        MockItem chTs11 = new MockItem("live", "DO - Telesistema Canal 11 SD", "live-ts11", false, 0, 0);
        MockItem chDig15 = new MockItem("live", "RD: Digital Quince HD", "live-d15", false, 0, 0);
        MockItem chUnrelated = new MockItem("live", "RD: FF Imagen Universal TV", "live-iutv", false, 0, 0);
        assert "Despierta con CDN".equals(PlayerControls.currentShow(g, chCdn, 3000L).title);
        assert "Hoy Mismo".equals(PlayerControls.currentShow(g, chColor, 3000L).title);
        assert "De Extremo a Extremo".equals(PlayerControls.currentShow(g, chTelemicro, 3000L).title);
        assert "Telenoticias".equals(PlayerControls.currentShow(g, chTs11, 3000L).title);
        assert "Show del Mediodía".equals(PlayerControls.currentShow(g, chDig15, 3000L).title);
        assert PlayerControls.currentShow(g, chUnrelated, 3000L) == null;

        // Menú rápido: calidad y modo de vídeo
        assert PlayerControls.nextQualityHeight(PlayerControls.QUALITY_AUTO) == 720;
        assert PlayerControls.nextQualityHeight(720) == PlayerControls.QUALITY_AUTO;
        assert "Calidad: 720p".equals(PlayerControls.qualityLabel(720));
        assert "Calidad: Auto".equals(PlayerControls.qualityLabel(PlayerControls.QUALITY_AUTO));
        assert "compatible".equals(PlayerControls.nextRenderMode("smooth"));
        assert "smooth".equals(PlayerControls.nextRenderMode("compatible"));
        assert "Vídeo: VLC".equals(PlayerControls.videoModeLabel("compatible"));
        assert "Vídeo: Fluido".equals(PlayerControls.videoModeLabel("smooth"));
        assert PlayerControls.singleHudActions(false).length == 5;
        assert PlayerControls.singleHudActions(true).length == 6;
        int[] liveActs = PlayerControls.singleHudActions(false, true);
        assert liveActs.length == 6 && liveActs[5] == PlayerControls.ACT_RECORD;
        assert "Grabar".equals(PlayerControls.singleHudLabel(PlayerControls.ACT_RECORD, false, PlayerControls.QUALITY_AUTO, "smooth"));
        assert PlayerControls.singleHudActions(false, false).length == 5;

        // Siguiente episodio y aviso al cierre
        MockItem ep1 = new MockItem("series", "Piloto", "ep-1", true, 1, 1);
        MockItem ep2 = new MockItem("series", "Segundo paso", "ep-2", true, 1, 2);
        List<TvItem> eps = Arrays.<TvItem>asList(ep1, ep2);
        TvItem next = PlayerControls.nextEpisode(ep1, eps);
        assert next != null && "ep-2".equals(next.getKey());
        assert PlayerControls.nextEpisode(ep2, eps) == null;
        assert "T1\u00b7E02 Segundo paso".equals(PlayerControls.formatEpisodeLabel(ep2));

        assert PlayerControls.shouldShowNextPrompt(ep1, ep2, 1170.0, 1200.0, "playing", 0, false);
        assert !PlayerControls.shouldShowNextPrompt(ep1, ep2, 1100.0, 1200.0, "playing", 0, false);
        assert !PlayerControls.shouldShowNextPrompt(ep1, ep2, 1170.0, 1200.0, "paused", 0, false);
        assert !PlayerControls.shouldShowNextPrompt(ep1, ep2, 1170.0, 1200.0, "playing", 10, false);
        assert !PlayerControls.shouldShowNextPrompt(ep1, ep2, 1170.0, 1200.0, "playing", 0, true);
        assert !PlayerControls.shouldShowNextPrompt(ep1, ep2, 180.0, 200.0, "playing", 0, false);
    }

    @SuppressWarnings("unchecked")
    static void testMemoryGuard() throws Exception {
        MemoryGuard.resetForTests();

        // 1. Clasificación determinística de niveles TRIM_MEMORY_*
        assert MemoryGuard.classifyTrimLevel(0) == MemoryGuard.ACTION_NONE;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_MODERATE) == MemoryGuard.ACTION_TRIM_HALF;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW) == MemoryGuard.ACTION_EVICT_ALL;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL) == MemoryGuard.ACTION_EVICT_ALL;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN) == MemoryGuard.ACTION_EVICT_ALL;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_BACKGROUND) == MemoryGuard.ACTION_EVICT_ALL;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_MODERATE) == MemoryGuard.ACTION_EVICT_ALL;
        assert MemoryGuard.classifyTrimLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_COMPLETE) == MemoryGuard.ACTION_EVICT_ALL;
        assert !MemoryGuard.isCriticalLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_MODERATE);
        assert MemoryGuard.isCriticalLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL);
        assert MemoryGuard.isCriticalLevel(android.content.ComponentCallbacks2.TRIM_MEMORY_COMPLETE);

        // 2. Registro único de ComponentCallbacks2 en Application y despacho de trim/lowMemory
        final File memCacheDir = Files.createTempDirectory("memguard_test").toFile();
        try {
            File orphan = new File(memCacheDir, "frame-old.jpg");
            orphan.createNewFile();
            orphan.setLastModified(System.currentTimeMillis() - 60_000L);

            final android.content.Context appCtx = new android.content.Context() {
                @Override public File getCacheDir() { return memCacheDir; }
            };
            MockCtrl ctrl = new MockCtrl();
            MockCinema v = new MockCinema(ctrl) {
                @Override public android.content.Context getContext() { return appCtx; }
            };
            android.util.LruCache<String, Object> lru = new android.util.LruCache<>(20);
            v.cache = lru;

            MemoryGuard.attach(v);
            MemoryGuard.attach(v);
            assert appCtx.callbacks.size() == 1;
            android.content.ComponentCallbacks2 cb = (android.content.ComponentCallbacks2) appCtx.callbacks.get(0);

            // Llenar Cinema.cache (16) y FilmStrip.sharedCache (8)
            for (int i = 0; i < 16; i++) lru.put("p" + i, new Object());
            FilmStrip.prepareCacheForUrl("https://cdn.example.com/mem.mp4", false);
            for (int i = 0; i < 8; i++) FilmStrip.putCached("https://cdn.example.com/mem.mp4", i * 5, new Bitmap(), false);
            assert lru.size() == 16 && FilmStrip.cacheSize() == 8;

            // RUNNING_MODERATE -> recorta Cinema.cache a maxSize/2 (10) y FilmStrip a 4
            cb.onTrimMemory(android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_MODERATE);
            assert lru.size() == 10 && FilmStrip.cacheSize() == 4;

            // UI_HIDDEN -> evacúa ambos completamente
            cb.onTrimMemory(android.content.ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN);
            assert lru.size() == 0 && FilmStrip.cacheSize() == 0;

            // RUNNING_CRITICAL / onLowMemory -> evacúa y limpia frame-*.jpg huérfano en background
            for (int i = 0; i < 6; i++) lru.put("k" + i, new Object());
            FilmStrip.putCached("https://cdn.example.com/mem.mp4", 10, new Bitmap(), false);
            cb.onLowMemory();
            assert lru.size() == 0 && FilmStrip.cacheSize() == 0;
            long deadline = System.currentTimeMillis() + 3000L;
            while (orphan.exists() && System.currentTimeMillis() < deadline) Thread.sleep(20L);
            assert !orphan.exists();

            // 3. Transiciones de reproducción (sin re-evacuar en frames repetidos)
            for (int i = 0; i < 5; i++) lru.put("a" + i, new Object());
            int beforeEvicts = lru.evictCalls;
            MockItem m1 = new MockItem("movie", "Peli 1", "mov-1", false, 0, 0);
            MockItem m2 = new MockItem("movie", "Peli 2", "mov-2", false, 0, 0);

            assert MemoryGuard.onPlaybackTransition(v, m1);
            assert lru.size() == 0 && lru.evictCalls == beforeEvicts + 1;

            // Frames repetidos en m1: no debe evacuar de nuevo
            lru.put("keep", new Object());
            assert !MemoryGuard.onPlaybackTransition(v, m1);
            assert lru.size() == 1 && lru.evictCalls == beforeEvicts + 1;

            // Cambio m1 -> m2: vuelve a evacuar Cinema.cache
            assert MemoryGuard.onPlaybackTransition(v, m2);
            assert lru.size() == 0 && lru.evictCalls == beforeEvicts + 2;

            // Transición a Multivista ("multi")
            lru.put("multi-poster", new Object());
            assert MemoryGuard.onPlaybackKeyTransition(v, "multi");
            assert lru.size() == 0 && lru.evictCalls == beforeEvicts + 3;

            // Salida de reproducción -> limpia FilmStrip.sharedCache
            FilmStrip.putCached("https://cdn.example.com/mem.mp4", 25, new Bitmap(), false);
            assert FilmStrip.cacheSize() == 1;
            assert MemoryGuard.onPlaybackTransition(v, null);
            assert FilmStrip.cacheSize() == 0;
            assert !MemoryGuard.onPlaybackTransition(v, null);

            // Integración end-to-end con Panels.update(v)
            MockCtrl ctrl2 = new MockCtrl();
            MockCinema v2 = new MockCinema(ctrl2);
            android.util.LruCache<String, Object> lru2 = new android.util.LruCache<>(10);
            v2.cache = lru2;
            lru2.put("home-1", new Object());
            ctrl2.player = m1;
            Panels.update(v2);
            assert lru2.size() == 0;
            FilmStrip.putCached("https://cdn.example.com/mem.mp4", 30, new Bitmap(), false);
            ctrl2.player = null;
            Panels.update(v2);
            assert FilmStrip.cacheSize() == 0;

            // 4. Seguridad con null / cache == null
            v2.cache = null;
            MemoryGuard.handleTrimMemory(v2, null, android.content.ComponentCallbacks2.TRIM_MEMORY_RUNNING_CRITICAL);
            MemoryGuard.handleLowMemory(null, null);
            assert !MemoryGuard.onPlaybackTransition(null, m1);
        } finally {
            for (File f : memCacheDir.listFiles()) f.delete();
            memCacheDir.delete();
            MemoryGuard.resetForTests();
        }
    }

    @SuppressWarnings("unchecked")
    static void testPosterLoader() throws Exception {
        PosterLoader.resetForTests();
        android.os.SystemClock.now = 100_000L;

        // 1. Normalización de URLs (incluyendo ruta rápida sin nueva asignación)
        String cleanHttps = "https://cdn.example.com/posters/movie1.jpg";
        String cleanHttp = "http://cdn.example.com/posters/movie2.png";
        assert PosterLoader.normalizeUrl(cleanHttps) == cleanHttps;
        assert PosterLoader.normalizeUrl(cleanHttp) == cleanHttp;
        assert "https://cdn.example.com/my%20poster.jpg".equals(
            PosterLoader.normalizeUrl("  https://cdn.example.com/my poster.jpg  ")
        );
        assert "https://cdn.example.com/rel.webp".equals(PosterLoader.normalizeUrl("//cdn.example.com/rel.webp"));
        assert "https://image.tmdb.org/t/p/w500/abc123.jpg".equals(PosterLoader.normalizeUrl("/abc123.jpg"));
        assert "https://image.tmdb.org/t/p/w780/xyz.jpg".equals(PosterLoader.normalizeUrl("/t/p/w780/xyz.jpg"));
        assert "https://CDN.EXAMPLE.COM/up.jpg".equals(PosterLoader.normalizeUrl("HTTPS://CDN.EXAMPLE.COM/up.jpg"));
        assert PosterLoader.normalizeUrl(null) == null;
        assert PosterLoader.normalizeUrl("") == null;
        assert PosterLoader.normalizeUrl("   ") == null;
        assert PosterLoader.normalizeUrl("/") == null;
        assert PosterLoader.normalizeUrl("ftp://cdn.example.com/a.jpg") == null;
        assert PosterLoader.normalizeUrl("https://") == null;

        // 2. Muestreo y formato de decodificación (RGB_565 JPEG vs ARGB_8888 PNG)
        final byte[] fakeJpeg = new byte[]{(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0, 16, 'J', 'F', 'I', 'F', 0, 1};
        final byte[] fakePng = new byte[]{(byte) 0x89, 'P', 'N', 'G', 13, 10, 26, 10, 0, 0, 0, 13};
        assert PosterLoader.preferredConfig(fakeJpeg, "image/jpeg") == Bitmap.Config.RGB_565;
        assert PosterLoader.preferredConfig(fakePng, "image/png") == Bitmap.Config.ARGB_8888;
        assert PosterLoader.computeSampleSize(1200, 1800, true) == 8;
        assert PosterLoader.computeSampleSize(1200, 1800, false) == 4;
        assert PosterLoader.computeSampleSize(1600, 900, true) == 2;
        assert PosterLoader.computeSampleSize(1600, 900, false) == 2;
        assert PosterLoader.computeSampleSize(500, 40, true) == 1;
        assert PosterLoader.computeSampleSize(500, 500, true) == 2;

        // 3. Servidor HTTP local: 302 -> 200, User-Agent, caché disco, backoff 500, 404 y límite > 5 MB
        final File cacheDir = Files.createTempDirectory("poster_loader_test").toFile();
        final AtomicInteger okHits = new AtomicInteger();
        final AtomicInteger pngHits = new AtomicInteger();
        final AtomicInteger titleHits = new AtomicInteger();
        final AtomicInteger err500Hits = new AtomicInteger();
        final AtomicInteger err404Hits = new AtomicInteger();
        final CountDownLatch titleRequested = new CountDownLatch(1);
        final CountDownLatch sendTitle = new CountDownLatch(1);
        final String[] lastUa = new String[1];

        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        server.createContext("/redir", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                ex.getResponseHeaders().add("Location", "/final/poster.jpg");
                ex.sendResponseHeaders(302, -1);
                ex.close();
            }
        });
        server.createContext("/final/poster.jpg", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                okHits.incrementAndGet();
                lastUa[0] = ex.getRequestHeaders().getFirst("User-Agent");
                ex.getResponseHeaders().add("Content-Type", "image/jpeg");
                ex.sendResponseHeaders(200, fakeJpeg.length);
                try (OutputStream os = ex.getResponseBody()) { os.write(fakeJpeg); }
            }
        });
        server.createContext("/logo.png", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                pngHits.incrementAndGet();
                ex.getResponseHeaders().add("Content-Type", "image/png");
                ex.sendResponseHeaders(200, fakePng.length);
                try (OutputStream os = ex.getResponseBody()) { os.write(fakePng); }
            }
        });
        server.createContext("/delayed-title.png", ex -> {
            titleHits.incrementAndGet();
            titleRequested.countDown();
            try {
                if (!sendTitle.await(5, TimeUnit.SECONDS)) return;
                ex.getResponseHeaders().add("Content-Type", "image/png");
                ex.sendResponseHeaders(200, fakePng.length);
                try (OutputStream os = ex.getResponseBody()) { os.write(fakePng); }
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
            } finally {
                ex.close();
            }
        });
        server.createContext("/err500.png", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                err500Hits.incrementAndGet();
                ex.sendResponseHeaders(500, -1);
                ex.close();
            }
        });
        server.createContext("/missing404.png", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                err404Hits.incrementAndGet();
                ex.sendResponseHeaders(404, -1);
                ex.close();
            }
        });
        server.createContext("/huge-stream", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                ex.sendResponseHeaders(200, 0);
                byte[] chunk = new byte[65536];
                try (OutputStream os = ex.getResponseBody()) {
                    for (int i = 0; i < 84; i++) {
                        os.write(chunk);
                    }
                } catch (IOException ignored) {
                }
            }
        });
        server.createContext("/public/images/live-1", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                ex.getResponseHeaders().add("Content-Type", "image/jpeg");
                ex.sendResponseHeaders(200, fakeJpeg.length);
                try (OutputStream os = ex.getResponseBody()) { os.write(fakeJpeg); }
            }
        });
        server.createContext("/public/images/recovered-trend", new HttpHandler() {
            @Override public void handle(HttpExchange ex) throws IOException {
                ex.getResponseHeaders().add("Content-Type", "image/png");
                ex.sendResponseHeaders(200, fakePng.length);
                try (OutputStream os = ex.getResponseBody()) { os.write(fakePng); }
            }
        });
        server.start();
        try {
            final String base = "http://127.0.0.1:" + server.getAddress().getPort();
            final android.content.Context ctx = new android.content.Context() {
                @Override public File getCacheDir() { return cacheDir; }
            };
            MockCtrl ctrl = new MockCtrl();
            MockCinema v = new MockCinema(ctrl) {
                @Override public android.content.Context getContext() { return ctx; }
            };

            // 3.0. Recuperación automática de espejos /public/images/ para hosts CDN rotados (NXDOMAIN)
            assert "/public/images/abc".equals(PosterLoader.extractPublicImagesPath("https://dead.invalid/public/images/abc"));
            assert PosterLoader.extractPublicImagesPath("https://dead.invalid/other/abc.jpg") == null;
            assert "https://dead.invalid".equals(PosterLoader.extractOrigin("https://dead.invalid/public/images/abc"));

            // Simular host muerto en caché de fallos antes de conocer el espejo vivo
            String deadTrendUrl = "https://rotated-dead.invalid/public/images/recovered-trend";
            PosterLoader.markDeadOrigin("https://rotated-dead.invalid", android.os.SystemClock.now);
            PosterLoader.recordFailure(deadTrendUrl, false, android.os.SystemClock.now);
            assert PosterLoader.isUnavailable(deadTrendUrl);

            // Al cargar un /public/images/ exitoso desde el host vivo, se aprende el espejo, se persiste y limpia fallos del host muerto
            String livePubUrl = base + "/public/images/live-1";
            PosterLoader.loadInBackground(v, cacheDir, livePubUrl, false);
            assert v.cache.get(livePubUrl) != null;
            assert PosterLoader.getLiveOriginsForTests().contains(base);
            assert new File(PosterLoader.posterDir(cacheDir), PosterLoader.ORIGIN_CACHE_FILE).isFile();
            assert !PosterLoader.isUnavailable(deadTrendUrl);

            // Ahora la URL del host muerto se recupera automáticamente usando el espejo vivo y se guarda bajo la URL original
            PosterLoader.loadInBackground(v, cacheDir, deadTrendUrl, false);
            Bitmap recoveredBmp = (Bitmap) v.cache.get(deadTrendUrl);
            assert recoveredBmp != null && recoveredBmp.config == Bitmap.Config.ARGB_8888;
            assert PosterLoader.diskFile(cacheDir, deadTrendUrl).isFile();

            // 3a. Redirección 302 -> 200 con User-Agent y escritura atómica en cacheDir/posters/
            String redirUrl = base + "/redir";
            assert PosterLoader.get(v, redirUrl) == null;
            long deadline = System.currentTimeMillis() + 3000L;
            while (v.cache.get(redirUrl) == null && System.currentTimeMillis() < deadline) Thread.sleep(15L);
            Bitmap bmpJpg = (Bitmap) v.cache.get(redirUrl);
            assert bmpJpg != null && bmpJpg.config == Bitmap.Config.RGB_565;
            assert PosterLoader.USER_AGENT.equals(lastUa[0]);
            assert okHits.get() == 1;
            File diskImg = PosterLoader.diskFile(cacheDir, redirUrl);
            assert diskImg != null && diskImg.isFile() && diskImg.length() == fakeJpeg.length;
            assert PosterLoader.get(v, redirUrl) == bmpJpg;

            // 3b. PNG decodificado en ARGB_8888
            String pngUrl = base + "/logo.png";
            assert PosterLoader.get(v, pngUrl) == null;
            deadline = System.currentTimeMillis() + 3000L;
            while (v.cache.get(pngUrl) == null && System.currentTimeMillis() < deadline) Thread.sleep(15L);
            Bitmap bmpPng = (Bitmap) v.cache.get(pngUrl);
            assert bmpPng != null && bmpPng.config == Bitmap.Config.ARGB_8888 && pngHits.get() == 1;

            // Una descarga pendiente del logo no repuebla Cinema.cache al entrar a reproducción.
            String titleUrl = base + "/delayed-title.png";
            v.light = true;
            PosterLoader.requestTitleLogo(v, titleUrl);
            assert titleRequested.await(3, TimeUnit.SECONDS);
            try {
                assert MemoryGuard.onPlaybackKeyTransition(v, "title-playing");
                assert v.cache.size() == 0 && !bmpPng.isRecycled();
                sendTitle.countDown();
                File titleFile = PosterLoader.diskFile(cacheDir, titleUrl);
                deadline = System.currentTimeMillis() + 3000L;
                while (!titleFile.isFile() && System.currentTimeMillis() < deadline) Thread.sleep(15L);
                assert titleFile.isFile() && titleFile.length() == fakePng.length;
                assert PosterLoader.getCached(v, titleUrl) == null;
            } finally {
                sendTitle.countDown();
                MemoryGuard.onPlaybackKeyTransition(v, "");
            }
            deadline = System.currentTimeMillis() + 3000L;
            while (PosterLoader.getCached(v, titleUrl) == null && System.currentTimeMillis() < deadline) {
                PosterLoader.requestTitleLogo(v, titleUrl);
                Thread.sleep(15L);
            }
            Bitmap titleLogo = PosterLoader.getCached(v, titleUrl);
            assert titleLogo != null && titleLogo.config == Bitmap.Config.ARGB_8888 && titleHits.get() == 1;
            assert titleLogo.getWidth() == 600 && titleLogo.getHeight() == 400;
            v.light = false;

            // 3c. Recuperación directa desde disco tras vaciar Cinema.cache (sin segunda petición HTTP)
            v.cache.evictAll();
            assert v.cache.size() == 0;
            assert PosterLoader.get(v, redirUrl) == null;
            deadline = System.currentTimeMillis() + 3000L;
            while (v.cache.get(redirUrl) == null && System.currentTimeMillis() < deadline) Thread.sleep(15L);
            assert v.cache.get(redirUrl) != null && okHits.get() == 1;

            // 3d. Backoff progresivo ante HTTP 500: 8s -> 25s -> 90s -> 90s
            String url500 = base + "/err500.png";
            android.os.SystemClock.now = 200_000L;
            PosterLoader.loadInBackground(v, cacheDir, url500, false);
            PosterLoader.FailState st1 = PosterLoader.getFailureState(url500);
            assert st1 != null && st1.attempts == 1 && !st1.permanent && st1.retryAt == 208_000L;
            assert PosterLoader.isUnavailable(url500);
            android.os.SystemClock.now = 207_999L;
            assert PosterLoader.isUnavailable(url500);
            android.os.SystemClock.now = 208_000L;
            assert !PosterLoader.isUnavailable(url500);

            PosterLoader.loadInBackground(v, cacheDir, url500, false);
            PosterLoader.FailState st2 = PosterLoader.getFailureState(url500);
            assert st2 != null && st2.attempts == 2 && st2.retryAt == 233_000L;

            android.os.SystemClock.now = 233_000L;
            PosterLoader.loadInBackground(v, cacheDir, url500, false);
            PosterLoader.FailState st3 = PosterLoader.getFailureState(url500);
            assert st3 != null && st3.attempts == 3 && st3.retryAt == 323_000L;

            android.os.SystemClock.now = 323_000L;
            PosterLoader.loadInBackground(v, cacheDir, url500, false);
            PosterLoader.FailState st4 = PosterLoader.getFailureState(url500);
            assert st4 != null && st4.attempts == 4 && st4.retryAt == 413_000L;
            assert err500Hits.get() == 4;

            // 3e. Bloqueo largo (180s) ante HTTP 404 y activación de isUnavailable / shouldDrawPlaceholder
            String url404 = base + "/missing404.png";
            android.os.SystemClock.now = 500_000L;
            PosterLoader.loadInBackground(v, cacheDir, url404, false);
            PosterLoader.FailState st404 = PosterLoader.getFailureState(url404);
            assert st404 != null && st404.permanent && st404.retryAt == 680_000L;
            assert PosterLoader.isUnavailable(url404);
            assert err404Hits.get() == 1;
            // Durante el bloqueo, get() no vuelve a pedir a red
            assert PosterLoader.get(v, url404) == null;
            assert err404Hits.get() == 1;

            MockItem item404 = new MockItem("movie", "Proyecto Fin del mundo", "pf-404");
            item404.poster = url404;
            assert PosterLoader.shouldDrawPlaceholder(v, item404);
            DetailMeta.State detail = Panels.of(v).detailMeta;
            for (String unavailableLogo : Arrays.asList(url404, url500)) {
                JSONObject meta = new JSONObject().put("logo", unavailableLogo);
                DetailMeta.resolve(detail, item404, meta, null, null);
                DetailMeta.drawTitle(v, item404, meta);
            }
            assert v.drawnTexts.equals(Arrays.asList(item404.getName(), item404.getName())) && v.boxCalls == 0;

            MockItem itemLoaded = new MockItem("movie", "Con Poster", "ok-1");
            itemLoaded.poster = redirUrl;
            assert !PosterLoader.shouldDrawPlaceholder(v, itemLoaded);

            // 3f. Rechazo de respuestas > 5 MB
            PosterLoader.FetchResult huge = PosterLoader.fetchNetwork(base + "/huge-stream");
            assert huge.status == PosterLoader.STATUS_INVALID && huge.bytes == null;

            // 4. Poda LRU en caché de disco por límite de archivos y tamaño
            File pruneRoot = Files.createTempDirectory("poster_prune_test").toFile();
            try {
                File pDir = PosterLoader.posterDir(pruneRoot);
                pDir.mkdirs();
                byte[] block = new byte[1000];
                long baseTime = System.currentTimeMillis() - 120_000L;
                File[] imgs = new File[5];
                for (int i = 0; i < 5; i++) {
                    imgs[i] = new File(pDir, "img_" + i + ".img");
                    try (FileOutputStream fos = new FileOutputStream(imgs[i])) { fos.write(block); }
                    imgs[i].setLastModified(baseTime + i * 5000L);
                }
                File staleTmp = new File(pDir, "orphan.tmp");
                staleTmp.createNewFile();
                staleTmp.setLastModified(baseTime);

                // Poda por cantidad (máx 3 archivos) -> elimina img_0, img_1 y orphan.tmp
                int delCount = PosterLoader.pruneDiskCache(pruneRoot, 3, 10_000L);
                assert delCount == 2;
                assert !imgs[0].exists() && !imgs[1].exists() && !staleTmp.exists();
                assert imgs[2].exists() && imgs[3].exists() && imgs[4].exists();

                // Poda por tamaño (máx 2000 bytes) -> elimina img_2 y conserva img_3, img_4
                int delBytes = PosterLoader.pruneDiskCache(pruneRoot, 10, 2000L);
                assert delBytes == 1;
                assert !imgs[2].exists() && imgs[3].exists() && imgs[4].exists();
            } finally {
                File pDir = PosterLoader.posterDir(pruneRoot);
                if (pDir != null && pDir.isDirectory()) {
                    for (File f : pDir.listFiles()) f.delete();
                    pDir.delete();
                }
                pruneRoot.delete();
            }

            // 5. Iniciales y drawPlaceholder limpio (v.box + v.text)
            assert "PF".equals(PosterLoader.initials("Proyecto Fin del mundo"));
            assert "MS".equals(PosterLoader.initials("Mi Serie"));
            assert "AV".equals(PosterLoader.initials("Avatar"));
            assert "QM".equals(PosterLoader.initials("\u00bfQui\u00e9n mat\u00f3?"));
            assert "X".equals(PosterLoader.initials("X"));
            assert "TV".equals(PosterLoader.initials(""));
            assert "TV".equals(PosterLoader.initials(null));
            assert "TV".equals(PosterLoader.initials("..."));
            assert PosterLoader.isUnavailable("");
            assert PosterLoader.isUnavailable(null);

            MockItem emptyItem = new MockItem("movie", "Proyecto Fin del mundo", "pf-empty");
            emptyItem.poster = "";
            assert PosterLoader.shouldDrawPlaceholder(v, emptyItem);
            v.drawnTexts.clear();
            int boxesBefore = v.boxCalls;
            PosterLoader.drawPlaceholder(v, emptyItem, 20f, 30f, 160f, 240f);
            assert v.boxCalls >= boxesBefore + 3;
            assert v.drawnTexts.contains("PF");
        } finally {
            server.stop(0);
            File pDir = PosterLoader.posterDir(cacheDir);
            if (pDir != null && pDir.isDirectory()) {
                for (File f : pDir.listFiles()) f.delete();
                pDir.delete();
            }
            cacheDir.delete();
            PosterLoader.resetForTests();
            android.os.SystemClock.now = 10_000L;
        }
    }

    static void testModals() {
        MockCtrl ctrl = new MockCtrl();
        MockCinema v = new MockCinema(ctrl);
        Canvas canvas = new Canvas();
        v.page = "settings";

        // 1. Búfer de reproducción (bufferMs) sin invocar setModal("buffer")
        ctrl.prefs = new JSONObject()
            .put("bufferMs", 15000)
            .put("profileId", "p1")
            .put("profiles", new JSONArray()
                .put(new JSONObject().put("id", "p1").put("name", "Principal").put("avatar", 0).put("hasPin", false))
                .put(new JSONObject().put("id", "p2").put("name", "Invitado").put("avatar", 2).put("hasPin", true)))
            .put("parental", new JSONObject()
                .put("enabled", false)
                .put("hasPin", true)
                .put("blockedChannels", new JSONArray().put("ch-2"))
                .put("blockedCategories", new JSONObject().put("live", new JSONArray().put("c1"))));
        Panels.update(v);
        Panels p = Panels.of(v);
        p.sub = 1;
        p.index = 3; // Búfer de reproducción
        ctrl.modalCalls.clear();
        ctrl.settingCalls.clear();
        p.select(v);
        assert ctrl.modalCalls.isEmpty();
        assert "buffer".equals(p.modals.active) && p.modals.bufferSavedIdx == 2 && p.modals.index == 2;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        boolean sawBufTitle = false;
        for (String s : v.drawnTexts) if ("Búfer de reproducción".equals(s)) sawBufTitle = true;
        assert sawBufTitle;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert p.modals.index == 3;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.settingCalls.contains("bufferMs=20000") && p.modals.bufferSavedIdx == 3;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_BACK));
        assert !p.modals.isOpen();

        // 2. Red: testNetwork() y limpieza inmediata de modal sin exponer v.base
        ctrl.server = new JSONObject().put("host", "portal.xuper.local").put("server_protocol", "https").put("timezone", "America/Santo_Domingo");
        ctrl.diagnostics = "";
        ctrl.catalogReady = true;
        ctrl.catalogMessage = "169 canales RD";
        ctrl.networkTestCalls = 0;
        p.sub = 0;
        p.index = 4; // Red
        p.select(v);
        assert "network".equals(p.modals.active);
        assert ctrl.networkTestCalls == 1;
        assert ctrl.modal.isEmpty();
        assert p.modals.netDiagLine.contains("42 ms") && p.modals.netState == 1;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        boolean sawNetTitle = false;
        for (String s : v.drawnTexts) if ("Estado de red y servidor".equals(s)) sawNetTitle = true;
        assert sawNetTitle;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !p.modals.isOpen();

        // 3. Licencias: desplazamiento y cierre en Cinema
        p.sub = 0;
        p.index = 7; // Licencias
        p.select(v);
        assert "licenses".equals(p.modals.active) && p.modals.scroll == 0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert p.modals.scroll == 1;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        boolean sawLicTitle = false;
        for (String s : v.drawnTexts) if ("Licencias y créditos".equals(s)) sawLicTitle = true;
        assert sawLicTitle;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !p.modals.isOpen();

        // 4. Perfiles y teclado PIN (sin setRoute("profiles"))
        ctrl.routeCalls.clear();
        ctrl.profileCalls.clear();
        p.sub = 0;
        p.index = 2; // Cambiar de perfil
        p.select(v);
        assert ctrl.routeCalls.isEmpty();
        assert "profiles".equals(p.modals.active) && p.modals.profItems.size() == 2 && p.modals.index == 0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert p.modals.index == 1; // Invitado (hasPin=true)
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert "pin".equals(p.modals.active);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + 1));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + 2));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + 3));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_9));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DEL));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + 4));
        assert "1234".equals(p.modals.pinInput) && p.modals.pinKey == 11;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !p.modals.isOpen() && ctrl.profileCalls.contains("select:p2:1234");

        // PIN de perfil y eliminación de perfil secundario con PIN
        p.modals.open(v, "profiles", "2.3p5");
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert "pin".equals(p.modals.active);
        for (int d : new int[]{1, 2, 3, 4}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        for (int d : new int[]{5, 6, 7, 8}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.pinCalls.contains("profile:1234->5678:p2");
        assert "profiles".equals(p.modals.active);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert "pin".equals(p.modals.active);
        for (int d : new int[]{5, 6, 7, 8}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.profileCalls.contains("delete:p2:Invitado:2:5678");
        p.modals.close(v);

        // 5. Control parental: activar, cambiar PIN, categorías, canales y unlock
        ctrl.parentalCalls.clear();
        ctrl.pinCalls.clear();
        p.sub = 2;
        p.index = 0;
        p.select(v);
        assert "pin".equals(p.modals.active);
        for (int d : new int[]{2, 4, 6, 8}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.parentalCalls.contains("enabled:true:2468");

        p.sub = 2;
        p.index = 1;
        p.select(v);
        for (int d : new int[]{2, 4, 6, 8}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        for (int d : new int[]{1, 3, 5, 7}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.pinCalls.contains("parental:2468->1357:");

        ctrl.categoriesMap.put("live", Arrays.asList(
            new JSONObject().put("category_id", "c1").put("category_name", "Deportes"),
            new JSONObject().put("category_id", "c2").put("category_name", "Noticias")));
        p.sub = 2;
        p.index = 2;
        p.select(v);
        assert "parental-categories".equals(p.modals.active) && p.modals.catIds.size() == 2 && p.modals.catBlocked[0];
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.parentalCalls.contains("block::live:c2:1357");
        p.modals.close(v);

        MockItem ch1 = new MockItem("live", "Canal 1", "ch-1");
        MockItem ch2 = new MockItem("live", "Canal Adultos", "ch-2");
        ctrl.catalogsMap.put("live", Arrays.<TvItem>asList(ch1, ch2));
        p.sub = 2;
        p.index = 3;
        p.select(v);
        assert "parental-channels".equals(p.modals.active) && p.modals.chanItems.size() == 2 && !p.modals.chanBlocked[0] && p.modals.chanBlocked[1];
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.parentalCalls.contains("block:ch-1:::1357");
        p.modals.close(v);

        ctrl.unlockCalls.clear();
        ctrl.modalData = new JSONObject().put("name", "Canal Adultos");
        ctrl.modal = "unlock";
        Panels.update(v);
        assert ctrl.modal.isEmpty() && "pin".equals(p.modals.active);
        for (int d : new int[]{1, 3, 5, 7}) assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_0 + d));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.unlockCalls.contains("1357") && !p.modals.isOpen();

        // 6. Audio y Subtítulos sobre reproducción (overMedia)
        ctrl.player = new MockItem("movie", "Película Demo", "mov-aud");
        ctrl.dur = 5400.0;
        ctrl.playback = new JSONObject()
            .put("audioTrack", 1)
            .put("audioTracks", new JSONArray()
                .put(new JSONObject().put("id", 1).put("name", "Español"))
                .put(new JSONObject().put("id", 2).put("name", "Inglés")))
            .put("subtitleTrack", -1)
            .put("subtitleTracks", new JSONArray()
                .put(new JSONObject().put("id", 10).put("name", "Español (SRT)")));
        Panels.update(v);
        ctrl.controlCalls.clear();
        p.modals.open(v, "audio", "2.3p5");
        assert "audio".equals(p.modals.active) && p.modals.trackIds.length == 2 && p.modals.index == 0;
        assert Panels.draw(v, canvas);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.controlCalls.contains("audio=2") && !p.modals.isOpen();

        ctrl.controlCalls.clear();
        ctrl.settingCalls.clear();
        p.modals.open(v, "subtitle", "2.3p5");
        assert "subtitle".equals(p.modals.active) && p.modals.trackIds.length == 2 && p.modals.index == 0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.settingCalls.contains("subtitlesOff=false") && ctrl.controlCalls.contains("subtitle=10");
        ctrl.player = null;
        Panels.update(v);

        // 7. Eliminar grabación en Cinema (record-delete) sin setModal
        ctrl.recordsList = Arrays.asList(new JSONObject().put("title", "Partido Final"));
        ctrl.recordingCalls.clear();
        ctrl.modalCalls.clear();
        v.page = "recordings";
        Panels.update(v);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.modalCalls.isEmpty() && "record-delete".equals(p.modals.active) && p.modals.index == 0;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.recordingCalls.contains("delete:Partido Final") && !p.modals.isOpen();

        // 8. Señales deportivas (sports-signals) interceptado y reproducido
        MockItem sig1 = new MockItem("live", "ESPN", "sig-1");
        sig1.originalName = "ESPN HD"; sig1.quality = "1080p"; sig1.category = "Deportes";
        MockItem sig2 = new MockItem("live", "Fox Sports", "sig-2");
        sig2.originalName = "Fox Sports 2"; sig2.quality = "720p"; sig2.category = "Deportes";
        ctrl.signalsList = Arrays.<TvItem>asList(sig1, sig2);
        ctrl.sportsActiveTitle = "Final Liga";
        ctrl.playedCalls.clear();
        ctrl.modal = "sports-signals";
        Panels.update(v);
        assert ctrl.modal.isEmpty() && "sports-signals".equals(p.modals.active) && p.modals.signalItems.size() == 2;
        assert Panels.draw(v, canvas);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert ctrl.playedCalls.contains("sig-2") && !p.modals.isOpen();

        // 9. Panel Cinema "Información y reparto" (info-cast): apertura, refresco TMDB, scroll y Ver tráiler
        MockItem infoMovie = new MockItem("movie", "Película Épica", "mov-info-1");
        infoMovie.year = 2024;
        infoMovie.duration = 7500.0;
        ctrl.detail = infoMovie;
        ctrl.histItems.clear();
        ctrl.trailerCalls.clear();
        ctrl.meta = new JSONObject()
            .put("plot", "Sinopsis breve inicial…")
            .put("trailers", new JSONArray().put(new JSONObject().put("url", "https://youtu.be/demo123")));
        Tmdb.putCachedForTest(infoMovie, null, null);
        v.page = "detail";
        Panels.update(v);
        Panels.details(v);
        String[] optsMenu = p.menu(v);
        assert optsMenu.length == 4 && Modals.INFO_CAST.equals(optsMenu[2]);
        p.index = 2;
        p.select(v);
        assert "info-cast".equals(p.modals.active) && !p.modals.infoHasTmdb;
        assert "https://youtu.be/demo123".equals(p.modals.infoTrailerUrl);
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        boolean sawInfoTitle = false, sawTrailerBtn = false;
        for (String s : v.drawnTexts) {
            if ("Película Épica".equals(s)) sawInfoTitle = true;
            if ("Ver tráiler".equals(s)) sawTrailerBtn = true;
        }
        assert sawInfoTitle && sawTrailerBtn;

        // Refresco en vivo al completarse Tmdb.prefetch con sinopsis extensa y reparto completo
        String longOverview = "Una expedición científica cruza la cordillera más remota del continente para descifrar una señal misteriosa transmitida desde las profundidades del glaciar. "
            + "Durante el recorrido deberán superar tormentas extremas, fallos técnicos y dilemas éticos mientras descubren que el mensaje revela un pasado oculto capaz de cambiar la historia moderna para siempre. "
            + "Cada miembro del equipo enfrenta sus propios límites físicos y emocionales en una carrera contrarreloj antes de que llegue el invierno polar.";
        String[] fullCast = {"Actor Uno", "Actor Dos", "Actor Tres", "Actor Cuatro", "Actor Cinco", "Actor Seis", "Actor Siete", "Actor Ocho", "Actor Nueve", "Actor Diez"};
        Tmdb.Summary richSum = new Tmdb.Summary(
            8.3, 2500, 2024, 125, 0, 0,
            new String[]{"Ciencia ficción", "Aventura", "Drama", "Misterio"},
            "El silencio guarda la respuesta.", "",
            longOverview, "Elena Gómez", fullCast, "Epic Movie Original", "2024-11-15"
        );
        Tmdb.putCachedForTest(infoMovie, "ok", richSum);
        Panels.update(v);
        assert p.modals.infoHasTmdb && p.modals.infoHasRating && "★ 8.3".equals(p.modals.infoRatingText);
        assert p.modals.infoLines.size() > Modals.INFO_VISIBLE;
        String joinedInfo = String.join("\\n", p.modals.infoLines);
        assert joinedInfo.contains("Elena Gómez") && joinedInfo.contains("Actor Diez") && joinedInfo.contains("Epic Movie Original");
        assert joinedInfo.contains("Ciencia ficción") && joinedInfo.contains("Misterio");
        assert p.modals.scroll == 0 && !p.modals.scrollLabel.isEmpty();
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_DOWN));
        assert p.modals.scroll == 1;
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_UP));
        assert p.modals.scroll == 0;
        v.drawnTexts.clear();
        assert Panels.draw(v, canvas);
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_RIGHT));
        assert p.modals.index == 1; // Cerrar
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_LEFT));
        assert p.modals.index == 0; // Ver tráiler
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_DPAD_CENTER));
        assert !p.modals.isOpen() && ctrl.trailerCalls.contains("https://youtu.be/demo123");

        // Sin tráiler: solo botón Cerrar y cierre con Atrás
        ctrl.meta = new JSONObject().put("plot", "Solo sinopsis local.");
        p.modals.openInfoCast(v, infoMovie, "2.4p3");
        assert "info-cast".equals(p.modals.active) && p.modals.infoTrailerUrl.isEmpty();
        assert Panels.key(v, new KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_BACK));
        assert !p.modals.isOpen();
        Tmdb.putCachedForTest(infoMovie, null, null);
    }

    static void testTmdb() throws Exception {
        String token = "0123456789abcdef0123456789abcdef";
        assert token.equals(Tmdb.normalizeCredential(" Bearer " + token + " "));
        assert Tmdb.normalizeCredential(token + "\\nmore").isEmpty();
        assert Tmdb.normalizeCredential("   ").isEmpty();

        JSONArray movies = new JSONArray()
            .put(new JSONObject().put("id", 20).put("title", "Una película").put("release_date", "1990-04-17"))
            .put(new JSONObject().put("id", 30).put("title", "Una película").put("release_date", "2020-05-03"));
        assert Tmdb.match(movies, "UNA PELICULA", "", 2020, false) == 30;
        assert Tmdb.match(movies, "Una película", "", 0, false) == -1;
        assert Tmdb.match(movies, "Una película", "", 1991, false) == 0;
        assert Tmdb.match(movies, "Una película dos", "", 2020, false) == 0;

        JSONObject show = new JSONObject().put("id", 42).put("name", "La Serie")
            .put("original_name", "The Series").put("first_air_date", "2023-04-30")
            .put("number_of_seasons", 2).put("number_of_episodes", 16)
            .put("overview", "Entretenimiento televisivo.").put("vote_count", 450).put("vote_average", 7.25)
            .put("created_by", new JSONArray().put(new JSONObject().put("name", "Ana")))
            .put("credits", new JSONObject().put("cast", new JSONArray()
                .put(new JSONObject().put("name", "José"))));
        assert Tmdb.match(new JSONArray().put(show), "Serie", "The Series", 2023, true) == 42;
        String description = Tmdb.describe(show, true);
        assert description.contains("Temporadas: 2") && description.contains("Episodios: 16");
        assert description.contains("Creación: Ana") && description.contains("Reparto: José");
        assert description.contains("Entretenimiento televisivo.") && description.contains("450 votos");
        assert !description.contains("null") && !description.contains("Duración");

        Tmdb.Summary series = Tmdb.extractSummary(show, true);
        assert series.year == 2023 && series.seasons == 2 && series.episodes == 16 && series.runtime == 0;
        assert "Entretenimiento televisivo.".equals(series.overview) && "Ana".equals(series.director);
        assert Arrays.equals(series.cast, new String[]{"José"});
        assert "The Series".equals(series.originalTitle) && "2023-04-30".equals(series.releaseDate);
        JSONArray cast = new JSONArray().put(new JSONObject()).put(null);
        for (int i = 0; i < 15; i++) cast.put(new JSONObject().put("name", "Actor " + i));
        JSONObject movie = new JSONObject().put("release_date", "2018-11-08").put("runtime", 86)
            .put("vote_count", 200).put("vote_average", 7.4).put("tagline", "Una Navidad diferente")
            .put("genres", new JSONArray().put(new JSONObject().put("name", "Animación"))
                .put(new JSONObject().put("name", "Comedia")))
            .put("original_title", "Original Film").put("overview", "Primer párrafo.\\nSegundo párrafo.")
            .put("credits", new JSONObject().put("cast", cast).put("crew", new JSONArray()
                .put(new JSONObject().put("job", "Writer").put("name", "Guionista"))
                .put(new JSONObject().put("job", "Director").put("name", "Luz"))
                .put(new JSONObject().put("job", "Director").put("name", "Paz"))));
        Tmdb.Summary summary = Tmdb.extractSummary(movie, false);
        assert summary.year == 2018 && summary.runtime == 86 && summary.rating == 7.4 && summary.voteCount == 200;
        assert summary.seasons == 0 && summary.episodes == 0;
        assert Arrays.equals(summary.genres, new String[]{"Animación", "Comedia"});
        assert "Una Navidad diferente".equals(summary.tagline);
        assert summary.logoUrl.isEmpty();
        assert "Primer párrafo.\\nSegundo párrafo.".equals(summary.overview);
        assert "Luz, Paz".equals(summary.director) && "Original Film".equals(summary.originalTitle);
        assert "2018-11-08".equals(summary.releaseDate) && summary.cast.length == 12;
        for (int i = 0; i < summary.cast.length; i++) assert ("Actor " + i).equals(summary.cast[i]);
        assert Tmdb.describe(movie, false).contains("Dirección: Luz, Paz");
        Tmdb.Summary legacy = new Tmdb.Summary(0, 0, 0, 0, 0, 0, null, null, null);
        assert legacy.overview.isEmpty() && legacy.director.isEmpty() && legacy.cast.length == 0;
    }

    static void testTmdbInFlight() throws Exception {
        MockItem movie = new MockItem("movie", "Una película", "active-movie");
        MockItem sameTitle = new MockItem("movie", "UNA PELÍCULA", "other-catalog-id");
        MockItem series = new MockItem("series", "Una película", "same-series");
        assert !Tmdb.isInFlight(null) && !Tmdb.isInFlight(movie);
        java.lang.reflect.Field pending = Tmdb.class.getDeclaredField("IN_FLIGHT");
        java.lang.reflect.Field cache = Tmdb.class.getDeclaredField("CACHE");
        pending.setAccessible(true);
        cache.setAccessible(true);
        @SuppressWarnings("unchecked") Map<String, Object> prefetches = (Map<String, Object>) pending.get(null);
        String key = Tmdb.cacheKey(movie);
        synchronized (cache.get(null)) {
            prefetches.put(key, new Object());
            try {
                assert Tmdb.isInFlight(movie) && Tmdb.isInFlight(sameTitle);
                assert !Tmdb.isInFlight(series);
            } finally {
                prefetches.remove(key);
            }
        }
        assert !Tmdb.isInFlight(movie);
    }

    static void testTmdbLogo() throws Exception {
        String cdn = "https://image.tmdb.org/t/p/w500/";
        JSONArray logos = new JSONArray()
            .put(new JSONObject().put("file_path", "/without-language.png").put("vote_average", 10.0))
            .put(new JSONObject().put("file_path", "/english.png").put("iso_639_1", "en").put("aspect_ratio", 2.0))
            .put(new JSONObject().put("file_path", "/vector.SVG").put("iso_639_1", "es").put("aspect_ratio", 2.0).put("vote_average", 10.0))
            .put(new JSONObject().put("iso_639_1", "es").put("aspect_ratio", 2.0).put("vote_average", 10.0));
        JSONObject details = new JSONObject().put("images", new JSONObject().put("logos", logos)).put("logo", "/fallback.png");
        assert (cdn + "english.png").equals(Tmdb.selectBestLogo(details));

        logos.put(new JSONObject().put("file_path", "/square.png").put("iso_639_1", "es").put("aspect_ratio", 1.0).put("vote_average", 9.0));
        assert (cdn + "square.png").equals(Tmdb.selectBestLogo(details));
        logos.put(new JSONObject().put("file_path", "/wide.png").put("iso_639_1", "es")
            .put("aspect_ratio", 1.2).put("vote_average", 8.0).put("vote_count", 5));
        assert (cdn + "wide.png").equals(Tmdb.selectBestLogo(details));
        logos.put(new JSONObject().put("file_path", "/higher-rating.png").put("iso_639_1", "es")
            .put("aspect_ratio", 2.0).put("vote_average", 8.5).put("vote_count", 2));
        assert (cdn + "higher-rating.png").equals(Tmdb.selectBestLogo(details));
        logos.put(new JSONObject().put("file_path", "/most-votes.png").put("iso_639_1", "es")
            .put("aspect_ratio", 2.0).put("vote_average", 8.5).put("vote_count", 4));
        logos.put(new JSONObject().put("file_path", "/tie.png").put("iso_639_1", "es")
            .put("aspect_ratio", 2.0).put("vote_average", 8.5).put("vote_count", 4));
        assert (cdn + "most-votes.png").equals(Tmdb.extractSummary(details, false).logoUrl);
        assert (cdn + "most-votes.png").equals(Tmdb.extractSummary(details, true).logoUrl);

        JSONArray untagged = new JSONArray().put(new JSONObject().put("file_path", "/other.png").put("iso_639_1", "fr"))
            .put(new JSONObject().put("file_path", "/untagged.png").put("iso_639_1", null));
        assert (cdn + "untagged.png").equals(Tmdb.selectBestLogo(
            new JSONObject().put("images", new JSONObject().put("logos", untagged))));
        JSONArray unsupported = new JSONArray().put(new JSONObject().put("file_path", "/vector.svg?name=a.png"));
        assert (cdn + "fallback.png").equals(Tmdb.selectBestLogo(new JSONObject()
            .put("images", new JSONObject().put("logos", unsupported)).put("logo", "/fallback.png")));
        assert Tmdb.selectBestLogo(new JSONObject().put("logo", "/vector.svg")).isEmpty();
        assert Tmdb.selectBestLogo(null).isEmpty();
        assert new Tmdb.Summary(0, 0, 0, 0, 0, 0, null, null).logoUrl.isEmpty();
    }

    static void testDetailMeta() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        final int[] prefetches = {0};
        android.content.Context context = new android.content.Context() {
            @Override public android.content.SharedPreferences getSharedPreferences(String name, int mode) {
                if ("ff_tmdb".equals(name)) prefetches[0]++;
                return super.getSharedPreferences(name, mode);
            }
        };
        MockCinema v = new MockCinema(ctrl) {
            @Override public android.content.Context getContext() { return context; }
        };
        Panels panels = Panels.of(v);
        DetailMeta.State state = panels.detailMeta;
        MockItem movie = new MockItem("movie", "Película de prueba", "meta-movie");
        ctrl.detail = movie;
        ctrl.meta = new JSONObject().put("rating", 8.4).put("year", "2019")
            .put("genre", "Animación, ANIMACIÓN, Comedia extraordinariamente larga, Aventura, Familiar");
        panels.sync(v);
        panels.sync(v);
        assert prefetches[0] == 1;
        assert "2019".equals(state.primaryText) && state.plotY == DetailMeta.PLOT_Y_NORMAL;

        Tmdb.Summary movieSummary = new Tmdb.Summary(7.2, 250, 2018, 86, 0, 0,
            new String[]{"Fantasía"}, "Una Navidad diferente");
        Tmdb.putCachedForTest(movie, "", movieSummary);
        panels.sync(v);
        assert prefetches[0] == 1;
        assert "★ 8.4".equals(state.ratingText) && state.ratingColor == DetailMeta.RATING_HIGH;
        assert "2019 · 86 min".equals(state.primaryText);
        assert state.pillCount == 3 && "Animación".equals(state.pillTexts[0]);
        assert state.pillTexts[1].endsWith("…") && "Aventura".equals(state.pillTexts[2]);
        for (int i = 0; i < state.pillCount; i++) {
            assert state.pillWidths[i] <= DetailMeta.MAX_PILL_WIDTH;
            assert state.pillXs[i] + state.pillWidths[i] <= DetailMeta.START_X + DetailMeta.MAX_ROW_WIDTH;
        }
        DetailMeta.draw(v, movie);
        assert state.plotY == DetailMeta.PLOT_Y_WITH_TAGLINE;
        assert v.drawnTexts.containsAll(Arrays.asList("★ 8.4", "2019 · 86 min", "Una Navidad diferente"));

        MockItem series = new MockItem("series", "Serie de prueba", "meta-series");
        ctrl.detail = series;
        ctrl.meta = new JSONObject().put("tagline", "Frase local");
        ctrl.episodes = Arrays.<TvItem>asList(new MockItem("series", "A", "a", true, 1, 1),
            new MockItem("series", "B", "b", true, 1, 2), null,
            new MockItem("series", "C", "c", true, 2, 1));
        Tmdb.Summary seriesSummary = new Tmdb.Summary(6.1, 10, 2021, 0, 5, 30,
            new String[]{"Drama"}, "Frase de TMDB");
        Tmdb.putCachedForTest(series, "", seriesSummary);
        panels.sync(v);
        assert prefetches[0] == 2;
        assert "2021 · 2 temp. · 3 ep.".equals(state.primaryText);
        assert state.hasRating && state.ratingColor == DetailMeta.RATING_MID;
        assert state.pillCount == 1 && "Drama".equals(state.pillTexts[0]);
        assert "Frase local".equals(state.tagline);
        ctrl.episodes = Collections.emptyList();
        panels.sync(v);
        assert "2021 · 5 temp. · 30 ep.".equals(state.primaryText) && prefetches[0] == 2;

        MockItem sparse = new MockItem("movie", "Sin metadatos", "meta-sparse");
        sparse.year = 2001;
        ctrl.detail = sparse;
        ctrl.meta = null;
        panels.sync(v);
        assert "2001 · Película".equals(state.primaryText) && prefetches[0] == 3;
        assert !state.hasRating && state.pillCount == 0 && state.tagline.isEmpty();
        assert state.plotY == DetailMeta.PLOT_Y_NORMAL;
        assert DetailMeta.ratingColorFor(7.5) == DetailMeta.RATING_HIGH;
        assert DetailMeta.ratingColorFor(7.49) == DetailMeta.RATING_MID;
        assert DetailMeta.ratingColorFor(6.0) == DetailMeta.RATING_MID;
        assert DetailMeta.ratingColorFor(5.99) == DetailMeta.RATING_LOW;

        ctrl.detail = null;
        panels.sync(v);
        ctrl.detail = series;
        panels.sync(v);
        assert prefetches[0] == 4;
        Tmdb.putCachedForTest(movie, null, null);
        Tmdb.putCachedForTest(series, null, null);
    }

    static void testDetailSynopsis() throws Exception {
        DetailMeta.State state = new DetailMeta.State();
        MockItem movie = new MockItem("movie", "Película de prueba", "plot-movie");
        String overview = String.join(" ", Collections.nCopies(25, "Un viaje para volver a casa."));
        Tmdb.Summary summary = new Tmdb.Summary(0, 0, 0, 0, 0, 0, null, "", "",
            overview, "Dirección TMDB", new String[]{"Eva", "Luis", "Nora", "Iván"}, "", "");
        JSONObject local = new JSONObject().put("plot", "Una vista parcial...").put("director", "Cineasta local");
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert !DetailMeta.resolve(state, movie, local, null, summary);
        assert !state.plotLines[0].isEmpty() && !state.plotLines[1].isEmpty();
        assert !state.plotLines[0].endsWith("…") && !state.plotLines[1].endsWith("…") && state.plotLines[2].endsWith("…");
        String visible = String.join(" ", state.plotLines);
        assert overview.startsWith(visible.substring(0, visible.length() - 1));
        android.graphics.Paint paint = new android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG);
        paint.setTextSize(DetailMeta.PLOT_SIZE);
        for (String line : state.plotLines) assert paint.measureText(line) <= DetailMeta.PLOT_WIDTH;
        assert "Dirección: Cineasta local · Reparto: Eva, Luis, Nora".equals(state.creditsText);

        local.put("cast", new JSONArray().put("Mara").put("Eva"));
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert "Dirección: Cineasta local · Reparto: Mara, Eva, Luis".equals(state.creditsText);

        JSONArray localCast = new JSONArray().put("Mara").put(new JSONObject().put("name", "Sofía"))
            .put("MARA").put(null).put("Álex").put("Yara");
        local.put("cast", localCast);
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert "Dirección: Cineasta local · Reparto: Mara, Sofía, Álex".equals(state.creditsText);
        localCast.remove(0);
        localCast.put("Otra persona");
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert "Dirección: Cineasta local · Reparto: Sofía, MARA, Álex".equals(state.creditsText);
        local.put("director", String.join(" ", Collections.nCopies(20, "Cineasta")));
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert state.creditsText.contains(" · Reparto:") && state.creditsWidth <= DetailMeta.MAX_ROW_WIDTH;

        local.put("director", "Cineasta local").put("cast", "Nico, Eva; Mónica");
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert "Dirección: Cineasta local · Reparto: Nico, Eva, Mónica".equals(state.creditsText);
        local.put("cast", new JSONArray().put("Raúl").put("Eva").toString());
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert "Dirección: Cineasta local · Reparto: Raúl, Eva, Luis".equals(state.creditsText);
        local.put("cast", "[");
        assert DetailMeta.resolve(state, movie, local, null, summary);
        assert "Dirección: Cineasta local · Reparto: Eva, Luis, Nora".equals(state.creditsText);

        MockItem series = new MockItem("series", "Serie de prueba", "plot-series");
        Tmdb.Summary seriesSummary = new Tmdb.Summary(0, 0, 0, 0, 0, 0, null, "", "",
            "Un relato breve.\\nDos voces.", "Ana", null, "", "");
        JSONObject seriesMeta = new JSONObject().put("plot", "Una versión local mucho más larga pero que se corta…");
        assert DetailMeta.resolve(state, series, seriesMeta, null, seriesSummary);
        assert "Un relato breve. Dos voces.".equals(state.plotLines[0]);
        assert state.plotLines[1].isEmpty() && state.plotLines[2].isEmpty();
        assert "Creación: Ana".equals(state.creditsText);
        seriesMeta.put("plot", "La sinopsis completa del portal, con más información sobre esta serie.");
        assert DetailMeta.resolve(state, series, seriesMeta, null, seriesSummary);
        assert seriesMeta.optString("plot").equals(String.join(" ", state.plotLines).trim());

        assert DetailMeta.resolve(state, movie, null, null, null);
        assert Arrays.equals(state.plotLines, new String[]{"", "", ""});
        assert state.creditsText.isEmpty() && state.creditsWidth == 0f;
    }

    static void testDetailDrawing() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        List<Float> baselines = new ArrayList<>();
        List<Float> sizes = new ArrayList<>();
        List<Integer> colors = new ArrayList<>();
        List<Float> boxBottoms = new ArrayList<>();
        MockCinema v = new MockCinema(ctrl) {
            @Override void text(String text, float x, float y, float size, int color, float width, boolean bold) {
                super.text(text, x, y, size, color, width, bold);
                baselines.add(y);
                sizes.add(size);
                colors.add(color);
            }
            @Override void box(float x, float y, float w, float h, int color, float radius) {
                boxBottoms.add(y + h);
            }
        };
        MockItem movie = new MockItem("movie", "Película", "layout-movie");
        ctrl.detailLoading = true;
        DetailMeta.draw(v, movie);
        assert v.drawnTexts.equals(Arrays.asList("Cargando información…"));
        assert baselines.equals(Arrays.asList(216f));

        DetailMeta.State state = Panels.of(v).detailMeta;
        JSONObject local = new JSONObject().put("plot", String.join(" ", Collections.nCopies(20, "Un viaje a la estación.")))
            .put("director", "Cineasta del equipo internacional")
            .put("cast", new JSONArray().put("Primera actriz").put("Segundo actor").put("Tercera actriz"));
        assert DetailMeta.resolve(state, movie, local, null, null);
        v.drawnTexts.clear(); baselines.clear(); sizes.clear(); colors.clear();
        DetailMeta.draw(v, movie);
        assert v.drawnTexts.subList(1, 4).equals(Arrays.asList(state.plotLines));
        assert v.drawnTexts.get(4).equals(state.creditsText);
        assert baselines.subList(1, 5).equals(Arrays.asList(216f, 237f, 258f, 284f));
        assert boxBottoms.equals(Arrays.asList(289f));

        local.put("tagline", "Una aventura en familia");
        assert DetailMeta.resolve(state, movie, local, null, null);
        v.drawnTexts.clear(); baselines.clear(); sizes.clear(); colors.clear(); boxBottoms.clear();
        DetailMeta.draw(v, movie);
        assert v.drawnTexts.get(1).equals("Una aventura en familia");
        assert v.drawnTexts.subList(2, 5).equals(Arrays.asList(state.plotLines));
        assert baselines.subList(1, 6).equals(Arrays.asList(206f, 226f, 247f, 268f, 292f));
        assert sizes.subList(1, 6).equals(Arrays.asList(15f, 18f, 18f, 18f, 15f));
        assert colors.subList(1, 6).equals(Arrays.asList(DetailMeta.DIM, DetailMeta.WHITE, DetailMeta.WHITE,
            DetailMeta.WHITE, DetailMeta.DIM));
        assert boxBottoms.equals(Arrays.asList(210f, 297f));

        local.put("plot", "").put("director", "Ana").put("cast", new JSONArray());
        assert DetailMeta.resolve(state, movie, local, null, null);
        v.drawnTexts.clear(); baselines.clear(); boxBottoms.clear();
        DetailMeta.draw(v, movie);
        assert v.drawnTexts.equals(Arrays.asList("Película", "Una aventura en familia", "Cargando información…", "Dirección: Ana"));
        assert baselines.get(2) == 226f && boxBottoms.equals(Arrays.asList(210f));
        ctrl.detailLoading = false;
        v.drawnTexts.clear();
        DetailMeta.draw(v, movie);
        assert !v.drawnTexts.contains("Cargando información…");
    }

    static void testDetailTitle() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        MockCinema v = new MockCinema(ctrl);
        DetailMeta.State state = Panels.of(v).detailMeta;
        MockItem series = new MockItem("series", "Serie con logo", "title-series");
        String portalUrl = "https://image.tmdb.org/t/p/w500/portal.png";
        String tmdbUrl = "https://image.tmdb.org/t/p/w500/tmdb.png";
        Tmdb.Summary tmdb = new Tmdb.Summary(8.0, 10, 2024, 0, 1, 8, null, "", tmdbUrl);
        JSONObject meta = new JSONObject().put("logo", "/portal.svg");
        Bitmap banner = new Bitmap(800, 100, Bitmap.Config.ARGB_8888);
        Bitmap square = new Bitmap(300, 300, Bitmap.Config.ARGB_8888);
        List<Bitmap> drawnLogos = new ArrayList<>();
        android.graphics.RectF bounds = new android.graphics.RectF();
        v.g = new Canvas() {
            @Override public void drawBitmap(Bitmap bitmap, android.graphics.Rect src, android.graphics.RectF dst,
                    android.graphics.Paint paint) {
                drawnLogos.add(bitmap);
                bounds.set(dst.left, dst.top, dst.right, dst.bottom);
            }
        };

        assert DetailMeta.resolve(state, series, meta, null, tmdb);
        assert tmdbUrl.equals(state.logoUrl);
        DetailMeta.drawTitle(v, series, meta);
        assert v.drawnTexts.equals(Arrays.asList("Serie con logo")) && drawnLogos.isEmpty();
        assert v.boxCalls == 0;

        v.cache.put(tmdbUrl, banner);
        DetailMeta.drawTitle(v, series, meta);
        assert drawnLogos.equals(Arrays.asList(banner)) && v.drawnTexts.size() == 1;
        assert bounds.left == 52f && bounds.right == 512f && bounds.bottom == 150f;
        assert bounds.bottom - bounds.top == 57.5f;
        assert v.boxCalls == 1;

        meta.put("logo", "/portal.png");
        assert DetailMeta.resolve(state, series, meta, null, tmdb) && portalUrl.equals(state.logoUrl);
        v.cache.put(portalUrl, square);
        DetailMeta.drawTitle(v, series, meta);
        assert drawnLogos.equals(Arrays.asList(banner, square)) && v.drawnTexts.size() == 1;
        assert bounds.left == 52f && bounds.right == 128f && bounds.top == 74f && bounds.bottom == 150f;
        assert v.boxCalls == 1;
        square.recycle();
        DetailMeta.drawTitle(v, series, meta);
        assert v.drawnTexts.size() == 2 && drawnLogos.size() == 2;

        v.cache.put(portalUrl, new Bitmap(1000, 1, Bitmap.Config.ARGB_8888));
        DetailMeta.drawTitle(v, series, meta);
        assert "Serie con logo".equals(v.drawnTexts.get(2)) && drawnLogos.size() == 2 && v.boxCalls == 1;

        MockItem movie = new MockItem("movie", "Película sin logo", "title-movie");
        DetailMeta.drawTitle(v, movie, null);
        assert "Película sin logo".equals(v.drawnTexts.get(3)) && drawnLogos.size() == 2;
        assert DetailMeta.resolve(state, movie, null, null, null) && state.logoUrl.isEmpty();

        for (int[] size : new int[][]{{6000, 500}, {120, 2400}, {500, 490}, {4096, 1}, {1, 4096}}) {
            DetailMeta.computeLogoRect(size[0], size[1], bounds);
            float width = bounds.right - bounds.left;
            float height = bounds.bottom - bounds.top;
            assert bounds.left == 52f && bounds.right <= 512f && bounds.top >= 74f && bounds.bottom == 150f;
            assert width > 0f && height > 0f;
            assert Math.abs((width / height) / ((float) size[0] / size[1]) - 1f) < 0.001f;
        }
    }

    static void testHeroScrimAndProgress() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        List<float[]> rects = new ArrayList<>();
        List<Float> textXs = new ArrayList<>();
        List<Float> textYs = new ArrayList<>();
        List<Float> textSizes = new ArrayList<>();
        List<Integer> textColors = new ArrayList<>();
        MockCinema v = new MockCinema(ctrl) {
            @Override void text(String text, float x, float y, float size, int color, float width, boolean bold) {
                super.text(text, x, y, size, color, width, bold);
                textXs.add(x);
                textYs.add(y);
                textSizes.add(size);
                textColors.add(color);
            }
        };
        v.g = new Canvas() {
            @Override public void drawRect(float l, float t, float r, float b, android.graphics.Paint p) {
                rects.add(new float[]{l, t, r, b});
            }
        };

        // 1. Degradado multicapa del backdrop (drawHeroScrim)
        DetailMeta.drawHeroScrim(null, 555);
        DetailMeta.drawHeroScrim(v, 0);
        DetailMeta.drawHeroScrim(v, -20);
        assert rects.isEmpty();

        for (int h : new int[]{555, 470, 320, 50}) {
            rects.clear();
            DetailMeta.drawHeroScrim(v, h);
            assert rects.size() == 3 : "Esperados 3 velos para h=" + h;
            float[] left = rects.get(0);
            float[] bottom = rects.get(1);
            float[] top = rects.get(2);
            assert left[0] == 320f && left[1] == 0f && left[2] == 1120f && left[3] == h;
            assert bottom[0] == 0f && Math.abs(bottom[1] - h * 0.36f) < 0.01f && bottom[2] == 1280f && bottom[3] == h;
            assert top[0] == 320f && top[1] == 0f && top[2] == 1280f && top[3] == Math.min(84f, h);
        }

        // 2. Búsqueda de elemento reanudable (findResume)
        MockItem movie = new MockItem("movie", "El Grinch", "mov-grinch");
        MockItem movieHist = new MockItem("movie", "El Grinch", "mov-grinch");
        movieHist.duration = 6000.0;
        movieHist.position = 3480.0; // restan 2520s = 42 min

        MockItem series = new MockItem("series", "El juego del calamar", "ser-squid");
        series.id = "sq-1";
        MockItem epHist = new MockItem("series", "Luz roja", "ep-sq-1-3", true, 1, 3);
        epHist.seriesId = "sq-1";
        epHist.duration = 3600.0;
        epHist.position = 2160.0; // restan 1440s = 24 min

        List<TvItem> history = Arrays.<TvItem>asList(movieHist, epHist);
        assert DetailMeta.findResume(null, history) == null;
        assert DetailMeta.findResume(movie, Collections.<TvItem>emptyList()) == null;
        assert DetailMeta.findResume(movie, history) == movieHist;
        assert DetailMeta.findResume(series, history) == epHist;
        assert DetailMeta.findResume(new MockItem("movie", "Otra", "mov-other"), history) == null;

        // 3. Formateo del tiempo restante (formatRemaining)
        assert "".equals(DetailMeta.formatRemaining(null));
        MockItem noProg = new MockItem("movie", "Sin progreso", "mov-none");
        noProg.duration = 5400.0;
        noProg.position = 0.0;
        assert "".equals(DetailMeta.formatRemaining(noProg));
        noProg.duration = 0.0;
        noProg.position = 120.0;
        assert "".equals(DetailMeta.formatRemaining(noProg));

        assert "Restan 42 min".equals(DetailMeta.formatRemaining(movieHist));
        MockItem oneMin = new MockItem("movie", "Final", "mov-1m");
        oneMin.duration = 3600.0; oneMin.position = 3570.0;
        assert "Resta 1 min".equals(DetailMeta.formatRemaining(oneMin));
        MockItem oneHourQuarter = new MockItem("movie", "Larga", "mov-1h15");
        oneHourQuarter.duration = 5400.0; oneHourQuarter.position = 900.0;
        assert "Restan 1 h 15 min".equals(DetailMeta.formatRemaining(oneHourQuarter));
        MockItem twoHours = new MockItem("movie", "Épica", "mov-2h");
        twoHours.duration = 7800.0; twoHours.position = 600.0;
        assert "Restan 2 h".equals(DetailMeta.formatRemaining(twoHours));
        MockItem finished = new MockItem("movie", "Vista", "mov-done");
        finished.completed = true;
        assert "Visto".equals(DetailMeta.formatRemaining(finished));
        MockItem atEnd = new MockItem("movie", "Tope", "mov-end");
        atEnd.duration = 3600.0; atEnd.position = 3600.0;
        assert "Visto".equals(DetailMeta.formatRemaining(atEnd));

        assert "T1 · E3 · Restan 24 min".equals(DetailMeta.formatRemaining(epHist));
        epHist.completed = true;
        assert "T1 · E3 · Visto".equals(DetailMeta.formatRemaining(epHist));
        epHist.completed = false;

        // 4. Sincronización desde Panels.sync + drawProgress
        ctrl.detail = movie;
        ctrl.histItems = new ArrayList<TvItem>(history);
        Panels panels = Panels.of(v);
        panels.sync(v);
        assert "Restan 42 min".equals(panels.detailMeta.progressText);
        assert !panels.detailMeta.progressCompleted;

        v.drawnTexts.clear(); textXs.clear(); textYs.clear(); textSizes.clear(); textColors.clear();
        v.barCalls = 0;
        DetailMeta.drawProgress(v, movieHist);
        assert v.barCalls == 1 && v.lastBarX == 54f && v.lastBarY == 304f && v.lastBarW == 248f;
        assert v.drawnTexts.equals(Arrays.asList("Restan 42 min"));
        assert textXs.get(0) == 314f && textYs.get(0) == 310f && textSizes.get(0) == 15f;
        assert textColors.get(0) == DetailMeta.WHITE;

        // Actualización al cambiar posición y al completar
        movieHist.position = 5400.0; // restan 10 min
        assert DetailMeta.resolve(panels.detailMeta, movie, null, null, null, movieHist);
        assert "Restan 10 min".equals(panels.detailMeta.progressText);
        assert !DetailMeta.resolve(panels.detailMeta, movie, null, null, null, movieHist);

        movieHist.completed = true;
        assert DetailMeta.resolve(panels.detailMeta, movie, null, null, null, movieHist);
        assert "Visto".equals(panels.detailMeta.progressText) && panels.detailMeta.progressCompleted;
        v.drawnTexts.clear(); textColors.clear(); v.barCalls = 0;
        DetailMeta.drawProgress(v, movieHist);
        assert v.barCalls == 1 && v.drawnTexts.equals(Arrays.asList("Visto"));
        assert textColors.get(0) == DetailMeta.RATING_HIGH;

        // Omisión limpia sin progreso válido o con clave distinta
        v.drawnTexts.clear(); v.barCalls = 0;
        DetailMeta.drawProgress(v, null);
        DetailMeta.drawProgress(v, noProg);
        assert v.barCalls == 0 && v.drawnTexts.isEmpty();

        MockItem mismatched = new MockItem("movie", "Otra", "mov-mismatch");
        mismatched.duration = 3600.0; mismatched.position = 600.0;
        DetailMeta.drawProgress(v, mismatched);
        assert v.barCalls == 1 && v.drawnTexts.isEmpty();
    }

    static void testEpisodeDetailPanel() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        List<Float> textYs = new ArrayList<>();
        List<Integer> textColors = new ArrayList<>();
        List<Integer> boxColors = new ArrayList<>();
        MockCinema v = new MockCinema(ctrl) {
            @Override void text(String text, float x, float y, float size, int color, float width, boolean bold) {
                super.text(text, x, y, size, color, width, bold);
                textYs.add(y);
                textColors.add(color);
            }
            @Override void box(float l, float y, float w, float h, int col, float radius) {
                super.box(l, y, w, h, col, radius);
                boxColors.add(col);
            }
        };
        Panels panels = Panels.of(v);
        DetailMeta.State st = panels.detailMeta;

        // 1. Estado vacío y cargando
        ctrl.detailLoading = true;
        DetailMeta.drawEpisodePanel(v);
        assert v.drawnTexts.contains("Cargando episodios…");
        assert v.drawnTexts.contains(DetailMeta.EP_LEGEND);
        ctrl.detailLoading = false;
        v.drawnTexts.clear();
        DetailMeta.drawEpisodePanel(v);
        assert v.drawnTexts.contains("Sin episodios disponibles");

        // 2. Episodios con título largo, historial parcial, completado y sin progreso
        MockItem series = new MockItem("series", "El juego del calamar", "ser-sq");
        series.id = "sq-id";
        ctrl.detail = series;

        MockItem ep1 = new MockItem("series",
            "Luz roja, luz verde: una jornada inolvidable donde los jugadores descubren por primera vez el verdadero precio del juego infantil y cada paso cuenta para sobrevivir",
            "ep-sq-1-1", true, 1, 1);
        ep1.quality = "HD";
        MockItem ep2 = new MockItem("series", "Infierno", "ep-sq-1-2", true, 1, 2);
        ep2.duration = 7800.0; // 130 min = 2 h 10 min
        ep2.position = 3900.0; // 50%, restan 65 min = 1 h 5 min
        MockItem ep3 = new MockItem("series", "El hombre del paraguas", "ep-sq-1-3", true, 1, 3);
        ep3.duration = 3300.0; // 55 min

        // Historial hidrata progreso de ep1 (40%, restan 30 min) y completado de ep3
        MockItem hist1 = new MockItem("series", ep1.name, ep1.key, true, 1, 1);
        hist1.duration = 3000.0; // 50 min
        hist1.position = 1200.0; // 40%, restan 1800s = 30 min
        MockItem hist3 = new MockItem("series", ep3.name, ep3.key, true, 1, 3);
        hist3.duration = 3300.0;
        hist3.completed = true;
        ctrl.histItems = Arrays.<TvItem>asList(hist1, hist3);

        // Episodio sin progreso y sin duración/calidad (cero separadores huérfanos)
        MockItem ep4 = new MockItem("series", "No abandones el equipo", "ep-sq-1-4", true, 1, 4);
        v.mockList = Arrays.<TvItem>asList(ep1, ep2, ep3, ep4);
        v.ep = true;
        v.x = 0;
        v.seasonFocus = false;

        // Sincronización inmediata al enfocar ep1
        DetailMeta.syncEpisode(v);
        assert "T1 · E1".equals(st.epBadgeText);
        assert "Temporada 1 · Episodio 1 · 50 min · HD".equals(st.epMetaText);
        assert !st.epTitleLines[0].isEmpty() && !st.epTitleLines[1].isEmpty() : "El título largo debe envolverse en 2 líneas";
        assert "Visto 40 % · Restan 30 min".equals(st.epProgressText);
        assert st.epHasProgress && !st.epProgressCompleted && Math.abs(st.epProgressRatio - 0.4f) < 0.01f;
        assert "1 / 4".equals(st.epCounterText);
        assert !DetailMeta.syncEpisode(st, v) : "Sin cambios no debe recomputar";

        v.drawnTexts.clear(); textYs.clear(); textColors.clear(); boxColors.clear();
        DetailMeta.drawEpisodePanel(v);
        assert v.drawnTexts.contains("T1 · E1");
        assert v.drawnTexts.contains("Temporada 1 · Episodio 1 · 50 min · HD");
        assert v.drawnTexts.contains("Visto 40 % · Restan 30 min");
        assert v.drawnTexts.contains(st.epTitleLines[0]) && v.drawnTexts.contains(st.epTitleLines[1]);
        assert v.drawnTexts.contains("1 / 4") && v.drawnTexts.contains(DetailMeta.EP_LEGEND);
        assert boxColors.contains(DetailMeta.EP_TRACK_BG) && boxColors.contains(DetailMeta.RED);
        assert textYs.contains(692f);

        // Mover foco a ep2 (> 1 hora restante)
        v.x = 1;
        DetailMeta.syncEpisode(v);
        assert "T1 · E2".equals(st.epBadgeText);
        assert "Temporada 1 · Episodio 2 · 2 h 10 min".equals(st.epMetaText);
        assert "Visto 50 % · Restan 1 h 5 min".equals(st.epProgressText);
        assert "2 / 4".equals(st.epCounterText);

        // Mover foco a ep3 (completado vía historial)
        v.x = 2;
        DetailMeta.syncEpisode(v);
        assert "Completado · 100 %".equals(st.epProgressText);
        assert st.epHasProgress && st.epProgressCompleted && st.epProgressRatio == 1f;
        v.drawnTexts.clear(); textColors.clear(); boxColors.clear();
        DetailMeta.drawEpisodePanel(v);
        assert v.drawnTexts.contains("Completado · 100 %");
        assert textColors.contains(DetailMeta.RATING_HIGH) && boxColors.contains(DetailMeta.RATING_HIGH);

        // Mover foco a ep4 (sin progreso, sin duración/calidad) + seasonFocus
        v.x = 3;
        v.seasonFocus = true;
        DetailMeta.syncEpisode(v);
        assert "Temporada 1 · Episodio 4".equals(st.epMetaText);
        assert !st.epMetaText.endsWith("·");
        assert "Sin reproducir".equals(st.epProgressText) && !st.epHasProgress;
        assert st.epSubText.contains("Seleccionando temporada");
        assert "4 / 4".equals(st.epCounterText);

        // Salir de vista de episodios limpia el estado
        v.ep = false;
        DetailMeta.syncEpisode(v);
        assert st.epBadgeText.isEmpty() && st.epCounterText.isEmpty();
    }

    static void testTmdbSeasonEpisodes() throws Exception {
        // 1. tmdbId conservado en extractSummary y normalización de still_path
        JSONObject showJson = new JSONObject()
            .put("id", 93405)
            .put("vote_count", 15000)
            .put("vote_average", 8.2)
            .put("first_air_date", "2021-09-17")
            .put("number_of_seasons", 3)
            .put("number_of_episodes", 22)
            .put("overview", "Serie de suspenso");
        Tmdb.Summary summary = Tmdb.extractSummary(showJson, true);
        assert summary != null && summary.tmdbId == 93405;

        assert "https://image.tmdb.org/t/p/w300/still1.jpg".equals(Tmdb.normalizeStillUrl("/still1.jpg"));
        assert "https://image.tmdb.org/t/p/w500/still2.png".equals(Tmdb.normalizeStillUrl("https://image.tmdb.org/t/p/w500/still2.png"));
        assert "".equals(Tmdb.normalizeStillUrl(""));
        assert "".equals(Tmdb.normalizeStillUrl("/vector.svg"));

        // 2. Extracción de episodios de temporada + caché (incluyendo episodio >= 256)
        JSONObject seasonJson = new JSONObject().put("episodes", new JSONArray()
            .put(new JSONObject()
                .put("episode_number", 1)
                .put("name", "Luz roja, luz verde")
                .put("overview", "Con la esperanza de ganar dinero fácil, un jugador endeudado y desesperado acepta participar en un enigmático juego infantil que pronto se vuelve mortal para todos los concursantes.")
                .put("runtime", 60)
                .put("vote_average", 8.3)
                .put("vote_count", 420)
                .put("still_path", "/ep1_still.jpg")
                .put("air_date", "2021-09-17"))
            .put(new JSONObject()
                .put("episode_number", 2)
                .put("name", "Infierno")
                .put("overview", "")
                .put("runtime", 63)
                .put("vote_average", 7.8)
                .put("vote_count", 0)
                .put("still_path", "")
                .put("air_date", "2021-09-17"))
            .put(new JSONObject()
                .put("episode_number", 300)
                .put("name", "Especial 300")
                .put("overview", "Episodio en arreglo de desborde.")
                .put("runtime", 24)
                .put("vote_average", 8.0)
                .put("vote_count", 10)
                .put("still_path", "/ep300.jpg")));
        Map<Integer, Tmdb.EpisodeInfo> extracted = Tmdb.extractSeasonEpisodes(seasonJson);
        assert extracted.size() == 3;
        assert "Luz roja, luz verde".equals(extracted.get(1).name);
        assert extracted.get(1).runtime == 60 && Math.abs(extracted.get(1).rating - 8.3) < 0.01;
        assert "https://image.tmdb.org/t/p/w300/ep1_still.jpg".equals(extracted.get(1).stillUrl);
        assert extracted.get(2).rating == 0.0; // vote_count == 0 => sin calificación

        Tmdb.putSeasonForTest(93405, 1, extracted);
        assert Tmdb.cachedEpisode(93405, 1, 1) != null;
        assert "Especial 300".equals(Tmdb.cachedEpisode(93405, 1, 300).name);
        assert Tmdb.cachedEpisode(93405, 1, 99) == null;

        // 3. Integración con DetailMeta (panel de episodio + episodePoster + episodeTitle)
        MockCtrl ctrl = new MockCtrl();
        MockCinema v = new MockCinema(ctrl);
        Panels panels = Panels.of(v);
        DetailMeta.State st = panels.detailMeta;

        MockItem series = new MockItem("series", "El juego del calamar", "ser-sq-tmdb");
        series.id = "sq-93405";
        series.poster = "https://portal.example.com/series_poster.jpg";
        ctrl.detail = series;
        Tmdb.putCachedForTest(series, "TMDB", summary);
        DetailMeta.resolve(st, series, null, null, summary, null);

        MockItem ep1 = new MockItem("series", "El juego del calamar Temporada 1_El juego del calamar T1-01", "ep-sq-t1-1", true, 1, 1);
        ep1.poster = "";
        MockItem ep2 = new MockItem("series", "El juego del calamar T1-02", "ep-sq-t1-2", true, 1, 2);
        ep2.poster = "https://portal.example.com/ep2_portal.jpg";
        MockItem ep3 = new MockItem("series", "El juego del calamar T1-03", "ep-sq-t1-3", true, 1, 3);
        ep3.poster = "";

        // Historial parcial para ep1 (24 min vistos de 60 min = 40%, restan 36 min)
        MockItem hist1 = new MockItem("series", ep1.name, ep1.key, true, 1, 1);
        hist1.duration = 3600.0;
        hist1.position = 1440.0;
        ctrl.histItems = Arrays.<TvItem>asList(hist1);

        v.mockList = Arrays.<TvItem>asList(ep1, ep2, ep3);
        v.ep = true;
        v.x = 0;
        DetailMeta.syncEpisode(v);

        assert "T1 · E1".equals(st.epBadgeText);
        assert st.epHasRating && "★ 8.3".equals(st.epRatingText) && st.epRatingColor == DetailMeta.RATING_HIGH;
        assert "Temporada 1 · Episodio 1 · 1 h".equals(st.epMetaText);
        assert "Luz roja, luz verde".equals(st.epTitleLines[0]) && st.epTitleLines[1].isEmpty();
        assert !st.epOverviewLines[0].isEmpty() && !st.epOverviewLines[1].isEmpty() : "La sinopsis debe envolverse en 2 líneas";
        assert "Visto 40 % · Restan 36 min".equals(st.epProgressText);

        v.drawnTexts.clear();
        DetailMeta.drawEpisodePanel(v);
        assert v.drawnTexts.contains("★ 8.3");
        assert v.drawnTexts.contains("Luz roja, luz verde");
        assert v.drawnTexts.contains(st.epOverviewLines[0]) && v.drawnTexts.contains(st.epOverviewLines[1]);

        // ep2 sin overview TMDB ni duración portal -> usa runtime TMDB (63 min = 1 h 3 min) y sin rating
        v.x = 1;
        DetailMeta.syncEpisode(v);
        assert !st.epHasRating;
        assert "Temporada 1 · Episodio 2 · 1 h 3 min".equals(st.epMetaText);
        assert "Infierno".equals(st.epTitleLines[0]) && st.epOverviewLines[0].isEmpty();

        // Prioridad de episodePoster y episodeTitle (TMDB -> episodio portal -> serie)
        assert "https://image.tmdb.org/t/p/w300/ep1_still.jpg".equals(DetailMeta.episodePoster(v, ep1, series));
        assert "https://portal.example.com/ep2_portal.jpg".equals(DetailMeta.episodePoster(v, ep2, series));
        assert "https://portal.example.com/series_poster.jpg".equals(DetailMeta.episodePoster(v, ep3, series));
        assert "Luz roja, luz verde".equals(DetailMeta.episodeTitle(v, ep1));
        assert "Infierno".equals(DetailMeta.episodeTitle(v, ep2));
        assert "El juego del calamar T1-03".equals(DetailMeta.episodeTitle(v, ep3));

        // Limpiar caché de prueba
        Tmdb.putSeasonForTest(93405, 1, null);
        Tmdb.putCachedForTest(series, null, null);
    }

    static void testTmdbSharedCredential() throws Exception {
        MockCtrl ctrl = new MockCtrl();
        MockCinema v = new MockCinema(ctrl);
        android.content.SharedPreferences prefs = v.getContext().getSharedPreferences("ff_tmdb", 0);
        String previous = "0123456789abcdef0123456789abcdef";
        String other = "fedcba9876543210fedcba9876543210";
        String firstKey = "read_access.profile.principal";
        String secondKey = "read_access.profile.second";
        assert Tmdb.credential(prefs).isEmpty();
        assert previous.equals(Tmdb.effectiveCredential(prefs, previous));

        prefs.edit().putString("read_access", previous).apply();
        assert previous.equals(Tmdb.credential(prefs));
        prefs.edit().remove("read_access").putString(firstKey, previous).putString(secondKey, previous).apply();
        assert previous.equals(Tmdb.credential(prefs));
        assert previous.equals(prefs.getString("read_access", ""));
        assert !prefs.getAll().containsKey(firstKey) && !prefs.getAll().containsKey(secondKey);

        prefs.edit().putString(firstKey, previous).putString(secondKey, other).apply();
        assert Tmdb.credential(prefs) == null;
        assert previous.equals(Tmdb.effectiveCredential(prefs, previous));
        assert previous.equals(prefs.getString(firstKey, "")) && other.equals(prefs.getString(secondKey, ""));
        ctrl.prefs = new JSONObject().put("profileId", "principal").put("profiles", new JSONArray()
            .put(new JSONObject().put("id", "principal").put("name", "Principal"))
            .put(new JSONObject().put("id", "second").put("name", "Invitado")));
        Tmdb.configure(v);
        assert "Elegir token anterior".equals(android.app.AlertDialog.lastNeutralLabel);
        android.app.AlertDialog.lastNeutralAction.onClick(null, 0);
        List<CharSequence> options = Arrays.asList(android.app.AlertDialog.lastItems);
        assert options.contains("Token compartido anterior") && options.contains("Principal") && options.contains("Invitado");
        assert !options.contains(previous) && !options.contains(other);
        android.app.AlertDialog.lastItemAction.onClick(null, options.indexOf("Invitado"));
        assert other.equals(Tmdb.credential(prefs));
        assert other.equals(Tmdb.effectiveCredential(prefs, previous));
        assert !prefs.getAll().containsKey(firstKey) && !prefs.getAll().containsKey(secondKey);
        ctrl.prefs.put("profileId", "second");
        assert other.equals(Tmdb.credential(prefs));
        Tmdb.configure(v);
        assert "Eliminar para todos".equals(android.app.AlertDialog.lastNeutralLabel);
        android.app.AlertDialog.lastNeutralAction.onClick(null, 0);
        assert Tmdb.credential(prefs).isEmpty();
        assert previous.equals(Tmdb.effectiveCredential(prefs, previous));
    }

    public static void main(String[] args) throws Exception {
        rd.SuiteFeeds.run();
        testTimeline();
        testFastTV();
        testPlayerFix();
        testPlayerControls();
        testMemoryGuard();
        testPosterLoader();
        testTmdb();
        testTmdbInFlight();
        testTmdbLogo();
        testDetailMeta();
        testDetailSynopsis();
        testDetailDrawing();
        testDetailTitle();
        testHeroScrimAndProgress();
        testEpisodeDetailPanel();
        testTmdbSeasonEpisodes();
        testTmdbSharedCredential();
        testPanels();
        testModals();
        testGuide();
        testFilmStrip();
        System.out.println("Pruebas de rendimiento (Panels, Modals, Feeds, Guide, FilmStrip, Timeline, FastTV, PlayerFix, PlayerControls, MemoryGuard, PosterLoader): OK");
    }
}
"""


def verify_bytecode(out_dir: Path) -> None:
    """Comprueba firmas binarias y ausencia de asignaciones en bucles de dibujo."""
    javap_panels = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/Panels.class")]
    ).decode("latin-1").replace("\r\n", "\n")
    cinema_code = CINEMA_SMALI.read_text(encoding="utf-8")
    javap_detail = subprocess.check_output(
        ["javap", "-s", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/DetailMeta.class")], encoding="latin-1"
    )
    detail_draw = javap_detail.split("static void draw(", 1)[1].split("\n\n", 1)[0]
    detail_draw_state = javap_detail.split("static void drawState(", 1)[1].split("\n\n", 1)[0]
    plot_draw = javap_detail.split("static void drawPlot(", 1)[1].split("\n\n", 1)[0]
    title_draw = javap_detail.split("static void drawTitle(", 1)[1].split("\n\n", 1)[0]
    logo_draw = javap_detail.split("static boolean drawLogo(", 1)[1].split("\n\n", 1)[0]
    scrim_draw = javap_detail.split("static void drawHeroScrim(", 1)[1].split("\n\n", 1)[0]
    progress_draw = javap_detail.split("static void drawProgress(", 1)[1].split("\n\n", 1)[0]
    ep_panel_draw = javap_detail.split("static void drawEpisodePanel(", 1)[1].split("\n\n", 1)[0]
    ep_info_lookup = javap_detail.split("private static com.xupertv.plus.tv.Tmdb$EpisodeInfo cachedEpisodeInfo(", 1)[1].split("\n\n", 1)[0]
    ep_poster_lookup = javap_detail.split("static java.lang.String episodePoster(", 1)[1].split("\n\n", 1)[0]
    ep_title_lookup = javap_detail.split("static java.lang.String episodeTitle(", 1)[1].split("\n\n", 1)[0]
    title_descriptor = re.search(r"descriptor: (\S+)", title_draw)[1]
    cinema_detail = cinema_code.split(".method detail()V", 1)[1].split(".end method", 1)[0]
    assert f"Lcom/xupertv/plus/tv/DetailMeta;->drawTitle{title_descriptor}" in cinema_detail
    assert "Cinema;->title(" not in cinema_detail
    assert "PosterLoader.getCached:" in title_draw and "PosterLoader.get:" not in title_draw
    descriptor = re.search(r"descriptor: (\S+)", detail_draw)[1]
    episode_block, detail_block = cinema_detail.split("\n    :cond_a\n", 1)
    assert "if-eqz v1, :cond_a" in episode_block
    assert "Lcom/xupertv/plus/tv/DetailMeta;->drawEpisodePanel(Lcom/xupertv/plus/tv/Cinema;)V" in episode_block
    assert "Lcom/xupertv/plus/tv/DetailMeta;->episodePoster(Lcom/xupertv/plus/tv/Cinema;Lcom/xupertv/plus/tv/TvItem;Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;" in episode_block
    assert "Lcom/xupertv/plus/tv/DetailMeta;->episodeTitle(Lcom/xupertv/plus/tv/Cinema;Lcom/xupertv/plus/tv/TvItem;)Ljava/lang/String;" in episode_block
    assert "Lcom/xupertv/plus/tv/DetailMeta;->syncEpisode(Lcom/xupertv/plus/tv/Cinema;)V" in cinema_code
    assert f"Lcom/xupertv/plus/tv/DetailMeta;->draw{descriptor}" in detail_block
    assert "Cinema;->plot(" not in cinema_detail
    assert "Lcom/xupertv/plus/tv/DetailMeta;->drawProgress(Lcom/xupertv/plus/tv/Cinema;Lcom/xupertv/plus/tv/TvItem;)V" in detail_block
    assert "mul-int/lit8 v2, v7, 0x32" in detail_block and "add-int/lit16 v3, v2, 0x13e" in detail_block
    assert "const/high16 v3, 0x44090000" in detail_block and "const/16 v9, 0x235" in detail_block
    for body in (detail_draw, detail_draw_state, plot_draw, title_draw, logo_draw, scrim_draw, progress_draw, ep_panel_draw, ep_info_lookup, ep_poster_lookup, ep_title_lookup):
        assert not re.search(r"^\s*\d+:\s+(?:new|newarray|anewarray|multianewarray)\b", body, re.M), body
        assert not re.search(r"//.*(?:rebuild|resolve|prefetch|cachedSummary|formatRemaining|findResume|resolveEpisode|syncEpisode)", body), body
    cinema_refs = set(re.findall(r"com/xupertv/plus/tv/Cinema\.([\w$]+):([^\s]+)", javap_panels))
    assert len(cinema_refs) >= 25
    for name, desc in cinema_refs:
        if name in ("getContext", "invalidate", "getHeight", "getWidth"):
            continue
        target = name + ("" if "(" in desc else ":") + desc
        assert any(
            line.startswith((".method ", ".field ")) and line.endswith(" " + target) and " private " not in line
            for line in cinema_code.splitlines()
        ), f"Referencia Cinema inválida: {target}"

    draw_list = javap_panels[javap_panels.index("void drawList(com.xupertv.plus.tv.Cinema);"):]
    for line in draw_list.splitlines():
        if " new " in line:
            assert "SimpleDateFormat" not in line and "java/util/Date" not in line and "java/util/Locale" not in line, line

    for mname in ("void drawZapBanner(com.xupertv.plus.tv.Cinema);", "void drawNextPrompt(com.xupertv.plus.tv.Cinema);"):
        start_idx = javap_panels.index(mname)
        end_idx = javap_panels.find("\n\n", start_idx)
        body = javap_panels[start_idx:] if end_idx < 0 else javap_panels[start_idx:end_idx]
        for line in body.splitlines():
            assert " new " not in line, f"Asignación innecesaria en {mname}: {line}"

    javap_fs = subprocess.check_output(
        ["javap", "-s", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/FilmStrip.class")]
    ).decode("latin-1")

    show_body = javap_fs[javap_fs.index("void show(android.graphics.Canvas, int);"):javap_fs.index("void load(int, int);")]
    for line in show_body.splitlines():
        if " new " in line:
            assert "RectF" not in line, line

    javap_fast = subprocess.check_output(
        ["javap", "-s", "-p", str(out_dir / "com/xupertv/plus/tv/FastTV.class")]
    ).decode("latin-1")
    for sig in (
        "public static void starting(com.xupertv.plus.tv.MainActivity, com.xupertv.plus.tv.MainActivity$NativeSlot);",
        "public static void closing(com.xupertv.plus.tv.MainActivity$NativeSlot);",
        "public static boolean control(com.xupertv.plus.tv.NativeTvController, java.lang.String, java.lang.Object);",
    ):
        assert sig in javap_fast, f"Falta firma pública en FastTV: {sig}"

    javap_panel = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/FastTV$Panel.class")]
    ).decode("latin-1")
    ondraw = javap_panel[javap_panel.index("protected void onDraw(android.graphics.Canvas);"):]
    for line in ondraw.splitlines():
        if " new " in line:
            assert "LinearGradient" not in line, f"LinearGradient asignado en FastTV$Panel.onDraw: {line}"

    javap_data = subprocess.check_output(
        ["javap", "-s", "-p", str(out_dir / "rd/Data.class")]
    ).decode("latin-1")
    assert "public static java.lang.String[][] list();" in javap_data

    # Confirmar que drawPlaceholder y shouldDrawPlaceholder no asignan objetos en onDraw
    javap_poster = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/PosterLoader.class")]
    ).decode("latin-1").replace("\r\n", "\n")
    for mname in (
        "public static void drawPlaceholder(com.xupertv.plus.tv.Cinema, com.xupertv.plus.tv.TvItem, float, float, float, float);",
        "public static boolean shouldDrawPlaceholder(com.xupertv.plus.tv.Cinema, com.xupertv.plus.tv.TvItem);",
        "private static boolean isCleanHttpUrl(java.lang.String, int);",
    ):
        start_idx = javap_poster.index(mname)
        end_idx = javap_poster.find("\n\n", start_idx)
        body = javap_poster[start_idx:] if end_idx < 0 else javap_poster[start_idx:end_idx]
        for line in body.splitlines():
            assert " new " not in line, f"Asignación innecesaria en PosterLoader.{mname}: {line}"

    # Confirmar delegación a PosterLoader y retirada de Cinema$5 en Cinema.smali
    assert "Lcom/xupertv/plus/tv/PosterLoader;->get(" in cinema_code, "Cinema.art debe delegar en PosterLoader.get"
    assert "Lcom/xupertv/plus/tv/PosterLoader;->shouldDrawPlaceholder(" in cinema_code, "Cinema.tile debe consultar PosterLoader.shouldDrawPlaceholder"
    assert "Lcom/xupertv/plus/tv/PosterLoader;->drawPlaceholder(" in cinema_code, "Cinema.tile debe invocar PosterLoader.drawPlaceholder"
    assert "Cinema$5" not in cinema_code, "Cinema.smali aún referencia Cinema$5"
    assert not (ROOT / "ui" / "com" / "xupertv" / "plus" / "tv" / "Cinema$5.smali").exists()
    assert not (ROOT / "ui" / "com" / "xupertv" / "plus" / "tv" / "Cinema$5$1.smali").exists()

    # Confirmar versión dinámica en Panels.drawOptions (sin PackageManager en onDraw ni versión fija 2.2)
    draw_opts_start = javap_panels.index("void drawOptions(com.xupertv.plus.tv.Cinema);")
    draw_opts_end = javap_panels.find("\n\n", draw_opts_start)
    draw_opts_body = javap_panels[draw_opts_start:] if draw_opts_end < 0 else javap_panels[draw_opts_start:draw_opts_end]
    assert "getPackageManager" not in draw_opts_body, "PackageManager no debe consultarse dentro de drawOptions/onDraw"
    assert "XUPER FF 2.2" not in (SRC / "Panels.java").read_text(encoding="utf-8"), "Panels.java aún tiene la versión fija 2.2"

    # Confirmar protección de foco en listas vacías y línea EPG previa a filas en Cinema.smali
    assert ":cond_empty_tab_chk" in cinema_code and ":cond_empty_tab_done" in cinema_code, "Falta guarda de foco en listas vacías en Cinema.rebuild"
    assert ":cond_epg_line_skip" in cinema_code, "Falta reordenamiento de línea roja EPG en Cinema.live"

    # Confirmar eliminación de Vista clásica en Cinema.smali
    assert "Vista cl\\u00e1sica" not in cinema_code, "Cinema.smali aún contiene el toast de Vista clásica"
    assert '"classic22"' not in cinema_code, "Cinema.smali aún lee/escribe la preferencia classic22"

    # Confirmar ausencia de asignaciones en DetailMeta.drawHeroScrim y delegación desde Cinema.hero
    javap_detail = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/DetailMeta.class")]
    ).decode("latin-1").replace("\r\n", "\n")
    for mname in (
        "static void drawHeroScrim(com.xupertv.plus.tv.Cinema, int);",
        "static void drawProgress(com.xupertv.plus.tv.Cinema, com.xupertv.plus.tv.TvItem);",
        "static void drawEpisodePanel(com.xupertv.plus.tv.Cinema);",
        "static void drawTitle(com.xupertv.plus.tv.Cinema, com.xupertv.plus.tv.TvItem, org.json.JSONObject);",
        "private static boolean drawLogo(com.xupertv.plus.tv.Cinema, android.graphics.Bitmap);",
        "static void draw(com.xupertv.plus.tv.Cinema, com.xupertv.plus.tv.TvItem);",
        "private static void drawState(com.xupertv.plus.tv.Cinema, com.xupertv.plus.tv.DetailMeta$State);",
        "private static void drawPlot(com.xupertv.plus.tv.Cinema, java.lang.String[], int);",
    ):
        start_idx = javap_detail.index(mname)
        end_idx = javap_detail.find("\n\n", start_idx)
        body = javap_detail[start_idx:] if end_idx < 0 else javap_detail[start_idx:end_idx]
        for line in body.splitlines():
            assert " new " not in line, f"Asignación innecesaria en DetailMeta.{mname}: {line}"
    assert "Lcom/xupertv/plus/tv/DetailMeta;->drawHeroScrim(Lcom/xupertv/plus/tv/Cinema;I)V" in cinema_code, "Cinema.hero debe delegar en DetailMeta.drawHeroScrim"
    assert "Lcom/xupertv/plus/tv/DetailMeta;->drawProgress(Lcom/xupertv/plus/tv/Cinema;Lcom/xupertv/plus/tv/TvItem;)V" in cinema_code, "Cinema.detail debe delegar en DetailMeta.drawProgress"

    javap_tmdb = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/Tmdb.class")]
    ).decode("latin-1").replace("\r\n", "\n")
    ep_cache_start = javap_tmdb.index("static com.xupertv.plus.tv.Tmdb$EpisodeInfo cachedEpisode(int, int, int);")
    ep_cache_end = javap_tmdb.find("\n\n", ep_cache_start)
    ep_cache_body = javap_tmdb[ep_cache_start:] if ep_cache_end < 0 else javap_tmdb[ep_cache_start:ep_cache_end]
    for line in ep_cache_body.splitlines():
        assert " new " not in line, f"Asignación innecesaria en Tmdb.cachedEpisode: {line}"

    # Confirmar ausencia de asignaciones en todos los métodos de dibujo de Modals.java y sellado de v.base
    javap_modals = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/Modals.class")]
    ).decode("latin-1").replace("\r\n", "\n")
    for mname in (
        "void draw(com.xupertv.plus.tv.Cinema, boolean);",
        "private void drawBuffer(com.xupertv.plus.tv.Cinema);",
        "private void drawNetwork(com.xupertv.plus.tv.Cinema);",
        "private void drawLicenses(com.xupertv.plus.tv.Cinema);",
        "private void drawPin(com.xupertv.plus.tv.Cinema);",
        "private void drawProfiles(com.xupertv.plus.tv.Cinema);",
        "private void drawParentalCategories(com.xupertv.plus.tv.Cinema);",
        "private void drawParentalChannels(com.xupertv.plus.tv.Cinema);",
        "private void drawTracks(com.xupertv.plus.tv.Cinema, boolean);",
        "private void drawRecord(com.xupertv.plus.tv.Cinema);",
        "private void drawRecordDelete(com.xupertv.plus.tv.Cinema);",
        "private void drawSignals(com.xupertv.plus.tv.Cinema);",
        "private void drawInfoCast(com.xupertv.plus.tv.Cinema);",
    ):
        start_idx = javap_modals.index(mname)
        end_idx = javap_modals.find("\n\n", start_idx)
        body = javap_modals[start_idx:] if end_idx < 0 else javap_modals[start_idx:end_idx]
        for line in body.splitlines():
            assert " new " not in line, f"Asignación innecesaria en Modals.{mname}: {line}"
    panels_src = (SRC / "Panels.java").read_text(encoding="utf-8")
    for forbidden in (
        'setModal("buffer")', 'setModal("network")', 'setModal("licenses")',
        'setModal("audio")', 'setModal("subtitle")', 'setModal("record")',
        'setModal("record-delete")', 'setRoute("profiles")', '.89f',
    ):
        assert forbidden not in panels_src, f"Panels.java aún contiene delegación clásica: {forbidden}"


def verify_packaging() -> None:
    """Comprueba la parametrización oficial/pruebas y el parcheo binario del manifiesto."""
    spec = importlib.util.spec_from_file_location("package", ROOT / "package.py")
    pkg = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(pkg)

    assert pkg.resolve_config({}) == ("oficial", "com.xupertv.ff22.tv", "2.2.0", 20)
    assert pkg.resolve_config({"BUILD_FLAVOR": "pruebas"}) == ("pruebas", "com.xupertv.ffpr.tv", "2.2p1", 20)
    assert pkg.resolve_config({"BUILD_FLAVOR": "pruebas", "VERSION_NAME": "2.2p2", "VERSION_CODE": "21"}) == (
        "pruebas", "com.xupertv.ffpr.tv", "2.2p2", 21
    )
    assert pkg.resolve_label("oficial", {}) == "XUPER FF"
    assert pkg.resolve_label("pruebas", {}) == "Xuper PR"

    sample = (
        b"HDR"
        + pkg.enc("com.xupertv.ffrd.tv") * 3
        + pkg.enc("2.1.0")
        + pkg.enc("XUPER FF")
        + bytes.fromhex("0800001012000000")
        + b"END"
    )
    patched = pkg.patch_manifest(sample, "com.xupertv.ffpr.tv", "2.2p2", 21, "Xuper PR")
    assert len(patched) == len(sample)
    assert patched.count(pkg.enc("com.xupertv.ffpr.tv")) == 3
    assert patched.count(pkg.enc("2.2p2")) == 1
    assert patched.count(pkg.enc("Xuper PR")) == 1
    assert patched.count(pkg.enc("XUPER FF")) == 0
    assert patched.count(bytes.fromhex("0800001015000000")) == 1

    patched_oficial = pkg.patch_manifest(sample, "com.xupertv.ff22.tv", "2.2.1", 21, "XUPER FF")
    assert patched_oficial.count(pkg.enc("XUPER FF")) == 1

    for bad_args in [
        ("com.xupertv.too.long.tv", "2.2.0", 20, "XUPER FF"),
        ("com.xupertv.ff22.tv", "2.2.10", 20, "XUPER FF"),
        ("com.xupertv.ffpr.tv", "2.2p8", 27, "Xuper Pruebas"),
    ]:
        failed = False
        try:
            pkg.patch_manifest(sample, *bad_args)
        except AssertionError:
            failed = True
        assert failed, f"Debió rechazar parámetros inválidos: {bad_args}"

    import struct
    vec_sample = b"V" + struct.pack("<III", 0xFF164BFF, 0xFF00BFFF, 0xFFFFAA00) + b"E"
    vec_patched = pkg.patch_pruebas_icon_vector(vec_sample)
    assert len(vec_patched) == len(vec_sample)
    assert struct.pack("<I", 0xFFFF6D00) in vec_patched
    assert struct.pack("<I", 0xFFFFD600) in vec_patched
    assert struct.pack("<I", 0xFFFF3D00) in vec_patched

    for res_name, asset_file in pkg.PRUEBAS_ASSETS.items():
        assert asset_file.is_file(), f"Falta asset de pruebas para {res_name}: {asset_file}"
        assert asset_file.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"), f"Asset no es PNG válido: {asset_file}"
    assert (ROOT / pkg.TMDB_LOGO).read_bytes().startswith(b"\x89PNG\r\n\x1a\n"), "Falta un logotipo TMDB válido"
    fake_token = "f" * 32
    assert pkg.read_tmdb_credential({"TMDB_READ_ACCESS_TOKEN": "Bearer " + fake_token}) == fake_token.encode("ascii")
    with tempfile.TemporaryDirectory() as folder:
        token_file = Path(folder) / "credential.txt"
        token_file.write_text(fake_token + "\n", encoding="utf-8")
        assert pkg.read_tmdb_credential({"TMDB_TOKEN_FILE": str(token_file)}) == fake_token.encode("ascii")
        token_file.write_text("invalid credential", encoding="utf-8")
        try:
            pkg.read_tmdb_credential({"TMDB_TOKEN_FILE": str(token_file)})
        except ValueError:
            pass
        else:
            raise AssertionError("La compilación aceptó una credencial de TMDB inválida.")

    failed_flavor = False
    try:
        pkg.resolve_config({"BUILD_FLAVOR": "invalido"})
    except AssertionError:
        failed_flavor = True
    assert failed_flavor
    pkg_source = (ROOT / "package.py").read_text(encoding="utf-8")
    assert '"assets/rd.json"' in pkg_source, "package.py debe empaquetar assets/rd.json regenerado desde assembled.apk"


def verify_rd_generator(tmp_path: Path) -> None:
    """Valida reglas estrictas de scripts/gen_rd_data.py y el catálogo real."""
    spec_gen = importlib.util.spec_from_file_location("gen_rd_data", GEN_RD_DATA)
    gen_mod = importlib.util.module_from_spec(spec_gen)
    spec_gen.loader.exec_module(gen_mod)

    valid_rows = gen_mod.load_and_validate(CHANNELS_JSON)
    assert len(valid_rows) == 169, f"Esperados 169 canales RD, encontrados {len(valid_rows)}"
    names = {r["name"] for r in valid_rows}
    for required in ("Antena 7", "Antena 7 HD", "CDN HD", "Color Vision", "Telemicro HD", "Telesistema 11"):
        assert required in names, f"Falta canal nacional RD con EPG: {required}"
    for removed in ("Bani Vision", "Naranja TV", "TV Canal Sur"):
        assert removed not in names, f"Canal caído no debió permanecer en channels.json: {removed}"

    asset_out = tmp_path / "rd.json"
    asset_count = gen_mod.generate_asset(CHANNELS_JSON, asset_out)
    assert asset_count == 169, f"Esperados 169 en rd.json, encontrados {asset_count}"
    asset_lines = asset_out.read_text(encoding="utf-8").splitlines()
    assert len(asset_lines) == 1, "assets/rd.json debe ocupar una sola línea para BufferedReader.readLine()"
    import json as _json
    asset_items = _json.loads(asset_lines[0])
    assert len(asset_items) == 169
    asset_names = {x["name"] for x in asset_items}
    assert "RD: FF CDN HD" in asset_names and "RD: FF Color Vision" in asset_names and "RD: FF Telemicro HD" in asset_names
    assert "RD: FF Bani Vision" not in asset_names
    assert asset_items[0]["kind"] == "live" and asset_items[0]["category"] == "79147" and asset_items[0]["countryCode"] == "DO"

    bad_cases = [
        [],
        [{"id": "12345", "name": "BadPrefix", "url": "https://a.com/x.m3u8", "tvg_id": "A.do", "logo": ""}],
        [{"id": "87871001", "name": "HttpUrl", "url": "http://a.com/x.m3u8", "tvg_id": "A.do", "logo": ""}],
        [{"id": "87871001", "name": "NotM3u8", "url": "https://a.com/x.mp4", "tvg_id": "A.do", "logo": ""}],
        [
            {"id": "87871001", "name": "Dup1", "url": "https://a.com/1.m3u8", "tvg_id": "A.do", "logo": ""},
            {"id": "87871001", "name": "Dup2", "url": "https://a.com/2.m3u8", "tvg_id": "B.do", "logo": ""},
        ],
        [
            {"id": "87871001", "name": "DupTvg1", "url": "https://a.com/1.m3u8", "tvg_id": "A.do", "logo": ""},
            {"id": "87871002", "name": "DupTvg2", "url": "https://a.com/2.m3u8", "tvg_id": "A.do", "logo": ""},
        ],
    ]
    for i, bad in enumerate(bad_cases):
        bad_file = tmp_path / f"bad_{i}.json"
        import json
        bad_file.write_text(json.dumps(bad), encoding="utf-8")
        rejected = False
        try:
            gen_mod.load_and_validate(bad_file)
        except ValueError:
            rejected = True
        assert rejected, f"gen_rd_data debió rechazar caso inválido #{i}"


def main() -> None:
    verify_packaging()
    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = Path(tmp)
        verify_rd_generator(tmp_path)
        stub_dir = tmp_path / "stubs"
        out_real = tmp_path / "out_real"
        out_test = tmp_path / "out_test"
        test_src = tmp_path / "test_src"
        for d in (stub_dir, out_real, out_test, test_src):
            d.mkdir()

        for rel, content in STUBS.items():
            p = stub_dir / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(content, encoding="utf-8")

        gen_data = tmp_path / "gen" / "rd" / "Data.java"
        spec_gen = importlib.util.spec_from_file_location("gen_rd_data", GEN_RD_DATA)
        gen_mod = importlib.util.module_from_spec(spec_gen)
        spec_gen.loader.exec_module(gen_mod)
        rd_count = gen_mod.generate(CHANNELS_JSON, gen_data)
        assert rd_count >= 160, f"Cantidad inesperada de canales RD: {rd_count}"

        stub_files = [str(p) for p in stub_dir.rglob("*.java")]
        real_files = [str(p) for p in sorted(SRC.glob("*.java"))] + [str(gen_data)]

        # 1. Compilar todos los fuentes reales sin modificar contra Api/FFmpeg* y Data.java generado
        subprocess.run(
            ["javac", "--release", "8", "-encoding", "UTF-8", "-d", str(out_real)] + stub_files + real_files,
            check=True,
        )
        verify_bytecode(out_real)

        # 2. Compilar y ejecutar la suite de comportamiento con stubs no nativos
        for name in ("Panels.java", "Modals.java", "Tmdb.java", "DetailMeta.java", "SearchHistory.java", "Backup.java", "Timeline.java", "FastTV.java", "PlayerFix.java", "PlayerControls.java", "MemoryGuard.java", "PosterLoader.java", "Guide.java", "FilmStrip.java", "FFmpegSession.java", "FFmpegKitConfig.java", "FFmpegKit.java", "MediaPlayer.java", "Media.java", "LibVLC.java"):
            shutil.copy(SRC / name, test_src / name)
        shutil.copy(SRC / "Feeds.java", test_src / "Feeds.java")

        def unnative(m):
            ret, sig = m.group(1), m.group(2)
            if ret == "void":
                return f"{ret} {sig} {{}}"
            if ret == "boolean":
                return f"{ret} {sig} {{ return false; }}"
            if ret in ("int", "double", "long"):
                return f"{ret} {sig} {{ return 0; }}"
            return f"{ret} {sig} {{ return null; }}"

        for stub_name in ("Api.java", "MediaPlayer.java", "Media.java", "LibVLC.java"):
            src_text = (SRC / stub_name).read_text(encoding="utf-8")
            non_native = re.sub(
                r"\bnative\s+([\w<>\[\]]+)\s+([\w$]+\([^)]*\))\s*;",
                unnative,
                src_text,
            )
            (test_src / stub_name).write_text(non_native, encoding="utf-8")
        (test_src / "Data.java").write_text(MOCK_DATA, encoding="utf-8")
        (test_src / "SuiteFeeds.java").write_text(SUITE_FEEDS, encoding="utf-8")
        (test_src / "SuiteTv.java").write_text(SUITE_TV, encoding="utf-8")

        test_files = stub_files + [str(p) for p in sorted(test_src.glob("*.java"))]
        subprocess.run(
            ["javac", "--release", "8", "-encoding", "UTF-8", "-d", str(out_test)] + test_files,
            check=True,
        )
        subprocess.run(["java", "-ea", "-cp", str(out_test), "com.xupertv.plus.tv.SuiteTv"], check=True)


if __name__ == "__main__":
    main()
