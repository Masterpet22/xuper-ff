#!/usr/bin/env python3
"""Aplica parches mínimos y verificables a MainActivity$NativeSlot.smali.

Corrige:
1. Incidencia #2: en releasePlayers(), detiene LibVLC (MediaCodec) antes de desconectar
   y destruir la SurfaceView mediante PlayerFix.releaseVlc(...).
2. Incidencia #3: en recover(), mide el tiempo de buffering/connecting respecto a lastAt
   (último cuadro/actividad) en lugar de started (inicio absoluto), refresca lastAt al
   reanudar o buscar, ejecuta seek directo en LibVLC cuando está disponible y preserva
   seekTarget en fallback().
"""
from pathlib import Path
import sys

DEFAULT_TARGET = (
    Path(__file__).resolve().parent.parent
    / "build"
    / "base"
    / "smali"
    / "com"
    / "xupertv"
    / "plus"
    / "tv"
    / "MainActivity$NativeSlot.smali"
)


def replace_exact(text: str, old: str, new: str, label: str) -> str:
    count = text.count(old)
    if count != 1:
        raise RuntimeError(
            f"[patch_native_slot] '{label}' esperaba 1 coincidencia y encontró {count}"
        )
    return text.replace(old, new, 1)


def patch_smali(text: str) -> str:
    # 1. releasePlayers(): delegar cierre seguro de LibVLC + viewport a PlayerFix.releaseVlc
    old_release = """    iget-object v2, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->player:Lorg/videolan/libvlc/MediaPlayer;

    .line 27
    .line 28
    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->player:Lorg/videolan/libvlc/MediaPlayer;

    .line 29
    .line 30
    iget-object v3, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->media:Lorg/videolan/libvlc/Media;

    .line 31
    .line 32
    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->media:Lorg/videolan/libvlc/Media;

    .line 33
    .line 34
    iget-object v4, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->engine:Lorg/videolan/libvlc/LibVLC;

    .line 35
    .line 36
    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->engine:Lorg/videolan/libvlc/LibVLC;

    .line 37
    .line 38
    if-eqz v2, :cond_1

    .line 39
    .line 40
    invoke-virtual {v2, v0}, Lorg/videolan/libvlc/MediaPlayer;->setEventListener(Lorg/videolan/libvlc/MediaPlayer$EventListener;)V

    .line 41
    .line 42
    .line 43
    :try_start_1
    invoke-virtual {v2, v1}, Lorg/videolan/libvlc/MediaPlayer;->setVolume(I)I

    .line 44
    .line 45
    .line 46
    invoke-virtual {v2}, Lorg/videolan/libvlc/MediaPlayer;->detachViews()V
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_1

    .line 47
    .line 48
    .line 49
    :catch_1
    :cond_1
    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->view:Lorg/videolan/libvlc/util/VLCVideoLayout;

    .line 50
    .line 51
    iget-object v1, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->viewport:Landroid/widget/FrameLayout;

    .line 52
    .line 53
    if-eqz v1, :cond_2

    .line 54
    .line 55
    iget-object v5, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->this$0:Lcom/xupertv/plus/tv/MainActivity;

    .line 56
    .line 57
    iget-object v5, v5, Lcom/xupertv/plus/tv/MainActivity;->root:Landroid/widget/FrameLayout;

    .line 58
    .line 59
    invoke-virtual {v5, v1}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    .line 60
    .line 61
    .line 62
    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->viewport:Landroid/widget/FrameLayout;

    .line 63
    .line 64
    :cond_2
    if-nez v2, :cond_3

    .line 65
    .line 66
    if-nez v3, :cond_3

    .line 67
    .line 68
    if-eqz v4, :cond_4

    .line 69
    .line 70
    :cond_3
    iget-object p0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->this$0:Lcom/xupertv/plus/tv/MainActivity;

    .line 71
    .line 72
    iget-object p0, p0, Lcom/xupertv/plus/tv/MainActivity;->decoderCleanup:Ljava/util/concurrent/ExecutorService;

    .line 73
    .line 74
    new-instance v0, Lcom/xupertv/plus/tv/j;

    .line 75
    .line 76
    invoke-direct {v0, v2, v3, v4}, Lcom/xupertv/plus/tv/j;-><init>(Lorg/videolan/libvlc/MediaPlayer;Lorg/videolan/libvlc/Media;Lorg/videolan/libvlc/LibVLC;)V

    .line 77
    .line 78
    .line 79
    invoke-interface {p0, v0}, Ljava/util/concurrent/Executor;->execute(Ljava/lang/Runnable;)V

    .line 80
    .line 81
    .line 82
    :cond_4
    return-void"""

    new_release = """    iget-object v2, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->player:Lorg/videolan/libvlc/MediaPlayer;

    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->player:Lorg/videolan/libvlc/MediaPlayer;

    iget-object v3, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->media:Lorg/videolan/libvlc/Media;

    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->media:Lorg/videolan/libvlc/Media;

    iget-object v4, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->engine:Lorg/videolan/libvlc/LibVLC;

    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->engine:Lorg/videolan/libvlc/LibVLC;

    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->view:Lorg/videolan/libvlc/util/VLCVideoLayout;

    iget-object v1, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->viewport:Landroid/widget/FrameLayout;

    iput-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->viewport:Landroid/widget/FrameLayout;

    if-nez v2, :cond_vlc_rel

    if-nez v3, :cond_vlc_rel

    if-eqz v4, :cond_exo_rel

    :cond_vlc_rel
    iget-object v5, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->this$0:Lcom/xupertv/plus/tv/MainActivity;

    invoke-static {v5, v2, v3, v4, v1}, Lcom/xupertv/plus/tv/PlayerFix;->releaseVlc(Lcom/xupertv/plus/tv/MainActivity;Lorg/videolan/libvlc/MediaPlayer;Lorg/videolan/libvlc/Media;Lorg/videolan/libvlc/LibVLC;Landroid/widget/FrameLayout;)V

    return-void

    :cond_exo_rel
    if-eqz v1, :cond_4

    iget-object v5, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->this$0:Lcom/xupertv/plus/tv/MainActivity;

    iget-object v5, v5, Lcom/xupertv/plus/tv/MainActivity;->root:Landroid/widget/FrameLayout;

    invoke-virtual {v5, v1}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    :cond_4
    return-void"""

    text = replace_exact(text, old_release, new_release, "releasePlayers")

    # 2a. recover() Live TV: usar lastAt en lugar de started para lm3.b()
    old_live_stall = """    iget-object v4, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->state:Ljava/lang/String;

    .line 108
    .line 109
    iget-wide v6, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->started:J

    .line 110
    .line 111
    sub-long v6, v1, v6

    .line 112
    .line 113
    iget v8, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->buffer:I

    .line 114
    .line 115
    invoke-static {v4, v6, v7, v8}, Llm3;->b(Ljava/lang/String;JI)Z"""

    new_live_stall = old_live_stall.replace("->started:J", "->lastAt:J")
    text = replace_exact(text, old_live_stall, new_live_stall, "recover-live-stall")

    # 2b. recover() VOD: usar lastAt en lugar de started para connecting/buffering
    old_vod_stall = """    if-eqz v4, :cond_4

    .line 137
    .line 138
    iget-wide v6, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->started:J

    .line 139
    .line 140
    sub-long v6, v1, v6

    .line 141
    .line 142
    iget v4, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->buffer:I

    .line 143
    .line 144
    const v8, 0x88b8"""

    new_vod_stall = old_vod_stall.replace("->started:J", "->lastAt:J")
    text = replace_exact(text, old_vod_stall, new_vod_stall, "recover-vod-stall")

    # 3. pause(Z): refrescar lastAt al reanudar
    old_pause = """.method public pause(Z)V
    .locals 2

    .line 1
    iput-boolean p1, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->pausedWanted:Z

    .line 2
    .line 3
    iget-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->exo:Landroidx/media3/exoplayer/ExoPlayer;"""

    new_pause = """.method public pause(Z)V
    .locals 2

    .line 1
    iput-boolean p1, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->pausedWanted:Z

    if-nez p1, :cond_unp_skip

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    iput-wide v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->lastAt:J

    :cond_unp_skip
    .line 2
    .line 3
    iget-object v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->exo:Landroidx/media3/exoplayer/ExoPlayer;"""

    text = replace_exact(text, old_pause, new_pause, "pause-refresh-lastAt")

    # 4. queueSeek(D): refrescar lastAt y ejecutar seek directo en LibVLC cuando está activo
    old_seek = """.method public queueSeek(D)V
    .locals 2

    .line 1
    iget-boolean v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->live:Z

    .line 2
    .line 3
    if-eqz v0, :cond_0

    .line 4
    .line 5
    goto :goto_0

    .line 6
    :cond_0
    const-wide v0, 0x3f50624dd2f1a9fcL    # 0.001

    .line 7
    .line 8
    .line 9
    .line 10
    .line 11
    invoke-static {v0, v1, p1, p2}, Ljava/lang/Math;->max(DD)D

    .line 12
    .line 13
    .line 14
    move-result-wide p1

    .line 15
    iput-wide p1, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->seekTarget:D

    .line 16
    .line 17
    const/4 v0, -0x1

    .line 18
    iput v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->seekFrames:I

    .line 19
    .line 20
    iget-object p0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->exo:Landroidx/media3/exoplayer/ExoPlayer;

    .line 21
    .line 22
    if-eqz p0, :cond_1

    .line 23
    .line 24
    const-wide v0, 0x408f400000000000L    # 1000.0

    .line 25
    .line 26
    .line 27
    .line 28
    .line 29
    mul-double/2addr p1, v0

    .line 30
    double-to-long p1, p1

    .line 31
    invoke-interface {p0, p1, p2}, Lrm3;->q(J)V

    .line 32
    .line 33
    .line 34
    :cond_1
    :goto_0
    return-void
.end method"""

    new_seek = """.method public queueSeek(D)V
    .locals 3

    iget-boolean v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->live:Z

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    iput-wide v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->lastAt:J

    const-wide v0, 0x3f50624dd2f1a9fcL    # 0.001

    invoke-static {v0, v1, p1, p2}, Ljava/lang/Math;->max(DD)D

    move-result-wide p1

    iput-wide p1, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->seekTarget:D

    const/4 v0, -0x1

    iput v0, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->seekFrames:I

    iget-object v2, p0, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->exo:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v2, :cond_vlc

    const-wide v0, 0x408f400000000000L    # 1000.0

    mul-double/2addr p1, v0

    double-to-long p1, p1

    invoke-interface {v2, p1, p2}, Lrm3;->q(J)V

    goto :goto_0

    :cond_vlc
    invoke-static {p0, p1, p2}, Lcom/xupertv/plus/tv/PlayerFix;->seekVlc(Lcom/xupertv/plus/tv/MainActivity$NativeSlot;D)V

    :goto_0
    return-void
.end method"""

    text = replace_exact(text, old_seek, new_seek, "queueSeek")

    # 5. fallback(): preservar seekTarget pendiente antes de reiniciar el reproductor
    old_fallback = """    :cond_1
    :try_start_0
    invoke-virtual {p0}, Lcom/xupertv/plus/tv/MainActivity$NativeSlot;->position()D

    .line 37
    .line 38
    .line 39
    move-result-wide v0"""

    new_fallback = """    :cond_1
    :try_start_0
    invoke-static {p0}, Lcom/xupertv/plus/tv/PlayerFix;->fallbackPosition(Lcom/xupertv/plus/tv/MainActivity$NativeSlot;)D

    .line 37
    .line 38
    .line 39
    move-result-wide v0"""

    text = replace_exact(text, old_fallback, new_fallback, "fallback-preserve-seekTarget")

    return text


def main(argv: list[str]) -> int:
    target = Path(argv[1]) if len(argv) > 1 else DEFAULT_TARGET
    raw = target.read_text(encoding="utf-8")
    # Normalizar CRLF a LF en caso de Windows para coincidencia exacta
    eol = "\r\n" if "\r\n" in raw else "\n"
    normalized = raw.replace("\r\n", "\n")
    patched = patch_smali(normalized)
    if eol != "\n":
        patched = patched.replace("\n", eol)
    target.write_text(patched, encoding="utf-8")
    print(f"NativeSlot parcheado correctamente: {target.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
