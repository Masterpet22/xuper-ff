# Plan de desarrollo — Punto 2: Experiencia de usuario (UX) y mando de Fire TV

Este plan detalla la ejecución paso a paso de las mejoras del **Punto 2** de [`mejoras-propuestas.md`](mejoras-propuestas.md), siguiendo las normas de [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md) sobre la arquitectura actual (`src/`, `ui/`, `player/`, `tests/`, `build.sh` y `package.py`).

---

## Objetivos y criterios de éxito

1. **Aprovechar todos los botones físicos del mando de Fire TV** durante la reproducción y el avance rápido (`Play/Pause`, `FF`, `RW`, `Info`).
2. **Ampliar las acciones en Descargas y Multivista** para gestionar errores/archivos descargados y cambiar canales en pantalla dividida sin abandonar el modo dual.
3. **Acelerar la búsqueda en televisor** con historial de búsquedas recientes persistente y acceso opcional al teclado/dictado por voz del sistema.
4. **Permitir exportar e importar configuración entre versiones y canales** (por ejemplo, de `2.1` / `Oficial` hacia `Pruebas` `com.xupertv.ffpr.tv` o futuras compilaciones) mediante un respaldo JSON local.
5. **Mantener compatibilidad binaria, cero regresiones de rendimiento y cobertura de pruebas** (`tests/check.py`, `tests/navigation.py`, `tests/unit_perf.py` y APK de pruebas verificado).

---

## Estrategia técnica

* **Código nuevo en Java 8 (`src/`)**: toda la lógica nueva de paneles, selector de canales en Multivista, historial de búsqueda y respaldo JSON vivirá en Java (`src/Panels.java`, `src/SearchHistory.java`, `src/Backup.java`), compilada con ECJ `-8` y empaquetada en `classes5.dex` mediante `d8 --min-api 26`.
* **Cambios mínimos en Smali**: limitar las ediciones en Smali (`player/com/xupertv/plus/tv/FastTV.smali` y `ui/com/xupertv/plus/tv/Cinema.smali`) a puntos de enganche concretos y bien verificados; cualquier nueva firma de `NativeTvController` usada en Java se declarará primero en `src/Api.java` y se validará automáticamente con `tests/check.py`.
* **Validación progresiva en canal Pruebas**: cada hito importante se compilará en el canal `pruebas` (`com.xupertv.ffpr.tv`) incrementando `VERSION_CODE` para probar actualización *in-place* en Fire TV.

---

## Fases de implementación

### Fase 1: Soporte de teclas multimedia dedicadas del mando (`Panels.java` + `FastTV.smali`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** bajo · **Riesgo:** bajo

**Tareas:**
- [x] **Atajos multimedia en `src/Panels.java` (`key()`)**:
   * Mapeados durante reproducción individual:
     * `KEYCODE_MEDIA_PLAY_PAUSE` (`85`): alterna pausa/reanudación con `c.control("pause", ...)` ignorando repeticiones y muestra brevemente la barra superior (`until = now + 2800`, o `8000` si el HUD ya estaba abierto).
     * `KEYCODE_MEDIA_PLAY` (`126`) y `KEYCODE_MEDIA_PAUSE` (`127`): reanudan (`false`) o pausan (`true`) explícitamente.
     * `KEYCODE_MEDIA_FAST_FORWARD` (`90`) y `KEYCODE_MEDIA_REWIND` (`89`): envían `c.control("seek", pos ± 10.0)` cuando `duration > 0` (VOD) cerrando el HUD para abrir `FastTV`; en TV en vivo (`duration == 0`) no interceptan.
     * `KEYCODE_INFO` (`165`): alterna el HUD de información y controles tanto en vista individual como en Multivista, sin interceptar fuera del reproductor.
- [x] **Atajos multimedia en `player/com/xupertv/plus/tv/FastTV.smali` (`dispatchKeyEvent`)**:
   * Confirmados `KEYCODE_MEDIA_FAST_FORWARD` (`0x5a`), `KEYCODE_MEDIA_REWIND` (`0x59`), `KEYCODE_MEDIA_PLAY_PAUSE` (`0x55`) y `KEYCODE_MEDIA_PLAY` (`0x7e`), y añadido `KEYCODE_MEDIA_PAUSE` (`0x7f`) junto a `BACK`/`ESCAPE` para cancelar o volver limpiamente.
- [x] **Verificación**:
   * Ampliado `tests/unit_perf.py` con pruebas para todas las teclas multimedia en reproducción simple, TV en vivo, Multivista y fuera del reproductor, y validado contra Android SDK 36 (`ecj -8`, `d8`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`).

---

### Fase 2: Mejoras en Multivista y Descargas (`src/Panels.java` + `src/Api.java`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
- [x] **Cambio rápido de canal dentro del HUD de Multivista**:
   * Declaradas en `src/Api.java` las firmas reales de `NativeTvController` (`recentLiveChannels()`, `favorites(String)`, `tuneMultiSlot(int, TvItem)`).
   * Ampliado el HUD de Multivista a 4 botones (`Audio 1`, `Audio 2`, `Intercambiar`, `Cambiar canal`).
   * Implementado el selector superpuesto `drawMultiPicker()` dentro de `Panels.java` (con elección de `Pantalla 1` / `Pantalla 2` con `← →`, lista deduplicada de canales recientes y favoritos de TV en vivo con `↑ ↓`, sintonización inmediata vía `tuneMultiSlot()` con `OK` y retorno sin interrumpir con `Atrás`).
- [x] **Gestión ampliada en la vista de Descargas**:
   * Integradas las acciones reales de `MainActivity.dispatch` (`download-cancel`, `download-status`, `native-playback` con `localUri`) y `NativeTvController` (`getHost()`, `setDownload()`, `rect()`, `setPlayer()`, `setPlayback*()`).
   * Añadidos botones dinámicos navegables con D-pad en la vista `downloads`: **Cancelar descarga** (en curso), **Reintentar** / **Limpiar error** (cuando falla, guardando `lastDownloadItem` al iniciar desde ficha), **Actualizar** y **Volver a Más**.
   * Añadido escaneo en segundo plano (`scanDownloads` en `XuperTV/Downloads`) y listado navegable de **Descargas completadas** (`.mp4`/`.mkv`/`.ts`) con reproducción directa en el reproductor nativo al pulsar `OK`.
- [x] **Verificación**:
   * Ampliado `tests/unit_perf.py` con pruebas de navegación D-pad del selector de Multivista, deduplicación, `tuneMultiSlot()`, botones y acciones de Descargas, escaneo y reproducción local; validado con ECJ + `d8` contra Android SDK 36 (`tests/check.py`: **90 referencias DEX verificadas**, `tests/navigation.py` y `tests/unit_perf.py` en `OK`).

---

### Fase 3: Búsqueda más ágil en TV (`src/SearchHistory.java` + `src/Panels.java`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** bajo (integración limpia vía hooks existentes de `Panels`, sin editar `Cinema.smali`)

**Tareas:**
- [x] **Historial persistente de búsquedas recientes (`src/SearchHistory.java`)**:
   * Almacena las últimas **8 búsquedas** en `SharedPreferences("ff_ui")` bajo `"recent_searches"` (JSON array), con normalización (mínimo 2 caracteres, tope de 42), deduplicación insensible a mayúsculas, orden LRU y métodos `load`, `add`, `remove` y `clear`.
- [x] **Integración en la pantalla de Búsqueda (`src/Panels.java` + `src/Api.java` + `build.sh`)**:
   * Registro automático de búsquedas en `sync()` al pasar a resultados, tras pausa con resultados o al salir de búsqueda, sin necesidad de modificar `Cinema.smali`.
   * Cuando la consulta está vacía, el panel derecho de `Buscar` muestra el botón **"Teclado / Voz del sistema"** y la lista navegable **"Búsquedas recientes"** + **"Limpiar historial"**; se accede con `→` desde la última columna del teclado o `↓` desde la última fila (y se borra un elemento con `→` → `Eliminar`).
   * Incluido `build/out/com/xupertv/plus/tv/SearchHistory*.class` en `build.sh` (`d8`).
- [x] **Acceso a teclado/voz del sistema en Fire TV**:
   * Añadido `openSystemSearchDialog()` con `AlertDialog` + `EditText` (`IME_ACTION_SEARCH`), compatible de forma nativa con el teclado del sistema y el botón de dictado por voz del mando de Fire TV, además de la tecla dedicada `KEYCODE_SEARCH`.
- [x] **Verificación**:
   * Ampliado `tests/unit_perf.py` con pruebas de `SearchHistory` (normalización, orden LRU, tope de 8, borrado y JSON corrupto) y flujo D-pad completo en `Buscar`; validado con ECJ + `d8` contra Android SDK 36 (`tests/check.py`: **97 referencias DEX verificadas**, `tests/navigation.py` y `tests/unit_perf.py` en `OK`).

---

### Fase 4: Exportación e importación de configuración entre versiones (`src/Backup.java` + `src/Panels.java`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
- [x] **Formato JSON versionado de respaldo (`src/Backup.java` + `src/Api.java` + `build.sh`)**:
   * Definido esquema `schemaVersion: 1` con `exportedAt`, `appPackage`, `ffUi` (`light`, `classic22`), `prefs` (`renderMode`, `autoplay`, `subtitlesOff`), `favorites` (`live`, `movie`, `series`), `history` y `searchHistory`.
   * Resolución en cascada entre `Download/XuperFF/xuper_ff_backup.json` (compartido entre canales Oficial y Pruebas cuando es accesible) y respaldos seguros en `getExternalFilesDir(null)` / `getFilesDir()`, con escritura atómica (`.tmp` → reemplazo), tope de lectura de **512 KB**, ejecución fuera del hilo UI (`FF-Backup`) y restauración idempotente de favoritos sin duplicar ni desmarcar los existentes.
   * Declarados `history()`, `favorite(TvItem)` y `toggleFavorite(TvItem)` en `src/Api.java` e incluido `build/out/com/xupertv/plus/tv/Backup*.class` en `build.sh` (`d8`).
- [x] **Submenú `Respaldo de datos` en Ajustes (`src/Panels.java`)**:
   * Añadida la opción **"Respaldo de datos"** en Ajustes con submenú D-pad (`Exportar configuración`, `Importar configuración`, `Volver`) y retroalimentación visible en pantalla con el resultado y la ruta del archivo.
- [x] **Verificación**:
   * Ampliado `tests/unit_perf.py` con pruebas de serialización/deserialización completa, escritura atómica, rechazo de `schemaVersion` inválido y límite de 512 KB, restauración idempotente y navegación del submenú; validado con ECJ + `d8` contra Android SDK 36 (`tests/check.py`: **100 referencias DEX verificadas**, `tests/navigation.py` y `tests/unit_perf.py` en `OK`).

---

### Fase 5: Pruebas integrales, compilación de APK de pruebas y validación en Fire TV ✅ Completada (pruebas y APK `2.2p2`)
**Estado:** Completada en código, pruebas automatizadas y APK de pruebas `2.2p2` (validación manual en Fire TV físico pendiente de hardware) · **Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
- [x] **Pruebas automatizadas y compilación del canal Pruebas**:
   * Ampliado `tests/unit_perf.py` con cobertura de las Fases 1–4 y actualizado `build.sh` (`d8`) incluyendo `SearchHistory*.class` y `Backup*.class` en `classes5.dex`.
   * Compilado y firmado el APK de pruebas `build/Xuper-FF-2.2p2-FireTV-pruebas.apk` (`BUILD_FLAVOR=pruebas`, `com.xupertv.ffpr.tv`, `VERSION_NAME=2.2p2`, `VERSION_CODE=21`) con el keystore persistente `keystore-pruebas.jks` (actualizable sobre `2.2p1` con `adb install -r`).
   * Verificado con `tests/check.py` (**100 referencias DEX verificadas**), `tests/navigation.py` (`OK`), `tests/unit_perf.py` (`OK`), `apksigner verify` (v2/v3), `zipalign -c -p 4`, `aapt2 dump badging` (`versionCode='21'`, `versionName='2.2p2'`) y SHA-256 (`bc6c20f2e7a4a8f63908253f5c3ab45b9162b9abdffa52d3cb2f1f2e88f3d645`).
- [ ] **Checklist de validación manual en Fire TV físico**:
   * Actualizar sobre `2.2p1` usando `adb install -r build/Xuper-FF-2.2p2-FireTV-pruebas.apk` confirmando que no se pierden datos.
   * Probar botones físicos del mando Fire TV (`Play/Pause`, `FF`, `RW`, `Info`) en películas, series, TV en vivo y `FastTV`.
   * Cambiar el canal de Pantalla 1 y Pantalla 2 en Multivista sin salir del modo dual.
   * Probar reintento/cancelación y apertura en la vista de Descargas.
   * Ejecutar búsquedas, cerrar/reabrir la app y reutilizar una búsqueda reciente desde el historial.
   * Exportar configuración desde un canal e importarla en el otro comprobando que `Modo ligero`, preferencias de reproducción y búsquedas recientes se restauran correctamente.

---

## Orden recomendado de ejecución

| Orden | Fase | Estado | Impacto en UX | Dependencias |
| :---: | --- | --- | --- | --- |
| 1 | **Fase 1** (Teclas multimedia en `Panels` y `FastTV`) | ✅ Completada | Control natural con todos los botones del mando Fire TV | Ninguna |
| 2 | **Fase 2** (Multivista y Descargas en `Panels`) | ✅ Completada | Cambio de canal sin salir de Multivista y control real de descargas | Ninguna |
| 3 | **Fase 3** (Búsquedas recientes y teclado/voz en `Panels` + `SearchHistory`) | ✅ Completada | Menos pulsaciones en el teclado de TV al buscar títulos | Ninguna |
| 4 | **Fase 4** (Exportar/Importar respaldo JSON) | ✅ Completada | Migración sencilla entre versiones y entre Oficial/Pruebas | Fase 3 *(opcional para incluir historial de búsqueda)* |
| 5 | **Fase 5** (Pruebas, APK `2.2p2` y Fire TV) | ✅ Completada (pruebas y APK) / ⏳ Fire TV físico | Validación integral e instalación *in-place* sin regresiones | Fases 1–4 |

---

## Riesgos y mitigaciones

* **Ediciones en `Cinema.smali` y `FastTV.smali`**: minimizar los cambios manuales en Smali manteniendo la lógica compleja en clases Java (`src/`), y validar siempre con `tests/check.py` y compilación completa con Apktool antes de dar por cerrada cada fase.
* **Permisos de almacenamiento en Fire OS / Android 11+ (Scoped Storage)**: si el sistema bloquea acceso directo a `/sdcard/Download` para el respaldo JSON, `Backup.java` debe degradar sin fallar a `getExternalFilesDir(null)` mostrando la ruta exacta (accesible vía `adb pull`/`adb push` o gestor de archivos).
* **Conflictos de teclas con el sistema Fire OS**: `KEYCODE_HOME`, `KEYCODE_VOLUME_UP/DOWN/MUTE` deben seguir sin interceptarse; solo capturar teclas multimedia cuando la reproducción esté activa y no exista un diálogo modal abierto.
* **Regresiones de rendimiento en `onDraw`**: respetar [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) evitando asignaciones en bucles de dibujo y manteniendo todas las operaciones de disco de `Backup` y `SearchHistory` fuera del hilo UI.
