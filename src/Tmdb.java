package com.xupertv.plus.tv;

import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.RectF;
import android.text.InputType;
import android.view.View;
import android.widget.EditText;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.URL;
import java.net.URLEncoder;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.ThreadFactory;
import org.json.JSONArray;
import org.json.JSONObject;

final class Tmdb {
    static final String INFO = "Información TMDB";
    static final String CREDIT = "This product uses the TMDB API but is not endorsed or certified by TMDB.";
    private static final String PREFS = "ff_tmdb";
    private static final String CREDENTIAL = "read_access";
    private static final String BUNDLED_CREDENTIAL_ASSET = "tmdb-read-access.token";
    private static final String PROFILE_CREDENTIAL_PREFIX = "read_access.profile.";
    private static final String LANGUAGE = "es-MX";
    private static final int MAX_RESPONSE = 512 * 1024;
    private static final long CACHE_AGE = 24L * 60 * 60 * 1000;
    private static final long MISS_AGE = 10L * 60 * 1000;
    private static final String[] NO_NAMES = new String[0];
    private static final EpisodeInfo[] NO_EPISODES = new EpisodeInfo[0];
    private static final String STILL_BASE = "https://image.tmdb.org/t/p/w300";
    private static final int MAX_SEASON_CACHE = 24;
    private static final int DIRECT_EPISODE_LIMIT = 256;
    private static final ExecutorService WORKER = Executors.newSingleThreadExecutor(new ThreadFactory() {
        @Override public Thread newThread(Runnable task) {
            Thread thread = new Thread(task, "FF-TMDB");
            thread.setDaemon(true);
            return thread;
        }
    });
    private static final Map<String, CachedInfo> CACHE = new LinkedHashMap<String, CachedInfo>(16, 0.75f, true) {
        @Override protected boolean removeEldestEntry(Map.Entry<String, CachedInfo> eldest) {
            return size() > 24;
        }
    };
    private static final Map<String, Long> MISS_CACHE = new LinkedHashMap<String, Long>(16, 0.75f, true) {
        @Override protected boolean removeEldestEntry(Map.Entry<String, Long> eldest) {
            return size() > 48;
        }
    };
    private static final Map<String, Object> IN_FLIGHT = new LinkedHashMap<>();
    private static final ArrayList<CachedSeason> SEASON_CACHE = new ArrayList<>(MAX_SEASON_CACHE);
    private static final Map<String, Long> SEASON_MISS = new LinkedHashMap<String, Long>(16, 0.75f, true) {
        @Override protected boolean removeEldestEntry(Map.Entry<String, Long> eldest) {
            return size() > 48;
        }
    };
    private static final Map<String, Object> SEASON_IN_FLIGHT = new LinkedHashMap<>();
    private static final RectF LOGO_BOUNDS = new RectF();
    private static volatile Bitmap logo;
    private static volatile String bundledCredential;
    private static boolean logoLoaded;

    private Tmdb() {}

    static final class Summary {
        final double rating;
        final int voteCount;
        final int year;
        final int runtime;
        final int seasons;
        final int episodes;
        final String[] genres;
        final String tagline;
        final String logoUrl;
        final String overview;
        final String director;
        final String[] cast;
        final String originalTitle;
        final String releaseDate;
        final int tmdbId;

        Summary(double rating, int voteCount, int year, int runtime, int seasons, int episodes, String[] genres, String tagline) {
            this(rating, voteCount, year, runtime, seasons, episodes, genres, tagline, "");
        }

        Summary(double rating, int voteCount, int year, int runtime, int seasons, int episodes, String[] genres,
                String tagline, String logoUrl) {
            this(rating, voteCount, year, runtime, seasons, episodes, genres, tagline, logoUrl,
                "", "", NO_NAMES, "", "", 0);
        }

        Summary(double rating, int voteCount, int year, int runtime, int seasons, int episodes, String[] genres,
                String tagline, String logoUrl, String overview, String director, String[] cast,
                String originalTitle, String releaseDate) {
            this(rating, voteCount, year, runtime, seasons, episodes, genres, tagline, logoUrl,
                overview, director, cast, originalTitle, releaseDate, 0);
        }

        Summary(double rating, int voteCount, int year, int runtime, int seasons, int episodes, String[] genres,
                String tagline, String logoUrl, String overview, String director, String[] cast,
                String originalTitle, String releaseDate, int tmdbId) {
            this.rating = rating;
            this.voteCount = voteCount;
            this.year = year;
            this.runtime = runtime;
            this.seasons = seasons;
            this.episodes = episodes;
            this.genres = genres == null ? NO_NAMES : genres;
            this.tagline = tagline == null ? "" : tagline;
            this.logoUrl = logoUrl == null ? "" : logoUrl;
            this.overview = overview == null ? "" : overview;
            this.director = director == null ? "" : director;
            this.cast = cast == null ? NO_NAMES : cast;
            this.originalTitle = originalTitle == null ? "" : originalTitle;
            this.releaseDate = releaseDate == null ? "" : releaseDate;
            this.tmdbId = Math.max(0, tmdbId);
        }
    }

    static final class EpisodeInfo {
        final int episodeNumber;
        final String name;
        final String overview;
        final int runtime;
        final double rating;
        final String stillUrl;
        final String airDate;

        EpisodeInfo(int episodeNumber, String name, String overview, int runtime, double rating,
                String stillUrl, String airDate) {
            this.episodeNumber = episodeNumber;
            this.name = name == null ? "" : name;
            this.overview = overview == null ? "" : overview;
            this.runtime = Math.max(0, runtime);
            this.rating = Double.isFinite(rating) && rating >= 0.05 && rating <= 10.0 ? rating : 0.0;
            this.stillUrl = stillUrl == null ? "" : stillUrl;
            this.airDate = airDate == null ? "" : airDate;
        }
    }

    private static final class CachedSeason {
        final int tmdbId;
        final int season;
        final EpisodeInfo[] byNumber;
        final EpisodeInfo[] overflow;
        final long added = System.currentTimeMillis();

        CachedSeason(int tmdbId, int season, Map<Integer, EpisodeInfo> episodes) {
            this.tmdbId = tmdbId;
            this.season = season;
            int maxDirect = -1;
            int overflowCount = 0;
            if (episodes != null) {
                for (EpisodeInfo info : episodes.values()) {
                    if (info == null || info.episodeNumber < 0) continue;
                    if (info.episodeNumber < DIRECT_EPISODE_LIMIT) {
                        if (info.episodeNumber > maxDirect) maxDirect = info.episodeNumber;
                    } else {
                        overflowCount++;
                    }
                }
            }
            this.byNumber = maxDirect >= 0 ? new EpisodeInfo[maxDirect + 1] : NO_EPISODES;
            this.overflow = overflowCount > 0 ? new EpisodeInfo[overflowCount] : NO_EPISODES;
            if (episodes != null) {
                int oi = 0;
                for (EpisodeInfo info : episodes.values()) {
                    if (info == null || info.episodeNumber < 0) continue;
                    if (info.episodeNumber < DIRECT_EPISODE_LIMIT) {
                        this.byNumber[info.episodeNumber] = info;
                    } else if (oi < this.overflow.length) {
                        this.overflow[oi++] = info;
                    }
                }
            }
        }

        EpisodeInfo get(int episodeNumber) {
            if (episodeNumber < 0) return null;
            if (episodeNumber < byNumber.length) return byNumber[episodeNumber];
            for (int i = 0; i < overflow.length; i++) {
                if (overflow[i].episodeNumber == episodeNumber) return overflow[i];
            }
            return null;
        }
    }

    private static final class CachedInfo {
        final String text;
        final Summary summary;
        final long added = System.currentTimeMillis();

        CachedInfo(String text, Summary summary) {
            this.text = text;
            this.summary = summary;
        }
    }

    private static final class Lookup {
        final String message;
        final Summary summary;
        final boolean found;

        Lookup(String message, Summary summary, boolean found) {
            this.message = message;
            this.summary = summary;
            this.found = found;
        }
    }

    static boolean supports(TvItem item) {
        return item != null && ("movie".equals(item.getKind()) || "series".equals(item.getKind()));
    }

    static String credential(SharedPreferences prefs) {
        synchronized (CACHE) {
            String selected = normalizeCredential(prefs.getString(CREDENTIAL, ""));
            boolean migrate = false;
            for (Map.Entry<String, ?> entry : prefs.getAll().entrySet()) {
                if (!entry.getKey().startsWith(PROFILE_CREDENTIAL_PREFIX)) continue;
                migrate = true;
                String previous = storedCredential(entry.getValue());
                if (previous.isEmpty()) continue;
                // Keep distinct credentials until the user selects which one to share.
                if (!selected.isEmpty() && !selected.equals(previous)) return null;
                selected = previous;
            }
            if (migrate) updateCredential(prefs, selected);
            return selected;
        }
    }

    static String effectiveCredential(SharedPreferences prefs, String bundled) {
        String override = credential(prefs);
        return override == null || override.isEmpty() ? bundled : override;
    }

    private static String bundledCredential(Context context) {
        String value = bundledCredential;
        if (value == null) {
            synchronized (Tmdb.class) {
                if (bundledCredential == null) {
                    try (InputStream input = context.getAssets().open(BUNDLED_CREDENTIAL_ASSET);
                         ByteArrayOutputStream output = new ByteArrayOutputStream()) {
                        byte[] bytes = new byte[512];
                        int count;
                        while ((count = input.read(bytes)) != -1) {
                            if (output.size() + count > 2048) throw new IOException();
                            output.write(bytes, 0, count);
                        }
                        bundledCredential = normalizeCredential(output.toString("US-ASCII"));
                    } catch (IOException ignored) {
                        bundledCredential = "";
                    }
                }
                value = bundledCredential;
            }
        }
        return value;
    }

    static void updateCredential(SharedPreferences prefs, String value) {
        synchronized (CACHE) {
            SharedPreferences.Editor editor = prefs.edit();
            if (value.isEmpty()) editor.remove(CREDENTIAL);
            else editor.putString(CREDENTIAL, value);
            for (String key : prefs.getAll().keySet()) {
                if (key.startsWith(PROFILE_CREDENTIAL_PREFIX)) editor.remove(key);
            }
            editor.apply();
            CACHE.clear();
            MISS_CACHE.clear();
            IN_FLIGHT.clear();
            SEASON_CACHE.clear();
            SEASON_MISS.clear();
            SEASON_IN_FLIGHT.clear();
        }
    }

    static String cacheKey(TvItem item) {
        if (!supports(item)) return "";
        String title = clean(item.getName());
        String original = clean(item.getOriginalName());
        int year = item.getYear();
        boolean series = "series".equals(item.getKind());
        return (series ? "tv:" : "movie:") + year + ":" + normalize(title) + ":" + normalize(original);
    }

    static Summary cachedSummary(String key) {
        if (key.isEmpty()) return null;
        synchronized (CACHE) {
            CachedInfo saved = CACHE.get(key);
            if (saved != null && System.currentTimeMillis() - saved.added < CACHE_AGE) {
                return saved.summary;
            }
        }
        return null;
    }

    static boolean isInFlight(TvItem item) {
        String key = cacheKey(item);
        if (key.isEmpty()) return false;
        synchronized (CACHE) {
            return IN_FLIGHT.containsKey(key);
        }
    }

    static void putCachedForTest(TvItem item, String text, Summary summary) {
        String key = cacheKey(item);
        if (key.isEmpty()) return;
        synchronized (CACHE) {
            if (summary == null && text == null) CACHE.remove(key);
            else CACHE.put(key, new CachedInfo(text == null ? "" : text, summary));
            MISS_CACHE.remove(key);
        }
    }

    static EpisodeInfo cachedEpisode(int tmdbId, int season, int episodeNumber) {
        if (tmdbId <= 0 || season < 0 || episodeNumber <= 0) return null;
        long now = System.currentTimeMillis();
        synchronized (CACHE) {
            for (int i = SEASON_CACHE.size() - 1; i >= 0; i--) {
                CachedSeason entry = SEASON_CACHE.get(i);
                if (entry.tmdbId == tmdbId && entry.season == season) {
                    return now - entry.added < CACHE_AGE ? entry.get(episodeNumber) : null;
                }
            }
        }
        return null;
    }

    private static boolean hasValidSeasonLocked(int tmdbId, int season, long now) {
        for (int i = SEASON_CACHE.size() - 1; i >= 0; i--) {
            CachedSeason entry = SEASON_CACHE.get(i);
            if (entry.tmdbId == tmdbId && entry.season == season) {
                return now - entry.added < CACHE_AGE;
            }
        }
        return false;
    }

    private static void storeSeasonLocked(int tmdbId, int season, Map<Integer, EpisodeInfo> episodes) {
        for (int i = SEASON_CACHE.size() - 1; i >= 0; i--) {
            CachedSeason entry = SEASON_CACHE.get(i);
            if (entry.tmdbId == tmdbId && entry.season == season) {
                SEASON_CACHE.remove(i);
                break;
            }
        }
        if (episodes != null) {
            if (SEASON_CACHE.size() >= MAX_SEASON_CACHE) SEASON_CACHE.remove(0);
            SEASON_CACHE.add(new CachedSeason(tmdbId, season, episodes));
        }
    }

    static void putSeasonForTest(int tmdbId, int season, Map<Integer, EpisodeInfo> episodes) {
        if (tmdbId <= 0 || season < 0) return;
        String key = tmdbId + ":" + season;
        synchronized (CACHE) {
            storeSeasonLocked(tmdbId, season, episodes);
            SEASON_MISS.remove(key);
        }
    }

    static void prefetchSeason(final Cinema view, final int tmdbId, final int season) {
        if (view == null || tmdbId <= 0 || season < 0) return;
        Context context = view.getContext();
        if (context == null) return;
        final SharedPreferences prefs = context.getSharedPreferences(PREFS, 0);
        final String bundled = bundledCredential(context);
        final String token = effectiveCredential(prefs, bundled);
        if (token.isEmpty()) return;

        long now = System.currentTimeMillis();
        final String key = tmdbId + ":" + season;
        final Object request;
        synchronized (CACHE) {
            if (hasValidSeasonLocked(tmdbId, season, now)) return;
            Long missedAt = SEASON_MISS.get(key);
            if (missedAt != null && now - missedAt.longValue() < MISS_AGE) return;
            if (SEASON_IN_FLIGHT.containsKey(key)) return;
            request = new Object();
            SEASON_IN_FLIGHT.put(key, request);
        }
        WORKER.execute(new Runnable() {
            @Override public void run() {
                Map<Integer, EpisodeInfo> episodes = null;
                try {
                    episodes = loadSeasonEpisodes(token, bundled, tmdbId, season);
                } finally {
                    boolean updated = false;
                    synchronized (CACHE) {
                        if (SEASON_IN_FLIGHT.remove(key, request) && token.equals(effectiveCredential(prefs, bundled))) {
                            if (episodes != null) {
                                storeSeasonLocked(tmdbId, season, episodes);
                                SEASON_MISS.remove(key);
                                updated = true;
                            } else {
                                SEASON_MISS.put(key, Long.valueOf(System.currentTimeMillis()));
                            }
                        }
                    }
                    if (updated) {
                        ((View) view).post(new Runnable() {
                            @Override public void run() {
                                DetailMeta.syncEpisode(view);
                                view.invalidate();
                            }
                        });
                    }
                }
            }
        });
    }

    private static Map<Integer, EpisodeInfo> loadSeasonEpisodes(String token, String bundled, int tmdbId, int season) {
        try {
            JSONObject payload = get(token, "tv/" + tmdbId + "/season/" + season + "?language=" + LANGUAGE);
            return extractSeasonEpisodes(payload);
        } catch (ApiError error) {
            if (error.status == 401 && !bundled.isEmpty() && !bundled.equals(token)) {
                return loadSeasonEpisodes(bundled, "", tmdbId, season);
            }
            return null;
        } catch (Exception ignored) {
            return null;
        }
    }

    static void prefetch(final Cinema view, TvItem item, final String key) {
        if (view == null || key.isEmpty()) return;
        Context context = view.getContext();
        if (context == null) return;
        final SharedPreferences prefs = context.getSharedPreferences(PREFS, 0);
        final String bundled = bundledCredential(context);
        final String token = effectiveCredential(prefs, bundled);
        if (token.isEmpty()) return;

        final String title = clean(item.getName());
        final String original = clean(item.getOriginalName());
        final int year = item.getYear();
        final boolean series = "series".equals(item.getKind());
        long now = System.currentTimeMillis();
        final Object request;
        synchronized (CACHE) {
            CachedInfo saved = CACHE.get(key);
            if (saved != null && now - saved.added < CACHE_AGE) return;
            Long missedAt = MISS_CACHE.get(key);
            if (missedAt != null && now - missedAt.longValue() < MISS_AGE) return;
            if (IN_FLIGHT.containsKey(key)) return;
            request = new Object();
            IN_FLIGHT.put(key, request);
        }
        WORKER.execute(new Runnable() {
            @Override public void run() {
                Lookup result = null;
                try {
                    result = loadInfo(token, bundled, title, original, year, series);
                } finally {
                    boolean updated = false;
                    synchronized (CACHE) {
                        if (IN_FLIGHT.remove(key, request) && token.equals(effectiveCredential(prefs, bundled))) {
                            if (result != null && result.found) {
                                CACHE.put(key, new CachedInfo(result.message, result.summary));
                                MISS_CACHE.remove(key);
                                updated = true;
                            } else {
                                MISS_CACHE.put(key, Long.valueOf(System.currentTimeMillis()));
                            }
                        }
                    }
                    if (updated) {
                        ((View) view).postInvalidateOnAnimation();
                    }
                }
            }
        });
    }

    private static String storedCredential(Object value) {
        return value instanceof String ? normalizeCredential((String) value) : "";
    }

    private static void notice(Cinema view, String message) {
        if (view.c != null) view.c.setNotice(message);
    }

    private static void choosePrevious(final Cinema view, final SharedPreferences prefs) {
        NativeTvController controller = view.c;
        JSONObject settings = controller == null ? null : controller.getPrefs();
        JSONObject account = controller == null ? null : controller.getAccount();
        JSONArray profiles = settings == null ? null : settings.optJSONArray("profiles");
        if ((profiles == null || profiles.length() == 0) && account != null) profiles = account.optJSONArray("profiles");

        final List<String> keys = new ArrayList<>();
        List<String> labels = new ArrayList<>();
        if (!storedCredential(prefs.getString(CREDENTIAL, "")).isEmpty()) {
            keys.add(CREDENTIAL);
            labels.add("Token compartido anterior");
        }
        int unnamed = 0;
        for (Map.Entry<String, ?> entry : prefs.getAll().entrySet()) {
            String key = entry.getKey();
            if (!key.startsWith(PROFILE_CREDENTIAL_PREFIX) || storedCredential(entry.getValue()).isEmpty()) continue;
            keys.add(key);
            String id = key.substring(PROFILE_CREDENTIAL_PREFIX.length());
            String name = profileName(profiles, id);
            labels.add(name.isEmpty() ? "Perfil anterior " + (++unnamed) : name);
        }
        if (keys.isEmpty()) {
            notice(view, "Abre Ajustes → TMDB para revisar la credencial compartida.");
            return;
        }
        new AlertDialog.Builder(view.getContext())
            .setTitle("Elegir token para todos los perfiles")
            .setItems(labels.toArray(new String[0]), new DialogInterface.OnClickListener() {
                @Override public void onClick(DialogInterface dialog, int index) {
                    String value = normalizeCredential(prefs.getString(keys.get(index), ""));
                    if (value.isEmpty()) return;
                    updateCredential(prefs, value);
                    notice(view, "Credencial de TMDB guardada para todos los perfiles.");
                }
            })
            .setNegativeButton("Cancelar", null)
            .create().show();
    }

    private static String profileName(JSONArray profiles, String id) {
        if (profiles == null) return "";
        for (int i = 0; i < profiles.length(); i++) {
            JSONObject profile = profiles.optJSONObject(i);
            if (id.equals(text(profile, "id"))) return text(profile, "name");
        }
        return "";
    }

    static void configure(final Cinema view) {
        final Context context = view.getContext();
        if (context == null) return;
        final SharedPreferences prefs = context.getSharedPreferences(PREFS, 0);
        final boolean hasBundle = !bundledCredential(context).isEmpty();
        final EditText input = new EditText(context);
        input.setSingleLine(true);
        input.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        input.setHint("Clave API o token de lectura");
        String current = credential(prefs);
        boolean canChoose = current == null;
        boolean configured = !canChoose && !current.isEmpty();
        String message;
        if (configured) message = "Todos los perfiles usan la credencial guardada. Introduce otra para reemplazarla.";
        else if (hasBundle) message = "Todos los perfiles pueden usar la credencial incluida. Puedes guardar una propia si lo prefieres.";
        else message = "Introduce la clave API v3 o el token de lectura que usarán todos los perfiles.";
        if (canChoose) message += "\n\nPuedes elegir una credencial anterior o guardar una nueva. La credencial elegida sustituirá las anteriores.";
        AlertDialog.Builder builder = new AlertDialog.Builder(context)
            .setTitle("Configurar TMDB")
            .setMessage(message)
            .setView(input)
            .setPositiveButton("Guardar para todos", new DialogInterface.OnClickListener() {
                @Override public void onClick(DialogInterface dialog, int action) {
                    String value = normalizeCredential(input.getText().toString());
                    if (value.isEmpty()) {
                        notice(view, "Introduce una clave o un token de TMDB válido.");
                        return;
                    }
                    updateCredential(prefs, value);
                    notice(view, "Credencial de TMDB guardada para todos los perfiles.");
                }
            })
            .setNegativeButton("Cancelar", null);
        if (configured) {
            builder.setNeutralButton(hasBundle ? "Usar credencial incluida" : "Eliminar para todos", new DialogInterface.OnClickListener() {
                @Override public void onClick(DialogInterface dialog, int action) {
                    updateCredential(prefs, "");
                    notice(view, hasBundle ? "TMDB usará la credencial incluida en la app." : "Credencial compartida de TMDB eliminada.");
                }
            });
        } else if (canChoose) {
            builder.setNeutralButton("Elegir token anterior", new DialogInterface.OnClickListener() {
                @Override public void onClick(DialogInterface dialog, int action) {
                    choosePrevious(view, prefs);
                }
            });
        }
        builder.create().show();
    }

    static String normalizeCredential(String raw) {
        String value = raw.trim();
        if (value.regionMatches(true, 0, "Bearer ", 0, 7)) value = value.substring(7).trim();
        return value.matches("[A-Za-z0-9._~-]{32,2048}") ? value : "";
    }

    static void show(final Cinema view, TvItem item) {
        Context context = view.getContext();
        if (context == null || !supports(item)) return;
        final SharedPreferences prefs = context.getSharedPreferences(PREFS, 0);
        final String bundled = bundledCredential(context);
        String token = effectiveCredential(prefs, bundled);
        if (token.isEmpty()) {
            configure(view);
            return;
        }

        String title = clean(item.getName());
        String original = clean(item.getOriginalName());
        int year = item.getYear();
        boolean series = "series".equals(item.getKind());
        String key = (series ? "tv:" : "movie:") + year + ":" + normalize(title) + ":" + normalize(original);
        CachedInfo saved;
        synchronized (CACHE) {
            saved = CACHE.get(key);
        }
        if (saved != null && System.currentTimeMillis() - saved.added < CACHE_AGE) {
            showDialog(context, title, saved.text).show();
            return;
        }

        final AlertDialog dialog = showDialog(context, title, "Consultando TMDB…");
        dialog.show();
        final Future<?> load = WORKER.submit(new Runnable() {
            @Override public void run() {
                final Lookup result = loadInfo(token, bundled, title, original, year, series);
                ((View) view).post(new Runnable() {
                    @Override public void run() {
                        if (!dialog.isShowing()) return;
                        if (!token.equals(effectiveCredential(prefs, bundled))) {
                            dialog.dismiss();
                            return;
                        }
                        if (result.found) {
                            synchronized (CACHE) {
                                CACHE.put(key, new CachedInfo(result.message, result.summary));
                                MISS_CACHE.remove(key);
                            }
                            ((View) view).postInvalidateOnAnimation();
                        }
                        dialog.setMessage(result.message);
                    }
                });
            }
        });
        dialog.setOnDismissListener(new DialogInterface.OnDismissListener() {
            @Override public void onDismiss(DialogInterface ignored) {
                load.cancel(true);
            }
        });
    }

    private static Lookup loadInfo(String token, String bundled, String title, String original, int year, boolean series) {
        try {
            JSONObject details = fetchDetails(token, title, original, year, series);
            if (details == null) {
                return new Lookup("TMDB no devolvió una coincidencia inequívoca para este título.", null, false);
            }
            return new Lookup(describe(details, series), extractSummary(details, series), true);
        } catch (ApiError error) {
            if (error.status == 401 && !bundled.isEmpty() && !bundled.equals(token)) {
                return loadInfo(bundled, "", title, original, year, series);
            }
            return new Lookup(error.getMessage(), null, false);
        } catch (IOException error) {
            return new Lookup("No se pudo conectar con TMDB. Inténtalo de nuevo.", null, false);
        } catch (Exception error) {
            return new Lookup("No se pudo leer la información de TMDB.", null, false);
        }
    }

    private static AlertDialog showDialog(Context context, String title, String message) {
        return new AlertDialog.Builder(context)
            .setTitle(title.isEmpty() ? INFO : title)
            .setMessage(message)
            .setPositiveButton("Cerrar", null)
            .create();
    }

    private static JSONObject fetchDetails(String token, String title, String original, int year, boolean series) throws Exception {
        String type = series ? "tv" : "movie";
        String query = title.isEmpty() ? original : title;
        if (query.isEmpty()) return null;
        int id = lookup(token, query, title, original, year, type, series);
        if (id <= 0 && !original.isEmpty() && !normalize(query).equals(normalize(original))) {
            id = lookup(token, original, title, original, year, type, series);
        }
        if (id <= 0) return null;

        return get(token, type + "/" + id + "?language=" + LANGUAGE
            + "&append_to_response=credits,images&include_image_language=es,en,null");
    }

    static Summary extractSummary(JSONObject details, boolean series) {
        if (details == null) return null;
        int votes = details.optInt("vote_count");
        double rating = votes > 0 ? details.optDouble("vote_average", 0.0) : 0.0;
        String releaseDate = text(details, series ? "first_air_date" : "release_date");
        int year = parseYear(releaseDate);
        int runtime = series ? 0 : Math.max(0, details.optInt("runtime"));
        int seasons = series ? Math.max(0, details.optInt("number_of_seasons")) : 0;
        int episodes = series ? Math.max(0, details.optInt("number_of_episodes")) : 0;
        String[] genres = extractNames(details.optJSONArray("genres"), 5);
        String tagline = text(details, "tagline");
        JSONObject credits = details.optJSONObject("credits");
        JSONArray directors = series ? details.optJSONArray("created_by")
            : credits == null ? null : credits.optJSONArray("crew");
        String director = names(directors, "name", series ? null : "Director", Integer.MAX_VALUE);
        String[] cast = credits == null ? NO_NAMES : extractNames(credits.optJSONArray("cast"), 12);
        return new Summary(rating, votes, year, runtime, seasons, episodes, genres, tagline, selectBestLogo(details),
            text(details, "overview"), director, cast, text(details, series ? "original_name" : "original_title"),
            releaseDate, Math.max(0, details.optInt("id")));
    }

    static Map<Integer, EpisodeInfo> extractSeasonEpisodes(JSONObject seasonJson) {
        if (seasonJson == null) return null;
        JSONArray list = seasonJson.optJSONArray("episodes");
        Map<Integer, EpisodeInfo> out = new LinkedHashMap<>();
        if (list == null) return out;
        for (int i = 0; i < list.length(); i++) {
            JSONObject ep = list.optJSONObject(i);
            if (ep == null) continue;
            int number = ep.optInt("episode_number", -1);
            if (number <= 0) continue;
            int votes = ep.optInt("vote_count");
            double rating = votes > 0 ? ep.optDouble("vote_average", 0.0) : 0.0;
            int runtime = Math.max(0, ep.optInt("runtime"));
            out.put(Integer.valueOf(number), new EpisodeInfo(
                number,
                text(ep, "name"),
                text(ep, "overview"),
                runtime,
                rating,
                normalizeStillUrl(text(ep, "still_path")),
                text(ep, "air_date")
            ));
        }
        return out;
    }

    static String normalizeStillUrl(String rawUrl) {
        if (rawUrl == null) return "";
        String s = rawUrl.trim();
        if (s.isEmpty() || "null".equalsIgnoreCase(s)) return "";
        if (s.startsWith("/") && !s.startsWith("//") && !s.startsWith("/t/p/") && !s.startsWith("/public/images/")) {
            s = STILL_BASE + s;
        }
        return normalizeLogoUrl(s);
    }

    static String selectBestLogo(JSONObject details) {
        if (details == null) return "";
        JSONObject images = details.optJSONObject("images");
        JSONArray logos = images == null ? null : images.optJSONArray("logos");
        String bestUrl = "";
        int bestRank = 0;
        double bestRating = 0.0;
        int bestVotes = 0;
        for (int i = 0; logos != null && i < logos.length(); i++) {
            JSONObject candidate = logos.optJSONObject(i);
            if (candidate == null) continue;
            String language = text(candidate, "iso_639_1");
            int languagePriority;
            if ("es".equalsIgnoreCase(language)) languagePriority = 3;
            else if ("en".equalsIgnoreCase(language)) languagePriority = 2;
            else if (language.isEmpty()) languagePriority = 1;
            else continue;

            double aspect = candidate.optDouble("aspect_ratio", 0.0);
            int rank = languagePriority * 2 + (Double.isFinite(aspect) && aspect >= 1.2 ? 1 : 0);
            if (rank < bestRank) continue;
            String url = normalizeLogoUrl(text(candidate, "file_path"));
            if (url.isEmpty()) continue;

            double rating = candidate.optDouble("vote_average", 0.0);
            if (!Double.isFinite(rating)) rating = 0.0;
            int votes = candidate.optInt("vote_count");
            if (rank > bestRank || rating > bestRating || (rating == bestRating
                    && (votes > bestVotes || (votes == bestVotes && url.compareTo(bestUrl) < 0)))) {
                bestUrl = url;
                bestRank = rank;
                bestRating = rating;
                bestVotes = votes;
            }
        }
        return bestUrl.isEmpty() ? normalizeLogoUrl(text(details, "logo")) : bestUrl;
    }

    static String normalizeLogoUrl(String rawUrl) {
        String url = PosterLoader.normalizeUrl(rawUrl);
        if (url == null) return "";
        try {
            URI image = new URI(url);
            if (image.getHost() == null || image.getRawUserInfo() != null) return "";
            String path = image.getPath().toLowerCase(Locale.ROOT);
            if (path.endsWith(".png") || path.endsWith(".webp") || path.endsWith(".jpg") || path.endsWith(".jpeg")) {
                return url;
            }
        } catch (URISyntaxException ignored) {
            // A malformed path cannot be loaded as a logo.
        }
        return "";
    }

    private static String[] extractNames(JSONArray items, int limit) {
        if (items == null || items.length() == 0) return NO_NAMES;
        List<String> out = new ArrayList<>();
        for (int i = 0; i < items.length() && out.size() < limit; i++) {
            JSONObject item = items.optJSONObject(i);
            String name = text(item, "name");
            if (!name.isEmpty()) out.add(name);
        }
        return out.isEmpty() ? NO_NAMES : out.toArray(new String[0]);
    }

    static int parseYear(String date) {
        if (date == null || date.length() < 4) return 0;
        int val = 0;
        for (int i = 0; i < 4; i++) {
            char ch = date.charAt(i);
            if (ch < '0' || ch > '9') return 0;
            val = val * 10 + (ch - '0');
        }
        return (val >= 1900 && val <= 2100) ? val : 0;
    }

    private static int lookup(String token, String query, String title, String original, int year,
                              String type, boolean series) throws Exception {
        String yearParam = year > 0 ? (series ? "&first_air_date_year=" : "&year=") + year : "";
        JSONObject response = get(token, "search/" + type + "?language=" + LANGUAGE + "&include_adult=false"
            + yearParam + "&query=" + URLEncoder.encode(query, "UTF-8"));
        if (year <= 0 && response.optInt("total_pages", 1) > 1) return -1;
        return match(response.optJSONArray("results"), title, original, year, series);
    }

    static int match(JSONArray candidates, String title, String original, int year, boolean series) {
        if (candidates == null) return 0;
        String local = normalize(title);
        String originalName = normalize(original);
        int bestId = 0;
        int bestScore = 0;
        boolean tie = false;
        for (int i = 0; i < candidates.length(); i++) {
            JSONObject candidate = candidates.optJSONObject(i);
            if (candidate == null) continue;
            int id = candidate.optInt("id");
            if (id <= 0) continue;
            String date = text(candidate, series ? "first_air_date" : "release_date");
            if (year > 0 && !date.startsWith(year + "-")) continue;
            String name = normalize(text(candidate, series ? "name" : "title"));
            String nameOriginal = normalize(text(candidate, series ? "original_name" : "original_title"));
            boolean originalMatch = !originalName.isEmpty() && originalName.equals(nameOriginal);
            boolean titleMatch = !local.isEmpty() && (local.equals(name) || local.equals(nameOriginal));
            int score = (originalMatch ? 2 : 0) + (titleMatch ? 1 : 0);
            if (score > bestScore) {
                bestScore = score;
                bestId = id;
                tie = false;
            } else if (score > 0 && score == bestScore && bestId != id) {
                tie = true;
            }
        }
        return tie ? -1 : bestId;
    }

    private static JSONObject get(String token, String path) throws Exception {
        if (Thread.currentThread().isInterrupted()) throw new IOException();
        boolean apiKey = token.matches("[a-fA-F0-9]{32}");
        String suffix = apiKey ? "&api_key=" + token : "";
        HttpURLConnection connection = (HttpURLConnection) new URL("https://api.themoviedb.org/3/" + path + suffix).openConnection();
        try {
            connection.setInstanceFollowRedirects(false);
            connection.setConnectTimeout(5000);
            connection.setReadTimeout(6000);
            connection.setRequestProperty("Accept", "application/json");
            if (!apiKey) connection.setRequestProperty("Authorization", "Bearer " + token);
            int status = connection.getResponseCode();
            if (status == 401 || status == 403) throw new ApiError(status, "TMDB rechazó la credencial. Revísala en Ajustes → TMDB.");
            if (status == 429) throw new ApiError(status, "TMDB limitó las consultas. Inténtalo más tarde.");
            if (status != 200) throw new IOException();
            try (InputStream input = connection.getInputStream();
                 ByteArrayOutputStream output = new ByteArrayOutputStream()) {
                byte[] buffer = new byte[4096];
                int size;
                while ((size = input.read(buffer)) != -1) {
                    if (output.size() + size > MAX_RESPONSE || Thread.currentThread().isInterrupted()) throw new IOException();
                    output.write(buffer, 0, size);
                }
                return new JSONObject(output.toString("UTF-8"));
            }
        } finally {
            connection.disconnect();
        }
    }

    static String describe(JSONObject details, boolean series) {
        StringBuilder info = new StringBuilder();
        String title = text(details, series ? "name" : "title");
        String original = text(details, series ? "original_name" : "original_title");
        if (!title.isEmpty()) info.append(title).append("\n");
        if (!original.equals(title)) line(info, "Título original", original);
        line(info, series ? "Primera emisión" : "Estreno", text(details, series ? "first_air_date" : "release_date"));
        line(info, "Géneros", names(details.optJSONArray("genres"), "name", null, 15));
        int votes = details.optInt("vote_count");
        if (votes > 0) {
            line(info, "Valoración TMDB", String.format(new Locale("es", "DO"), "%.1f/10 · %,d votos",
                details.optDouble("vote_average", 0), votes));
        }
        String overview = text(details, "overview");
        if (!overview.isEmpty()) info.append("\n").append(overview).append("\n\n");

        JSONObject credits = details.optJSONObject("credits");
        if (series) {
            count(info, "Temporadas", details.optInt("number_of_seasons"), "");
            count(info, "Episodios", details.optInt("number_of_episodes"), "");
            line(info, "Creación", names(details.optJSONArray("created_by"), "name", null, 10));
            line(info, "Canales", names(details.optJSONArray("networks"), "name", null, 10));
            line(info, "Última emisión", text(details, "last_air_date"));
            JSONObject next = details.optJSONObject("next_episode_to_air");
            line(info, "Próximo episodio", text(next, "air_date"));
        } else {
            count(info, "Duración", details.optInt("runtime"), " min");
            if (credits != null) line(info, "Dirección", names(credits.optJSONArray("crew"), "name", "Director", 10));
            line(info, "Colección", text(details.optJSONObject("belongs_to_collection"), "name"));
        }
        if (credits != null) line(info, "Reparto", names(credits.optJSONArray("cast"), "name", null, 10));
        line(info, "Países", names(details.optJSONArray("production_countries"), "name", null, 10));
        line(info, "Idiomas", names(details.optJSONArray("spoken_languages"), "name", null, 10));
        line(info, "Producción", names(details.optJSONArray("production_companies"), "name", null, 10));
        return info.append("\nFuente: The Movie Database (TMDB)").toString();
    }

    private static String names(JSONArray items, String field, String job, int limit) {
        if (items == null) return "";
        StringBuilder list = new StringBuilder();
        for (int i = 0, count = 0; i < items.length() && count < limit; i++) {
            JSONObject item = items.optJSONObject(i);
            if (job != null && !job.equals(text(item, "job"))) continue;
            String name = text(item, field);
            if (name.isEmpty() && job == null) name = text(item, "english_name");
            if (name.isEmpty()) continue;
            if (count++ > 0) list.append(", ");
            list.append(name);
        }
        return list.toString();
    }

    private static void count(StringBuilder info, String label, int value, String suffix) {
        if (value > 0) line(info, label, value + suffix);
    }

    private static void line(StringBuilder info, String label, String value) {
        if (!value.isEmpty()) info.append(label).append(": ").append(value).append("\n");
    }

    private static String text(JSONObject item, String field) {
        return item == null ? "" : clean(item.optString(field, ""));
    }

    private static String clean(String value) {
        return value == null || "null".equals(value) ? "" : value.trim();
    }

    private static String normalize(String title) {
        return Normalizer.normalize(clean(title), Normalizer.Form.NFD).toLowerCase(Locale.ROOT)
            .replaceAll("\\p{M}+", "").replaceAll("[^\\p{L}\\p{N}]+", " ").trim();
    }

    static void loadCreditLogo(final Cinema view) {
        if (logoLoaded || view.getContext() == null) return;
        logoLoaded = true;
        final Context context = view.getContext().getApplicationContext();
        WORKER.execute(new Runnable() {
            @Override public void run() {
                try (InputStream input = context.getAssets().open("tmdb-logo.png")) {
                    logo = BitmapFactory.decodeStream(input);
                    ((View) view).postInvalidateOnAnimation();
                } catch (IOException ignored) {
                }
            }
        });
    }

    static void drawCreditLogo(Cinema view, int top) {
        Bitmap bitmap = logo;
        if (bitmap == null) return;
        LOGO_BOUNDS.set(1004, top + 12, 1070, top + 59);
        view.g.drawBitmap(bitmap, null, LOGO_BOUNDS, null);
    }

    private static final class ApiError extends IOException {
        final int status;

        ApiError(int status, String message) {
            super(message);
            this.status = status;
        }
    }
}
