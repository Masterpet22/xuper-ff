# Instrucciones para agentes — `xuper-ff` (Antigravity y Codex)

Al iniciar cualquier tarea en este repositorio, **lee y respeta** las guías canónicas en `docs/`:

1. [`docs/reglas_de_desarrollo.md`](docs/reglas_de_desarrollo.md) — estándares Java/Smali, multi-DEX, concurrencia, memoria, pruebas y cierre de planes.
2. [`docs/reglas_de_interfaz.md`](docs/reglas_de_interfaz.md) — lenguaje visual **100 % Cinema**, paleta, tipografía, componentes, D-pad y reglas anti-superposición.
3. [`docs/reglas_de_compilación.md`](docs/reglas_de_compilación.md) — canales `oficial` / `pruebas`, longitudes binarias del manifiesto, firma persistente y registro del último `versionCode` (Sección 7).
4. [`docs/herramientas_de_desarrollo.md`](docs/herramientas_de_desarrollo.md) — rutas locales de herramientas (Windows), secretos fuera del repo, comandos de compilación/pruebas y uso coordinado entre Antigravity y Codex.
5. [`docs/reglas_de_Github.md`](docs/reglas_de_Github.md) — reglas para `commit`/`push` exitosos, resolución segura de errores de `push` y registro histórico obligatorio de incidencias resueltas.
6. [`docs/plan_de_desarrollo.md`](docs/plan_de_desarrollo.md) y [`docs/mejoras_propuestas.md`](docs/mejoras_propuestas.md) — plan activo y propuestas pendientes.

---

## Arranque de sesión (obligatorio al alternar entre Antigravity y Codex)
* Ejecuta `git status -s`, `git branch -vv` y `git log -n 5 --oneline` antes de editar nada.
* Revisa la Sección 7 de `docs/reglas_de_compilación.md` antes de elegir `VERSION_NAME` (exactamente 5 caracteres ASCII) y `VERSION_CODE` (estrictamente creciente).

## Reglas invariables
* **Ramas y Git**: trabajar siempre en ramas dedicadas; nunca hacer `commit`, `push` ni fusionar en `main` sin solicitud explícita del usuario. Nunca subir archivos de `build/`, `*.apk`, `*.jks`, `*.pass`, tokens ni temporales. Ante cualquier error de `push`, intentar resolverlo de forma segura y **registrar el problema y su solución** en `docs/reglas_de_Github.md`.
* **Interfaz 100 % Cinema**: no reintroducir ni exponer la interfaz clásica (`v.base`) ni el chrome nativo del reproductor (`c.setChrome(false)`).
* **Compatibilidad y rendimiento (Fire TV `AFTSSS`)**:
  * Compilar con **Java 8** (`ecj -8` / `--release 8`) y `d8 --min-api 26`.
  * Todo `Thread` / `ExecutorService` nuevo debe ser **daemon** (`setDaemon(true)`).
  * Mantener **0 asignaciones (`new`)** en rutas `onDraw` / `draw*` (verificado con `javap -c -p` en `tests/unit_perf.py`).
  * Al crear una nueva clase en `src/`, registrarla en la línea `d8` de `build.sh` y en la lista de copia de `tests/unit_perf.py`.
  * Mantener `assets/rd.json` en una sola línea y **0 clases duplicadas** entre `classes*.dex`.
* **Pruebas y Fire TV**:
  * Ejecutar `scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py` y `tests/unit_perf.py` tras cambios de código.
  * Instalar en Fire TV (`10.0.0.56:5555`) únicamente con `adb install -r` (sin borrar datos de usuario) y limpiar `/data/local/tmp/scr.png` tras capturas.
* **Seguimiento en `docs/mejoras_propuestas.md`**:
  * Mantener el seguimiento con casillas `- [ ]` / `- [x]` y estados (`Pendiente`, `En curso`, `Completada` + versión/`versionCode`) en `docs/mejoras_propuestas.md`, equivalente al de `docs/plan_de_desarrollo.md`: marcar `En curso` al abrir un plan para una propuesta y marcar `[x]` / `Completada` al cerrarlo.
* **Cierre obligatorio de todo plan de desarrollo**:
  * Al completar todas las fases y condiciones de `docs/plan_de_desarrollo.md`:
    1. Marcar todas las tareas del plan como `[x]`.
    2. Marcar como completada la propuesta origen en `docs/mejoras_propuestas.md`.
    3. Compilar y verificar una APK firmada del canal **`pruebas`** (`com.xupertv.ffpr.tv` — `Xuper PR`, `apksigner verify` v2/v3, `zipalign -c -p 4`, `aapt2 dump badging`, `0` duplicados DEX) y actualizar la Sección 7 de `docs/reglas_de_compilación.md`.
