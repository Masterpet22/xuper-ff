package com.xupertv.plus.tv;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Environment;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStreamWriter;
import java.io.Writer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

public final class Backup {
    static final int SCHEMA_VERSION = 1;
    static final int MAX_BYTES = 512 * 1024;
    static final String FILE_NAME = "xuper_ff_backup.json";

    private Backup() {}

    public static final class Parsed {
        public boolean hasLight;
        public boolean light;
        public boolean hasClassic;
        public boolean classic;
        public String renderMode = "";
        public boolean hasAutoplay;
        public boolean autoplay;
        public boolean hasSubtitlesOff;
        public boolean subtitlesOff;
        public List<String> searchHistory = Collections.emptyList();
        public final HashSet<String> favoriteKeys = new HashSet<>();
        public int totalFavorites;
    }

    public static final class Result {
        public final boolean ok;
        public final String message;
        public final String path;
        public final Parsed parsed;

        Result(boolean ok, String message, String path, Parsed parsed) {
            this.ok = ok;
            this.message = message;
            this.path = path == null ? "" : path;
            this.parsed = parsed;
        }
    }

    public static JSONObject buildPayload(
        String appPackage,
        boolean light,
        boolean classic,
        JSONObject prefs,
        List<TvItem> favLive,
        List<TvItem> favMovie,
        List<TvItem> favSeries,
        List<TvItem> history,
        List<String> searches,
        long now
    ) throws Exception {
        JSONObject root = new JSONObject();
        root.put("schemaVersion", SCHEMA_VERSION);
        root.put("exportedAt", now);
        root.put("appPackage", appPackage == null ? "" : appPackage);

        JSONObject ffUi = new JSONObject();
        ffUi.put("light", light);
        ffUi.put("classic22", classic);
        root.put("ffUi", ffUi);

        JSONObject p = new JSONObject();
        if (prefs != null) {
            String rm = prefs.optString("renderMode");
            if ("compatible".equals(rm) || "smooth".equals(rm)) p.put("renderMode", rm);
            p.put("autoplay", prefs.optBoolean("autoplay", true));
            p.put("subtitlesOff", prefs.optBoolean("subtitlesOff", true));
        }
        root.put("prefs", p);

        JSONObject favs = new JSONObject();
        favs.put("live", encodeItems(favLive, false));
        favs.put("movie", encodeItems(favMovie, false));
        favs.put("series", encodeItems(favSeries, false));
        root.put("favorites", favs);

        root.put("history", encodeItems(history, true));

        JSONArray sh = new JSONArray();
        if (searches != null) {
            for (String s : searches) {
                String norm = SearchHistory.normalize(s);
                if (!norm.isEmpty()) sh.put(norm);
                if (sh.length() >= SearchHistory.MAX_ITEMS) break;
            }
        }
        root.put("searchHistory", sh);
        return root;
    }

    static JSONArray encodeItems(List<TvItem> items, boolean includeKind) throws Exception {
        JSONArray arr = new JSONArray();
        if (items == null) return arr;
        HashSet<String> seen = new HashSet<>();
        for (TvItem t : items) {
            if (t == null) continue;
            String k = t.getKey();
            if (k == null || k.isEmpty() || !seen.add(k)) continue;
            JSONObject obj = new JSONObject();
            obj.put("key", k);
            obj.put("name", t.getName() == null ? "" : t.getName());
            if (includeKind) obj.put("kind", t.getKind() == null ? "" : t.getKind());
            arr.put(obj);
            if (arr.length() >= 300) break;
        }
        return arr;
    }

    public static Parsed parsePayload(String raw) throws Exception {
        if (raw == null || raw.trim().isEmpty()) throw new IOException("Archivo vacío");
        JSONObject root = new JSONObject(raw);
        int ver = root.optInt("schemaVersion");
        if (ver != SCHEMA_VERSION) throw new IOException("Versión de respaldo no compatible: " + ver);

        Parsed out = new Parsed();
        JSONObject ffUi = root.optJSONObject("ffUi");
        if (ffUi != null) {
            if (ffUi.has("light")) { out.hasLight = true; out.light = ffUi.optBoolean("light", true); }
            if (ffUi.has("classic22")) { out.hasClassic = true; out.classic = ffUi.optBoolean("classic22", false); }
        }

        JSONObject prefs = root.optJSONObject("prefs");
        if (prefs != null) {
            String rm = prefs.optString("renderMode");
            if ("compatible".equals(rm) || "smooth".equals(rm)) out.renderMode = rm;
            if (prefs.has("autoplay")) { out.hasAutoplay = true; out.autoplay = prefs.optBoolean("autoplay", true); }
            if (prefs.has("subtitlesOff")) { out.hasSubtitlesOff = true; out.subtitlesOff = prefs.optBoolean("subtitlesOff", true); }
        }

        JSONArray sh = root.optJSONArray("searchHistory");
        if (sh != null) {
            List<String> list = new ArrayList<>();
            for (int i = 0; i < sh.length() && list.size() < SearchHistory.MAX_ITEMS; i++) {
                String term = SearchHistory.normalize(sh.optString(i));
                if (!term.isEmpty()) list.add(term);
            }
            out.searchHistory = list;
        }

        JSONObject favs = root.optJSONObject("favorites");
        if (favs != null) {
            for (String kind : new String[] { "live", "movie", "series" }) {
                JSONArray arr = favs.optJSONArray(kind);
                if (arr == null) continue;
                for (int i = 0; i < arr.length(); i++) {
                    JSONObject item = arr.optJSONObject(i);
                    if (item == null) continue;
                    String key = item.optString("key");
                    if (!key.isEmpty() && out.favoriteKeys.add(key)) out.totalFavorites++;
                }
            }
        }
        return out;
    }

    static List<File> candidateFiles(Context ctx) {
        List<File> list = new ArrayList<>(3);
        try {
            File pub = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS);
            if (pub != null) list.add(new File(new File(pub, "XuperFF"), FILE_NAME));
        } catch (Exception ignored) {
        }
        if (ctx != null) {
            try {
                File ext = ctx.getExternalFilesDir(null);
                if (ext != null) list.add(new File(ext, FILE_NAME));
            } catch (Exception ignored) {
            }
            try {
                File priv = ctx.getFilesDir();
                if (priv != null) list.add(new File(priv, FILE_NAME));
            } catch (Exception ignored) {
            }
        }
        return list;
    }

    public static File writeAtomic(File target, String content) throws IOException {
        File parent = target.getParentFile();
        if (parent != null && !parent.exists() && !parent.mkdirs() && !parent.isDirectory()) {
            throw new IOException("No se pudo crear carpeta: " + parent.getAbsolutePath());
        }
        File tmp = new File(parent, target.getName() + ".tmp");
        try {
            try (Writer w = new OutputStreamWriter(new FileOutputStream(tmp), "UTF-8")) {
                w.write(content);
            }
            if (!tmp.renameTo(target)) {
                if (target.exists()) target.delete();
                if (!tmp.renameTo(target)) {
                    throw new IOException("No se pudo escribir " + target.getAbsolutePath());
                }
            }
            return target;
        } catch (IOException ex) {
            tmp.delete();
            throw ex;
        }
    }

    public static String readLimited(File file) throws IOException {
        if (file == null || !file.isFile()) throw new IOException("Archivo no encontrado");
        long len = file.length();
        if (len <= 0 || len > MAX_BYTES) throw new IOException("Tamaño de respaldo inválido");
        ByteArrayOutputStream bos = new ByteArrayOutputStream((int) len);
        try (InputStream in = new FileInputStream(file)) {
            byte[] buf = new byte[4096];
            int total = 0;
            int n;
            while ((n = in.read(buf)) > 0) {
                total += n;
                if (total > MAX_BYTES) throw new IOException("Tamaño máximo excedido");
                bos.write(buf, 0, n);
            }
        }
        return new String(bos.toByteArray(), "UTF-8");
    }

    public static Result exportToContext(Context ctx, NativeTvController c, boolean light, boolean classic) {
        if (ctx == null || c == null) return new Result(false, "Contexto no disponible.", "", null);
        try {
            List<TvItem> favLive = safeList(c.favorites("live"));
            List<TvItem> favMovie = safeList(c.favorites("movie"));
            List<TvItem> favSeries = safeList(c.favorites("series"));
            List<TvItem> hist = safeList(c.history());
            List<String> searches = SearchHistory.load(ctx);
            JSONObject payload = buildPayload(
                ctx.getPackageName(),
                light,
                classic,
                c.getPrefs(),
                favLive,
                favMovie,
                favSeries,
                hist,
                searches,
                System.currentTimeMillis()
            );
            String json = payload.toString();
            File written = null;
            IOException lastErr = null;
            for (File candidate : candidateFiles(ctx)) {
                try {
                    written = writeAtomic(candidate, json);
                    break;
                } catch (IOException ex) {
                    lastErr = ex;
                }
            }
            if (written == null) {
                return new Result(false, "No se pudo guardar el respaldo" + (lastErr == null ? "." : ": " + lastErr.getMessage()), "", null);
            }
            int favTotal = favLive.size() + favMovie.size() + favSeries.size();
            String msg = "Exportado: " + favTotal + " favoritos, " + searches.size() + " búsquedas. Archivo: " + written.getAbsolutePath();
            return new Result(true, msg, written.getAbsolutePath(), null);
        } catch (Exception ex) {
            return new Result(false, "Error al exportar respaldo.", "", null);
        }
    }

    public static Result importFromContext(Context ctx, NativeTvController c) {
        if (ctx == null || c == null) return new Result(false, "Contexto no disponible.", "", null);
        File best = null;
        for (File candidate : candidateFiles(ctx)) {
            if (candidate.isFile() && candidate.length() > 0 && candidate.length() <= MAX_BYTES) {
                if (best == null || candidate.lastModified() > best.lastModified()) best = candidate;
            }
        }
        if (best == null) {
            List<File> dirs = candidateFiles(ctx);
            String hint = dirs.isEmpty() ? FILE_NAME : dirs.get(0).getAbsolutePath();
            return new Result(false, "No se encontró respaldo. Colócalo en: " + hint, "", null);
        }
        try {
            Parsed parsed = parsePayload(readLimited(best));
            int appliedSettings = applyParsed(ctx, c, parsed);
            String msg = "Importado desde " + best.getName() + ": " + appliedSettings + " ajustes, " + parsed.searchHistory.size() + " búsquedas";
            if (parsed.totalFavorites > 0) msg += ", " + parsed.totalFavorites + " favoritos en archivo";
            return new Result(true, msg + ".", best.getAbsolutePath(), parsed);
        } catch (Exception ex) {
            return new Result(false, "Respaldo inválido o dañado (" + best.getName() + ").", best.getAbsolutePath(), null);
        }
    }

    public static int applyParsed(Context ctx, NativeTvController c, Parsed parsed) {
        int count = 0;
        if (ctx != null) {
            SharedPreferences sp = ctx.getSharedPreferences(SearchHistory.PREFS, 0);
            if (sp != null) {
                SharedPreferences.Editor ed = sp.edit();
                if (parsed.hasLight) { ed.putBoolean("light", parsed.light); count++; }
                if (parsed.hasClassic) { ed.putBoolean("classic22", parsed.classic); count++; }
                ed.apply();
            }
            if (!parsed.searchHistory.isEmpty()) {
                List<String> merged = SearchHistory.load(ctx);
                for (int i = parsed.searchHistory.size() - 1; i >= 0; i--) {
                    merged = SearchHistory.insert(merged, parsed.searchHistory.get(i));
                }
                SharedPreferences sp2 = ctx.getSharedPreferences(SearchHistory.PREFS, 0);
                if (sp2 != null) sp2.edit().putString(SearchHistory.KEY, SearchHistory.serialize(merged)).apply();
            }
        }
        if (c != null) {
            if (!parsed.renderMode.isEmpty()) { c.setting("renderMode", parsed.renderMode); count++; }
            if (parsed.hasAutoplay) { c.setting("autoplay", parsed.autoplay); count++; }
            if (parsed.hasSubtitlesOff) { c.setting("subtitlesOff", parsed.subtitlesOff); count++; }
            if (!parsed.favoriteKeys.isEmpty()) {
                restoreKnownFavorites(c, parsed.favoriteKeys);
            }
        }
        return count;
    }

    static void restoreKnownFavorites(NativeTvController c, HashSet<String> wantedKeys) {
        List<TvItem> pool = new ArrayList<>();
        pool.addAll(safeList(c.recentLiveChannels()));
        pool.addAll(safeList(c.history()));
        HashSet<String> done = new HashSet<>();
        for (TvItem item : pool) {
            if (item == null) continue;
            String k = item.getKey();
            if (k == null || !wantedKeys.contains(k) || !done.add(k)) continue;
            if (!c.favorite(item)) c.toggleFavorite(item);
        }
    }

    static List<TvItem> safeList(List<TvItem> src) {
        return src == null ? Collections.<TvItem>emptyList() : src;
    }
}
