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
FASTTV_SMALI = ROOT / "player" / "com" / "xupertv" / "plus" / "tv" / "FastTV.smali"
DATA_SMALI = ROOT / "channels" / "rd" / "Data.smali"

STUBS = {
    "android/app/Activity.java": """
package android.app;
import android.content.Context;
public class Activity extends Context {}
""",
    "android/app/Dialog.java": """
package android.app;
import android.content.Context;
public class Dialog {
    public Dialog(Context c) {}
}
""",
    "android/graphics/Bitmap.java": """
package android.graphics;
public class Bitmap {}
""",
    "android/graphics/BitmapFactory.java": """
package android.graphics;
public class BitmapFactory {
    public static Bitmap decodeFile(String p) { return new Bitmap(); }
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
    public enum Align { CENTER }
    public Paint(int f) {}
    public void setColor(int c) {}
    public void setStrokeWidth(float w) {}
    public void setStyle(Style s) {}
    public void setTextSize(float s) {}
    public void setTextAlign(Align a) {}
}
""",
    "android/graphics/Canvas.java": """
package android.graphics;
public class Canvas {
    public int save() { return 1; }
    public void scale(float sx, float sy) {}
    public void drawColor(int c) {}
    public void restoreToCount(int n) {}
    public void drawRoundRect(RectF r, float rx, float ry, Paint p) {}
    public void drawBitmap(Bitmap b, Rect src, RectF dst, Paint p) {}
    public void drawText(String t, float x, float y, Paint p) {}
}
""",
    "android/os/Looper.java": """
package android.os;
public class Looper {
    public static Looper getMainLooper() { return new Looper(); }
}
""",
    "android/os/Handler.java": """
package android.os;
public class Handler {
    public Handler(Looper l) {}
    public boolean post(Runnable r) { return true; }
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
    public static int w(String tag, String msg, Throwable tr) { return 0; }
}
""",
    "android/util/LruCache.java": """
package android.util;
public class LruCache<K, V> {
    public void evictAll() {}
}
""",
    "android/content/SharedPreferences.java": """
package android.content;
public interface SharedPreferences {
    interface Editor {
        Editor putBoolean(String k, boolean v);
        void apply();
    }
    Editor edit();
    boolean getBoolean(String k, boolean def);
}
""",
    "android/content/Context.java": """
package android.content;
import java.io.File;
public class Context {
    public File getCacheDir() { return null; }
    public SharedPreferences getSharedPreferences(String name, int mode) {
        return new SharedPreferences() {
            public Editor edit() {
                return new Editor() {
                    public Editor putBoolean(String k, boolean v) { return this; }
                    public void apply() {}
                };
            }
            public boolean getBoolean(String k, boolean def) { return def; }
        };
    }
}
""",
    "android/view/KeyEvent.java": """
package android.view;
public class KeyEvent {
    public static final int ACTION_DOWN = 0;
    public static final int KEYCODE_MENU = 82;
    public static final int KEYCODE_DPAD_CENTER = 23;
    public static final int KEYCODE_ENTER = 66;
    public static final int KEYCODE_NUMPAD_ENTER = 160;
    public static final int KEYCODE_BACK = 4;
    public static final int KEYCODE_ESCAPE = 111;
    public static final int KEYCODE_DPAD_LEFT = 21;
    public static final int KEYCODE_DPAD_RIGHT = 22;
    public static final int KEYCODE_DPAD_UP = 19;
    public static final int KEYCODE_DPAD_DOWN = 20;
    private final int action, code, repeat;
    public KeyEvent(int action, int code) { this(action, code, 0); }
    public KeyEvent(int action, int code, int repeat) { this.action = action; this.code = code; this.repeat = repeat; }
    public int getKeyCode() { return code; }
    public int getAction() { return action; }
    public int getRepeatCount() { return repeat; }
}
""",
    "android/view/View.java": """
package android.view;
import android.content.Context;
public class View {
    public int invalidations = 0;
    public View(Context c) {}
    public Context getContext() { return new Context(); }
    public void invalidate() { invalidations++; }
    public int getWidth() { return 1280; }
    public int getHeight() { return 720; }
    public void setScaleX(float v) {}
    public void setScaleY(float v) {}
    public void setTranslationY(float v) {}
}
""",
    "org/json/JSONArray.java": """
package org.json;
import java.util.*;
public class JSONArray {
    final List<Object> list = new ArrayList<>();
    public int length() { return list.size(); }
    public JSONObject optJSONObject(int i) {
        if (i < 0 || i >= list.size()) return null;
        Object o = list.get(i);
        return o instanceof JSONObject ? (JSONObject) o : null;
    }
    public JSONArray put(Object o) { list.add(o); return this; }
}
""",
    "org/json/JSONObject.java": """
package org.json;
import java.util.*;
public class JSONObject {
    final Map<String, Object> map = new LinkedHashMap<>();
    public JSONObject() {}
    public JSONObject(String raw) {
        String s = raw.trim();
        if (s.startsWith("{") && s.endsWith("}")) s = s.substring(1, s.length() - 1);
        for (String pair : s.split(",")) {
            int c = pair.indexOf(':');
            if (c <= 0) continue;
            map.put(unq(pair.substring(0, c)), unq(pair.substring(c + 1)));
        }
    }
    private static String unq(String s) {
        s = s.trim();
        if (s.startsWith("\\"") && s.endsWith("\\"") && s.length() >= 2) {
            return s.substring(1, s.length() - 1);
        }
        return s;
    }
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
        Object o = map.get(k);
        return o instanceof Number ? ((Number) o).intValue() : 0;
    }
    public long optLong(String k) {
        Object o = map.get(k);
        return o instanceof Number ? ((Number) o).longValue() : 0L;
    }
    public JSONArray optJSONArray(String k) {
        Object o = map.get(k);
        return o instanceof JSONArray ? (JSONArray) o : null;
    }
    public String toString() {
        StringBuilder sb = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<String, Object> e : map.entrySet()) {
            if (!first) sb.append(',');
            first = false;
            sb.append('"').append(e.getKey()).append("\\":\\"").append(e.getValue()).append('"');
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
        arr.put(new JSONObject().put("stream_id", "87871000000002").put("name", "Existing"));
        Feeds.mergeKind("movie", arr);
        assert arr.length() == 1;
        Feeds.mergeKind("live", arr);
        assert arr.length() == 3;
        assert "RD: FF Canal Uno".equals(arr.optJSONObject(1).optString("name"));
        assert "79147".equals(arr.optJSONObject(1).optString("category_id"));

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
import java.util.concurrent.atomic.AtomicInteger;
import java.util.zip.GZIPOutputStream;
import org.json.*;

class MockItem extends TvItem {
    String kind, name, key, poster;
    MockItem(String k, String n, String id) { kind = k; name = n; key = id; }
    String getKind() { return kind; }
    String getName() { return name; }
    String getKey() { return key; }
    String getPoster() { return poster; }
}

class MockCtrl extends NativeTvController {
    TvItem detail, player, slot0, slot1;
    String modal = "", trailerId = "", state = "playing", sportsError = "";
    JSONObject prefs, meta, download;
    boolean multiActive = false;
    int audioSlot = 0;
    double pos = 10.0, dur = 120.0;
    List<JSONObject> events = new ArrayList<>();

    void back() {}
    TvItem getDetail() { return detail; }
    TvItem getPlayer() { return player; }
    String getModal() { return modal; }
    String getTrailerId() { return trailerId; }
    JSONObject getPrefs() { return prefs; }
    JSONObject getMetadata() { return meta; }
    void setModal(String k) {}
    void setModalData(JSONObject j) {}
    void setRoute(String s) {}
    void setting(String k, Object v) {}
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
    List<JSONObject> getRecords() { return Collections.emptyList(); }
    void recording(String a, JSONObject j) {}
    void random(String s, boolean b) {}
    void playRandomEpisodeOfSeries(TvItem t) {}
    JSONObject getDownload() { return download; }
    List<TvItem> randomSeriesPool() { return Collections.emptyList(); }
    void probeDownload(TvItem t) {}
    void trailer(String s) {}
    void control(String s, Object v) {}
    String getPlaybackState() { return state; }
    double getPlaybackPosition() { return pos; }
    double getPlaybackDuration() { return dur; }
    boolean getMultiActive() { return multiActive; }
    TvItem getMultiSlot0() { return slot0; }
    TvItem getMultiSlot1() { return slot1; }
    int getMultiAudioSlot() { return audioSlot; }
    void selectMultiAudio(int i) { audioSlot = i; }
    void swapMultiSlots() { TvItem tmp = slot0; slot0 = slot1; slot1 = tmp; }
}

class MockCinema extends Cinema {
    List<String> drawnTexts = new ArrayList<>();
    MockCinema(MockCtrl ctrl) { this.c = ctrl; this.page = "home"; this.cache = new android.util.LruCache(); }
    TvItem item() { return null; }
    void brand() {}
    void sidebar() {}
    void detail() {}
    String mode() { return page; }
    void tile(TvItem t, int x, int y, int w, int h, boolean focus) {}
    void text(String s, float x, float y, float size, int color, float w, boolean bold) { drawnTexts.add(s); }
    void button(String s, int l, int top, int w, boolean f) {}
    void box(float l, float y, float w, float h, int col, float radius) {}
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

    static void testPanels() {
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
        assert "telesistema11".equals(Guide.channel("RD: FF Telesistema HD"));
        assert "cdn".equals(Guide.channel("DO - CDN 37 FHD"));
        assert "antena7".equals(Guide.source("Antena.Latina.do"));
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

    public static void main(String[] args) throws Exception {
        rd.SuiteFeeds.run();
        testPanels();
        testGuide();
        testFilmStrip();
        System.out.println("Pruebas de rendimiento (Panels, Feeds, Guide, FilmStrip): OK");
    }
}
"""


def verify_bytecode(out_dir: Path) -> None:
    """Comprueba firmas binarias y ausencia de asignaciones en bucles de dibujo."""
    javap_panels = subprocess.check_output(
        ["javap", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/Panels.class")]
    ).decode("latin-1")
    cinema_code = CINEMA_SMALI.read_text(encoding="utf-8")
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

    javap_fs = subprocess.check_output(
        ["javap", "-s", "-c", "-p", str(out_dir / "com/xupertv/plus/tv/FilmStrip.class")]
    ).decode("latin-1")
    fasttv_code = FASTTV_SMALI.read_text(encoding="utf-8")
    for name, desc in set(re.findall(r"com/xupertv/plus/tv/FastTV\.([\w$]+):([^\s]+)", javap_fs)):
        target = f"{name}:{desc}"
        assert any(
            line.startswith(".field ") and line.endswith(" " + target) and " private " not in line
            for line in fasttv_code.splitlines()
        ), f"Referencia FastTV inválida: {target}"

    show_body = javap_fs[javap_fs.index("void show(android.graphics.Canvas, int);"):javap_fs.index("void load(int, int);")]
    for line in show_body.splitlines():
        if " new " in line:
            assert "RectF" not in line, line

    data_code = DATA_SMALI.read_text(encoding="utf-8")
    assert ".class public Lrd/Data;" in data_code
    assert ".method public static list()[[Ljava/lang/String;" in data_code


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

    sample = (
        b"HDR"
        + pkg.enc("com.xupertv.ffrd.tv") * 3
        + pkg.enc("2.1.0")
        + bytes.fromhex("0800001012000000")
        + b"END"
    )
    patched = pkg.patch_manifest(sample, "com.xupertv.ffpr.tv", "2.2p2", 21)
    assert len(patched) == len(sample)
    assert patched.count(pkg.enc("com.xupertv.ffpr.tv")) == 3
    assert patched.count(pkg.enc("2.2p2")) == 1
    assert patched.count(bytes.fromhex("0800001015000000")) == 1

    for bad_args in [
        ("com.xupertv.too.long.tv", "2.2.0", 20),
        ("com.xupertv.ff22.tv", "2.2.10", 20),
    ]:
        failed = False
        try:
            pkg.patch_manifest(sample, *bad_args)
        except AssertionError:
            failed = True
        assert failed, f"Debió rechazar parámetros inválidos: {bad_args}"

    failed_flavor = False
    try:
        pkg.resolve_config({"BUILD_FLAVOR": "invalido"})
    except AssertionError:
        failed_flavor = True
    assert failed_flavor


def main() -> None:
    verify_packaging()
    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = Path(tmp)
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

        stub_files = [str(p) for p in stub_dir.rglob("*.java")]
        real_files = [str(p) for p in sorted(SRC.glob("*.java"))]

        # 1. Compilar todos los fuentes reales sin modificar contra Api/RdApi/FFmpeg*
        subprocess.run(
            ["javac", "--release", "8", "-encoding", "UTF-8", "-d", str(out_real)] + stub_files + real_files,
            check=True,
        )
        verify_bytecode(out_real)

        # 2. Compilar y ejecutar la suite de comportamiento con stubs no nativos
        for name in ("Panels.java", "Guide.java", "FilmStrip.java", "FFmpegSession.java", "FFmpegKitConfig.java", "FFmpegKit.java"):
            shutil.copy(SRC / name, test_src / name)
        shutil.copy(SRC / "Feeds.java", test_src / "Feeds.java")

        def unnative(m):
            ret, sig = m.group(1), m.group(2)
            if ret == "void":
                return f"{ret} {sig} {{}}"
            if ret == "boolean":
                return f"{ret} {sig} {{ return false; }}"
            if ret in ("int", "double"):
                return f"{ret} {sig} {{ return 0; }}"
            return f"{ret} {sig} {{ return null; }}"

        api_non_native = re.sub(
            r"\bnative\s+([\w<>\[\]]+)\s+([\w$]+\([^)]*\))\s*;",
            unnative,
            (SRC / "Api.java").read_text(encoding="utf-8"),
        )
        (test_src / "Api.java").write_text(api_non_native, encoding="utf-8")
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
