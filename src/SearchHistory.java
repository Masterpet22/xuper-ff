package com.xupertv.plus.tv;

import android.content.Context;
import android.content.SharedPreferences;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import org.json.JSONArray;

public final class SearchHistory {
    static final String PREFS = "ff_ui";
    static final String KEY = "recent_searches";
    static final int MAX_ITEMS = 8;
    static final int MAX_LEN = 42;

    private SearchHistory() {}

    public static String normalize(String query) {
        if (query == null) return "";
        String clean = query.trim().replaceAll("\\s+", " ");
        if (clean.length() > MAX_LEN) clean = clean.substring(0, MAX_LEN).trim();
        return clean.length() < 2 ? "" : clean;
    }

    public static List<String> parse(String raw) {
        if (raw == null || raw.isEmpty()) return Collections.emptyList();
        List<String> out = new ArrayList<>();
        try {
            JSONArray arr = new JSONArray(raw);
            for (int i = 0; i < arr.length() && out.size() < MAX_ITEMS; i++) {
                String item = normalize(arr.optString(i));
                if (!item.isEmpty() && !containsIgnoreCase(out, item)) {
                    out.add(item);
                }
            }
        } catch (Exception ignored) {
        }
        return out;
    }

    public static String serialize(List<String> items) {
        JSONArray arr = new JSONArray();
        if (items != null) {
            for (String s : items) {
                String norm = normalize(s);
                if (!norm.isEmpty()) arr.put(norm);
                if (arr.length() >= MAX_ITEMS) break;
            }
        }
        return arr.toString();
    }

    public static List<String> insert(List<String> current, String query) {
        String norm = normalize(query);
        List<String> out = new ArrayList<>();
        if (!norm.isEmpty()) out.add(norm);
        if (current != null) {
            for (String s : current) {
                String item = normalize(s);
                if (item.isEmpty()) continue;
                if (!norm.isEmpty() && item.equalsIgnoreCase(norm)) continue;
                if (!containsIgnoreCase(out, item)) out.add(item);
                if (out.size() >= MAX_ITEMS) break;
            }
        }
        return out;
    }

    public static List<String> removeItem(List<String> current, String query) {
        String target = normalize(query);
        List<String> out = new ArrayList<>();
        if (current != null) {
            for (String s : current) {
                String item = normalize(s);
                if (item.isEmpty()) continue;
                if (!target.isEmpty() && item.equalsIgnoreCase(target)) continue;
                out.add(item);
            }
        }
        return out;
    }

    private static boolean containsIgnoreCase(List<String> list, String value) {
        String low = value.toLowerCase(Locale.ROOT);
        for (String s : list) {
            if (s.toLowerCase(Locale.ROOT).equals(low)) return true;
        }
        return false;
    }

    public static List<String> load(Context ctx) {
        if (ctx == null) return Collections.emptyList();
        try {
            SharedPreferences sp = ctx.getSharedPreferences(PREFS, 0);
            if (sp == null) return Collections.emptyList();
            return parse(sp.getString(KEY, ""));
        } catch (Exception ignored) {
            return Collections.emptyList();
        }
    }

    public static List<String> add(Context ctx, String query) {
        List<String> next = insert(load(ctx), query);
        save(ctx, next);
        return next;
    }

    public static List<String> remove(Context ctx, String query) {
        List<String> next = removeItem(load(ctx), query);
        save(ctx, next);
        return next;
    }

    public static void clear(Context ctx) {
        save(ctx, Collections.<String>emptyList());
    }

    private static void save(Context ctx, List<String> items) {
        if (ctx == null) return;
        try {
            SharedPreferences sp = ctx.getSharedPreferences(PREFS, 0);
            if (sp == null) return;
            sp.edit().putString(KEY, serialize(items)).apply();
        } catch (Exception ignored) {
        }
    }
}
