# Reglas de desarrollo — XUPER FF

Este documento define las normas obligatorias para evolucionar **XUPER FF** de forma ordenada, reproducible y segura, sin introducir regresiones de rendimiento, estabilidad ni compatibilidad con el APK base o con dispositivos Fire TV.

---

## 1. Control de versiones, ramas y documentación

1. **No trabajar directamente sobre `main`**: toda mejora, corrección o experimento debe desarrollarse en una rama dedicada y descriptiva (por ejemplo, `rendimiento`, `interfaz_mando`, `canales_EPG`, `memoria_inteligente`, `fix/...`, `feat/...`).
2. **Commits atómicos y limpios**: cada commit debe representar un bloque coherente y verificado. Antes de confirmar, comprobar con `git status` que no queden residuos temporales (`__pycache__/`, `build/`, `*.apk`, archivos `.tmp`).
3. **Separación de documentación y recursos**:
   * Todo documento informativo, análisis o plan debe guardarse dentro de `docs/` para que nunca afecte el compilado ni el empaquetado del APK.
   * Los recursos visuales del canal de pruebas viven en `branding/pruebas/` y solo se inyectan cuando `BUILD_FLAVOR=pruebas`, sin alterar jamás el canal `oficial`.
4. **Secretos fuera del repositorio**: nunca subir almacenes de claves (`*.keystore`, `*.jks`, `*.p12`), archivos de contraseña (`*.pass`), certificados ni `.env`.
5. **Cierre obligatorio de todo plan de desarrollo (`plan_de_desarrollo.md`)**:
   * Al completar todas las fases y condiciones de `docs/plan_de_desarrollo.md`, es obligatorio:
     1. Marcar todas las tareas y fases completadas (`[x]`) en `docs/plan_de_desarrollo.md`.
     2. Marcar como **completada** la propuesta correspondiente en `docs/mejoras_propuestas.md` (cuando el plan se base en una propuesta registrada allí).
     3. **Compilar y firmar una nueva APK del canal `pruebas`** (`com.xupertv.ffpr.tv` — `Xuper PR`) incrementando `VERSION_CODE` y con `VERSION_NAME` de 5 caracteres exactos conforme a [`reglas_de_compilación.md`](reglas_de_compilación.md), verificando `apksigner verify` (v2/v3), `zipalign -c -p 4`, `aapt2 dump badging` y `0` clases duplicadas en DEX, y actualizando el registro de versiones en la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
6. **Control de seguimiento obligatorio en `docs/mejoras_propuestas.md`**:
   * `docs/mejoras_propuestas.md` debe mantener un seguimiento estructurado con casillas de verificación (`- [ ]` / `- [x]`) equivalente al de `docs/plan_de_desarrollo.md`:
     * Incluir al inicio una sección de **Seguimiento general** con el estado de cada propuesta (`Pendiente`, `En curso` o `Completada` junto a `versionName` y `versionCode` cuando aplique).
     * Listar cada criterio/entregable de cada propuesta con casillas `- [ ]` / `- [x]`.
     * Al crear un `plan_de_desarrollo.md` basado en una propuesta, cambiar su estado a **`En curso`**; al cerrar el plan, marcar todas sus casillas como `- [x]` y actualizar su estado a **`Completada`** con la versión de pruebas compilada y validada.
     * Toda nueva propuesta añadida al documento debe seguir este mismo formato y conservar el registro de propuestas completadas del ciclo activo.

---

## 2. Compatibilidad binaria con el APK base, multi-DEX y catálogo RD

1. **Preservar contratos públicos y de paquete**:
   * No cambiar nombres, paquetes ni firmas de métodos/campos invocados por el APK base o por las clases Smali (`Cinema`, `NativeTvController`, `TvItem`, `MainActivity$NativeSlot`, `Timeline`, `FastTV`, `rd.Data`, `rd.Feeds`, `Guide`, `Guide$Show`, `FilmStrip`).
   * Si se añade una nueva sobrecarga (como `Guide.download(File)` o `MemoryGuard.onPlaybackKeyTransition`), conservar las firmas anteriores como respaldo.
2. **Cero clases duplicadas entre archivos DEX**:
   * Al migrar una clase de Smali a Java en `src/`, eliminar los `.smali` correspondientes del repositorio (`ui/`, `channels/`, `player/`) **y** asegurar en `build.sh` que también se eliminen del directorio desensamblado del APK base (`build/base/smali_classes*`) antes de ejecutar `apktool b`:
     * `build/base/smali_classes2/com/xupertv/plus/tv/Timeline.smali`, `FastTV.smali`, `FastTV$*.smali`.
     * `build/base/smali_classes3/rd/Data.smali`, `Feeds.smali`, `Feeds$*.smali`.
   * Verificar que `d8` empaquete únicamente las clases implementadas (`Panels*`, `SearchHistory*`, `Backup*`, `Timeline*`, `FastTV*`, `PlayerFix*`, `PlayerControls*`, `MemoryGuard*`, `Guide*`, `FilmStrip*`, `rd/Data`, `rd/Feeds*`) y **excluya siempre** los *stubs* de compilación (`Api.java`, `FFmpeg*.java`, `LibVLC.java`, `Media.java`, `MediaPlayer.java`).
3. **Parcheo de reproductor nativo (`scripts/patch_native_slot.py` y `src/PlayerFix.java`)**:
   * Mantener el desacople seguro de superficie (`PlayerFix.detachSurface` antes de `stop`/`release` de LibVLC) para evitar errores de `MediaCodec`/`Surface` al cerrar o cambiar de motor en caliente.
   * Conservar limpia la lógica de `recover()` y *seek* en `FastTV` / `Timeline` para evitar bloqueos de salto tras 45 s de reproducción.
4. **Fuente única de verdad del catálogo dominicano (`channels/rd/channels.json`)**:
   * Nunca editar manualmente `rd/Data.java` ni `assets/rd.json`: ambos se generan desde `channels/rd/channels.json` mediante `scripts/gen_rd_data.py build/gen/rd/Data.java --asset build/base/assets/rd.json`.
   * **`assets/rd.json` debe ocupar exactamente una sola línea** (sin saltos de línea internos), porque `Cinema.smali` lo carga con `BufferedReader.readLine()`.
   * Mantener `id` determinístico (`87871` + 9 dígitos del SHA-256 de `tvg_id`), URLs `https://.../*.m3u8` válidas y `tvg_id` alineados con `iptv-org/countries/do.m3u` (necesarios para el refresco same-origin de `rd.Feeds`).
   * Conservar la sincronización automática de caché en disco (`Feeds.syncCatalogFiles` invocado desde `Panels.of`) para que las actualizaciones en sitio (`adb install -r`) actualicen `catalog/xuper-get_live_streams.json` y depuren canales retirados sin borrar datos del usuario.
5. **Compatibilidad Java 8 y estructura de `src/`**:
   * Todo código Java en `src/` debe compilar con **Java 8** (`--release 8` / `ecj -8`) y `--min-api 26`.
   * Mantener los archivos `.java` en el nivel superior de `src/` mientras `build.sh` compile con `src/*.java`.
6. **Integridad del manifiesto y base verificada**:
   * No desactivar la comprobación SHA-256 de `build/base.apk` en `build.sh`.
   * Al modificar `packageName` (19 caracteres), `versionName` (5 caracteres) o `app_label` (8 caracteres) en `package.py`, respetar estrictamente las longitudes UTF-16LE y mantener los `assert` de verificación.

---

## 3. Rendimiento y gestión de memoria en Fire TV (`AFTSSS`)

1. **Cero asignaciones evitables en renderizado (`onDraw`) y rutas calientes**:
   * No instanciar objetos repetitivos (`SimpleDateFormat`, `Date`, `Locale`, `Paint`, `RectF`, `Bitmap`, `Pattern`) dentro de bucles de dibujo o normalización (`Panels.drawList`, `FilmStrip.show`, `Guide.norm`/`source`/`channel`); declararlos como campos reutilizables o `Pattern` precompilados.
2. **Invalidación bajo demanda**:
   * Evitar llamar a `invalidate()` en cada tick si el estado visual no ha cambiado (por ejemplo, cuando el HUD está abierto y el segundo de reproducción o las ranuras de Multivista siguen iguales).
3. **Hilo UI libre de bloqueos y ejecutores *daemon***:
   * Prohibido ejecutar peticiones de red, acceso a disco pesado, parseo XML, sincronización de caché o comandos `FFmpegKit` en el hilo principal de Android.
   * Todo `ExecutorService` auxiliar (`FilmStrip.worker`, `FilmStrip.cancel`) debe crear hilos ***daemon*** (`Thread.setDaemon(true)`) para nunca impedir el cierre limpio de la JVM en pruebas ni el reciclado de procesos.
4. **Gestión activa de memoria (`MemoryGuard.java` y `FilmStrip.java`)**:
   * Registrar un único `ComponentCallbacks2` a nivel de `Application` manteniendo exclusivamente `WeakReference<Cinema>` y `WeakReference<File>` (cero fugas de `Activity`/`View` y sin parches Smali).
   * Evacuar `Cinema.cache` únicamente en transiciones reales de reproducción (`MemoryGuard.onPlaybackKeyTransition`, cubriendo modo individual y Multivista `"multi"`) y vaciar `FilmStrip.sharedCache` al salir del reproductor.
   * En `FilmStrip`, limpiar o recortar `sharedCache` bajo `synchronized (sharedCache)` **sin invocar `Bitmap.recycle()` manual**, evitando excepciones `Canvas: trying to use a recycled bitmap`.
   * Respetar el *Modo ligero* en dispositivos con RAM ajustada y usar parseo en streaming con límites estrictos de bytes (`LimitedInputStream`).
5. **Limpieza segura de archivos temporales**:
   * Escribir cachés y configuraciones en disco a archivos `.tmp` y reemplazar atómicamente solo tras validar el contenido (`Guide`, `Feeds`, `Backup`, `SearchHistory`).
   * Eliminar siempre archivos temporales (`frame-*.jpg`, `.tmp`) en bloques `finally` y mantener la limpieza asíncrona de huérfanos al iniciar `FilmStrip` y ante presión crítica de memoria (`TRIM_MEMORY_RUNNING_CRITICAL`, `TRIM_MEMORY_COMPLETE`, `onLowMemory`).

---

## 4. Robustez, red, EPG y seguridad

1. **Programación defensiva ante `null`**:
   * Validar siempre valores retornados por el controlador nativo o por JSON (`getDetail()`, `getPlayer()`, `getMultiSlot0/1()`, `getPrefs()`, `getMetadata()`, `getName()`, `getKind()`), degradando el estado de UI sin lanzar `NullPointerException`.
2. **Resiliencia ante fallos de red**:
   * Usar tiempos de espera acotados (`connectTimeout`, `readTimeout`) y *backoff* incremental en errores de red; aplicar enfriamientos largos (p. ej., 12 h en `Feeds`, 3 h con `ETag`/`If-Modified-Since`/`304` en `Guide`) únicamente tras respuestas exitosas.
   * Evitar hilos duplicados mediante banderas sincronizadas (`refreshing`) y conservar cachés previas como respaldo offline.
   * Usar cortocircuitos (*circuit breakers*) ante recursos externos incompatibles o fallidos repetidamente (como URLs que no soportan *seeking* en `FilmStrip`).
3. **Emparejamiento EPG seguro (`src/Guide.java` y `scripts/audit_rd_epg.py`)**:
   * Mantener sincronizadas las reglas y la tabla `ALIASES` entre `src/Guide.java` y `scripts/audit_rd_epg.py`.
   * Todo nuevo alias debe validarse con pruebas negativas para evitar falsos positivos (ej.: no asociar `Canal 5`/`9`/`13` genéricos, `HBO 2`, `Golden Edge`, `Telemicro Internacional`, `Imagen Universal TV` o `Tele Dominicana TV` a canales distintos).
4. **Validación estricta de entradas externas**:
   * Mantener la validación same-origin y esquema HTTPS `.m3u8` sin credenciales ni parámetros inesperados en `Feeds`, y el bloqueo XXE (`<!DOCTYPE` rechazado, entidades externas desactivadas) y límites de tamaño en `Guide`.

---

## 5. Experiencia de usuario en TV (mando D-pad)

1. **Navegación completa por control remoto**:
   * Toda pantalla, filtro, diálogo o botón añadido debe ser accesible con D-pad (`Arriba`, `Abajo`, `Izquierda`, `Derecha`, `OK`, `Atrás`, `Menú`), con estado de foco visible y sin callejones sin salida.
2. **Atajos y flujos consolidados que no deben romperse**:
   * Búsqueda con historial reciente y teclado/dictado del sistema (`SearchHistory`).
   * Exportación e importación de respaldo en Ajustes (`Backup`).
   * Zapping rápido en TV en vivo (`CH+`/`CH-`/`↑`/`↓` con *debounce* de 250 ms y mini-banner EPG en `PlayerControls` + `Panels`).
   * Menú rápido en reproducción individual (Subtítulos, Audio, Calidad `Auto`/`720p`, cambio en caliente `Fluido/ExoPlayer` ↔ `VLC/Compatible`, `Siguiente ep.` cuando aplica) y aviso discreto en los últimos 45 s de un episodio.
3. **Compatibilidad con la vista clásica y el Modo ligero**:
   * No romper la alternancia mediante `Menú` hacia la vista clásica ni degradar la experiencia cuando el *Modo ligero* esté activado.

---

## 6. Pruebas y criterios antes de fusionar o publicar

1. **Pruebas obligatorias tras cada cambio**:
   * Ejecutar `python3 scripts/check_rd_streams.py` y `python3 tests/unit_perf.py` después de cualquier modificación en `src/`, `ui/`, `player/`, `channels/` o `package.py`.
   * Antes de fusionar a `main` o generar una *release*, ejecutar el flujo completo de `build.sh` verificando que pasen sin errores:
     * `scripts/check_rd_streams.py` (validación offline del catálogo RD).
     * `tests/check.py` (todas las referencias DEX existentes y accesibles).
     * `tests/navigation.py` (lógica de navegación y formato).
     * `tests/unit_perf.py` (compilación Java 8, bytecode, generador RD + `assets/rd.json`, empaquetado `oficial`/`pruebas` y pruebas unitarias de `Panels`, `Feeds`, `Guide`, `FilmStrip`, `Timeline`, `FastTV`, `PlayerFix`, `PlayerControls` y `MemoryGuard`).
     * `apksigner verify` y `zipalign -c 4` (cuando se firme el APK).
   * Para auditorías periódicas de red/EPG usar `scripts/check_rd_streams.py --online --retries 2` y `scripts/audit_rd_epg.py`.
2. **Estabilidad de pruebas concurrentes**:
   * Cualquier colección compartida entre hilos en la suite de pruebas (como `MockCtrl.controlCalls`) debe ser *thread-safe* (`Collections.synchronizedList`) para evitar condiciones de carrera intermitentes en CI.
3. **Cobertura de nuevas funciones**:
   * Cada nueva funcionalidad, migración de Smali a Java, alias EPG o corrección de error debe añadir pruebas automatizadas en `tests/unit_perf.py`.
4. **Validación en Fire TV físico antes de promover a `oficial`**:
   * Instalar primero el canal `pruebas` (`com.xupertv.ffpr.tv`) en sitio (`adb install -r`) sin borrar datos y comprobar: navegación con mando, reproducción de películas/series/TV en vivo/Multivista, guía EPG y mini-banner de zapping, dictado por voz, respaldo, memoria (`dumpsys meminfo` + `am send-trim-memory`) y **0 errores** en `adb logcat` (`XuperFF`, `OutOfMemoryError`, `recycled bitmap`, `MediaCodec`, `Surface`, `AndroidRuntime`).
