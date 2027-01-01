package com.xupertv.plus.tv;

import android.graphics.Bitmap;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Shader;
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
    static final int RED = 0xffe50914;
    static final int EP_PANEL_BG = 0xeb121216;
    static final int EP_PANEL_BORDER = 0xff2b2b34;
    static final int EP_TRACK_BG = 0x88bbbbbb;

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
    static final float PROGRESS_BAR_X = START_X;
    static final float PROGRESS_BAR_Y = 304f;
    static final float PROGRESS_BAR_W = 248f;
    static final float PROGRESS_TEXT_X = 314f;
    static final float PROGRESS_TEXT_Y = 310f;
    static final float PROGRESS_TEXT_SIZE = 15f;
    static final float PROGRESS_TEXT_MAX_W = 380f;
    static final float EP_TITLE_WIDTH = 860f;
    static final float EP_TITLE_SIZE = 19f;
    static final float EP_OVERVIEW_SIZE = 15f;
    static final float EP_BADGE_SIZE = 15f;
    static final float EP_PANEL_X = 306f;
    static final float EP_PANEL_Y = 154f;
    static final float EP_PANEL_W = 914f;
    static final float EP_PANEL_H = 118f;
    static final float EP_INNER_X = 326f;
    static final float EP_INNER_RIGHT = 1200f;
    static final float EP_BAR_W = 260f;
    static final float EP_LEGEND_Y = 692f;
    static final String EP_LEGEND = "↑ ↓ Elegir · ← Temporadas · → Episodios · OK Reproducir · Atrás Volver";
    private static final int COMPACT_CAST_LIMIT = 3;
    private static final Pattern WHITESPACE = Pattern.compile("[\\s\\p{Z}]+");
    private static final float TITLE_X = 52f;
    private static final float LOGO_BOTTOM = 150f;
    private static final float LOGO_MAX_WIDTH = 460f;
    private static final float LOGO_MAX_HEIGHT = 76f;
    private static final float BACKDROP_START_X = 320f; // Cinema.hero places the artwork here.
    private static final float HERO_WIDTH = 1280f;
    private static final float HERO_LEFT_SCRIM_WIDTH = 800f;
    private static final float HERO_BOTTOM_START_FRAC = 0.36f;
    private static final float HERO_TOP_SCRIM_HEIGHT = 84f;
    private static final int LOGO_SCRIM = 0x70070707;
    private static final RectF LOGO_RECT = new RectF();
    private static final Paint LOGO_PAINT = new Paint(Paint.FILTER_BITMAP_FLAG);
    private static final Paint SCRIM_PAINT = new Paint();
    private static final Matrix SCRIM_MATRIX = new Matrix();
    private static final LinearGradient HERO_LEFT_GRADIENT = new LinearGradient(
        0f, 0f, 1f, 0f,
        new int[]{0xff070707, 0xec070707, 0xb8070707, 0x4d070707, 0x00070707},
        new float[]{0f, 0.26f, 0.50f, 0.74f, 1f},
        Shader.TileMode.CLAMP
    );
    private static final LinearGradient HERO_BOTTOM_GRADIENT = new LinearGradient(
        0f, 0f, 0f, 1f,
        new int[]{0x00070707, 0x38070707, 0xb8070707, 0xf5070707, 0xff070707},
        new float[]{0f, 0.35f, 0.68f, 0.90f, 1f},
        Shader.TileMode.CLAMP
    );
    private static final LinearGradient HERO_TOP_GRADIENT = new LinearGradient(
        0f, 0f, 0f, 1f,
        new int[]{0x99070707, 0x00070707},
        new float[]{0f, 1f},
        Shader.TileMode.CLAMP
    );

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

        String resumeKey = "";
        int resumePosSec = -1;
        int resumeDurSec = -1;
        boolean resumeCompleted;
        int resumeSeason;
        int resumeEpisode;
        String progressText = "";
        boolean progressCompleted;

        String epKey = "";
        String epRawName = "";
        int epSeason = -1;
        int epNumber = -1;
        int epPosSec = -1;
        int epDurSec = -1;
        boolean epCompleted;
        int epIndex = -1;
        int epTotal = -1;
        boolean epSeasonFocus;
        Tmdb.EpisodeInfo epTmdb;

        String epBadgeText = "";
        float epBadgeWidth;
        boolean epHasRating;
        String epRatingText = "";
        int epRatingColor = RATING_LOW;
        float epRatingWidth;
        String epMetaText = "";
        String epSubText = "";
        final String[] epTitleLines = {"", ""};
        final String[] epOverviewLines = {"", ""};
        String epProgressText = "";
        float epProgressWidth;
        float epProgressRatio;
        boolean epHasProgress;
        boolean epProgressCompleted;
        String epCounterText = "";
        float epCounterWidth;
    }

    private DetailMeta() {}

    static int ratingColorFor(double rating) {
        if (rating >= 7.5) return RATING_HIGH;
        if (rating >= 6.0) return RATING_MID;
        return RATING_LOW;
    }

    static boolean resolve(State st, TvItem item, JSONObject meta, List<TvItem> episodes, Tmdb.Summary tmdb) {
        return resolve(st, item, meta, episodes, tmdb, null);
    }

    static boolean resolve(State st, TvItem item, JSONObject meta, List<TvItem> episodes, Tmdb.Summary tmdb, TvItem resume) {
        boolean progressChanged = updateProgress(st, item == null ? null : resume);
        int metadataSize = meta == null ? 0 : meta.length();
        int episodeCount = episodes == null ? 0 : episodes.size();
        String portalLogo = meta != null && Tmdb.supports(item) ? meta.optString("logo", "") : "";
        String portalPlot = meta == null ? "" : meta.optString("plot", "");
        String portalDirector = meta == null ? "" : meta.optString("director", "");
        boolean castChanged = updatePortalCast(st, meta);
        boolean logoChanged = st.item != item || st.summary != tmdb || !portalLogo.equals(st.portalLogo);
        if (!logoChanged && !castChanged && portalPlot.equals(st.portalPlot) && portalDirector.equals(st.portalDirector)
                && st.metadata == meta && st.episodes == episodes
                && st.metadataSize == metadataSize && st.episodeCount == episodeCount) return progressChanged;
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

    static void drawHeroScrim(Cinema v, int height) {
        if (v == null || v.g == null || height <= 0) return;
        float h = height;

        SCRIM_MATRIX.setScale(HERO_LEFT_SCRIM_WIDTH, 1f);
        SCRIM_MATRIX.postTranslate(BACKDROP_START_X, 0f);
        HERO_LEFT_GRADIENT.setLocalMatrix(SCRIM_MATRIX);
        SCRIM_PAINT.setShader(HERO_LEFT_GRADIENT);
        v.g.drawRect(BACKDROP_START_X, 0f, BACKDROP_START_X + HERO_LEFT_SCRIM_WIDTH, h, SCRIM_PAINT);

        float bottomTop = h * HERO_BOTTOM_START_FRAC;
        float bottomSpan = h - bottomTop;
        if (bottomSpan > 0f) {
            SCRIM_MATRIX.setScale(1f, bottomSpan);
            SCRIM_MATRIX.postTranslate(0f, bottomTop);
            HERO_BOTTOM_GRADIENT.setLocalMatrix(SCRIM_MATRIX);
            SCRIM_PAINT.setShader(HERO_BOTTOM_GRADIENT);
            v.g.drawRect(0f, bottomTop, HERO_WIDTH, h, SCRIM_PAINT);
        }

        float topH = Math.min(HERO_TOP_SCRIM_HEIGHT, h);
        SCRIM_MATRIX.setScale(1f, topH);
        HERO_TOP_GRADIENT.setLocalMatrix(SCRIM_MATRIX);
        SCRIM_PAINT.setShader(HERO_TOP_GRADIENT);
        v.g.drawRect(BACKDROP_START_X, 0f, HERO_WIDTH, topH, SCRIM_PAINT);

        SCRIM_PAINT.setShader(null);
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

    static void drawProgress(Cinema v, TvItem resume) {
        if (v == null || resume == null) return;
        boolean completed = resume.getCompleted();
        if (!completed && (resume.getDuration() <= 0.0 || resume.getPosition() <= 0.0)) return;
        v.bar(resume, PROGRESS_BAR_X, PROGRESS_BAR_Y, PROGRESS_BAR_W);
        Panels panels = Panels.states.get(v);
        State st = panels == null ? null : panels.detailMeta;
        if (st == null || st.progressText.isEmpty()) return;
        String rKey = resume.getKey();
        if (rKey != null && !rKey.isEmpty() && !rKey.equals(st.resumeKey)) return;
        v.text(st.progressText, PROGRESS_TEXT_X, PROGRESS_TEXT_Y, PROGRESS_TEXT_SIZE,
            st.progressCompleted ? RATING_HIGH : WHITE, PROGRESS_TEXT_MAX_W, true);
    }

    private static Tmdb.EpisodeInfo cachedEpisodeInfo(Cinema v, TvItem ep) {
        if (v == null || ep == null) return null;
        Panels panels = Panels.states.get(v);
        if (panels == null) return null;
        Tmdb.Summary summary = panels.detailMeta.summary;
        if (summary == null || summary.tmdbId <= 0) return null;
        return Tmdb.cachedEpisode(summary.tmdbId, ep.getSeason(), ep.getNumber());
    }

    static String episodePoster(Cinema v, TvItem ep, TvItem series) {
        Tmdb.EpisodeInfo tmdb = cachedEpisodeInfo(v, ep);
        if (tmdb != null && !tmdb.stillUrl.isEmpty()) return tmdb.stillUrl;
        if (ep != null) {
            String p = ep.getPoster();
            if (p != null && !p.isEmpty()) return p;
        }
        if (series != null) {
            String sp = series.getPoster();
            if (sp != null) return sp;
        }
        return "";
    }

    static String episodeTitle(Cinema v, TvItem ep) {
        Tmdb.EpisodeInfo tmdb = cachedEpisodeInfo(v, ep);
        if (tmdb != null && !tmdb.name.isEmpty()) return tmdb.name;
        if (ep != null) {
            String name = ep.getName();
            if (name != null) return name;
        }
        return "";
    }

    static void drawEpisodePanel(Cinema v) {
        if (v == null) return;
        v.box(EP_PANEL_X - 1f, EP_PANEL_Y - 1f, EP_PANEL_W + 2f, EP_PANEL_H + 2f, EP_PANEL_BORDER, 11f);
        v.box(EP_PANEL_X, EP_PANEL_Y, EP_PANEL_W, EP_PANEL_H, EP_PANEL_BG, 10f);
        v.box(EP_PANEL_X, EP_PANEL_Y + 10f, 4f, EP_PANEL_H - 20f, RED, 2f);

        Panels panels = Panels.states.get(v);
        State st = panels == null ? null : panels.detailMeta;
        if (st == null || st.epBadgeText.isEmpty()) {
            String msg = v.c != null && v.c.getDetailLoading() ? "Cargando episodios…" : "Sin episodios disponibles";
            v.text(msg, EP_INNER_X, 218f, EP_TITLE_SIZE, DIM, EP_TITLE_WIDTH, false);
            v.text(EP_LEGEND, 52f, EP_LEGEND_Y, 15f, DIM, 1020f, false);
            return;
        }

        // Fila superior: insignia T·E, calificación opcional, metadatos y estado de progreso
        v.box(EP_INNER_X - 1f, 161f, st.epBadgeWidth + 2f, 22f, RATING_BORDER, 7f);
        v.box(EP_INNER_X, 162f, st.epBadgeWidth, 20f, RATING_BG, 6f);
        v.box(EP_INNER_X, 165f, 3f, 14f, RED, 1.5f);
        v.text(st.epBadgeText, EP_INNER_X + 10f, 177f, EP_BADGE_SIZE, WHITE, Float.POSITIVE_INFINITY, true);

        float metaX = EP_INNER_X + st.epBadgeWidth + 10f;
        if (st.epHasRating) {
            v.box(metaX - 1f, 161f, st.epRatingWidth + 2f, 22f, RATING_BORDER, 7f);
            v.box(metaX, 162f, st.epRatingWidth, 20f, RATING_BG, 6f);
            v.box(metaX, 165f, 3f, 14f, st.epRatingColor, 1.5f);
            v.text(st.epRatingText, metaX + 9f, 177f, 14f, st.epRatingColor, Float.POSITIVE_INFINITY, true);
            metaX += st.epRatingWidth + 10f;
        }

        float progX = Math.max(880f, EP_INNER_RIGHT - st.epProgressWidth);
        if (!st.epProgressText.isEmpty()) {
            int progCol = st.epProgressCompleted ? RATING_HIGH : (st.epHasProgress ? WHITE : DIM);
            v.text(st.epProgressText, progX, 177f, 15f, progCol, EP_INNER_RIGHT - progX, st.epHasProgress);
        }

        float metaMaxW = (st.epProgressText.isEmpty() ? EP_INNER_RIGHT : progX - 18f) - metaX;
        if (!st.epMetaText.isEmpty() && metaMaxW > 40f) {
            v.text(st.epMetaText, metaX, 177f, 15f, DIM, metaMaxW, false);
        }

        // Cuerpo central: título limpio + sinopsis de TMDB en hasta 2 líneas (o 2 líneas de título sin sinopsis)
        if (!st.epTitleLines[0].isEmpty()) {
            v.text(st.epTitleLines[0], EP_INNER_X, 203f, EP_TITLE_SIZE, WHITE, Float.POSITIVE_INFINITY, true);
        }
        if (!st.epOverviewLines[0].isEmpty()) {
            v.text(st.epOverviewLines[0], EP_INNER_X, 223f, EP_OVERVIEW_SIZE, DIM, Float.POSITIVE_INFINITY, false);
            if (!st.epOverviewLines[1].isEmpty()) {
                v.text(st.epOverviewLines[1], EP_INNER_X, 242f, EP_OVERVIEW_SIZE, DIM, Float.POSITIVE_INFINITY, false);
            }
        } else if (!st.epTitleLines[1].isEmpty()) {
            v.text(st.epTitleLines[1], EP_INNER_X, 227f, EP_TITLE_SIZE, WHITE, Float.POSITIVE_INFINITY, true);
        }

        // Franja inferior: barra de progreso dedicada + contexto de episodio/temporada
        if (st.epHasProgress) {
            v.box(EP_INNER_X, 257f, EP_BAR_W, 5f, EP_TRACK_BG, 3f);
            float fillW = Math.max(4f, Math.min(EP_BAR_W, EP_BAR_W * st.epProgressRatio));
            v.box(EP_INNER_X, 257f, fillW, 5f, st.epProgressCompleted ? RATING_HIGH : RED, 3f);
            if (!st.epSubText.isEmpty()) {
                v.text(st.epSubText, EP_INNER_X + EP_BAR_W + 14f, 263f, 14f, DIM,
                    EP_INNER_RIGHT - (EP_INNER_X + EP_BAR_W + 14f), false);
            }
        } else if (!st.epSubText.isEmpty()) {
            v.text(st.epSubText, EP_INNER_X, 263f, 14f, DIM, EP_TITLE_WIDTH, false);
        }

        // Pie de pantalla: leyenda D-pad y contador
        v.text(EP_LEGEND, 52f, EP_LEGEND_Y, 15f, DIM, 1020f, false);
        if (!st.epCounterText.isEmpty()) {
            v.text(st.epCounterText, 1220f - st.epCounterWidth, EP_LEGEND_Y, 16f, DIM, Float.POSITIVE_INFINITY, true);
        }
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
        wrapLines(paint, remaining, lines, PLOT_WIDTH);
    }

    private static void wrapLines(Paint paint, String remaining, String[] lines, float maxWidth) {
        Arrays.fill(lines, "");
        for (int i = 0; i < lines.length && !remaining.isEmpty(); i++) {
            if (paint.measureText(remaining) <= maxWidth) {
                lines[i] = remaining;
                break;
            }
            boolean last = i == lines.length - 1;
            float width = last ? maxWidth - paint.measureText("…") : maxWidth;
            int end = paint.breakText(remaining, true, width, null);
            if (end > 0 && Character.isHighSurrogate(remaining.charAt(end - 1))) end--;
            if (end == 0) break;
            int space = remaining.lastIndexOf(' ', end);
            if (space > 0) end = space;
            String line = remaining.substring(0, end);
            if (last) {
                lines[i] = fitText(paint, line + "…", maxWidth);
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

    static TvItem findResume(TvItem detail, List<TvItem> history) {
        if (detail == null || history == null || history.isEmpty()) return null;
        String detailKey = safe(detail.getKey());
        String detailId = safe(detail.getId());
        for (int i = 0; i < history.size(); i++) {
            TvItem entry = history.get(i);
            if (entry == null) continue;
            if (!detailKey.isEmpty() && detailKey.equals(entry.getKey())) return entry;
            if (!detailId.isEmpty() && detailId.equals(entry.getSeriesId())) return entry;
        }
        return null;
    }

    static TvItem findEpisodeHistory(TvItem ep, List<TvItem> history) {
        if (ep == null || history == null || history.isEmpty()) return null;
        String key = safe(ep.getKey());
        if (key.isEmpty()) return null;
        for (int i = 0; i < history.size(); i++) {
            TvItem entry = history.get(i);
            if (entry != null && key.equals(entry.getKey())) return entry;
        }
        return null;
    }

    static void syncEpisode(Cinema v) {
        if (v == null) return;
        Panels panels = Panels.states.get(v);
        if (panels != null) syncEpisode(panels.detailMeta, v);
    }

    static boolean syncEpisode(State st, Cinema v) {
        TvItem det = v == null || v.c == null ? null : v.c.getDetail();
        if (st == null || det == null || !v.ep) {
            return st != null && resolveEpisode(st, null, -1, 0, false, null, null);
        }
        List<TvItem> eps = v.list();
        int total = eps == null ? 0 : eps.size();
        int idx = total > 0 ? Math.max(0, Math.min(v.x, total - 1)) : -1;
        TvItem focused = idx >= 0 ? eps.get(idx) : null;
        Tmdb.EpisodeInfo tmdbEp = null;
        if (focused != null) {
            Tmdb.Summary summary = st.summary;
            if (summary == null) summary = Tmdb.cachedSummary(Tmdb.cacheKey(det));
            int tmdbId = summary == null ? 0 : summary.tmdbId;
            if (tmdbId > 0 && focused.getSeason() >= 0) {
                tmdbEp = Tmdb.cachedEpisode(tmdbId, focused.getSeason(), focused.getNumber());
                Tmdb.prefetchSeason(v, tmdbId, focused.getSeason());
            }
        }
        return resolveEpisode(st, focused, idx, total, v.seasonFocus, v.c.history(), tmdbEp);
    }

    static boolean resolveEpisode(State st, TvItem ep, int index, int total, boolean seasonFocus, List<TvItem> history) {
        return resolveEpisode(st, ep, index, total, seasonFocus, history, null);
    }

    static boolean resolveEpisode(State st, TvItem ep, int index, int total, boolean seasonFocus,
            List<TvItem> history, Tmdb.EpisodeInfo tmdbEp) {
        if (st == null) return false;
        if (ep == null) {
            boolean changed = !st.epKey.isEmpty() || !st.epRawName.isEmpty() || st.epIndex != -1
                || st.epTotal != 0 || st.epSeasonFocus != seasonFocus || st.epTmdb != null
                || !st.epBadgeText.isEmpty() || !st.epProgressText.isEmpty() || !st.epCounterText.isEmpty();
            if (!changed) return false;
            st.epKey = "";
            st.epRawName = "";
            st.epSeason = -1;
            st.epNumber = -1;
            st.epPosSec = -1;
            st.epDurSec = -1;
            st.epCompleted = false;
            st.epIndex = -1;
            st.epTotal = 0;
            st.epSeasonFocus = seasonFocus;
            st.epTmdb = null;
            st.epBadgeText = "";
            st.epBadgeWidth = 0f;
            st.epHasRating = false;
            st.epRatingText = "";
            st.epRatingColor = RATING_LOW;
            st.epRatingWidth = 0f;
            st.epMetaText = "";
            st.epSubText = "";
            Arrays.fill(st.epTitleLines, "");
            Arrays.fill(st.epOverviewLines, "");
            st.epProgressText = "";
            st.epProgressWidth = 0f;
            st.epProgressRatio = 0f;
            st.epHasProgress = false;
            st.epProgressCompleted = false;
            st.epCounterText = "";
            st.epCounterWidth = 0f;
            return true;
        }
        TvItem hist = findEpisodeHistory(ep, history);
        boolean completed = ep.getCompleted() || (hist != null && hist.getCompleted());
        double epDur = finiteNonNegative(ep.getDuration());
        double histDur = hist == null ? 0.0 : finiteNonNegative(hist.getDuration());
        double epPos = finiteNonNegative(ep.getPosition());
        double histPos = hist == null ? 0.0 : finiteNonNegative(hist.getPosition());
        double pos = Math.max(epPos, histPos);
        double dur = (hist != null && histPos >= epPos && histDur > 0.0) ? histDur : (epDur > 0.0 ? epDur : histDur);
        int posSec = (int) Math.floor(pos);
        int durSec = (int) Math.floor(dur);
        int season = ep.getSeason();
        int number = ep.getNumber();
        int safeTotal = Math.max(0, total);
        int safeIndex = safeTotal > 0 ? Math.max(0, Math.min(index, safeTotal - 1)) : -1;
        String key = safe(ep.getKey());
        String rawName = oneLine(ep.getName());
        if (key.equals(st.epKey) && rawName.equals(st.epRawName) && season == st.epSeason && number == st.epNumber
                && posSec == st.epPosSec && durSec == st.epDurSec && completed == st.epCompleted
                && safeIndex == st.epIndex && safeTotal == st.epTotal && seasonFocus == st.epSeasonFocus
                && st.epTmdb == tmdbEp) {
            return false;
        }
        st.epKey = key;
        st.epRawName = rawName;
        st.epSeason = season;
        st.epNumber = number;
        st.epPosSec = posSec;
        st.epDurSec = durSec;
        st.epCompleted = completed;
        st.epIndex = safeIndex;
        st.epTotal = safeTotal;
        st.epSeasonFocus = seasonFocus;
        st.epTmdb = tmdbEp;

        Paint measure = st.measure;
        if (season > 0 && number > 0) {
            st.epBadgeText = "T" + season + " · E" + number;
        } else if (number > 0) {
            st.epBadgeText = "E" + number;
        } else if (season > 0) {
            st.epBadgeText = "T" + season;
        } else {
            st.epBadgeText = "Episodio";
        }
        measure.setTypeface(Cinema.bold);
        measure.setTextSize(EP_BADGE_SIZE);
        st.epBadgeWidth = Math.max(66f, measure.measureText(st.epBadgeText) + 22f);

        if (tmdbEp != null && tmdbEp.rating >= 0.05) {
            st.epHasRating = true;
            st.epRatingText = String.format(Locale.US, "★ %.1f", tmdbEp.rating);
            st.epRatingColor = ratingColorFor(tmdbEp.rating);
            measure.setTypeface(Cinema.bold);
            measure.setTextSize(14f);
            st.epRatingWidth = Math.max(58f, measure.measureText(st.epRatingText) + 18f);
        } else {
            st.epHasRating = false;
            st.epRatingText = "";
            st.epRatingColor = RATING_LOW;
            st.epRatingWidth = 0f;
        }

        StringBuilder metaSb = new StringBuilder();
        if (season > 0 && number > 0) {
            appendDot(metaSb, "Temporada " + season + " · Episodio " + number);
        } else if (number > 0) {
            appendDot(metaSb, "Episodio " + number);
        }
        int durMin = dur > 0.0 ? Math.max(1, (int) Math.round(dur / 60.0)) : (tmdbEp != null ? tmdbEp.runtime : 0);
        if (durMin > 0) appendDot(metaSb, formatDurationMinutes(durMin));
        String quality = oneLine(ep.getQuality());
        if (!quality.isEmpty()) appendDot(metaSb, quality);
        st.epMetaText = metaSb.toString();

        String tmdbTitle = tmdbEp == null ? "" : oneLine(tmdbEp.name);
        String title = !tmdbTitle.isEmpty() ? tmdbTitle : (rawName.isEmpty() ? (number > 0 ? "Episodio " + number : "Episodio") : rawName);
        String overview = tmdbEp == null ? "" : oneLine(tmdbEp.overview);
        measure.setTypeface(Cinema.bold);
        measure.setTextSize(EP_TITLE_SIZE);
        if (!overview.isEmpty()) {
            st.epTitleLines[0] = fitText(measure, title, EP_TITLE_WIDTH);
            st.epTitleLines[1] = "";
            measure.setTypeface(Typeface.DEFAULT);
            measure.setTextSize(EP_OVERVIEW_SIZE);
            wrapLines(measure, overview, st.epOverviewLines, EP_TITLE_WIDTH);
        } else {
            wrapLines(measure, title, st.epTitleLines, EP_TITLE_WIDTH);
            Arrays.fill(st.epOverviewLines, "");
        }

        if (completed || (dur > 0.0 && pos >= dur)) {
            st.epHasProgress = true;
            st.epProgressCompleted = true;
            st.epProgressRatio = 1f;
            st.epProgressText = "Completado · 100 %";
        } else if (dur > 0.0 && pos > 0.0) {
            double ratio = Math.min(1.0, Math.max(0.0, pos / dur));
            int pct = Math.max(1, Math.min(99, (int) Math.round(ratio * 100.0)));
            st.epHasProgress = true;
            st.epProgressCompleted = false;
            st.epProgressRatio = (float) ratio;
            st.epProgressText = "Visto " + pct + " % · " + formatRemainingText(dur - pos);
        } else {
            st.epHasProgress = false;
            st.epProgressCompleted = false;
            st.epProgressRatio = 0f;
            st.epProgressText = "Sin reproducir";
        }
        measure.setTypeface(st.epHasProgress ? Cinema.bold : Typeface.DEFAULT);
        measure.setTextSize(15f);
        st.epProgressWidth = Math.min(320f, measure.measureText(st.epProgressText));

        if (safeTotal > 0 && safeIndex >= 0) {
            StringBuilder subSb = new StringBuilder();
            subSb.append("Episodio ").append(safeIndex + 1).append(" de ").append(safeTotal);
            if (season > 0) subSb.append(" · Temporada ").append(season);
            if (seasonFocus) subSb.append(" · Seleccionando temporada");
            st.epSubText = subSb.toString();
            st.epCounterText = (safeIndex + 1) + " / " + safeTotal;
            measure.setTypeface(Cinema.bold);
            measure.setTextSize(16f);
            st.epCounterWidth = measure.measureText(st.epCounterText);
        } else {
            st.epSubText = "";
            st.epCounterText = "";
            st.epCounterWidth = 0f;
        }
        return true;
    }

    private static String formatDurationMinutes(int mins) {
        if (mins <= 0) return "";
        if (mins < 60) return mins + " min";
        int hours = mins / 60;
        int rem = mins % 60;
        if (rem == 0) return hours + " h";
        return hours + " h " + rem + " min";
    }

    private static String formatRemainingText(double remSec) {
        int remMin = Math.max(1, (int) Math.ceil(remSec / 60.0));
        if (remMin == 1) return "Resta 1 min";
        if (remMin < 60) return "Restan " + remMin + " min";
        int hours = remMin / 60;
        int mins = remMin % 60;
        if (mins == 0) return "Restan " + hours + " h";
        return "Restan " + hours + " h " + mins + " min";
    }

    static String formatRemaining(TvItem resume) {
        if (resume == null) return "";
        boolean completed = resume.getCompleted();
        double dur = finiteNonNegative(resume.getDuration());
        double pos = finiteNonNegative(resume.getPosition());
        if (!completed && (dur <= 0.0 || pos <= 0.0)) return "";
        String prefix = resume.getSeason() > 0 && resume.getNumber() > 0
            ? "T" + resume.getSeason() + " · E" + resume.getNumber() + " · "
            : "";
        double remSec = completed ? 0.0 : dur - pos;
        if (completed || remSec <= 0.0) return prefix + "Visto";
        return prefix + formatRemainingText(remSec);
    }

    private static boolean updateProgress(State st, TvItem resume) {
        String key = resume == null ? "" : safe(resume.getKey());
        double dur = resume == null ? 0.0 : finiteNonNegative(resume.getDuration());
        double pos = resume == null ? 0.0 : finiteNonNegative(resume.getPosition());
        int posSec = resume == null ? -1 : (int) Math.floor(pos);
        int durSec = resume == null ? -1 : (int) Math.floor(dur);
        boolean completed = resume != null && resume.getCompleted();
        int season = resume == null ? 0 : resume.getSeason();
        int episode = resume == null ? 0 : resume.getNumber();
        if (key.equals(st.resumeKey) && posSec == st.resumePosSec && durSec == st.resumeDurSec
                && completed == st.resumeCompleted && season == st.resumeSeason && episode == st.resumeEpisode) {
            return false;
        }
        st.resumeKey = key;
        st.resumePosSec = posSec;
        st.resumeDurSec = durSec;
        st.resumeCompleted = completed;
        st.resumeSeason = season;
        st.resumeEpisode = episode;
        st.progressText = formatRemaining(resume);
        st.progressCompleted = resume != null && (completed || (dur > 0.0 && pos >= dur));
        return true;
    }

    private static double finiteNonNegative(double value) {
        if (Double.isNaN(value) || Double.isInfinite(value) || value < 0.0) return 0.0;
        return value;
    }

    private static String safe(String s) {
        return s == null || "null".equals(s) ? "" : s.trim();
    }
}
