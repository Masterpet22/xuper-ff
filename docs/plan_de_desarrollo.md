# Plan de desarrollo — Mejor contraste del *backdrop* y progreso en *Continuar viendo* (Propuesta #4)

**Objetivo:** reforzar la legibilidad de textos, logos y controles sobre *backdrops* muy claros o con texto incrustado mediante un degradado multicapa de alto contraste (izquierdo, inferior y superior) con **0 asignaciones en `onDraw`**, y mostrar el tiempo restante precalculado junto a la barra de progreso en la ficha cuando el título forme parte de *Continuar viendo* (p. ej. `"Restan 42 min"` o `"T1 · E3 · Restan 24 min"`), respetando [`reglas_de_interfaz.md`](reglas_de_interfaz.md), [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo:** `mejoras`
**Propuesta origen:** Propuesta #4 en [`mejoras_propuestas.md`](mejoras_propuestas.md) (*En curso*).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.4p4`, `VERSION_CODE=41`).

---

## Diagnóstico de partida

* En `ui/com/xupertv/plus/tv/Cinema.smali` (`hero(TvItem, JSONObject, int height)`, líneas 5212–5296):
  * El *backdrop* se dibuja en `x = 320..1280`, `y = 0..h` (`h = 555` en ficha principal, `h = 320` en *Temporadas y episodios*, `h = 470` en *hero* de Inicio).
  * El degradado izquierdo actual (`fade(320, 0, 600, h, 0xff070707, 0x00070707, false)`) decae linealmente en solo 2 paradas y pierde demasiada opacidad entre `x = 460` y `x = 694`, justo donde se ubican el título/logo, las píldoras de género, las 3 líneas de sinopsis (`w = 620 px`) y la línea de créditos (`w = 640 px`).
  * El degradado inferior actual comienza en `0.44 * h` con 2 paradas lineales (`0x00070707 → 0xff070707`), resultando corto detrás de la sinopsis, la barra de progreso y los botones, y no existe un velo superior sutil para proteger la marca `XUPER FF` y el avatar sobre fondos claros.
  * Además, cada llamada a `Cinema.fade(...)` instancia `new LinearGradient(...)` en cada fotograma (`onDraw`).
* En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, líneas 1965–1977):
  * Cuando `Cinema.resume()` devuelve un elemento de `c.history()` (película o episodio visto de una serie), solo se dibuja la barra roja (`bar(resume, 54f, 304f, 380f)`) sin indicar cuánto tiempo falta para terminar ni qué episodio corresponde en el caso de series, a diferencia de `Cinema.history()` que sí calcula el restante en minutos.

---

## Fase 1 — Degradado multicapa de alto contraste en `DetailMeta.java` y `Cinema.smali`

- [x] **1.1. Implementar `DetailMeta.drawHeroScrim(Cinema v, int height)` con 0 asignaciones en `onDraw`**
  - En `src/DetailMeta.java`, inicializar estáticamente (`static`) tres `LinearGradient` multi-parada normalizados (`0..1`), una `Matrix` reutilizable y un `Paint` dedicado para pintar el velo sobre el *backdrop* mediante `setLocalMatrix(...)` sin instanciar objetos durante `onDraw`:
    * **Degradado izquierdo ampliado** (`x = 320..1120`, `w = 800 px`, ampliado desde `600 px`): `0.00 → #FF070707`, `0.26 → #EC070707` (~92 %), `0.50 → #B8070707` (~72 % cubriendo toda la columna de lectura `x = 54..694`), `0.74 → #4D070707` (~30 %) y `1.00 → #00070707` para mantener nítida la composición derecha del *backdrop*.
    * **Degradado inferior ampliado** (`y = 0.36 * h`, altura `0.64 * h`, ampliado desde `0.44 * h` / `0.56 * h`): `0.00 → #00070707`, `0.35 → #38070707`, `0.68 → #B8070707`, `0.90 → #F5070707`, `1.00 → #FF070707` para reforzar la zona de sinopsis, progreso y botones y fundir suavemente con la fila inferior.
    * **Velo superior sutil** (`y = 0..84`, `#99070707 → #00070707`) para garantizar contraste de `XUPER FF` y del avatar de perfil en fondos claros.
  - Garantizar comportamiento seguro si `v == null`, `v.g == null` o `height <= 0`.
- [x] **1.2. Conectar `Cinema.hero(...)` con `DetailMeta.drawHeroScrim(...)`**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`hero()`), reemplazar las dos llamadas `fade(...)` que se pintan encima de `pic(...)` por `DetailMeta.drawHeroScrim(this, p3)` (beneficiando automáticamente ficha principal `h = 555`, *Temporadas y episodios* `h = 320` y *hero* de Inicio `h = 470`, y eliminando 2 asignaciones de `LinearGradient` por fotograma).

---

## Fase 2 — Precalcular el tiempo restante de *Continuar viendo* en `DetailMeta.java` y `Panels.java`

- [x] **2.1. Resolver y formatear el progreso en `DetailMeta.State` fuera de `onDraw`**
  - Añadir en `src/DetailMeta.java` `findResume(TvItem detail, List<TvItem> history)` con la misma regla de coincidencia de `Cinema.resume()` (`entry.getKey().equals(detail.getKey())` o `entry.getSeriesId().equals(detail.getId())`).
  - Extender `DetailMeta.State` con la firma de caché del progreso (`resumeKey`, `resumePosSec`, `resumeDurSec`, `resumeCompleted`, `resumeSeason`, `resumeEpisode`) y las salidas precalculadas `progressText` (`String`) y `progressCompleted` (`boolean`), recalculadas únicamente en `DetailMeta.resolve(...)` cuando cambien.
  - Implementar `formatRemaining(TvItem resume)` con reglas claras en español (coherentes con `Cinema.history()` usando `Math.ceil((duration - position) / 60.0)`):
    * Si `completed` o restante `≤ 0`: `"Visto"`.
    * Si `1 min`: `"Resta 1 min"`; si `2..59 min`: `"Restan X min"` (p. ej. `"Restan 42 min"`).
    * Si `≥ 60 min`: `"Restan H h M min"` (o `"Restan H h"` cuando `M == 0`).
    * Si es un episodio de serie con `season > 0 && number > 0`, anteponer `"T<S> · E<N> · "` (p. ej. `"T1 · E3 · Restan 24 min"` o `"T1 · E3 · Visto"`).
    * Si `!completed && (duration <= 0 || position <= 0)`, devolver `""` (sin etiqueta huérfana).
- [x] **2.2. Sincronizar el historial activo desde `Panels.sync(Cinema)`**
  - En `src/Panels.java`, pasar `c.history()` (o el ítem resuelto con `DetailMeta.findResume(det, c.history())`) a `DetailMeta.resolve(...)` manteniendo una sobrecarga compatible para pruebas existentes, asegurando que al regresar del reproductor el tiempo restante se actualice al instante.

---

## Fase 3 — Renderizar la barra de progreso y la etiqueta de tiempo restante en la ficha

- [x] **3.1. Implementar `DetailMeta.drawProgress(Cinema v, TvItem resume)` con 0 asignaciones en `onDraw`**
  - En `src/DetailMeta.java`, añadir `drawProgress(Cinema v, TvItem resume)`:
    * Validar que `resume != null` y que tenga progreso visible (`resume.getCompleted() || (resume.getDuration() > 0 && resume.getPosition() > 0)`).
    * Dibujar la barra Cinema en `x = 54f`, `y = 304f`, `w = 248f` (`v.bar(resume, 54f, 304f, 248f)`).
    * Pintar la cadena precalculada `st.progressText` justo a la derecha de la barra (`x = 314f`, línea base `y = 310f`, `15 px`, `WHITE` / `RATING_HIGH` para `"Visto"`, ancho máximo `380 px` para mantenerse dentro de `x ≤ 694 px` y respetar `8 px` de aire sobre el primer botón en `y = 318`).
- [x] **3.2. Delegar el bloque de progreso de `Cinema.detail()` a `DetailMeta.drawProgress(...)`**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`), sustituir la llamada directa `bar(v1, 54f, 304f, 380f)` por `DetailMeta.drawProgress(this, v1)`, preservando sin cambios la lógica de `"▶  Reanudar"` / `"▶  Reproducir"`, los 4 botones y la fila *"Más del catálogo"*.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.4p4` (`versionCode 41`) y validación en Fire TV

- [x] **4.1. Ampliar `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Actualizar stubs de `android.graphics` en `tests/unit_perf.py` (`Matrix`, `Shader.setLocalMatrix`, constructor multi-parada de `LinearGradient` y `MockItem.position`/`completed`/`seriesId`) y añadir pruebas unitarias para:
    * `DetailMeta.drawHeroScrim(...)` en alturas `555`, `470`, `320` y casos límite (`h <= 0`).
    * `DetailMeta.findResume(...)` y `DetailMeta.formatRemaining(...)`: películas en progreso (`Resta 1 min`, `Restan 42 min`, `Restan 1 h 15 min`, `Restan 2 h`), títulos completados (`Visto`), episodios de series (`T1 · E3 · Restan 24 min`, `T1 · E3 · Visto`), sin progreso válido (`""`) y refresco automático al cambiar `position` o `completed`.
    * `DetailMeta.drawProgress(...)`: renderizado de barra compacta + etiqueta precalculada y omisión limpia sin progreso.
  - Verificar en `verify_bytecode` (`javap -c -p`) **0 asignaciones (`new`)** en `DetailMeta.drawHeroScrim(...)`, `DetailMeta.drawProgress(...)` y demás métodos `DetailMeta.draw*`, más la integridad de referencias en `Cinema.smali`.
  - Ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
- [x] **4.2. Compilar `Xuper-FF-2.4p4-FireTV-pruebas.apk` (`versionCode 41`), auditar en Fire TV (`10.0.0.56:5555`) y cerrar propuesta**
  - Compilar, alinear (`zipalign -c -p 4`), firmar con `keystore-pruebas.jks` y verificar `apksigner verify` (v2/v3), `aapt2 dump badging` (`com.xupertv.ffpr.tv` / `Xuper PR` / `2.4p4` / `41`) y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` en el Fire TV físico y validar visualmente con capturas:
    * Pantalla de Inicio (*hero*): contraste nítido del texto y marca sobre el *backdrop* sin ocultar la composición derecha.
    * Ficha de película en *Continuar viendo* (con progreso activo): contraste sobre *backdrop* claro, barra roja + `"Restan X min"` alineado sin solapar créditos ni botones.
    * Ficha de serie (con episodio en progreso o sin progreso) y película sin progreso: sin etiquetas huérfanas, sin interfaz clásica y **0 errores** en Logcat.
  - Cierre obligatorio: marcar todas las tareas `[x]` en este plan, marcar la **Propuesta #4** como `[x]` **Completada** (`2.4p4`, `versionCode 41`) en [`mejoras_propuestas.md`](mejoras_propuestas.md) y actualizar la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
