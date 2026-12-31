# Plan de desarrollo — Carga fiable de miniaturas, caché en disco y placeholders (`PosterLoader.java`)

**Objetivo:** resolver la falla de carga de miniaturas de películas y series (especialmente visible en *Tendencias* y al volver del reproductor) reemplazando el cargador básico `Cinema$5.smali` por un módulo Java robusto ([`src/PosterLoader.java`](../src/PosterLoader.java)) con redirecciones `http ↔ https`, cabeceras compatibles, *backoff* progresivo, caché en disco acotada en `cacheDir/posters/` y *placeholder* visual limpio para títulos sin póster válido en origen, respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.3p2`, `VERSION_CODE=30`).

---

## Fase 1 — Módulo `src/PosterLoader.java` (red robusta, caché en disco y placeholder)

- [ ] **1.1. Normalización de URLs y descarga HTTP/HTTPS resiliente**
  - Implementar `normalizeUrl(String raw)`: limpiar espacios, expandir `//host/...` a `https://host/...`, y resolver rutas TMDB relativas (`/xxx.jpg` → `https://image.tmdb.org/t/p/w500/xxx.jpg`).
  - Implementar descarga con `HttpURLConnection` siguiendo manualmente hasta **4 redirecciones** (`301`/`302`/`303`/`307`/`308`), incluyendo saltos `http:// ↔ https://` (que Java bloquea por defecto) y `Location` relativa.
  - Enviar cabeceras compatibles (`User-Agent` estándar, `Accept: image/webp,image/*,*/*;q=0.8`), *timeouts* acotados (`6 s` conexión / `8 s` lectura) y límite estricto de lectura (`5 MB`).
  - Decodificación segura con muestreo `inSampleSize` (respetando `Cinema.light`: `840/432 px` en modo ligero, `1390/850 px` en modo normal) usando `RGB_565` para portadas opacas (JPEG) y `ARGB_8888` para imágenes con transparencia (PNG/WebP de logos TV).
- [ ] **1.2. Caché en disco acotada (`cacheDir/posters/`) y *backoff* progresivo**
  - Guardar los bytes validados en `cacheDir/posters/<sha256>.img` mediante escritura atómica `.tmp` + `renameTo`, con tope máximo de `24 MB` / `300` archivos (poda LRU por `lastModified` en segundo plano).
  - Al consultar `PosterLoader.get(Cinema, url)`:
    1. Devolver de inmediato si está en `Cinema.cache` (`O(1)` en hilo UI).
    2. Si no está en RAM, despachar a un pool *daemon* (`4` hilos, cola acotada hasta `24` pendientes) que intenta primero leer desde disco (recarga instantánea tras liberar `Cinema.cache` con `MemoryGuard`) y solo acude a red si no existe en disco.
  - Reemplazar el castigo fijo de `90 s` al primer fallo por *backoff* progresivo (`8 s` → `25 s` → `90 s` en errores transitorios; `180 s` en `HTTP 404/410` o imagen inválida), con `isUnavailable(String url)` para saber cuándo una portada falló o viene vacía.
- [ ] **1.3. Placeholder visual limpio para tarjetas sin portada**
  - Implementar `PosterLoader.drawPlaceholder(Cinema v, TvItem item, float x, float y, float w, float h)` (sin asignaciones en `onDraw`, usando `v.box` y `v.text`) que dibuje un fondo sutil con las iniciales del título (ej. `PF` / `MS`) cuando la URL de póster esté vacía o haya fallado definitivamente.

---

## Fase 2 — Integración en `Cinema.smali`, `MemoryGuard.java` y `build.sh`

- [ ] **2.1. Delegar `Cinema.art(String)` y el placeholder de `Cinema.tile(...)` a `PosterLoader`**
  - Reemplazar el cuerpo de `Cinema.art(String)` en `ui/com/xupertv/plus/tv/Cinema.smali` por una llamada directa a `PosterLoader.get(this, url)` y retirar las clases internas obsoletas `Cinema$5.smali` y `Cinema$5$1.smali`.
  - En `Cinema.tile(...)`, cuando `PosterLoader.shouldDrawPlaceholder(this, item)` sea verdadero, invocar `PosterLoader.drawPlaceholder(...)` antes del texto inferior de la tarjeta.
- [ ] **2.2. Coordinación con `MemoryGuard.java` y empaquetado en `build.sh`**
  - En `MemoryGuard.java`, al recibir presión crítica (`TRIM_MEMORY_RUNNING_CRITICAL` / `COMPLETE` / `onLowMemory`), disparar la poda asíncrona de caché en disco (`PosterLoader.pruneDiskCacheAsync(cacheDir)`).
  - Añadir `build/out/com/xupertv/plus/tv/PosterLoader*.class` a la lista de `d8` en `build.sh`, verificando `0` clases duplicadas entre DEX y `tests/check.py` OK.

---

## Fase 3 — Pruebas unitarias y verificación offline (`tests/unit_perf.py`)

- [ ] **3.1. Añadir `testPosterLoader()` en `tests/unit_perf.py`**
  - Validar `normalizeUrl(...)` (`https://`, `http://`, `//host`, ruta relativa TMDB `/abc.jpg`, vacío/`null`).
  - Levantar servidor `HttpServer` local probando:
    - Seguimiento de redirección `302` → `200` con cabecera `User-Agent` presente y guardado en caché de disco (`posters/*.img`).
    - Recuperación directa desde disco tras vaciar `Cinema.cache` (sin segunda petición HTTP).
    - *Backoff* progresivo ante `HTTP 500` (`8 s` → `25 s` → `90 s`) y bloqueo largo ante `HTTP 404` (`isUnavailable == true`).
    - Rechazo de respuestas mayores a `5 MB` y poda LRU de caché en disco por límite de archivos/tamaño.
    - Generación de iniciales y `drawPlaceholder` sin asignaciones prohibidas en `onDraw`.
- [ ] **3.2. Ejecutar todas las suites offline**
  - Verificar sin errores: `scripts/check_rd_streams.py`, `tests/unit_perf.py`, `tests/navigation.py` y `tests/check.py`.

---

## Fase 4 — Compilación de pruebas (`2.3p2`, `versionCode 30`) y verificación en Fire TV

- [ ] **4.1. Compilar y firmar `Xuper-FF-2.3p2-FireTV-pruebas.apk`**
  - Ejecutar `build.sh` con `BUILD_FLAVOR=pruebas`, `VERSION_NAME=2.3p2`, `VERSION_CODE=30` y `keystore-pruebas.jks`.
  - Verificar `apksigner verify` (v2/v3), `zipalign -c 4`, `aapt2 dump badging` (`com.xupertv.ffpr.tv`, `Xuper PR`, `2.3p2`, `code 30`) y `0` clases duplicadas en DEX.
- [ ] **4.2. Validación visual y de memoria en Fire TV físico (`10.0.0.56:5555`, modelo `AFTSSS`)**
  - Instalar en sitio con `adb install -r` conservando perfil y datos.
  - Abrir Inicio y capturar la fila **Tendencias** comprobando que se rescaten las miniaturas válidas y que las que vengan sin póster desde el servidor muestren el *placeholder* limpio con iniciales.
  - Entrar a reproducir un video (disparando `MemoryGuard`) y volver al catálogo verificando recarga instantánea de portadas desde `cacheDir/posters/`.
  - Comprobar `dumpsys meminfo`, Logcat con **0 errores** fatales/OOM/`Canvas`, limpiar temporales y detener con `am force-stop com.xupertv.ffpr.tv`.
