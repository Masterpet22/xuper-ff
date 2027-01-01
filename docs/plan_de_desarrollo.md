# Plan de desarrollo — Detalle enriquecido del episodio enfocado en *Temporadas y episodios* (Propuesta #5)

**Objetivo:** mostrar en la vista de **Temporadas y episodios** un panel **100 % Cinema** con el detalle enriquecido del episodio enfocado —**título completo en hasta 2 líneas sin recortes, temporada/episodio, duración, calidad (si existe) y progreso visto/restante con barra dedicada**— además de enriquecer la lectura de las tarjetas de episodios y añadir leyenda de mando con contador, manteniendo **0 asignaciones en `onDraw`** y respetando [`reglas_de_interfaz.md`](reglas_de_interfaz.md), [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo:** `detalle`
**Propuesta origen:** Propuesta #5 en [`mejoras_propuestas.md`](mejoras_propuestas.md) (*En curso*).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.4p5`, `VERSION_CODE=42`).

---

## Diagnóstico de partida

* En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, rama `if-eqz ep`, líneas 1555–1960):
  * El *hero* usa altura `h = 320 px` (`y = 0..320`, ya protegido por `DetailMeta.drawHeroScrim`) y el título/logo de la serie termina en `y = 148..150`.
  * La columna izquierda de temporadas ocupa `x = 47..276` (con encabezado `"Episodios"` en `(52, 250)`) y la columna derecha de episodios ocupa `x = 306..1220` (`w = 914 px`), iniciando en `y = 282` con 3 tarjetas de `120 px` (`y = 282..662`, paso `130 px`).
  * El espacio superior derecho **`x = 306..1220`, `y = 156..268` (`914 × 112 px`)** está completamente libre sobre la lista de episodios, y el pie **`y = 668..706`** está libre para la leyenda de mando (`y = 692`) y el contador `(x + 1) / total`.
  * Actualmente cada tarjeta de episodio solo dibuja `"Episodio N"` y una línea simple truncada con `ep.getName()` (sin mostrar duración, temporada/episodio, título completo cuando es largo ni estado textual de progreso), y no existe un panel de resumen del capítulo enfocado.
  * Además, los episodios devueltos por `c.getEpisodes()` pueden necesitar cruce con `c.history()` (por `key`) para reflejar al instante la posición, duración y estado `completed` más recientes tras reproducir un episodio.

---

## Fase 1 — Estado precalculado y cruce con historial para el episodio enfocado (`DetailMeta.java` + `Api.java` + `Panels.java`)

- [x] **1.1. Declarar accesos de episodios en `src/Api.java` y diseñar el estado en `DetailMeta.java`**
  - Declarar en `src/Api.java` los campos/métodos reales ya presentes en `Cinema.smali` (package-private): `boolean ep, seasonFocus; int season; java.util.ArrayList seasons; native List<TvItem> list();`.
  - Crear en `src/DetailMeta.java` el subestado `EpisodeState` (o campos dedicados en `DetailMeta.State`) con firma de caché (`epKey`, `epSeason`, `epNumber`, `epPosSec`, `epDurSec`, `epCompleted`, `epIndex`, `epTotal`, `epSeasonFocus`) para precalcular **fuera de `onDraw`**:
    * **Título completo envuelto en hasta 2 líneas** (`String[] epTitleLines = new String[2]`, `20 px` bold, `w ≤ 860 px`, limpiando prefijos redundantes si aplica y truncando solo al final de la 2.ª línea si excede).
    * **Etiqueta de temporada/episodio y metadatos** (`epMetaText`, p. ej. `"Temporada 1 · Episodio 3 · 54 min"` o `"T1 · E3 · 54 min · HD"`, omitiendo duración/calidad cuando falten sin dejar separadores huérfanos `·`).
    * **Estado de progreso y porcentaje** (`epProgressText`, `epProgressRatio`, `epHasProgress`, `epCompleted`):
      - Cruzar el episodio enfocado con `c.history()` por `key` (`findEpisodeHistory(TvItem ep, List<TvItem> history)`) tomando los valores más completos de `position`, `duration` y `completed`.
      - Formatear el estado: `"Completado · 100 %"` (`RATING_HIGH`) si está visto, `"Visto XX % · Restan Y min"` (o `"Visto XX % · Restan H h M min"`) si tiene progreso parcial, o `"Sin reproducir"` (`DIM`) si no ha iniciado.
    * **Contador y leyenda** (`epCounterText`, p. ej. `"3 / 9"`).
- [x] **1.2. Sincronizar el episodio enfocado desde `Panels.sync(Cinema)`**
  - En `src/Panels.java`, cuando `v.ep` esté activo sobre un detalle de serie, resolver el episodio actualmente enfocado (`v.list().get(v.x)` dentro de rango) y llamar a `DetailMeta.resolveEpisode(detailMeta, focusedEp, v.x, v.count(), v.seasonFocus, c.history())`, invalidando la vista si cambió el episodio, el progreso o el foco.

---

## Fase 2 — Panel Cinema de detalle del episodio enfocado (`DetailMeta.drawEpisodePanel`)

- [x] **2.1. Implementar `DetailMeta.drawEpisodePanel(Cinema v)` con 0 asignaciones en `onDraw`**
  - En `src/DetailMeta.java`, dibujar la tarjeta Cinema en la zona libre superior derecha **`x = 306`, `y = 156`, `w = 914`, `h = 112`** (`x = 306..1220`, dejando `14 px` de aire sobre la primera tarjeta de episodio en `y = 282` y sin solapar `"Episodios"` en `(52, 250)` ni el título/logo en `y ≤ 150`):
    * Contenedor `CARD_BG` (`#EB121216`) con borde sutil `#FF2B2B34`, radio `10 px` y barra lateral izquierda `RED` (`#FFE50914`, `4 px`).
    * **Fila superior (`y = 182`)**: insignia compacta `T<S> · E<N>` (estilo badge oscuro con acento) + metadatos de duración/calidad (`54 min · HD`) + estado textual de progreso a la derecha (`Visto 42 % · Restan 31 min` / `Completado` en `RATING_HIGH` / `Sin reproducir` en `DIM`).
    * **Cuerpo central (`y = 210` y `y = 234`)**: título completo del episodio en hasta **2 líneas** (`20 px` bold `WHITE`, `w ≤ 860 px`) sin recortes en títulos largos.
    * **Franja inferior (`y = 252`)**: si el episodio tiene progreso (`epHasProgress`), barra horizontal Cinema (`h = 5 px`, fondo `#88BBBBBB` + relleno `RED` o `RATING_HIGH` si completado, ancho `260 px` en `x = 326..586`) + resumen compacto a la derecha; si no tiene progreso, resumen discreto de posición en la temporada (`epMetaSubtext`).
    * **Pie de pantalla (`y = 692`)**: leyenda Cinema `"↑ ↓ Elegir · ← Temporadas · → Episodios · OK Reproducir · Atrás Volver"` en `x = 52` (`DIM`, `15 px`) y contador precalculado `"3 / 9"` alineado a la derecha (`x ≤ 1220`), sin solapar las 3 tarjetas (`y = 282..662`).
  - Garantizar **0 asignaciones (`new`)** en `drawEpisodePanel(...)` y respaldo limpio si la lista de episodios está vacía o cargando (`"Sin episodios disponibles"`).

---

## Fase 3 — Integración en `Cinema.smali` (`detail()`, rama `ep`) y refresco inmediato en D-pad

- [x] **3.1. Conectar `DetailMeta.drawEpisodePanel(this)` en `Cinema.smali` (`detail()`)**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, rama `if-eqz ep`), invocar `DetailMeta.drawEpisodePanel(this)` antes del `return-void` (sin modificar la geometría de las temporadas ni de las 3 tarjetas de episodios en `y = 282..662`, y conservando la barra de progreso individual en cada tarjeta).
- [x] **3.2. Garantizar actualización inmediata del panel al mover D-pad (`↑ ↓ ← →`)**
  - Verificar que al desplazarse por episodios (`v.x`) o cambiar de temporada (`v.season` / `v.seasonFocus`), el panel se actualice en el mismo fotograma sin esperar al temporizador de `Cinema.run()` (llamando a `DetailMeta.syncEpisode(this)` o asegurando sincronización antes de pintar / en el flujo de `Panels.sync`, manteniendo **0 asignaciones en `draw*`**).
  - Nota de arquitectura: si `Cinema.detail()` invoca `DetailMeta.drawEpisodePanel(this)` cuando el usuario pulsa `↑`/`↓` en `Cinema.key()`, asegurar que el refresco de `EpisodeState` se dispare en `Panels.key(...)` / `Cinema.key()` o desde un hook dedicado sin meter asignaciones dentro de `drawEpisodePanel(...)`.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.4p5` (`versionCode 42`) y validación en Fire TV

- [x] **4.1. Ampliar `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir en `tests/unit_perf.py` pruebas unitarias completas para:
    * `DetailMeta.resolveEpisode(...)` y cruce con `c.history()`: episodio sin progreso (`"Sin reproducir"`), episodio con progreso parcial (`"Visto 40 % · Restan 30 min"`, `"Visto 50 % · Restan 1 h 5 min"`), episodio completado (`"Completado · 100 %"`), duración desde episodio o historial, calidad opcional sin separadores huérfanos y títulos largos envueltos en 2 líneas completas sin recorte prematuro.
    * `DetailMeta.drawEpisodePanel(...)`: renderizado de las 2 líneas de título, badge `T·E`, duración, barra/texto de progreso, leyenda de mando y contador `"3 / 9"`, más degradación limpia con lista vacía.
    * Sincronización inmediata al cambiar de episodio (`v.x`) o de temporada (`v.seasonFocus`).
  - Verificar en `verify_bytecode` (`javap -c -p`) **0 asignaciones (`new`)** en `DetailMeta.drawEpisodePanel(...)` y ausencia de llamadas a `resolveEpisode` / `formatRemaining` dentro de `drawEpisodePanel`, más la delegación desde `Cinema.detail()` (rama `ep`).
  - Ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
- [x] **4.2. Compilar `Xuper-FF-2.4p5-FireTV-pruebas.apk` (`versionCode 42`), auditar en Fire TV (`10.0.0.56:5555`) y cerrar propuesta**
  - Compilar, alinear (`zipalign -c -p 4`), firmar con `keystore-pruebas.jks` y verificar `apksigner verify` (v2/v3), `aapt2 dump badging` (`com.xupertv.ffpr.tv` / `Xuper PR` / `2.4p5` / `42`) y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` en el Fire TV físico y validar visualmente con capturas en *Temporadas y episodios* (p. ej. *El juego del calamar* y otra serie con títulos largos):
    * Episodio 1 enfocado (con y sin progreso): panel Cinema superior derecho sin solapar el título/logo ni `"Episodios"` ni la primera tarjeta, título completo visible en 2 líneas, temporada/episodio, duración y progreso claros.
    * Navegación con `↓` al episodio 2 y 3, cambio de temporada con `←` / `↓` / `→`: actualización inmediata del panel y del contador (`X / N`), leyenda inferior limpia en `y = 692`, **0 apariciones** de interfaz clásica y **0 errores** en Logcat.
  - Cierre obligatorio: marcar todas las tareas `[x]` en este plan, marcar la **Propuesta #5** como `[x]` **Completada** (`2.4p5`, `versionCode 42`) en [`mejoras_propuestas.md`](mejoras_propuestas.md) y actualizar la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
