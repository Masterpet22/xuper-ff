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

### Fase 1: Optimización y robustez en `src/Panels.java`
**Esfuerzo estimado:** bajo · **Riesgo:** muy bajo

**Tareas:**
1. **Reutilizar formateador de fecha en `drawList()`**:
   * Declarar un `SimpleDateFormat` reutilizable (por ejemplo, campo de instancia `final SimpleDateFormat sportDate = new SimpleDateFormat("EEE d MMM · HH:mm", new Locale("es"));` —seguro al usarse únicamente en el hilo UI—) en lugar de instanciarlo dentro del bucle de renderizado.
2. **Reducir invalidaciones innecesarias cuando el HUD está visible**:
   * Guardar el último segundo renderizado (`int lastSec = -1;`) y el estado `lastState` en `Panels`.
   * En `sync()`, cuando `hud == true`, invocar `v.invalidate()` únicamente si cambió `(int) c.getPlaybackPosition()`, `c.getPlaybackState()`, o `c.getMultiAudioSlot()`, en lugar de invalidar en cada llamada a `sync()`.
3. **Añadir guardas contra `null`**:
   * En `menu()` y `select()` cuando `details == true`: validar `TvItem d = v.c.getDetail();` y, si es `null`, cerrar `details = false` de forma segura sin lanzar excepción.
   * En `drawOptions()` cuando `details == true`: usar cadena vacía o respaldo si `v.c.getDetail()` es `null`.
   * En `controls()` cuando `!dual`: verificar `TvItem pItem = c.getPlayer();` antes de llamar a `pItem.getName()`.
4. **Verificación**:
   * Compilar con ECJ + `d8` y ejecutar `tests/check.py` y `tests/navigation.py`.

---

### Fase 2: Reintento inteligente y control de concurrencia en `channels/rd/Feeds`
**Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
1. **Corregir la política de enfriamiento (`next`)**:
   * Separar el control de ejecución en curso (`boolean refreshing`) de la marca de próxima actualización (`long next`).
   * Si ya hay una descarga en curso, salir inmediatamente sin lanzar otro hilo `FF-RD`.
   * Establecer el enfriamiento largo de **12 horas** (`43_200_000` ms) **únicamente** cuando la respuesta sea HTTP `200` y `update()` finalice sin excepción.
   * En caso de fallo de red o código distinto de `200`, aplicar un *backoff* corto incremental (por ejemplo: 2 min → 5 min → 15 min) para que la app recupere los enlaces actualizados en cuanto vuelva la conexión.
2. **Caché opcional en disco (si se inyecta `cacheDir`)**:
   * Añadir un método opcional `Feeds.init(File cacheDir)` invocable desde `Cinema` o `Panels` al iniciar, que cargue un archivo `rd_feeds.m3u` reciente desde caché y lo persista tras cada descarga exitosa.
   * Mantener intactas las firmas existentes `merge(JSONArray)`, `mergeKind(String, JSONArray)` y `url(String, String)` que usa el APK base.
3. **Validación**:
   * Probar `Feeds.update()` con entradas válidas, URLs con dominio distinto, etiquetas `Geo-blocked` y flujos truncados.

---

### Fase 3: Caché en disco y descarga condicional para la guía EPG (`Guide` + `Cinema$6`)
**Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
1. **Extender `Guide` con soporte de caché local**:
   * Mantener `Guide.download()` por compatibilidad y añadir `Guide.download(File cacheDir)` (invocado desde `Cinema$6.smali` pasando `this$0.getContext().getCacheDir()`).
   * Almacenar en `cacheDir`:
     * `epg_do.xml.gz` (o XML descomprimido validado).
     * `epg_do.meta` con `timestamp`, `ETag` y `Last-Modified`.
2. **Política de frescura y validación HTTP**:
   * Si existe caché local con antigüedad menor a **3 horas**, parsear directamente desde disco sin abrir conexión HTTP (inicio casi instantáneo en *TV en vivo*).
   * Si superó el TTL, enviar cabeceras `If-None-Match` / `If-Modified-Since`:
     * Ante `HTTP 304 Not Modified`, renovar el timestamp y usar el archivo local.
     * Ante `HTTP 200`, escribir a un archivo temporal (`.tmp`) respetando el límite de 8 MB y renombrar atómicamente antes de parsear.
   * Si falla la red y existe caché previa (aunque esté vencida), usarla como respaldo en lugar de dejar la guía vacía.
3. **Control de memoria durante el parseo**:
   * Parsear directamente desde `GZIPInputStream` / `BufferedInputStream` (con límite de bytes leídos y validación previa del encabezado XML contra XXE/`<!DOCTYPE`) en lugar de copiar los 8 MB completos en un `ByteArrayOutputStream` en RAM.
4. **Validación**:
   * Verificar el mapeo de canales dominicanos (`Guide.channel` / `Guide.source`), protección contra `<!DOCTYPE` y fallback sin conexión.

---

### Fase 4: Caché persistente y protección contra fallos en `FilmStrip`
**Esfuerzo estimado:** medio · **Riesgo:** medio (interactúa con `FFmpegKit` y memoria de `Bitmap`)

**Tareas:**
1. **Caché de miniaturas persistente por URL**:
   * Sustituir la caché efímera por diálogo por una caché estática acotada ligada a la última `url` reproducida (por ejemplo, `LruCache<Integer, Bitmap>` o `LinkedHashMap` con tope de **16 entradas** en modo normal y **8 entradas** en modo ligero; ~1.8 MB–3.6 MB aprox. para bitmaps `320×180`).
   * Limpiar automáticamente la caché cuando cambie la `url` de reproducción.
   * Cuantizar el segundo objetivo (por ejemplo, a múltiplos de 5 o 10 s según `Timeline.step`) para aumentar la tasa de aciertos (*cache hits*) al avanzar y retroceder repetidamente.
2. **Cortocircuito (*circuit breaker*) por URL**:
   * Registrar un conjunto pequeño (últimas 10 URLs) o contador por URL actual: si una misma URL acumula **3 fallos consecutivos** de extracción (timeout o archivo vacío), marcarla como "sin vista previa" durante el resto de la reproducción actual para dejar de invocar `FFmpegKit` innecesariamente.
3. **Limpieza segura de archivos temporales**:
   * Al inicializar `FilmStrip`, eliminar cualquier residuo huérfano `frame-*.jpg` en `getCacheDir()` que pudiera haber quedado tras un cierre abrupto de la app.
4. **Validación**:
   * Probar avance rápido, cierre y reapertura del diálogo en el mismo vídeo, cambio de vídeo, modo ligero activado/desactivado y un enlace no compatible con seeking.

---

### Fase 5: Pruebas automatizadas y validación en dispositivo Fire TV
**Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
1. **Ampliar pruebas en `tests/`**:
   * Ejecutar `tests/check.py` para confirmar que ninguna firma referenciada se rompió.
   * Ampliar `tests/navigation.py` (o agregar `tests/unit_perf.py`) cubriendo:
     * Manejo de `null` en `Panels` (`getDetail() == null`, `getPlayer() == null`).
     * Reintentos y validaciones de URL en `Feeds`.
     * Parseo y caché condicional de `Guide`.
     * Lógica de cuantización y cortocircuito en `FilmStrip`.
2. **Checklist de validación en Fire TV físico**:
   * Medir tiempo de carga de *TV en vivo* en frío (sin caché) vs. en caliente (con caché EPG).
   * Simular arranque sin Wi-Fi, reconectar y verificar que los canales RD y la guía se actualizan sin esperar 12 horas.
   * Navegar rápidamente por *Deportes* y abrir/cerrar el HUD durante reproducción verificando fluidez y ausencia de lag.
   * Avanzar una película a `1:55:00`, cerrar el avance y volver a abrirlo comprobando reutilización de miniaturas en modo normal y modo ligero.
   * Revisar `adb logcat` buscando excepciones `XuperFF`, `OutOfMemoryError` o fugas de archivos `frame-*.jpg` en caché.

---

## Orden recomendado de ejecución

| Orden | Fase | Impacto inmediato | Dependencias |
| :---: | --- | --- | --- |
| 1 | **Fase 1** (`Panels.java`) | Menos GC, menos redibujados, cero NPE en transiciones | Ninguna |
| 2 | **Fase 2** (`Feeds`) | Recuperación automática de canales RD tras fallos de red | Ninguna |
| 3 | **Fase 3** (`Guide` + `Cinema$6`) | Apertura rápida de TV en vivo y menor pico de RAM | Ninguna |
| 4 | **Fase 4** (`FilmStrip`) | Avance rápido fluido y menos carga de CPU/FFmpeg | Ninguna |
| 5 | **Fase 5** (Pruebas y Fire TV) | Confirmación de estabilidad antes de publicar release | Fases 1–4 |

---

## Riesgos y mitigaciones

* **Colisión de clases entre DEX**: si un módulo Smali se migra a Java en `src/`, `build.sh` debe eliminar explícitamente los `.smali` antiguos antes de ejecutar `apktool b`, o Android rechazará/duplicará la clase al cargar el APK.
* **Límite de memoria en Fire TV Lite / Stick (1–1.5 GB RAM)**: limitar estrictamente el tamaño de la caché de `Bitmap` en `FilmStrip` y evitar cargar XML completo en memoria en `Guide` previene `OutOfMemoryError` durante la reproducción de vídeo en 1080p.
* **Cambios de firma en clases invocadas por la base**: mantener sin cambios las firmas públicas existentes (`Lrd/Feeds;`, `Lcom/xupertv/plus/tv/Guide;`, `Lcom/xupertv/plus/tv/FilmStrip;`) y verificar siempre con `tests/check.py` antes de empaquetar.
