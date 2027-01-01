# Plan de desarrollo — Sinopsis, título limpio, duración y miniaturas de episodios desde TMDB (Propuesta #6)

**Objetivo:** aprovechar la API v3 de TMDB (`/3/tv/{tmdb_id}/season/{temporada}?language=es-MX`, **1 sola petición por temporada** cacheada 24 h en el hilo daemon `FF-TMDB`) para enriquecer **Temporadas y episodios** con la **descripción/sinopsis de cada episodio**, su **título limpio en español**, su **duración real**, su **calificación** y su **miniatura propia (`still_path`)**, manteniendo **0 asignaciones en `onDraw`** y respetando [`reglas_de_interfaz.md`](reglas_de_interfaz.md), [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo:** `episodios-tmdb`
**Propuesta origen:** Propuesta #6 en [`mejoras_propuestas.md`](mejoras_propuestas.md) (*En curso*).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.4p6`, `VERSION_CODE=43`).

---

## Diagnóstico de partida

* En `src/Tmdb.java`:
  * `fetchDetails(...)` ya resuelve el `id` numérico de la serie en TMDB y obtiene el JSON completo en `extractSummary(JSONObject, boolean)`, pero `Tmdb.Summary` todavía no conserva `tmdbId`, por lo que no puede solicitar el detalle de temporadas.
* En la auditoría de `2.4p5` sobre *Temporadas y episodios* (*El juego del calamar*):
  * El portal entrega nombres técnicos como `"El juego del calamar Temporada 1_El juego del calamar T1-01"`, duración `0` y repite la misma portada de la serie en los 9 episodios, sin sinopsis del capítulo.
  * Con una sola consulta `tv/{tmdbId}/season/{season}?language=es-MX` por temporada se obtienen `name`, `overview`, `runtime`, `vote_average`, `air_date` y `still_path` (`https://image.tmdb.org/t/p/w300/...`) para todos los capítulos de esa temporada a la vez.

---

## Fase 1 — Caché y consulta por temporada en `src/Tmdb.java`

- [x] **1.1. Conservar `tmdbId` en `Tmdb.Summary` y modelar `Tmdb.EpisodeInfo`**
  - Añadir `final int tmdbId` a `Tmdb.Summary` (conservando todos los constructores sobrecargados existentes) y poblarlo desde `details.optInt("id")` en `extractSummary(JSONObject, boolean)`.
  - Definir la clase inmutable `Tmdb.EpisodeInfo` (`int episodeNumber`, `String name`, `String overview`, `int runtime`, `double rating`, `String stillUrl`, `String airDate`) y el normalizador seguro `Tmdb.normalizeStillUrl(String)` (prefijo `https://image.tmdb.org/t/p/w300` para rutas relativas `/...`, validado con `PosterLoader.normalizeUrl` y `URI`).
  - Implementar `Tmdb.extractSeasonEpisodes(JSONObject seasonJson)` devolviendo un mapa/arreglo indexado por `episode_number`.
- [x] **1.2. Implementar caché LRU de temporadas y `Tmdb.prefetchSeason(...)` en segundo plano**
  - Añadir cachés dedicados (`SEASON_CACHE` LRU de 24 temporadas con TTL de 24 h, `SEASON_MISS` de 10 min y `SEASON_IN_FLIGHT` para deduplicar solicitudes concurrentes), limpiados también al cambiar la credencial en `updateCredential(...)`.
  - Implementar `Tmdb.cachedEpisode(int tmdbId, int season, int episodeNumber)` (lectura rápida en caché sin red) y `Tmdb.prefetchSeason(Cinema view, int tmdbId, int season)`:
    * Reutiliza el ejecutor daemon `WORKER` (`FF-TMDB`) y la credencial efectiva (usuario o token incrustado con respaldo automático ante `401`).
    * Realiza 1 única llamada `GET tv/{tmdbId}/season/{season}?language=es-MX` y, al terminar, ejecuta en el hilo UI `DetailMeta.syncEpisode(view); view.invalidate();` para refrescar automáticamente el panel y las tarjetas.
    * Añadir `putSeasonForTest(int tmdbId, int season, Map<Integer, EpisodeInfo> episodes)` para pruebas deterministas sin red.

---

## Fase 2 — Enriquecer el panel Cinema del episodio enfocado con sinopsis, título limpio, duración y calificación (`DetailMeta.java` + `Panels.java`)

- [x] **2.1. Integrar `Tmdb.EpisodeInfo` en `DetailMeta.State` y `DetailMeta.resolveEpisode(...)`**
  - Conectar `DetailMeta.syncEpisode(...)` y `Panels.sync(Cinema)` para que, al estar activa la vista `v.ep` sobre una serie con `tmdbId > 0`:
    * Dispare `Tmdb.prefetchSeason(v, tmdbId, activeSeason)` si la temporada aún no está en caché (y si aún falta `Summary`, aprovechar el `Tmdb.prefetch(...)` ya en curso).
    * Consulte `Tmdb.cachedEpisode(tmdbId, season, number)` y lo combine con los datos del episodio del portal y de `c.history()`:
      - **Título limpio**: priorizar `tmdbEp.name` cuando no esté vacío; respaldo al nombre del portal.
      - **Sinopsis del episodio**: envolver `tmdbEp.overview` en hasta **2 líneas** (`15 px`, `DIM`, `w ≤ 860 px`) fuera de `onDraw` (`String[] epOverviewLines = new String[2]`). Si no hay sinopsis disponible (o aún carga), mantener el título limpio en hasta 2 líneas sin huecos feos.
      - **Duración real**: usar duración del episodio/historial si es `> 0`; si es `0`, usar `tmdbEp.runtime` de TMDB (`60 min`, `1 h 5 min`).
      - **Calificación del episodio**: precalcular `epRatingText` (`★ 8.2`) y `epRatingColor` (`ratingColorFor(rating)`) cuando `tmdbEp.rating >= 0.05`.
  - Incluir `tmdbEp` en la firma de caché de `DetailMeta.State` para refrescar automáticamente al llegar los datos de TMDB.
- [x] **2.2. Actualizar el diseño de `DetailMeta.drawEpisodePanel(Cinema)` (0 asignaciones en `onDraw`)**
  - Ajustar la tarjeta Cinema superior derecha a **`x = 306`, `y = 154`, `w = 914`, `h = 118`** (`y = 154..272`, estrictamente debajo de `LOGO_BOTTOM = 150` y con `10 px` de aire sobre la primera tarjeta en `y = 282`):
    * **Fila superior (`y = 178`)**: badge `T·E` + insignia compacta de calificación `★ X.X` (si existe) + duración/calidad + estado de progreso alineado a la derecha (`Visto XX % · Restan …` / `Completado · 100 %` / `Sin reproducir`).
    * **Título (`y = 203`)**: título limpio en `19 px` bold `WHITE` (1 línea cuando haya sinopsis, o hasta 2 líneas si no hay sinopsis).
    * **Sinopsis del episodio (`y = 223` y `y = 242`)**: hasta **2 líneas** (`15 px`, `DIM`, `w ≤ 860 px`) precalculadas fuera de `onDraw`.
    * **Franja inferior (`y = 257..264`)**: barra de progreso dedicada (si aplica) + resumen `Episodio X de N · Temporada S`.
    * **Pie (`y = 692`)**: leyenda D-pad + contador `X / N`.

---

## Fase 3 — Miniaturas (`still_path`) y títulos limpios de TMDB en las tarjetas de episodios (`DetailMeta.java` + `Cinema.smali`)

- [x] **3.1. Exponer helpers de consulta sin asignaciones en `DetailMeta.java`**
  - Añadir `DetailMeta.episodePoster(Cinema v, TvItem ep, TvItem series)` y `DetailMeta.episodeTitle(Cinema v, TvItem ep)`:
    * `episodePoster(...)`: devuelve `tmdbEp.stillUrl` si la temporada está cacheada y trae `stillUrl` válido; si no, `ep.getPoster()` cuando no esté vacío; si no, `series.getPoster()`.
    * `episodeTitle(...)`: devuelve `tmdbEp.name` cuando esté disponible en caché; si no, `ep.getName()`.
    * Verificar **0 asignaciones (`new`)** en ambos métodos mediante `javap -c -p`.
- [x] **3.2. Conectar las tarjetas de episodios en `Cinema.smali` (`detail()`, rama `ep`)**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, líneas ~1722–1825):
    * Sustituir la selección de URL de miniatura del episodio por `DetailMeta.episodePoster(this, ep, series)` antes de `pic(...)`.
    * Sustituir `ep.getName()` por `DetailMeta.episodeTitle(this, ep)` al pintar el subtítulo de cada tarjeta de episodio.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.4p6` (`versionCode 43`) y validación en Fire TV

- [x] **4.1. Ampliar `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir pruebas unitarias para:
    * `Tmdb.extractSummary(...)` conservando `tmdbId`, `Tmdb.extractSeasonEpisodes(...)` y `Tmdb.normalizeStillUrl(...)` (rutas relativas `/still.jpg`, URLs absolutas válidas, rechazo de rutas inválidas).
    * `DetailMeta.resolveEpisode(...)` y `DetailMeta.drawEpisodePanel(...)` con `Tmdb.EpisodeInfo` cacheado: título limpio en español, sinopsis envuelta en 2 líneas, duración desde TMDB cuando el portal devuelve `0`, calificación `★ X.X`, combinación con progreso de `c.history()` y respaldo limpio cuando TMDB no tenga sinopsis o no haya datos.
    * `DetailMeta.episodePoster(...)` y `DetailMeta.episodeTitle(...)`: prioridad TMDB → episodio del portal → serie.
  - Verificar en `verify_bytecode` (`javap -c -p`) **0 asignaciones (`new`)** en `DetailMeta.drawEpisodePanel`, `DetailMeta.episodePoster` y `DetailMeta.episodeTitle`, además de las llamadas en `Cinema.smali`.
  - Ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
- [x] **4.2. Compilar `Xuper-FF-2.4p6-FireTV-pruebas.apk` (`versionCode 43`), auditar en Fire TV (`10.0.0.56:5555`) y cerrar propuesta**
  - Compilar, alinear (`zipalign -c -p 4`), firmar con `keystore-pruebas.jks` y verificar `apksigner verify` (v2/v3), `aapt2 dump badging` (`com.xupertv.ffpr.tv` / `Xuper PR` / `2.4p6` / `43`) y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` en el Fire TV físico y validar visualmente con capturas en *Temporadas y episodios* (*El juego del calamar* Temporada 1 y Temporada 2):
    * Confirmar en el panel superior derecho: **título limpio de TMDB**, **sinopsis en 2 líneas**, **duración real (`60 min`)**, **calificación (`★ X.X`)** y estado de progreso sin solapamientos ni recortes.
    * Confirmar en las tarjetas de episodios: **miniaturas propias (`still_path`)** distintas por capítulo y **títulos limpios** en lugar de los nombres técnicos del portal.
    * Confirmar actualización instantánea al mover D-pad (`↓`, `←`, cambio a Temporada 2), **0 apariciones** de interfaz clásica y **0 errores** en Logcat.
  - Cierre obligatorio: marcar todas las tareas `[x]` en este plan, marcar la **Propuesta #6** como `[x]` **Completada** (`2.4p6`, `versionCode 43`) en [`mejoras_propuestas.md`](mejoras_propuestas.md) y actualizar la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
