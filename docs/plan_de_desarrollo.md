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

### Fase 1: Soporte de teclas multimedia dedicadas del mando (`Panels.java` + `FastTV.smali`)
**Esfuerzo estimado:** bajo · **Riesgo:** bajo

**Tareas:**
1. **Atajos multimedia en `src/Panels.java` (`key()`)**:
   * Declarar y manejar durante reproducción individual:
     * `KEYCODE_MEDIA_PLAY_PAUSE` (`85`): alternar pausa/reanudación con `c.control("pause", !"paused".equals(c.getPlaybackState()))` y mostrar brevemente la barra superior (`until = now + 2800`).
     * `KEYCODE_MEDIA_PLAY` (`126`) y `KEYCODE_MEDIA_PAUSE` (`127`): reanudar (`false`) o pausar (`true`) explícitamente.
     * `KEYCODE_MEDIA_FAST_FORWARD` (`90`) y `KEYCODE_MEDIA_REWIND` (`89`): disparar `c.control("seek", pos ± 10.0)` para abrir directamente el diálogo `FastTV` con vista previa.
     * `KEYCODE_INFO` (`165`): alternar el HUD de información y controles (mismo comportamiento que `KEYCODE_MENU` dentro del reproductor, tanto en vista simple como en Multivista).
   * Asegurar que `Panels.key()` intercepte estas teclas cuando `media == true` aunque `p.hud == false`, sin interferir con el flujo actual de `KEYCODE_MENU` fuera del reproductor (alternancia vista FF / clásica).
2. **Atajos multimedia en `player/com/xupertv/plus/tv/FastTV.smali` (`dispatchKeyEvent`)**:
   * Mapear `KEYCODE_MEDIA_FAST_FORWARD` (`0x5a`) al avance progresivo (`move(+1, hold)`) y `KEYCODE_MEDIA_REWIND` (`0x59`) al retroceso (`move(-1, hold)`).
   * Mapear `KEYCODE_MEDIA_PLAY_PAUSE` (`0x55`) y `KEYCODE_MEDIA_PLAY` (`0x7e`) a confirmar el punto seleccionado y reanudar reproducción (`finish(true)`).
3. **Verificación**:
   * Añadir pruebas unitarias en `tests/unit_perf.py` para todas las teclas multimedia en `Panels.key()` (reproducción simple y Multivista) y verificar referencias con `tests/check.py`.

---

### Fase 2: Mejoras en Multivista y Descargas (`src/Panels.java` + `src/Api.java`)
**Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
1. **Cambio rápido de canal dentro del HUD de Multivista**:
   * Declarar en `src/Api.java` las firmas reales ya existentes en `NativeTvController`:
     * `List<TvItem> recentLiveChannels()`
     * `List<TvItem> favorites(String kind)`
     * `void tuneMultiSlot(int slot, TvItem item)`
   * Ampliar los botones del HUD en Multivista de 3 a 4 acciones: `Audio 1`, `Audio 2`, `Intercambiar`, `Cambiar canal` (o `Canal 1` / `Canal 2`).
   * Al elegir `Cambiar canal`, abrir un selector compacto superpuesto dentro de `Panels` (sin cerrar Multivista) que permita:
     * Elegir la ranura destino (`Pantalla 1` o `Pantalla 2`) con izquierda/derecha.
     * Navegar una lista deduplicada de canales (`recentLiveChannels()` + `favorites("live")`) con arriba/abajo.
     * Pulsar `OK` para sintonizar inmediatamente con `c.tuneMultiSlot(targetSlot, item)` y cerrar el selector; `Atrás` vuelve al HUD sin interrumpir la reproducción.
2. **Gestión ampliada en la vista de Descargas**:
   * Inspeccionar en `build/base/smali/com/xupertv/plus/tv/NativeTvController.smali` las acciones reales soportadas para cancelar/reintentar descargas (`startDownload`, `setDownload`, `setModal("download...")`, y listado de archivos descargados locales).
   * Añadir botones navegables con D-pad en la vista `downloads` de `Panels.java`:
     * **Reintentar** cuando `getDownload()` muestre error y exista último elemento (`TvItem` o datos de descarga).
     * **Cancelar / Limpiar estado** cuando una descarga esté en curso o bloqueada en error.
     * **Listado de descargas completadas** (leyendo el directorio local de descargas/grabaciones compatible con el controlador) con acción `OK` para reproducir directamente.
3. **Verificación**:
   * Probar en `tests/unit_perf.py` la navegación D-pad del selector de canales en Multivista, la invocación de `tuneMultiSlot()` y los estados vacío / descargando / error / completado en Descargas.

---

### Fase 3: Búsqueda más ágil en TV (`src/SearchHistory.java` + `ui/com/xupertv/plus/tv/Cinema.smali`)
**Esfuerzo estimado:** medio · **Riesgo:** medio (requiere enganche en `Cinema.smali`)

**Tareas:**
1. **Historial persistente de búsquedas recientes (`src/SearchHistory.java`)**:
   * Guardar las últimas **8 búsquedas** en `SharedPreferences("ff_ui")` (clave `"recent_searches"` en formato JSON array), deduplicadas, normalizadas y ordenadas por uso más reciente.
   * Exponer métodos simples y seguros en Java: `load(Context)`, `add(Context, String)`, `remove(Context, String)` y `clear(Context)`.
2. **Integración en la pantalla de Búsqueda (`Cinema.smali` o panel auxiliar)**:
   * Al enviar una búsqueda válida (`query.trim().length() >= 2`), registrar el término con `SearchHistory.add(...)`.
   * Mostrar una fila rápida de **"Búsquedas recientes"** navegable con D-pad cuando el campo de búsqueda esté vacío (o al pulsar `Arriba` desde el teclado), con opción de ejecutar la búsqueda en un clic (`OK`) o limpiar el historial.
3. **Acceso opcional a teclado/voz del sistema (Fire TV)**:
   * Evaluar la integración con `RecognizerIntent.ACTION_RECOGNIZE_SPEECH` (verificando previamente con `PackageManager.resolveActivity(...)` si el Fire TV dispone de servicio de dictado) o un diálogo de entrada nativo del sistema mediante botón dedicado `"Voz / Teclado"`, degradando limpiamente al teclado en pantalla si no está disponible.
4. **Verificación**:
   * Pruebas unitarias en `tests/unit_perf.py` para `SearchHistory` (orden LRU, deduplicación, límite de 8 elementos, limpieza y manejo de JSON corrupto) y verificación de referencias con `tests/check.py`.

---

### Fase 4: Exportación e importación de configuración entre versiones (`src/Backup.java` + `src/Panels.java`)
**Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
1. **Formato JSON versionado de respaldo (`src/Backup.java`)**:
   * Definir un esquema limpio (`schemaVersion: 1`, `exportedAt`, `appPackage`, `ffUi`, `prefs`, `favorites`, `searchHistory`):
     * `ffUi`: `light`, `classic22` (desde `SharedPreferences("ff_ui")`).
     * `prefs`: `renderMode`, `autoplay`, `subtitlesOff` (desde `c.getPrefs()`).
     * `favorites`: listas de claves/títulos de `live`, `movie`, `series` (desde `c.favorites(...)`).
     * `searchHistory`: términos recientes de `SearchHistory`.
   * Definir ubicación accesible entre instalaciones paralelas (`com.xupertv.ff22.tv` ↔ `com.xupertv.ffpr.tv`):
     * Priorizar un directorio compartido accesible en Fire OS (por ejemplo `Download/XuperFF/backup.json` cuando haya permiso de escritura/lectura) con respaldo automático en `getExternalFilesDir(null)/xuper_ff_backup.json` y mensaje claro en pantalla indicando la ruta exacta usada.
   * Ejecutar lectura y escritura de archivo fuera del hilo UI (hilo dedicado) con validación estricta de tamaño (< 512 KB) y formato JSON antes de aplicar cambios.
2. **Submenú de Respaldo en Ajustes (`src/Panels.java`)**:
   * Agregar la opción **"Respaldo de datos"** dentro de `Ajustes` con submenú D-pad:
     * `Exportar configuración`
     * `Importar configuración`
     * `Volver`
   * Mostrar retroalimentación visible en el panel derecho con el resultado de la operación (fecha, ruta del archivo, cantidad de preferencias y favoritos aplicados o motivo de error).
3. **Verificación**:
   * Pruebas unitarias en `tests/unit_perf.py` de serialización, deserialización, validación de esquema/tamaño, tolerancia a campos faltantes o JSON inválido y restauración idempotente sin duplicar favoritos.

---

### Fase 5: Pruebas integrales, compilación de APK de pruebas y validación en Fire TV
**Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
1. **Pruebas automatizadas y compilación del canal Pruebas**:
   * Ampliar `tests/unit_perf.py` con las pruebas de las Fases 1–4 y actualizar `build.sh` (`d8`) para incluir `SearchHistory*.class` y `Backup*.class` en `classes5.dex`.
   * Compilar el APK de pruebas (`BUILD_FLAVOR=pruebas`, incrementando `VERSION_NAME` y `VERSION_CODE`, p. ej. `2.2p2` / `21`) con el keystore persistente de pruebas (`keystore-pruebas.jks`).
   * Verificar `tests/check.py`, `tests/navigation.py`, `tests/unit_perf.py`, `apksigner verify`, `zipalign -c` y `aapt2 dump badging`.
2. **Checklist de validación en Fire TV físico**:
   * Actualizar sobre la versión previa de pruebas usando `adb install -r` confirmando que no se pierden datos.
   * Probar botones físicos del mando Fire TV (`Play/Pause`, `FF`, `RW`, `Info`) en películas, series, TV en vivo y `FastTV`.
   * Cambiar el canal de Pantalla 1 y Pantalla 2 en Multivista sin salir del modo dual.
   * Probar reintento/cancelación y apertura en la vista de Descargas.
   * Ejecutar búsquedas, cerrar/reabrir la app y reutilizar una búsqueda reciente desde el historial.
   * Exportar configuración desde un canal e importarla en el otro comprobando que `Modo ligero`, preferencias de reproducción y búsquedas recientes se restauran correctamente.

---

## Orden recomendado de ejecución

| Orden | Fase | Estado | Impacto en UX | Dependencias |
| :---: | --- | --- | --- | --- |
| 1 | **Fase 1** (Teclas multimedia en `Panels` y `FastTV`) | Pendiente | Control natural con todos los botones del mando Fire TV | Ninguna |
| 2 | **Fase 2** (Multivista y Descargas en `Panels`) | Pendiente | Cambio de canal sin salir de Multivista y control real de descargas | Ninguna |
| 3 | **Fase 3** (Búsquedas recientes / voz en `Cinema`) | Pendiente | Menos pulsaciones en el teclado de TV al buscar títulos | Ninguna |
| 4 | **Fase 4** (Exportar/Importar respaldo JSON) | Pendiente | Migración sencilla entre versiones y entre Oficial/Pruebas | Fase 3 *(opcional para incluir historial de búsqueda)* |
| 5 | **Fase 5** (Pruebas, APK `2.2p2` y Fire TV) | Pendiente | Validación integral e instalación *in-place* sin regresiones | Fases 1–4 |

---

## Riesgos y mitigaciones

* **Ediciones en `Cinema.smali` y `FastTV.smali`**: minimizar los cambios manuales en Smali manteniendo la lógica compleja en clases Java (`src/`), y validar siempre con `tests/check.py` y compilación completa con Apktool antes de dar por cerrada cada fase.
* **Permisos de almacenamiento en Fire OS / Android 11+ (Scoped Storage)**: si el sistema bloquea acceso directo a `/sdcard/Download` para el respaldo JSON, `Backup.java` debe degradar sin fallar a `getExternalFilesDir(null)` mostrando la ruta exacta (accesible vía `adb pull`/`adb push` o gestor de archivos).
* **Conflictos de teclas con el sistema Fire OS**: `KEYCODE_HOME`, `KEYCODE_VOLUME_UP/DOWN/MUTE` deben seguir sin interceptarse; solo capturar teclas multimedia cuando la reproducción esté activa y no exista un diálogo modal abierto.
* **Regresiones de rendimiento en `onDraw`**: respetar [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) evitando asignaciones en bucles de dibujo y manteniendo todas las operaciones de disco de `Backup` y `SearchHistory` fuera del hilo UI.
