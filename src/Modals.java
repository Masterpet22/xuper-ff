package com.xupertv.plus.tv;

import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.view.inputmethod.EditorInfo;
import android.widget.EditText;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import org.json.JSONArray;
import org.json.JSONObject;

final class Modals {
    static final int WHITE = 0xfffafafa;
    static final int DIM = 0xffbcbcbc;
    static final int RED = 0xffe50914;
    static final int BLACK = 0xff070707;
    static final int CARD_BG = 0xff121216;
    static final int ROW_BG = 0xff1b1b21;
    static final int FOCUS_BG = 0xff333333;
    static final int BORDER = 0xff2b2b34;
    static final int GREEN = 0xff2ec27e;
    static final int AMBER = 0xfff5c211;

    static final int[] BUFFER_MS = {5000, 10000, 15000, 20000, 30000};
    static final String[] BUFFER_LABELS = {"5 s", "10 s", "15 s", "20 s", "30 s"};
    static final String[] BUFFER_STATUS = {
        "Búfer actual: 5 s",
        "Búfer actual: 10 s",
        "Búfer actual: 15 s",
        "Búfer actual: 20 s",
        "Búfer actual: 30 s"
    };
    static final String[] BUFFER_HINTS = {
        "Inicio más rápido para conexiones muy estables.",
        "Equilibrio recomendado entre arranque rápido y fluidez.",
        "Mayor margen en redes Wi-Fi con variaciones leves.",
        "Protege frente a microcortes en conexiones medias.",
        "Máxima estabilidad en redes lentas (inicio más largo)."
    };

    static final int LICENSES_VISIBLE = 4;
    static final String[] LICENSE_TITLES = {
        "XUPER FF · Interfaz Cinema",
        "AndroidX Media3 / ExoPlayer",
        "libVLC (VideoLAN)",
        "FFmpeg / FFmpegKit",
        "AndroidX & Kotlin Runtime",
        "Catálogo RD & Guía EPG",
        "The Movie Database (TMDB)"
    };
    static final String[] LICENSE_BODIES = {
        "Interfaz optimizada para Fire TV y Android TV con navegación D-pad y paneles nativos.",
        "Motor de reproducción fluida de vídeo y audio — Licencia Apache 2.0.",
        "Motor de reproducción compatible para códecs extendidos — Licencia LGPL 2.1.",
        "Procesamiento local de descargas y grabaciones — Licencias LGPL / GPL.",
        "Componentes base de Android, compatibilidad y concurrencia — Licencia Apache 2.0.",
        "Canales de TV en vivo y guía electrónica con caché local inteligente.",
        Tmdb.CREDIT
    };

    static final String[] PIN_KEYS = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "Borrar", "0", "OK"};
    static final String[] PIN_DOTS = {"—   —   —   —", "●   —   —   —", "●   ●   —   —", "●   ●   ●   —", "●   ●   ●   ●"};

    static final String[] PROFILE_ACTIONS = {"Usar", "Nuevo perfil", "PIN", "Eliminar", "Cerrar"};
    static final String[] PROFILE_ACTIONS_CONFIRM = {"Usar", "Nuevo perfil", "PIN", "Confirmar", "Cerrar"};
    static final String[] CAT_TABS = {"TV en vivo", "Películas", "Series"};
    static final String[] CAT_KINDS = {"live", "movie", "series"};
    static final String[] CHAN_TABS = {"Todos", "Bloqueados"};
    static final int[] RECORD_MINUTES = {15, 30, 60, 90, 120};
    static final String[] RECORD_LABELS = {"15 min", "30 min", "60 min", "90 min", "120 min"};
    static final String[] RECORD_HINTS = {
        "Grabación breve de 15 minutos en almacenamiento local.",
        "Grabación de 30 minutos del canal en emisión.",
        "Duración estándar de 1 hora para programas y noticias.",
        "Ideal para películas cortas o eventos de 90 minutos.",
        "Grabación extendida de 2 horas para partidos o eventos largos."
    };

    static final int PIN_NONE = 0;
    static final int PIN_PROFILE_SELECT = 1;
    static final int PIN_PROFILE_PIN_OLD = 2;
    static final int PIN_PROFILE_PIN_NEW = 3;
    static final int PIN_PROFILE_DELETE = 4;
    static final int PIN_PARENTAL_TOGGLE = 5;
    static final int PIN_PARENTAL_CHANGE_OLD = 6;
    static final int PIN_PARENTAL_CHANGE_NEW = 7;
    static final int PIN_PARENTAL_BLOCK = 8;
    static final int PIN_UNLOCK = 9;

    static final int LIST_VISIBLE = 5;
    static final int PROFILES_VISIBLE = 4;
    static final int INFO_VISIBLE = 10;
    static final String INFO_CAST = "Información y reparto";

    static final int INFO_LINE_BODY = 0;
    static final int INFO_LINE_HEAD = 1;
    static final int INFO_LINE_DIM = 2;
    static final int INFO_LINE_SPACER = 3;

    String active = "";
    int index = 0;
    int scroll = 0;
    int focusArea = 0; // 0=list/tabs, 1=actions/list
    int actionIdx = 0;
    int tabIdx = 0;
    int bufferSavedIdx = 1;
    int netSig = 0;
    int netState = 0;
    int dataSig = 0;
    boolean confirmDeleteProfile = false;

    String versionLabel = "XUPER FF 2.3";
    String netServerLine = "Portal XUPER TV";
    String netCatalogLine = "Sin información";
    String netDiagLine = "Pulsa Probar conexión para verificar el servidor.";
    String scrollLabel = "";
    String headerMeta = "";

    // PIN pad state
    int pinPurpose = PIN_NONE;
    int pinKey = 0; // 0..11 grid, 12=Cancelar
    String pinInput = "";
    String pinFirst = "";
    String pinTitle = "";
    String pinPrompt = "";
    String pinError = "";
    String pinReturnTo = "";
    String verifiedParentalPin = "";

    // Pending action payloads for PIN callback
    JSONObject pendingProfile = null;
    String pendingId = "";
    String pendingName = "";
    int pendingAvatar = 0;
    boolean pendingParentalTarget = false;
    TvItem pendingBlockItem = null;
    String pendingBlockKind = "";
    String pendingBlockCatId = "";

    // Cached profile rows (rebuilt in refreshProfiles, read-only in draw)
    final List<JSONObject> profItems = new ArrayList<>();
    final List<String> profNames = new ArrayList<>();
    final List<String> profSubtitles = new ArrayList<>();
    final List<String> profBadges = new ArrayList<>();
    int[] profAvatars = new int[0];
    boolean[] profHasPin = new boolean[0];
    boolean[] profActive = new boolean[0];

    // Cached category rows (rebuilt in refreshCategories, read-only in draw)
    final List<String> catIds = new ArrayList<>();
    final List<String> catNames = new ArrayList<>();
    boolean[] catBlocked = new boolean[0];

    // Cached channel rows (rebuilt in refreshChannels, read-only in draw)
    final List<TvItem> chanItems = new ArrayList<>();
    final List<String> chanNames = new ArrayList<>();
    boolean[] chanBlocked = new boolean[0];

    // Cached audio / subtitle track rows (rebuilt in refreshTracks, read-only in draw)
    final List<String> trackNames = new ArrayList<>();
    int[] trackIds = new int[0];
    int activeTrackId = -1;

    // Cached sports signals rows (rebuilt in refreshSignals, read-only in draw)
    final List<TvItem> signalItems = new ArrayList<>();
    final List<String> signalNames = new ArrayList<>();
    final List<String> signalMeta = new ArrayList<>();
    boolean[] signalActive = new boolean[0];
    String signalTitle = "Señales disponibles";

    // Pending recording to delete
    JSONObject pendingRecord = null;
    String pendingRecordName = "";

    // Cached "Información y reparto" state (rebuilt in refreshInfoCast, read-only in drawInfoCast)
    TvItem infoItem = null;
    String infoTmdbKey = "";
    String infoTitle = "";
    boolean infoHasRating = false;
    String infoRatingText = "";
    int infoRatingColor = DetailMeta.RATING_LOW;
    float infoRatingWidth = 0f;
    String infoMetaLine = "";
    float infoMetaX = 174f;
    String infoTrailerUrl = "";
    boolean infoHasTmdb = false;
    boolean infoLoading = false;
    final List<String> infoLines = new ArrayList<>();
    int[] infoLineKinds = new int[0];
    final Paint infoMeasure = new Paint(Paint.ANTI_ALIAS_FLAG);

    static boolean handles(String modal) {
        return "buffer".equals(modal)
            || "network".equals(modal)
            || "licenses".equals(modal)
            || "profiles".equals(modal)
            || "profile-create".equals(modal)
            || "profile-select".equals(modal)
            || "profile-edit".equals(modal)
            || "parental-enabled".equals(modal)
            || "parental-pin".equals(modal)
            || "parental-categories".equals(modal)
            || "parental-channels".equals(modal)
            || "unlock".equals(modal)
            || "audio".equals(modal)
            || "subtitle".equals(modal)
            || "record".equals(modal)
            || "record-delete".equals(modal)
            || "sports-signals".equals(modal)
            || "info-cast".equals(modal);
    }

    boolean isPlayerModal() {
        return "audio".equals(active) || "subtitle".equals(active) || "record".equals(active);
    }

    boolean isOpen() {
        return !active.isEmpty();
    }

    boolean isPinMode() {
        return "pin".equals(active);
    }

    void closeSilent() {
        active = "";
        index = 0;
        scroll = 0;
        focusArea = 0;
        actionIdx = 0;
        netSig = 0;
        dataSig = 0;
        confirmDeleteProfile = false;
        pinPurpose = PIN_NONE;
        pinInput = "";
        pinFirst = "";
        pinError = "";
        pinReturnTo = "";
        pendingRecord = null;
        pendingRecordName = "";
        infoItem = null;
        infoTmdbKey = "";
        infoTrailerUrl = "";
    }

    void close(Cinema v) {
        closeSilent();
        if (v != null) v.invalidate();
    }

    void openInfoCast(Cinema v, TvItem item, String appVersion) {
        if (v == null || item == null) return;
        versionLabel = (appVersion == null || appVersion.isEmpty()) ? "XUPER FF" : "XUPER FF " + appVersion;
        active = "info-cast";
        infoItem = item;
        infoTmdbKey = Tmdb.cacheKey(item);
        index = 0;
        scroll = 0;
        focusArea = 0;
        actionIdx = 0;
        dataSig = 0;
        Tmdb.loadCreditLogo(v);
        if (!infoTmdbKey.isEmpty() && Tmdb.cachedSummary(infoTmdbKey) == null) {
            Tmdb.prefetch(v, item, infoTmdbKey);
        }
        refreshInfoCast(v);
        v.invalidate();
    }

    void openRecordDelete(Cinema v, JSONObject rec, String appVersion) {
        if (rec == null) return;
        versionLabel = (appVersion == null || appVersion.isEmpty()) ? "XUPER FF" : "XUPER FF " + appVersion;
        active = "record-delete";
        pendingRecord = rec;
        pendingRecordName = Panels.name(rec);
        index = 0; // default safe "Cancelar"
        scroll = 0;
        focusArea = 0;
        actionIdx = 0;
        dataSig = 0;
        if (v != null) v.invalidate();
    }

    void open(Cinema v, String kind, String appVersion) {
        if (kind == null || !handles(kind)) return;
        versionLabel = (appVersion == null || appVersion.isEmpty()) ? "XUPER FF" : "XUPER FF " + appVersion;
        confirmDeleteProfile = false;
        index = 0;
        scroll = 0;
        focusArea = 0;
        actionIdx = 0;
        dataSig = 0;
        NativeTvController c = v == null ? null : v.c;

        if ("buffer".equals(kind)) {
            active = "buffer";
            bufferSavedIdx = resolveBufferIdx(c);
            index = bufferSavedIdx;
        } else if ("network".equals(kind)) {
            active = "network";
            netSig = 0;
            refreshNetwork(v);
            String diag = c == null ? "" : safe(c.getDiagnostics());
            if (diag.isEmpty() && c != null) {
                runNetworkTest(v);
            }
        } else if ("licenses".equals(kind)) {
            active = "licenses";
            updateLicenseScrollLabel();
            Tmdb.loadCreditLogo(v);
        } else if ("profiles".equals(kind) || "profile-edit".equals(kind)) {
            active = "profiles";
            refreshProfiles(c);
            selectActiveProfileRow();
        } else if ("profile-create".equals(kind)) {
            active = "profiles";
            refreshProfiles(c);
            openCreateProfileDialog(v);
        } else if ("profile-select".equals(kind)) {
            JSONObject md = c == null ? null : c.getModalData();
            if (md != null && !safe(md.optString("id")).isEmpty()) {
                pendingProfile = md;
                String nm = safe(md.optString("name"));
                openPinPad(PIN_PROFILE_SELECT, nm.isEmpty() ? "Seleccionar perfil" : "Perfil · " + nm,
                    "Introduce el PIN del perfil (4 dígitos).", "");
            } else {
                active = "profiles";
                refreshProfiles(c);
            }
        } else if ("parental-enabled".equals(kind)) {
            boolean enabled = isParentalEnabled(c);
            pendingParentalTarget = !enabled;
            openPinPad(PIN_PARENTAL_TOGGLE,
                pendingParentalTarget ? "Activar control parental" : "Desactivar control parental",
                "Introduce el PIN parental de 4 dígitos para confirmar.", "");
        } else if ("parental-pin".equals(kind)) {
            if (hasParentalPin(c)) {
                openPinPad(PIN_PARENTAL_CHANGE_OLD, "Cambiar PIN parental",
                    "Paso 1 de 2 · Introduce el PIN parental actual (4 dígitos).", "");
            } else {
                pinFirst = "";
                openPinPad(PIN_PARENTAL_CHANGE_NEW, "Configurar PIN parental",
                    "Introduce el nuevo PIN parental de 4 dígitos.", "");
            }
        } else if ("parental-categories".equals(kind)) {
            active = "parental-categories";
            tabIdx = 0;
            focusArea = 1;
            refreshCategories(c);
            if (catIds.isEmpty()) focusArea = 0;
        } else if ("parental-channels".equals(kind)) {
            active = "parental-channels";
            tabIdx = 0;
            focusArea = 1;
            refreshChannels(c);
            if (chanItems.isEmpty()) focusArea = 0;
        } else if ("unlock".equals(kind)) {
            JSONObject md = c == null ? null : c.getModalData();
            String nm = md == null ? "" : safe(md.optString("name"));
            openPinPad(PIN_UNLOCK,
                nm.isEmpty() ? "Contenido protegido" : "Desbloquear · " + nm,
                "Introduce el PIN parental de 4 dígitos para continuar.", "");
        } else if ("audio".equals(kind)) {
            active = "audio";
            refreshTracks(c, false);
            selectActiveTrackRow();
        } else if ("subtitle".equals(kind)) {
            active = "subtitle";
            refreshTracks(c, true);
            selectActiveTrackRow();
        } else if ("record".equals(kind)) {
            active = "record";
            index = 2; // 60 min default
            TvItem pl = c == null ? null : c.getPlayer();
            String nm = pl == null ? "" : safe(pl.getName());
            headerMeta = nm.isEmpty() ? "TV en vivo" : nm;
        } else if ("record-delete".equals(kind)) {
            JSONObject md = c == null ? null : c.getModalData();
            if (md != null) {
                openRecordDelete(v, md, appVersion);
                return;
            }
            closeSilent();
        } else if ("sports-signals".equals(kind)) {
            active = "sports-signals";
            refreshSignals(c);
            selectActiveSignalRow();
        } else if ("info-cast".equals(kind)) {
            TvItem d = c == null ? null : c.getDetail();
            if (d != null) {
                openInfoCast(v, d, appVersion);
                return;
            }
            closeSilent();
        }
        if (v != null) v.invalidate();
    }

    void sync(Cinema v) {
        if (v == null || v.c == null || !isOpen()) return;
        NativeTvController c = v.c;
        if ("network".equals(active)) {
            if (refreshNetwork(v)) v.invalidate();
        } else if ("buffer".equals(active)) {
            int cur = resolveBufferIdx(c);
            if (cur != bufferSavedIdx) {
                bufferSavedIdx = cur;
                v.invalidate();
            }
        } else if ("profiles".equals(active)) {
            if (refreshProfiles(c)) v.invalidate();
        } else if ("parental-categories".equals(active)) {
            if (refreshCategories(c)) v.invalidate();
        } else if ("parental-channels".equals(active)) {
            if (refreshChannels(c)) v.invalidate();
        } else if ("audio".equals(active)) {
            if (refreshTracks(c, false)) v.invalidate();
        } else if ("subtitle".equals(active)) {
            if (refreshTracks(c, true)) v.invalidate();
        } else if ("sports-signals".equals(active)) {
            if (refreshSignals(c)) v.invalidate();
        } else if ("info-cast".equals(active)) {
            if (refreshInfoCast(v)) v.invalidate();
        }
    }

    boolean keyDigit(Cinema v, int digit) {
        if (!isPinMode() || v == null) return false;
        if (digit < 0) {
            if (!pinInput.isEmpty()) {
                pinInput = pinInput.substring(0, pinInput.length() - 1);
                pinError = "";
                v.invalidate();
            }
            return true;
        }
        if (digit <= 9 && pinInput.length() < 4) {
            pinInput = pinInput + digit;
            pinError = "";
            if (pinInput.length() == 4) pinKey = 11;
            v.invalidate();
        }
        return true;
    }

    boolean key(Cinema v, int dx, int dy, boolean ok, boolean back) {
        if (!isOpen() || v == null || v.c == null) return false;
        if ("pin".equals(active)) {
            return keyPin(v, dx, dy, ok, back);
        }
        if (back) {
            if (confirmDeleteProfile) {
                confirmDeleteProfile = false;
                v.invalidate();
                return true;
            }
            close(v);
            return true;
        }
        if ("buffer".equals(active)) return keyBuffer(v, dx, dy, ok);
        if ("network".equals(active)) return keyNetwork(v, dx, dy, ok);
        if ("licenses".equals(active)) return keyLicenses(v, dy, ok);
        if ("profiles".equals(active)) return keyProfiles(v, dx, dy, ok);
        if ("parental-categories".equals(active)) return keyParentalCategories(v, dx, dy, ok);
        if ("parental-channels".equals(active)) return keyParentalChannels(v, dx, dy, ok);
        if ("audio".equals(active)) return keyTracks(v, dy, ok, false);
        if ("subtitle".equals(active)) return keyTracks(v, dy, ok, true);
        if ("record".equals(active)) return keyRecord(v, dx, dy, ok);
        if ("record-delete".equals(active)) return keyRecordDelete(v, dx, dy, ok);
        if ("sports-signals".equals(active)) return keySignals(v, dy, ok);
        if ("info-cast".equals(active)) return keyInfoCast(v, dx, dy, ok);
        return false;
    }

    private boolean keyInfoCast(Cinema v, int dx, int dy, boolean ok) {
        int maxScroll = Math.max(0, infoLines.size() - INFO_VISIBLE);
        boolean hasTrailer = !infoTrailerUrl.isEmpty();
        if (dy != 0 && maxScroll > 0) {
            scroll = Panels.clamp(scroll + dy, maxScroll + 1);
            updateInfoScrollLabel();
        } else if (dx != 0 && hasTrailer) {
            index = (index == 0) ? 1 : 0;
        } else if (ok) {
            if (hasTrailer && index == 0) {
                String url = infoTrailerUrl;
                close(v);
                v.c.trailer(url);
                return true;
            }
            close(v);
            return true;
        }
        v.invalidate();
        return true;
    }

    private boolean keyTracks(Cinema v, int dy, boolean ok, boolean subtitle) {
        NativeTvController c = v.c;
        int count = trackIds.length;
        if (count == 0) {
            if (ok) {
                close(v);
                return true;
            }
            return true;
        }
        if (dy != 0) {
            index = Panels.clamp(index + dy, count);
            updateListCounter(index, count);
        } else if (ok) {
            int pos = Panels.clamp(index, count);
            int tid = trackIds[pos];
            String nm = trackNames.get(pos);
            if (subtitle) {
                boolean off = tid < 0;
                c.setting("subtitlesOff", Boolean.valueOf(off));
                c.control("subtitle", Integer.valueOf(tid));
                c.setNotice(off ? "Subtítulos desactivados." : "Subtítulos: " + nm);
            } else {
                if (count > 1) {
                    c.control("audio", Integer.valueOf(tid));
                    c.setNotice("Audio: " + nm);
                } else {
                    c.setNotice("Solo hay una pista de audio disponible.");
                }
            }
            close(v);
            return true;
        }
        v.invalidate();
        return true;
    }

    private boolean keyRecord(Cinema v, int dx, int dy, boolean ok) {
        NativeTvController c = v.c;
        if (dy > 0) {
            index = RECORD_MINUTES.length;
        } else if (dy < 0 && index >= RECORD_MINUTES.length) {
            index = 2;
        } else if (dx != 0) {
            if (index >= RECORD_MINUTES.length) index = 2;
            else index = Panels.clamp(index + dx, RECORD_MINUTES.length);
        } else if (ok) {
            if (index >= RECORD_MINUTES.length) {
                close(v);
                return true;
            }
            int mins = RECORD_MINUTES[index];
            c.record(mins);
            c.setNotice("Grabación iniciada (" + RECORD_LABELS[index] + ").");
            close(v);
            return true;
        }
        v.invalidate();
        return true;
    }

    private boolean keyRecordDelete(Cinema v, int dx, int dy, boolean ok) {
        if (dx != 0 || dy != 0) {
            index = (index == 0) ? 1 : 0;
        } else if (ok) {
            if (index == 1 && pendingRecord != null) {
                v.c.recording("delete", pendingRecord);
                v.c.setNotice("Grabación eliminada.");
            }
            close(v);
            return true;
        }
        v.invalidate();
        return true;
    }

    private boolean keySignals(Cinema v, int dy, boolean ok) {
        int count = signalItems.size();
        if (count == 0) {
            if (ok) {
                close(v);
                return true;
            }
            return true;
        }
        if (dy != 0) {
            index = Panels.clamp(index + dy, count);
            updateListCounter(index, count);
        } else if (ok) {
            TvItem chosen = signalItems.get(Panels.clamp(index, count));
            v.c.setModal("");
            v.c.play(chosen, false, false);
            close(v);
            return true;
        }
        v.invalidate();
        return true;
    }

    private boolean keyBuffer(Cinema v, int dx, int dy, boolean ok) {
        NativeTvController c = v.c;
        if (dy > 0) {
            index = BUFFER_MS.length;
        } else if (dy < 0 && index >= BUFFER_MS.length) {
            index = bufferSavedIdx;
        } else if (dx != 0) {
            if (index >= BUFFER_MS.length) index = bufferSavedIdx;
            else index = Panels.clamp(index + dx, BUFFER_MS.length);
        } else if (ok) {
            if (index >= BUFFER_MS.length) {
                close(v);
                return true;
            }
            bufferSavedIdx = index;
            c.setting("bufferMs", Integer.valueOf(BUFFER_MS[index]));
            c.setNotice(BUFFER_STATUS[index]);
        }
        v.invalidate();
        return true;
    }

    private boolean keyNetwork(Cinema v, int dx, int dy, boolean ok) {
        if (dx != 0 || dy != 0) {
            index = (index == 0) ? 1 : 0;
        } else if (ok) {
            if (index == 0) runNetworkTest(v);
            else {
                close(v);
                return true;
            }
        }
        v.invalidate();
        return true;
    }

    private boolean keyLicenses(Cinema v, int dy, boolean ok) {
        int maxScroll = Math.max(0, LICENSE_TITLES.length - LICENSES_VISIBLE);
        if (dy != 0 && maxScroll > 0) {
            scroll = Panels.clamp(scroll + dy, maxScroll + 1);
            updateLicenseScrollLabel();
        } else if (ok) {
            close(v);
            return true;
        }
        v.invalidate();
        return true;
    }

    private boolean keyPin(Cinema v, int dx, int dy, boolean ok, boolean back) {
        if (back) {
            cancelPin(v);
            return true;
        }
        if (dy != 0) {
            if (pinKey == 12) {
                if (dy < 0) pinKey = 10;
            } else {
                int row = pinKey / 3;
                int col = pinKey % 3;
                int nextRow = row + dy;
                if (nextRow > 3) pinKey = 12;
                else if (nextRow >= 0) pinKey = nextRow * 3 + col;
            }
        } else if (dx != 0) {
            if (pinKey == 12) {
                pinKey = dx < 0 ? 9 : 11;
            } else {
                int row = pinKey / 3;
                int col = Panels.clamp((pinKey % 3) + dx, 3);
                pinKey = row * 3 + col;
            }
        } else if (ok) {
            if (pinKey == 12) {
                cancelPin(v);
                return true;
            }
            if (pinKey == 9) {
                if (!pinInput.isEmpty()) {
                    pinInput = pinInput.substring(0, pinInput.length() - 1);
                    pinError = "";
                }
            } else if (pinKey == 11) {
                if (pinInput.length() < 4) {
                    pinError = "Introduce los 4 dígitos.";
                } else {
                    submitPin(v);
                    return true;
                }
            } else if (pinInput.length() < 4) {
                pinInput = pinInput + PIN_KEYS[pinKey];
                pinError = "";
                if (pinInput.length() == 4) pinKey = 11;
            }
        }
        v.invalidate();
        return true;
    }

    private boolean keyProfiles(Cinema v, int dx, int dy, boolean ok) {
        NativeTvController c = v.c;
        int count = profItems.size();
        if (focusArea == 0) {
            if (count == 0) {
                focusArea = 1;
                actionIdx = 1;
            } else if (dy > 0) {
                if (index + 1 < count) {
                    index++;
                    confirmDeleteProfile = false;
                } else {
                    focusArea = 1;
                    actionIdx = 0;
                    confirmDeleteProfile = false;
                }
                updateProfileCounter();
            } else if (dy < 0) {
                index = Math.max(0, index - 1);
                confirmDeleteProfile = false;
                updateProfileCounter();
            } else if (dx > 0) {
                focusArea = 1;
                actionIdx = 0;
                confirmDeleteProfile = false;
            } else if (ok) {
                activateSelectedProfile(v);
                return true;
            }
        } else {
            if (dy < 0 && count > 0) {
                focusArea = 0;
                confirmDeleteProfile = false;
            } else if (dx != 0) {
                actionIdx = Panels.clamp(actionIdx + dx, PROFILE_ACTIONS.length);
                if (actionIdx != 3) confirmDeleteProfile = false;
            } else if (ok) {
                if (actionIdx == 0) {
                    if (count > 0) activateSelectedProfile(v);
                    return true;
                } else if (actionIdx == 1) {
                    if (count >= 5) {
                        c.setNotice("Máximo 5 perfiles por cuenta.");
                    } else {
                        openCreateProfileDialog(v);
                    }
                } else if (actionIdx == 2) {
                    if (count > 0) startProfilePinChange(v);
                    return true;
                } else if (actionIdx == 3) {
                    if (count <= 1 || (index < profActive.length && profActive[index])) {
                        c.setNotice("No puedes eliminar el perfil activo.");
                    } else if (index < profHasPin.length && profHasPin[index]) {
                        JSONObject prof = profItems.get(index);
                        pendingId = safe(prof.optString("id"));
                        pendingName = profNames.get(index);
                        pendingAvatar = profAvatars[index];
                        openPinPad(PIN_PROFILE_DELETE, "Eliminar · " + pendingName,
                            "Introduce el PIN del perfil para eliminarlo.", "profiles");
                        v.invalidate();
                        return true;
                    } else if (!confirmDeleteProfile) {
                        confirmDeleteProfile = true;
                        c.setNotice("Pulsa OK otra vez para eliminar " + profNames.get(index) + ".");
                    } else {
                        JSONObject prof = profItems.get(index);
                        String pid = safe(prof.optString("id"));
                        String pname = profNames.get(index);
                        int pav = profAvatars[index];
                        confirmDeleteProfile = false;
                        c.profileAction("delete", pid, pname, pav, "");
                        c.setNotice("Eliminando perfil " + pname + "…");
                    }
                } else {
                    close(v);
                    return true;
                }
            }
        }
        v.invalidate();
        return true;
    }

    private boolean keyParentalCategories(Cinema v, int dx, int dy, boolean ok) {
        NativeTvController c = v.c;
        if (focusArea == 0) {
            if (dx != 0) {
                tabIdx = Panels.clamp(tabIdx + dx, CAT_TABS.length);
                index = 0;
                dataSig = 0;
                refreshCategories(c);
            } else if ((dy > 0 || ok) && !catIds.isEmpty()) {
                focusArea = 1;
            }
        } else {
            int count = catIds.size();
            if (count == 0) {
                focusArea = 0;
            } else if (dy < 0 && index == 0) {
                focusArea = 0;
            } else if (dy != 0) {
                index = Panels.clamp(index + dy, count);
                updateListCounter(index, count);
            } else if (dx != 0) {
                tabIdx = Panels.clamp(tabIdx + dx, CAT_TABS.length);
                index = 0;
                dataSig = 0;
                refreshCategories(c);
            } else if (ok) {
                String kind = CAT_KINDS[tabIdx];
                String catId = catIds.get(index);
                String catName = catNames.get(index);
                if (verifiedParentalPin.length() == 4) {
                    c.parentalBlock(null, kind, catId, verifiedParentalPin);
                    c.setNotice(catBlocked[index] ? "Desbloqueando " + catName + "…" : "Bloqueando " + catName + "…");
                } else {
                    pendingBlockItem = null;
                    pendingBlockKind = kind;
                    pendingBlockCatId = catId;
                    openPinPad(PIN_PARENTAL_BLOCK, "Categoría · " + catName,
                        "Introduce el PIN parental de 4 dígitos para aplicar el cambio.", "parental-categories");
                    v.invalidate();
                    return true;
                }
            }
        }
        v.invalidate();
        return true;
    }

    private boolean keyParentalChannels(Cinema v, int dx, int dy, boolean ok) {
        NativeTvController c = v.c;
        if (focusArea == 0) {
            if (dx != 0) {
                tabIdx = Panels.clamp(tabIdx + dx, CHAN_TABS.length);
                index = 0;
                dataSig = 0;
                refreshChannels(c);
            } else if ((dy > 0 || ok) && !chanItems.isEmpty()) {
                focusArea = 1;
            }
        } else {
            int count = chanItems.size();
            if (count == 0) {
                focusArea = 0;
            } else if (dy < 0 && index == 0) {
                focusArea = 0;
            } else if (dy != 0) {
                index = Panels.clamp(index + dy, count);
                updateListCounter(index, count);
            } else if (dx != 0) {
                tabIdx = Panels.clamp(tabIdx + dx, CHAN_TABS.length);
                index = 0;
                dataSig = 0;
                refreshChannels(c);
            } else if (ok) {
                TvItem item = chanItems.get(index);
                String chName = chanNames.get(index);
                if (verifiedParentalPin.length() == 4) {
                    c.parentalBlock(item, "", "", verifiedParentalPin);
                    c.setNotice(chanBlocked[index] ? "Desbloqueando " + chName + "…" : "Bloqueando " + chName + "…");
                } else {
                    pendingBlockItem = item;
                    pendingBlockKind = "";
                    pendingBlockCatId = "";
                    openPinPad(PIN_PARENTAL_BLOCK, "Canal · " + chName,
                        "Introduce el PIN parental de 4 dígitos para aplicar el cambio.", "parental-channels");
                    v.invalidate();
                    return true;
                }
            }
        }
        v.invalidate();
        return true;
    }

    private void activateSelectedProfile(Cinema v) {
        if (index < 0 || index >= profItems.size()) return;
        JSONObject prof = profItems.get(index);
        if (index < profActive.length && profActive[index]) {
            v.c.setNotice("Perfil " + profNames.get(index) + " ya está activo.");
            close(v);
            return;
        }
        if (index < profHasPin.length && profHasPin[index]) {
            pendingProfile = prof;
            openPinPad(PIN_PROFILE_SELECT, "Perfil · " + profNames.get(index),
                "Introduce el PIN del perfil (4 dígitos).", "profiles");
            v.invalidate();
        } else {
            v.c.selectProfile(prof, "");
            v.c.setNotice("Cambiando a " + profNames.get(index) + "…");
            close(v);
        }
    }

    private void startProfilePinChange(Cinema v) {
        if (index < 0 || index >= profItems.size()) return;
        JSONObject prof = profItems.get(index);
        pendingId = safe(prof.optString("id"));
        pendingName = profNames.get(index);
        if (index < profHasPin.length && profHasPin[index]) {
            openPinPad(PIN_PROFILE_PIN_OLD, "PIN · " + pendingName,
                "Paso 1 de 2 · Introduce el PIN actual del perfil.", "profiles");
        } else {
            pinFirst = "";
            openPinPad(PIN_PROFILE_PIN_NEW, "PIN · " + pendingName,
                "Introduce el nuevo PIN de 4 dígitos para este perfil.", "profiles");
        }
        v.invalidate();
    }

    private void openPinPad(int purpose, String title, String prompt, String returnTo) {
        active = "pin";
        pinPurpose = purpose;
        pinTitle = title == null ? "PIN" : title;
        pinPrompt = prompt == null ? "Introduce el PIN de 4 dígitos." : prompt;
        pinReturnTo = returnTo == null ? "" : returnTo;
        pinInput = "";
        pinError = "";
        pinKey = 0;
    }

    private void cancelPin(Cinema v) {
        String ret = pinReturnTo;
        pinPurpose = PIN_NONE;
        pinInput = "";
        pinFirst = "";
        pinError = "";
        pinReturnTo = "";
        if (ret != null && !ret.isEmpty()) {
            active = ret;
            dataSig = 0;
            sync(v);
            v.invalidate();
        } else {
            close(v);
        }
    }

    private void submitPin(Cinema v) {
        NativeTvController c = v.c;
        String entered = pinInput;
        int purpose = pinPurpose;
        String ret = pinReturnTo;
        if (purpose == PIN_PROFILE_SELECT) {
            if (pendingProfile != null) c.selectProfile(pendingProfile, entered);
            close(v);
            return;
        }
        if (purpose == PIN_PROFILE_PIN_OLD) {
            pinFirst = entered;
            openPinPad(PIN_PROFILE_PIN_NEW, "PIN · " + pendingName,
                "Paso 2 de 2 · Introduce el nuevo PIN de 4 dígitos.", ret);
            v.invalidate();
            return;
        }
        if (purpose == PIN_PROFILE_PIN_NEW) {
            c.pin("profile", pinFirst, entered, pendingId);
            c.setNotice("PIN del perfil actualizado.");
            pinFirst = "";
            cancelPin(v);
            return;
        }
        if (purpose == PIN_PROFILE_DELETE) {
            c.profileAction("delete", pendingId, pendingName, pendingAvatar, entered);
            c.setNotice("Eliminando perfil " + pendingName + "…");
            cancelPin(v);
            return;
        }
        if (purpose == PIN_PARENTAL_TOGGLE) {
            verifiedParentalPin = entered;
            c.parentalEnabled(pendingParentalTarget, entered);
            c.setNotice(pendingParentalTarget ? "Control parental activado." : "Control parental desactivado.");
            close(v);
            return;
        }
        if (purpose == PIN_PARENTAL_CHANGE_OLD) {
            pinFirst = entered;
            openPinPad(PIN_PARENTAL_CHANGE_NEW, "Cambiar PIN parental",
                "Paso 2 de 2 · Introduce el nuevo PIN parental (4 dígitos).", ret);
            v.invalidate();
            return;
        }
        if (purpose == PIN_PARENTAL_CHANGE_NEW) {
            verifiedParentalPin = entered;
            c.pin("parental", pinFirst, entered, "");
            c.setNotice("PIN parental actualizado.");
            pinFirst = "";
            close(v);
            return;
        }
        if (purpose == PIN_PARENTAL_BLOCK) {
            verifiedParentalPin = entered;
            c.parentalBlock(pendingBlockItem, pendingBlockKind, pendingBlockCatId, entered);
            c.setNotice("Actualizando restricción parental…");
            cancelPin(v);
            return;
        }
        if (purpose == PIN_UNLOCK) {
            verifiedParentalPin = entered;
            c.unlock(entered);
            c.setModal("");
            close(v);
            return;
        }
        close(v);
    }

    private void openCreateProfileDialog(final Cinema v) {
        if (v == null) return;
        Context ctx = v.getContext();
        if (ctx == null) return;
        try {
            final EditText input = new EditText(ctx);
            input.setSingleLine(true);
            input.setHint("Nombre del nuevo perfil");
            input.setImeOptions(EditorInfo.IME_ACTION_DONE);
            final int nextAvatar = profItems.size() % 5;
            final AlertDialog dlg = new AlertDialog.Builder(ctx)
                .setTitle("Nuevo perfil")
                .setView(input)
                .setPositiveButton("Crear", new DialogInterface.OnClickListener() {
                    @Override public void onClick(DialogInterface d, int w) {
                        String nm = safe(input.getText() == null ? "" : input.getText().toString());
                        if (!nm.isEmpty() && v.c != null) {
                            v.c.profileAction("create", "", nm, nextAvatar, "");
                            v.c.setNotice("Creando perfil " + nm + "…");
                            v.invalidate();
                        }
                    }
                })
                .setNegativeButton("Cancelar", null)
                .create();
            dlg.show();
        } catch (Throwable ignored) {}
    }

    void draw(Cinema v) {
        draw(v, false);
    }

    void draw(Cinema v, boolean overMedia) {
        if (!isOpen() || v == null) return;
        if (overMedia) {
            v.box(0, 0, 1280, 720, 0xc8070707, 0);
        } else {
            v.box(0, 0, 1280, 720, BLACK, 0);
            v.fade(370, 0, 910, 720, 0x00070707, 0xff281117, false);
            v.brand();
            v.avatar(1194, 24, 36, 0);
        }

        v.box(140, 102, 1000, 536, CARD_BG, 14);
        v.box(140, 102, 1000, 4, RED, 2);

        if ("buffer".equals(active)) drawBuffer(v);
        else if ("network".equals(active)) drawNetwork(v);
        else if ("licenses".equals(active)) drawLicenses(v);
        else if ("pin".equals(active)) drawPin(v);
        else if ("profiles".equals(active)) drawProfiles(v);
        else if ("parental-categories".equals(active)) drawParentalCategories(v);
        else if ("parental-channels".equals(active)) drawParentalChannels(v);
        else if ("audio".equals(active)) drawTracks(v, false);
        else if ("subtitle".equals(active)) drawTracks(v, true);
        else if ("record".equals(active)) drawRecord(v);
        else if ("record-delete".equals(active)) drawRecordDelete(v);
        else if ("sports-signals".equals(active)) drawSignals(v);
        else if ("info-cast".equals(active)) drawInfoCast(v);
    }

    private void drawBuffer(Cinema v) {
        v.text("Búfer de reproducción", 174, 158, 34, WHITE, 660, true);
        v.text(BUFFER_STATUS[bufferSavedIdx], 850, 156, 18, DIM, 256, true);
        v.text("Un búfer mayor evita cortes en redes lentas pero aumenta el tiempo inicial.", 174, 200, 19, DIM, 932, false);

        int count = BUFFER_LABELS.length;
        int gap = 18;
        int bw = (932 - gap * (count - 1)) / count;
        for (int i = 0; i < count; i++) {
            int lx = 174 + i * (bw + gap);
            v.button(BUFFER_LABELS[i], lx, 248, bw, index == i);
            if (i == bufferSavedIdx) v.box(lx, 300, bw, 4, RED, 2);
        }

        int hintIdx = (index >= 0 && index < BUFFER_HINTS.length) ? index : bufferSavedIdx;
        v.box(174, 336, 932, 74, ROW_BG, 8);
        v.box(174, 348, 5, 50, RED, 2);
        v.text(BUFFER_HINTS[hintIdx], 198, 380, 20, WHITE, 888, false);

        v.button("Cerrar", 174, 448, 220, index == count);
        v.text("← → Elegir duración   ·   OK Aplicar   ·   ↓ Cerrar   ·   Atrás Volver", 174, 608, 16, DIM, 932, false);
    }

    private void drawNetwork(Cinema v) {
        v.text("Estado de red y servidor", 174, 158, 34, WHITE, 660, true);
        v.text(versionLabel, 880, 156, 18, DIM, 226, true);

        v.box(174, 192, 932, 72, ROW_BG, 8);
        v.text("SERVIDOR", 198, 218, 14, DIM, 240, true);
        v.text(netServerLine, 198, 248, 20, WHITE, 888, true);

        v.box(174, 278, 932, 72, ROW_BG, 8);
        v.text("BIBLIOTECA", 198, 304, 14, DIM, 240, true);
        v.text(netCatalogLine, 198, 334, 20, WHITE, 888, false);

        int barCol = netState == 1 ? GREEN : netState == 2 ? AMBER : netState == 3 ? RED : BORDER;
        v.box(174, 364, 932, 86, ROW_BG, 8);
        v.box(174, 376, 5, 62, barCol, 2);
        v.text("DIAGNÓSTICO DE CONEXIÓN", 198, 392, 14, DIM, 340, true);
        v.text(netDiagLine, 198, 428, 21, WHITE, 888, true);

        v.button("Probar conexión", 174, 484, 270, index == 0);
        v.button("Cerrar", 464, 484, 200, index == 1);
        v.text("← → Cambiar botón   ·   OK Ejecutar   ·   Atrás Volver", 174, 608, 16, DIM, 932, false);
    }

    private void drawLicenses(Cinema v) {
        v.text("Licencias y créditos", 174, 154, 34, WHITE, 620, true);
        v.text(versionLabel, 880, 152, 18, DIM, 226, true);

        int total = LICENSE_TITLES.length;
        int end = Math.min(total, scroll + LICENSES_VISIBLE);
        for (int i = scroll; i < end; i++) {
            int top = 186 + (i - scroll) * 82;
            v.box(174, top, 916, 72, ROW_BG, 8);
            v.box(174, top + 12, 4, 48, RED, 2);
            v.text(LICENSE_TITLES[i], 196, top + 30, 20, WHITE, 876, true);
            v.text(LICENSE_BODIES[i], 196, top + 56, 16, DIM, 795, false);
            if (i == total - 1) Tmdb.drawCreditLogo(v, top);
        }

        if (total > LICENSES_VISIBLE) {
            int trackTop = 186;
            int trackH = 318;
            int thumbH = Math.max(44, trackH * LICENSES_VISIBLE / total);
            int maxScroll = total - LICENSES_VISIBLE;
            int thumbTop = trackTop + (trackH - thumbH) * scroll / Math.max(1, maxScroll);
            v.box(1102, trackTop, 6, trackH, BORDER, 3);
            v.box(1102, thumbTop, 6, thumbH, RED, 3);
        }

        v.button("Cerrar", 174, 526, 200, true);
        if (!scrollLabel.isEmpty()) v.text(scrollLabel, 920, 558, 16, DIM, 170, true);
        v.text("↑ ↓ Desplazar   ·   OK / Atrás Cerrar", 174, 608, 16, DIM, 720, false);
    }

    private void drawPin(Cinema v) {
        v.text(pinTitle, 174, 154, 32, WHITE, 760, true);
        v.text(pinPrompt, 174, 192, 19, DIM, 932, false);

        // Left side: PIN dots + error/status
        v.box(174, 244, 380, 96, ROW_BG, 10);
        v.box(174, 244, 5, 96, RED, 2);
        int dotsIdx = Panels.clamp(pinInput.length(), PIN_DOTS.length);
        v.text(PIN_DOTS[dotsIdx], 216, 304, 32, WHITE, 320, true);

        if (!pinError.isEmpty()) {
            v.text(pinError, 174, 376, 18, RED, 390, true);
        } else {
            v.text("Usa el mando o teclas numéricas 0-9.", 174, 376, 17, DIM, 390, false);
        }

        v.button("Cancelar", 174, 496, 220, pinKey == 12);

        // Right side: 3x4 keypad
        int startX = 610;
        int startY = 230;
        int bw = 152;
        int gapX = 16;
        int stepY = 64;
        for (int i = 0; i < PIN_KEYS.length; i++) {
            int row = i / 3;
            int col = i % 3;
            v.button(PIN_KEYS[i], startX + col * (bw + gapX), startY + row * stepY, bw, pinKey == i);
        }
        v.text("← → ↑ ↓ Teclado   ·   OK Seleccionar   ·   Atrás Cancelar", 174, 608, 16, DIM, 932, false);
    }

    private void drawProfiles(Cinema v) {
        v.text("Perfiles", 174, 154, 34, WHITE, 520, true);
        v.text(headerMeta, 840, 152, 18, DIM, 266, true);

        int count = profItems.size();
        if (count == 0) {
            v.text("No hay perfiles cargados. Crea uno con Nuevo perfil.", 174, 290, 21, DIM, 880, false);
        } else {
            int pos = Panels.clamp(index, count);
            int start = Math.max(0, Math.min(pos - 1, Math.max(0, count - PROFILES_VISIBLE)));
            int end = Math.min(count, start + PROFILES_VISIBLE);
            for (int i = start; i < end; i++) {
                int top = 182 + (i - start) * 74;
                boolean focused = focusArea == 0 && i == pos;
                boolean selected = i == pos;
                v.box(174, top, 932, 64, focused ? FOCUS_BG : ROW_BG, 8);
                if (selected) v.box(174, top + 8, 5, 48, focused ? RED : BORDER, 2);
                v.avatar(194, top + 10, 44, profAvatars[i]);
                v.text(profNames.get(i), 256, top + 30, 21, WHITE, 580, true);
                v.text(profSubtitles.get(i), 256, top + 53, 15, DIM, 580, false);
                v.text(profBadges.get(i), 880, top + 39, 17, (focused || profActive[i]) ? WHITE : DIM, 210, true);
            }
        }

        String[] btns = confirmDeleteProfile ? PROFILE_ACTIONS_CONFIRM : PROFILE_ACTIONS;
        int gap = 14;
        int bw = (932 - gap * (btns.length - 1)) / btns.length;
        for (int i = 0; i < btns.length; i++) {
            v.button(btns[i], 174 + i * (bw + gap), 498, bw, focusArea == 1 && actionIdx == i);
        }
        v.text("↑ ↓ Elegir perfil   ·   OK Usar   ·   → Acciones   ·   Atrás Volver", 174, 608, 16, DIM, 740, false);
        if (!scrollLabel.isEmpty()) v.text(scrollLabel, 940, 608, 16, WHITE, 166, true);
    }

    private void drawParentalCategories(Cinema v) {
        v.text("Categorías protegidas", 174, 154, 32, WHITE, 640, true);
        v.text(headerMeta, 840, 152, 18, DIM, 266, true);

        for (int i = 0; i < CAT_TABS.length; i++) {
            int lx = 174 + i * 214;
            v.button(CAT_TABS[i], lx, 176, 198, focusArea == 0 && tabIdx == i);
            if (i == tabIdx) v.box(lx, 226, 198, 3, RED, 1);
        }

        int count = catIds.size();
        if (count == 0) {
            v.text("No hay categorías cargadas en esta sección.", 174, 330, 21, DIM, 880, false);
        } else {
            int pos = Panels.clamp(index, count);
            int start = Math.max(0, Math.min(pos - 2, Math.max(0, count - LIST_VISIBLE)));
            int end = Math.min(count, start + LIST_VISIBLE);
            for (int i = start; i < end; i++) {
                int top = 246 + (i - start) * 64;
                boolean focused = focusArea == 1 && i == pos;
                boolean blk = catBlocked[i];
                v.box(174, top, 932, 54, focused ? FOCUS_BG : ROW_BG, 7);
                if (focused) v.box(174, top + 7, 5, 40, RED, 2);
                v.text(catNames.get(i), 198, top + 34, 20, WHITE, 660, true);
                v.text(blk ? "BLOQUEADA" : "Libre", 904, top + 34, 17, blk ? RED : (focused ? WHITE : DIM), 184, true);
            }
        }
        v.text("← → Sección   ·   ↑ ↓ Lista   ·   OK Bloquear/Desbloquear   ·   Atrás Volver", 174, 608, 16, DIM, 740, false);
        if (!scrollLabel.isEmpty()) v.text(scrollLabel, 940, 608, 16, WHITE, 166, true);
    }

    private void drawParentalChannels(Cinema v) {
        v.text("Canales protegidos", 174, 154, 32, WHITE, 640, true);
        v.text(headerMeta, 840, 152, 18, DIM, 266, true);

        for (int i = 0; i < CHAN_TABS.length; i++) {
            int lx = 174 + i * 214;
            v.button(CHAN_TABS[i], lx, 176, 198, focusArea == 0 && tabIdx == i);
            if (i == tabIdx) v.box(lx, 226, 198, 3, RED, 1);
        }

        int count = chanItems.size();
        if (count == 0) {
            v.text(tabIdx == 1 ? "No hay canales bloqueados." : "No hay canales de TV en vivo cargados.", 174, 330, 21, DIM, 880, false);
        } else {
            int pos = Panels.clamp(index, count);
            int start = Math.max(0, Math.min(pos - 2, Math.max(0, count - LIST_VISIBLE)));
            int end = Math.min(count, start + LIST_VISIBLE);
            for (int i = start; i < end; i++) {
                int top = 246 + (i - start) * 64;
                boolean focused = focusArea == 1 && i == pos;
                boolean blk = chanBlocked[i];
                v.box(174, top, 932, 54, focused ? FOCUS_BG : ROW_BG, 7);
                if (focused) v.box(174, top + 7, 5, 40, RED, 2);
                v.text(chanNames.get(i), 198, top + 34, 20, WHITE, 660, true);
                v.text(blk ? "BLOQUEADO" : "Libre", 904, top + 34, 17, blk ? RED : (focused ? WHITE : DIM), 184, true);
            }
        }
        v.text("← → Filtro   ·   ↑ ↓ Canal   ·   OK Bloquear/Desbloquear   ·   Atrás Volver", 174, 608, 16, DIM, 740, false);
        if (!scrollLabel.isEmpty()) v.text(scrollLabel, 940, 608, 16, WHITE, 166, true);
    }

    private void drawTracks(Cinema v, boolean subtitle) {
        v.text(subtitle ? "Subtítulos" : "Pista de audio", 174, 154, 34, WHITE, 640, true);
        v.text(headerMeta, 840, 152, 18, DIM, 266, true);

        int count = trackIds.length;
        if (count == 0) {
            v.text(subtitle ? "No hay subtítulos disponibles en este vídeo." : "No hay pistas de audio alternativas disponibles.", 174, 280, 22, DIM, 900, false);
            v.button("Cerrar", 174, 484, 220, true);
            v.text("OK / Atrás   Cerrar", 174, 608, 16, DIM, 720, false);
            return;
        }
        int pos = Panels.clamp(index, count);
        int start = Math.max(0, Math.min(pos - 2, Math.max(0, count - LIST_VISIBLE)));
        int end = Math.min(count, start + LIST_VISIBLE);
        for (int i = start; i < end; i++) {
            int top = 200 + (i - start) * 66;
            boolean focused = i == pos;
            boolean isAct = trackIds[i] == activeTrackId;
            v.box(174, top, 932, 56, focused ? FOCUS_BG : ROW_BG, 8);
            if (focused) v.box(174, top + 8, 5, 40, RED, 2);
            v.text(trackNames.get(i), 198, top + 36, 21, WHITE, 680, true);
            v.text(isAct ? "ACTIVA" : (focused ? "OK  Elegir" : ""), 906, top + 36, 17, isAct ? GREEN : WHITE, 180, true);
        }
        if (!subtitle && count == 1) {
            v.text("Solo hay una pista de audio disponible en esta reproducción.", 174, 540, 18, DIM, 900, false);
        }
        v.text("↑ ↓ Elegir pista   ·   OK Aplicar   ·   Atrás Cerrar", 174, 608, 16, DIM, 740, false);
        if (!scrollLabel.isEmpty()) v.text(scrollLabel, 940, 608, 16, WHITE, 166, true);
    }

    private void drawRecord(Cinema v) {
        v.text("Grabar TV en vivo", 174, 158, 34, WHITE, 600, true);
        v.text(headerMeta, 780, 156, 18, DIM, 326, true);
        v.text("Elige cuánto tiempo deseas grabar el canal en almacenamiento local.", 174, 200, 19, DIM, 932, false);

        int count = RECORD_LABELS.length;
        int gap = 18;
        int bw = (932 - gap * (count - 1)) / count;
        for (int i = 0; i < count; i++) {
            int lx = 174 + i * (bw + gap);
            v.button(RECORD_LABELS[i], lx, 248, bw, index == i);
        }

        int hintIdx = (index >= 0 && index < RECORD_HINTS.length) ? index : 2;
        v.box(174, 336, 932, 74, ROW_BG, 8);
        v.box(174, 348, 5, 50, RED, 2);
        v.text(RECORD_HINTS[hintIdx], 198, 380, 20, WHITE, 888, false);

        v.button("Cancelar", 174, 448, 220, index == count);
        v.text("← → Elegir duración   ·   OK Iniciar grabación   ·   Atrás Cancelar", 174, 608, 16, DIM, 932, false);
    }

    private void drawRecordDelete(Cinema v) {
        v.text("Eliminar grabación", 174, 166, 34, WHITE, 760, true);
        v.text("Esta acción eliminará el archivo local de forma permanente.", 174, 212, 19, DIM, 932, false);

        v.box(174, 258, 932, 96, ROW_BG, 10);
        v.box(174, 258, 5, 96, RED, 2);
        v.text("GRABACIÓN SELECCIONADA", 198, 288, 14, DIM, 320, true);
        v.text(pendingRecordName.isEmpty() ? "Grabación local" : pendingRecordName, 198, 326, 24, WHITE, 888, true);

        v.button("Cancelar", 174, 412, 240, index == 0);
        v.button("Eliminar", 436, 412, 240, index == 1);
        if (index == 1) v.box(436, 464, 240, 4, RED, 2);
        v.text("← → Elegir   ·   OK Confirmar   ·   Atrás Cancelar", 174, 608, 16, DIM, 932, false);
    }

    private void drawSignals(Cinema v) {
        v.text(signalTitle, 174, 154, 32, WHITE, 680, true);
        v.text(headerMeta, 860, 152, 18, DIM, 246, true);

        int count = signalItems.size();
        if (count == 0) {
            v.text("No hay señales disponibles para este evento.", 174, 290, 22, DIM, 880, false);
            v.button("Cerrar", 174, 484, 220, true);
            v.text("OK / Atrás   Cerrar", 174, 608, 16, DIM, 720, false);
            return;
        }
        int pos = Panels.clamp(index, count);
        int start = Math.max(0, Math.min(pos - 2, Math.max(0, count - LIST_VISIBLE)));
        int end = Math.min(count, start + LIST_VISIBLE);
        for (int i = start; i < end; i++) {
            int top = 200 + (i - start) * 66;
            boolean focused = i == pos;
            boolean isAct = i < signalActive.length && signalActive[i];
            v.box(174, top, 932, 56, focused ? FOCUS_BG : ROW_BG, 8);
            if (focused) v.box(174, top + 8, 5, 40, RED, 2);
            v.text(signalNames.get(i), 198, top + 30, 20, WHITE, 660, true);
            if (!signalMeta.get(i).isEmpty()) {
                v.text(signalMeta.get(i), 198, top + 50, 14, DIM, 640, false);
            }
            v.text(isAct ? "EN CURSO" : (focused ? "▶  Ver" : ""), 906, top + 36, 17, isAct ? GREEN : WHITE, 180, true);
        }
        v.text("↑ ↓ Elegir señal   ·   OK Sintonizar   ·   Atrás Volver", 174, 608, 16, DIM, 740, false);
        if (!scrollLabel.isEmpty()) v.text(scrollLabel, 940, 608, 16, WHITE, 166, true);
    }

    private void drawInfoCast(Cinema v) {
        v.text(infoTitle, 174, 148, 30, WHITE, infoHasTmdb ? 806f : 932f, true);
        if (infoHasTmdb) {
            Tmdb.drawCreditLogo(v, 112);
        }
        if (infoHasRating) {
            v.box(173, 163, infoRatingWidth + 2f, 28f, DetailMeta.RATING_BORDER, 7f);
            v.box(174, 164, infoRatingWidth, 26f, DetailMeta.RATING_BG, 6f);
            v.box(174, 168, 4f, 18f, infoRatingColor, 2f);
            v.text(infoRatingText, 186, 183, 16, infoRatingColor, infoRatingWidth - 14f, true);
        }
        if (!infoMetaLine.isEmpty()) {
            float maxMetaW = (infoLoading ? 830f : 1098f) - infoMetaX;
            v.text(infoMetaLine, infoMetaX, 183, 17, DIM, maxMetaW, false);
        }
        if (infoLoading) {
            v.text("Consultando TMDB…", 864, 183, 15, AMBER, 240, true);
        }
        v.box(174, 200, 932, 1, BORDER, 0);

        int total = infoLines.size();
        int end = Math.min(total, scroll + INFO_VISIBLE);
        for (int i = scroll; i < end; i++) {
            int kind = i < infoLineKinds.length ? infoLineKinds[i] : INFO_LINE_BODY;
            if (kind == INFO_LINE_SPACER) continue;
            int y = 230 + (i - scroll) * 27;
            String line = infoLines.get(i);
            if (kind == INFO_LINE_HEAD) {
                v.box(174, y - 12, 4, 14, RED, 2);
                v.text(line, 186, y, 14, RED, 892, true);
            } else if (kind == INFO_LINE_DIM) {
                v.text(line, 174, y, 17, DIM, 906, false);
            } else {
                v.text(line, 174, y, 18, WHITE, 906, false);
            }
        }

        if (total > INFO_VISIBLE) {
            int trackTop = 214;
            int trackH = 274;
            int thumbH = Math.max(40, trackH * INFO_VISIBLE / total);
            int maxScroll = total - INFO_VISIBLE;
            int thumbTop = trackTop + (trackH - thumbH) * scroll / Math.max(1, maxScroll);
            v.box(1102, trackTop, 6, trackH, BORDER, 3);
            v.box(1102, thumbTop, 6, thumbH, RED, 3);
        }

        boolean hasTrailer = !infoTrailerUrl.isEmpty();
        if (hasTrailer) {
            v.button("Ver tráiler", 174, 514, 230, index == 0);
            v.button("Cerrar", 424, 514, 200, index == 1);
            v.text("↑ ↓ Desplazar   ·   ← → Botón   ·   OK Ejecutar   ·   Atrás Volver", 174, 608, 16, DIM, 740, false);
        } else {
            v.button("Cerrar", 174, 514, 200, true);
            v.text("↑ ↓ Desplazar   ·   OK / Atrás Cerrar", 174, 608, 16, DIM, 740, false);
        }
        if (!scrollLabel.isEmpty()) {
            v.text(scrollLabel, 920, 544, 16, DIM, 176, true);
        }
    }

    private void runNetworkTest(Cinema v) {
        if (v == null || v.c == null) return;
        NativeTvController c = v.c;
        c.testNetwork();
        c.setModal("");
        refreshNetwork(v);
    }

    private boolean refreshNetwork(Cinema v) {
        NativeTvController c = v == null ? null : v.c;
        if (c == null) return false;
        JSONObject srv = c.getServer();
        String srvLine = formatServer(srv);
        boolean ready = c.getCatalogReady();
        String catMsg = safe(c.getCatalogMessage());
        String catLine = ready
            ? (catMsg.isEmpty() ? "Catálogo cargado y listo" : "Lista · " + catMsg)
            : (catMsg.isEmpty() ? "Actualizando catálogo…" : catMsg);
        String diag = safe(c.getDiagnostics());
        if (diag.isEmpty()) diag = "Pulsa Probar conexión para verificar el servidor.";
        int state = classifyDiag(diag);
        int sig = Objects.hash(srvLine, catLine, diag, state);
        if (sig == netSig) return false;
        netSig = sig;
        netServerLine = srvLine;
        netCatalogLine = catLine;
        netDiagLine = diag;
        netState = state;
        return true;
    }

    private boolean refreshProfiles(NativeTvController c) {
        if (c == null) return false;
        JSONObject prefs = c.getPrefs();
        JSONObject acc = c.getAccount();
        JSONArray arr = prefs == null ? null : prefs.optJSONArray("profiles");
        if ((arr == null || arr.length() == 0) && acc != null) arr = acc.optJSONArray("profiles");
        String activeId = prefs == null ? "" : safe(prefs.optString("profileId"));
        if (activeId.isEmpty() && acc != null) activeId = safe(acc.optString("profileId"));
        int sig = Objects.hash(activeId, arr == null ? "" : arr.toString());
        if (sig == dataSig) return false;
        dataSig = sig;

        profItems.clear();
        profNames.clear();
        profSubtitles.clear();
        profBadges.clear();
        int len = arr == null ? 0 : arr.length();
        profAvatars = new int[len];
        profHasPin = new boolean[len];
        profActive = new boolean[len];
        for (int i = 0; i < len; i++) {
            JSONObject p = arr.optJSONObject(i);
            if (p == null) continue;
            int idx = profItems.size();
            String id = safe(p.optString("id"));
            String nm = safe(p.optString("name"));
            if (nm.isEmpty()) nm = "Perfil " + (idx + 1);
            boolean isAct = !activeId.isEmpty() && activeId.equals(id);
            boolean hasP = p.optBoolean("hasPin", false);
            int av = p.optInt("avatar", idx % 5);
            profItems.add(p);
            profNames.add(nm);
            profSubtitles.add((isAct ? "Perfil activo" : "Perfil disponible") + (hasP ? "  ·  Con PIN" : "  ·  Sin PIN"));
            profBadges.add(isAct ? "ACTIVO" : (hasP ? "PIN  ›" : "OK  Usar"));
            profAvatars[idx] = av;
            profHasPin[idx] = hasP;
            profActive[idx] = isAct;
        }
        headerMeta = profItems.size() + " / 5 perfiles";
        if (profItems.isEmpty()) {
            index = 0;
            scrollLabel = "";
        } else {
            index = Panels.clamp(index, profItems.size());
            updateProfileCounter();
        }
        return true;
    }

    private void selectActiveProfileRow() {
        for (int i = 0; i < profActive.length && i < profItems.size(); i++) {
            if (profActive[i]) {
                index = i;
                updateProfileCounter();
                return;
            }
        }
    }

    private void updateProfileCounter() {
        updateListCounter(index, profItems.size());
    }

    private boolean refreshCategories(NativeTvController c) {
        if (c == null) return false;
        String kind = CAT_KINDS[Panels.clamp(tabIdx, CAT_KINDS.length)];
        Set<String> blocked = readBlockedCategorySet(c, kind);
        Map catsMap = c.getCategories();
        List raw = catsMap == null ? null : (List) catsMap.get(kind);
        int sig = Objects.hash(kind, blocked.hashCode(), raw == null ? 0 : raw.size(), System.identityHashCode(raw), isParentalEnabled(c));
        if (sig == dataSig) return false;
        dataSig = sig;

        catIds.clear();
        catNames.clear();
        int n = raw == null ? 0 : raw.size();
        List<Boolean> blkList = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            Object o = raw.get(i);
            String id = "", nm = "";
            if (o instanceof JSONObject) {
                JSONObject j = (JSONObject) o;
                id = safe(j.optString("category_id"));
                nm = safe(j.optString("category_name"));
                if (id.isEmpty()) id = safe(j.optString("id"));
                if (nm.isEmpty()) nm = safe(j.optString("name"));
            } else if (o instanceof String) {
                id = safe((String) o);
                nm = id;
            }
            if (id.isEmpty() && nm.isEmpty()) continue;
            if (id.isEmpty()) id = nm;
            if (nm.isEmpty()) nm = id;
            catIds.add(id);
            catNames.add(nm);
            blkList.add(blocked.contains(id) || blocked.contains(nm));
        }
        catBlocked = new boolean[blkList.size()];
        int blockedCount = 0;
        for (int i = 0; i < blkList.size(); i++) {
            catBlocked[i] = blkList.get(i);
            if (catBlocked[i]) blockedCount++;
        }
        headerMeta = blockedCount + " bloqueadas";
        index = Panels.clamp(index, catIds.size());
        updateListCounter(index, catIds.size());
        return true;
    }

    private boolean refreshChannels(NativeTvController c) {
        if (c == null) return false;
        Set<String> blocked = readBlockedChannelSet(c);
        Map catMap = c.getCatalogs();
        List raw = catMap == null ? null : (List) catMap.get("live");
        int sig = Objects.hash(tabIdx, blocked.hashCode(), raw == null ? 0 : raw.size(), System.identityHashCode(raw), isParentalEnabled(c));
        if (sig == dataSig) return false;
        dataSig = sig;

        chanItems.clear();
        chanNames.clear();
        List<Boolean> blkList = new ArrayList<>();
        int n = raw == null ? 0 : raw.size();
        for (int i = 0; i < n; i++) {
            Object o = raw.get(i);
            if (!(o instanceof TvItem)) continue;
            TvItem item = (TvItem) o;
            String id = safe(item.getId());
            if (id.isEmpty()) id = safe(item.getKey());
            boolean isBlk = !id.isEmpty() && blocked.contains(id);
            if (tabIdx == 1 && !isBlk) continue;
            String nm = safe(item.getName());
            if (nm.isEmpty()) nm = "Canal";
            chanItems.add(item);
            chanNames.add(nm);
            blkList.add(isBlk);
        }
        chanBlocked = new boolean[blkList.size()];
        for (int i = 0; i < blkList.size(); i++) chanBlocked[i] = blkList.get(i);
        headerMeta = blocked.size() + " bloqueados";
        index = Panels.clamp(index, chanItems.size());
        updateListCounter(index, chanItems.size());
        return true;
    }

    private boolean refreshTracks(NativeTvController c, boolean subtitle) {
        if (c == null) return false;
        JSONObject pb = c.getPlayback();
        JSONArray arr = pb == null ? null : pb.optJSONArray(subtitle ? "subtitleTracks" : "audioTracks");
        int curId = pb == null ? -1 : pb.optInt(subtitle ? "subtitleTrack" : "audioTrack", -1);
        int sig = Objects.hash(subtitle, curId, arr == null ? "" : arr.toString());
        if (sig == dataSig) return false;
        dataSig = sig;
        activeTrackId = curId;
        trackNames.clear();
        List<Integer> idList = new ArrayList<>();
        if (subtitle) {
            idList.add(-1);
            trackNames.add("Desactivados");
        }
        int len = arr == null ? 0 : arr.length();
        for (int i = 0; i < len; i++) {
            JSONObject t = arr.optJSONObject(i);
            if (t == null) continue;
            int id = t.optInt("id", i);
            String nm = firstNonEmpty(t, "name", "label", "language");
            if (nm.isEmpty()) nm = "Pista " + (i + 1);
            idList.add(id);
            trackNames.add(nm);
        }
        trackIds = new int[idList.size()];
        for (int i = 0; i < idList.size(); i++) trackIds[i] = idList.get(i);
        headerMeta = subtitle
            ? (len == 0 ? "Sin subtítulos" : len + (len == 1 ? " pista" : " pistas"))
            : (len + (len == 1 ? " pista" : " pistas"));
        index = Panels.clamp(index, trackIds.length);
        updateListCounter(index, trackIds.length);
        return true;
    }

    private void selectActiveTrackRow() {
        for (int i = 0; i < trackIds.length; i++) {
            if (trackIds[i] == activeTrackId) {
                index = i;
                updateListCounter(index, trackIds.length);
                return;
            }
        }
    }

    private boolean refreshSignals(NativeTvController c) {
        if (c == null) return false;
        List<TvItem> sigs = c.getSignals();
        String title = safe(c.getSportsActiveTitle());
        if (title.isEmpty()) title = "Señales deportivas";
        TvItem cur = c.getPlayer();
        String curId = cur == null ? "" : safe(cur.getId());
        int sig = Objects.hash(title, curId, sigs == null ? 0 : sigs.size(), System.identityHashCode(sigs));
        if (sig == dataSig) return false;
        dataSig = sig;
        signalTitle = title;
        signalItems.clear();
        signalNames.clear();
        signalMeta.clear();
        int n = sigs == null ? 0 : sigs.size();
        signalActive = new boolean[n];
        for (int i = 0; i < n; i++) {
            TvItem item = sigs.get(i);
            if (item == null) continue;
            int idx = signalItems.size();
            String nm = safe(item.getOriginalName());
            if (nm.isEmpty()) nm = safe(item.getName());
            if (nm.isEmpty()) nm = safe(item.getCategory());
            if (nm.isEmpty()) nm = "Señal " + (idx + 1);
            String q = safe(item.getQuality());
            String cat = safe(item.getCategory());
            String meta = !q.isEmpty() && !cat.isEmpty() && !cat.equals(nm) ? cat + " · " + q : (!q.isEmpty() ? q : (!cat.equals(nm) ? cat : ""));
            signalItems.add(item);
            signalNames.add((idx + 1) + ". " + nm);
            signalMeta.add(meta);
            String iid = safe(item.getId());
            signalActive[idx] = !curId.isEmpty() && curId.equals(iid);
        }
        headerMeta = signalItems.size() + (signalItems.size() == 1 ? " señal" : " señales");
        index = Panels.clamp(index, signalItems.size());
        updateListCounter(index, signalItems.size());
        return true;
    }

    private boolean refreshInfoCast(Cinema v) {
        NativeTvController c = v == null ? null : v.c;
        if (c == null || infoItem == null) return false;
        TvItem item = infoItem;
        JSONObject meta = c.getMetadata();
        boolean series = "series".equals(item.getKind());
        List<TvItem> eps = series ? c.getEpisodes() : null;
        Tmdb.Summary tmdb = infoTmdbKey.isEmpty() ? null : Tmdb.cachedSummary(infoTmdbKey);
        boolean inFlight = Tmdb.isInFlight(item);
        String trailerUrl = findTrailerUrl(meta);
        int metaLen = meta == null ? 0 : meta.length();
        int epCount = eps == null ? 0 : eps.size();
        int sig = Objects.hash(
            safe(item.getKey()),
            System.identityHashCode(meta),
            metaLen,
            epCount,
            System.identityHashCode(tmdb),
            inFlight,
            trailerUrl
        );
        if (sig == dataSig) return false;
        dataSig = sig;

        infoTitle = safe(item.getName());
        if (infoTitle.isEmpty()) infoTitle = INFO_CAST;
        infoTrailerUrl = trailerUrl;
        if (infoTrailerUrl.isEmpty()) index = 0;
        infoHasTmdb = tmdb != null;
        infoLoading = inFlight && tmdb == null;

        double rating = DetailMeta.extractRating(meta, tmdb);
        infoMeasure.setTypeface(Cinema.bold != null ? Cinema.bold : Typeface.DEFAULT_BOLD);
        if (rating >= 0.05) {
            infoHasRating = true;
            infoRatingText = String.format(Locale.US, "★ %.1f", rating);
            infoRatingColor = DetailMeta.ratingColorFor(rating);
            infoMeasure.setTextSize(16f);
            infoRatingWidth = Math.max(70f, infoMeasure.measureText(infoRatingText) + 22f);
            infoMetaX = 174f + infoRatingWidth + 14f;
        } else {
            infoHasRating = false;
            infoRatingText = "";
            infoRatingColor = DetailMeta.RATING_LOW;
            infoRatingWidth = 0f;
            infoMetaX = 174f;
        }

        int year = DetailMeta.extractYear(item, meta, tmdb);
        int runtime = series ? 0 : DetailMeta.extractDurationMinutes(item, meta, tmdb);
        int seasons = 0, episodes = 0;
        if (series) {
            int[] epStats = DetailMeta.countEpisodes(eps);
            seasons = epStats[0];
            episodes = epStats[1];
            if (seasons <= 0 && tmdb != null && tmdb.seasons > 0) seasons = tmdb.seasons;
            if (episodes <= 0 && tmdb != null && tmdb.episodes > 0) episodes = tmdb.episodes;
        }
        List<String> genres = DetailMeta.extractGenres(meta, tmdb, 15);
        StringBuilder metaSb = new StringBuilder();
        if (tmdb != null && tmdb.voteCount > 0) {
            metaSb.append(String.format(new Locale("es", "DO"), "%,d votos", tmdb.voteCount));
        }
        String primary = DetailMeta.buildPrimaryLine(series, false, year, runtime, seasons, episodes, genres.isEmpty());
        if (!primary.isEmpty()) {
            if (metaSb.length() > 0) metaSb.append("  ·  ");
            metaSb.append(primary);
        }
        infoMetaLine = metaSb.toString();

        infoLines.clear();
        List<Integer> kinds = new ArrayList<>();
        infoMeasure.setTypeface(Typeface.DEFAULT);

        String tagline = DetailMeta.extractTagline(meta, tmdb);
        if (!tagline.isEmpty()) {
            infoMeasure.setTextSize(17f);
            appendWrapped(infoLines, kinds, "«" + tagline + "»", 900f, INFO_LINE_DIM);
            appendSpacer(infoLines, kinds);
        }

        if (!genres.isEmpty()) {
            appendHeading(infoLines, kinds, "GÉNEROS");
            infoMeasure.setTextSize(18f);
            appendWrapped(infoLines, kinds, String.join("  ·  ", genres), 900f, INFO_LINE_BODY);
            appendSpacer(infoLines, kinds);
        }

        String localPlot = meta == null ? "" : DetailMeta.oneLine(meta.optString("plot", ""));
        String tmdbPlot = tmdb == null ? "" : DetailMeta.oneLine(tmdb.overview);
        boolean preferTmdb = !tmdbPlot.isEmpty() && (tmdbPlot.length() > localPlot.length()
            || localPlot.endsWith("…") || localPlot.endsWith("..."));
        String fullPlot = preferTmdb ? tmdbPlot : localPlot;
        appendHeading(infoLines, kinds, "SINOPSIS");
        infoMeasure.setTextSize(18f);
        if (!fullPlot.isEmpty()) {
            appendWrapped(infoLines, kinds, fullPlot, 900f, INFO_LINE_BODY);
        } else {
            appendLine(infoLines, kinds, infoLoading ? "Cargando sinopsis desde TMDB…" : "Sin sinopsis disponible.", INFO_LINE_DIM);
        }

        String director = meta == null ? "" : DetailMeta.oneLine(meta.optString("director", ""));
        if (director.isEmpty() && tmdb != null) director = DetailMeta.oneLine(tmdb.director);
        if (!director.isEmpty()) {
            appendSpacer(infoLines, kinds);
            appendHeading(infoLines, kinds, series ? "CREACIÓN" : "DIRECCIÓN");
            infoMeasure.setTextSize(18f);
            appendWrapped(infoLines, kinds, director, 900f, INFO_LINE_BODY);
        }

        List<String> fullCast = DetailMeta.extractFullCast(meta, tmdb, 12);
        if (!fullCast.isEmpty()) {
            appendSpacer(infoLines, kinds);
            appendHeading(infoLines, kinds, "REPARTO PRINCIPAL");
            infoMeasure.setTextSize(18f);
            appendWrapped(infoLines, kinds, String.join(", ", fullCast), 900f, INFO_LINE_BODY);
        }

        String origTitle = tmdb != null && !tmdb.originalTitle.isEmpty() ? tmdb.originalTitle : safe(item.getOriginalName());
        String relDate = tmdb != null ? safe(tmdb.releaseDate) : "";
        boolean showOrig = !origTitle.isEmpty() && !origTitle.equalsIgnoreCase(infoTitle);
        if (showOrig || !relDate.isEmpty()) {
            appendSpacer(infoLines, kinds);
            appendHeading(infoLines, kinds, "FICHA ADICIONAL");
            infoMeasure.setTextSize(17f);
            if (showOrig) appendWrapped(infoLines, kinds, "Título original: " + origTitle, 900f, INFO_LINE_DIM);
            if (!relDate.isEmpty()) appendWrapped(infoLines, kinds, (series ? "Primera emisión: " : "Estreno: ") + relDate, 900f, INFO_LINE_DIM);
        }

        if (infoHasTmdb) {
            appendSpacer(infoLines, kinds);
            appendLine(infoLines, kinds, "Fuente: The Movie Database (TMDB)", INFO_LINE_DIM);
        }

        infoLineKinds = new int[kinds.size()];
        for (int i = 0; i < kinds.size(); i++) infoLineKinds[i] = kinds.get(i).intValue();
        int maxScroll = Math.max(0, infoLines.size() - INFO_VISIBLE);
        scroll = Panels.clamp(scroll, maxScroll + 1);
        updateInfoScrollLabel();
        return true;
    }

    private void updateInfoScrollLabel() {
        int total = infoLines.size();
        if (total <= INFO_VISIBLE) {
            scrollLabel = "";
            return;
        }
        int from = Math.min(total, scroll + 1);
        int to = Math.min(total, scroll + INFO_VISIBLE);
        scrollLabel = from + " - " + to + " de " + total;
    }

    private void appendHeading(List<String> lines, List<Integer> kinds, String heading) {
        lines.add(heading);
        kinds.add(Integer.valueOf(INFO_LINE_HEAD));
    }

    private void appendSpacer(List<String> lines, List<Integer> kinds) {
        if (!lines.isEmpty() && kinds.get(kinds.size() - 1).intValue() != INFO_LINE_SPACER) {
            lines.add("");
            kinds.add(Integer.valueOf(INFO_LINE_SPACER));
        }
    }

    private void appendLine(List<String> lines, List<Integer> kinds, String line, int kind) {
        lines.add(line);
        kinds.add(Integer.valueOf(kind));
    }

    private void appendWrapped(List<String> lines, List<Integer> kinds, String text, float maxWidth, int kind) {
        String remaining = DetailMeta.oneLine(text);
        int guard = 0;
        while (!remaining.isEmpty() && guard++ < 60) {
            if (infoMeasure.measureText(remaining) <= maxWidth) {
                appendLine(lines, kinds, remaining, kind);
                break;
            }
            int end = infoMeasure.breakText(remaining, true, maxWidth, null);
            if (end > 0 && Character.isHighSurrogate(remaining.charAt(end - 1))) end--;
            if (end <= 0) {
                appendLine(lines, kinds, remaining, kind);
                break;
            }
            int space = remaining.lastIndexOf(' ', end);
            if (space > 0) end = space;
            appendLine(lines, kinds, remaining.substring(0, end).trim(), kind);
            remaining = remaining.substring(end).trim();
        }
    }

    private static String findTrailerUrl(JSONObject meta) {
        JSONArray a = meta == null ? null : meta.optJSONArray("trailers");
        if (a != null) {
            for (int i = 0; i < a.length(); i++) {
                JSONObject j = a.optJSONObject(i);
                if (j != null) {
                    String u = safe(j.optString("url"));
                    if (!u.isEmpty()) return u;
                }
            }
        }
        return "";
    }

    private void selectActiveSignalRow() {
        for (int i = 0; i < signalActive.length && i < signalItems.size(); i++) {
            if (signalActive[i]) {
                index = i;
                updateListCounter(index, signalItems.size());
                return;
            }
        }
    }

    private void updateLicenseScrollLabel() {
        int total = LICENSE_TITLES.length;
        int from = Math.min(total, scroll + 1);
        int to = Math.min(total, scroll + LICENSES_VISIBLE);
        scrollLabel = from + " - " + to + " de " + total;
    }

    private void updateListCounter(int idx, int total) {
        if (total <= 0) scrollLabel = "";
        else scrollLabel = (Panels.clamp(idx, total) + 1) + " / " + total;
    }

    static boolean isParentalEnabled(NativeTvController c) {
        if (c == null) return false;
        JSONObject p = c.getPrefs();
        JSONObject par = p == null ? null : p.optJSONObject("parental");
        return par != null && par.optBoolean("enabled", false);
    }

    static boolean hasParentalPin(NativeTvController c) {
        if (c == null) return true;
        JSONObject p = c.getPrefs();
        JSONObject par = p == null ? null : p.optJSONObject("parental");
        return par == null || par.optBoolean("hasPin", true);
    }

    static Set<String> readBlockedCategorySet(NativeTvController c, String kind) {
        Set<String> out = new HashSet<>();
        if (c == null) return out;
        JSONObject p = c.getPrefs();
        JSONObject par = p == null ? null : p.optJSONObject("parental");
        JSONObject bc = par == null ? null : par.optJSONObject("blockedCategories");
        JSONArray arr = bc == null ? null : bc.optJSONArray(kind);
        if (arr != null) {
            for (int i = 0; i < arr.length(); i++) {
                String s = safe(arr.optString(i));
                if (!s.isEmpty()) out.add(s);
            }
        }
        return out;
    }

    static Set<String> readBlockedChannelSet(NativeTvController c) {
        Set<String> out = new HashSet<>();
        if (c == null) return out;
        JSONObject p = c.getPrefs();
        JSONObject par = p == null ? null : p.optJSONObject("parental");
        JSONArray arr = par == null ? null : par.optJSONArray("blockedChannels");
        if (arr != null) {
            for (int i = 0; i < arr.length(); i++) {
                String s = safe(arr.optString(i));
                if (!s.isEmpty()) out.add(s);
            }
        }
        return out;
    }

    static int resolveBufferIdx(NativeTvController c) {
        int ms = 10000;
        if (c != null) {
            JSONObject p = c.getPrefs();
            if (p != null) ms = p.optInt("bufferMs", 10000);
        }
        int best = 1;
        int bestDiff = Integer.MAX_VALUE;
        for (int i = 0; i < BUFFER_MS.length; i++) {
            int d = Math.abs(BUFFER_MS[i] - ms);
            if (d < bestDiff) {
                bestDiff = d;
                best = i;
            }
        }
        return best;
    }

    static String formatServer(JSONObject srv) {
        if (srv == null) return "Portal XUPER TV";
        String url = firstNonEmpty(srv, "url", "host", "server", "name", "portal");
        String proto = safe(srv.optString("server_protocol"));
        String port = safe(srv.optString("port"));
        String tz = safe(srv.optString("timezone"));
        if (url.isEmpty()) {
            return tz.isEmpty() ? "Portal XUPER TV" : "Portal XUPER TV · " + tz;
        }
        String out = (!proto.isEmpty() && !url.contains("://")) ? proto + "://" + url : url;
        if (!port.isEmpty() && !out.endsWith(":" + port) && !"80".equals(port) && !"443".equals(port)) {
            out = out + ":" + port;
        }
        if (!tz.isEmpty()) out = out + " · " + tz;
        return out;
    }

    static int classifyDiag(String diag) {
        if (diag == null || diag.isEmpty()) return 0;
        String low = diag.toLowerCase(Locale.ROOT);
        if (low.contains("disponible") || low.contains("ok") || low.contains("conectado")) return 1;
        if (low.contains("probando") || low.contains("comprobando") || low.contains("…")) return 2;
        if (low.contains("error") || low.contains("no se pudo") || low.contains("fall")) return 3;
        return 0;
    }

    private static String firstNonEmpty(JSONObject j, String... keys) {
        for (int i = 0; i < keys.length; i++) {
            String s = safe(j.optString(keys[i]));
            if (!s.isEmpty()) return s;
        }
        return "";
    }

    private static String safe(String s) {
        return s == null ? "" : s.trim();
    }
}
