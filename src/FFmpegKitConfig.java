package com.arthenica.ffmpegkit;

// Declaración de compilación para FFmpegKit del APK base. Se excluye del DEX final.
public class FFmpegKitConfig {
    public static native void ffmpegExecute(FFmpegSession session);
}
