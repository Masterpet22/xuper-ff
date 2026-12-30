# Mejoras propuestas para XUPER FF (uso personal en Fire TV)

Este documento reúne la nueva lista priorizada de recomendaciones técnicas y de experiencia de uso enfocadas en el uso diario en Fire TV (`oficial`: `com.xupertv.ff22.tv` estable; `pruebas`: `com.xupertv.ffpr.tv` para validar cambios en paralelo sin desinstalar).

> Los 3 bloques anteriores (rendimiento/estabilidad, UX/mando y arquitectura/mantenibilidad + correcciones `2.2p4` de cierre LibVLC y «Ir al minuto») ya fueron completados e integrados en `main`.

---

## 1. Comodidad con el mando en reproducción (prioridad alta)

- [ ] **1. Zapping rápido en TV en vivo**
  - Permitir cambiar al canal siguiente o anterior directamente con `CH+` / `CH-` (o `↑` / `↓` cuando los controles están ocultos) sin tener que regresar al catálogo.
  - Mostrar un mini-banner temporal con el nombre del canal y el programa actual consultado desde la guía EPG ([Guide.java](../src/Guide.java)).

- [ ] **2. Menú rápido dentro del reproductor (sin salir del video)**
  - Exponer un selector rápido desde el HUD (o con `Menú` / `Info`) para alternar **Subtítulos**, **Pista de audio**, **Calidad** (`Automática` / `720p`) y modo de vídeo (**Fluido / ExoPlayer** vs **Compatible / LibVLC**) sin tener que salir hasta *Ajustes → Reproducción*.

- [ ] **3. Botón «Siguiente episodio» en series**
  - Añadir en el HUD del reproductor un acceso rápido para pasar al siguiente episodio (y un aviso discreto al acercarse al final del capítulo) aprovechando `position()` y `duration()`.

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
