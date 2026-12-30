# Mejoras propuestas para XUPER FF 2.2

Este documento recopila las recomendaciones técnicas y funcionales identificadas tras analizar el código fuente actual del repositorio (`src/`, `ui/`, `player/`, `channels/` y `tests/`).

---

## 1. Rendimiento y estabilidad en Fire TV (prioridad alta)

1. **Caché en disco y reintento inteligente para EPG y canales RD**
   * **Guía EPG (`ui/com/xupertv/plus/tv/Guide.smali`)**: actualmente descarga y descomprime en memoria `epg_ripper_DO1.xml.gz` (hasta 8 MB) en cada sesión sin persistencia local ni validación HTTP (`ETag` / `If-Modified-Since`). Guardar el archivo en `getCacheDir()` y validar frescura antes de descargar acelerará el arranque de *TV en vivo* y reducirá el consumo de memoria y ancho de banda.
   * **Lista de canales RD (`channels/rd/Feeds.smali` y `Feeds$1.smali`)**: el temporizador de espera de 12 horas (`next`) se actualiza antes de completar la descarga de `do.m3u`. Si la app arranca sin conexión o la petición falla, no vuelve a reintentar durante 12 horas. Debe aplicarse el enfriamiento de 12 h solo tras una actualización exitosa y usar un reintento corto (*backoff*) cuando haya error de red, además de evitar hilos concurrentes duplicados.

2. **Optimización de `FilmStrip` para servidores lentos y poca RAM**
   * **Persistencia de caché por URL (`ui/com/xupertv/plus/tv/FilmStrip.smali`)**: la caché de miniaturas (`LinkedHashMap`) se crea y destruye junto con cada instancia del diálogo `FastTV`. Mantener una caché acotada asociada a la URL del vídeo evitaría volver a ejecutar `FFmpegKit` sobre los mismos segundos al cerrar y reabrir la barra de avance.
   * **Cortocircuito ante URLs incompatibles**: cuando un servidor no permite *seeking* rápido o falla de forma repetida (`fail`), `FilmStrip` vuelve a lanzar procesos FFmpeg (hasta 6.5 s de timeout cada uno) en cada desplazamiento. Deshabilitar temporalmente las solicitudes para esa URL tras varios fallos consecutivos evitará saturar la CPU y red del Fire TV.

3. **Eliminación de asignaciones y redibujados innecesarios en `Panels.java`**
   * **Formateo de fechas en `onDraw` (`src/Panels.java`)**: `drawList()` crea una nueva instancia de `SimpleDateFormat` y `Locale` por cada evento deportivo visible en cada fotograma, generando basura innecesaria para el *Garbage Collector*. Debe reutilizarse una única instancia.
   * **Invalidación continua con HUD activo (`src/Panels.java`)**: en `sync()`, `if (hud) v.invalidate();` provoca redibujados constantes mientras el menú en reproducción está visible. Basta con invalidar cuando cambie el segundo de reproducción o el estado de foco/botones.

4. **Protecciones contra `NullPointerException` en transiciones rápidas (`src/Panels.java`)**
   * Proteger los accesos `v.c.getDetail().getKind()` (en `menu()` y `select()`) y `c.getPlayer().getName()` (en `controls()`) contra valores `null` para evitar cierres inesperados cuando el controlador nativo cambia de pantalla o cierra el reproductor en paralelo.

---

## 2. Experiencia de usuario (UX) y mando de Fire TV

1. **Soporte para teclas multimedia dedicadas del mando**
   * Mapear explícitamente `KEYCODE_MEDIA_PLAY_PAUSE`, `KEYCODE_MEDIA_FAST_FORWARD`, `KEYCODE_MEDIA_REWIND` y `KEYCODE_INFO` en `src/Panels.java` y `player/com/xupertv/plus/tv/FastTV.smali` para aprovechar todos los botones físicos del control remoto de Fire TV.

2. **Gestión más completa en Descargas y Multivista**
   * **Descargas (`src/Panels.java`)**: añadir acciones para cancelar o reintentar una descarga con error y mostrar un listado de descargas completadas para reproducirlas directamente.
   * **Multivista (`src/Panels.java`)**: ofrecer un acceso directo en el HUD para cambiar el canal de la pantalla 1 o 2 sin tener que cerrar por completo el modo dual.

3. **Búsqueda más ágil en TV**
   * Añadir historial de búsquedas recientes o integración opcional con el teclado/dictado por voz del sistema en `ui/com/xupertv/plus/tv/Cinema.smali` como alternativa al teclado alfabético lineal en pantalla.

4. **Exportación e importación de configuración entre versiones**
   * Dado que las compilaciones experimentales cambian el identificador de paquete (`com.xupertv.ff22.tv`) y la firma, no migran datos automáticamente desde la versión 2.1. Una utilidad para exportar/importar preferencias, favoritos e historial a un archivo JSON local evitaría perder la configuración al actualizar.

---

## 3. Mantenibilidad y arquitectura del repositorio

1. **Migración progresiva de módulos Smali a Java**
   * `src/Panels.java` demuestra que mantener lógica nueva en Java (compilada con ECJ y `d8`) es más legible, mantenible y menos propenso a errores que editar Smali a mano. Los primeros módulos recomendados para migrar por su tamaño acotado son `Timeline.smali`, `Guide.smali`, `Feeds.smali` y `FilmStrip.smali`.

2. **Desacoplar el catálogo de canales RD de `channels/rd/Data.smali`**
   * Reemplazar las ~3,000 líneas de Smali codificadas a mano por un archivo de datos (`JSON` o `CSV`) acompañado de un generador ejecutado durante `build.sh` y un script opcional de verificación de disponibilidad de streams.

3. **Ampliación de pruebas automatizadas y CI/CD**
   * Expandir `tests/navigation.py` (o añadir pruebas en Java con *mocks* ligeros de `NativeTvController` y `Cinema`) para validar `Guide.parse()`, `Feeds.update()`, `Timeline.adjust()` y los flujos de teclado de `Panels`.
   * Configurar un flujo de **GitHub Actions** que ejecute `build.sh`, `tests/check.py` y `tests/navigation.py` en cada cambio para asegurar compilaciones reproducibles.
