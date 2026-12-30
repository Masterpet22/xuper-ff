# Mejoras propuestas para XUPER FF (uso personal en Fire TV)

Este documento reúne la nueva lista priorizada de recomendaciones técnicas y de experiencia de uso enfocadas en el uso diario en Fire TV (`oficial`: `com.xupertv.ff22.tv` estable; `pruebas`: `com.xupertv.ffpr.tv` para validar cambios en paralelo sin desinstalar).

> Los 3 bloques anteriores (rendimiento/estabilidad, UX/mando y arquitectura/mantenibilidad + correcciones `2.2p4` de cierre LibVLC y «Ir al minuto») ya fueron completados e integrados en `main`.

---

## 1. Comodidad con el mando en reproducción (prioridad alta) ✅ Completado

*Implementado y verificado en la rama `mando` (APK de pruebas `com.xupertv.ffpr.tv` v`2.2p5`, `versionCode 24`, validado en Fire TV `AFTSSS`).*

- [x] **1. Zapping rápido en TV en vivo**
  - Implementado cambio al canal siguiente/anterior con `CH+` / `CH-` y `↑` / `↓` (HUD oculto) con *debounce* de 250 ms en [PlayerControls.java](../src/PlayerControls.java) y [Panels.java](../src/Panels.java).
  - Mini-banner temporal con distintivo `EN VIVO`, nombre del canal, contador y programa actual desde la guía EPG ([Guide.java](../src/Guide.java)).

- [x] **2. Menú rápido dentro del reproductor (sin salir del video)**
  - Ampliado el HUD individual (abierto con `Menú` / `Info`) en [Panels.java](../src/Panels.java) para alternar **Subtítulos**, **Pista de audio**, **Calidad** (`Auto` / `720p`) y modo de vídeo (**Fluido / ExoPlayer** ↔ **VLC / Compatible**) en caliente conservando la posición.

- [x] **3. Botón «Siguiente episodio» en series**
  - Añadido el 6.º botón **«Siguiente ep.»** en el HUD y aviso discreto en los últimos 45 s del capítulo (con `OK` para reproducir y `Atrás` para ocultar sin duplicar la cuenta regresiva base).

---

## 2. Auditoría de canales RD y mejora de la guía EPG (prioridad media-alta)

- [ ] **1. Limpieza de streams caídos o lentos en `channels/rd/channels.json`**
  - Ejecutar [check_rd_streams.py](../scripts/check_rd_streams.py) en modo `--online` sobre los 169 canales de [channels.json](../channels/rd/channels.json) para detectar enlaces muertos, redirecciones rotas o streams con latencia excesiva.
  - Reemplazar URLs caídas con respaldos válidos o retirar canales inactivos para que la lista de TV dominicana sea más rápida y fiable.

- [ ] **2. Mejor emparejamiento de `tvg_id` con la guía EPG**
  - Revisar los canales que hoy muestran *«Sin programación»* en el catálogo de TV en vivo y corregir o completar sus `tvg_id` frente a `epg_ripper_DO1.xml.gz` ([Guide.java](../src/Guide.java)).

---

## 3. Gestión inteligente de memoria en Fire TV (`AFTSSS`) (prioridad media)

- [ ] **1. Liberación automática de cachés al reproducir o bajo presión de RAM**
  - Vaciar automáticamente la caché de portadas (`Cinema.cache`) y la caché de miniaturas (`FilmStrip.sharedCache`) al iniciar reproducción a pantalla completa y al recibir avisos de memoria del sistema (`onTrimMemory`).
  - Reducir pausas de recolección de basura (GC) y presión de memoria en dispositivos Fire TV con RAM ajustada durante sesiones prolongadas de video HD/HEVC.

---

## 4. Actualización del canal oficial en Fire TV (`com.xupertv.ff22.tv`)

- [ ] **1. Validación final con mando físico y compilación oficial**
  - Verificar en `pruebas` (`2.2p4`) con el mando físico las funciones no emuladas por ADB (dictado por voz, Multivista y Respaldo de datos).
  - Compilar e instalar la versión **`oficial`** (`BUILD_FLAVOR=oficial`) firmada con el keystore oficial persistente para llevar todas las mejoras y correcciones al paquete estable de uso diario.
