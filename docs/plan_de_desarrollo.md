# Plan de desarrollo — Migración total de modales y diálogos a interfaz Cinema

**Objetivo:** eliminar por completo cualquier invocación visual de la interfaz clásica (Jetpack Compose / `v.base`) desde los menús, opciones, reproductor, grabaciones y deportes, reemplazando todos los modales y rutas delegadas por diálogos y submenús propios dibujados en **Cinema** (`src/Modals.java` + `src/Panels.java`), respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.3p5`, `VERSION_CODE=33`).

---

## Alcance: puntos que todavía exponen la interfaz clásica (`v.base`)

1. **Ajustes rápidos**:
   * `Reproducción → Búfer de reproducción` (`c.setModal("buffer")`)
   * `Red` (`c.setModal("network")`)
   * `Licencias` (`c.setModal("licenses")`)
2. **Perfiles y Control parental**:
   * `Cambiar de perfil` / `Más → Perfiles` (`c.setRoute("profiles")`)
   * `Control parental`: `Activar o desactivar` (`"parental-enabled"`), `Cambiar PIN` (`"parental-pin"`), `Categorías protegidas` (`"parental-categories"`), `Canales protegidos` (`"parental-channels"`) y desbloqueo de contenido protegido (`"unlock"`).
3. **Reproductor, Grabaciones y Deportes**:
   * HUD del reproductor: `Audio` (`"audio"`), `Subtítulos` (`"subtitle"`) y `Grabar` (`"record"`).
   * `Grabaciones`: confirmación `Eliminar grabación` (`"record-delete"`).
   * `Deportes`: selector de señales (`"sports-signals"`).
4. **Marco de respaldo (`Panels.dialog()`)**:
   * Retirar la escala/exposición de `v.base` al 89 % para que nunca vuelva a asomarse la vista clásica detrás de un diálogo.

---

## Fase 1 — Motor de diálogos Cinema (`src/Modals.java`) + `Búfer`, `Red` y `Licencias`

- [x] **1.1. Crear `src/Modals.java`, ampliar `src/Api.java` y actualizar `build.sh`**
  - Declarar en `src/Api.java` los métodos públicos reales verificados en `NativeTvController`: `getDiagnostics()`, `getServer()`, `testNetwork()`, `getCatalogReady()`, `getCatalogMessage()`, `getAccount()`, `selectProfile(JSONObject, String)`, `profileAction(String, String, String, int, String)`, `parentalEnabled(boolean, String)`, `pin(String, String, String, String)`, `parentalBlock(TvItem, String, String, String)`, `unlock(String)`, `getCategories()`, `getCatalogs()`, `getPlayback()`, `getSportsActiveStreams()`, `getSportsActiveTitle()`, `playSportsItem(TvItem, boolean)` y `getModalData()`.
  - Crear `src/Modals.java` con manejo de estado, navegación D-pad (`key`) y dibujo (`draw`) 100 % Cinema (fondo oscuro opaco sin `v.base`, sin asignaciones en `onDraw` y con constantes reutilizables), y añadir `Modals*.class` a `build.sh`.
- [x] **1.2. Migrar `Búfer de reproducción`, `Red` y `Licencias` a Cinema**
  - **`Búfer de reproducción`**: selector D-pad (`5 s`, `10 s`, `15 s`, `20 s`, `30 s`) leyendo `getPrefs().optInt("bufferMs", 10000)` y guardando vía `c.setting("bufferMs", ms)`.
  - **`Red`**: panel con estado del catálogo (`getCatalogReady()` / `getCatalogMessage()`), información del servidor (`getServer()`), diagnóstico en vivo (`getDiagnostics()`) y botón `Probar conexión` (`c.testNetwork()`).
  - **`Licencias`**: panel desplazable de licencias y créditos en estilo Cinema (Media3/ExoPlayer, LibVLC, FFmpeg, AndroidX, etc.).
  - En `Panels.select()`, abrir estos diálogos vía `Modals` en lugar de `c.setModal("buffer" | "network" | "licenses")`.

---

## Fase 2 — Perfiles y Control parental en Cinema (con teclado PIN propio)

- [x] **2.1. Implementar teclado numérico PIN reutilizable y pantalla de `Perfiles` en Cinema**
  - Añadir en `Modals.java` un teclado PIN D-pad de 4 dígitos (`0-9`, `Borrar`, `Confirmar`, `Cancelar`) con enmascarado (`●`), mensajes de estado y cierre limpio con `Atrás`.
  - Implementar la gestión de **Perfiles** en Cinema leyendo `c.getAccount()`: listar perfiles con avatar y distintivo del perfil activo, cambiar de perfil (`c.selectProfile(profile, pin)` pidiendo PIN si el perfil lo requiere), crear nuevo perfil (diálogo de texto del sistema + `c.profileAction("create", ...)`), gestionar PIN del perfil (`c.pin(...)`) y eliminar perfil secundario (`c.profileAction("delete", ...)`).
  - Reemplazar `c.setRoute("profiles")` en `Ajustes`, `Más` y el avatar superior (`Cinema.smali` si corresponde) por el panel de `Modals`.
- [x] **2.2. Migrar todo `Control parental` y desbloqueo (`unlock`) a Cinema**
  - **`Activar o desactivar`**: confirmar con PIN parental mediante `c.parentalEnabled(!enabled, pin)`.
  - **`Cambiar PIN`**: flujo de PIN actual + PIN nuevo mediante `c.pin("parental", "", curPin, newPin)`.
  - **`Categorías protegidas`** y **`Canales protegidos`**: listas desplazables con filtro y estado de bloqueo (`[Bloqueado]` / `[Libre]`) invocando `c.parentalBlock(...)` con verificación de PIN cuando sea necesario.
  - **Desbloqueo al abrir contenido protegido (`unlock`)**: interceptar cuando `NativeTvController` solicite `modal="unlock"` (sin mostrar `v.base`) y resolverlo desde el teclado PIN de Cinema llamando a `c.unlock(pin)` y limpiando `c.setModal("")`.

---

## Fase 3 — Diálogos de Reproductor (`Audio`, `Subtítulos`, `Grabar`), `Grabaciones` y `Deportes`

- [x] **3.1. Migrar selectores de `Audio`, `Subtítulos` y `Grabar` del HUD del reproductor**
  - **`Audio`**: leer pistas desde `c.getPlayback()` (`audioTracks` y pista activa) y aplicar selección con `c.control("audio", trackId)` (o mostrar aviso limpio si solo hay una pista disponible).
  - **`Subtítulos`**: listar `Desactivados` + pistas de `subtitleTracks` desde `c.getPlayback()`, alternando `c.control("subtitle", ...)` / `c.setting("subtitlesOff", ...)`.
  - **`Grabar`**: selector de duración en Cinema (`15 min`, `30 min`, `60 min`, `90 min`, `120 min`) invocando `c.record(minutes)`.
- [x] **3.2. Migrar `Eliminar grabación`, `Señales deportivas` y sellar el respaldo de `v.base`**
  - **`Eliminar grabación`**: confirmación propia en Cinema (`Cancelar` / `Eliminar`) invocando `c.recording("delete", item)` sin llamar a `c.setModal("record-delete")`.
  - **`Señales deportivas`**: interceptar `modal="sports-signals"`, listar `c.getSportsActiveStreams()` con el título `c.getSportsActiveTitle()` y reproducir la señal elegida vía `c.playSportsItem(...)` limpiando `c.setModal("")`.
  - **Blindaje final en `Panels.sync()` / `Panels.dialog()`**: eliminar la exposición escalada (`0.89f`) de `v.base` para todos los modales migrados (dejando únicamente un fondo Cinema limpio si llegara a surgir un modal externo no contemplado).

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.3p5` (`versionCode 33`) y validación en Fire TV

- [x] **4.1. Añadir pruebas en `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir pruebas unitarias para `Modals.java`: `Búfer` (`bufferMs`), `Red` (`testNetwork`), `Licencias`, teclado PIN, `Perfiles` (`selectProfile` / `profileAction`), `Control parental` (`parentalEnabled`, `pin`, `parentalBlock`, `unlock`), `Audio`/`Subtítulos`/`Grabar`, `Eliminar grabación` y `Señales deportivas`.
  - Verificar ausencia de asignaciones en `onDraw` y ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
- [x] **4.2. Compilar `Xuper-FF-2.3p5-FireTV-pruebas.apk` (`versionCode 33`) y auditar en Fire TV físico (`10.0.0.56:5555`, `AFTSSS`)**
  - Compilar, firmar y verificar `apksigner verify` (v2/v3), `zipalign -c 4`, `aapt2 dump badging` y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` y comprobar visualmente con capturas en Fire TV todos los diálogos (`Búfer`, `Red`, `Licencias`, `Perfiles`, `Control parental`, `Audio`/`Subtítulos`/`Grabar`, `Eliminar grabación`, `Señales deportivas`): **0 apariciones de la interfaz clásica**, **0 superposiciones** y **0 errores** en Logcat.
