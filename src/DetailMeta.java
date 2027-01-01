package com.xupertv.plus.tv;

import android.graphics.Bitmap;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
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
    static final float TAGLINE_Y = 208f;
    static final float MAX_ROW_WIDTH = 640f;
    static final float MAX_PILL_WIDTH = 148f;
    static final int PLOT_Y_NORMAL = 222;
    static final int PLOT_Y_WITH_TAGLINE = 236;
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
        boolean logoChanged = st.item != item || st.summary != tmdb || !portalLogo.equals(st.portalLogo);
        if (!logoChanged && st.metadata == meta && st.episodes == episodes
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
        if (item != null) rebuild(st, item, meta, episodes, tmdb);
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

    static int draw(Cinema v, TvItem item) {
        Panels panels = Panels.states.get(v);
        if (item == null || panels == null) return PLOT_Y_NORMAL;
        State st = panels.detailMeta;
        if (st.item != item) return PLOT_Y_NORMAL;
        drawState(v, st);
        return st.plotY;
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
            v.box(START_X - 6f, TAGLINE_Y - 16f, st.taglineWidth + 14f, 22f, TAGLINE_BG, 5f);
            v.text(st.tagline, START_X, TAGLINE_Y, 16f, DIM, Float.POSITIVE_INFINITY, false);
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

        measure.setTextSize(16f);
        st.tagline = fitText(measure, tagline, MAX_ROW_WIDTH - 14f);
        st.taglineWidth = measure.measureText(st.tagline);
        st.plotY = st.tagline.isEmpty() ? PLOT_Y_NORMAL : PLOT_Y_WITH_TAGLINE;
    }

    private static String buildPrimaryLine(boolean series, boolean live, int year, int runtimeMin, int seasons, int episodes, boolean noGenres) {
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

    private static double extractRating(JSONObject meta, Tmdb.Summary tmdb) {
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

    private static int extractYear(TvItem item, JSONObject meta, Tmdb.Summary tmdb) {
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

    private static int extractDurationMinutes(TvItem item, JSONObject meta, Tmdb.Summary tmdb) {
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

    private static int[] countEpisodes(List<TvItem> episodes) {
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

    private static List<String> extractGenres(JSONObject meta, Tmdb.Summary tmdb) {
        List<String> out = new ArrayList<>();
        if (meta != null) {
            JSONArray arr = meta.optJSONArray("genres");
            if (arr != null) {
                for (int i = 0; i < arr.length() && out.size() < 5; i++) {
                    JSONObject o = arr.optJSONObject(i);
                    String g = o != null ? safe(o.optString("name")) : safe(arr.optString(i));
                    addUnique(out, g);
                }
            }
            if (out.isEmpty()) {
                String joined = safe(meta.optString("genre"));
                if (!joined.isEmpty()) {
                    String[] parts = joined.split("[,/·|]");
                    for (int i = 0; i < parts.length && out.size() < 5; i++) {
                        addUnique(out, safe(parts[i]));
                    }
                }
            }
        }
        if (out.isEmpty() && tmdb != null && tmdb.genres != null) {
            for (int i = 0; i < tmdb.genres.length && out.size() < 5; i++) {
                addUnique(out, safe(tmdb.genres[i]));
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

    private static String extractTagline(JSONObject meta, Tmdb.Summary tmdb) {
        String t = meta == null ? "" : safe(meta.optString("tagline"));
        if (t.isEmpty() && tmdb != null) t = safe(tmdb.tagline);
        if ("null".equalsIgnoreCase(t)) return "";
        return t.replace('\n', ' ').replace('\r', ' ').trim();
    }

    private static String fitText(Paint paint, String text, float maxWidth) {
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
