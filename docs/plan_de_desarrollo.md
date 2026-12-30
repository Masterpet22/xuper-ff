# Informe de pruebas en Fire TV — APK 2.2p3 → 2.2p4

**Fecha:** 2026-12-30
**Dispositivo:** Fire TV (modelo AFTSSS, IP `10.0.0.56:5555`)
**Paquete probado:** `com.xupertv.ffpr.tv`
**Versión inicial:** `2.2p3` (`versionCode 22`)
**Versión corregida y verificada:** `2.2p4` (`versionCode 23`, actualización en sitio con `adb install -r` sin desinstalar ni borrar datos)
**SHA-256 (`2.2p4`):** `267f4b02eca9901ce351eafbce51e041dcddd3312f20a9db096e96c43ff15730`
**Método:** ADB por Wi-Fi; navegación emulada con `adb shell input keyevent`, capturas `screencap` y trazas `logcat -v threadtime`.

## Resultados (verificados en `2.2p4`)

| Prueba | Resultado | Evidencia |
| --- | --- | --- |
| Actualización en sitio (`2.2p3` → `2.2p4`) | **OK** | `adb install -r` completado con `Success`; se conservaron historial reciente, progreso de reproducción y ajustes. |
| Inicio de la app y navegación D-pad | **OK** | `MainActivity` abrió y la navegación entre Inicio, Detalle, Reproducción, TV en vivo y Ajustes funcionó sin cierres. |
| «Ir al minuto» tras >50 s de reproducción (ExoPlayer) | **OK** | Dos saltos consecutivos en *El Grinch* (`00:10:18` → `00:14:28` y `00:14:38` → `00:19:48`) renderizaron el primer cuadro en **1.20 s** y **0.84 s** respectivamente, en el punto exacto, sin pantalla negra de ~10 s ni fallback a VLC. |
| TV en vivo en modo Fluido (ExoPlayer) | **OK** | *RD: FF A7 TV* (3 ciclos apertura/salida) + *Adoram TV*: video fluido y **0** errores de superficie/decodificador/fatales. |
| TV en vivo y VOD HEVC en modo Compatible (LibVLC) | **OK** | *El Grinch* (HEVC) y *RD: FF A7 TV* (×3) + *Adoram TV* bajo LibVLC (`VLC_LINES=17` y `VLC_LINES=77`): **0** errores de `unknown buffer`, `queueBuffer failed -22`, `Codec reported err 0xffffffea`, `EGL_BAD_ALLOC`, `cannot create EGL window surface`, `AMediaCodec` ni `BufferQueueProducer`. |
| Errores fatales / ANR | **No observados** | Sin `FATAL EXCEPTION`, ANR ni `OutOfMemoryError` durante toda la sesión. |

## Incidencias y resoluciones

### 1. ADB inicialmente no autorizado — resuelto

**Síntoma:** el primer `adb connect` devolvió `unauthorized` y el dispositivo no permitía ejecutar pruebas.

**Resolución aplicada:** se aceptó en el Fire TV el aviso de autorización de depuración ADB. Después, `adb devices` mostró el dispositivo como `device` y se pudo continuar. No requirió cambios en la app.

### 2. Errores de superficie/decodificador al salir de reproducción con LibVLC — resuelto y verificado en `2.2p4`

**Causa raíz identificada:**
- En `MainActivity$NativeSlot.releasePlayers()`, al cerrar un reproductor **LibVLC**, el hilo UI llamaba a `vlcPlayer.detachViews()` y luego a `root.removeView(viewport)` (destruyendo inmediatamente la `Surface` nativa del `SurfaceView`) **antes** de ejecutar `vlcPlayer.stop()` de forma asíncrona en `decoderCleanup`.
- Durante esos milisegundos, `OMX.MTK.VIDEO.DECODER.HEVC`/`AVC` seguía intentando devolver/encolar buffers en la superficie destruida, provocando `getSlotFromBufferLocked: unknown buffer`, `queueBuffer failed in onOutputBufferDrained: -22`, `Codec reported err 0xffffffea`, `AMediaCodec.dequeueInputBuffer failed`, `SurfaceUtils: Failed to disconnect from surface ... err -19` y `EGL_BAD_ALLOC` / `cannot create EGL window surface`.
- Reproducido en `2.2p3` en el Fire TV (`00:32:07.969` en Logcat).

**Corrección aplicada:**
- Se creó [`src/PlayerFix.java`](../src/PlayerFix.java) con `PlayerFix.releaseVlc(...)` y se integró mediante el parche reproducible [`scripts/patch_native_slot.py`](../scripts/patch_native_slot.py) desde [`build.sh`](../build.sh):
  1. En el hilo UI: desvincula el listener, silencia (`setVolume(0)`), pausa (`pause()`) y oculta el `viewport` fuera de pantalla (`translationX = -10000`, `alpha = 0`) sin destruir todavía la `Surface` ni bloquear la UI.
  2. En `decoderCleanup`: ejecuta primero `vlcPlayer.stop()` mientras la `Surface` sigue válida para que MediaCodec drene y desconecte limpiamente.
  3. Después de `stop()`: publica en `host.ui` `detachViews()` y `removeView(viewport)` (con espera acotada de 600 ms en el hilo secundario) y finalmente libera `MediaPlayer`, `Media` y `LibVLC`.
- Se añadieron pruebas unitarias en [`tests/unit_perf.py`](../tests/unit_perf.py) que validan el orden estricto `pause → stop → detachViews → removeView → release`.

**Verificación en Fire TV (`2.2p4`):**
- *El Grinch* (HEVC) en modo Compatible (LibVLC) → Atrás: cierre completo en `136 ms` con **0 errores** de superficie/MediaCodec/EGL.
- TV en vivo (*RD: FF A7 TV* × 3 + *Adoram TV*) en modo Fluido y en modo Compatible (LibVLC): **0 errores** de superficie/MediaCodec/EGL.

### 3. Pantalla negra momentánea (~10 s) después de «Ir al minuto» — resuelto y verificado en `2.2p4`

**Causa raíz identificada:**
1. **Temporizador erróneo en `MainActivity$NativeSlot.recover()`:** para detectar bloqueos en estado `"connecting"` o `"buffering"`, comparaba `now - started` (tiempo total desde el inicio de la película o canal) en lugar de `now - lastAt` (tiempo desde el último cuadro/actividad).
   - Al superar **45 s** de reproducción en VOD (`buffer 10 s + 35 s`, exactamente como en el `00:00:46` del reporte inicial) o **18 s** en TV en vivo, cualquier seek («Ir al minuto», `+10 s`, `-10 s`) que pusiera a ExoPlayer brevemente en `"buffering"` hacía que `recover()` matara a ExoPlayer en `< 600 ms` y disparara `fallback()` hacia LibVLC, causando la pantalla negra de ~10 s.
2. **Pérdida de `seekTarget` en `fallback()`:** al dispararse `fallback()` durante un seek pendiente, guardaba `position()` (posición anterior) en lugar de `seekTarget`, reiniciando el video fuera del minuto elegido.
3. **`lastAt` obsoleto al reanudar/buscar y contención de `FilmStrip`:** `pause(false)` y `queueSeek(double)` no refrescaban `lastAt`, `queueSeek` no invocaba `vlcPlayer.setTime()` de inmediato en modo LibVLC y `FastTV` no cancelaba `FilmStrip` al entrar en el selector «Ir al minuto».

**Corrección aplicada:**
- En [`scripts/patch_native_slot.py`](../scripts/patch_native_slot.py) y [`src/PlayerFix.java`](../src/PlayerFix.java):
  - `recover()` ahora mide el tiempo de `"connecting"`/`"buffering"` contra `lastAt` tanto en VOD como en TV en vivo.
  - `pause(false)` y `queueSeek(double)` refrescan `lastAt = System.currentTimeMillis()`.
  - `queueSeek(double)` delega a `PlayerFix.seekVlc(...)` para aplicar `setTime()` inmediato cuando LibVLC ya es buscable.
  - `fallback()` usa `PlayerFix.fallbackPosition(this)` para preservar `seekTarget` si existía un seek pendiente.
- En [`src/FastTV.java`](../src/FastTV.java): al entrar en modo `editing` («Ir al minuto»), detiene `FilmStrip.stop(this)` de inmediato para evitar contención de red/CPU con FFmpeg.

**Verificación en Fire TV (`2.2p4`):**
- Reproducción de *El Grinch* > 50 s (superando el antiguo umbral de 45 s) seguida de dos saltos con «Ir al minuto»:
  - Salto 1 (`00:10:18` → `00:14:28`): primer cuadro renderizado en **1.20 s** (`pts` exacto en `00:14:28`), HUD confirmó `14:33 / -1:30:22`.
  - Salto 2 (`00:14:38` → `00:19:48`): primer cuadro renderizado en **0.84 s** (`pts` exacto en `00:19:48`).
- ExoPlayer permaneció activo sin `Release` ni `fallback` a VLC.

## Datos de prueba y cierre

- Se restauró el ajuste **Vídeo · Fluido** tras la prueba directa en modo Compatible (LibVLC), dejando la configuración original intacta.
- Se conservó el paquete `com.xupertv.ffpr.tv` actualizado a `2.2p4` (`versionCode 23`) sin borrar datos de usuario.
- Se eliminó el archivo temporal `/data/local/tmp/scr.png` y se detuvo la app con `am force-stop com.xupertv.ffpr.tv`.
- Para cerrar la sesión de pruebas, desactivar **Depuración ADB** en las opciones de desarrollador del Fire TV.
