# Plan de desarrollo — Logo oficial de título de TMDB con respaldo tipográfico (Propuesta #2)

**Objetivo:** renderizar el logotipo oficial PNG transparente de TMDB (`logo`) en el encabezado de las fichas de películas y series (en lugar del título en texto plano cuando esté disponible), descargado y cacheado con `PosterLoader` respetando proporción y límites visuales de [`reglas_de_interfaz.md`](reglas_de_interfaz.md), con respaldo tipográfico inmediato (`Cinema.title(...)`) mientras carga o si el título no dispone de logo, manteniendo **0 asignaciones en `onDraw`** y cumpliendo [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo:** `logo`
**Propuesta origen:** Propuesta #2 en [`mejoras_propuestas.md`](mejoras_propuestas.md) (*En curso*).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.4p2`, `VERSION_CODE=39`).

---

## Diagnóstico de partida

* En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, líneas 1571–1585), el encabezado dibuja siempre texto plano en mayúsculas con `Cinema.title(item.getName(), 52f, 148f, 700f, 57f)`.
* La zona libre para el encabezado queda delimitada entre la marca `XUPER FF` superior (`y ≈ 53`, fin visual `~66`) y la franja `DetailMeta` (`ROW_Y = 162`), ofreciendo una caja segura de **`x = 52`, `y = 74..150` (`maxH = 76 px`, `maxW = 460 px`)** alineada a la izquierda y anclada a la base (`bottom = 150`) para que no choque ni con `XUPER FF` arriba ni con `DetailMeta` abajo.
* `src/Tmdb.java` consulta actualmente `type/{id}?language=es-MX&append_to_response=credits`; añadiendo `,images&include_image_language=es,en,null` en la **misma petición HTTP** se obtienen los logos oficiales (`images.logos`) sin consultas adicionales.
* `src/PosterLoader.java` ya decodifica imágenes PNG/WebP en `ARGB_8888` (conservando canal alfa completo), normaliza rutas relativas de TMDB (`/archivo.png` → `https://image.tmdb.org/t/p/w500/archivo.png`) y almacena tanto en `Cinema.cache` (RAM) como en disco (`cacheDir/posters/`).

---

## Fase 1 — Extracción y selección del logo TMDB en `src/Tmdb.java`

- [x] **1.1. Ampliar la consulta y `Tmdb.Summary` para incluir `logoUrl`**
  - En `src/Tmdb.java`, ampliar `fetchDetails(...)` a `append_to_response=credits,images&include_image_language=es,en,null` y subir `MAX_RESPONSE` a `512 * 1024` (512 KB) para títulos populares con múltiples imágenes sin romper el límite seguro de memoria.
  - Añadir el campo inmutable `final String logoUrl;` a `Tmdb.Summary` (conservando compatibilidad con constructores/pruebas existentes mediante sobrecarga).
- [x] **1.2. Implementar `Tmdb.selectBestLogo(JSONObject details)` con filtrado y prioridad determinista**
  - Leer `details.optJSONObject("images").optJSONArray("logos")` (con respaldo a `details.optString("logo")`).
  - Descartar formatos no decodificables por `BitmapFactory` (p. ej. `.svg`) y entradas sin `file_path`.
  - Priorizar idioma **`es`** (español) > **`en`** (inglés) > **`null`/sin idioma**, desempatando por orientación horizontal (`aspect_ratio >= 1.2`), mayor `vote_average` y `vote_count`, devolviendo la URL normalizada (`https://image.tmdb.org/t/p/w500<file_path>`).
  - Las cuatro suites offline pasaron. Las pruebas cubren los desempates, los formatos descartados y el respaldo `logo`.

---

## Fase 2 — Renderizado del logo con respaldo tipográfico en `DetailMeta.java` y `Cinema.smali`

- [x] **2.1. Añadir `DetailMeta.drawTitle(Cinema, TvItem, JSONObject)` sin asignaciones en `onDraw`**
  - Declarar `native void title(String s, float x, float y, float w, float size);` en `src/Api.java` (verificado en `Cinema.smali`).
  - Guardar `logoUrl` en `DetailMeta.State` al actualizar la ficha. Dar prioridad a un `meta.logo` válido y usar `Tmdb.Summary.logoUrl` como respaldo.
  - Solicitar el `Bitmap` desde `Panels.sync()` con `PosterLoader.requestTitleLogo(v, detailMeta.logoUrl)`. `PosterLoader` repinta cuando termina la descarga y `DetailMeta.drawTitle(...)` solo consulta la caché de imágenes.
  - Si `Bitmap` está listo y no reciclado (`!bmp.isRecycled() && bmp.getWidth() > 0 && bmp.getHeight() > 0`), calcular el rectángulo escalado respetando relación de aspecto dentro de **`maxW = 460f`, `maxH = 76f`**, alineado a la izquierda (`left = 52f`) y apoyado sobre la base (`bottom = 150f`), usando un `static final RectF LOGO_RECT` reutilizable y `Paint` con `FILTER_BITMAP_FLAG` preasignado (**0 asignaciones `new` en `onDraw`**).
  - Si no hay `logoUrl`, el formato no es válido o el `Bitmap` aún no se ha descargado, invocar inmediatamente `v.title(item.getName(), 52f, 148f, 700f, 57f)` como respaldo instantáneo.
- [x] **2.2. Integrar `DetailMeta.drawTitle(...)` en `Cinema.smali` (`detail()`)**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`detail()`, líneas 1571–1585), sustituir la llamada directa a `Cinema.title(...)` por `DetailMeta.drawTitle(p0, v8, v9)`, cubriendo tanto la ficha principal como la vista de *Temporadas y episodios* sin alterar registros ni el flujo posterior.
  - Pasaron las cuatro suites offline. El DEX de `Cinema.smali` confirmó la llamada desde el encabezado compartido.

---

## Fase 3 — Casos límite, proporciones extremas y legibilidad sobre *backdrops*

- [x] **3.1. Manejo de relaciones de aspecto extremas y logos poco legibles**
  - Asegurar que logos muy estrechos/panorámicos (`aspect > 6`) o muy cuadrados (`aspect < 1.1`) se escalen limpiamente sin deformarse, sin invadir la marca `XUPER FF` (`y >= 74`), sin tapar `DetailMeta` (`bottom <= 150`) y sin sobrepasar `x <= 512`.
  - Si un logo viene en `Cinema.light` (Modo ligero), respetar el escalado de `PosterLoader` sin degradar nitidez excesiva y mantener respaldo inmediato si falla la descarga (404, red caída o timeout).
  - El logo conserva su proporción en el área segura. Si al ajustar queda por debajo de un píxel lógico en algún eje, Cinema muestra el título tipográfico. Las pruebas offline cubren proporciones extremas, decodificación con transparencia en Modo ligero y respaldo durante la carga y ante errores HTTP.
- [x] **3.2. Protección de contraste y seguridad de memoria**
  - Evaluar y aplicar un velo sutil detrás del logo (si fuera necesario sobre *backdrops* claros) respetando [`reglas_de_interfaz.md`](reglas_de_interfaz.md), y confirmar que la limpieza de `Cinema.cache` en `MemoryGuard.onPlaybackKeyTransition` libere también los logos en RAM al entrar a reproducción sin llamar a `Bitmap.recycle()`.
  - El velo se dibuja solo cuando el logo llega a la zona del fondo. Al iniciar la reproducción, los logos salen de `Cinema.cache` y las descargas pendientes se guardan en disco sin repoblar la RAM. La prueba de concurrencia comprobó la recuperación desde disco al volver a la ficha.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.4p2` (`versionCode 39`) y validación en Fire TV

- [x] **4.1. Ampliar pruebas en `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir pruebas unitarias para:
    * `Tmdb.selectBestLogo(...)`: prioridad `es` > `en` > `null`, exclusión de `.svg`, preferencia por formato horizontal y desempate por votos/valoración.
    * `DetailMeta.computeLogoRect(...)` y `DetailMeta.drawTitle(...)`: conservación exacta de proporción (`aspect`), acotación dentro de `(52, 74..150, maxW=460, maxH=76)`, uso prioritario de `meta.logo` frente a `Tmdb.Summary.logoUrl`, y respaldo automático a `v.title(...)` cuando el bitmap es `null` o no hay logo.
  - Verificar en `verify_bytecode` **0 asignaciones (`new`)** en `DetailMeta.drawTitle(...)` y `DetailMeta.drawLogo(...)`, además de la invocación en `Cinema.smali`.
  - Ejecutar sin errores: `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py`.
  - La compilación de `2.4p2` ejecutó correctamente las cuatro suites y verificó 162 referencias DEX. El bytecode de `drawTitle(...)` y `drawLogo(...)` no contiene instrucciones de asignación.
- [x] **4.2. Compilar `Xuper-FF-2.4p2-FireTV-pruebas.apk` (`versionCode 39`), validar en Fire TV (`10.0.0.56:5555`) y cerrar propuesta**
  - Compilar, alinear (`zipalign -c -p 4`), firmar con `keystore-pruebas.jks` y verificar `apksigner verify` (v2/v3), `aapt2 dump badging` (`com.xupertv.ffpr.tv` / `Xuper PR` / `2.4p2` / `39`) y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` y validar visualmente con capturas en Fire TV:
    * Película con logo TMDB disponible (p. ej. *El Grinch*),
    * Serie con logo TMDB disponible (p. ej. *El Juego del Calamar*, tanto en ficha como en *Temporadas y episodios*),
    * Título sin logo (verificando respaldo tipográfico limpio),
    comprobando **0 superposiciones** con `XUPER FF` y `DetailMeta`, **0 recortes** y **0 errores** en Logcat.
  - Al finalizar todas las condiciones: marcar todas las tareas `[x]` en este plan, marcar la **Propuesta #2** como `[x]` **Completada** (`2.4p2`, `versionCode 39`) en [`mejoras_propuestas.md`](mejoras_propuestas.md) y actualizar la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
  - La APK de `Xuper PR` pasó la verificación de firma v2/v3 y alineación. El paquete `com.xupertv.ffpr.tv` contiene 10 834 clases en cinco DEX, sin duplicados. Se confirmó `2.4p2` (`versionCode 39`) tras instalar con `adb install -r` en el Fire TV `AFTSSS`.
  - Las capturas de *El Expreso Polar* y *El juego del calamar* mostraron el logo completo y separado de la marca y de los metadatos. La vista *Temporadas y episodios* conservó el logo de la serie. *El Grinch* mostró el respaldo tipográfico al abrir la ficha.
  - El recorrido final reprodujo las cuatro capturas y registró 0 entradas de error del proceso y 0 avisos de `XuperFF` en Logcat.
