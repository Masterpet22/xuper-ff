# Mejoras propuestas para XUPER FF 2.2

Este documento recopila las recomendaciones técnicas y funcionales identificadas tras analizar el código fuente actual del repositorio (`src/`, `ui/`, `player/`, `channels/` y `tests/`).

---

## 1. Rendimiento y estabilidad en Fire TV (prioridad alta) ✅ Completado

*Implementado y verificado en la rama `rendimiento` siguiendo [`plan_de_desarrollo.md`](plan_de_desarrollo.md) (incluyendo compilación y verificación del APK de pruebas `com.xupertv.ffpr.tv` v`2.2p1`).*

- [x] **1. Caché en disco y reintento inteligente para EPG y canales RD**
   * **Guía EPG (`src/Guide.java`, antes `ui/com/xupertv/plus/tv/Guide.smali`)**: migrada a Java con caché en disco (`epg_do.xml.gz` + `epg_do.meta`, TTL de 3 h), validación HTTP condicional (`ETag` / `If-Modified-Since` / `304`), respaldo offline y parseo en streaming con límite de bytes.
   * **Lista de canales RD (`src/Feeds.java`, antes `channels/rd/Feeds*.smali`)**: migrada a Java con control de concurrencia (`refreshing`), enfriamiento de 12 h solo en descargas exitosas, *backoff* incremental (2 → 5 → 15 min) ante errores y caché en disco (`rd_feeds.m3u`).

- [x] **2. Optimización de `FilmStrip` para servidores lentos y poca RAM**
   * **Persistencia de caché por URL (`src/FilmStrip.java`, antes `ui/com/xupertv/plus/tv/FilmStrip*.smali`)**: migrado a Java con caché LRU compartida por URL (16 entradas en modo normal / 8 en modo ligero), cuantización de 5 s, reutilización de `RectF` y limpieza de archivos huérfanos `frame-*.jpg`.
   * **Cortocircuito ante URLs incompatibles**: tras 3 fallos consecutivos se bloquea temporalmente la URL (LRU acotado a 10 URLs) para evitar relanzar `FFmpegKit`.

- [x] **3. Eliminación de asignaciones y redibujados innecesarios en `Panels.java`**
   * **Formateo de fechas en `onDraw` (`src/Panels.java`)**: `sportDate` (`SimpleDateFormat`) y `sportTime` (`Date`) reutilizables sin asignaciones por fotograma en `drawList()`.
   * **Invalidación continua con HUD activo (`src/Panels.java`)**: `hudState()` + `hudSig` en `sync()` invalidan solo cuando cambia el segundo de reproducción, estado o ranuras/audio en Multivista.

- [x] **4. Protecciones contra `NullPointerException` en transiciones rápidas (`src/Panels.java`)**
   * Protegidos `getDetail()`, `getPlayer()`, `getMultiSlot0/1()`, `getPrefs()`, `getMetadata()`, `getKind()`, `getName()` y `getKey()` ante valores `null`, cerrando `details` limpiamente si desaparece la ficha.

---

## 2. Experiencia de usuario (UX) y mando de Fire TV ✅ Completado

*Implementado y verificado en la rama `interfaz_mando` (incluyendo compilación y verificación del APK de pruebas `com.xupertv.ffpr.tv` v`2.2p2`, `versionCode 21`).*

- [x] **1. Soporte para teclas multimedia dedicadas del mando**
   * Mapeados `KEYCODE_MEDIA_PLAY_PAUSE`, `KEYCODE_MEDIA_PLAY`, `KEYCODE_MEDIA_PAUSE`, `KEYCODE_MEDIA_FAST_FORWARD`, `KEYCODE_MEDIA_REWIND` y `KEYCODE_INFO` en `src/Panels.java` y `player/com/xupertv/plus/tv/FastTV.smali`.

- [x] **2. Gestión más completa en Descargas y Multivista**
   * **Descargas (`src/Panels.java` + `src/Api.java`)**: añadidos controles D-pad para cancelar (`download-cancel`), reintentar (`probeDownload`), limpiar error, actualizar estado (`download-status`) y listar/reproducir archivos completados de `XuperTV/Downloads` mediante `native-playback`.
   * **Multivista (`src/Panels.java`)**: añadido el 4.º botón **Cambiar canal** en el HUD con selector superpuesto (`drawMultiPicker`) de canales recientes y favoritos de TV en vivo para sintonizar Pantalla 1 o Pantalla 2 mediante `tuneMultiSlot()` sin salir del modo dual.

- [x] **3. Búsqueda más ágil en TV**
   * Implementado `src/SearchHistory.java` (últimas 8 búsquedas en `SharedPreferences("ff_ui")`) e integrado en la pantalla `Buscar` mediante `src/Panels.java` (sin editar `Cinema.smali`), junto al botón **"Teclado / Voz del sistema"** compatible con el teclado y dictado por voz de Fire TV.

- [x] **4. Exportación e importación de configuración entre versiones**
   * Implementado `src/Backup.java` y el submenú **Ajustes → Respaldo de datos** en `src/Panels.java` para exportar e importar preferencias de `ff_ui`, ajustes de reproducción, favoritos e historial de búsqueda en formato JSON versionado (`schemaVersion: 1`).

---

## 3. Mantenibilidad y arquitectura del repositorio

1. **Migración progresiva de módulos Smali a Java**
   * `src/Panels.java` demuestra que mantener lógica nueva en Java (compilada con ECJ y `d8`) es más legible, mantenible y menos propenso a errores que editar Smali a mano. Los primeros módulos recomendados para migrar por su tamaño acotado son `Timeline.smali`, `Guide.smali`, `Feeds.smali` y `FilmStrip.smali`.

2. **Desacoplar el catálogo de canales RD de `channels/rd/Data.smali`**
   * Reemplazar las ~3,000 líneas de Smali codificadas a mano por un archivo de datos (`JSON` o `CSV`) acompañado de un generador ejecutado durante `build.sh` y un script opcional de verificación de disponibilidad de streams.

3. **Ampliación de pruebas automatizadas y CI/CD**
   * Expandir `tests/navigation.py` (o añadir pruebas en Java con *mocks* ligeros de `NativeTvController` y `Cinema`) para validar `Guide.parse()`, `Feeds.update()`, `Timeline.adjust()` y los flujos de teclado de `Panels`.
   * Configurar un flujo de **GitHub Actions** que ejecute `build.sh`, `tests/check.py` y `tests/navigation.py` en cada cambio para asegurar compilaciones reproducibles.
