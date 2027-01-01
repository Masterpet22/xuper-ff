package com.xupertv.plus.tv;

import android.graphics.Bitmap;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;
import org.json.JSONArray;
import org.json.JSONObject;

final class DetailMeta {
    static final int WHITE = 0xfffafafa;
    static final int DIM = 0xffd0d0d8;
    static final int PILL_BG = 0xd91b1b21;
    static final int PILL_BORDER = 0x44ffffff;
    static final int PILL_ACCENT = 0xff525264;
    static final int RATING_BG = 0xeb101016;
    static final int RATING_BORDER = 0x55ffffff;
    static final int TAGLINE_BG = 0x9908080c;
    static final int RATING_HIGH = 0xff2ec27e;
    static final int RATING_MID = 0xfff5c211;
    static final int RATING_LOW = 0xffa6a6b2;

    static final int MAX_PILLS = 3;
    static final float START_X = 54f;
    static final float ROW_Y = 162f;
    static final float ROW_H = 26f;
    static final float ROW_BASELINE = 181f;
    static final float TAGLINE_Y = 206f;
    static final float TAGLINE_SIZE = 15f;
    static final float MAX_ROW_WIDTH = 640f;
    static final float MAX_PILL_WIDTH = 148f;
    static final int PLOT_Y_NORMAL = 216;
    static final int PLOT_Y_WITH_TAGLINE = 226;
    static final int PLOT_LINE_STEP = 21;
    static final float PLOT_WIDTH = 620f;
    static final float PLOT_SIZE = 18f;
    static final int CREDITS_Y_NORMAL = 284;
    static final int CREDITS_Y_WITH_TAGLINE = 292;
    static final float CREDITS_SIZE = 15f;
    private static final int COMPACT_CAST_LIMIT = 3;
    private static final Pattern WHITESPACE = Pattern.compile("[\\s\\p{Z}]+");
    private static final float TITLE_X = 52f;
    private static final float LOGO_BOTTOM = 150f;
    private static final float LOGO_MAX_WIDTH = 460f;
    private static final float LOGO_MAX_HEIGHT = 76f;
    private static final float BACKDROP_START_X = 320f; // Cinema.hero places the artwork here.
    private static final int LOGO_SCRIM = 0x70070707;
    private static final RectF LOGO_RECT = new RectF();
    private static final Paint LOGO_PAINT = new Paint(Paint.FILTER_BITMAP_FLAG);

    static final class State {
        TvItem item;
        JSONObject metadata;
        List<TvItem> episodes;
        Tmdb.Summary summary;
        int metadataSize, episodeCount;
        String portalLogo = "";
        String logoUrl = "";
        String portalPlot = "";
        String portalDirector = "";
        String portalCastText = "";
        final String[] portalCast = new String[COMPACT_CAST_LIMIT];
        final Paint measure = new Paint(Paint.ANTI_ALIAS_FLAG);
        boolean hasRating;
        String ratingText = "";
        int ratingColor = RATING_LOW;
        float ratingWidth;

        String primaryText = "";
        float primaryX = START_X;

        int pillCount;
        final String[] pillTexts = new String[MAX_PILLS];
        final float[] pillXs = new float[MAX_PILLS];
        final float[] pillWidths = new float[MAX_PILLS];

        String tagline = "";
        float taglineWidth;
        int plotY = PLOT_Y_NORMAL;
        final String[] plotLines = {"", "", ""};
        String creditsText = "";
        float creditsWidth;
        int creditsY = CREDITS_Y_NORMAL;
    }

    private DetailMeta() {}

    static int ratingColorFor(double rating) {
        if (rating >= 7.5) return RATING_HIGH;
        if (rating >= 6.0) return RATING_MID;
        return RATING_LOW;
    }

    static boolean resolve(State st, TvItem item, JSONObject meta, List<TvItem> episodes, Tmdb.Summary tmdb) {
        int metadataSize = meta == null ? 0 : meta.length();
        int episodeCount = episodes == null ? 0 : episodes.size();
        String portalLogo = meta != null && Tmdb.supports(item) ? meta.optString("logo", "") : "";
        String portalPlot = meta == null ? "" : meta.optString("plot", "");
        String portalDirector = meta == null ? "" : meta.optString("director", "");
        boolean castChanged = updatePortalCast(st, meta);
        boolean logoChanged = st.item != item || st.summary != tmdb || !portalLogo.equals(st.portalLogo);
        if (!logoChanged && !castChanged && portalPlot.equals(st.portalPlot) && portalDirector.equals(st.portalDirector)
                && st.metadata == meta && st.episodes == episodes
                && st.metadataSize == metadataSize && st.episodeCount == episodeCount) return false;
        if (logoChanged) {
            st.portalLogo = portalLogo;
            String url = Tmdb.normalizeLogoUrl(portalLogo);
            st.logoUrl = url.isEmpty() && tmdb != null ? tmdb.logoUrl : url;
        }
        st.item = item;
        st.metadata = meta;
        st.episodes = episodes;
        st.summary = tmdb;
        st.metadataSize = metadataSize;
        st.episodeCount = episodeCount;
        st.portalPlot = portalPlot;
        st.portalDirector = portalDirector;
        if (item != null) {
            rebuild(st, item, meta, episodes, tmdb);
        } else {
            Arrays.fill(st.plotLines, "");
            st.creditsText = "";
            st.creditsWidth = 0f;
        }
        return true;
    }

    static void drawTitle(Cinema v, TvItem item, JSONObject meta) {
        if (item == null) return;
        Panels panels = Panels.states.get(v);
        if (panels != null) {
            State st = panels.detailMeta;
            if (st.item == item && st.metadata == meta && !st.logoUrl.isEmpty()
                    && drawLogo(v, PosterLoader.getCached(v, st.logoUrl))) return;
        }
        String name = item.getName();
        if (name != null) v.title(name, TITLE_X, 148f, 700f, 57f);
    }

    private static boolean drawLogo(Cinema v, Bitmap bitmap) {
        if (bitmap == null || bitmap.isRecycled()) return false;
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        if (width <= 0 || height <= 0) return false;
        computeLogoRect(width, height, LOGO_RECT);
        float scaledWidth = LOGO_RECT.right - LOGO_RECT.left;
        float scaledHeight = LOGO_RECT.bottom - LOGO_RECT.top;
        if (scaledWidth < 1f || scaledHeight < 1f) return false;
        if (LOGO_RECT.right > BACKDROP_START_X) {
            v.box(LOGO_RECT.left, LOGO_RECT.top, scaledWidth, scaledHeight, LOGO_SCRIM, 6f);
        }
        v.g.drawBitmap(bitmap, null, LOGO_RECT, LOGO_PAINT);
        return true;
    }

    static void computeLogoRect(int width, int height, RectF rect) {
        float scale = Math.min(LOGO_MAX_WIDTH / width, LOGO_MAX_HEIGHT / height);
        float scaledWidth = Math.min(LOGO_MAX_WIDTH, width * scale);
        float scaledHeight = Math.min(LOGO_MAX_HEIGHT, height * scale);
        rect.set(TITLE_X, LOGO_BOTTOM - scaledHeight, TITLE_X + scaledWidth, LOGO_BOTTOM);
    }

    static void draw(Cinema v, TvItem item) {
        if (item == null) return;
        Panels panels = Panels.states.get(v);
        State st = panels == null ? null : panels.detailMeta;
        if (st == null || st.item != item) {
            drawPlot(v, null, PLOT_Y_NORMAL);
        } else {
            drawState(v, st);
        }
    }

    private static void drawState(Cinema v, State st) {
        // The fitted strings already use Cinema's typefaces. Skip its drawing-time truncation.
        if (st.hasRating) {
            v.box(START_X - 1f, ROW_Y - 1f, st.ratingWidth + 2f, ROW_H + 2f, RATING_BORDER, 7f);
            v.box(START_X, ROW_Y, st.ratingWidth, ROW_H, RATING_BG, 6f);
            v.box(START_X, ROW_Y + 4f, 4f, ROW_H - 8f, st.ratingColor, 2f);
            v.text(st.ratingText, START_X + 12f, ROW_BASELINE, 17f, st.ratingColor, Float.POSITIVE_INFINITY, true);
        }
        if (!st.primaryText.isEmpty()) {
            v.text(st.primaryText, st.primaryX, ROW_BASELINE, 18f, WHITE, Float.POSITIVE_INFINITY, true);
        }
        for (int i = 0; i < st.pillCount; i++) {
            float px = st.pillXs[i];
            float pw = st.pillWidths[i];
            v.box(px - 1f, ROW_Y, pw + 2f, ROW_H, PILL_BORDER, 7f);
            v.box(px, ROW_Y + 1f, pw, ROW_H - 2f, PILL_BG, 6f);
            v.box(px, ROW_Y + 6f, 3f, ROW_H - 12f, PILL_ACCENT, 1.5f);
            v.text(st.pillTexts[i], px + 10f, ROW_BASELINE - 1f, 15f, WHITE, Float.POSITIVE_INFINITY, false);
        }
        if (!st.tagline.isEmpty()) {
            v.box(START_X - 6f, TAGLINE_Y - 14f, st.taglineWidth + 14f, 18f, TAGLINE_BG, 5f);
            v.text(st.tagline, START_X, TAGLINE_Y, TAGLINE_SIZE, DIM, Float.POSITIVE_INFINITY, false);
        }
        drawPlot(v, st.plotLines, st.plotY);
        if (!st.creditsText.isEmpty()) {
            if (START_X + st.creditsWidth > BACKDROP_START_X) {
                v.box(START_X - 6f, st.creditsY - 15f, st.creditsWidth + 14f, 20f, TAGLINE_BG, 5f);
            }
            v.text(st.creditsText, START_X, st.creditsY, CREDITS_SIZE, DIM, Float.POSITIVE_INFINITY, false);
        }
    }

    private static void drawPlot(Cinema v, String[] lines, int y) {
        if (lines == null || lines[0].isEmpty()) {
            if (v.c != null && v.c.getDetailLoading()) {
                v.text("Cargando información…", START_X, y, PLOT_SIZE, WHITE, Float.POSITIVE_INFINITY, false);
            }
            return;
        }
        for (String line : lines) {
            if (line.isEmpty()) break;
            v.text(line, START_X, y, PLOT_SIZE, WHITE, Float.POSITIVE_INFINITY, false);
            y += PLOT_LINE_STEP;
        }
    }

    private static void rebuild(State st, TvItem item, JSONObject meta, List<TvItem> episodes, Tmdb.Summary tmdb) {
        boolean series = "series".equals(item.getKind());
        boolean live = "live".equals(item.getKind());

        double rating = extractRating(meta, tmdb);
        int year = extractYear(item, meta, tmdb);
        int runtimeMin = series ? 0 : extractDurationMinutes(item, meta, tmdb);
        int seasonCount = 0;
        int episodeCount = 0;
        if (series) {
            int[] epStats = countEpisodes(episodes);
            seasonCount = epStats[0];
            episodeCount = epStats[1];
            if (seasonCount <= 0 && tmdb != null && tmdb.seasons > 0) seasonCount = tmdb.seasons;
            if (episodeCount <= 0 && tmdb != null && tmdb.episodes > 0) episodeCount = tmdb.episodes;
        }
        List<String> genres = extractGenres(meta, tmdb);
        String tagline = extractTagline(meta, tmdb);

        float cursorX = START_X;
        float maxRight = START_X + MAX_ROW_WIDTH;
        Paint measure = st.measure;
        measure.setTypeface(Cinema.bold);
        if (rating >= 0.05) {
            st.hasRating = true;
            st.ratingText = String.format(Locale.US, "★ %.1f", rating);
            st.ratingColor = ratingColorFor(rating);
            measure.setTextSize(17f);
            st.ratingWidth = Math.max(72f, measure.measureText(st.ratingText) + 22f);
            cursorX += st.ratingWidth + 12f;
        } else {
            st.hasRating = false;
            st.ratingText = "";
            st.ratingColor = RATING_LOW;
            st.ratingWidth = 0f;
        }

        String primary = buildPrimaryLine(series, live, year, runtimeMin, seasonCount, episodeCount, genres.isEmpty());
        measure.setTextSize(18f);
        primary = fitText(measure, primary, maxRight - cursorX);
        st.primaryText = primary;
        st.primaryX = cursorX;
        if (!primary.isEmpty()) {
            cursorX += measure.measureText(primary) + 14f;
        }

        st.pillCount = 0;
        measure.setTypeface(Typeface.DEFAULT);
        measure.setTextSize(15f);
        for (int i = 0; i < genres.size() && st.pillCount < MAX_PILLS; i++) {
            float budget = Math.min(MAX_PILL_WIDTH, maxRight - cursorX - 1f);
            String fitted = fitText(measure, genres.get(i), budget - 20f);
            if (fitted.isEmpty()) continue;
            float pw = measure.measureText(fitted) + 20f;
            int idx = st.pillCount++;
            st.pillTexts[idx] = fitted;
            st.pillXs[idx] = cursorX;
            st.pillWidths[idx] = pw;
            cursorX += pw + 8f;
        }

        measure.setTextSize(TAGLINE_SIZE);
        st.tagline = fitText(measure, tagline, MAX_ROW_WIDTH - 14f);
        st.taglineWidth = measure.measureText(st.tagline);
        st.plotY = st.tagline.isEmpty() ? PLOT_Y_NORMAL : PLOT_Y_WITH_TAGLINE;
        st.creditsY = st.tagline.isEmpty() ? CREDITS_Y_NORMAL : CREDITS_Y_WITH_TAGLINE;

        String localPlot = oneLine(st.portalPlot);
        String tmdbPlot = tmdb == null ? "" : oneLine(tmdb.overview);
        boolean preferTmdb = !tmdbPlot.isEmpty() && (tmdbPlot.length() > localPlot.length()
            || localPlot.endsWith("…") || localPlot.endsWith("..."));
        measure.setTextSize(PLOT_SIZE);
        wrapPlot(measure, preferTmdb ? tmdbPlot : localPlot, st.plotLines);
        measure.setTextSize(CREDITS_SIZE);
        st.creditsText = buildCreditsLine(st, series, tmdb);
        st.creditsWidth = measure.measureText(st.creditsText);
    }

    private static boolean updatePortalCast(State st, JSONObject meta) {
        JSONArray credits = meta == null ? null : meta.optJSONArray("cast");
        String rawCast = credits == null && meta != null ? safe(meta.optString("cast", "")) : "";
        String[] textNames = null;
        if (!rawCast.isEmpty()) {
            if (rawCast.equals(st.portalCastText)) return false;
            if (rawCast.startsWith("[")) {
                try {
                    credits = new JSONArray(rawCast);
                } catch (Exception ignored) {
                    // Invalid local data falls back to the TMDB cast.
                }
            } else {
                textNames = rawCast.split("[,;|]");
            }
        }
        st.portalCastText = rawCast;
        String[] names = st.portalCast;
        int available = credits != null ? credits.length() : textNames != null ? textNames.length : 0;
        int count = 0;
        boolean changed = false;
        for (int i = 0; i < available && count < names.length; i++) {
            Object credit = credits != null ? credits.opt(i) : textNames[i];
            String name = credit instanceof JSONObject ? safe(((JSONObject) credit).optString("name", ""))
                : credit instanceof String ? safe((String) credit) : "";
            if (name.isEmpty() || containsName(names, count, name)) continue;
            changed |= !name.equals(names[count]);
            names[count++] = name;
        }
        while (count < names.length && names[count] != null) {
            names[count++] = null;
            changed = true;
        }
        return changed;
    }

    private static boolean containsName(String[] names, int count, String name) {
        for (int i = 0; i < count; i++) {
            if (name.equalsIgnoreCase(names[i])) return true;
        }
        return false;
    }

    static String oneLine(String raw) {
        String text = safe(raw);
        return text.isEmpty() ? text : WHITESPACE.matcher(text).replaceAll(" ").trim();
    }

    private static void wrapPlot(Paint paint, String remaining, String[] lines) {
        Arrays.fill(lines, "");
        for (int i = 0; i < lines.length && !remaining.isEmpty(); i++) {
            if (paint.measureText(remaining) <= PLOT_WIDTH) {
                lines[i] = remaining;
                break;
            }
            boolean last = i == lines.length - 1;
            float width = last ? PLOT_WIDTH - paint.measureText("…") : PLOT_WIDTH;
            int end = paint.breakText(remaining, true, width, null);
            if (end > 0 && Character.isHighSurrogate(remaining.charAt(end - 1))) end--;
            if (end == 0) break;
            int space = remaining.lastIndexOf(' ', end);
            if (space > 0) end = space;
            String line = remaining.substring(0, end);
            if (last) {
                lines[i] = fitText(paint, line + "…", PLOT_WIDTH);
                break;
            }
            lines[i] = line;
            remaining = remaining.substring(end).trim();
        }
    }

    private static String buildCreditsLine(State st, boolean series, Tmdb.Summary tmdb) {
        String director = oneLine(st.portalDirector);
        if (director.isEmpty() && tmdb != null) director = oneLine(tmdb.director);
        String direction = director.isEmpty() ? "" : (series ? "Creación: " : "Dirección: ") + director;
        List<String> actors = new ArrayList<>(COMPACT_CAST_LIMIT);
        for (String actor : st.portalCast) addUnique(actors, oneLine(actor));
        if (tmdb != null) {
            for (String actor : tmdb.cast) {
                if (actors.size() == COMPACT_CAST_LIMIT) break;
                addUnique(actors, oneLine(actor));
            }
        }
        if (actors.isEmpty()) return fitText(st.measure, direction, MAX_ROW_WIDTH);
        String cast = "Reparto: " + String.join(", ", actors);
        if (direction.isEmpty()) return fitText(st.measure, cast, MAX_ROW_WIDTH);
        String castText = " · " + cast;
        float directionWidth = Math.max(MAX_ROW_WIDTH / 2f, MAX_ROW_WIDTH - st.measure.measureText(castText));
        direction = fitText(st.measure, direction, directionWidth);
        return fitText(st.measure, direction + castText, MAX_ROW_WIDTH);
    }

    static String buildPrimaryLine(boolean series, boolean live, int year, int runtimeMin, int seasons, int episodes, boolean noGenres) {
        StringBuilder sb = new StringBuilder();
        if (year > 0) appendDot(sb, String.valueOf(year));
        if (live) {
            appendDot(sb, "En vivo");
        } else if (series) {
            if (seasons > 0 && episodes > 0) {
                appendDot(sb, seasons + " temp. · " + episodes + " ep.");
            } else if (seasons > 0) {
                appendDot(sb, seasons + (seasons == 1 ? " temporada" : " temporadas"));
            } else if (episodes > 0) {
                appendDot(sb, episodes + (episodes == 1 ? " episodio" : " episodios"));
            } else {
                appendDot(sb, "Serie");
            }
        } else {
            if (runtimeMin > 0) {
                appendDot(sb, runtimeMin + " min");
            } else if (year <= 0 || noGenres) {
                appendDot(sb, "Película");
            }
        }
        if (sb.length() == 0) {
            return series ? "Serie" : (live ? "En vivo" : "Película");
        }
        return sb.toString();
    }

    private static void appendDot(StringBuilder sb, String part) {
        if (part == null || part.isEmpty()) return;
        if (sb.length() > 0) sb.append(" · ");
        sb.append(part);
    }

    static double extractRating(JSONObject meta, Tmdb.Summary tmdb) {
        double r = 0.0;
        if (meta != null) {
            r = meta.optDouble("rating", 0.0);
            if (r <= 0.0) r = meta.optDouble("vote_average", 0.0);
        }
        if (r <= 0.0 && tmdb != null && tmdb.rating > 0.0) {
            r = tmdb.rating;
        }
        if (Double.isNaN(r) || Double.isInfinite(r) || r < 0.05 || r > 10.0) return 0.0;
        return r;
    }

    static int extractYear(TvItem item, JSONObject meta, Tmdb.Summary tmdb) {
        int y = item == null ? 0 : item.getYear();
        if (y < 1900 || y > 2100) y = 0;
        if (y == 0 && meta != null) {
            y = Tmdb.parseYear(safe(meta.optString("year")));
            if (y == 0) y = Tmdb.parseYear(safe(meta.optString("release_date")));
            if (y == 0) y = Tmdb.parseYear(safe(meta.optString("first_air_date")));
        }
        if (y == 0 && tmdb != null && tmdb.year > 0) y = tmdb.year;
        return y;
    }

    static int extractDurationMinutes(TvItem item, JSONObject meta, Tmdb.Summary tmdb) {
        int mins = 0;
        if (item != null && item.getDuration() > 0.0) {
            mins = (int) (item.getDuration() / 60.0);
        }
        if (mins <= 0 && meta != null) {
            mins = meta.optInt("duration", 0);
            if (mins <= 0) mins = meta.optInt("runtime", 0);
            if (mins <= 0) mins = parseDurationMinutes(safe(meta.optString("duration")));
            if (mins <= 0) mins = parseDurationMinutes(safe(meta.optString("runtime")));
            if (mins > 600) mins = mins / 60;
        }
        if (mins <= 0 && tmdb != null && tmdb.runtime > 0) {
            mins = tmdb.runtime;
        }
        return Math.max(0, mins);
    }

    static int parseDurationMinutes(String raw) {
        if (raw == null || raw.isEmpty()) return 0;
        String s = raw.trim();
        if (s.indexOf(':') > 0) {
            String[] parts = s.split(":");
            if (parts.length == 3) {
                int h = parseLeadingInt(parts[0]);
                int m = parseLeadingInt(parts[1]);
                return h * 60 + m;
            }
            if (parts.length == 2) {
                return parseLeadingInt(parts[0]);
            }
        }
        return parseLeadingInt(s);
    }

    private static int parseLeadingInt(String s) {
        if (s == null) return 0;
        int i = 0;
        int n = s.length();
        while (i < n && (s.charAt(i) < '0' || s.charAt(i) > '9')) i++;
        if (i >= n) return 0;
        int val = 0;
        while (i < n) {
            char ch = s.charAt(i);
            if (ch < '0' || ch > '9') break;
            val = val * 10 + (ch - '0');
            if (val > 100000) break;
            i++;
        }
        return val;
    }

    static int[] countEpisodes(List<TvItem> episodes) {
        if (episodes == null || episodes.isEmpty()) return new int[]{0, 0};
        Set<Integer> seasons = new HashSet<>();
        int count = 0;
        for (int i = 0; i < episodes.size(); i++) {
            TvItem ep = episodes.get(i);
            if (ep == null) continue;
            count++;
            int s = ep.getSeason();
            if (s > 0) seasons.add(Integer.valueOf(s));
        }
        return new int[]{seasons.size(), count};
    }

    static List<String> extractGenres(JSONObject meta, Tmdb.Summary tmdb) {
        return extractGenres(meta, tmdb, 5);
    }

    static List<String> extractGenres(JSONObject meta, Tmdb.Summary tmdb, int limit) {
        List<String> out = new ArrayList<>();
        if (meta != null) {
            JSONArray arr = meta.optJSONArray("genres");
            if (arr != null) {
                for (int i = 0; i < arr.length() && out.size() < limit; i++) {
                    JSONObject o = arr.optJSONObject(i);
                    String g = o != null ? safe(o.optString("name")) : safe(arr.optString(i));
                    addUnique(out, g);
                }
            }
            if (out.isEmpty()) {
                String joined = safe(meta.optString("genre"));
                if (!joined.isEmpty()) {
                    String[] parts = joined.split("[,/·|]");
                    for (int i = 0; i < parts.length && out.size() < limit; i++) {
                        addUnique(out, safe(parts[i]));
                    }
                }
            }
        }
        if (tmdb != null && tmdb.genres != null) {
            for (int i = 0; i < tmdb.genres.length && out.size() < limit; i++) {
                addUnique(out, safe(tmdb.genres[i]));
            }
        }
        return out;
    }

    static List<String> extractFullCast(JSONObject meta, Tmdb.Summary tmdb, int limit) {
        List<String> out = new ArrayList<>();
        if (meta != null) {
            JSONArray credits = meta.optJSONArray("cast");
            String rawCast = credits == null ? safe(meta.optString("cast", "")) : "";
            String[] textNames = null;
            if (!rawCast.isEmpty()) {
                if (rawCast.startsWith("[")) {
                    try {
                        credits = new JSONArray(rawCast);
                    } catch (Exception ignored) {}
                } else {
                    textNames = rawCast.split("[,;|]");
                }
            }
            int available = credits != null ? credits.length() : textNames != null ? textNames.length : 0;
            for (int i = 0; i < available && out.size() < limit; i++) {
                Object credit = credits != null ? credits.opt(i) : textNames[i];
                String name = credit instanceof JSONObject ? safe(((JSONObject) credit).optString("name", ""))
                    : credit instanceof String ? safe((String) credit) : "";
                addUnique(out, oneLine(name));
            }
        }
        if (tmdb != null && tmdb.cast != null) {
            for (int i = 0; i < tmdb.cast.length && out.size() < limit; i++) {
                addUnique(out, oneLine(tmdb.cast[i]));
            }
        }
        return out;
    }

    private static void addUnique(List<String> list, String value) {
        if (value == null || value.isEmpty() || "null".equalsIgnoreCase(value)) return;
        for (int i = 0; i < list.size(); i++) {
            if (list.get(i).equalsIgnoreCase(value)) return;
        }
        list.add(value);
    }

    static String extractTagline(JSONObject meta, Tmdb.Summary tmdb) {
        String t = meta == null ? "" : safe(meta.optString("tagline"));
        if (t.isEmpty() && tmdb != null) t = safe(tmdb.tagline);
        if ("null".equalsIgnoreCase(t)) return "";
        return t.replace('\n', ' ').replace('\r', ' ').trim();
    }

    static String fitText(Paint paint, String text, float maxWidth) {
        if (maxWidth <= 0f || text.isEmpty()) return "";
        if (paint.measureText(text) <= maxWidth) return text;
        float prefixWidth = maxWidth - paint.measureText("…");
        if (prefixWidth <= 0f) return "";
        int end = paint.breakText(text, true, prefixWidth, null);
        if (end > 0 && Character.isHighSurrogate(text.charAt(end - 1))) end--;
        while (end > 0) {
            String fitted = text.substring(0, end).trim() + "…";
            if (paint.measureText(fitted) <= maxWidth) return fitted;
            end = text.offsetByCodePoints(end, -1);
        }
        return "";
    }

    private static String safe(String s) {
        return s == null || "null".equals(s) ? "" : s.trim();
    }
}
