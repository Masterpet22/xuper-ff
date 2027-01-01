# Plan de desarrollo — Franja de metadatos TMDB enriquecida en fichas (Mejora #1)

**Objetivo:** reemplazar la línea mínima actual bajo el título en la ficha de películas y series (`Película · 104 min` / `Serie` en `Cinema.detail()`) por una **franja de metadatos enriquecida** con calificación TMDB (`★ 7.8`), año de estreno, duración o temporadas/episodios, hasta 3 píldoras de género y `tagline` discreta — aprovechando los datos ya cargados en `c.getMetadata()`, `c.getEpisodes()` y el módulo `src/Tmdb.java` existente en la rama `feat/tmdb-metadatos`, manteniendo `onDraw` libre de asignaciones y respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.4p1`, `VERSION_CODE=38`).

---

## Diagnóstico de partida

* En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, líneas 1976–2039):
  * Título: `x=52, y=148` (`size=57, maxW=700`).
  * Línea de metadatos actual: `Cinema.info(TvItem)` en `x=54, y=189` (`size=20, maxW=620`), que solo muestra tipo + duración.
  * Sinopsis: `Cinema.plot(...)` en `x=54, y=228` (`w=565`, 2 líneas).
  * Barra de progreso (si aplica): `x=54, y=276` (`w=380`).
  * Botones de acción (`x=54, w=354`) y fila *"Más del catálogo"* (`y=548`).
* En esta rama (`feat/tmdb-metadatos`), `src/Tmdb.java` ya consulta la API v3 de TMDB (`movie/{id}` / `tv/{id}?language=es-MX&append_to_response=credits`) con caché LRU de 24 h en memoria, hilo daemon `FF-TMDB` y credencial predeterminada incluida, pero hoy solo expone el resultado como texto plano en un `AlertDialog` bajo *Más opciones → Información TMDB*.

---

## Fase 1 — Resumen estructurado en `Tmdb.java` y módulo de composición `src/DetailMeta.java`

- [x] **1.1. Extender `src/Tmdb.java` con resumen estructurado (`Tmdb.Summary`) y precarga silenciosa**
  - Añadir la clase inmutable `Tmdb.Summary` (`rating`, `voteCount`, `year`, `runtime`, `seasons`, `episodes`, `String[] genres`, `tagline`) parseada desde el mismo JSON devuelto por `fetch(...)` y guardada junto al texto completo en `CachedInfo` (sin consultas duplicadas si luego se abre *Información TMDB*).
  - Exponer `Tmdb.cachedSummary(TvItem)` (lectura O(1) sin red) y `Tmdb.prefetch(Cinema, TvItem)` (consulta asíncrona en el hilo daemon `FF-TMDB` solo cuando haya credencial efectiva y el título no esté ya en caché o en vuelo, notificando con `postInvalidateOnAnimation()` al completar).
- [x] **1.2. Crear `src/DetailMeta.java`, declarar auxiliares necesarios y registrar en `build.sh`**
  - Crear `src/DetailMeta.java` para fusionar sin bloquear la UI:
    1. `c.getMetadata()` (`rating`, `year`, `duration`, `genres`/`genre`, `tagline`),
    2. `TvItem` (`kind`, `year`),
    3. `c.getEpisodes()` (conteo real de temporadas distintas y episodios en series), y
    4. `Tmdb.cachedSummary(item)` (completando cualquier campo faltante en cuanto llegue el prefetch).
  - Precalcular fuera de `onDraw` (cacheado por firma de ficha en un objeto reutilizable `State`):
    * Texto y color semántico de la insignia de calificación (`★ 7.8`: verde `>= 7.5`, dorado `>= 6.0`, neutro `< 6.0`),
    * Línea compacta de `Año · Duración` o `Año · X temp. · Y ep.`,
    * Hasta **3 píldoras de género** (`String[]`, `float[]` anchos precalculados) acotadas al ancho máximo disponible,
    * `tagline` limpio (una línea discreta cuando exista).
  - Añadir `DetailMeta*.class` a `d8` en `build.sh` y a la lista de fuentes en `tests/unit_perf.py`.

---

## Fase 2 — Integración visual en la ficha de película y serie (`Cinema.smali` + `Panels.java`)

- [x] **2.1. Reemplazar la línea simple `Cinema.info(TvItem)` por `DetailMeta.draw(...)` en `Cinema.detail()`**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`), sustituir el pintado simple de `info(TvItem)` (`y=189`) por `DetailMeta.draw(Cinema, TvItem, JSONObject)`.
  - Ajustar con precisión las coordenadas verticales de la parte superior de la ficha (`y=166..292`) para alojar sin colisiones ni recortes:
    * **Fila de metadatos**: insignia **`★ X.X`** + **`Año`** + **`Duración / Temporadas·Episodios`** + hasta **3 píldoras de género**.
    * **`tagline`** (opcional, `16px` en `DIM`) inmediatamente debajo cuando esté disponible, desplazando dinámicamente `plot` solo unos píxeles seguros sin tocar la barra de progreso (`y=276`), los 4 botones ni *"Más del catálogo"* (`y=548`).
- [x] **2.2. Disparar `Tmdb.prefetch(...)` desde `Panels.sync()` al abrir una ficha**
  - En `src/Panels.java`, detectar cambios en `c.getDetail()` (`detailKey`) e invocar `Tmdb.prefetch(v, d)` una sola vez por título soportado (`movie` / `series`), refrescando la ficha automáticamente al llegar el resultado.

---

## Fase 3 — Casos límite, degradación elegante y contraste sobre *backdrops*

- [x] **3.1. Degradación limpia con datos parciales o sin TMDB**
  - Garantizar que nunca aparezcan separadores huérfanos (`·`), notas `0.0` ni etiquetas vacías cuando falte alguno de los campos (`rating`, `year`, `duration`, `genres` o `tagline`) o cuando el dispositivo esté sin conexión / sin credencial TMDB (mostrando siempre al menos `Película` o `Serie` + datos locales disponibles).
  - Limitar el ancho por píldora y la suma total de la fila (`w <= 640px`), truncando nombres largos con `…` o reduciendo de 3 a 2 píldoras si es necesario para no invadir el área derecha del *backdrop*.
- [x] **3.2. Contraste visual sobre fondos claros**
  - Dibujar la insignia `★` y las píldoras de género con fondos oscuros de alto contraste (`0xd91b1b21` / borde o barra de color semántico) legibles a distancia de TV sobre cualquier *backdrop*.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.4p1` (`versionCode 38`) y validación en Fire TV

- [x] **4.1. Añadir pruebas en `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir pruebas unitarias para:
    * `Tmdb.extractSummary(...)` (películas con `runtime`/`vote_average`/`genres`/`tagline` y series con `number_of_seasons`/`number_of_episodes`).
    * `DetailMeta` (fusión `getMetadata` + `Tmdb.Summary` + `getEpisodes`, color semántico por rango de calificación, límite de 3 píldoras y ajuste de ancho, degradación sin datos faltantes y ausencia de separadores colgantes).
    * Disparo deduplicado de `Tmdb.prefetch(...)` desde `Panels.sync()`.
  - Verificar en `verify_bytecode` **0 asignaciones (`new`)** en el bucle de dibujo de `DetailMeta.draw(...)` y la referencia válida desde `Cinema.smali`.
  - Ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
  - Resultado de `2.4p1`: cuatro suites correctas, 161 referencias DEX verificadas y ningún opcode de asignación en `DetailMeta.draw(...)` ni `drawState(...)`.
- [x] **4.2. Compilar `Xuper-FF-2.4p1-FireTV-pruebas.apk` (`versionCode 38`) y auditar en Fire TV físico (`10.0.0.56:5555`, `AFTSSS`)**
  - Compilar, firmar y verificar `apksigner verify` (v2/v3), `zipalign -c -p 4`, `aapt2 dump badging` (`com.xupertv.ffpr.tv` / `Xuper PR` / `2.4p1` / `38`) y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` y validar visualmente con capturas en Fire TV:
    * Ficha de película con progreso (*El Grinch*),
    * Ficha de película sin progreso,
    * Ficha de serie con temporadas (*El Juego del Calamar*),
    comprobando insignia `★`, año, duración/temporadas, píldoras de género, `tagline`, **0 superposiciones** y **0 errores** en Logcat.
  - APK firmada con v2/v3 y alineada. Se verificaron el paquete `com.xupertv.ffpr.tv`, la etiqueta `Xuper PR` y 10 834 clases en cinco DEX con 0 duplicados. `adb install -r` confirmó `2.4p1` / `38` en el dispositivo.
  - *El Grinch* mostró `★ 6.2`, `104 min`, barra de progreso y botón **Reanudar**. La ficha mostró los metadatos disponibles sin espacios vacíos ni separadores sueltos.
  - *El Expreso Polar* mostró `★ 6.6`, `2004 · 97 min`, tres géneros y frase promocional. *El juego del calamar* mostró `★ 8.2`, `2021 · 3 temp. · 22 ep.`, tres géneros y frase promocional.
  - Las tres fichas se capturaron sin superposiciones. Logcat registró 0 entradas de error del proceso durante el recorrido final con el catálogo cargado.
