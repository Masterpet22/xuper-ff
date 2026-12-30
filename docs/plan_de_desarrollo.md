# Plan de desarrollo — Recomendación 1: Comodidad con el mando en reproducción

**Objetivo:** implementar las 3 mejoras del Punto 1 de [`mejoras_propuestas.md`](mejoras_propuestas.md) enfocadas en el uso diario en Fire TV (`AFTSSS`), trabajando en Java 8 dentro de `src/` sin duplicar clases multi-DEX, sin bloquear el hilo UI y respetando [`reglas_de_desarrollo.md`](reglas_de_desarrollo.md) y [`reglas_de_compilación.md`](reglas_de_compilación.md).

**Rama de trabajo sugerida:** `comodidad_mando` (creada desde `main`, sin tocar `main` hasta validar en Fire TV físico).
**Canal de validación:** `pruebas` (`com.xupertv.ffpr.tv`, `2.2p5`, `versionCode 24`).

---

## Fase 1 — Auditoría de eventos de mando y contratos del reproductor (`src/Api.java` y `src/PlayerControls.java`) ✅ Completado

- [x] **1.1. Verificar flujo de teclas durante reproducción en `Cinema.smali` y `Panels.java`**
  - Confirmado en `ui/com/xupertv/plus/tv/Cinema.smali` (`handle(KeyEvent)`): `Panels.key(Cinema, KeyEvent)` se ejecuta primero antes de cualquier tecla original, y `KEYCODE_MENU` solo alterna vista clásica cuando `getPlayer() == null`.
  - Confirmadas firmas reales y no privadas:
    - `Cinema`: `guide:Lcom/xupertv/plus/tv/Guide;`, `rd:Ljava/util/ArrayList;`, `indexed:Ljava/util/List;`.
    - `NativeTvController`: `getEpisodes()Ljava/util/List;`, `play(Lcom/xupertv/plus/tv/TvItem;ZZ)V`, `getNextSeconds()I`, `lastLiveChannel()Lcom/xupertv/plus/tv/TvItem;`, `recentLiveChannels()Ljava/util/List;`, `favorites(Ljava/lang/String;)Ljava/util/List;`, `setNotice(Ljava/lang/String;)V`.
    - `TvItem`: `getKind()`, `getKey()`, `getName()`, `getId()`, `getSeriesId()`, `getEpisode()Z`, `getSeason()I`, `getNumber()I`.
    - `MainActivity`: `qualityHeight:I`.
- [x] **1.2. Exponer firmas verificadas en `src/Api.java`**
  - Declaradas únicamente las firmas verificadas en `src/Api.java`.
- [x] **1.3. Crear módulo puro y testeable `src/PlayerControls.java`**
  - Implementado `src/PlayerControls.java` con lógica pura para zapping circular deduplicado, *debounce*, consulta de programa actual en `Guide.slots`, etiquetas/transiciones del menú rápido (`Calidad: Auto/720p`, `Vídeo: Fluido/VLC`) y resolución/aviso de siguiente episodio.
  - Registrado `PlayerControls*.class` en `build.sh` (`d8`) y cubierto con pruebas unitarias en `tests/unit_perf.py`.

---

## Fase 2 — Zapping rápido en TV en vivo + mini-banner EPG (`src/Panels.java`) ✅ Completado

- [x] **2.1. Construir lista de canales para zapping**
  - Implementado `ensureZapChannels(...)` en `src/Panels.java` reutilizando `PlayerControls.mergeZapChannels(...)` sobre `v.indexed`, `v.rd`, `favorites("live")` y `recentLiveChannels()` sin duplicados por clave y limpiando la lista al salir de reproducción.
- [x] **2.2. Capturar teclas de zapping sin salir del video**
  - Mapeados `KEYCODE_CHANNEL_UP` (166) y `KEYCODE_CHANNEL_DOWN` (167) en reproducción de TV en vivo (no Multivista) y `KEYCODE_DPAD_UP` / `KEYCODE_DPAD_DOWN` cuando el HUD está oculto (`!p.hud`), con *debounce* de 250 ms (`PlayerControls.allowZap(...)`) y sintonización directa mediante `c.play(nextCh, false, false)`.
- [x] **2.3. Mini-banner temporal con información EPG**
  - Implementados `refreshZapBanner(...)` y `drawZapBanner(...)` en `src/Panels.java` mostrando durante 3.5 s el distintivo `EN VIVO`, nombre del canal, posición (`idx / total`), programa actual y horario desde `v.guide` (`Guide.Show`) sin asignaciones en `onDraw`.
  - Cubierto con pruebas unitarias en `tests/unit_perf.py` (zapping circular, EPG, *debounce* y no interferencia con VOD).

---

## Fase 3 — Menú rápido dentro del reproductor (`src/Panels.java`) ✅ Completado

- [x] **3.1. Ampliar el HUD del reproductor individual (abierto con `Menú` o `Info`)**
  - Ampliado el HUD en `src/Panels.java` con distribución dinámica en 1280×720 (`x=76..1204`) conservando `Pausar/Reanudar`, `Audio`, `Subtítulos` y añadiendo:
    - **Calidad (`Auto` / `720p`):** `togglePlaybackQuality(...)` actualiza `host.qualityHeight`, notifica al usuario y despacha `native-quality` en hilo secundario.
    - **Vídeo (`Fluido` / `VLC`):** `toggleVideoEngine(...)` guarda `renderMode` en `NativeTvController`, preserva la posición actual (`PlayerFix.fallbackPosition(slot)`) en `slot.input`, alterna `slot.software` y reinicia limpiamente `slot.start()` en `host.ui` (reutilizando `PlayerFix.releaseVlc(...)`).
  - Expuestas `software:Z` y `start()V` en `src/Api.java`.
- [x] **3.2. Protecciones de estabilidad y rendimiento**
  - Añadido bloqueo `engineSwitching` + enfriamiento de `1200 ms` (`lastSwitchAt`) contra dobles reinicios del motor.
  - Ampliado `hudState(c)` con `currentQualityHeight(c)` y `currentRenderMode(c)` para invalidación estrictamente bajo demanda.
  - Cubierto con pruebas unitarias en `tests/unit_perf.py`.

---

## Fase 4 — Botón «Siguiente episodio» y aviso en series (`src/Panels.java`) ✅ Completado

- [x] **4.1. Detección de siguiente episodio**
  - Implementado `currentNextEpisode(c)` en `src/Panels.java` apoyado en `PlayerControls.nextEpisode(cur, c.getEpisodes())`; cuando existe siguiente capítulo, el HUD individual muestra automáticamente el 6.º botón **«Siguiente ep.»** (`ACT_NEXT_EPISODE`) que lanza `c.play(nextEp, false, false)` y cierra el HUD.
- [x] **4.2. Aviso discreto al acercarse el final del episodio**
  - Evaluado en `sync()` mediante `PlayerControls.shouldShowNextPrompt(...)` (últimos 45 s en episodios `>= 300 s`, en estado `"playing"`, HUD oculto y sin solaparse con `c.getNextSeconds() > 0`).
  - Dibujado en `drawNextPrompt(v)` en la esquina inferior derecha (`768, 556, 448×112`) sin asignaciones en `onDraw`, respondiendo a `OK` para reproducir y `Atrás` para ocultar recordando `dismissedNextKey`.
  - Cubierto con pruebas unitarias en `tests/unit_perf.py`.

---

## Fase 5 — Pruebas automatizadas, compilación `2.2p5` y verificación en Fire TV ✅ Completado

- [x] **5.1. Ampliar pruebas automatizadas**
  - Añadidas pruebas unitarias en `tests/unit_perf.py` cubriendo `PlayerControls`, zapping circular + *debounce* + EPG, menú rápido (`Calidad: Auto/720p`, `Vídeo: Fluido/VLC` en caliente y *cooldown*), botón «Siguiente ep.» + aviso discreto + descarte con `Atrás`, además de verificación de bytecode (`javap`) sin asignaciones en `drawZapBanner` y `drawNextPrompt`.
  - Verificados `tests/check.py` (134 referencias DEX), `tests/navigation.py`, `tests/unit_perf.py` y `scripts/check_rd_streams.py`: **OK**.
- [x] **5.2. Compilar y firmar APK de pruebas (`2.2p5`, `versionCode 24`)**
  - Generado y firmado `build/Xuper-FF-2.2p5-FireTV-pruebas.apk` (`com.xupertv.ffpr.tv`, `2.2p5`, `versionCode 24`, SHA-256 `e0af9d4579eaf96d39ed48c713ea3f2155b8b6b0c929c715df4f6dcec264f7c8`) con `keystore-pruebas.jks`.
  - Verificados `apksigner verify` (v2/v3), `zipalign -c` y `aapt2 dump badging`: **OK**.
- [x] **5.3. Validación en Fire TV físico (`10.0.0.56:5555`, modelo `AFTSSS`)**
  - Actualización en sitio con `adb install -r` sin desinstalar ni borrar datos (`Success`).
  - **Zapping en TV en vivo (`CH+`, `↑`, `CH-`):** transiciones limpias `1/169 A7 TV` → `2/169 Adoram TV` → `3/169 Aguila TV` → `2/169 Adoram TV` con mini-banner EPG limpio (`c.setChrome(false)`) y **0 errores** en Logcat.
  - **Menú rápido en película (*El Grinch*):** HUD de 5 botones alineado en 1280×720; alternancia `Calidad: Auto ↔ 720p` y cambio en caliente `ExoPlayer → LibVLC → ExoPlayer` (`VLC=15`, `EXO=2`) con **0 errores** de superficie/MediaCodec.
  - **Siguiente episodio en series (*Ley y orden: Unidad de Víctimas Especiales*):** HUD de 6 botones con **«Siguiente ep.»** cambiando directamente de `T1_1` a `T1_2` con **0 errores**.
  - Limpieza final: eliminado `/data/local/tmp/scr.png` y detenida la app con `am force-stop com.xupertv.ffpr.tv`.
