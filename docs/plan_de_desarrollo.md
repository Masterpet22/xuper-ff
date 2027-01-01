# Plan de desarrollo — Sinopsis ampliada y panel *"Información y reparto"* en Cinema (Propuesta #3)

**Objetivo:** mejorar la lectura de sinopsis y créditos tanto en la ficha principal (3 líneas limpias de sinopsis + línea compacta de dirección/reparto) como en un nuevo panel desplazable **100 % Cinema** en `src/Modals.java` (**`Información y reparto`**) con sinopsis íntegra, director/creador, reparto completo, todos los géneros, metadatos TMDB y botón directo **`Ver tráiler`**, eliminando el `AlertDialog` de texto plano de `Tmdb.show(...)` y respetando [`reglas_de_interfaz.md`](reglas_de_interfaz.md), [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo:** `panel`
**Propuesta origen:** Propuesta #3 en [`mejoras_propuestas.md`](mejoras_propuestas.md) (*En curso*).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.4p3`, `VERSION_CODE=40`).

---

## Diagnóstico de partida

* En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, líneas 1965–2140):
  * `Cinema.plot(...)` corta la sinopsis a solo **2 líneas** (`20px`, `+26px` de interlineado) y no muestra dirección ni reparto en la ficha principal.
  * Los 4 botones de acción empiezan en `y = 296` (`0x128`, paso `54px`, terminando en `y = 502`) dejando `46px` libres antes de *"Más del catálogo"* (`y = 548`), lo que permite reacomodar la ficha para mostrar **3 líneas limpias de sinopsis** + **1 línea compacta de dirección y reparto** sin recortar los botones ni la fila inferior.
* En `src/Tmdb.java`, `fetchDetails(...)` ya descarga `overview`, `credits.crew`, `credits.cast`, `created_by`, `genres`, `vote_average`, `vote_count`, `tagline`, `runtime`, `number_of_seasons` y `number_of_episodes`, pero `Tmdb.Summary` aún no expone `overview`, `director`/`creators` ni `cast[]`, y `Tmdb.show(...)` abre un `AlertDialog` estándar del sistema en lugar de un diálogo Cinema.

---

## Fase 1 — Extender `Tmdb.Summary` y preparar bloque de 3 líneas + créditos en `DetailMeta.java`

- [x] **1.1. Ampliar `Tmdb.Summary` con sinopsis y créditos estructurados**
  - En `src/Tmdb.java`, ampliar `Tmdb.Summary` (conservando constructores sobrecargados compatibles) con: `overview` (sinopsis íntegra en `es-MX`), `director` (directores de `credits.crew` en películas o `created_by` en series), `String[] cast` (hasta 12 actores principales de `credits.cast`), `originalTitle` y `releaseDate`.
  - Poblar estos campos desde `extractSummary(JSONObject, boolean)` en la misma respuesta cacheada de 24 h (cero peticiones HTTP adicionales) y exponer `Tmdb.isInFlight(TvItem)` para indicar estado de carga en el panel Cinema sin bloquear la UI.
- [x] **1.2. Precalcular en `DetailMeta.State` las 3 líneas de sinopsis y la línea compacta de dirección/reparto**
  - En `src/DetailMeta.java`, fusionar `meta.optString("plot")` con `tmdb.overview` (usando TMDB cuando la sinopsis local falte o sea más corta/truncada), `meta.optString("director")` con `tmdb.director`, y `meta.optJSONArray("cast")` con `tmdb.cast`.
  - Envolver la sinopsis fuera de `onDraw` (`rebuild(...)`) en hasta **3 líneas limpias** (`String[] plotLines = new String[3]`, `18px`, `w <= 620px`, truncando con `…` únicamente al final de la 3.ª línea si excede) y formatear la línea compacta de créditos (`"Dirección: … · Reparto: Actor 1, Actor 2, Actor 3"` / `"Creación: … · Reparto: …"`, `15px`, `DIM`, `w <= 640px`).
  - Mantener **0 asignaciones (`new`)** en todos los métodos `draw*` de `DetailMeta.java`.
  - Las cuatro suites offline pasaron. Las pruebas cubren el orden y límite del reparto de TMDB, el estado de carga, el ajuste de la sinopsis a tres líneas y la combinación de créditos del portal y TMDB. El reparto local puede llegar como arreglo o como texto.

---

## Fase 2 — Integrar 3 líneas de sinopsis + créditos en la ficha principal (`Cinema.smali` + `DetailMeta.java`)

- [x] **2.1. Renderizar sinopsis de 3 líneas y créditos compactos desde `DetailMeta.draw(...)`**
  - En `src/DetailMeta.java`, pintar dentro de `drawState(...)` (con respaldo `"Cargando información…"` si `c.getDetailLoading()` está activo y no hay sinopsis aún):
    * Franja de metadatos (`y = 162..188`),
    * `tagline` opcional (`y = 206`, `15px` en `DIM` sobre `TAGLINE_BG`),
    * **3 líneas de sinopsis** (`18px`, paso `21px`, `WHITE`, comenzando en `y = 216` sin tagline o `y = 226` con tagline),
    * **Línea compacta de dirección y reparto** (`15px`, `DIM`, a `y = 284` / `292` con base sutil sobre el *backdrop* cuando supere `x = 320`), garantizando margen limpio sobre la barra de progreso.
- [x] **2.2. Ajustar geometría de la barra de progreso y botones en `Cinema.smali` (`detail()`)**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`), delegar el pintado de la sinopsis a `DetailMeta.draw(...)` (evitando duplicar `Cinema.plot(...)`) y reubicar la barra de progreso (`y = 304`) y los 4 botones de acción (`y = 318`, paso `50px`: `318, 368, 418, 468`, fin en `y = 512`), conservando un margen limpio de `36px` sobre *"Más del catálogo"* (`y = 548`) sin alterar el foco D-pad ni la vista de *Temporadas y episodios*.
  - Las cuatro suites offline pasaron. Las pruebas verifican las coordenadas con y sin frase promocional, el indicador de carga y la ausencia de instrucciones de asignación en los métodos de dibujo. Se ensambló `Cinema.smali` y se verificaron 163 referencias DEX.

---

## Fase 3 — Panel desplazable *"Información y reparto"* en `Modals.java` y acceso directo a Tráiler

- [x] **3.1. Implementar el modal Cinema `"info-cast"` en `src/Modals.java` (sin `AlertDialog`)**
  - Añadir el modo `"info-cast"` a `Modals.java` siguiendo estrictamente [`reglas_de_interfaz.md`](reglas_de_interfaz.md) (tarjeta `1000 × 536` en `(140, 102)`, fondo `CARD_BG`, barra superior `RED`, padding `34px`, leyenda D-pad en `y = 608` y **0 asignaciones en `draw()`**).
  - Precalcular líneas desplazables (`infoLines` con encabezados de sección y texto envuelto a `892px` en `refreshInfoCast(...)`):
    * Cabecera fija con título, insignia **`★ X.X`** (y conteo de votos), año, duración o temporadas/episodios, y logo de atribución TMDB (`Tmdb.drawCreditLogo`) cuando los datos provengan de TMDB.
    * Área desplazable (`↑ ↓`) con barra lateral roja (*scrollbar*) e indicador de rango: `tagline` completa, **todos los géneros**, **sinopsis íntegra sin recortes**, **Dirección / Creación**, **reparto completo** (hasta 12 actores) y ficha adicional (`Título original`, fecha de estreno).
    * Barra inferior de botones: **`Ver tráiler`** (cuando `c.getMetadata()` incluya URL en `trailers`, ejecutando `c.trailer(url)` y cerrando el modal) + **`Cerrar`** (foco seguro, cierre limpio con `Atrás`).
  - Actualizar en vivo desde `Modals.sync(v)` si `Tmdb.prefetch(...)` completa mientras el panel está abierto (mostrando estado discreto `"Consultando TMDB…"` solo mientras esté en vuelo).
- [x] **3.2. Conectar el acceso desde `Panels.java` (`Más opciones`)**
  - En `src/Panels.java`, reemplazar la apertura del `AlertDialog` de `Tmdb.show(v, d)` en `Más opciones` por `modals.openInfoCast(v, d, appVersion)` bajo la etiqueta **`Información y reparto`** (disponible para toda película y serie, incluso si no hay credencial TMDB, usando `c.getMetadata()` como respaldo), disparando `Tmdb.prefetch(v, d)` si faltan datos en caché.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.4p3` (`versionCode 40`) y validación en Fire TV

- [x] **4.1. Ampliar pruebas en `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir pruebas unitarias para:
    * `Tmdb.extractSummary(...)`: extracción de `overview`, `director` / `created_by`, `cast[]` (límite y orden) y compatibilidad con `Tmdb.describe(...)`.
    * `DetailMeta`: envolvimiento de sinopsis en 3 líneas (con truncado limpio `…` solo al final de la 3.ª línea), fusión `meta` + `Tmdb.Summary`, línea compacta de dirección/reparto (película y serie) y degradación cuando falten créditos.
    * `Modals` (`"info-cast"`): apertura desde `Más opciones → Información y reparto`, desplazamiento `↑ ↓`, refresco en vivo al completarse TMDB, ejecución de **`Ver tráiler`** vía `c.trailer(url)` y cierre con `Atrás` / `Cerrar`.
  - Verificar en `verify_bytecode` **0 asignaciones (`new`)** en `DetailMeta.draw*` y `Modals.drawInfoCast(...)`, además de las referencias en `Cinema.smali`.
  - Ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
- [x] **4.2. Compilar `Xuper-FF-2.4p3-FireTV-pruebas.apk` (`versionCode 40`), validar en Fire TV (`10.0.0.56:5555`) y cerrar propuesta**
  - Compilar, alinear (`zipalign -c -p 4`), firmar con `keystore-pruebas.jks` y verificar `apksigner verify` (v2/v3), `aapt2 dump badging` (`com.xupertv.ffpr.tv` / `Xuper PR` / `2.4p3` / `40`) y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` y validar visualmente con capturas en Fire TV:
    * Ficha de película con progreso (*El Grinch*): 3 líneas de sinopsis, línea de dirección/reparto, barra de progreso, 4 botones y *"Más del catálogo"* sin solapamientos ni recortes.
    * Ficha de serie (*El Juego del Calamar*): 3 líneas de sinopsis, creación/reparto y botones sin solapamientos.
    * Panel **`Información y reparto`** en Cinema (inicio y desplazado hacia abajo mostrando reparto completo, géneros, sinopsis íntegra y botón `Ver tráiler` / `Cerrar`), comprobando **0 apariciones de `AlertDialog` o vista clásica** y **0 errores** en Logcat.
  - Al completar todas las condiciones: marcar todas las tareas `[x]` en este plan, marcar la **Propuesta #3** como `[x]` **Completada** (`2.4p3`, `versionCode 40`) en [`mejoras_propuestas.md`](mejoras_propuestas.md) y actualizar la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
