# Reglas de compilación — XUPER FF (Oficial y Pruebas)

Este documento establece las normas obligatorias para compilar, versionar, firmar y empaquetar **XUPER FF** en dos canales independientes (**Oficial** y **Pruebas**), garantizando:

1. **Instalación en paralelo**: poder tener instalada la app **Oficial** y la app de **Pruebas** al mismo tiempo en el mismo Fire TV sin desinstalar ninguna.
2. **Actualizaciones sin desinstalar (*in-place*)**: poder actualizar cada canal sobre su versión anterior conservando perfiles, preferencias, favoritos, historial, caché y grabaciones.

---

## 1. Canales de compilación y coexistencia

Para que Android / Fire OS permita instalar ambos APK en paralelo, cada canal debe tener un **`packageName` único y fijo**, además de su propia firma persistente:

| Propiedad | Canal **Oficial** | Canal **Pruebas** |
| --- | --- | --- |
| **`packageName` (`applicationId`)** | `com.xupertv.ff22.tv` *(fijo)* | `com.xupertv.ffpr.tv` *(fijo)* |
| **Longitud de `packageName`** | 19 caracteres exactos | 19 caracteres exactos |
| **Keystore de firma** | `keystore-oficial.jks` *(custodiado)* | `keystore-pruebas.jks` *(dedicado a QA/dev)* |
| **Nombre del APK** | `Xuper-FF-<ver>-FireTV-oficial.apk` | `Xuper-FF-<ver>-FireTV-pruebas.apk` |
| **Rama de origen** | `main` (o tag de release) | Ramas de trabajo (`rendimiento`, `feat/*`, `fix/*`) |
| **Actualiza sobre** | Versiones previas de `com.xupertv.ff22.tv` | Versiones previas de `com.xupertv.ffpr.tv` |

### Restricción técnica del parcheo binario (`package.py`)

Mientras `package.py` conserve los recursos compilados de `build/base.apk` y modifique `AndroidManifest.xml` por reemplazo directo en UTF-16LE:

* El `packageName` **debe medir exactamente 19 caracteres** (misma longitud que `com.xupertv.ffrd.tv` en la base 2.1) y coincidir en las 3 apariciones del manifiesto.
* El `versionName` **debe medir exactamente 5 caracteres** (misma longitud que `2.1.0`, por ejemplo: `2.2.0`, `2.2.1`, `2.2.2`, `2.3.0`, o `2.2p1` en pruebas).
* El `versionCode` se reemplaza en formato binario little-endian (`08000010` + entero de 32 bits en little-endian). Ejemplos:
  * `20` → `0800001014000000`
  * `21` → `0800001015000000`
  * `22` → `0800001016000000`
  * `23` → `0800001017000000`

> Si en el futuro se abandona el parcheo binario y se recompilan recursos completos con Apktool, esta restricción de longitud dejará de aplicar, pero **nunca** deberá cambiarse el `packageName` ya publicado de un canal si se desean conservar actualizaciones sin desinstalar.

---

## 2. Reglas obligatorias para actualizar sin desinstalar

Android / Fire OS permite actualizar una aplicación existente (`adb install -r` o desde el instalador del TV) **únicamente si se cumplen las 3 condiciones siguientes de forma simultánea**:

1. **Mismo `packageName` dentro del canal**:
   * Todas las versiones oficiales deben usar siempre `com.xupertv.ff22.tv`.
   * Todas las versiones de pruebas deben usar siempre `com.xupertv.ffpr.tv`.
   * **Nunca** cambiar el `packageName` entre versiones de un mismo canal (salvo ruptura deliberada que requiera instalación paralela).
2. **Misma firma digital dentro del canal**:
   * Todas las compilaciones oficiales deben firmarse con **el mismo `KEYSTORE` y el mismo alias** (`keystore-oficial.jks`).
   * Todas las compilaciones de pruebas deben firmarse con **el mismo `KEYSTORE` de pruebas** (`keystore-pruebas.jks`), nunca con firmas temporales o generadas de nuevo en cada build.
   * **Nunca** firmar una compilación de pruebas con el keystore oficial ni viceversa.
3. **`versionCode` estrictamente creciente (`nuevo > anterior`)**:
   * Cada nueva compilación instalable de un canal debe incrementar el `versionCode` en al menos `+1` respecto a la versión anterior instalada en ese canal.
   * Nunca repetir ni reducir un `versionCode` ya distribuido (evita `INSTALL_FAILED_VERSION_DOWNGRADE`).
   * Mantener un registro simple de la última compilación publicada por canal (ver Sección 6).

---

## 3. Custodia y seguridad de los keystores

1. **Siempre fuera del repositorio**: almacenar los archivos `.jks` / `.keystore` y `PASSWORD_FILE` en un directorio privado fuera del repo (por ejemplo `$HOME/.keys/xuper-ff/`), con permisos restrictivos (`chmod 600`).
2. **Respaldo obligatorio del keystore oficial**: guardar una copia de seguridad cifrada de `keystore-oficial.jks` y sus contraseñas. Si se pierde el keystore oficial, será imposible publicar actualizaciones sobre `com.xupertv.ff22.tv` sin obligar a los usuarios a desinstalar.
3. **Separación de riesgos**: usar `keystore-pruebas.jks` para desarrollo diario y pruebas internas; reservar `keystore-oficial.jks` exclusivamente para builds aprobadas desde `main`.

---

## 4. Requisitos del entorno y flujo obligatorio de compilación

### Herramientas requeridas (Linux / WSL)
* Java 21 (JDK con `javac`/`java`), Python 3, `curl`, `sha256sum`.
* Apktool `2.11.1`, ECJ `3.39.0`, Android SDK `36` (`android.jar`) y Build Tools `36.0.0` (`d8`, `dexdump`, `zipalign`, `apksigner`, `aapt2`).

### Variables de entorno obligatorias
```bash
export PATH="$ANDROID_HOME/build-tools/36.0.0:$PATH"
export ANDROID_JAR="$ANDROID_HOME/platforms/android-36/android.jar"
export APKTOOL="$HOME/tools/apktool.jar"
export ECJ="$HOME/tools/ecj.jar"

# Para canal Oficial:
export BUILD_FLAVOR="oficial"
export VERSION_NAME="2.2.1"
export VERSION_CODE="21"
export KEYSTORE="$HOME/.keys/xuper-ff/keystore-oficial.jks"
export PASSWORD_FILE="$HOME/.keys/xuper-ff/oficial-store.pass"
export KEY_ALIAS="alias-oficial"
export KEY_PASSWORD_FILE="$HOME/.keys/xuper-ff/oficial-key.pass"
bash build.sh

# Para canal Pruebas:
export BUILD_FLAVOR="pruebas"
export VERSION_NAME="2.2p1"
export VERSION_CODE="20"
export KEYSTORE="$HOME/.keys/xuper-ff/keystore-pruebas.jks"
export PASSWORD_FILE="$HOME/.keys/xuper-ff/pruebas-store.pass"
export KEY_ALIAS="alias-pruebas"
export KEY_PASSWORD_FILE="$HOME/.keys/xuper-ff/pruebas-key.pass"
bash build.sh
```

`PASSWORD_FILE` contiene la contraseña del almacén; `KEY_PASSWORD_FILE` contiene la de la clave privada y `KEY_ALIAS` selecciona la clave. Si almacén y clave usan la misma contraseña, ambos archivos pueden tener el mismo contenido. No agregues ninguno de estos archivos al repositorio.

## 5. Releases oficiales mediante GitHub Actions

El workflow manual `.github/workflows/release-oficial.yml` compila, prueba, firma y publica una release estable desde `main`. Solo permite ejecutarlo a `Siricksahv` y `Masterpet22`. No requiere aprobación de otra persona; cada operador confirma en el formulario que la revisión ya se validó en un Fire TV físico.

Configura el entorno de GitHub `official-release` para permitir despliegues únicamente desde la rama `main`, sin revisores obligatorios. Añade estos secretos **al entorno**, no al repositorio:

| Secreto | Valor |
| --- | --- |
| `OFFICIAL_KEYSTORE_BASE64` | Contenido Base64 del keystore oficial |
| `OFFICIAL_STORE_PASSWORD` | Contraseña del almacén |
| `OFFICIAL_KEY_ALIAS` | Alias exacto de la clave oficial |
| `OFFICIAL_KEY_PASSWORD` | Contraseña de la clave privada |

El keystore debe ser el mismo que firmó `v2.2.0`; el workflow compara el certificado de esa release con el APK nuevo y se detiene si no coinciden. No generes una clave sustituta para `com.xupertv.ff22.tv`, porque los usuarios no podrían actualizar la app instalada. Conserva además una copia de respaldo cifrada.

En **Actions → Release oficial (Fire TV) → Run workflow**, selecciona `main`, indica `version_name` y `version_code` crecientes (el primer valor sugerido es `2.2.1` / `21`) y confirma la validación física. El workflow rechaza versiones repetidas o con código menor o igual al último publicado por este flujo, ejecuta las pruebas del build, verifica firma, certificado, alineación y metadatos, y publica el APK en Releases. Solo las cuentas autorizadas que además tengan permiso de escritura en el repositorio pueden iniciar el workflow.

### Orden estricto del proceso de compilación
1. **Verificar integridad de la base**: validar el SHA-256 de `build/base.apk` antes de desensamblar.
2. **Limpiar y ensamblar Smali sin duplicados**:
   * Limpiar `build/base/smali_classes4` y eliminar cualquier `.smali` del APK base que haya sido migrado a Java en `src/` (por ejemplo `build/base/smali_classes3/rd/Feeds*.smali`).
   * Ensamblar `build/assembled.apk` con `apktool b`.
3. **Compilar Java 8 y generar `classes5.dex`**:
   * Compilar `src/*.java` con `ecj -8`.
   * Ejecutar `d8 --min-api 26` empaquetando solo las clases reales (`Panels`, `Guide`, `FilmStrip`, `Feeds`) y excluyendo los *stubs* (`Api`, `RdApi`, `FFmpeg*`).
4. **Ejecutar todas las pruebas automatizadas antes de empaquetar**:
   * `python3 tests/check.py`
   * `python3 tests/navigation.py`
   * `python3 tests/unit_perf.py`
   * Si alguna prueba falla, **detener la compilación** y no emitir APK.
5. **Empaquetar el manifiesto del canal correspondiente (`package.py`)**:
   * Aplicar el `packageName` del canal (`com.xupertv.ff22.tv` para Oficial o `com.xupertv.ffpr.tv` para Pruebas), el `versionName` (5 caracteres) y el `versionCode` incrementado.
   * Eliminar firmas viejas de `META-INF/` (`*.SF`, `*.RSA`, `*.DSA`, `*.EC`, `*.MF`) de la base.
6. **Alinear antes de firmar**:
   * Ejecutar `zipalign -p -f 4 build/unsigned.apk build/aligned.apk` **siempre antes** de `apksigner` (modificar el archivo después de firmar invalida el esquema v2/v3).
7. **Firmar y verificar el APK final**:
   * Firmar con `apksigner sign --v4-signing-enabled false` usando el keystore del canal correspondiente.
   * Verificar obligatoriamente:
     ```bash
     apksigner verify --verbose <apk-final>
     zipalign -c -p 4 <apk-final>
     aapt2 dump badging <apk-final> | grep -E "package:|application-label"
     sha256sum <apk-final>
     ```
   * Confirmar en la salida de `aapt2 dump badging` que `name='...'`, `versionCode='...'` y `versionName='...'` coinciden exactamente con el canal deseado antes de distribuir o instalar.

---

## 6. Instalación en paralelo y actualización en Fire TV (ADB)

### Instalar ambos canales en paralelo por primera vez
```bash
adb install Xuper-FF-2.2.0-FireTV-oficial.apk
adb install Xuper-FF-2.2.0-FireTV-pruebas.apk
```
Ambas aplicaciones quedarán instaladas simultáneamente con almacenamiento y caché aislados (`/data/user/0/com.xupertv.ff22.tv/` y `/data/user/0/com.xupertv.ffpr.tv/`).

### Actualizar un canal sin desinstalar (conservando datos)
```bash
# Actualizar Oficial (mismo packageName + misma firma oficial + versionCode mayor)
adb install -r Xuper-FF-2.2.1-FireTV-oficial.apk

# Actualizar Pruebas (mismo packageName + misma firma de pruebas + versionCode mayor)
adb install -r Xuper-FF-2.2.1-FireTV-pruebas.apk
```

### Errores comunes y causa
* `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: el APK fue firmado con un keystore diferente al de la versión ya instalada. Verificar que se usó el `KEYSTORE` correcto del canal.
* `INSTALL_FAILED_VERSION_DOWNGRADE`: el `versionCode` del APK nuevo es menor que el instalado. Incrementar el `versionCode` y recompilar.
* `INSTALL_PARSE_FAILED_NO_CERTIFICATES`: se intentó instalar `build/unsigned.apk` o `build/aligned.apk` sin pasar por `apksigner`.

---

## 7. Control de versiones por canal

Mantener actualizadas estas reglas al preparar una nueva compilación:

* **Oficial (`com.xupertv.ff22.tv`)**:
  * Versión actual base: `2.2.0` (`versionCode` `20`).
  * Próxima release oficial: `2.2.1` (`versionCode` `21`), solo tras pasar pruebas automatizadas y validación en Fire TV mediante el canal de Pruebas.
* **Pruebas (`com.xupertv.ffpr.tv`)**:
  * Primera build de pruebas: `2.2p1` (`versionCode` `20` o `100` en adelante si se desea numeración separada) y aumentar `+1` en cada compilación nueva (`21`, `22`, `23`... o `101`, `102`...).
  * No promover una compilación a **Oficial** sin haber validado previamente la misma revisión en el canal **Pruebas** sobre un Fire TV físico.
