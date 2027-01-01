# Reglas de GitHub — `xuper-ff` (Commits, Push y Registro de Errores)

Este documento establece las normas obligatorias para realizar `commit` y `push` exitosos hacia `origin` (`https://github.com/Masterpet22/xuper-ff.git`) tanto desde **Antigravity** como desde **Codex**, así como el protocolo obligatorio para **resolver errores de `push` y registrar su solución** con el fin de evitar repetirlos en el futuro.

---

## 1. Reglas obligatorias antes de hacer `commit` y `push`

1. **Autorización explícita del usuario**:
   * Nunca ejecutar `git commit`, `git push` ni fusionar en `main` sin solicitud explícita del usuario.
2. **Ramas y sincronización previa**:
   * Verificar siempre `git status -s`, `git branch -vv` y `git remote -v` antes de subir.
   * Trabajar en ramas dedicadas (`feat/*`, `fix/*`, etc.); no hacer `push` directo a `main` salvo instrucción expresa del usuario.
   * Ejecutar `git fetch origin` antes del `push` para detectar si otro agente (Antigravity/Codex) o el usuario ya publicó commits en la misma rama.
3. **Higiene de archivos y seguridad (Secret Scanning / Push Protection)**:
   * Revisar `git diff --cached --stat` antes de confirmar para asegurar que **no** se incluyan:
     * Artefactos compilados o pesados: `build/`, `*.apk`, `*.dex`, `*.class`, `*.png` de capturas temporales (`scratch/`).
     * Secretos o credenciales: `*.jks`, `*.keystore`, `*.p12`, `*.pass`, `*.token`, `.env` o tokens TMDB/GitHub en texto plano.
     * Cachés locales: `__pycache__/`, `*.pyc`, `*.tmp`.
   * Ningún archivo nuevo debe superar el límite recomendado de GitHub (`50 MB` advertencia / `100 MB` rechazo).
4. **Compatibilidad con CI (`.github/workflows/ci.yml`)**:
   * Antes de hacer `push` de cambios de código, comprobar que las suites offline (`scripts/check_rd_streams.py`, `tests/check.py`, `tests/navigation.py`, `tests/unit_perf.py`) pasen sin errores para no romper la integración continua.
5. **Publicación correcta de la rama**:
   * Si la rama local no tiene *upstream* configurado, usar `git push -u origin <rama>`.
   * Si ya tiene *upstream*, usar `git push` (verificando antes que la rama activa coincida con el destino esperado).

---

## 2. Prohibiciones estrictas

* **Prohibido `git push --force` sobre `main`** (y evitar `--force` en cualquier rama compartida; si fuese estrictamente necesario tras un rebase local en una rama personal autorizada, usar únicamente `--force-with-lease` y solo con aprobación del usuario).
* **Prohibido omitir controles de seguridad**: no intentar evadir *GitHub Push Protection*, permisos del repositorio ni hooks de verificación (`--no-verify`).
* **Prohibido exponer credenciales**: nunca incrustar tokens personales (`ghp_...`, `github_pat_...`) en la URL del remoto (`git remote set-url`) ni imprimirlos en logs.
* **Prohibido destruir trabajo local sin respaldo**: no ejecutar `git reset --hard` ni `git clean -fd` para "salir de un error" sin confirmar primero qué archivos se perderían.

---

## 3. Protocolo ante errores de `push`

Cuando un `git push` falle:

1. **Diagnosticar la causa exacta** leyendo el error completo de Git/GitHub (`non-fast-forward`, `no upstream branch`, `GH013 Push Protection`, `large files`, `authentication failed`, `HTTP 403/408/500`, conflicto de fin de línea o bloqueo `.git/index.lock`).
2. **Intentar resolverlo de forma segura**:
   * **Sin rama remota asignada (`has no upstream branch`)**: ejecutar `git push -u origin <rama>`.
   * **Desactualizado respecto al remoto (`rejected — fetch first / non-fast-forward`)**: ejecutar `git fetch origin`, inspeccionar `git log --oneline HEAD..origin/<rama>` y sincronizar con `git pull --rebase origin <rama>` (resolviendo conflictos si los hubiera y volviendo a correr pruebas antes de reintentar `git push`).
   * **Archivo prohibido, pesado o secreto en el último commit local (no publicado aún)**: retirarlo del commit con `git reset --soft HEAD~1`, añadir el patrón a `.gitignore` si corresponde, confirmar sin el archivo sensible y reintentar `git push`.
   * **Error transitorio de red/TLS (`HTTP 500`, timeout, `RPC failed`)**: reintentar una vez tras verificar conectividad; si el paquete es grande, confirmar que no haya binarios accidentales en el commit.
   * **Error de autenticación / permisos (`403`, token expirado, credencial inválida)**: **detenerse** e informar al usuario para que renueve la sesión en Git Credential Manager / GitHub CLI; nunca intentar eludir la autenticación.
3. **Verificar el resultado**: tras lograr un `push` exitoso, comprobar `git status -s` y `git branch -vv` para confirmar que la rama local y `origin/<rama>` estén sincronizadas.

---

## 4. Regla de aprendizaje continuo (obligatoria)

> **Cada vez que ocurra un error al ejecutar `git push` y se logre resolver, es obligatorio registrar el incidente y su solución en la Sección 5 de este documento antes de cerrar la tarea.**

Cada entrada nueva debe incluir:
* **Fecha y rama** donde ocurrió.
* **Error exacto** (mensaje o código devuelto por Git/GitHub).
* **Causa raíz** identificada.
* **Solución aplicada** (comandos o ajuste exacto que lo resolvió).
* **Prevención futura** (regla concreta para evitar que vuelva a suceder).

Si el problema no puede resolverse de forma segura, **no forzar el `push`**: documentar el bloqueo al usuario con el error exacto y esperar instrucciones.

---

## 5. Registro histórico de errores resueltos

*(Añadir las nuevas incidencias en orden cronológico inverso — más recientes arriba.)*

### 2027-01-01 — `main` — `Out of memory, malloc failed` durante `git push` en Windows
* **Error:** `fatal: Out of memory, malloc failed (tried to allocate 1048576 bytes)` (exit code `128`) al ejecutar `git push origin main` tras un commit de 21 archivos con Git `2.55.0.windows.5`.
* **Causa raíz:** El subproceso de empaquetado/compresión de Git (`pack-objects` / buffers multihilo sin límite en Windows) agotó la asignación de memoria contigua de 1 MB durante la fase de envío/actualización de referencias.
* **Solución aplicada:**
  1. Reintentar el envío limitando explícitamente la memoria y los hilos de empaquetado:
     ```powershell
     git -c pack.threads=1 -c pack.windowMemory=64m -c pack.packSizeLimit=64m -c pack.deltaCacheSize=64m -c core.packedGitLimit=64m -c core.packedGitWindowSize=64m push origin main
     ```
  2. Confirmar el hash exacto publicado en GitHub con `git ls-remote origin refs/heads/main`.
* **Prevención:** En Windows (especialmente en commits con múltiples archivos o tras sesiones largas con el JDK/Apktool), usar los parámetros de memoria acotada (`pack.threads=1`, `pack.windowMemory=64m`, `pack.deltaCacheSize=64m`, `core.packedGitLimit=64m`) en `git push` y verificar siempre el hash remoto con `git ls-remote` si ocurre un fallo de memoria.

### Plantilla para nuevos registros
```markdown
### YYYY-MM-DD — `<rama>` — Resumen breve del error
* **Error:** `<mensaje exacto devuelto por git push>`
* **Causa raíz:** Explicación breve de por qué ocurrió.
* **Solución aplicada:** Pasos/comandos que resolvieron el problema.
* **Prevención:** Regla o comprobación para evitar repetirlo.
```

---

### Referencia preventiva inicial (errores comunes en este entorno)
* **Alternancia entre Antigravity y Codex en la misma rama (`non-fast-forward`)**: antes de confirmar o hacer `push`, ejecutar siempre `git fetch origin` y `git status -s` + `git branch -vv` para comprobar si el otro agente o una app externa ya subió commits (como ocurrió al confirmar cambios desde otra herramienta).
* **Aviso de finales de línea CRLF/LF en Windows**: Git en Windows puede advertir `LF will be replaced by CRLF` en archivos `.md`/`.sh`. Conservar terminaciones **LF** en `build.sh` (ejecutado por Git Bash) para evitar errores `\r: command not found` al compilar en CI Linux o Git Bash.
