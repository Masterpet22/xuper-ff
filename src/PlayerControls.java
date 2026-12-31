package com.xupertv.plus.tv;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

/**
 * Lógica pura y reutilizable para los controles rápidos del mando en reproducción:
 * - Zapping rápido en TV en vivo y consulta del programa actual en Guide.
 * - Acciones del menú rápido del HUD (Calidad Auto/720p, Vídeo Fluido/Compatible, Audio, Subtítulos).
 * - Resolución del siguiente episodio en series y detección del aviso de cierre de episodio.
 */
public final class PlayerControls {
    public static final int ACT_PAUSE = 0;
    public static final int ACT_AUDIO = 1;
    public static final int ACT_SUBTITLE = 2;
    public static final int ACT_QUALITY = 3;
    public static final int ACT_VIDEO_MODE = 4;
    public static final int ACT_NEXT_EPISODE = 5;
    public static final int ACT_RECORD = 6;

    public static final int QUALITY_AUTO = Integer.MAX_VALUE;
    public static final int QUALITY_720P = 720;
    public static final long ZAP_DEBOUNCE_MS = 250L;
    public static final double MIN_EPISODE_DURATION_SEC = 300.0;
    public static final double NEXT_PROMPT_WINDOW_SEC = 45.0;
    public static final int MAX_ZAP_CHANNELS = 250;

    private PlayerControls() {}

    public static boolean isLiveItem(TvItem item) {
        return item != null && "live".equals(item.getKind());
    }

    public static boolean isEpisodeItem(TvItem item) {
        if (item == null) return false;
        if (item.getEpisode()) return true;
        String kind = item.getKind();
        return "episode".equals(kind) || "series".equals(kind);
    }

    public static boolean allowZap(long nowMs, long lastZapMs) {
        return lastZapMs <= 0L || nowMs - lastZapMs >= ZAP_DEBOUNCE_MS;
    }

    /**
     * Combina listas candidatas de canales en vivo sin duplicados por clave y con límite acotado.
     */
    public static List<TvItem> mergeZapChannels(
            TvItem current,
            List<TvItem> primary,
            List<TvItem> rdChannels,
            List<TvItem> favorites,
            List<TvItem> recent) {
        List<TvItem> out = new ArrayList<>();
        Set<String> seen = new HashSet<>();
        addLiveCandidates(out, seen, primary);
        addLiveCandidates(out, seen, rdChannels);
        addLiveCandidates(out, seen, favorites);
        addLiveCandidates(out, seen, recent);
        if (isLiveItem(current)) {
            String key = safeKey(current);
            if (!key.isEmpty() && seen.add(key)) {
                out.add(0, current);
            }
        }
        return out;
    }

    private static void addLiveCandidates(List<TvItem> out, Set<String> seen, List<TvItem> src) {
        if (src == null) return;
        for (int i = 0; i < src.size() && out.size() < MAX_ZAP_CHANNELS; i++) {
            TvItem item = src.get(i);
            if (!isLiveItem(item)) continue;
            String key = safeKey(item);
            if (key.isEmpty() || !seen.add(key)) continue;
            out.add(item);
        }
    }

    public static int findChannelIndex(List<TvItem> channels, TvItem current) {
        if (channels == null || channels.isEmpty() || current == null) return -1;
        String targetKey = safeKey(current);
        String targetId = safe(current.getId());
        for (int i = 0; i < channels.size(); i++) {
            TvItem item = channels.get(i);
            if (item == null) continue;
            if (!targetKey.isEmpty() && targetKey.equals(safeKey(item))) return i;
            if (!targetId.isEmpty() && targetId.equals(safe(item.getId()))) return i;
        }
        return -1;
    }

    /**
     * Devuelve el canal siguiente (delta > 0) o anterior (delta < 0) de forma circular.
     */
    public static TvItem stepChannel(List<TvItem> channels, TvItem current, int delta) {
        if (channels == null || channels.size() < 2 || delta == 0) return null;
        int idx = findChannelIndex(channels, current);
        int size = channels.size();
        int step = delta > 0 ? 1 : -1;
        int nextIdx;
        if (idx < 0) {
            nextIdx = step > 0 ? 0 : size - 1;
        } else {
            nextIdx = (idx + step + size) % size;
        }
        return channels.get(nextIdx);
    }

    /**
     * Busca el programa actual en emisión dentro de Guide para el canal indicado.
     */
    public static Guide.Show currentShow(Guide guide, TvItem channel, long nowMs) {
        if (guide == null || guide.slots == null || channel == null) return null;
        String key = Guide.channel(channel.getName());
        if (key == null || key.isEmpty()) return null;
        List<Guide.Show> list = guide.slots.get(key);
        if (list == null || list.isEmpty()) return null;
        for (int i = 0; i < list.size(); i++) {
            Guide.Show show = list.get(i);
            if (show != null && show.start <= nowMs && nowMs < show.end) {
                return show;
            }
        }
        return null;
    }

    public static boolean isQualityLimited(int qualityHeight) {
        return qualityHeight > 0 && qualityHeight <= QUALITY_720P;
    }

    public static int nextQualityHeight(int currentHeight) {
        return isQualityLimited(currentHeight) ? QUALITY_AUTO : QUALITY_720P;
    }

    public static String qualityLabel(int qualityHeight) {
        return isQualityLimited(qualityHeight) ? "Calidad: 720p" : "Calidad: Auto";
    }

    public static boolean isCompatibleMode(String renderMode) {
        return "compatible".equals(renderMode);
    }

    public static String nextRenderMode(String currentMode) {
        return isCompatibleMode(currentMode) ? "smooth" : "compatible";
    }

    public static String videoModeLabel(String renderMode) {
        return isCompatibleMode(renderMode) ? "Vídeo: VLC" : "Vídeo: Fluido";
    }

    /**
     * Lista ordenada de acciones del HUD individual según si existe siguiente episodio.
     */
    public static int[] singleHudActions(boolean hasNextEpisode) {
        return singleHudActions(hasNextEpisode, false);
    }

    /**
     * Lista ordenada de acciones del HUD individual (incluyendo Grabar en TV en vivo).
     */
    public static int[] singleHudActions(boolean hasNextEpisode, boolean isLive) {
        if (isLive) {
            return new int[] {
                ACT_PAUSE, ACT_AUDIO, ACT_SUBTITLE, ACT_QUALITY, ACT_VIDEO_MODE, ACT_RECORD
            };
        }
        if (hasNextEpisode) {
            return new int[] {
                ACT_PAUSE, ACT_AUDIO, ACT_SUBTITLE, ACT_QUALITY, ACT_VIDEO_MODE, ACT_NEXT_EPISODE
            };
        }
        return new int[] {
            ACT_PAUSE, ACT_AUDIO, ACT_SUBTITLE, ACT_QUALITY, ACT_VIDEO_MODE
        };
    }

    public static String singleHudLabel(int action, boolean paused, int qualityHeight, String renderMode) {
        switch (action) {
            case ACT_PAUSE:
                return paused ? "Reanudar" : "Pausar";
            case ACT_AUDIO:
                return "Audio";
            case ACT_SUBTITLE:
                return "Subtítulos";
            case ACT_QUALITY:
                return qualityLabel(qualityHeight);
            case ACT_VIDEO_MODE:
                return videoModeLabel(renderMode);
            case ACT_NEXT_EPISODE:
                return "Siguiente ep.";
            case ACT_RECORD:
                return "Grabar";
            default:
                return "";
        }
    }

    /**
     * Resuelve el siguiente episodio disponible para una serie a partir de la lista actual.
     */
    public static TvItem nextEpisode(TvItem current, List<TvItem> episodes) {
        if (!isEpisodeItem(current) || episodes == null || episodes.size() < 2) return null;
        String curKey = safeKey(current);
        String curId = safe(current.getId());
        int curSeason = current.getSeason();
        int curNum = current.getNumber();
        int idx = -1;
        for (int i = 0; i < episodes.size(); i++) {
            TvItem ep = episodes.get(i);
            if (ep == null) continue;
            if (!curKey.isEmpty() && curKey.equals(safeKey(ep))) {
                idx = i;
                break;
            }
            if (!curId.isEmpty() && curId.equals(safe(ep.getId()))) {
                idx = i;
                break;
            }
            if (curSeason > 0 && curNum > 0 && ep.getSeason() == curSeason && ep.getNumber() == curNum) {
                idx = i;
                break;
            }
        }
        if (idx < 0 || idx + 1 >= episodes.size()) return null;
        TvItem next = episodes.get(idx + 1);
        if (next == null) return null;
        if (!curKey.isEmpty() && curKey.equals(safeKey(next))) return null;
        return next;
    }

    /**
     * Determina si debe mostrarse el aviso discreto de siguiente episodio al final del capítulo.
     */
    public static boolean shouldShowNextPrompt(
            TvItem current,
            TvItem next,
            double positionSec,
            double durationSec,
            String playbackState,
            int nativeNextSeconds,
            boolean dismissed) {
        if (current == null || next == null || dismissed) return false;
        if (nativeNextSeconds > 0) return false;
        if (!"playing".equals(playbackState)) return false;
        if (durationSec < MIN_EPISODE_DURATION_SEC || positionSec <= 0.0) return false;
        double remaining = durationSec - positionSec;
        return remaining >= 1.0 && remaining <= NEXT_PROMPT_WINDOW_SEC;
    }

    public static String formatEpisodeLabel(TvItem ep) {
        if (ep == null) return "";
        int s = ep.getSeason();
        int n = ep.getNumber();
        String name = safe(ep.getName()).trim();
        if (s > 0 && n > 0) {
            String code = String.format(Locale.US, "T%d·E%02d", s, n);
            return name.isEmpty() ? code : code + " " + name;
        }
        return name.isEmpty() ? "Siguiente episodio" : name;
    }

    private static String safeKey(TvItem item) {
        return item == null ? "" : safe(item.getKey());
    }

    private static String safe(String s) {
        return s == null ? "" : s;
    }
}
