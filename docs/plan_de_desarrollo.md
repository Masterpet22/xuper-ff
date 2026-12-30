# Plan de desarrollo — Recomendación 1: Comodidad con el mando en reproducción

**Objetivo:** implementar las 3 mejoras del Punto 1 de [`mejoras_propuestas.md`](mejoras_propuestas.md) enfocadas en el uso diario en Fire TV (`AFTSSS`), trabajando en Java 8 dentro de `src/` sin duplicar clases multi-DEX, sin bloquear el hilo UI y respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo sugerida:** `comodidad_mando` (creada desde `main`, sin tocar `main` hasta validar en Fire TV físico).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv`, `2.2p5`, `versionCode 24`).

---

## Fase 1 — Auditoría de eventos de mando y contratos del reproductor (`src/Api.java` y `src/PlayerControls.java`)

- [ ] **1.1. Verificar flujo de teclas durante reproducción en `Cinema.smali` y `Panels.java`**
  - Confirmar qué teclas intercepta `Cinema.smali` cuando el reproductor está activo y el HUD de `Panels` está oculto (`KEYCODE_CHANNEL_UP`, `KEYCODE_CHANNEL_DOWN`, `KEYCODE_DPAD_UP`, `KEYCODE_DPAD_DOWN`, `KEYCODE_MENU`, `KEYCODE_INFO`), para evitar conflictos con los controles propios de la vista clásica o del reproductor base.
  - Verificar en `NativeTvController.smali` y `TvItem.smali` las firmas exactas y visibilidad de:
    - `getEpisodes()`, `play(TvItem, boolean, boolean)`, `getNextSeconds()`, `getLivePreviewItem()`, `recentLiveChannels()`, `favorites(String)` y `lastLiveChannel()`.
    - `TvItem.getKind()`, `TvItem.getKey()`, `TvItem.getName()`, `TvItem.getSeason()`, `TvItem.getEpisode()` (o equivalente disponible).
- [ ] **1.2. Exponer firmas verificadas en `src/Api.java`**
  - Declarar en `src/Api.java` únicamente las firmas públicas/no privadas necesarias (todas validadas luego por `tests/check.py`).
- [ ] **1.3. Crear módulo puro y testeable `src/PlayerControls.java`**
  - Encapsular la lógica pura (sin dependencias pesadas de UI) para:
    - Resolver canal siguiente/anterior en una lista ordenada sin duplicados (circular o acotada) para el zapping.
    - Resolver el siguiente episodio a partir de `getPlayer()` + `getEpisodes()` y calcular si debe mostrarse el aviso de fin de episodio (p. ej. últimos 45 s o ≥ 93 % en episodios de ≥ 5 min, cuando exista siguiente episodio).
    - Gestionar el estado del menú rápido (etiquetas y ciclos de Calidad `Automática`/`720p` y Modo de vídeo `Fluido`/`Compatible`).
  - Registrar `PlayerControls*.class` en `build.sh` (`d8`).

---

## Fase 2 — Zapping rápido en TV en vivo + mini-banner EPG (`src/Panels.java`)

- [ ] **2.1. Construir lista de canales para zapping**
  - Reutilizar y ampliar la fuente de canales en vivo disponibles (`recentLiveChannels()`, `favorites("live")` y canales RD cargados desde `rd.Feeds` / `rd.Data`) evitando duplicados por clave (`getKey()`).
  - Mantener la lista en memoria acotada durante la sesión de TV en vivo y localizar el índice del canal actualmente sintonizado (`c.getPlayer()`).
- [ ] **2.2. Capturar teclas de zapping sin salir del video**
  - Soportar `KEYCODE_CHANNEL_UP` (166) y `KEYCODE_CHANNEL_DOWN` (167) siempre en reproducción de TV en vivo (no Multivista).
  - Soportar `KEYCODE_DPAD_UP` y `KEYCODE_DPAD_DOWN` cuando el reproductor esté en TV en vivo con el HUD oculto (`!p.hud`), aplicando *debounce* breve (~250 ms) para evitar cambiar de canal por accidente o saturar el decodificador al pulsar rápido.
  - Sintonizar el nuevo canal mediante `c.play(nextChannel, false, false)` (aprovechando el cierre limpio de `PlayerFix`).
- [ ] **2.3. Mini-banner temporal con información EPG**
  - Al cambiar de canal (o pulsar `KEYCODE_INFO`), mostrar durante ~3.5 s un mini-banner inferior discreto sin bloquear el video con:
    - Nombre del canal y posición en la lista (p. ej. `3 / 24`).
    - Programa actual y horario consultados desde `Guide.now(...)` (si hay guía disponible; degradando limpiamente si no hay EPG).
    - Indicación breve `↑ ↓ Cambiar canal · Menú Opciones`.
  - Cero asignaciones de objetos (`Paint`, `RectF`, `SimpleDateFormat`) dentro del dibujo.

---

## Fase 3 — Menú rápido dentro del reproductor (`src/Panels.java`)

- [ ] **3.1. Ampliar el HUD del reproductor individual (abierto con `Menú` o `Info`)**
  - Mantener las acciones existentes (`Pausar/Reanudar`, `Audio`, `Subtítulos`) y añadir controles accesibles con D-pad `←` / `→` + `OK`:
    - **Calidad (`Auto` / `720p`):** alterna entre `maxHeight = Integer.MAX_VALUE` y `maxHeight = 720` mediante `host.dispatch("native-quality", payload)` en hilo secundario, reflejando el estado activo en el botón.
    - **Vídeo (`Fluido` / `Compatible`):** alterna `c.setting("renderMode", "compatible" | "smooth")` y, si el usuario está reproduciendo, reinicia limpiamente el stream en la misma posición (`slot.position()`) en hilo secundario sin tener que salir a *Ajustes*.
  - Ajustar el ancho/distribución de botones en 1280×720 para que todos quepan con foco visible, buen contraste y sin solaparse tanto en modo normal como en *Modo ligero*.
- [ ] **3.2. Protecciones de estabilidad y rendimiento**
  - Evitar llamadas repetidas si ya hay un cambio de calidad/motor en curso.
  - Mantener la invalidación bajo demanda (`hudState()` + `hudSig`) incluyendo el estado de calidad y modo de vídeo para no redibujar en vacío.

---

## Fase 4 — Botón «Siguiente episodio» y aviso en series (`src/Panels.java`)

- [ ] **4.1. Detección de siguiente episodio**
  - Cuando `c.getPlayer()` corresponda a un episodio de serie y `PlayerControls.nextEpisode(player, c.getEpisodes())` devuelva el siguiente capítulo válido:
    - Mostrar el botón **«Siguiente ep.»** en el HUD del reproductor individual.
    - Al pulsar `OK`, reproducirlo directamente con `c.play(nextEp, false, false)` cerrando el HUD limpiamente.
- [ ] **4.2. Aviso discreto al acercarse el final del episodio**
  - Cuando falten `<= 45 s` (en capítulos con `duration >= 300 s`), el reproductor esté en estado `"playing"` y el HUD esté oculto:
    - Mostrar en la esquina inferior derecha una tarjeta compacta: **«Siguiente: <título/SxxExx> · OK Reproducir · Atrás Ocultar»**.
    - Permitir lanzar inmediatamente el siguiente episodio con `OK` o descartar el aviso con `Atrás` (guardando que ya se descartó para ese episodio para no volver a molestarlo).
  - Respetar la preferencia `autoplay` si el reproductor base ya está mostrando su propia cuenta regresiva (`c.getNextSeconds() > 0`) para evitar mostrar dos avisos simultáneos.

---

## Fase 5 — Pruebas automatizadas, compilación `2.2p5` y verificación en Fire TV

- [ ] **5.1. Ampliar pruebas automatizadas**
  - Añadir pruebas unitarias en `tests/unit_perf.py` cubriendo:
    - Navegación circular de zapping (`next`/`prev`, lista vacía, canal único, deduplicación).
    - Navegación D-pad del HUD ampliado (Calidad, Modo de vídeo, Audio, Subtítulos, Siguiente episodio) y descarte del aviso de fin de episodio.
    - Detección de siguiente episodio (episodio intermedio, último episodio de temporada/serie, duraciones cortas sin falso aviso).
    - Verificación de bytecode (`javap`) sin asignaciones evitables en métodos de dibujo.
  - Verificar `tests/check.py`, `tests/navigation.py`, `tests/unit_perf.py` y `scripts/check_rd_streams.py`.
- [ ] **5.2. Compilar y firmar APK de pruebas (`2.2p5`, `versionCode 24`)**
  - Ejecutar `build.sh` con `BUILD_FLAVOR=pruebas`, `VERSION_NAME=2.2p5`, `VERSION_CODE=24` y `keystore-pruebas.jks`.
  - Verificar firma (`apksigner verify`), alineación (`zipalign -c`) e identidad de paquete (`com.xupertv.ffpr.tv`).
- [ ] **5.3. Validación en Fire TV físico (`10.0.0.56:5555`)**
  - Actualizar en sitio con `adb install -r` sin desinstalar ni borrar datos.
  - Probar en el Fire TV:
    - Zapping consecutivo en TV en vivo (al menos 3 cambios con `CH+`/`CH-` y `↑`/`↓`) + mini-banner EPG y verificar en `logcat` **0 errores** de superficie/MediaCodec.
    - Menú rápido en película/serie: alternar Calidad (`720p` ↔ `Auto`), abrir Audio/Subtítulos y cambiar `Fluido` ↔ `Compatible` en caliente conservando la posición.
    - Botón «Siguiente episodio» y aviso cerca del final en una serie (p. ej. *Ley y orden* ya presente en «Continuar viendo»).
    - Comprobar ausencia de `FATAL EXCEPTION`, ANR y estabilidad de memoria.
