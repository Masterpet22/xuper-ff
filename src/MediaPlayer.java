package org.videolan.libvlc;

// Declaración de compilación para LibVLC del APK base. Se excluye del DEX final.
public class MediaPlayer {
    public interface EventListener {}
    public native void setEventListener(EventListener listener);
    public native int setVolume(int volume);
    public native void pause();
    public native void stop();
    public native void detachViews();
    public native void release();
    public native boolean isSeekable();
    public native long setTime(long time);
}
