package rd;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.StringReader;
import java.io.Writer;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.json.JSONArray;
import org.json.JSONObject;

public final class Feeds {
    static final String SOURCE_URL = "https://iptv-org.github.io/iptv/countries/do.m3u";
    static final String CACHE_FILE = "rd_feeds.m3u";
    static final long SUCCESS_TTL_MS = 12L * 60L * 60L * 1000L;
    static final long[] BACKOFF_MS = { 2L * 60L * 1000L, 5L * 60L * 1000L, 15L * 60L * 1000L };
    static final int MAX_BYTES = 0x7d000;

    static final Map<String, String> urls = new ConcurrentHashMap<>();
    static final Map<String, String> seeds = new LinkedHashMap<>();
    static final List<String> rows = new ArrayList<>();

    static long next;
    static long lastNetworkSuccess;
    static boolean refreshing;
    static int failures;
    static File cacheDir;
    static boolean cacheLoaded;

    static {
        String[][] items = Data.list();
        if (items != null) {
            for (String[] row : items) {
                if (row == null || row.length < 5) continue;
                String id = row[0];
                urls.put(id, row[2]);
                seeds.put(row[3], id);
                try {
                    String json = new JSONObject()
                        .put("stream_id", id)
                        .put("name", "RD: FF " + row[1])
                        .put("category_id", "79147")
                        .put("stream_icon", row[4])
                        .put("container_extension", "m3u8")
                        .put("xuper_id", "ffrd" + id)
                        .toString();
                    rows.add(json);
                } catch (Exception ignored) {
                }
            }
        }
    }

    public Feeds() {}

    public static void init(final File dir) {
        if (dir == null) return;
        boolean load = false;
        synchronized (Feeds.class) {
            if (cacheDir == null) cacheDir = dir;
            if (!cacheLoaded) {
                cacheLoaded = true;
                load = true;
            }
        }
        if (load) {
            new Thread(new Runnable() {
                @Override
                public void run() {
                    loadCache(dir);
                }
            }, "FF-RD-Cache").start();
        }
    }

    public static void mergeKind(String kind, JSONArray arr) {
        if ("live".equals(kind)) merge(arr);
    }

    public static void merge(JSONArray arr) {
        if (arr == null) return;
        HashSet<String> existing = new HashSet<>();
        for (int i = 0; i < arr.length(); i++) {
            JSONObject obj = arr.optJSONObject(i);
            if (obj != null) existing.add(obj.optString("stream_id"));
        }
        for (String row : rows) {
            try {
                JSONObject obj = new JSONObject(row);
                if (existing.add(obj.optString("stream_id"))) arr.put(obj);
            } catch (Exception ignored) {
            }
        }
        refresh();
    }

    public static String url(String kind, String streamId) {
        if (!"live".equals(kind) || streamId == null || !streamId.startsWith("87871")) return null;
        refresh();
        return urls.get(streamId);
    }

    static synchronized void refresh() {
        long now = System.currentTimeMillis();
        if (refreshing || now < next) return;
        refreshing = true;
        new Thread(new Runnable() {
            @Override
            public void run() {
                boolean ok = false;
                try {
                    ok = fetchAndUpdate();
                } catch (Exception ignored) {
                } finally {
                    finishRefresh(ok, System.currentTimeMillis());
                }
            }
        }, "FF-RD").start();
    }

    static synchronized void finishRefresh(boolean ok, long now) {
        refreshing = false;
        if (ok) {
            failures = 0;
            lastNetworkSuccess = now;
            next = now + SUCCESS_TTL_MS;
        } else {
            long delay = BACKOFF_MS[Math.min(failures, BACKOFF_MS.length - 1)];
            failures++;
            next = now + delay;
        }
    }

    static boolean fetchAndUpdate() {
        HttpURLConnection conn = null;
        try {
            conn = (HttpURLConnection) new URL(SOURCE_URL).openConnection();
            conn.setConnectTimeout(6000);
            conn.setReadTimeout(8000);
            conn.setInstanceFollowRedirects(false);
            if (conn.getResponseCode() != 200) return false;
            String body;
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream(), "UTF-8"))) {
                body = readLimited(reader);
            }
            if (body.isEmpty() || !body.contains("#EXTINF:")) return false;
            update(new BufferedReader(new StringReader(body)));
            File dir;
            synchronized (Feeds.class) {
                dir = cacheDir;
            }
            if (dir != null) saveCache(dir, body);
            return true;
        } catch (Exception ignored) {
            return false;
        } finally {
            if (conn != null) conn.disconnect();
        }
    }

    static String readLimited(BufferedReader reader) throws Exception {
        StringBuilder sb = new StringBuilder();
        String line;
        int total = 0;
        while ((line = reader.readLine()) != null) {
            int add = line.length() + 1;
            if (total + add >= MAX_BYTES) break;
            sb.append(line).append('\n');
            total += add;
        }
        return sb.toString();
    }

    static void loadCache(File dir) {
        File file = new File(dir, CACHE_FILE);
        if (!file.isFile()) return;
        long len = file.length();
        if (len <= 0 || len >= MAX_BYTES) return;
        long modified = file.lastModified();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            update(reader);
            long now = System.currentTimeMillis();
            synchronized (Feeds.class) {
                if (lastNetworkSuccess == 0 && modified > 0 && now >= modified && now - modified < SUCCESS_TTL_MS) {
                    long candidate = modified + SUCCESS_TTL_MS;
                    if (candidate > next) next = candidate;
                }
            }
        } catch (Exception ignored) {
        }
    }

    static void saveCache(File dir, String body) {
        File tmp = new File(dir, CACHE_FILE + ".tmp");
        File target = new File(dir, CACHE_FILE);
        try {
            if (!dir.exists()) dir.mkdirs();
            try (Writer w = new OutputStreamWriter(new FileOutputStream(tmp), "UTF-8")) {
                w.write(body);
            }
            if (!tmp.renameTo(target)) {
                if (target.exists()) target.delete();
                if (!tmp.renameTo(target)) tmp.delete();
            }
        } catch (Exception ignored) {
            tmp.delete();
        }
    }

    static void update(BufferedReader reader) throws Exception {
        String currentId = null;
        int total = 0;
        String line;
        while ((line = reader.readLine()) != null) {
            total += line.length() + 1;
            if (total >= MAX_BYTES) break;
            if (line.startsWith("#EXTINF:")) {
                int idx = line.indexOf("tvg-id=\"");
                int start = idx + 8;
                int end = idx >= 0 ? line.indexOf('"', start) : -1;
                if (idx >= 0 && end > start && !line.contains("http-") && !line.contains("Geo-blocked")) {
                    currentId = seeds.get(line.substring(start, end));
                } else {
                    currentId = null;
                }
            } else if (currentId != null) {
                if (line.startsWith("https://") && line.endsWith(".m3u8") && line.length() < 512) {
                    try {
                        String existing = urls.get(currentId);
                        if (existing != null) {
                            URI seedUri = new URI(existing);
                            URI nextUri = new URI(line);
                            String seedAuth = seedUri.getRawAuthority();
                            String nextAuth = nextUri.getRawAuthority();
                            if (seedAuth != null && seedAuth.equals(nextAuth)
                                && nextUri.getUserInfo() == null
                                && nextUri.getQuery() == null
                                && nextUri.getFragment() == null) {
                                urls.put(currentId, line);
                            }
                        }
                    } catch (Exception ignored) {
                    }
                }
                currentId = null;
            }
        }
    }
}
