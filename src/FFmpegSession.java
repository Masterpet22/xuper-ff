package com.arthenica.ffmpegkit;

// Declaración de compilación para FFmpegKit del APK base. Se excluye del DEX final.
public class FFmpegSession {
    public static native FFmpegSession create(String[] arguments);
    public native long getSessionId();
}
