# Mejoras propuestas para XUPER FF (uso personal en Fire TV)

Este documento reúne la nueva lista priorizada de recomendaciones técnicas y de experiencia de uso enfocadas en el uso diario en Fire TV (`oficial`: `com.xupertv.ff22.tv` estable; `pruebas`: `com.xupertv.ffpr.tv` para validar cambios en paralelo sin desinstalar).

> Los 3 bloques anteriores (rendimiento/estabilidad, UX/mando y arquitectura/mantenibilidad + correcciones `2.2p4` de cierre LibVLC y «Ir al minuto») ya fueron completados e integrados en `main`.

---

## 1. Comodidad con el mando en reproducción (prioridad alta) ✅ Completado

*Implementado y verificado en la rama `mando` (APK de pruebas `com.xupertv.ffpr.tv` v`2.2p5`, `versionCode 24`, validado en Fire TV `AFTSSS`).*

- [x] **1. Zapping rápido en TV en vivo**
  - Implementado cambio al canal siguiente/anterior con `CH+` / `CH-` y `↑` / `↓` (HUD oculto) con *debounce* de 250 ms en [PlayerControls.java](../src/PlayerControls.java) y [Panels.java](../src/Panels.java).
  - Mini-banner temporal con distintivo `EN VIVO`, nombre del canal, contador y programa actual desde la guía EPG ([Guide.java](../src/Guide.java)).

- [x] **2. Menú rápido dentro del reproductor (sin salir del video)**
  - Ampliado el HUD individual (abierto con `Menú` / `Info`) en [Panels.java](../src/Panels.java) para alternar **Subtítulos**, **Pista de audio**, **Calidad** (`Auto` / `720p`) y modo de vídeo (**Fluido / ExoPlayer** ↔ **VLC / Compatible**) en caliente conservando la posición.

- [x] **3. Botón «Siguiente episodio» en series**
  - Añadido el 6.º botón **«Siguiente ep.»** en el HUD y aviso discreto en los últimos 45 s del capítulo (con `OK` para reproducir y `Atrás` para ocultar sin duplicar la cuenta regresiva base).

---

## 2. Auditoría de canales RD y mejora de la guía EPG (prioridad media-alta) ✅ Completado

*Implementado y verificado en la rama `canales_EPG` (APK de pruebas `com.xupertv.ffpr.tv` v`2.2p6`, `versionCode 25`, validado en Fire TV `AFTSSS`).*

- [x] **1. Limpieza de streams caídos o lentos en `channels/rd/channels.json`**
  - Ampliado [check_rd_streams.py](../scripts/check_rd_streams.py) con validación HLS real (`#EXTM3U`), medición de latencia, reintentos (`--retries`) y reporte `--json`, y creado [audit_rd_epg.py](../scripts/audit_rd_epg.py) para cruzar `channels.json`, `iptv-org` y `epg_ripper_DO1.xml.gz`.
  - Retirados los 3 enlaces muertos confirmados (*Bani Vision*, *Naranja TV* y *TV Canal Sur*) e incorporados 3 canales nacionales dominicanos verificados con señal HLS rápida (`21–25 ms`) y EPG activa (**CDN HD**, **Color Vision** y **Telemicro HD**), regenerando tanto `rd/Data.java` como `assets/rd.json` ([gen_rd_data.py](../scripts/gen_rd_data.py), [build.sh](../build.sh), [package.py](../package.py)) y sincronizando el caché en disco tras actualizaciones en sitio ([Feeds.java](../src/Feeds.java), [Panels.java](../src/Panels.java)).

- [x] **2. Mejor emparejamiento de `tvg_id` con la guía EPG**
  - Verificados los `169` `tvg_id` contra `iptv-org/countries/do.m3u` (`0` desactualizados) y ampliada la normalización y tabla de alias (`Pattern` precompilados + `ALIASES` `O(1)`) en [Guide.java](../src/Guide.java) para los 12 canales dominicanos y 43 canales de cable de `epg_ripper_DO1.xml.gz` sin falsos positivos, duplicando la cobertura EPG local (**3 → 6 canales locales** / **2 → 5 canales EPG**), validado en la guía y mini-banner de zapping en Fire TV.

---

## 3. Gestión inteligente de memoria en Fire TV (`AFTSSS`) (prioridad media) ✅ Completado

*Implementado y verificado en la rama `memoria_inteligente` (APK de pruebas `com.xupertv.ffpr.tv` v`2.2p7`, `versionCode 26`, validado en Fire TV `AFTSSS`).*

- [x] **1. Liberación automática de cachés al reproducir o bajo presión de RAM**
  - Añadidos controles seguros de recorte/limpieza en [FilmStrip.java](../src/FilmStrip.java) y creado [MemoryGuard.java](../src/MemoryGuard.java) integrado en [Panels.java](../src/Panels.java) y [build.sh](../build.sh): evacúa `Cinema.cache` al entrar o cambiar de reproducción (individual y Multivista), limpia `FilmStrip.sharedCache` al salir y responde a `onTrimMemory` / `onLowMemory` mediante un único `ComponentCallbacks2` con `WeakReference` y limpieza asíncrona de `frame-*.jpg` huérfanos.
  - Verificado con `testMemoryGuard()` en [unit_perf.py](../tests/unit_perf.py) y mediciones reales `dumpsys meminfo` + `am send-trim-memory RUNNING_CRITICAL` en Fire TV (`-8.0 MB` Dalvik Heap, `-13.4 MB` TOTAL PSS, `-18.8 MB` Native Heap Alloc al salir del reproductor, `0` errores fatales/Canvas/OOM).

---

## 4. Actualización del canal oficial en Fire TV (`com.xupertv.ff22.tv`)

- [ ] **1. Validación final con mando físico y compilación oficial**
  - Verificar en `pruebas` (`2.2p4`) con el mando físico las funciones no emuladas por ADB (dictado por voz, Multivista y Respaldo de datos).
  - Compilar e instalar la versión **`oficial`** (`BUILD_FLAVOR=oficial`) firmada con el keystore oficial persistente para llevar todas las mejoras y correcciones al paquete estable de uso diario.
