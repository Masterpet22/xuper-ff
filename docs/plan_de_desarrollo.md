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

### Fase 1: Migración de `Timeline` y `FastTV` de Smali a Java (`src/Timeline.java`, `src/FastTV.java`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** medio (interacción directa con `MainActivity$NativeSlot` y `FilmStrip`)

**Tareas:**
- [x] **Migrar `player/com/xupertv/plus/tv/Timeline.smali` → `src/Timeline.java`**:
   * Replicados `step(long)`, `move(int, int, long, int)`, `adjust(int, int, int, int)` y `time(int)` en Java 8 con total paridad.
- [x] **Migrar `player/com/xupertv/plus/tv/FastTV*.smali` → `src/FastTV.java`**:
   * Preservadas las firmas públicas (`starting`, `closing`, `control`), campos públicos (`host`, `slot`, `duration`, `target`), teclas multimedia (`PLAY_PAUSE`, `PLAY`, `PAUSE`, `FF`, `RW`), passthrough de volumen/Home, diálogo de reanudación y selector **Ir al minuto**.
   * Eliminadas las asignaciones repetitivas de `LinearGradient` y `String[]` en `FastTV$Panel.onDraw()`.
   * Completadas en `src/Api.java` las declaraciones de `MainActivity`, `MainActivity$NativeSlot` y `NativeTvController.setChrome(boolean)` (retirando el stub de `FastTV`).
- [x] **Actualizar `build.sh` y `tests/check.py`**:
   * Eliminado el directorio `player/` con los `.smali` antiguos y añadida en `build.sh` la limpieza explícita de `Timeline.smali` y `FastTV*.smali` en `smali_classes2`, empaquetando `Timeline*.class` y `FastTV*.class` en `classes5.dex`.
   * Ampliado `tests/check.py` para verificar referencias hacia `MainActivity` y `MainActivity$NativeSlot`.
- [x] **Verificación**:
   * Añadidas pruebas de `Timeline`, firmas públicas de `FastTV` y verificación de cero asignaciones de `LinearGradient` en `FastTV$Panel.onDraw()` dentro de `tests/unit_perf.py`; validado con ECJ + `d8` contra Android SDK 36 (`tests/check.py`: **116 referencias DEX verificadas**, `tests/navigation.py` y `tests/unit_perf.py` en `OK`).

---

### Fase 2: Desacoplar el catálogo RD de `Data.smali` a `channels/rd/channels.json` + generador ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** medio · **Riesgo:** bajo-medio

**Tareas:**
- [x] **Extraer los canales de `channels/rd/Data.smali` a `channels/rd/channels.json`**:
   * Extraídos exactamente los **169 canales** dominicanos mediante simulación exacta del bytecode de `Data.list()` (169 IDs únicos con prefijo `87871`, 169 `tvg_id` únicos, 100 % HTTPS `.m3u8`).
- [x] **Crear generador y validador `scripts/gen_rd_data.py`**:
   * Valida formato JSON, campos requeridos (`id`, `name`, `url`, `tvg_id`, `logo`), unicidad de `id` y `tvg_id`, prefijo `87871` y validez de URLs antes de generar `build/gen/rd/Data.java`.
- [x] **Crear auditor de streams `scripts/check_rd_streams.py`**:
   * Modo offline (por defecto) valida esquema y sintaxis de `channels/rd/channels.json`; modo online (`--online`) audita disponibilidad HTTP en paralelo bajo demanda sin bloquear el build.
- [x] **Integrar en `build.sh` y retirar `channels/rd/Data.smali` y `src/RdApi.java`**:
   * Actualizado `build.sh` para purgar `rd/Data.smali` y `rd/Feeds*.smali` de `smali_classes3`, ejecutar `scripts/gen_rd_data.py`, compilar `build/gen/rd/Data.java` con ECJ y empaquetar `build/out/rd/Data.class` en `classes5.dex`.
   * Actualizados `tests/check.py` (verifica `Lrd/Data;` y `Lrd/Feeds;` en `classes5.dex`, **115 referencias verificadas**) y `tests/unit_perf.py` (genera y compila `Data.java` real desde `channels.json`).

---

### Fase 3: Ampliación de pruebas automatizadas (`tests/`) ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
- [x] **Consolidar y ampliar la cobertura en `tests/unit_perf.py`**:
   * Pruebas exhaustivas de `Timeline` (`step` en todos los umbrales, `move` con límites `0..duration-1`, `adjust` en H/M/S con *wrap-around* hacia adelante y atrás, `time` en valores negativos, `0` y `> 1 h 55 min`).
   * Pruebas de comportamiento de `FastTV` y `FastTV$Panel`: `control("seek", ...)`, `starting()` (con `saved > 5` y deduplicación en `seen`), `closing()`, `dispatchKeyEvent` en timeline, **Ir al minuto**, teclas multimedia (`FF`, `RW`, `MEDIA_PAUSE`, `MEDIA_PLAY_PAUSE`), *passthrough* de volumen y renderizado de `Panel.onDraw()`.
   * Pruebas negativas y positivas de `scripts/gen_rd_data.py` y `channels/rd/channels.json` (169 canales válidos, rechazo de lista vacía, prefijo inválido, HTTP sin HTTPS, URL no `.m3u8` e `id`/`tvg_id` duplicados).
- [x] **Hacer `tests/navigation.py` portable**:
   * Usa `ECJ` cuando está definido en el entorno (como en `build.sh`) y recurre automáticamente a `javac --release 8` cuando se ejecuta de forma independiente.
   * Verificado localmente sin `ECJ`: `tests/navigation.py`, `scripts/check_rd_streams.py` y `tests/unit_perf.py` en `OK`.

---

### Fase 4: Integración continua (CI) en GitHub Actions y endurecimiento de `build.sh` ✅ Completada
**Estado:** Completada · **Esfuerzo estimado:** bajo-medio · **Riesgo:** bajo

**Tareas:**
- [x] **Alinear `build.sh` con `.github/workflows/release-oficial.yml`**:
   * Confirmado el soporte de `KEY_ALIAS` (`--ks-key-alias`) y `KEY_PASSWORD_FILE` (`--key-pass`) en `build.sh`, y añadido `python3 scripts/check_rd_streams.py` en la fase previa a la generación de `Data.java`.
- [x] **Crear `.github/workflows/ci.yml`**:
   * Disparadores automáticos en `push` y `pull_request` hacia `main` con permisos mínimos (`contents: read`) y `concurrency` con cancelación en vuelo.
   * Ejecuta pruebas independientes (`scripts/check_rd_streams.py`, `tests/navigation.py`, `tests/unit_perf.py`), configura Java 21 + Android SDK 36 + Apktool 2.11.1 + ECJ 3.39.0, compila y verifica el canal `pruebas`, valida metadatos del canal `oficial` y comprueba con `dexdump` que no existan clases migradas duplicadas entre `classes.dex`..`classes4.dex` y `classes5.dex`.
- [x] **Limpieza de `.gitignore` y documentación**:
   * Añadidos `__pycache__/` y `*.pyc` a `.gitignore`.
   * Actualizado `README.md` con la arquitectura Java/JSON actual (`src/`, `channels/rd/channels.json`, `scripts/`, `tests/`, `docs/`) y el uso de `BUILD_FLAVOR`.

---

### Fase 5: Verificación integral y compilación de APK de pruebas `2.2p3` ✅ Completada (pruebas, multi-DEX y APK `2.2p3`)
**Estado:** Completada en código, pruebas automatizadas, verificación multi-DEX y APK `2.2p3` (validación manual en Fire TV físico pendiente de hardware) · **Esfuerzo estimado:** bajo · **Riesgo:** bajo

**Tareas:**
- [x] **Compilación y verificación completa**:
   * Compilado y firmado `build/Xuper-FF-2.2p3-FireTV-pruebas.apk` (`BUILD_FLAVOR=pruebas`, `com.xupertv.ffpr.tv`, `VERSION_NAME=2.2p3`, `VERSION_CODE=22`) con `keystore-pruebas.jks`.
   * Verificado con `scripts/check_rd_streams.py` (**169 canales RD válidos**), `tests/check.py` (**115 referencias DEX verificadas**), `tests/navigation.py` (`OK`), `tests/unit_perf.py` (`OK`), `apksigner verify --verbose` (v2/v3), `zipalign -c -p 4`, `aapt2 dump badging` (`versionCode='22'`, `versionName='2.2p3'`), SHA-256 (`ead5564ad6663e3488620c5a0c595c55f2057bb1b5d39a831e0623a674afc10f`) y comprobación multi-DEX con `dexdump` (**6/6 clases migradas en `classes5.dex`, 0 duplicadas en `classes.dex`..`classes4.dex`**).
- [ ] **Checklist de regresión en Fire TV físico**:
   * Actualizar *in-place* con `adb install -r build/Xuper-FF-2.2p3-FireTV-pruebas.apk`.
   * Comprobar que los **169 canales RD** cargan y reproducen igual que antes.
   * Comprobar que el reproductor **FastTV** (reanudación, avance progresivo, Ir al minuto, miniaturas `FilmStrip` y teclas multimedia) funciona sin errores en `adb logcat`.

---

## Orden recomendado de ejecución

| Orden | Fase | Estado | Impacto en mantenibilidad | Dependencias |
| :---: | --- | --- | --- | --- |
| 1 | **Fase 1** (`Timeline` y `FastTV` a Java) | ✅ Completada | Elimina ~2,600 líneas de Smali en `player/` | Ninguna |
| 2 | **Fase 2** (`channels.json` + generador RD) | ✅ Completada | Elimina ~3,100 líneas de `Data.smali` y facilita actualizar canales | Ninguna |
| 3 | **Fase 3** (Ampliación de pruebas en `tests/`) | ✅ Completada | Protege `Timeline`, `FastTV` y catálogo RD contra regresiones | Fases 1 y 2 |
| 4 | **Fase 4** (CI en GitHub Actions + `build.sh` + `.gitignore`) | ✅ Completada | Validación automática en cada push/PR y alineación con release oficial | Fases 1–3 |
| 5 | **Fase 5** (APK de pruebas `2.2p3` y verificación) | ✅ Completada (pruebas y APK) / ⏳ Fire TV físico | Confirma paridad binaria y funcional tras la refactorización | Fases 1–4 |

---

## Riesgos y mitigaciones

* **Colisión de clases en `classes2.dex` / `classes3.dex` vs `classes5.dex`**: `build.sh` debe borrar explícitamente `Timeline.smali`, `FastTV*.smali` de `smali_classes2` y `Data.smali` de `smali_classes3` antes de `apktool b`, verificando luego con `dexdump` que no haya duplicados.
* **Diferencias sutiles al portar `FastTV` desde Smali**: reconstruir `FastTV` y `FastTV$Panel` método por método a partir del Smali actual preservando exactamente colores, coordenadas, temporizadores (`0xaf` ms, `0x1770` ms) y firmas públicas.
* **Tamaño de método `<clinit>` / `list()` al generar `Data.java` con 170 canales**: un arreglo de 170×5 strings cabe con holgura en un método Java (< 15 KB de bytecode frente al límite de 64 KB), y el generador incluirá verificación de compilación real con `ecj` + `d8`.
* **Compatibilidad de `release-oficial.yml`**: no romper ninguna variable ni ruta esperada por el workflow oficial existente (`build/Xuper-FF-${VERSION_NAME}-FireTV-oficial.apk`, `BUILD_FLAVOR`, `VERSION_NAME`, `VERSION_CODE`, `KEYSTORE`, `PASSWORD_FILE`, `KEY_ALIAS`, `KEY_PASSWORD_FILE`).
