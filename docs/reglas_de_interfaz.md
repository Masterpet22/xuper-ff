# Reglas de interfaz — Guía de diseño Cinema (XUPER FF)

Este documento define el lenguaje visual, los *tokens* de diseño, las proporciones de pantalla y las reglas de navegación por mando (D-pad) de **XUPER FF**. Todo desarrollo nuevo —ya sea desde **Antigravity** o **Codex**— debe respetar estas normas para preservar la estética oscura, limpia y uniforme de la **interfaz Cinema** en Fire TV y Android TV.

---

## 1. Principio rector: 100 % Interfaz Cinema

* **Una sola interfaz**: la aplicación opera exclusivamente sobre **Cinema** (`Cinema.smali`, `Panels.java`, `Modals.java`, `DetailMeta.java`).
* **Prohibido exponer la vista clásica (`v.base`)**: ningún menú, submenú, selector ni cuadro de diálogo debe invocar `c.setModal(...)` ni `c.setRoute("profiles")` dejando visible la antigua interfaz Jetpack Compose detrás, ni escalar `v.base`.
* **Controles nativos del reproductor ocultos**: siempre que el HUD, el banner de *zapping* o un modal Cinema esté visible sobre vídeo (`Audio`, `Subtítulos`, `Grabar`, `Señales`), mantener `c.setChrome(false)` para evitar colisiones con botones o títulos nativos.

---

## 2. Lienzo virtual, márgenes seguros y zonas reservadas

Toda la interfaz se dibuja sobre un lienzo lógico fijo de **`1280 × 720` px** escalado proporcionalmente al televisor (`canvas.scale(w / 1280f, h / 720f)`).

| Zona | Coordenadas (`1280 × 720`) | Regla |
| --- | --- | --- |
| **Margen seguro TV (*overscan*)** | Izq. `≥ 52 px` · Der. `≤ 1228 px` · Sup. `≥ 24 px` · Inf. `≤ 696 px` | Ningún texto interactivo ni botón debe tocar los bordes físicos de la pantalla. |
| **Marca `XUPER FF` (`v.brand()`)** | Superior izquierda (`x ≈ 42`, `y ≈ 53`) | Reservar despejada en todas las pantallas principales y modales opacos. |
| **Avatar de perfil (`v.avatar`)** | `(1194, 24, 36×36)` | Esquina superior derecha; nunca solapar contadores o leyendas sobre ella. |
| **Rail lateral (`v.sidebar()`)** | Colapsado `x = 0..76` · Expandido `x = 0..254` (fondo `#F7050505` + velo `530 px`) | El contenido de pantallas con rail comienza en `x = 96` (en fichas sin rail en `x = 54`). |
| **Bloque principal de ficha (`detail`)** | Columna izquierda `x = 54..694` (`w ≤ 640 px`) | Mantener textos, metadatos y botones dentro de `640 px` para no tapar la composición derecha del *backdrop*. |
| **Pie / leyenda de mando** | `y = 692` (pantallas completas) · `y = 608` (modales) | Una sola línea con atajos breves separados por `·` (`← →`, `↑ ↓`, `OK`, `Atrás`). |

---

## 3. Paleta oficial de colores (*Design Tokens*)

No introducir colores arbitrarios fuera de esta paleta salvo justificación explícita:

### Fondos y superficies
| Token | ARGB Hex | Uso |
| --- | --- | --- |
| `BLACK` | `#FF070707` | Fondo base principal de toda la app (negro profundo, no `#000000` plano). |
| `CARD_BG` | `#FF121216` | Contenedor de modales Cinema (`Modals.java`). |
| `ROW_BG` | `#FF1B1B21` | Filas inactivas en listas, bloques de información y tarjetas secundarias. |
| `TILE_BG` | `#FF222222` | Fondo de respaldo de tarjetas/pósteres antes de cargar imagen. |
| `FOCUS_BG` | `#FF333333` | Fondo de fila enfocada en listas y paneles. |
| `BTN_IDLE` | `#D5363636` | Fondo de botón `Cinema.button()` sin foco. |
| `BORDER` | `#FF2B2B34` | Divisores sutiles, pistas de *scrollbar* y bordes discretos. |
| `SCRIM_MEDIA` | `#C8070707` | Velo oscuro translúcido para modales abiertos sobre vídeo en reproducción. |
| `BAR_OPAQUE` | `#F2070707` / `#F5070707` | Franjas opacas de HUD superior/Multivista y `Más opciones`. |

### Acento, foco y tipografía
| Token | ARGB Hex | Uso |
| --- | --- | --- |
| `RED` | `#FFE50914` | **Único color de acento de marca**: barra superior de modales (`4 px`), barra vertical de foco en filas (`5 px`), indicador de pestaña activa (`3 px`), barra de progreso y distintivo `EN VIVO`. |
| `WHITE` | `#FFFAFAFA` | Texto principal, encabezados y fondo de botón con foco activo (texto `#FF070707`). |
| `DIM` | `#FFBCBCBC` / `#FFC8C8CE` | Texto secundario, descripciones, metadatos menores y leyendas de control remoto. |
| `GRADIENT_TINT` | `#FF281117` / `#FF1C1012` | Tinte rojizo muy sutil en el degradado lateral derecho de pantallas de opciones/modales. |

### Estados semánticos y avatares
| Token | ARGB Hex | Uso |
| --- | --- | --- |
| `GREEN` / `RATING_HIGH` | `#FF2EC27E` | Conexión OK, pista `ACTIVA`, señal `EN CURSO`, calificación TMDB `≥ 7.5`. |
| `AMBER` / `RATING_MID` | `#FFF5C211` | Estado en comprobación (`Probando…`), calificación TMDB `6.0 – 7.4`. |
| `RATING_LOW` | `#FFA6A6B2` | Calificación TMDB `< 6.0` o estado neutro. |
| **Paleta de avatares** | `#FF1264EF`, `#FFA0143F`, `#FFE9A615`, `#FF09877C`, `#FF733FD6` | Asignada por índice (`avatar % 5`) mediante `Cinema.avatar()`. |

---

## 4. Tipografía y jerarquía

Usar únicamente `Cinema.text(texto, x, y, size, color, maxWidth, bold)` (y `Cinema.plot()` para bloques de 2 líneas). Todos los textos deben pasar un `maxWidth` real para evitar desbordes horizontales.

| Rol | Tamaño | Estilo | Color | Ejemplo |
| --- | --- | --- | --- | --- |
| **Título Hero / Ficha** | `57 px` (`Cinema.title`) | Bold | `WHITE` | `EL GRINCH`, `EL JUEGO DEL CALAMAR` |
| **Encabezado de sección** | `43–44 px` | Bold | `WHITE` | `Ajustes`, `Más`, `Deportes`, `Grabaciones` |
| **Título de modal Cinema** | `32–34 px` | Bold | `WHITE` | `Búfer de reproducción`, `Perfiles` |
| **Subtítulo / fila destacada** | `20–24 px` | Bold | `WHITE` | Títulos de canales, programas EPG, perfil |
| **Botones y sinopsis** | `18–20 px` | Bold en botones / Regular en sinopsis | `WHITE` / `BLACK` | `▶ Reproducir`, `Probar conexión` |
| **Píldoras y ayudas** | `15–17 px` | Regular / Bold en insignias | `WHITE` / `DIM` | `★ 7.8`, `Animación`, `← → Elegir · OK Aplicar` |
| **Micro-etiquetas / badges** | `14 px` | Bold (MAYÚSCULAS) | `DIM` / `WHITE` | `EN VIVO`, `SERVIDOR`, `DIAGNÓSTICO` |

---

## 5. Catálogo de componentes oficiales

### 5.1. Botones (`Cinema.button`)
* **Dimensiones**: alto fijo `44 px`, radio `5 px`.
* **Enfocado**: relleno sólido `WHITE` (`#FFFAFAFA`) + texto `BLACK` (`#FF070707`).
* **Sin foco**: relleno `BTN_IDLE` (`#D5363636`) + texto `WHITE`.
* **Separación**: `14–18 px` horizontal entre botones en fila; `54–59 px` de paso vertical en menús apilados.

### 5.2. Pestañas / filtros horizontales
* Se construyen con `Cinema.button()` en una fila superior.
* La pestaña **seleccionada actualmente** lleva siempre una **línea roja inferior (`RED`, `3 px` de alto, radio `1 px`)** justo debajo del botón (`y + 50`), de modo que el estado activo siga siendo visible aunque el foco blanco baje a la lista.

### 5.3. Filas de lista desplazables
* **Dimensiones**: alto `50–74 px`, radio `6–8 px`, separación vertical de `8–10 px`.
* **Foco**: cambiar fondo de `ROW_BG` (`#FF1B1B21`) a `FOCUS_BG` (`#FF333333`) y dibujar **barra vertical roja de `5 px`** en el borde izquierdo (con `7–9 px` de margen superior/inferior).
* **Ventana visible**: mostrar `4–5` filas simultáneas sin recortar la leyenda inferior, acompañadas del contador `(index + 1) / total` en la esquina inferior derecha.

### 5.4. Tarjetas de diálogo y modales (`Modals.java`)
* **Fondo**:
  * Fuera del reproductor: `BLACK` (`#FF070707`) + degradado lateral `fade(370, 0, 910, 720, 0x00070707, 0xff281117, false)` + `v.brand()` + `v.avatar(1194, 24, 36, 0)`.
  * Sobre vídeo activo (`overMedia = true`): velo translúcido `SCRIM_MEDIA` (`#C8070707`) sin ocultar completamente la emisión detrás.
* **Tarjeta centrada**: `x = 140, y = 102, w = 1000, h = 536`, fondo `CARD_BG` (`#FF121216`), radio `14 px`, y **línea roja superior** (`x = 140, y = 102, w = 1000, h = 4, r = 2`).
* **Padding interno**: `34 px` a izquierda y derecha (`x = 174`, ancho útil `932 px`), leyenda D-pad fija en `y = 608`.

### 5.5. Insignias y píldoras sobre *backdrop* (`DetailMeta.java`)
* Para garantizar legibilidad sobre *backdrops* muy claros o con texto incrustado:
  * **Insignia de calificación (`★ X.X`)**: marco sutil `0x55ffffff` + fondo `#EB101016` + barra izquierda semántica (`4 px`) + texto en color semántico.
  * **Píldoras de género** (máximo **3**, alto `24–26 px`, radio `6 px`, ancho máx. `148 px` con truncado `…`): marco `0x44ffffff` + fondo `#D91B1B21` + acento lateral `#FF525264`.
  * **Frase promocional (`tagline`)**: base oscura translúcida `#9908080C` (radio `5 px`) detrás del texto `DIM` (`16 px`).
  * **Regla de limpieza**: nunca imprimir separadores huérfanos (`·`), notas `< 0.05` (`★ 0.0`) ni etiquetas `"null"`.

### 5.6. Pósteres y respaldos (`Cinema.tile` / `PosterLoader`)
* Tarjetas con radio `5 px`, degradado inferior oscuro para el título en `18 px` (`WHITE`) y borde blanco de foco únicamente en la tarjeta activa.
* Si un póster no puede descargarse, usar siempre `PosterLoader.drawPlaceholder(...)` (fondo tintado + iniciales limpias, **0 asignaciones**).

### 5.7. HUD del reproductor y Multivista (`Panels.controls`)
* **Cabecera VOD/Live**: franja superior opaca `#F2070707` (`y = 0..96`) + degradado suave (`y = 96..184`), logo `XUPER FF`, título y aviso `Menú · Controles`.
* **TV en vivo**: mostrar distintivo rojo `EN VIVO`, programa EPG actual, horario y barra roja continua — **nunca** mostrar tiempos de ventana HLS (`0:00:02 / 0:00:23`) como si fuera un vídeo VOD.
* **Multivista**: sin cabecera duplicada arriba (respetar insignias nativas de Pantalla 1/2); barra inferior opaca (`y = 562..720`, `#F5070707`) con estado de audio activo y 5 botones uniformes (`Audio 1`, `Audio 2`, `Intercambiar`, `Cambiar canal`, `Ver en grande`).

---

## 6. Reglas obligatorias de foco y navegación D-pad

1. **Un único foco visible por pantalla**: jamás dejar dos controles iluminados a la vez (p. ej., al entrar a un panel lateral en `Buscar`, enmascarar el foco de la grilla trasera).
2. **Foco garantizado en listas vacías**: si una vista o categoría tiene `0` elementos (`Mi lista`, `TV en vivo → Favoritos`, `Deportes`, `Categorías protegidas`), situar el foco explícitamente en la barra de pestañas o en un botón de acción (`Actualizar` / `Cerrar`) y bloquear el descenso a filas inexistentes.
3. **Memoria de posición**: al regresar con `Atrás` desde subpantallas (`Más → Grabaciones/Deportes/Descargas/Episodio al azar`), restaurar el índice previo en vez de reiniciar al principio.
4. **Acciones destructivas seguras**: en confirmaciones (`Eliminar grabación`, `Cerrar sesión`, `Eliminar perfil`), el foco inicial debe caer siempre sobre **`Cancelar`** (nunca sobre la acción destructiva).
5. **Salida y retorno predecibles**: `←` desde el borde izquierdo de una pantalla principal abre el rail; `Atrás` cierra primero el subpanel/modal activo antes de salir de la pantalla; toda vista vacía debe incluir leyenda de salida (`← Menú · Atrás Volver`).
6. **Protección contra repetición de teclas**: ignorar `repeatCount > 0` en `OK`, `Atrás`, `Menú` y teclas de acción puntual; en desplazamientos rápidos mantener `debounce` (`~105 ms`).

---

## 7. Reglas anti-superposición y rendimiento gráfico

* **Capas opacas antes de superponer**: cualquier panel que se dibuje sobre otra vista (`drawSearchExtras`, `Más opciones`, modales) debe pintar primero su fondo opaco en toda su área útil para evitar texto o portadas "fantasma" detrás.
* **Orden de pintado (*z-order*)**: en la guía EPG, dibujar la línea vertical roja de hora actual **antes** de las filas de canales para que nunca atraviese texto; en general, fondos → degradados → guías → tarjetas/filas → textos → marca/avatar/sidebar.
* **Cero asignaciones en `onDraw` / `draw*`**:
  * Prohibido instanciar `Paint`, `RectF`, `LinearGradient`, `SimpleDateFormat`, `Date`, `Locale`, `StringBuilder` (concatenaciones dinámicas) o colecciones dentro de `draw*`.
  * Precalcular textos formateados, contadores (`1 / 38`), truncados (`…`) y coordenadas en `open()`, `sync()` o `rebuild()` usando caché por firma (`sig`), y validar la ausencia de `new` con `javap -c -p` en `tests/unit_perf.py`.

---

## 8. Lista de verificación visual antes de cerrar un cambio de UI

Al validar una compilación en el Fire TV físico (`10.0.0.56:5555`):
- [ ] **0 apariciones** de la barra o tarjetas de la interfaz clásica (`v.base`).
- [ ] **0 superposiciones** de textos, botones, cabeceras o líneas (incluyendo sobre *backdrops* claros y durante búfer de reproducción).
- [ ] **0 controles inaccesibles** con D-pad (`↑ ↓ ← → OK Atrás Menú`) y **1 solo foco visible** en cada pantalla.
- [ ] **0 recortes** en el borde derecho (`x ≤ 1228`) e inferior (`y ≤ 696`), respetando la leyenda de mando y el contador.
- [ ] **0 errores** en Logcat (`AndroidRuntime:E`, `XuperFF:W/E`).
