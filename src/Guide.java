package com.xupertv.plus.tv;

import java.io.BufferedInputStream;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FilterInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.PushbackInputStream;
import java.io.Writer;
import java.net.HttpURLConnection;
import java.net.URL;
import java.text.Normalizer;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.zip.GZIPInputStream;
import javax.xml.parsers.SAXParserFactory;
import org.xml.sax.Attributes;
import org.xml.sax.helpers.DefaultHandler;

public final class Guide {
    public static final long H = 3600000L;
    static final long WINDOW_AHEAD_MS = 26L * H;
    static final long CACHE_TTL_MS = 3L * H;
    static final int MAX_XML_BYTES = 8 * 1024 * 1024;
    static final int MAX_GZ_BYTES = 4 * 1024 * 1024;
    static final int HEADER_PEEK_BYTES = 8192;
    static final String SOURCE_URL = "https://epgshare01.online/epgshare01/epg_ripper_DO1.xml.gz";
    static final String CACHE_FILE = "epg_do.xml.gz";
    static final String META_FILE = "epg_do.meta";

    static volatile File defaultCacheDir;

    public static class Show {
        public String title;
        public long start;
        public long end;

        public Show(String title, long start, long end) {
            this.title = title;
            this.start = start;
            this.end = end;
        }
    }

    static final class Meta {
        long timestamp;
        String etag = "";
        String lastModified = "";
    }

    static final class LimitedInputStream extends FilterInputStream {
        private final int limit;
        private int readBytes;

        LimitedInputStream(InputStream in, int limit) {
            super(in);
            this.limit = limit;
        }

        @Override
        public int read() throws IOException {
            int b = super.read();
            if (b != -1 && ++readBytes > limit) throw new IOException("XML limit exceeded");
            return b;
        }

        @Override
        public int read(byte[] b, int off, int len) throws IOException {
            int n = super.read(b, off, len);
            if (n > 0) {
                readBytes += n;
                if (readBytes > limit) throw new IOException("XML limit exceeded");
            }
            return n;
        }
    }

    public final Map<String, List<Show>> slots = new HashMap<>();

    public Guide() {}

    public static void init(File cacheDir) {
        if (cacheDir != null && defaultCacheDir == null) defaultCacheDir = cacheDir;
    }

    static String norm(String s) {
        if (s == null) return "";
        return Normalizer.normalize(s, Normalizer.Form.NFD)
            .replaceAll("\\p{M}", "")
            .toLowerCase(Locale.ROOT)
            .replaceAll("[^a-z0-9]", "");
    }

    static String source(String s) {
        if (s == null) return "";
        s = s.replace(".(República.Dominicana).do", "")
            .replaceFirst("^Canal\\.", "")
            .replaceFirst("\\.do$", "");
        s = norm(s);
        if (s.contains("teleantillas")) return "teleantillas";
        if (s.contains("digitalquince")) return "digital15";
        if (s.contains("telemicro")) return "telemicro";
        if (s.contains("antenalatina")) return "antena7";
        if (s.contains("colorvision")) return "colorvision";
        if (s.contains("telecentro")) return "telecentro";
        if (s.contains("teleuniverso")) return "teleuniverso";
        if (s.startsWith("37de")) return "cdn";
        return s;
    }

    public static String channel(String s) {
        if (s == null) return "";
        s = s.replaceFirst("(?i)^(RD|DO)\\s*[:| -]+\\s*", "")
            .replaceFirst("(?i)^FF ", "")
            .replaceFirst("(?i)\\s+(FHD|HD|SD|4K)$", "");
        s = norm(s);
        if (s.equals("telesistema")) return "telesistema11";
        if (s.equals("cdn37")) return "cdn";
        if (s.equals("colorvision9")) return "colorvision";
        if (s.equals("teleuniverso29")) return "teleuniverso";
        if (s.equals("antena7hd")) return "antena7";
        return s;
    }

    public static Guide download() throws Exception {
        return download(defaultCacheDir);
    }

    public static Guide download(File cacheDir) throws Exception {
        return download(cacheDir != null ? cacheDir : defaultCacheDir, SOURCE_URL, System.currentTimeMillis());
    }

    static Guide download(File cacheDir, String urlStr, long now) throws Exception {
        if (cacheDir == null) {
            return fetchDirect(urlStr, now);
        }
        File gzFile = new File(cacheDir, CACHE_FILE);
        File metaFile = new File(cacheDir, META_FILE);
        Meta meta = readMeta(metaFile);

        if (gzFile.isFile() && gzFile.length() > 0 && meta.timestamp > 0 && now >= meta.timestamp && now - meta.timestamp < CACHE_TTL_MS) {
            try {
                return parseGzipFile(gzFile, now);
            } catch (Exception ignored) {
                gzFile.delete();
                metaFile.delete();
                meta = new Meta();
            }
        }

        HttpURLConnection conn = null;
        File tmpFile = new File(cacheDir, CACHE_FILE + ".tmp");
        try {
            conn = (HttpURLConnection) new URL(urlStr).openConnection();
            conn.setConnectTimeout(6000);
            conn.setReadTimeout(8000);
            boolean hasCache = gzFile.isFile() && gzFile.length() > 0;
            if (hasCache) {
                if (!meta.etag.isEmpty()) conn.setRequestProperty("If-None-Match", meta.etag);
                if (!meta.lastModified.isEmpty()) conn.setRequestProperty("If-Modified-Since", meta.lastModified);
            }
            int code = conn.getResponseCode();
            if (code == HttpURLConnection.HTTP_NOT_MODIFIED && hasCache) {
                Guide cached = parseGzipFile(gzFile, now);
                meta.timestamp = now;
                String newEtag = conn.getHeaderField("ETag");
                String newLastMod = conn.getHeaderField("Last-Modified");
                if (newEtag != null && !newEtag.isEmpty()) meta.etag = newEtag;
                if (newLastMod != null && !newLastMod.isEmpty()) meta.lastModified = newLastMod;
                writeMeta(metaFile, meta);
                return cached;
            }
            if (code != HttpURLConnection.HTTP_OK) {
                throw new IOException("HTTP " + code);
            }
            if (!cacheDir.exists()) cacheDir.mkdirs();
            try (InputStream in = conn.getInputStream(); FileOutputStream out = new FileOutputStream(tmpFile)) {
                byte[] buf = new byte[8192];
                int total = 0;
                int n;
                while ((n = in.read(buf)) > 0) {
                    total += n;
                    if (total > MAX_GZ_BYTES) throw new IOException("GZIP limit exceeded");
                    out.write(buf, 0, n);
                }
            }
            Guide parsed = parseGzipFile(tmpFile, now);
            replaceFile(tmpFile, gzFile);
            meta.timestamp = now;
            String etag = conn.getHeaderField("ETag");
            String lastMod = conn.getHeaderField("Last-Modified");
            meta.etag = etag == null ? "" : etag;
            meta.lastModified = lastMod == null ? "" : lastMod;
            writeMeta(metaFile, meta);
            return parsed;
        } catch (Exception ex) {
            tmpFile.delete();
            if (gzFile.isFile() && gzFile.length() > 0) {
                try {
                    return parseGzipFile(gzFile, now);
                } catch (Exception ignored) {
                }
            }
            throw ex;
        } finally {
            if (conn != null) conn.disconnect();
        }
    }

    static Guide fetchDirect(String urlStr, long now) throws Exception {
        HttpURLConnection conn = (HttpURLConnection) new URL(urlStr).openConnection();
        conn.setConnectTimeout(6000);
        conn.setReadTimeout(8000);
        try {
            if (conn.getResponseCode() != HttpURLConnection.HTTP_OK) {
                throw new IOException("HTTP " + conn.getResponseCode());
            }
            try (InputStream gz = new GZIPInputStream(new BufferedInputStream(conn.getInputStream(), 8192))) {
                return parseValidatedStream(gz, now);
            }
        } finally {
            conn.disconnect();
        }
    }

    static Guide parseGzipFile(File file, long now) throws Exception {
        try (InputStream gz = new GZIPInputStream(new BufferedInputStream(new FileInputStream(file), 8192))) {
            return parseValidatedStream(gz, now);
        }
    }

    static Guide parseValidatedStream(InputStream xmlStream, long now) throws Exception {
        PushbackInputStream pb = new PushbackInputStream(new LimitedInputStream(xmlStream, MAX_XML_BYTES), HEADER_PEEK_BYTES);
        byte[] head = new byte[HEADER_PEEK_BYTES];
        int filled = 0;
        while (filled < HEADER_PEEK_BYTES) {
            int n = pb.read(head, filled, HEADER_PEEK_BYTES - filled);
            if (n <= 0) break;
            filled += n;
        }
        if (filled <= 0) throw new IOException("Empty XML");
        String prefix = new String(head, 0, filled, "UTF-8");
        if (prefix.contains("<!DOCTYPE") || !prefix.contains("<tv ")) {
            throw new IOException("Invalid XMLTV header");
        }
        pb.unread(head, 0, filled);
        return parse(pb, now);
    }

    static Guide parse(InputStream in, final long now) throws Exception {
        final Guide g = new Guide();
        SAXParserFactory factory = SAXParserFactory.newInstance();
        factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
        factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
        factory.newSAXParser().parse(in, new DefaultHandler() {
            final SimpleDateFormat df = new SimpleDateFormat("yyyyMMddHHmmss Z", Locale.US);
            String key;
            StringBuilder text;
            long a;
            long b;

            @Override
            public void startElement(String uri, String localName, String qName, Attributes attrs) {
                if ("programme".equals(qName)) {
                    key = null;
                    text = null;
                    try {
                        String startStr = attrs.getValue("start");
                        String stopStr = attrs.getValue("stop");
                        if (startStr == null || stopStr == null) return;
                        a = df.parse(startStr).getTime();
                        b = df.parse(stopStr).getTime();
                        if (b > now - H && a < now + WINDOW_AHEAD_MS && b > a) {
                            key = source(attrs.getValue("channel"));
                        }
                    } catch (Exception ignored) {
                    }
                } else if ("title".equals(qName) && key != null) {
                    text = new StringBuilder();
                }
            }

            @Override
            public void characters(char[] ch, int start, int length) {
                if (text != null && text.length() < 256) {
                    int take = Math.min(length, 256 - text.length());
                    if (take > 0) text.append(ch, start, take);
                }
            }

            @Override
            public void endElement(String uri, String localName, String qName) {
                if ("title".equals(qName) && text != null && key != null) {
                    List<Show> list = g.slots.get(key);
                    if (list == null) {
                        list = new ArrayList<>();
                        g.slots.put(key, list);
                    }
                    list.add(new Show(text.toString().trim(), a, b));
                    text = null;
                    key = null;
                }
            }
        });
        return g;
    }

    static Meta readMeta(File file) {
        Meta meta = new Meta();
        if (!file.isFile()) return meta;
        try (BufferedReader r = new BufferedReader(new InputStreamReader(new FileInputStream(file), "UTF-8"))) {
            String line;
            while ((line = r.readLine()) != null) {
                int eq = line.indexOf('=');
                if (eq <= 0) continue;
                String k = line.substring(0, eq);
                String v = line.substring(eq + 1);
                if ("ts".equals(k)) {
                    meta.timestamp = Long.parseLong(v);
                } else if ("etag".equals(k)) {
                    meta.etag = v;
                } else if ("lastModified".equals(k)) {
                    meta.lastModified = v;
                }
            }
        } catch (Exception ignored) {
        }
        return meta;
    }

    static void writeMeta(File file, Meta meta) {
        File tmp = new File(file.getParentFile(), file.getName() + ".tmp");
        try {
            try (Writer w = new OutputStreamWriter(new FileOutputStream(tmp), "UTF-8")) {
                w.write("ts=" + meta.timestamp + "\n");
                w.write("etag=" + sanitizeMeta(meta.etag) + "\n");
                w.write("lastModified=" + sanitizeMeta(meta.lastModified) + "\n");
            }
            replaceFile(tmp, file);
        } catch (Exception ignored) {
            tmp.delete();
        }
    }

    static String sanitizeMeta(String s) {
        if (s == null) return "";
        return s.replace('\r', ' ').replace('\n', ' ').trim();
    }

    static void replaceFile(File tmp, File target) throws IOException {
        if (!tmp.renameTo(target)) {
            if (target.exists()) target.delete();
            if (!tmp.renameTo(target)) {
                tmp.delete();
                throw new IOException("Cannot replace " + target.getName());
            }
        }
    }
}
