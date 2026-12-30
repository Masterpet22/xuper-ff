# Plan de desarrollo — Punto 3: Mantenibilidad y arquitectura del repositorio

Este plan detalla la ejecución paso a paso de las mejoras del **Punto 3** de [`mejoras-propuestas.md`](mejoras-propuestas.md), respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

*(Nota: `Guide`, `Feeds` y `FilmStrip` ya fueron migrados a Java durante el Punto 1; este plan completa la migración del reproductor `Timeline` / `FastTV`, desacopla el catálogo RD de `Data.smali` a JSON generado y establece CI automatizado junto a `release-oficial.yml`).*

---

## Objetivos y criterios de éxito

1. **Eliminar la edición manual de Smali en el reproductor** migrando `Timeline.smali` y `FastTV*.smali` a Java 8 limpio en `src/`.
2. **Desacoplar el catálogo de 170 canales de República Dominicana** desde `channels/rd/Data.smali` (~3,100 líneas) hacia un archivo de datos legible `channels/rd/channels.json` + generador automatizado y validador de esquema/streams.
3. **Aumentar la cobertura de pruebas unitarias** cubriendo `Timeline`, `FastTV`, `channels.json` y el generador de `Data`.
4. **Automatizar la integración continua (CI)** en GitHub Actions para `push` y `pull_request` (complementando `.github/workflows/release-oficial.yml`) y asegurar soporte completo de `KEY_ALIAS` / `KEY_PASSWORD_FILE` en `build.sh`.
5. **Mantener el repositorio limpio** (actualizando `.gitignore` y `README.md`) con **0 regresiones** en `tests/check.py`, `tests/navigation.py`, `tests/unit_perf.py` y el APK de pruebas.

---

## Estrategia técnica

* **Cero duplicación multi-DEX**: cada módulo Smali migrado a Java (`Timeline`, `FastTV`, `rd.Data`) se eliminará de `player/` o `channels/` y se purgará explícitamente de `build/base/smali_classes2/` o `build/base/smali_classes3/` en `build.sh` antes de `apktool b`, empaquetando su `.class` en `classes5.dex` mediante `d8 --min-api 26`.
* **Datos RD declarativos y reproducibles**: `channels/rd/channels.json` será la única fuente de verdad de los 170 canales RD; un script Python (`scripts/gen_rd_data.py`) validará los datos y generará `build/gen/rd/Data.java` durante `build.sh`, compilándose directamente junto a `src/*.java`.
* **CI rápido + CI completo**: el workflow `.github/workflows/ci.yml` validará pruebas unitarias, generación de `Data.java`, compilación completa de `build.sh` (canales `pruebas` y `oficial` sin firma) y `zipalign -c` en cada cambio.

---

## Fases de implementación

### Fase 1: Migración de `Timeline` y `FastTV` de Smali a Java (`src/Timeline.java`, `src/FastTV.java`)
**Esfuerzo estimado:** medio · **Riesgo:** medio (interacción directa con `MainActivity$NativeSlot` y `FilmStrip`)

**Tareas:**
1. **Migrar `player/com/xupertv/plus/tv/Timeline.smali` → `src/Timeline.java`**:
   * Replicar fielmente `step(long)`, `move(int, int, long, int)`, `adjust(int, int, int, int)` y `time(int)`.
   * Mantener compatibilidad total con `FastTV`.
2. **Migrar `player/com/xupertv/plus/tv/FastTV*.smali` → `src/FastTV.java`**:
   * Preservar todas las firmas públicas invocadas desde el APK base (`starting(MainActivity, NativeSlot)`, `closing(NativeSlot)`, `control(NativeTvController, String, Object)`) y campos públicos usados por `FilmStrip` (`host`, `slot`, `duration`, `target`).
   * Conservar el soporte de teclas multimedia (`PLAY_PAUSE`, `PLAY`, `PAUSE`, `FF`, `RW`), volumen/Home sin interceptar, el diálogo de reanudación, el selector **Ir al minuto** (`HH:MM:SS`) y el panel `FastTV$Panel` sin asignaciones innecesarias en `onDraw`.
   * Completar en `src/Api.java` las declaraciones de `MainActivity` / `MainActivity$NativeSlot` / `NativeTvController` necesarias (excluidas de `d8`).
3. **Actualizar `build.sh` y `tests/check.py`**:
   * Eliminar `player/com/xupertv/plus/tv/Timeline.smali` y `player/com/xupertv/plus/tv/FastTV*.smali`.
   * Añadir en `build.sh` la limpieza `rm -f build/base/smali_classes2/com/xupertv/plus/tv/Timeline.smali build/base/smali_classes2/com/xupertv/plus/tv/FastTV*.smali` e incluir `Timeline*.class` y `FastTV*.class` en `d8`.
   * Actualizar `tests/check.py` para verificar las nuevas referencias hacia `MainActivity` / `NativeSlot` / `NativeTvController`.
4. **Verificación**:
   * Pruebas unitarias completas para `Timeline` (`step`, `move`, `adjust` con wrap-around de horas/minutos/segundos, `time`) y verificación con `ecj -8`, `d8` y `tests/check.py`.

---

### Fase 2: Desacoplar el catálogo RD de `Data.smali` a `channels/rd/channels.json` + generador
**Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
1. **Extraer los 170 canales de `channels/rd/Data.smali` a `channels/rd/channels.json`**:
   * Estructura clara por canal: `id` (prefijo `87871`), `name`, `url` (`.m3u8`), `tvg_id`, `logo`.
   * Verificar equivalencia 1 a 1 (exactamente los mismos 170 registros, sin pérdidas ni cambios accidentales de URL o ID).
2. **Crear generador y validador `scripts/gen_rd_data.py`**:
   * Valida formato JSON, ausencia de `id` o `tvg_id` duplicados, prefijo `87871`, URLs válidas y campos no vacíos.
   * Genera `build/gen/rd/Data.java` (`public class Data { public static String[][] list() { ... } }`) con partición segura si hiciera falta para no superar límites de bytecode.
3. **Crear auditor opcional de streams `scripts/check_rd_streams.py`**:
   * Modo offline (por defecto, rápido y determinista): valida esquema, sintaxis de URLs y coherencia con `Feeds.java`.
   * Modo online (`--online`, uso manual): comprueba disponibilidad HTTP HEAD/GET con timeouts cortos y genera reporte de canales caídos sin bloquear el build.
4. **Integrar en `build.sh` y retirar `channels/rd/Data.smali` y `src/RdApi.java`**:
   * Ejecutar `python3 scripts/gen_rd_data.py` antes de `ecj`, compilar `build/gen/rd/Data.java` junto a `src/*.java`, eliminar `build/base/smali_classes3/rd/Data.smali` en `build.sh` e incluir `build/out/rd/Data.class` en `classes5.dex`.
   * Actualizar `tests/check.py` y `tests/unit_perf.py` para validar el JSON y la clase generada.

---

### Fase 3: Ampliación de pruebas automatizadas (`tests/`)
**Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
1. **Consolidar y ampliar la cobertura en `tests/unit_perf.py` (o módulos en `tests/`)**:
   * Pruebas exhaustivas de `Timeline` (`step` en todos los umbrales de pulsación, `move` con límites `0..duration-1`, `adjust` en columnas H/M/S y límites de duración, `time` en `0` y `> 1 h 55 min`).
   * Pruebas de `FastTV` (validación de teclas, transición de modos reanudar/timeline/editar minuto).
   * Pruebas del generador `scripts/gen_rd_data.py` y validación de integridad de `channels/rd/channels.json` (170 canales, unicidad, compilación del `Data.java` generado junto a `Feeds.java`).
2. **Hacer `tests/navigation.py` más portable**:
   * Permitir usar `javac --release 8` cuando `ECJ` no esté definido en el entorno, manteniendo `ECJ` como prioridad cuando sí esté configurado (como en `build.sh`).

---

### Fase 4: Integración continua (CI) en GitHub Actions y endurecimiento de `build.sh`
**Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
1. **Alinear `build.sh` con `.github/workflows/release-oficial.yml`**:
   * Soportar opcionalmente `KEY_ALIAS` (`--ks-key-alias`) y `KEY_PASSWORD_FILE` (`--key-pass "file:..."`) en la invocación de `apksigner sign` de `build.sh` para garantizar compatibilidad total con el workflow de release oficial.
2. **Crear `.github/workflows/ci.yml`**:
   * Disparadores: `push` (en `main` y ramas de trabajo) y `pull_request` hacia `main`.
   * Pasos:
     1. Java 21 (Temurin) + Android SDK 36 (`platforms;android-36`, `build-tools;36.0.0`) + Apktool 2.11.1 + ECJ 3.39.0 (con caché de herramientas/base).
     2. Validación de `channels/rd/channels.json` (`scripts/check_rd_streams.py` offline).
     3. Ejecución completa de `BUILD_FLAVOR=pruebas bash build.sh` (ejecuta `check.py`, `navigation.py`, `unit_perf.py`, `package.py` y `zipalign`).
     4. Verificación de `zipalign -c -p 4 build/aligned.apk` y `aapt2 dump badging build/aligned.apk` confirmando `com.xupertv.ffpr.tv`.
     5. Subida opcional de `build/aligned.apk` como artefacto de CI con retención corta para diagnóstico.
3. **Limpieza de `.gitignore` y documentación**:
   * Añadir `__pycache__/` y `*.pyc` a `.gitignore`.
   * Actualizar `README.md` reflejando la arquitectura actual (`src/*.java`, `channels/rd/channels.json`, `scripts/`, `tests/` y `docs/`).

---

### Fase 5: Verificación integral y compilación de APK de pruebas `2.2p3`
**Esfuerzo estimado:** bajo · **Riesgo:** bajo

**Tareas:**
1. **Compilación y verificación completa**:
   * Ejecutar `BUILD_FLAVOR=pruebas VERSION_NAME=2.2p3 VERSION_CODE=22 bash build.sh` con `keystore-pruebas.jks`.
   * Confirmar `tests/check.py`, `tests/navigation.py`, `tests/unit_perf.py`, `scripts/check_rd_streams.py`, `apksigner verify --verbose`, `zipalign -c -p 4` y `aapt2 dump badging`.
2. **Checklist de regresión en Fire TV físico**:
   * Actualizar *in-place* con `adb install -r build/Xuper-FF-2.2p3-FireTV-pruebas.apk`.
   * Comprobar que los **170 canales RD** cargan y reproducen igual que antes.
   * Comprobar que el reproductor **FastTV** (reanudación, avance progresivo, Ir al minuto, miniaturas `FilmStrip` y teclas multimedia) funciona sin errores en `adb logcat`.

---

## Orden recomendado de ejecución

| Orden | Fase | Estado | Impacto en mantenibilidad | Dependencias |
| :---: | --- | --- | --- | --- |
| 1 | **Fase 1** (`Timeline` y `FastTV` a Java) | Pendiente | Elimina ~2,600 líneas de Smali en `player/` | Ninguna |
| 2 | **Fase 2** (`channels.json` + generador RD) | Pendiente | Elimina ~3,100 líneas de `Data.smali` y facilita actualizar canales | Ninguna |
| 3 | **Fase 3** (Ampliación de pruebas en `tests/`) | Pendiente | Protege `Timeline`, `FastTV` y catálogo RD contra regresiones | Fases 1 y 2 |
| 4 | **Fase 4** (CI en GitHub Actions + `build.sh` + `.gitignore`) | Pendiente | Validación automática en cada push/PR y alineación con release oficial | Fases 1–3 |
| 5 | **Fase 5** (APK de pruebas `2.2p3` y verificación) | Pendiente | Confirma paridad binaria y funcional tras la refactorización | Fases 1–4 |

---

## Riesgos y mitigaciones

* **Colisión de clases en `classes2.dex` / `classes3.dex` vs `classes5.dex`**: `build.sh` debe borrar explícitamente `Timeline.smali`, `FastTV*.smali` de `smali_classes2` y `Data.smali` de `smali_classes3` antes de `apktool b`, verificando luego con `dexdump` que no haya duplicados.
* **Diferencias sutiles al portar `FastTV` desde Smali**: reconstruir `FastTV` y `FastTV$Panel` método por método a partir del Smali actual preservando exactamente colores, coordenadas, temporizadores (`0xaf` ms, `0x1770` ms) y firmas públicas.
* **Tamaño de método `<clinit>` / `list()` al generar `Data.java` con 170 canales**: un arreglo de 170×5 strings cabe con holgura en un método Java (< 15 KB de bytecode frente al límite de 64 KB), y el generador incluirá verificación de compilación real con `ecj` + `d8`.
* **Compatibilidad de `release-oficial.yml`**: no romper ninguna variable ni ruta esperada por el workflow oficial existente (`build/Xuper-FF-${VERSION_NAME}-FireTV-oficial.apk`, `BUILD_FLAVOR`, `VERSION_NAME`, `VERSION_CODE`, `KEYSTORE`, `PASSWORD_FILE`, `KEY_ALIAS`, `KEY_PASSWORD_FILE`).
