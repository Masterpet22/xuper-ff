package com.xupertv.plus.tv;

import java.util.Locale;

public final class Timeline {
    Timeline() {}

    static int step(long holdMs) {
        if (holdMs >= 6000L) return 600;
        if (holdMs >= 4000L) return 300;
        if (holdMs >= 2000L) return 60;
        if (holdMs >= 1000L) return 30;
        return 10;
    }

    static int move(int current, int dir, long holdMs, int duration) {
        int maxSec = Math.max(0, duration - 1);
        int next = current + dir * step(holdMs);
        return Math.max(0, Math.min(maxSec, next));
    }

    static String time(int seconds) {
        int s = Math.max(0, seconds);
        return String.format(Locale.US, "%02d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60);
    }

    static int adjust(int seconds, int column, int delta, int duration) {
        int unit = column == 0 ? 3600 : column == 1 ? 60 : 1;
        int mod = column == 0 ? Math.max(1, (Math.max(1, duration) - 1) / 3600 + 1) : 60;
        int digit = (seconds / unit) % mod;
        int nextDigit = (digit + delta + mod) % mod;
        return seconds + (nextDigit - digit) * unit;
    }
}
