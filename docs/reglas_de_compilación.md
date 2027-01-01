# Reglas de compilación — XUPER FF (Oficial y Pruebas)

Este documento establece las normas obligatorias para compilar, versionar, firmar y empaquetar **XUPER FF** en dos canales independientes (**Oficial** y **Pruebas**), garantizando:

1. **Instalación en paralelo y diferenciación visual**: poder tener instalada la app **Oficial** y la app de **Pruebas** al mismo tiempo en el mismo Fire TV sin desinstalar ninguna y distinguirlas de un vistazo en el lanzador.
2. **Actualizaciones sin desinstalar (*in-place*)**: poder actualizar cada canal sobre su versión anterior conservando perfiles, preferencias, favoritos, historial, caché y grabaciones, sincronizando automáticamente el catálogo RD actualizado.

---

## 1. Canales de compilación, coexistencia e identidad visual

Para que Android / Fire OS permita instalar ambos APK en paralelo y diferenciarlos claramente en el TV, cada canal mantiene su propio **`packageName`**, su **firma persistente** y su **identidad visual**:

| Propiedad | Canal **Oficial** | Canal **Pruebas** |
| --- | --- | --- |
| **`packageName` (`applicationId`)** | `com.xupertv.ff22.tv` *(fijo)* | `com.xupertv.ffpr.tv` *(fijo)* |
| **Longitud de `packageName`** | 19 caracteres exactos | 19 caracteres exactos |
| **Nombre en el lanzador (`app_label`)** | `XUPER FF` *(8 caracteres)* | `Xuper PR` *(8 caracteres)* |
| **Ícono y banner TV** | Originales (**azul**) | Naranja/amarillo con distintivo **`PRUEBAS`** (`branding/pruebas/` + recoloreado de `res/XB.xml`) |
| **Keystore de firma** | `keystore-oficial.jks` *(custodiado)* | `keystore-pruebas.jks` *(dedicado a QA/dev)* |
| **Nombre del APK** | `Xuper-FF-<ver>-FireTV-oficial.apk` | `Xuper-FF-<ver>-FireTV-pruebas.apk` |
| **Rama de origen** | `main` (o tag de release) | Ramas de trabajo (`canales_EPG`, `memoria_inteligente`, `feat/*`, `fix/*`) |
| **Actualiza sobre** | Versiones previas de `com.xupertv.ff22.tv` | Versiones previas de `com.xupertv.ffpr.tv` |

### Restricción técnica del parcheo binario (`package.py`)

Mientras `package.py` conserve los recursos compilados de `build/base.apk` y modifique `AndroidManifest.xml` por reemplazo directo en UTF-16LE:

* El `packageName` **debe medir exactamente 19 caracteres ASCII** (misma longitud que `com.xupertv.ffrd.tv` en la base 2.1) y coincidir en las 3 apariciones del manifiesto.
* El `versionName` **debe medir exactamente 5 caracteres ASCII** (misma longitud que `2.1.0`, por ejemplo: `2.2.0`, `2.2.1`, `2.3.0` en oficial, o `2.2p1`..`2.2p9`, `2.3p1` en pruebas; **no** usar 6 caracteres como `2.2p10`).
* El `app_label` **debe medir exactamente 8 caracteres ASCII** (misma longitud que `XUPER FF`, por ejemplo `Xuper PR` en pruebas).
* El `versionCode` se reemplaza en formato binario little-endian (`08000010` + entero de 32 bits en little-endian). Ejemplos:
  * `20` → `0800001014000000`
  * `21` → `0800001015000000`
  * `28` → `080000101c000000`
* Para el canal **`pruebas`**, `package.py` sustituye únicamente en tiempo de empaquetado (sin dependencias externas como Pillow en CI):
  * Los 6 PNGs de ícono/banner en `branding/pruebas/`: `res/Y-.png` (banner TV `640×360`), `res/9w.png` (`48×48`), `res/yn.png` (`72×72`), `res/FS.png` (`96×96`), `res/RJ.png` (`144×144`) y `res/o-.png` (`192×192`).
  * Los 3 colores ARGB del vector adaptativo `res/XB.xml` (`#ff164bff` → `#ffff6d00`, `#ff00bfff` → `#ffffd600`, `#ffffaa00` → `#ffff3d00`).
  * El canal **`oficial`** jamás aplica estas sustituciones y mantiene intactos los recursos originales.

> Si en el futuro se abandona el parcheo binario y se recompilan recursos completos con Apktool, estas restricciones de longitud dejarán de aplicar, pero **nunca** deberá cambiarse el `packageName` ya publicado de un canal si se desean conservar actualizaciones sin desinstalar.

---

## 2. Reglas obligatorias para actualizar sin desinstalar

Android / Fire OS permite actualizar una aplicación existente (`adb install -r` o desde el instalador del TV) **únicamente si se cumplen las 3 condiciones siguientes de forma simultánea**:

1. **Mismo `packageName` dentro del canal**:
   * Todas las versiones oficiales deben usar siempre `com.xupertv.ff22.tv`.
   * Todas las versiones de pruebas deben usar siempre `com.xupertv.ffpr.tv`.
   * **Nunca** cambiar el `packageName` entre versiones de un mismo canal.
2. **Misma firma digital dentro del canal**:
   * Todas las compilaciones oficiales deben firmarse con **el mismo `KEYSTORE` y el mismo alias** (`keystore-oficial.jks`).
   * Todas las compilaciones de pruebas deben firmarse con **el mismo `KEYSTORE` de pruebas** (`keystore-pruebas.jks`), nunca con firmas temporales o generadas de nuevo en cada build.
   * **Nunca** firmar una compilación de pruebas con el keystore oficial ni viceversa.
3. **`versionCode` estrictamente creciente (`nuevo > anterior`)**:
   * Cada nueva compilación instalable de un canal debe incrementar el `versionCode` en al menos `+1` respecto a la versión anterior instalada en ese canal.
   * Nunca repetir ni reducir un `versionCode` ya distribuido (evita `INSTALL_FAILED_VERSION_DOWNGRADE`).
   * Mantener actualizado el registro de la última compilación por canal (ver Sección 7).

---

## 3. Custodia y seguridad de los keystores

1. **Siempre fuera del repositorio**: almacenar los archivos `.jks` / `.keystore` y `PASSWORD_FILE` en un directorio privado fuera del repo (por ejemplo `$HOME/.keys/xuper-ff/` o `C:\Users\<usuario>\.keys\xuper-ff\`), con permisos restrictivos.
2. **Respaldo obligatorio del keystore oficial**: guardar una copia de seguridad cifrada de `keystore-oficial.jks` y sus contraseñas. Si se pierde el keystore oficial, será imposible publicar actualizaciones sobre `com.xupertv.ff22.tv` sin desinstalar primero.
3. **Separación de riesgos**: usar `keystore-pruebas.jks` para desarrollo diario y pruebas internas; reservar `keystore-oficial.jks` exclusivamente para builds aprobadas desde `main`.

---

## 4. Requisitos del entorno y flujo obligatorio de compilación

### Herramientas requeridas (Linux / WSL o Windows con Git Bash)
* Java 21 (JDK con `javac`/`java`/`javap`), Python 3, `curl`, `sha256sum`.
* Apktool `2.11.1`, ECJ `3.39.0`, Android SDK `36` (`android.jar`) y Build Tools `36.0.0` (`d8`, `dexdump`, `zipalign`, `apksigner`, `aapt2`).

### Variables de entorno obligatorias
```bash
export PATH="$ANDROID_HOME/build-tools/36.0.0:$PATH"
export ANDROID_JAR="$ANDROID_HOME/platforms/android-36/android.jar"
export APKTOOL="$HOME/tools/apktool.jar"
export ECJ="$HOME/tools/ecj.jar"

# Para canal Oficial (siempre desde main):
export BUILD_FLAVOR="oficial"
export VERSION_NAME="2.2.1"
export VERSION_CODE="21"
export KEYSTORE="$HOME/.keys/xuper-ff/keystore-oficial.jks"
export PASSWORD_FILE="$HOME/.keys/xuper-ff/oficial.pass"
# Opcionales si el alias o la contraseña de clave difieren:
# export KEY_ALIAS="oficial"
# export KEY_PASSWORD_FILE="$HOME/.keys/xuper-ff/oficial-key.pass"
bash build.sh

# Para canal Pruebas:
export BUILD_FLAVOR="pruebas"
export VERSION_NAME="2.3p1"
export VERSION_CODE="29"
export KEYSTORE="$HOME/.keys/xuper-ff/keystore-pruebas.jks"
export PASSWORD_FILE="$HOME/.keys/xuper-ff/pruebas.pass"
bash build.sh
```

`PASSWORD_FILE` contiene la contraseña del almacén; `KEY_PASSWORD_FILE` contiene la de la clave privada y `KEY_ALIAS` selecciona la clave. Si almacén y clave usan la misma contraseña, basta con `PASSWORD_FILE`. No agregues ninguno de estos archivos al repositorio.

---

## 5. Releases oficiales mediante GitHub Actions

El workflow manual `.github/workflows/release-oficial.yml` compila, prueba, firma y publica una release estable desde `main` (opcional si prefieres publicar releases en GitHub además de compilar localmente para uso personal). Solo permite ejecutarlo a `Siricksahv` y `Masterpet22`.

Configura el entorno de GitHub `official-release` para permitir despliegues únicamente desde la rama `main`, con estos secretos **en el entorno** (no en el repositorio):

| Secreto | Valor |
| --- | --- |
| `OFFICIAL_KEYSTORE_BASE64` | Contenido Base64 del keystore oficial |
| `OFFICIAL_STORE_PASSWORD` | Contraseña del almacén |
| `OFFICIAL_KEY_ALIAS` | Alias exacto de la clave oficial |
| `OFFICIAL_KEY_PASSWORD` | Contraseña de la clave privada |

*(Nota: si el keystore oficial local es nuevo porque el APK oficial se instala por primera vez para uso personal, no se podrá actualizar sobre una release antigua firmada con otro certificado sin desinstalar primero esa versión antigua; a partir de la primera instalación con tu keystore oficial persistente, todas las actualizaciones futuras serán en sitio.)*

### Orden estricto del proceso de compilación (`build.sh` + `package.py`)
1. **Verificar integridad de la base**: validar el SHA-256 de `build/base.apk` antes de desensamblar (`apktool d -r -f`).
2. **Limpiar, parchear y preparar Smali sin duplicados**:
   * Limpiar `build/base/smali_classes4`, copiar `player/` (si existe) y eliminar los `.smali` del APK base migrados a Java:
     * `build/base/smali_classes2/com/xupertv/plus/tv/Timeline.smali`, `FastTV.smali`, `FastTV$*.smali`.
     * `build/base/smali_classes3/rd/Data.smali`, `Feeds.smali`, `Feeds$*.smali`.
   * Copiar `ui/` a `build/base/smali_classes4`, anexar `src/ffTitles.smali` a `NativeTvController.smali` y ejecutar `python3 scripts/patch_native_slot.py`.
3. **Validar y regenerar el catálogo RD antes de ensamblar**:
   * Ejecutar `python3 scripts/check_rd_streams.py` (validación offline de `channels/rd/channels.json`).
   * Ejecutar `python3 scripts/gen_rd_data.py build/gen/rd/Data.java --asset build/base/assets/rd.json` (regenera `rd/Data.java` y el `assets/rd.json` de una sola línea que lee `Cinema.smali`).
4. **Ensamblar base modificada**: construir `build/assembled.apk` con `apktool b`.
5. **Compilar Java 8 y generar `classes5.dex`**:
   * Compilar `src/*.java` y `build/gen/rd/Data.java` con `ecj -8`.
   * Ejecutar `d8 --min-api 26` empaquetando únicamente las clases reales (`Panels*`, `SearchHistory*`, `Backup*`, `Timeline*`, `FastTV*`, `PlayerFix*`, `PlayerControls*`, `MemoryGuard*`, `Guide*`, `FilmStrip*`, `rd/Data`, `rd/Feeds*`) y excluyendo los *stubs* (`Api`, `FFmpeg*`, `LibVLC`, `Media`, `MediaPlayer`).
6. **Ejecutar todas las pruebas automatizadas antes de empaquetar**:
   * `python3 tests/check.py`
   * `python3 tests/navigation.py`
   * `python3 tests/unit_perf.py`
   * Si alguna prueba falla, **detener la compilación** y no emitir APK.
7. **Empaquetar el canal correspondiente (`package.py`)**:
   * Tomar `classes.dex..classes4.dex` y **`assets/rd.json`** desde `build/assembled.apk` (resto de recursos desde `build/base.apk`), añadir `classes5.dex` y eliminar firmas previas de `META-INF/` (`*.SF`, `*.RSA`, `*.DSA`, `*.EC`, `*.MF`).
   * Parchear `AndroidManifest.xml` con `packageName`, `versionName`, `versionCode` y `app_label` del canal.
   * Si `BUILD_FLAVOR=pruebas`, aplicar los 6 PNGs de `branding/pruebas/` y los 3 colores naranja/amarillo en `res/XB.xml`.
8. **Alinear antes de firmar**:
   * Ejecutar `zipalign -p -f 4 build/unsigned.apk build/aligned.apk` **siempre antes** de `apksigner` (modificar el APK después de firmar invalida el esquema v2/v3).
9. **Firmar y verificar el APK final**:
   * Firmar con `apksigner sign --v4-signing-enabled false` usando el keystore del canal correspondiente.
   * Verificar obligatoriamente:
     ```bash
     apksigner verify --verbose <apk-final>
     zipalign -c 4 <apk-final>
     aapt2 dump badging <apk-final> | grep -E "^package:|^application-label:"
     sha256sum <apk-final>
     ```
   * Confirmar en `aapt2 dump badging` que `name='...'`, `versionCode='...'`, `versionName='...'` y `application-label:'...'` (`XUPER FF` en oficial, `Xuper PR` en pruebas) coinciden exactamente antes de instalar.

---

## 6. Instalación en paralelo y actualización en Fire TV (ADB)

### Instalar ambos canales en paralelo por primera vez
```bash
adb install Xuper-FF-2.2.1-FireTV-oficial.apk
adb install Xuper-FF-2.2p9-FireTV-pruebas.apk
```
Ambas aplicaciones quedarán instaladas simultáneamente con almacenamiento y caché aislados (`/data/user/0/com.xupertv.ff22.tv/` y `/data/user/0/com.xupertv.ffpr.tv/`), mostrándose como **XUPER FF** (azul) y **Xuper PR** (naranja).

### Actualizar un canal sin desinstalar (conservando datos)
```bash
# Actualizar Oficial (mismo packageName + misma firma oficial + versionCode mayor)
adb install -r Xuper-FF-2.2.2-FireTV-oficial.apk

# Actualizar Pruebas (mismo packageName + misma firma de pruebas + versionCode mayor)
adb install -r Xuper-FF-2.3p1-FireTV-pruebas.apk
```
*(Al iniciar tras una actualización en sitio, `rd.Feeds.syncCatalogFiles` actualiza automáticamente `catalog/xuper-get_live_streams.json` si cambió el catálogo RD, sin borrar perfil, favoritos ni historial.)*

### Caché de íconos en Fire OS tras cambiar el ícono con `adb install -r`
* En **Configuración → Aplicaciones → Administrar aplicaciones instaladas** y en instalaciones limpias, el ícono y nombre nuevos aparecen de inmediato.
* En **Mis apps y canales** (`com.amazon.venezia`), Fire OS guarda en disco una miniatura cacheada por `packageName` incluso tras reiniciar el dispositivo. Si se cambia el ícono de una app ya instalada, basta con pulsar **Borrar caché** en **Appstore** (o *Borrar la memoria caché de todas las aplicaciones* en *Configuración → Aplicaciones*) para que el mosaico se refresque al instante.

### Errores comunes y causa
* `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: el APK fue firmado con un keystore diferente al de la versión ya instalada. Verificar que se usó el `KEYSTORE` correcto del canal.
* `INSTALL_FAILED_VERSION_DOWNGRADE`: el `versionCode` del APK nuevo es menor que el instalado. Incrementar el `versionCode` y recompilar.
* `INSTALL_PARSE_FAILED_NO_CERTIFICATES`: se intentó instalar `build/unsigned.apk` o `build/aligned.apk` sin pasar por `apksigner`.

---

## 7. Control de versiones por canal

Mantener actualizado este registro al preparar cada nueva compilación:

* **Oficial (`com.xupertv.ff22.tv` — `XUPER FF`)**:
  * Referencia anterior: `2.2.0` (`versionCode` `20`).
  * Próxima compilación oficial planificada: `2.2.1` (`versionCode` `21`), compilada desde `main` tras validación completa en `pruebas` sobre Fire TV físico (`AFTSSS`).
* **Pruebas (`com.xupertv.ffpr.tv` — `Xuper PR`)**:
  * Última compilación validada en Fire TV físico: `2.4p1` (`versionCode` `38`).
  * Última compilación instalada en Fire TV físico: `2.4p1` (`versionCode` `38`), con la credencial predeterminada de TMDB incluida en el APK.
  * Próxima compilación de pruebas: usar `versionCode >= 39` y un `versionName` de **5 caracteres exactos** (por ejemplo `2.4p2`).
  * No promover cambios a **Oficial** sin haber validado previamente la misma revisión en el canal **Pruebas** sobre un Fire TV físico.
