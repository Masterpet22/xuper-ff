# XUPER FF 2.2 para Fire TV

Edición experimental ARMv7 basada en la versión 2.1 de este repositorio y en XUPER-TV 0.4.5 de MiguelMfb.

## Instalación

Descarga el APK de [Releases](../../releases). La compilación 20 usa el identificador `com.xupertv.ff22.tv` y una firma nueva. Se instala en paralelo a la versión 2.1 y a la primera prueba de 2.2. Conserva la instalación anterior hasta comprobar el funcionamiento. No se migran automáticamente perfiles, historial ni archivos locales.

## Mando y pantallas

- La flecha izquierda abre el menú lateral desde el primer elemento. En una ficha, Más opciones ofrece tráiler cuando existe, descarga para películas o episodio aleatorio para series.
- En Más están Deportes, Fútbol, Multivista, Grabaciones, Descargas y Episodio al azar. En Deportes, sube desde el primer resultado para cambiar de filtro. Fútbol depende de las etiquetas del proveedor.
- Durante la reproducción pulsa Menú para pausar, elegir audio o abrir subtítulos. En Multivista permite cambiar el audio o intercambiar señales. Fuera del reproductor, Menú alterna la vista FF y la clásica.
- Ajustes incluye el modo ligero, reproducción y acceso a los controles parentales. El modo ligero usa una sola miniatura. El servidor y el formato de vídeo condicionan la vista previa.
- Abre **Más opciones → Información TMDB** en la ficha de una película o serie para consultar sinopsis, reparto, valoración, géneros, fechas y datos de temporadas y episodios. Las compilaciones con credencial integrada funcionan desde la primera consulta. **Ajustes → TMDB** permite usar una credencial propia, compartida entre todos los perfiles. El logotipo y el aviso de TMDB aparecen en **Ajustes → Licencias**. [Configuración de la API](https://developer.themoviedb.org/docs/authentication-application)
- La interfaz FF se aplica al modo televisor. Los formularios nativos, la autenticación, el PIN, la selección de pistas y las superficies de vídeo conservan componentes de la base. No se ha validado en un Fire TV físico.

## Código y compilación

Este repositorio contiene las modificaciones de XUPER FF. El motor y las bibliotecas originales proceden del APK 2.1 verificado. No se dispone del proyecto Kotlin original completo. El código recuperado de las versiones anteriores está en Smali y los paneles de esta revisión están en Java.

| Ruta | Contenido |
| --- | --- |
| src/Panels.java | Ajustes, acciones de fichas, deportes, descargas, reproducción, búsqueda rápida y Multivista |
| src/FastTV.java, src/Timeline.java | Diálogo de reanudación, avance progresivo, Ir al minuto y soporte de teclas multimedia |
| src/Guide.java, src/FilmStrip.java | Guía EPG de RD con caché HTTP 304/streaming y miniaturas FFmpegKit con caché LRU y cortocircuito |
| src/Feeds.java | Integración de canales RD con refresco `iptv-org`, *backoff* y caché en disco |
| src/SearchHistory.java, src/Backup.java | Historial de búsquedas recientes y exportación/importación JSON entre versiones |
| src/Api.java, src/FFmpeg*.java | Declaraciones para compilar contra las clases existentes. Se excluyen del DEX final |
| src/Tmdb.java | Consulta y caché de metadatos de películas y series |
| src/ffTitles.smali | Consulta paginada al índice local |
| ui/ | `Cinema` y sus clases auxiliares en Smali |
| channels/rd/channels.json | Catálogo declarativo de los 169 canales de República Dominicana |
| scripts/ | Generador de `rd/Data.java` (`gen_rd_data.py`) y auditor de streams (`check_rd_streams.py`) |
| tests/ | Verificación DEX (`check.py`), navegación (`navigation.py`) y suite unitaria/rendimiento (`unit_perf.py`) |
| docs/ | Documentación interna, planes de desarrollo y reglas de compilación (no entra en el APK) |

Logotipo de TMDB de Travis Bell, distribuido bajo CC BY-SA 4.0. [Logotipo y licencia](https://commons.wikimedia.org/wiki/File:Tmdb.new.logo.svg)

Para compilar en Linux usa Java 21, Python 3, curl, Apktool 2.11.1, ECJ 3.39.0, Android SDK 36 y Build Tools 36.0.0. Configura estas rutas locales antes de ejecutar el script.

```bash
export PATH="$ANDROID_HOME/build-tools/36.0.0:$PATH"
export ANDROID_JAR="$ANDROID_HOME/platforms/android-36/android.jar"
export APKTOOL="$HOME/tools/apktool.jar"
export ECJ="$HOME/tools/ecj.jar"
# Canal oficial (por defecto) o pruebas en paralelo:
export BUILD_FLAVOR="pruebas"   # oficial | pruebas
bash build.sh
```

El script descarga la base de GitHub si falta, verifica su SHA-256, genera `rd/Data.java`, ejecuta las pruebas (`check.py`, `navigation.py`, `unit_perf.py`) y genera `build/aligned.apk`. Para obtener un APK instalable define además `KEYSTORE` y `PASSWORD_FILE` (y opcionalmente `KEY_ALIAS` y `KEY_PASSWORD_FILE`) con rutas absolutas fuera del repositorio. Consulta [docs/reglas_de_compilación.md](docs/reglas_de_compilación.md) para el manejo de canales Oficial y Pruebas.

El empaquetado de TMDB lee `~/.keys/xuper-ff/tmdb-read-access.token` si está disponible. Se puede indicar otro archivo privado con `TMDB_TOKEN_FILE`. En el workflow oficial se admite el secreto `TMDB_READ_ACCESS_TOKEN`. La credencial incluida se puede extraer del APK.

## Verificación pendiente en dispositivo

Probar las rutas del mando, abrir y cerrar el PIN, reproducir una película y una serie, avanzar a 1 h 55 min, comprobar la guía, alternar las dos señales y medir el tiempo de carga en el televisor. El rendimiento depende del dispositivo, del catálogo y de cada señal.
