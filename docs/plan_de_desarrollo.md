# Plan de desarrollo — Recomendación 2: Auditoría de canales RD y mejora de la guía EPG

**Objetivo:** ejecutar la Recomendación 2 de [`mejoras_propuestas.md`](mejoras_propuestas.md) para mejorar la fiabilidad del catálogo de TV dominicana ([`channels/rd/channels.json`](../channels/rd/channels.json)) y maximizar la cobertura real de programación en [`Guide.java`](../src/Guide.java) (tanto en el catálogo de TV en vivo como en el mini-banner de zapping), respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo:** `canales_EPG` (creada desde `main`, sincronizada con `origin/canales_EPG`).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv`, `2.2p6`, `versionCode 25`).

---

## Fase 1 — Herramientas de auditoría online de streams y diagnóstico EPG (`scripts/`) — ✅ Completada

- [x] **1.1. Mejorar la auditoría HTTP/HLS en `scripts/check_rd_streams.py`**
  - Al ejecutar `--online`, valida además del código HTTP (`200..399`) que el cuerpo inicial (primeros 2 KB) contenga una lista HLS válida (`#EXTM3U`), registra latencia en milisegundos y clasifica los fallos (`HTTP_4xx/5xx`, `TIMEOUT`, `TLS`, `DNS`, `NO_HLS`, `NET_ERR`).
  - Añadidas opciones `--json <ruta>` para guardar reportes estructurados fuera del repositorio y `--retries 2` (por defecto) para evitar falsos negativos por microcortes de red, manteniendo intacta la validación offline por defecto (`169` canales válidos).
- [x] **1.2. Crear `scripts/audit_rd_epg.py` para cruzar `channels.json`, `iptv-org` y `epg_ripper_DO1.xml.gz`**
  - Descarga `https://epgshare01.online/epgshare01/epg_ripper_DO1.xml.gz` (con límite de 15 MB) y `https://iptv-org.github.io/iptv/countries/do.m3u`.
  - Extrae los canales presentes en el XMLTV (`id`, `display-name` y cantidad de programas) y replica la lógica actual de `Guide.source(...)` y `Guide.channel(...)`.
  - **Línea base obtenida:** `169` canales en `channels/rd/channels.json`, `254` entradas en `iptv-org/countries/do.m3u` y `55/56` canales con programas en `epg_ripper_DO1.xml.gz`; hoy solo empatan **3 canales locales** (`Antena 7`, `Antena 7 HD` y `Telesistema 11`, correspondientes a 2 canales EPG), quedando sin emparejar 10 canales dominicanos con guía activa en el XMLTV (`Telemicro`, `Color Visión`, `Teleantillas`, `Digital 15`, `CDN 37`, `CDN Deportes`, `Telecentro 13`, `TeleUniverso 29`, `Teleunion` y `Televisión Dominicana`), además de ~44 canales de cable para el catálogo general.

---

## Fase 2 — Limpieza y recuperación de streams en `channels/rd/channels.json` — ✅ Completada

- [x] **2.1. Ejecutar auditoría completa en vivo sobre los 169 canales**
  - Ejecutado `python3 scripts/check_rd_streams.py --online --retries 2` sobre los 169 canales: `166/169` HLS válidos (`0` lentos `>= 3 s`, latencia máxima `664 ms`) y `3` caídos definitivos confirmados con retest de 10 s (`Bani Vision` HTTP 404, `Naranja TV` HTTP 404 y `TV Canal Sur` timeout >10 s).
- [x] **2.2. Recuperar respaldos y depurar enlaces muertos**
  - Comprobado `iptv-org/countries/do.m3u`: los 3 canales caídos conservaban exactamente las mismas URLs muertas sin respaldo funcional, por lo que fueron retirados de `channels/rd/channels.json`.
  - Incorporados **3 canales nacionales dominicanos verificados** desde `iptv-org/countries/do.m3u` (CDN `cdn4.wind.do`, HTTPS `.m3u8`, respuesta `#EXTM3U` + segmentos MPEG-TS reales HTTP 200 en `21–25 ms`, logos HTTP 200 e IDs determinísticos SHA-256 de `tvg_id`, todos con guía activa en `epg_ripper_DO1.xml.gz`): **CDN HD** (`87871115507945`, 79 prog), **Color Vision** (`87871482204915`, 53 prog) y **Telemicro HD** (`87871139404694`, 81 prog), manteniendo orden natural, `169` canales totales y cero duplicados de `id` ni `tvg_id`.
  - Verificados `scripts/gen_rd_data.py` (`169` canales generados), `scripts/check_rd_streams.py` offline (`OK: 169 canales válidos`), re-auditoría online (`168/169` válidos; solo `Telemetro TV` `[Not 24/7]` fluctuó temporalmente) y `scripts/audit_rd_epg.py` (cobertura EPG local duplicada de **3 → 6 canales locales**, de **2 → 5 canales EPG**).

---

## Fase 3 — Mejora del emparejamiento EPG (`src/Guide.java` y `channels/rd/channels.json`) — ✅ Completada

- [x] **3.1. Alinear `tvg_id` y normalización con `epg_ripper_DO1.xml.gz`**
  - Verificado que los `169` canales de `channels/rd/channels.json` mantienen `0` `tvg_id` desactualizados frente a `iptv-org/countries/do.m3u` (necesarios para el refresco dinámico same-origin en `rd.Feeds`).
  - Ampliadas `Guide.source(...)` y `Guide.channel(...)` en `src/Guide.java` con patrones `Pattern` precompilados (eliminando recompilaciones regex en el renderizado de la guía) y un mapa estático `ALIASES` (`O(1)`) que cubre:
    - Los **12 canales dominicanos** presentes en `epg_ripper_DO1.xml.gz` con sus variantes de nombre, número de canal y sufijos (`Antena 7 / Antena Latina`, `Telesistema 11`, `Telemicro 5`, `Color Visión 9`, `CDN 37 / Noticias`, `CDN Deportes / SportsMax`, `Teleantillas 2`, `Digital 15 / Quince`, `Telecentro 13`, `Teleuniverso 29`, `Teleunión 16`, `Televisión Dominicana / TV Dominicana`).
    - Los **43 canales de cable** del mismo XMLTV usados por el catálogo general de TV en vivo (`ESPN 1–6`, `HBO`, `TNT / Series / Novelas`, `Discovery / H&H / Kids`, `Disney`, `Nat Geo`, `History / H2`, `Warner`, `Sony`, `Universal`, `Star Channel`, `USA Network`, `A&E`, `E! Entertainment`, `Nickelodeon / Nick Jr.`, etc.), limpiando prefijos de país/proveedor (`RD:`, `DO:`, `LAT:`, `FF `) y etiquetas de calidad/región (`HD`, `FHD`, `4K`, `(1080p)`, `Latino`, `Sur`, `Norte`) sin falsos positivos.
- [x] **3.2. Conservar seguridad, límites y caché de `Guide.java`**
  - Intactas las protecciones XXE (`<!DOCTYPE` rechazado y entidades externas desactivadas), límites de tamaño (`MAX_XML_BYTES`, `MAX_GZ_BYTES`, `LimitedInputStream`), caché en disco (`epg_do.xml.gz` + `epg_do.meta`, TTL 3 h) y revalidación `ETag` / `If-Modified-Since` / `304`.
  - Sincronizado `scripts/audit_rd_epg.py` con `Guide.java` y verificado con prueba de paridad Java↔Python (`55` IDs EPG, `338` variantes locales, `38` alias positivos, `14` casos negativos de control: `0` discrepancias y `0` falsos positivos) más `tests/unit_perf.py` OK. Cobertura local frente al inicio: **3 → 6 canales locales** (**2 → 5 canales EPG**) y **100 % de los 55 canales del XMLTV** con clave canónica limpia y sin colisiones.

---

## Fase 4 — Pruebas automatizadas y consistencia con el reproductor (`tests/unit_perf.py`) — ✅ Completada

- [x] **4.1. Ampliar pruebas de `Guide` y `PlayerControls`**
  - Ampliado `testGuide()` en `tests/unit_perf.py` cubriendo los 12 canales dominicanos (`Guide.source` + `Guide.channel`), los alias de canales de cable presentes en `epg_ripper_DO1.xml.gz` y 14 guardas contra falsos positivos (`Imagen Universal TV`, `Tele Dominicana TV`, `Adoram TV`, `CromTV`, `Telemicro Internacional`, `HBO 2/Plus`, `Golden Edge`, `Universal Cinema`, `Canal 5/9/13`, `TNT Sports`, `ESPN Deportes`).
  - Ampliado `testPlayerControls()` validando `PlayerControls.currentShow(...)` sobre canales RD con múltiples formatos de nombre (`RD: FF CDN HD`, `RD: FF Color Vision`, `RD: FF Telemicro HD`, `DO - Telesistema Canal 11 SD`, `RD: Digital Quince HD`) y devolviendo `null` fuera de ventana o en canales sin EPG.
  - Ampliado `verify_rd_generator()` verificando el catálogo de `169` canales, la presencia de los 6 canales nacionales con EPG (`Antena 7`, `Antena 7 HD`, `CDN HD`, `Color Vision`, `Telemicro HD`, `Telesistema 11`) y la ausencia de los 3 caídos retirados (`Bani Vision`, `Naranja TV`, `TV Canal Sur`).
- [x] **4.2. Ejecutar todas las suites offline**
  - Verificados sin errores: `scripts/check_rd_streams.py` (`169` canales válidos), `tests/unit_perf.py` (`OK`), `tests/navigation.py` (`OK`) y `tests/check.py` (`Referencias verificadas 134`).

---

## Fase 5 — Compilación de pruebas (`2.2p6`, `versionCode 25`) y verificación en Fire TV — ✅ Completada

- [x] **5.1. Compilar y firmar APK de pruebas (`2.2p6`, `versionCode 25`)**
  - Hallazgo crítico corregido durante la validación en sitio: además de regenerar `rd/Data.java`, se actualizó `scripts/gen_rd_data.py`, `build.sh` y `package.py` para regenerar y empaquetar `assets/rd.json` (leído por `Cinema.smali` en la pestaña *Dominicana*), y se añadió sincronización automática del caché en disco (`catalog/xuper-get_live_streams.json`) en `src/Feeds.java` y `src/Panels.java` al detectar cambios de catálogo tras un `adb install -r` (con pruebas en `tests/unit_perf.py`).
  - Compilado `build/Xuper-FF-2.2p6-FireTV-pruebas.apk` (`BUILD_FLAVOR=pruebas`, `VERSION_NAME=2.2p6`, `VERSION_CODE=25`, SHA-256 `fa40e4f56124b4122dfc495031277021152ef4830c0d0b5ab73549daa3d55ac2`).
  - Verificados `apksigner verify` (v2/v3 OK, 1 firmante), `zipalign -c 4` (`OK`), `aapt2 dump badging` (`com.xupertv.ffpr.tv`, `versionCode='25'`, `versionName='2.2p6'`) y `assets/rd.json` dentro del APK (`169` canales con `CDN HD`, `Color Vision` y `Telemicro HD`, sin los 3 caídos).
- [x] **5.2. Validación en Fire TV físico (`10.0.0.56:5555`, modelo `AFTSSS`)**
  - Instalado en sitio con `adb install -r` (`Success`, datos y perfil conservados).
  - Verificada la pestaña *Dominicana* con `169 canales` y programación EPG real en la guía: **Antena 7 / Antena 7 HD** (*Elif* `12:00 – 13:00` · *AN7 Meridiano* · *La promesa*), **CDN HD** (*Noticias ahora* `12:00 – 13:00` · *Jose Gutierrez en CDN* · *Ahora más*) y **Color Vision** (*El show del mediodía* `12:00 – 14:00` · *Noticias SIN - 1ra emisión*).
  - Verificada reproducción en vivo de **Color Vision** (720p fluida) y zapping `CH+` / `CH-` con mini-banner EPG real (`EN VIVO · RD: FF Color Vision · 42 / 169 · El show del mediodía · 12:00 – 14:00`) y **0 errores** en Logcat (sin fallos de superficie, MediaCodec ni excepciones fatales).
  - Eliminado `/data/local/tmp/scr.png` y detenida la app con `am force-stop com.xupertv.ffpr.tv`.
