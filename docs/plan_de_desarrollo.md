# Plan de desarrollo — Punto 1: Rendimiento y estabilidad en Fire TV

Este plan detalla la ejecución paso a paso de las mejoras del **Punto 1** de [`mejoras-propuestas.md`](mejoras-propuestas.md), respetando la arquitectura actual de ensamblado del proyecto (`build.sh`, `package.py`, `tests/check.py` y `tests/navigation.py`).

---

## Objetivos y criterios de éxito

1. **Eliminar redibujados y asignaciones innecesarias** en el hilo principal (`UI thread`) durante la navegación y la reproducción.
2. **Prevenir cierres por `NullPointerException`** en cambios rápidos de foco, cierre del reproductor o transición entre fichas.
3. **Reducir tiempos de carga y consumo de red/memoria** mediante caché en disco para la guía EPG (`Guide`) y reintentos inteligentes para los canales de República Dominicana (`Feeds`).
4. **Evitar picos de CPU/red en el reproductor** optimizando la caché y el manejo de fallos de `FilmStrip`.
5. **Mantener compatibilidad binaria total** con el APK base 2.1 (`tests/check.py` y `tests/navigation.py` pasando sin errores).

---

## Estrategia técnica

* **Código Java vs. Smali**:
  * Las mejoras en `Panels.java` se aplican directamente en Java (`src/Panels.java`), que se compila a `classes5.dex`.
  * Para los módulos hoy en Smali (`Feeds`, `Guide`, `FilmStrip`), se recomienda **migrarlos a Java** en `src/` solo si se ajusta `build.sh` para eliminar su contraparte Smali del APK desensamblado (evitando clases duplicadas entre `classes2/3/4.dex` y `classes5.dex`), **o bien** mantener los cambios mínimos y quirúrgicos en Smali / generar Smali limpio compilando con ECJ + `d8` + `baksmali`.
  * *Recomendación*: para mantener cambios revisables y fáciles de mantener, compilar `Guide`, `Feeds` y `FilmStrip` desde Java en `src/` y excluir únicamente sus archivos `.smali` antiguos en `build.sh`, preservando intactas sus firmas públicas invocadas desde `Cinema.smali`, `FastTV.smali` y el APK base.

---

## Fases de implementación

### Fase 1: Optimización y robustez en `src/Panels.java` ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** bajo · **Riesgo:** muy bajo

**Tareas:**
- [x] **Reutilizar formateador de fecha en `drawList()`**:
   * Se agregaron campos de instancia reutilizables `sportDate` (`SimpleDateFormat("EEE d MMM · HH:mm", new Locale("es"))`) y `sportTime` (`Date`) en `src/Panels.java`, evitando asignaciones dentro del bucle de renderizado.
- [x] **Reducir invalidaciones innecesarias cuando el HUD está visible**:
   * Se agregó el cálculo `hudState(NativeTvController)` y la firma `hudSig` en `Panels`.
   * En `sync()`, cuando `hud == true`, `v.invalidate()` solo se ejecuta si cambió el segundo de reproducción, duración, estado de reproducción o ranuras/audio en Multivista.
- [x] **Añadir guardas contra `null`**:
   * En `menu()`, `select()`, `drawOptions()`, `draw()` y `sync()` se protege `v.c.getDetail()` (cerrando `details` automáticamente si es `null`), así como `getPrefs()` y `getMetadata()`.
   * En `controls()` y `sync()` se protege `c.getPlayer()`, `getMultiSlot0()`, `getMultiSlot1()`, `getKey()` y `getName()` contra valores `null`.
- [x] **Verificación**:
   * Compilación validada con `javac --release 8` contra `src/Api.java`, verificación de 30 referencias de bytecode contra `ui/com/xupertv/plus/tv/Cinema.smali`, pruebas equivalentes a `tests/navigation.py` y pruebas de comportamiento para deduplicación de `invalidate()`, seguridad ante `null` y formato de fechas. *(Pendiente ejecutar `build.sh` completo en entorno Linux con Apktool/ECJ/Android SDK 36).*

---

### Fase 2: Reintento inteligente y control de concurrencia en `channels/rd/Feeds` ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
- [x] **Migración a Java y control de concurrencia/reintentos (`src/Feeds.java` + `src/RdApi.java`)**:
   * Se migró `rd.Feeds` de Smali (`channels/rd/Feeds*.smali`) a `src/Feeds.java` y se actualizó `build.sh` para eliminar los `.smali` antiguos en `smali_classes3` y empaquetar `build/out/rd/Feeds*.class` en `classes5.dex` (haciendo pública `Lrd/Data;->list()` en `channels/rd/Data.smali`).
   * Se separó `refreshing` de `next` bajo sincronización para evitar hilos `FF-RD` duplicados.
   * El enfriamiento de **12 horas** (`SUCCESS_TTL_MS`) solo se aplica cuando la descarga HTTP `200` es válida y finaliza sin errores; ante fallos de red se aplica *backoff* incremental (**2 min → 5 min → 15 min**).
   * Se aisló el parseo de `URI` por línea en `update()` para que un enlace malformado no aborte la actualización del resto de canales, manteniendo todas las validaciones originales (HTTPS, `.m3u8`, mismo host/autoridad, sin `Geo-blocked`/`http-`/query/fragment/userinfo).
- [x] **Caché en disco (`rd_feeds.m3u`)**:
   * Se añadió `Feeds.init(File cacheDir)` invocado desde `Panels.of(Cinema)` al inicializar la vista; carga la caché en segundo plano (`FF-RD-Cache`), difiere `next` si la caché tiene menos de 12 h, y guarda atómicamente (`rd_feeds.m3u.tmp` → `rd_feeds.m3u`) tras cada descarga exitosa.
   * Se conservaron intactas las firmas públicas `merge(JSONArray)`, `mergeKind(String, JSONArray)` y `url(String, String)`.
- [x] **Validación**:
   * Compilación conjunta de `src/*.java` con `javac --release 8`, verificación de firmas binarias (`javap`), y pruebas unitarias de `merge`/`url`, seguridad de `update()`, progresión de *backoff* y caché en disco fresca/vencida. *(Pendiente ejecutar `build.sh` completo en Linux/WSL).*

---

### Fase 3: Caché en disco y descarga condicional para la guía EPG (`Guide` + `Cinema$6`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
- [x] **Migración a Java y caché local (`src/Guide.java`, `ui/com/xupertv/plus/tv/Cinema$6.smali`, `src/Panels.java`, `build.sh`)**:
   * Se migró `Guide` (incluyendo `Guide$Show` y el parser SAX) de `ui/com/xupertv/plus/tv/Guide*.smali` a `src/Guide.java` y se agregó `build/out/com/xupertv/plus/tv/Guide*.class` en `build.sh` (empaquetado en `classes5.dex`, sin duplicados en `smali_classes4`).
   * Se mantuvo `Guide.download()` (usando `defaultCacheDir` configurado mediante `Guide.init(File)` desde `Panels.of(Cinema)`) y se añadió `Guide.download(File cacheDir)`, invocado desde `Cinema$6.smali` con `getContext().getCacheDir()`.
   * Se almacenan `epg_do.xml.gz` y `epg_do.meta` (`ts`, `etag`, `lastModified`) en `cacheDir`.
- [x] **Política de frescura, validación HTTP 304 y respaldo offline**:
   * Con caché menor a **3 horas**, se parsea directamente desde disco sin abrir conexión HTTP.
   * Al vencer el TTL, envía cabeceras `If-None-Match` y `If-Modified-Since`; ante `HTTP 304 Not Modified` renueva el timestamp y reutiliza el archivo local; ante `HTTP 200` descarga a `.tmp` (límite de 4 MB comprimidos), valida y parsea antes de reemplazar atómicamente `epg_do.xml.gz`.
   * Ante errores de red, HTTP distinto de 200/304 o respuestas corruptas/`<!DOCTYPE`, cae al respaldo local en disco si existe.
- [x] **Parseo en streaming sin cargar 8 MB en RAM**:
   * Se reemplazó `ByteArrayOutputStream` por `LimitedInputStream` (límite 8 MB descomprimidos) + `PushbackInputStream` (buffer de 8 KB para inspeccionar el encabezado XML contra `<!DOCTYPE` y exigir `<tv `), reduciendo el pico de memoria durante el parseo.
- [x] **Validación**:
   * Compilación conjunta de `src/*.java` con `javac --release 8`, verificación de firmas binarias (`Guide`, `Guide$Show`) y pruebas end-to-end contra servidor HTTP local (normalización de canales RD, HTTP 200, caché fresca sin red, HTTP 304 con `ETag`/`If-Modified-Since`, fallback offline en HTTP 500, rechazo de `<!DOCTYPE` y límite de bytes en streaming). *(Pendiente ejecutar `build.sh` completo en Linux/WSL).*

---

### Fase 4: Caché persistente y protección contra fallos en `FilmStrip` ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** medio (interactúa con `FFmpegKit` y memoria de `Bitmap`)

**Tareas:**
- [x] **Migración a Java y caché persistente acotada por URL (`src/FilmStrip.java`, `src/Api.java`, `src/FFmpeg*.java`, `build.sh`)**:
   * Se migró `FilmStrip` de `ui/com/xupertv/plus/tv/FilmStrip*.smali` a `src/FilmStrip.java` (empaquetado en `classes5.dex` desde `build.sh`, sin duplicados en `smali_classes4`).
   * Se sustituyó la caché efímera por diálogo por una caché LRU compartida ligada a `cachedUrl`, limitada a **16 entradas** en modo normal y **8 entradas** en modo ligero, limpiándose automáticamente al cambiar de URL y reutilizando `RectF` en `show()`.
   * Se cuantizó el segundo objetivo a una cuadrícula de 5 s (`quantize(sec, duration)`) y se evita programar `FFmpegKit` cuando las miniaturas requeridas ya están en caché.
- [x] **Cortocircuito (*circuit breaker*) por URL**:
   * Si una URL acumula **3 fallos consecutivos** de extracción (`FAIL_THRESHOLD`), se agrega al conjunto acotado `blockedUrls` (máximo 10 URLs recientes) y muestra directamente `"Sin vista previa"` sin relanzar `FFmpegKit`.
- [x] **Limpieza segura de archivos temporales**:
   * Al inicializar `FilmStrip` por primera vez en el proceso, limpia en segundo plano (`cleanupOrphanFrames`) residuos `frame-*.jpg` en `getCacheDir()` con más de 30 s de antigüedad.
- [x] **Validación**:
   * Compilación conjunta de `src/*.java` con `javac --release 8`, verificación de firmas binarias (`draw`, `stop`, y las 4 referencias de campos en `FastTV.smali`), comprobación de cero asignaciones de `RectF` en `show()`, y pruebas unitarias de cuantización, caché LRU normal/ligera, cambio de URL, cortocircuito y limpieza de archivos huérfanos. *(Pendiente ejecutar `build.sh` completo en Linux/WSL y validación en Fire TV físico).*

---

### Fase 5: Pruebas automatizadas y validación en dispositivo Fire TV ✅ Completada (pruebas automatizadas)
**Estado:** Completada en código y pruebas automatizadas (validación manual en Fire TV físico pendiente de hardware) · **Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
- [x] **Ampliar pruebas en `tests/` e integrarlas en `build.sh`**:
   * Se amplió `tests/check.py` para validar además las referencias de `FastTV` contra `player/com/xupertv/plus/tv/FastTV.smali` y `Lrd/Data;` contra `channels/rd/Data.smali`.
   * Se creó `tests/unit_perf.py` y se integró en `build.sh`, cubriendo:
     * Compilación conjunta de `src/*.java` con `javac --release 8`, validación de firmas binarias contra `Cinema.smali`, `FastTV.smali` y `Data.smali`, y verificación de cero asignaciones de `SimpleDateFormat`/`Date`/`Locale` en `Panels.drawList()` y de `RectF` en `FilmStrip.show()`.
     * Deduplicación de `invalidate()` en el HUD, formato de fechas y manejo seguro de `null` en `Panels` (`getDetail() == null`, `getPlayer() == null`, `getPrefs() == null`, `getMetadata() == null`).
     * Deduplicación, filtros, seguridad de `update()`, progresión de *backoff* y caché en disco de `Feeds`.
     * Normalización RD, caché local con TTL, validación condicional HTTP 304 (`ETag` / `If-Modified-Since`), respaldo offline, rechazo de `<!DOCTYPE` y límite de bytes en streaming de `Guide`.
     * Cuantización, caché LRU normal/ligera persistente por URL, cortocircuito tras 3 fallos y limpieza de archivos huérfanos `frame-*.jpg` en `FilmStrip`.
   * Ejecución validada localmente con `python tests/unit_perf.py` y `py_compile`: **todas las pruebas pasaron**.
- [ ] **Checklist de validación manual en Fire TV físico** *(requiere compilar el APK con `build.sh` en Linux/WSL e instalar vía ADB)*:
   * Medir tiempo de carga de *TV en vivo* en frío (sin caché) vs. en caliente (con caché EPG).
   * Simular arranque sin Wi-Fi, reconectar y verificar que los canales RD y la guía se actualizan sin esperar 12 horas.
   * Navegar rápidamente por *Deportes* y abrir/cerrar el HUD durante reproducción verificando fluidez y ausencia de lag.
   * Avanzar una película a `1:55:00`, cerrar el avance y volver a abrirlo comprobando reutilización de miniaturas en modo normal y modo ligero.
   * Revisar `adb logcat | grep -E "XuperFF|OutOfMemoryError|AndroidRuntime"` y confirmar en `/data/user/0/com.xupertv.ff22.tv/cache/` la presencia de `epg_do.xml.gz`, `epg_do.meta`, `rd_feeds.m3u` y ausencia de fugas `frame-*.jpg`.

---

## Orden recomendado de ejecución

| Orden | Fase | Estado | Impacto inmediato | Dependencias |
| :---: | --- | --- | --- | --- |
| 1 | **Fase 1** (`Panels.java`) | ✅ Completada | Menos GC, menos redibujados, cero NPE en transiciones | Ninguna |
| 2 | **Fase 2** (`Feeds`) | ✅ Completada | Recuperación automática de canales RD tras fallos de red | Ninguna |
| 3 | **Fase 3** (`Guide` + `Cinema$6`) | ✅ Completada | Apertura rápida de TV en vivo y menor pico de RAM | Ninguna |
| 4 | **Fase 4** (`FilmStrip`) | ✅ Completada | Avance rápido fluido y menos carga de CPU/FFmpeg | Ninguna |
| 5 | **Fase 5** (Pruebas y Fire TV) | ✅ Completada (pruebas) / ⏳ Fire TV físico | Confirmación de estabilidad antes de publicar release | Fases 1–4 |

---

## Riesgos y mitigaciones

* **Colisión de clases entre DEX**: si un módulo Smali se migra a Java en `src/`, `build.sh` debe eliminar explícitamente los `.smali` antiguos antes de ejecutar `apktool b`, o Android rechazará/duplicará la clase al cargar el APK.
* **Límite de memoria en Fire TV Lite / Stick (1–1.5 GB RAM)**: limitar estrictamente el tamaño de la caché de `Bitmap` en `FilmStrip` y evitar cargar XML completo en memoria en `Guide` previene `OutOfMemoryError` durante la reproducción de vídeo en 1080p.
* **Cambios de firma en clases invocadas por la base**: mantener sin cambios las firmas públicas existentes (`Lrd/Feeds;`, `Lcom/xupertv/plus/tv/Guide;`, `Lcom/xupertv/plus/tv/FilmStrip;`) y verificar siempre con `tests/check.py` antes de empaquetar.
