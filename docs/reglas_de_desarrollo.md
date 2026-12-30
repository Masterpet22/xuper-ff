# Reglas de desarrollo — XUPER FF

Este documento define las normas obligatorias para evolucionar **XUPER FF** de forma ordenada, reproducible y segura, sin introducir regresiones de rendimiento, estabilidad ni compatibilidad con el APK base o con dispositivos Fire TV.

---

## 1. Control de versiones, ramas y documentación

1. **No trabajar directamente sobre `main`**: toda mejora, corrección o experimento debe desarrollarse en una rama dedicada y descriptiva (por ejemplo, `rendimiento`, `fix/...`, `feat/...`).
2. **Commits atómicos y limpios**: cada commit debe representar un bloque coherente y verificado. Antes de confirmar, comprobar con `git status` que no queden residuos temporales (`__pycache__/`, `build/`, `*.apk`, archivos `.tmp`).
3. **Separación de documentación**: todo documento informativo, análisis o plan debe guardarse dentro de `docs/` para que nunca afecte el compilado ni el empaquetado del APK.
4. **Secretos fuera del repositorio**: nunca subir almacenes de claves (`*.keystore`, `*.jks`, `*.p12`), archivos de contraseña, certificados ni `.env`.

---

## 2. Compatibilidad binaria con el APK base y multi-DEX

1. **Preservar contratos públicos y de paquete**:
   * No cambiar nombres, paquetes ni firmas de métodos/campos invocados por el APK base o por las clases Smali (`Cinema`, `NativeTvController`, `TvItem`, `FastTV`, `rd.Feeds`, `Guide`, `Guide$Show`, `FilmStrip`).
   * Si se añade una nueva sobrecarga (como `Guide.download(File)`), conservar la firma anterior (`Guide.download()`) como respaldo.
2. **Cero clases duplicadas entre archivos DEX**:
   * Al migrar una clase de Smali a Java en `src/`, eliminar los `.smali` correspondientes del repositorio (`ui/`, `channels/`, `player/`) **y** asegurar en `build.sh` que también se eliminen del directorio desensamblado del APK base (`build/base/smali_classes*`) antes de ejecutar `apktool b`.
   * Verificar que `d8` empaquete únicamente las clases implementadas y **excluya siempre** los *stubs* de compilación (`Api.java`, `RdApi.java`, `FFmpeg*.java`).
3. **Compatibilidad Java 8 y estructura de `src/`**:
   * Todo código Java en `src/` debe compilar con **Java 8** (`--release 8` / `ecj -8`) y `--min-api 26`.
   * Mientras `build.sh` compile con `src/*.java`, mantener los archivos `.java` en el nivel superior de `src/` (o actualizar el script si se introducen subcarpetas).
4. **Integridad del manifiesto y base verificada**:
   * No desactivar la comprobación SHA-256 de `build/base.apk` en `build.sh`.
   * Al cambiar versión o `packageName` en `package.py`, respetar la longitud exacta de los reemplazos UTF-16LE y mantener los `assert` de verificación.

---

## 3. Rendimiento y gestión de memoria en Fire TV

1. **Cero asignaciones evitables en renderizado (`onDraw`)**:
   * No instanciar objetos costosos o repetitivos (`SimpleDateFormat`, `Date`, `Locale`, `Paint`, `RectF`, `Bitmap`) dentro de bucles de dibujo (`Panels.drawList`, `FilmStrip.show`, etc.); declararlos como campos reutilizables.
2. **Invalidación bajo demanda**:
   * Evitar llamar a `invalidate()` en cada tick si el estado visual no ha cambiado (por ejemplo, cuando el HUD está abierto y el segundo de reproducción o las ranuras de Multivista siguen iguales).
3. **Hilo UI libre de bloqueos**:
   * Prohibido ejecutar peticiones de red, acceso a disco pesado, parseo XML o comandos `FFmpegKit` en el hilo principal de Android.
4. **Memoria estrictamente acotada**:
   * Toda caché de `Bitmap` o datos en memoria debe tener un tope explícito (respetando el *Modo ligero* en dispositivos con 1–1.5 GB de RAM) y limpiarse al cambiar de contenido.
   * Preferir parseo en streaming con límites de bytes (`LimitedInputStream`) en lugar de cargar archivos completos en memoria (`ByteArrayOutputStream`).
5. **Limpieza segura de archivos temporales**:
   * Escribir cachés en disco a archivos `.tmp` y reemplazar atómicamente solo tras validar el contenido.
   * Eliminar siempre archivos temporales (`frame-*.jpg`, `.tmp`) en bloques `finally` y prever limpieza de huérfanos tras cierres inesperados.

---

## 4. Robustez, red y seguridad

1. **Programación defensiva ante `null`**:
   * Validar siempre valores retornados por el controlador nativo o por JSON (`getDetail()`, `getPlayer()`, `getMultiSlot0/1()`, `getPrefs()`, `getMetadata()`, `getName()`, `getKind()`), degradando el estado de UI de forma limpia sin lanzar `NullPointerException`.
2. **Resiliencia ante fallos de red**:
   * Usar tiempos de espera acotados (`connectTimeout`, `readTimeout`) y *backoff* incremental en errores de red; aplicar enfriamientos largos (p. ej., 12 h) únicamente tras respuestas exitosas.
   * Evitar hilos duplicados mediante banderas sincronizadas (`refreshing`) y conservar cachés previas como respaldo offline.
   * Usar cortocircuitos (*circuit breakers*) ante recursos externos incompatibles o fallidos repetidamente (como URLs que no soportan *seeking* en `FilmStrip`).
3. **Validación estricta de entradas externas**:
   * Mantener las reglas de seguridad existentes: validación de dominio/autoridad y esquema HTTPS `.m3u8` sin credenciales ni parámetros inesperados en `Feeds`; bloqueo de `<!DOCTYPE` / entidades externas XXE y límites de tamaño en `Guide`.

---

## 5. Experiencia de usuario en TV (mando D-pad)

1. **Navegación completa por control remoto**:
   * Toda pantalla, filtro, diálogo o botón añadido debe ser accesible con D-pad (`Arriba`, `Abajo`, `Izquierda`, `Derecha`, `OK`, `Atrás`, `Menú`), con estado de foco visible y sin callejones sin salida.
2. **Compatibilidad con la vista clásica y el Modo ligero**:
   * No romper la alternancia mediante `Menú` hacia la vista clásica ni degradar la experiencia cuando el *Modo ligero* esté activado.

---

## 6. Pruebas y criterios antes de fusionar o publicar

1. **Pruebas obligatorias tras cada cambio**:
   * Ejecutar `python tests/unit_perf.py` después de cualquier modificación en `src/`, `ui/`, `player/` o `channels/`.
   * Antes de fusionar a `main` o generar una *release*, ejecutar el flujo completo de `build.sh` en Linux/WSL verificando que pasen:
     * `tests/check.py` (todas las referencias DEX existentes y accesibles).
     * `tests/navigation.py` (lógica de navegación y formato).
     * `tests/unit_perf.py` (compilación Java 8, bytecode y pruebas unitarias).
     * `apksigner verify` y `zipalign -c` (cuando se firme el APK).
2. **Cobertura de nuevas funciones**:
   * Cada nueva funcionalidad, migración de Smali a Java o corrección de error debe añadir al menos una prueba automatizada en `tests/`.
3. **Validación en Fire TV físico antes de release**:
   * Comprobar en dispositivo real navegación con mando, reproducción de películas/series/TV en vivo/Multivista, guía EPG, avance rápido y ausencia de errores en `adb logcat` (`XuperFF`, `OutOfMemoryError`, `AndroidRuntime`).
