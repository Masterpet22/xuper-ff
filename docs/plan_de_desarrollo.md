# Plan de desarrollo — Paridad total en la interfaz moderna y eliminación de la Vista clásica

**Objetivo:** portar a la interfaz moderna (`Cinema` + [`Panels.java`](../src/Panels.java) + [`PlayerControls.java`](../src/PlayerControls.java)) las **3 funciones** que aún existían únicamente en la vista clásica (*Grabar en TV en vivo*, *Quitar de «Continuar viendo»* y *Cerrar sesión*) y, una vez alcanzada paridad funcional completa, **eliminar el modo «Vista clásica»** (`classic` / `classic22` y su atajo con el botón `Menú`), conservando intacta la vista base `v.base` para el reproductor de video, tráilers, inicio de sesión y diálogos modales nativos.

**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv` — **`Xuper PR`**, `VERSION_NAME=2.3p1`, `VERSION_CODE=29`).
**Reglas aplicables:** [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

---

## Fase 1 — Exponer APIs nativas y portar las 3 funciones faltantes a la interfaz moderna (`src/`)

- [ ] **1.1. Declarar los métodos nativos ya existentes en `src/Api.java`**
  - Añadir en `NativeTvController` (stub de compilación):
    - `native void hide(TvItem t);` (quitar un título de «Continuar viendo»).
    - `native void logout();` (cerrar sesión de la cuenta activa).
    - `native void record(int minutes);` (respaldo directo si hiciera falta junto con `setModal("record")`).
- [ ] **1.2. Portar «Grabar» en TV en vivo (`src/PlayerControls.java` y `src/Panels.java`)**
  - Añadir la acción **`Grabar`** (`ACT_RECORD`) al menú rápido del reproductor cuando se reproduce TV en vivo en pantalla individual (`PlayerControls.isLiveItem(player)`), abriendo el modal nativo `c.setModal("record")` (y añadir etiqueta `"Grabación"` en `Panels.dialog(v)` para `sheet.equals("record")`).
- [ ] **1.3. Portar «Quitar de Continuar viendo» (`src/Panels.java`)**
  - Añadir la opción **`Quitar de Continuar viendo`** dentro del panel de opciones de detalle (`Panels.details`, accesible desde la ficha del título) cuando el elemento esté en `c.history()` (o mostrarla en las acciones de detalle/historial), invocando `c.hide(item)` con confirmación visual limpia y recarga de estado.
- [ ] **1.4. Portar «Cerrar sesión» en Ajustes (`src/Panels.java`)**
  - Añadir **`Cerrar sesión`** en el menú de **Ajustes** con submenú de confirmación de 2 pasos (*Cancelar* / *Cerrar sesión*) para evitar cierres accidentales con el mando, invocando `c.logout()`.

---

## Fase 2 — Eliminación del modo «Vista clásica» (`ui/com/xupertv/plus/tv/Cinema.smali`, `src/Panels.java`, `src/Backup.java`)

- [ ] **2.1. Retirar el cambio y la persistencia de Vista clásica en `Cinema.smali`**
  - Forzar `Cinema.classic = false` al iniciar (ignorando cualquier valor previo `classic22=true` guardado en `SharedPreferences` `ff_ui`, para que usuarios que tuvieran activada la clásica pasen automáticamente a la moderna tras actualizar).
  - Retirar el conmutador de `KEYCODE_MENU` que alternaba `classic` y mostraba el toast `"Vista clásica"` / `"XUPER FF"`, y actualizar el texto de estado vacío `"Sin canales disponibles. Prueba la vista clásica."` por un mensaje acorde a la interfaz moderna.
  - Verificar que `fallback()` / `v.paused` sigan delegando correctamente a `v.base` **exclusivamente** para splash, login, reproductor de video, tráilers y diálogos modales nativos (sin reactivar nunca el modo clásico).
- [ ] **2.2. Limpiar referencias a `classic` en `src/Panels.java` y compatibilidad en `src/Backup.java`**
  - Simplificar las comprobaciones de `v.classic` en `Panels.java` (manteniendo intacta la guardia de `v.paused` para modales, login y reproductor).
  - En `Backup.java`, exportar siempre `classic=false` y, al importar respaldos antiguos que incluyan `"classic": true`, ignorar de forma segura esa bandera sin activar la vista clásica ni romper la importación del resto de ajustes.

---

## Fase 3 — Pruebas automatizadas completas (`tests/unit_perf.py`, `tests/navigation.py`, `tests/check.py`)

- [ ] **3.1. Añadir cobertura en `tests/unit_perf.py`**
  - Validar la acción **`Grabar`** en `PlayerControls` y en el menú rápido de TV en vivo de `Panels` (invoca `setModal("record")`, oculta el HUD y solo aparece en TV en vivo).
  - Validar **`Quitar de Continuar viendo`** (`c.hide(item)`) y **`Cerrar sesión`** (confirmación de 2 pasos → `c.logout()`).
  - Validar que `Backup` ignora `"classic": true` en respaldos heredados y que `Cinema.smali` ya no contiene el conmutador `"Vista clásica"` ni la preferencia activa `"classic22"`.
- [ ] **3.2. Ejecutar todas las suites offline**
  - Verificar sin errores: `scripts/check_rd_streams.py`, `tests/unit_perf.py`, `tests/navigation.py` y `tests/check.py`.

---

## Fase 4 — Compilación de pruebas (`2.3p1`, `versionCode 29`) y verificación en Fire TV

- [ ] **4.1. Compilar y firmar `Xuper-FF-2.3p1-FireTV-pruebas.apk`**
  - Ejecutar `build.sh` con `BUILD_FLAVOR=pruebas`, `VERSION_NAME=2.3p1`, `VERSION_CODE=29` y `keystore-pruebas.jks`.
  - Verificar `apksigner verify` (v2/v3), `zipalign -c 4`, `aapt2 dump badging` (`com.xupertv.ffpr.tv`, `Xuper PR`, `2.3p1`, `code 29`) y `0` clases duplicadas entre DEX.
- [ ] **4.2. Validación en Fire TV físico (`10.0.0.56:5555`, modelo `AFTSSS`)**
  - Instalar en sitio con `adb install -r` conservando datos.
  - Verificar en pantalla:
    1. Al pulsar `Menú` en navegación **ya no** cambia a Vista clásica.
    2. En TV en vivo, el menú rápido muestra **Grabar** y abre el diálogo de grabación nativo sin errores.
    3. En **Ajustes**, aparece **Cerrar sesión** con confirmación segura (probando *Cancelar* sin cerrar la sesión real).
    4. En **Continuar viendo** / detalle de un título en historial, aparece la opción **Quitar de Continuar viendo**.
    5. Logcat con **0 errores** fatales, `NullPointerException` ni fallos de `MediaCodec`/`Surface`; limpiar temporales y detener con `am force-stop com.xupertv.ffpr.tv`.
