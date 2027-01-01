# Herramientas de desarrollo — XUPER FF (Antigravity y Codex)

Este documento centraliza las herramientas locales, variables de entorno, scripts del repositorio, comandos de validación y convenciones operativas para trabajar en **`xuper-ff`** tanto desde **Antigravity** como desde **Codex**, garantizando continuidad al alternar entre ambos agentes.

> Antes de implementar cambios o compilar, consultar siempre junto a este archivo:
> * [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) — estándares de código Java/Smali, concurrencia, memoria y pruebas.
> * [`reglas_de_interfaz.md`](reglas_de_interfaz.md) — guía de diseño Cinema, paleta, componentes, foco D-pad y reglas anti-superposición.
> * [`reglas_de_compilación.md`](reglas_de_compilación.md) — canales `oficial`/`pruebas`, firma persistente y registro del último `versionCode`.
> * [`reglas_de_Github.md`](reglas_de_Github.md) — reglas para `push` exitosos y registro obligatorio de errores resueltos.
> * [`plan_de_desarrollo.md`](plan_de_desarrollo.md) — fases activas y criterios de aceptación.

---

## 1. Cadena de herramientas local (Windows)

| Herramienta | Versión verificada | Ruta local en el equipo | Uso principal |
| --- | --- | --- | --- |
| **JDK (Temurin)** | OpenJDK `21.0.12.1` LTS | `C:\Program Files\Eclipse Adoptium\jdk-21.0.12.101-hotspot\bin` | `java`, `javac --release 8`, `javap -c -p` (verificación de bytecode) |
| **Python 3** | `3.14.6` | En `PATH` (`python` / `python3`) | Empaquetado (`package.py`), generadores RD y suites `tests/*.py` |
| **Git Bash** | Git for Windows | `C:\Program Files\Git\bin\bash.exe` | Ejecución de `build.sh` en Windows |
| **Apktool** | `2.11.1` | `C:\Users\Erick\tools\apktool.jar` | Desensamblado (`apktool d -r -f`) y ensamblado (`apktool b`) de `base.apk` |
| **ECJ** | `3.39.0` | `C:\Users\Erick\tools\ecj.jar` | Compilación Java 8 (`-8`) de `src/*.java` + `build/gen/rd/Data.java` |
| **Android SDK Platform** | API `36` | `C:\Users\Erick\AppData\Local\Android\Sdk\platforms\android-36\android.jar` | `bootclasspath` / `--lib` para `ecj` y `d8` |
| **Android Build Tools** | `36.0.0` | `C:\Users\Erick\AppData\Local\Android\Sdk\build-tools\36.0.0` | `d8` (`--min-api 26`), `dexdump`, `zipalign`, `apksigner`, `aapt2` |
| **Android Platform Tools** | ADB `1.0.41` (`37.0.1`) | `C:\Users\Erick\AppData\Local\Android\Sdk\platform-tools\adb.exe` | Instalación en sitio (`adb install -r`), control D-pad, `screencap` y `logcat` |
| **Fire TV de pruebas** | Fire TV Stick (`AFTSSS`) | `10.0.0.56:5555` (ADB por red) | Validación visual, navegación con control remoto y rendimiento real |

---

## 2. Credenciales y secretos fuera del repositorio

Todos los archivos sensibles residen en **`C:\Users\Erick\.keys\xuper-ff\`** (`~/.keys/xuper-ff/`) y **jamás** deben añadirse al repositorio ni imprimirse en logs o respuestas:

| Archivo | Propósito | Variable de entorno asociada |
| --- | --- | --- |
| `keystore-pruebas.jks` | Firma persistente del canal **`pruebas`** (`com.xupertv.ffpr.tv` — `Xuper PR`) | `KEYSTORE` |
| `pruebas.pass` | Contraseña del almacén de pruebas | `PASSWORD_FILE` |
| `tmdb-read-access.token` | Token de lectura TMDB v3 incluido opcionalmente al empaquetar | Detectado automáticamente por `package.py` (o vía `TMDB_TOKEN_FILE` / `TMDB_READ_ACCESS_TOKEN`) |
| `keystore-oficial.jks` *(pendiente)* | Firma oficial (`com.xupertv.ff22.tv` — `XUPER FF`) | Reservado para releases oficiales desde `main` |

---

## 3. Scripts y suites automatizadas del repositorio

### Compilación y empaquetado
* **`build.sh`**: pipeline completo (descarga/verifica `build/base.apk`, aplica Smali y `patch_native_slot.py`, genera catálogo RD, compila Java 8 con `ecj`, genera `classes5.dex` con `d8`, ejecuta las 3 suites de prueba, empaqueta con `package.py`, alinea con `zipalign` y firma con `apksigner`).
* **`package.py`**: ensambla `build/unsigned.apk` conservando recursos base, parchea `AndroidManifest.xml` (longitudes exactas: `packageName=19`, `versionName=5`, `app_label=8`), aplica branding naranja (`branding/pruebas/` + `res/XB.xml`) cuando `BUILD_FLAVOR=pruebas` e incrusta `assets/tmdb-logo.png` y `assets/tmdb-read-access.token` (si existe).

### Scripts auxiliares (`scripts/`)
* **`scripts/check_rd_streams.py`**: valida offline el esquema e integridad de `channels/rd/channels.json` (169 canales RD).
* **`scripts/gen_rd_data.py`**: genera `build/gen/rd/Data.java` y el `build/base/assets/rd.json` en una sola línea (requisito de `BufferedReader.readLine()` en `Cinema.smali`).
* **`scripts/patch_native_slot.py`**: inyecta el soporte de `FastTV` y `PlayerFix` en `MainActivity$NativeSlot.smali`.
* **`scripts/audit_rd_epg.py`**: auditoría opcional de disponibilidad HTTP y cobertura EPG para los canales RD.

### Suites de verificación (`tests/`)
* **`tests/check.py`**: desensambla `build/dex/classes.dex` con `dexdump` y comprueba que **todas** las referencias a `Cinema`, `NativeTvController`, `TvItem`, `MainActivity` y `NativeSlot` existan con firma exacta y visibilidad no privada en el Smali real, además de verificar `Lrd/Data;` y `Lrd/Feeds;`.
* **`tests/navigation.py`**: compila y valida la lógica independiente de navegación (`route`, `football`, `timer`, `clamp`) en `Panels.java`.
* **`tests/unit_perf.py`**: suite integral que compila los fuentes reales en Java 8, inspecciona bytecode con `javap -c -p` (garantizando **0 asignaciones `new` en rutas de `onDraw`** y protecciones Smali), valida `package.py` y `gen_rd_data.py`, y ejecuta las pruebas funcionales (`SuiteFeeds`, `Timeline`, `FastTV`, `PlayerFix`, `PlayerControls`, `MemoryGuard`, `PosterLoader`, `Panels`, `Modals`, `Tmdb`, `Guide`, `FilmStrip`).

---

## 4. Comandos rápidos de trabajo

### A. Validación offline rápida (sin recompilar APK completo)
Útil al iterar en fases intermedias sobre `src/*.java` (PowerShell):

```powershell
$env:PATH = "C:\Program Files\Eclipse Adoptium\jdk-21.0.12.101-hotspot\bin;C:\Users\Erick\AppData\Local\Android\Sdk\build-tools\36.0.0;" + $env:PATH
$env:ECJ = "C:/Users/Erick/tools/ecj.jar"
$env:ANDROID_JAR = "C:/Users/Erick/AppData/Local/Android/Sdk/platforms/android-36/android.jar"

python scripts\check_rd_streams.py
python scripts\gen_rd_data.py build\gen\rd\Data.java --asset build\base\assets\rd.json
$srcs = (Get-ChildItem src\*.java | ForEach-Object { $_.FullName }) + @((Resolve-Path build\gen\rd\Data.java).Path)
java -jar $env:ECJ -8 -warn:none -encoding UTF-8 -bootclasspath $env:ANDROID_JAR -d build\out $srcs

$dexInputs = @()
foreach ($pat in @("Panels*.class","Modals*.class","Tmdb*.class","DetailMeta*.class","SearchHistory*.class","Backup*.class","Timeline*.class","FastTV*.class","PlayerFix*.class","PlayerControls*.class","MemoryGuard*.class","PosterLoader*.class","Guide*.class","FilmStrip*.class")) {
    $dexInputs += (Get-ChildItem "build\out\com\xupertv\plus\tv\$pat" | ForEach-Object { $_.FullName })
}
$dexInputs += (Get-ChildItem "build\out\rd\Data.class","build\out\rd\Feeds*.class" | ForEach-Object { $_.FullName })
& "C:\Users\Erick\AppData\Local\Android\Sdk\build-tools\36.0.0\d8.bat" --min-api 26 --lib $env:ANDROID_JAR --classpath build\out --output build\dex $dexInputs

python tests\check.py
python tests\navigation.py
python tests\unit_perf.py
```

### B. Compilación y firma completa del canal Pruebas (`build.sh`)
Antes de compilar, verificar el siguiente `VERSION_CODE` y `VERSION_NAME` (exactamente 5 caracteres) en la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md):

```powershell
$env:PATH = "C:\Program Files\Eclipse Adoptium\jdk-21.0.12.101-hotspot\bin;C:\Users\Erick\AppData\Local\Android\Sdk\build-tools\36.0.0;C:\Users\Erick\tools\bin;" + $env:PATH
$env:APKTOOL = "C:/Users/Erick/tools/apktool.jar"
$env:ECJ = "C:/Users/Erick/tools/ecj.jar"
$env:ANDROID_JAR = "C:/Users/Erick/AppData/Local/Android/Sdk/platforms/android-36/android.jar"
$env:BUILD_FLAVOR = "pruebas"
$env:VERSION_NAME = "2.4p1"
$env:VERSION_CODE = "38"
$env:KEYSTORE = "C:/Users/Erick/.keys/xuper-ff/keystore-pruebas.jks"
$env:PASSWORD_FILE = "C:/Users/Erick/.keys/xuper-ff/pruebas.pass"
& "C:\Program Files\Git\bin\bash.exe" build.sh
```

*(En Linux / Git Bash directamente, exportar las mismas variables con `export` y ejecutar `bash build.sh`.)*

### C. Verificación obligatoria de duplicados DEX
Confirmar siempre **0 clases duplicadas** entre `classes.dex..classes5.dex` antes de instalar:

```python
import zipfile, subprocess, tempfile, os
dexdump = r"C:\Users\Erick\AppData\Local\Android\Sdk\build-tools\36.0.0\dexdump.exe"
apk = "build/Xuper-FF-2.4p1-FireTV-pruebas.apk"
seen, dups = {}, []
with tempfile.TemporaryDirectory() as td:
    with zipfile.ZipFile(apk) as z:
        for d in sorted(n for n in z.namelist() if n.endswith(".dex")):
            p = os.path.join(td, d)
            open(p, "wb").write(z.read(d))
            out = subprocess.check_output([dexdump, p], text=True, errors="replace")
            classes = [l.split("'", 2)[1] for l in out.splitlines() if "Class descriptor" in l]
            print(f"{d}: {len(classes)} classes")
            for c in classes:
                if c in seen: dups.append((c, seen[c], d))
                else: seen[c] = d
print(f"Total DEX classes: {len(seen)}, duplicates: {len(dups)}")
assert not dups, dups[:10]
```

### D. Instalación y auditoría en Fire TV físico (`10.0.0.56:5555`)
Usar siempre `adb install -r` para conservar sesión, perfiles, favoritos, historial y configuración:

```powershell
$adb = "C:\Users\Erick\AppData\Local\Android\Sdk\platform-tools\adb.exe"
& $adb connect 10.0.0.56:5555
& $adb -s 10.0.0.56:5555 install -r build\Xuper-FF-2.4p1-FireTV-pruebas.apk
& $adb -s 10.0.0.56:5555 logcat -c
& $adb -s 10.0.0.56:5555 shell monkey -p com.xupertv.ffpr.tv -c android.intent.category.LAUNCHER 1

# Captura de pantalla (limpiar siempre /data/local/tmp/scr.png al terminar)
& $adb -s 10.0.0.56:5555 shell screencap -p /data/local/tmp/scr.png
& $adb -s 10.0.0.56:5555 pull /data/local/tmp/scr.png captura.png
& $adb -s 10.0.0.56:5555 shell rm -f /data/local/tmp/scr.png

# Revisión de errores
& $adb -s 10.0.0.56:5555 logcat -d -s AndroidRuntime:E XuperFF:W XuperFF:E
```

Códigos `input keyevent` más usados para automatizar D-pad en Fire TV:
`19` (`↑`), `20` (`↓`), `21` (`←`), `22` (`→`), `23` (`OK`), `4` (`Atrás`), `82` (`Menú`), `85` (`Play/Pause`), `89` (`Rewind`), `90` (`Fast-Forward`), `166`/`167` (`CH+`/`CH-`).

---

## 5. Flujo de trabajo en Antigravity vs. Codex

Ambos agentes operan sobre el mismo repositorio y deben respetar las mismas reglas técnicas, pero tienen particularidades operativas que conviene aprovechar de forma complementaria:

| Aspecto | **Antigravity** | **Codex** |
| --- | --- | --- |
| **Shell en Windows** | Windows PowerShell 5.1 por defecto (sin `&&`/`||`; usar `;` y verificar `$LASTEXITCODE`, y llamar a `bash.exe build.sh` para `build.sh`). | Puede ejecutarse en PowerShell, Git Bash o WSL/Linux (en sesiones Linux/sandbox usar `bash build.sh` directamente). |
| **Edición e inspección** | Herramientas nativas (`read_file`, `edit_file`, `write_file`, `run_command`), lectura directa de imágenes PNG para auditoría visual. | Parcheo directo (`apply_patch`), búsqueda rápida con `rg`, ejecución de pruebas locales o en contenedor. |
| **Auditoría visual en Fire TV** | Ideal para capturar pantallas con `adb screencap` y **verificarlas visualmente** (superposiciones, recortes, contraste, foco D-pad, pósteres y metadatos TMDB). | Ideal cuando no hay acceso directo a red/ADB (en entornos sandbox): centrarse en lógica, Smali, refactorización y suites offline (`check.py`, `navigation.py`, `unit_perf.py`). |
| **Archivos temporales** | Guardar capturas y scripts desechables en el directorio `scratch/` de la conversación, **nunca** dentro del repo. | Usar `tempfile` / directorio temporal del sistema (`%TEMP%` o `/tmp`), nunca dejar archivos sueltos en el repo. |
| **Sincronización al cambiar de agente** | Al retomar trabajo hecho en Codex: ejecutar primero `git status -s`, `git branch -vv`, `git log -n 5 --oneline` y revisar la Sección 7 de `docs/reglas_de_compilación.md`. | Al retomar trabajo hecho en Antigravity: ejecutar los mismos comandos Git, leer `docs/plan_de_desarrollo.md` y respetar los `versionCode` ya instalados en el Fire TV. |

---

## 6. Lista de verificación común para ambos agentes

1. **Al agregar una clase Java nueva en `src/`**:
   * Añadir `<Clase>*.class` a la línea de `d8` en `build.sh`.
   * Añadir `"<Clase>.java"` al bucle de copia en `tests/unit_perf.py`.
   * Declarar en `src/Api.java` solo firmas reales verificadas en `build/base/smali/` o `ui/` (sin comas dentro de genéricos en declaraciones `native`, para compatibilidad con `unnative` en `unit_perf.py`).
2. **Rendimiento y seguridad en Fire TV**:
   * Compilar siempre con compatibilidad **Java 8** y `d8 --min-api 26`.
   * Todos los `Thread` / `ExecutorService` nuevos deben ser **daemon** (`setDaemon(true)`).
   * Mantener **0 asignaciones (`new`)** dentro de métodos de dibujo (`onDraw` / `draw*`) y verificarlo con `javap -c -p` en `tests/unit_perf.py`.
3. **Control de versiones, cierre de planes y ramas**:
   * Trabajar siempre en ramas dedicadas (`feat/*`, `fix/*`, etc.); no hacer `commit`/`push` ni fusionar a `main` sin indicación explícita del usuario.
   * **Seguimiento en `docs/mejoras_propuestas.md`**: mantener casillas `- [ ]` / `- [x]` y estado (`Pendiente` / `En curso` / `Completada` + versión/`versionCode`) sincronizados con `docs/plan_de_desarrollo.md`.
   * **Al terminar todas las condiciones de `docs/plan_de_desarrollo.md`**: marcar todas las fases como `[x]`, marcar como completada la propuesta base en `docs/mejoras_propuestas.md`, compilar y verificar una APK firmada del canal `pruebas` (`BUILD_FLAVOR=pruebas`, con `VERSION_CODE` incrementado) y actualizar la Sección 7 de [`reglas_de_compilación.md`](reglas_de_compilación.md).
