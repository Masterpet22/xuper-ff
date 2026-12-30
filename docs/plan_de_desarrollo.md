# Plan de desarrollo — Recomendación 4: Actualización del canal oficial en Fire TV (`com.xupertv.ff22.tv`)

**Objetivo:** ejecutar la Recomendación 4 de [`mejoras_propuestas.md`](mejoras_propuestas.md) para promover todas las mejoras validadas en `pruebas` (rendimiento, mando y zapping, auditoría RD + EPG, sincronización de catálogo en sitio y gestión inteligente de memoria) al canal **`oficial`** (`com.xupertv.ff22.tv`, `2.2.1`, `versionCode 21`), coexistiendo en paralelo con `com.xupertv.ffpr.tv` y quedando listo para futuras actualizaciones sin desinstalar, respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de compilación oficial:** `main` (tras integrar `memoria_inteligente`).
**Canal objetivo:** `oficial` (`com.xupertv.ff22.tv`, `VERSION_NAME=2.2.1`, `VERSION_CODE=21`).

---

## Fase 1 — Integración en `main` y validación final con mando físico (`pruebas` `2.2p7`)

- [ ] **1.1. Cerrar `memoria_inteligente` e integrar en `main`**
  - Hacer commit y push de todos los cambios de la Recomendación 3 en `memoria_inteligente`.
  - Fusionar `memoria_inteligente` en `main` (regla obligatoria: las compilaciones oficiales salen exclusivamente desde `main`) y verificar `git status` limpio y `origin/main` sincronizado.
  - Ejecutar la batería completa offline sobre `main`: `scripts/check_rd_streams.py`, `tests/unit_perf.py`, `tests/navigation.py` y `tests/check.py`.
- [ ] **1.2. Validación rápida con mando físico en Fire TV (`com.xupertv.ffpr.tv` v`2.2p7`)**
  - Confirmar con el usuario en el Fire TV las 3 funciones no emulables por ADB:
    1. Dictado por voz en Búsqueda.
    2. Multivista (dos canales simultáneos + selección de audio con `Menú`).
    3. Exportar / Importar respaldo de datos en Ajustes.

---

## Fase 2 — Preparación y custodia del keystore oficial persistente (`keystore-oficial.jks`)

- [ ] **2.1. Crear o verificar el keystore oficial fuera del repositorio**
  - Estado verificado en `C:\Users\Erick\.keys\xuper-ff\`: actualmente solo existe `keystore-pruebas.jks` y en el Fire TV (`10.0.0.56:5555`) todavía no está instalado `com.xupertv.ff22.tv`.
  - Si no existe un `keystore-oficial.jks` previo, generar `C:\Users\Erick\.keys\xuper-ff\keystore-oficial.jks` (RSA 2048 bits, validez 10,000 días, alias `oficial`) y `C:\Users\Erick\.keys\xuper-ff\oficial.pass` fuera del repositorio con permisos restringidos.
  - Confirmar que el certificado oficial sea distinto al de `keystore-pruebas.jks` y mostrar al usuario su huella SHA-256 para respaldo seguro (necesario para que todas las futuras versiones oficiales actualicen en sitio con `adb install -r`).

---

## Fase 3 — Compilación, firma y verificación del APK oficial (`2.2.1`, `versionCode 21`)

- [ ] **3.1. Compilar y firmar `Xuper-FF-2.2.1-FireTV-oficial.apk` desde `main`**
  - Ejecutar `build.sh` con `BUILD_FLAVOR=oficial`, `VERSION_NAME=2.2.1`, `VERSION_CODE=21`, `KEYSTORE=C:/Users/Erick/.keys/xuper-ff/keystore-oficial.jks` y `PASSWORD_FILE=C:/Users/Erick/.keys/xuper-ff/oficial.pass`.
- [ ] **3.2. Verificación exhaustiva del artefacto final**
  - Confirmar `apksigner verify --verbose` (v2/v3, 1 firmante oficial, huella distinta a `pruebas`).
  - Confirmar `zipalign -c 4`, `aapt2 dump badging` (`package: name='com.xupertv.ff22.tv' versionCode='21' versionName='2.2.1'`), `assets/rd.json` (`169` canales con *CDN HD*, *Color Vision* y *Telemicro HD*) y SHA-256 del APK.

---

## Fase 4 — Instalación en paralelo en Fire TV (`10.0.0.56:5555`), smoke test y cierre documental

- [ ] **4.1. Instalar `com.xupertv.ff22.tv` en paralelo con `com.xupertv.ffpr.tv`**
  - Instalar `build/Xuper-FF-2.2.1-FireTV-oficial.apk` vía `adb install -r` sin tocar ni desinstalar `com.xupertv.ffpr.tv`.
  - Confirmar con `adb shell pm list packages | grep xuper` que ambos paquetes (`com.xupertv.ff22.tv` y `com.xupertv.ffpr.tv`) coexisten instalados simultáneamente.
- [ ] **4.2. Smoke test en Fire TV sobre el canal oficial (`com.xupertv.ff22.tv`)**
  - Iniciar `com.xupertv.ff22.tv`, verificar arranque sin crashes y confirmar `versionCode=21` / `versionName=2.2.1`.
  - Verificar ausencia de errores fatales, `OutOfMemoryError` o fallos de `MediaCodec`/`Surface` en Logcat, limpiar temporales (`/data/local/tmp/scr.png`) y detener con `am force-stop com.xupertv.ff22.tv`.
- [ ] **4.3. Cierre documental**
  - Actualizar el registro de versiones en `docs/reglas_de_compilación.md` (`oficial`: `2.2.1` / `versionCode 21`) y marcar la Recomendación 4 como completada en `docs/mejoras_propuestas.md`.