# Mejoras propuestas — Visualización de información TMDB en fichas de películas y series

Aprovechar al máximo los metadatos de TMDB que la aplicación **ya descarga en `c.getMetadata()` y `src/Tmdb.java`** (`logo`, `backdrop`, `rating`, `year`, `duration`, `genres`, `tagline`, `director`, `cast`, `plot` y `trailers`) sin añadir llamadas HTTP innecesarias ni asignaciones en `onDraw`.

---

## Seguimiento general

- [x] **1. Franja de metadatos enriquecida bajo el título** — **Completada** (`2.4p1`, `versionCode 38`)
- [x] **2. Logo oficial de título de TMDB (`logo`) con respaldo tipográfico** — **Completada** (`2.4p2`, `versionCode 39`)
- [ ] **3. Sinopsis completa + panel *"Información y reparto"* en Cinema** — *Pendiente*
- [ ] **4. Mejor contraste del *backdrop* y progreso en *Continuar viendo*** — *Pendiente*
- [ ] **5. Detalle enriquecido del episodio enfocado en *Temporadas y episodios*** — *Pendiente*

---

## 1. Franja de metadatos enriquecida bajo el título

**Estado:** Completada en `2.4p1` (`versionCode 38`) y validada en Fire TV físico ([ver cierre en `plan_de_desarrollo.md`](plan_de_desarrollo.md)).

- [x] **Calificación TMDB** en distintivo destacado (`★ 7.8`, con color semántico según rango de puntuación).
- [x] **Año de estreno** (`year`), **duración** (`duration`) o **temporadas y episodios** (`3 temp. · 22 ep.` en series).
- [x] **Píldoras de género** (hasta 3 de `genres`, p. ej. `Animación · Comedia · Familia`) acotadas al ancho útil.
- [x] **Frase promocional (`tagline`)** en formato discreto cuando esté presente, con respaldo limpio sin separadores huérfanos.

---

## 2. Logo oficial de título de TMDB (`logo`) con respaldo tipográfico

**Estado:** Completada en `2.4p2` (`versionCode 39`) y validada en Fire TV físico. [Resultado de la fase 4](plan_de_desarrollo.md#fase-4--pruebas-automatizadas-testsunit_perfpy-compilación-24p2-versioncode-39-y-validación-en-fire-tv).

- [x] Obtener y seleccionar la URL del logo en la consulta de metadatos de TMDB.
- [x] Renderizar el PNG transparente oficial de TMDB (`logo`) en el encabezado de la ficha mediante `PosterLoader`, respetando proporción y altura máxima.
- [x] Conservar el título tipográfico actual como respaldo inmediato mientras carga o si el título no dispone de logo.
- [x] Cubrir proporciones extremas, contraste sobre el fondo y liberación de logos de la caché al iniciar la reproducción.
- [x] Validar el resultado en Fire TV.

---

## 3. Sinopsis completa + panel *"Información y reparto"* en Cinema

**Estado:** Pendiente

- [ ] **En la ficha principal**: ampliar el bloque de `plot` a 3 líneas limpias y mostrar debajo una línea compacta con **Dirección** (`director`) y los primeros 3–4 nombres del **reparto** (`cast`).
- [ ] **En `Modals.java`**: añadir una vista desplazable (`↑ ↓`) accesible desde la ficha o `Más opciones` con sinopsis íntegra, director/creador, reparto completo, todos los géneros, año, duración, calificación TMDB y botón directo **Ver tráiler** cuando `trailers` contenga URL.

---

## 4. Mejor contraste del *backdrop* y progreso en *Continuar viendo*

**Estado:** Pendiente

- [ ] Ampliar el degradado oscuro izquierdo e inferior sobre el `backdrop` de TMDB para garantizar lectura nítida en fondos muy claros o con texto incrustado.
- [ ] Mostrar el tiempo restante junto a la barra de progreso cuando el título forme parte de *Continuar viendo* (p. ej. `"Restan 42 min"`).

---

## 5. Detalle enriquecido del episodio enfocado en *Temporadas y episodios*

**Estado:** Pendiente

- [ ] Mostrar al navegar la lista de episodios de una serie el título completo, temporada/episodio, duración y progreso visto del capítulo enfocado sin recortes.
