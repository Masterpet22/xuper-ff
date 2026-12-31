# Plan de desarrollo — Corrección de superposiciones, recortes y navegación D-pad

**Objetivo:** corregir todos los errores visuales (interfaces superpuestas, doble foco, texto atravesado y cabeceras duplicadas) y de navegación por control remoto (controles inaccesibles, foco invisible en listas vacías y pérdida de posición al volver) detectados durante la auditoría general de la interfaz moderna sobre Fire TV físico (`AFTSSS`, `2.3p3`), respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.3p4`, `VERSION_CODE=32`).

---

## Hallazgos detectados en la auditoría de navegación (Fire TV `2.3p3`)

1. **Superposición grave y doble foco en `Buscar`**: al estar vacío el campo de búsqueda, `Panels.draw()` dibuja `drawSearchExtras()` (`Teclado / Voz del sistema`, `Búsquedas recientes`, `Limpiar historial` y guía inferior) directamente encima de la grilla 3×3 de películas y del pie `"El Grinch / Película"` pintados por `Cinema.gridDraw()`. Además, al enfocar el panel derecho (`v.typing = false`), la primera tarjeta de la grilla mantiene un segundo borde blanco de foco debajo del botón.
2. **Controles inaccesibles en `Buscar`**: desde `searchPanel` no se puede subir (`↑`) al selector `Películas › Series`; y una vez escrita cualquier letra en `query`, el acceso a `Teclado / Voz del sistema` desaparece y queda inaccesible sin borrar la búsqueda completa.
3. **Doble cabecera superpuesta al iniciar reproducción VOD (`Películas`/`Series`)**: `Panels.sync()` solo oculta el chrome nativo (`c.setChrome(false)`) en TV en vivo, por lo que en películas/series `XUPER FF` y el título de `Panels.controls()` se dibujan directamente sobre el botón nativo `←`, el título nativo y el ícono de favoritos.
4. **Doble cabecera y doble barra de controles en `Multivista`**: al abrir `Menú`, `XUPER FF` tapa el distintivo `PANTALLA 1 · AUDIO ACTIVO`, se duplican los nombres de ambos canales y la barra de 4 botones de `Panels` se superpone sobre la barra inferior nativa (`Audio: Pantalla 1`, `Canal 1`, `Canal 2`, `Ver en grande`, `Salir`), además de faltar el botón **`Ver en grande`** y entrar en conflicto con el selector nativo de canales.
5. **Barra de progreso engañosa en HUD de `TV en vivo`**: muestra `0:00:02 / 0:00:23` (ventana del búfer HLS) en vez de un estado limpio `EN VIVO` con el programa EPG en curso.
6. **Superposición fantasma en `Más opciones` de la ficha y fuga de cabecera clásica en modales nativos**: el velo `0xcc000000` de `Más opciones` deja visibles y desalineados los botones, el título y las portadas de la ficha detrás; y en modales nativos (`Búfer`, `Red`, `Control parental`, `Licencias`), `v.base` al `89%` deja visible la barra superior de la antigua vista clásica (`XUPER FF · Inicio · Partidos...`) con foco rojo duplicado.
7. **Versión fija desactualizada en Ajustes / Más / Más opciones**: muestra `"XUPER FF 2.2"` en lugar del `versionName` real de la app.
8. **Foco invisible en listas vacías (`Mi lista` y `TV en vivo → Favoritos`)**: cuando la categoría seleccionada no tiene elementos (`count() == 0`), `Cinema` coloca `r = 0` sobre una grilla vacía; ningún botón aparece enfocado y `←`/`→` no navegan las pestañas hasta pulsar `↑`.
9. **Línea roja de hora actual atravesando el texto en la guía EPG (`TV en vivo`)**: el indicador vertical rojo se dibuja sobre `"Ver canal en directo"` y `"Sin programación"`, cortando las letras.
10. **Pérdida de foco al volver a `Más` y estados vacíos incompletos**: al pulsar `Atrás` desde `Deportes`, `Grabaciones`, `Descargas` o `Episodio al azar`, `Más` siempre reinicia el cursor en la primera opción (`Deportes`); `Grabaciones` vacía carece de guía inferior de salida (`← Menú · Atrás Volver`); y `Episodio al azar` carece de contador de posición y leyenda inferior.

---

## Fase 1 — Reparación de `Buscar` (superposición, doble foco y acceso con mando)

- [x] **1.1. Limpiar el área derecha y eliminar el doble foco en `Buscar`**
  - En `Panels.draw()` / `Panels.drawSearchExtras()`, cubrir limpiamente el área derecha (`x=548..1280, y=156..720`) con fondo sólido antes de pintar `Teclado / Voz del sistema` y `Búsquedas recientes` para que nunca se superponga con las portadas ni con el pie de `Cinema.gridDraw()`.
  - Evitar el borde de foco duplicado en la grilla trasera cuando `searchPanel` esté activo y conservar el espacio limpio bajo el selector `Películas › Series`.
- [x] **1.2. Navegación D-pad completa en `Buscar` (con y sin texto)**
  - Desde `searchPanel` con `searchIdx == 0`, permitir subir (`↑`) directamente al selector superior `Películas › Series` (`v.r = -1`, `searchPanel = false`, `v.typing = false`) sin callejones sin salida.
  - Exponer acceso directo a **`Teclado / Voz del sistema`** también cuando ya existe texto en `query` (p. ej. atajo claro en el borde inferior del teclado o tecla `↓` desde la fila inferior para abrir el diálogo de dictado/teclado del sistema sin perder lo escrito).
  - Asegurar salida limpia al rail lateral (`←` en columna izquierda del teclado o `Atrás` coherente).

---

## Fase 2 — Eliminación de superposiciones en Reproductor, Multivista, `Más opciones` y Modales

- [x] **2.1. Coordinación de chrome en Reproductor VOD y HUD limpio en `TV en vivo`**
  - En `Panels.sync()` y `Panels.key()`, invocar `c.setChrome(false)` también al iniciar reproducción VOD/series y al mostrar el HUD de `Panels`, evitando la colisión del encabezado superior sobre los botones nativos `←` / título / favoritos.
  - En `Panels.controls()` para TV en vivo (`isLiveItem`), sustituir la barra numérica del búfer HLS (`0:00:02 / 0:00:23`) por un distintivo `EN VIVO` + programa EPG y horario actual (reutilizando `zapProgram` / `zapSchedule`).
- [x] **2.2. Unificar controles en `Multivista` sin doble cabecera ni doble barra**
  - Evitar dibujar `XUPER FF` y títulos duplicados sobre el encabezado nativo de `Multivista` (`PANTALLA 1 · AUDIO ACTIVO` / `PANTALLA 2 · SILENCIO`).
  - Cuando `hud` de `Panels` esté activo en `Multivista`, cubrir limpiamente la franja inferior nativa (`y=572..720`) con fondo sólido/degradado opaco, incluir el botón **`Ver en grande`** (sintonizar a pantalla completa la ranura de audio activa) junto a `Audio 1`, `Audio 2`, `Intercambiar` y `Cambiar canal`, y asegurar que las teclas de `Panels` no filtren ni disparen el diálogo nativo en paralelo.
- [x] **2.3. Fondo limpio en `Más opciones`, marco limpio en modales nativos y versión real**
  - En `Panels.draw()` para `p.details` (`Más opciones`), usar un fondo oscuro opaco limpio (`0xf5070707`) o panel delimitado para eliminar el efecto fantasma de los botones y portadas de la ficha detrás.
  - En `Panels.dialog()`, cubrir limpiamente el área superior donde asoma la cabecera clásica de `v.base` (o ajustar máscara/escala del contenedor modal) para que solo se vea el diálogo activo sin barra de navegación clásica duplicada.
  - En `Panels.drawOptions()`, mostrar la versión real de la app obtenida del `PackageManager` (con respaldo seguro sin asignaciones por frame) en lugar de `"XUPER FF 2.2"`.

---

## Fase 3 — Foco visible en listas vacías, EPG limpia y memoria de posición en `Más`

- [x] **3.1. Foco garantizado en listas vacías (`Mi lista` y `TV en vivo`)**
  - En `ui/com/xupertv/plus/tv/Cinema.smali` (`rebuild()` / `favorites()` / `handle()` / `guideKey()`), cuando la lista actual esté vacía (`count() == 0`), forzar `r = -1` sobre la barra de filtros (`Todo / Películas / Series / TV en vivo` en `Mi lista`, y `Dominicana / Todos / Favoritos / Multivista` en `TV en vivo`) y bloquear la bajada a `r = 0` mientras no existan elementos, evitando que el foco desaparezca.
- [x] **3.2. Línea roja EPG sin cortar texto en `TV en vivo`**
  - En `Cinema.smali` (`live()`), dibujar la línea vertical roja de hora actual antes del texto de las filas (o respetando el área de texto sin cruzar `"Ver canal en directo"` / `"Sin programación"`), manteniendo el marcador superior limpio.
- [x] **3.3. Memoria de posición en `Más`, estados vacíos claros y guía en `Episodio al azar`**
  - En `Panels.java`, recordar `lastMoreIndex` al navegar desde `Más` hacia `Deportes`, `Grabaciones`, `Descargas` o `Episodio al azar` y restaurarlo al regresar a `Más`.
  - En `Panels.drawList()`:
    - Añadir leyenda inferior clara (`← Menú · Atrás Volver`) en `Grabaciones` vacía y foco visual explícito en la acción `Actualizar` cuando `Deportes` no tiene resultados.
    - Añadir pie con contador `(index + 1) / series.size()` y leyenda (`← Menú · OK Reproducir · Atrás Volver`) en `Episodio al azar`, ajustando el alto de la grilla para evitar recorte inferior.

---

## Fase 4 — Pruebas automatizadas (`tests/unit_perf.py`), compilación `2.3p4` (`versionCode 32`) y re-auditoría en Fire TV

- [x] **4.1. Ampliar pruebas en `tests/unit_perf.py` y ejecutar todas las suites offline**
  - Añadir pruebas para:
    - `Buscar`: transición `↑` desde `searchPanel` a selector de tipo, limpieza visual sin doble foco y acceso a teclado/voz con consulta activa.
    - Reproductor VOD (`c.setChrome(false)` al iniciar y al abrir HUD), HUD Live sin barra falsa de búfer y Multivista (incluyendo `Ver en grande`).
    - Restauración de `lastMoreIndex` al volver a `Más`, versión dinámica sin asignación en `onDraw` y validaciones Smali de foco en `Mi lista` / `TV en vivo` vacías.
  - Verificar sin errores: `scripts/check_rd_streams.py`, `tests/unit_perf.py`, `tests/navigation.py` y `tests/check.py`.
- [x] **4.2. Compilar `Xuper-FF-2.3p4-FireTV-pruebas.apk` (`versionCode 32`) y re-auditar en Fire TV físico (`10.0.0.56:5555`, `AFTSSS`)**
  - Compilar, firmar y verificar `apksigner verify` (v2/v3), `zipalign -c 4`, `aapt2 dump badging` y `0` clases duplicadas en DEX.
  - Instalar con `adb install -r` y capturar nuevamente todas las pantallas auditadas (`Buscar`, `Mi lista` vacía, `TV en vivo` EPG + HUD, `VOD` inicio + HUD, `Más opciones`, modales `Búfer`/`Red`, `Más` retorno, `Grabaciones`, `Episodio al azar`, `Multivista`), comprobando **0 superposiciones**, **0 controles inaccesibles** y **0 errores** en Logcat.
