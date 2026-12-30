# XUPER FF 2.2 para Fire TV

Edición experimental ARMv7 basada en la versión 2.1 de este repositorio y en XUPER-TV 0.4.5 de MiguelMfb.

## Instalación

Descarga el APK de [Releases](../../releases). La compilación 20 usa el identificador `com.xupertv.ff22.tv` y una firma nueva. Se instala en paralelo a la versión 2.1 y a la primera prueba de 2.2. Conserva la instalación anterior hasta comprobar el funcionamiento. No se migran automáticamente perfiles, historial ni archivos locales.

## Mando y pantallas

- La flecha izquierda abre el menú lateral desde el primer elemento. En una ficha, Más opciones ofrece tráiler cuando existe, descarga para películas o episodio aleatorio para series.
- En Más están Deportes, Fútbol, Multivista, Grabaciones, Descargas y Episodio al azar. En Deportes, sube desde el primer resultado para cambiar de filtro. Fútbol depende de las etiquetas del proveedor.
- Durante la reproducción pulsa Menú para pausar, elegir audio o abrir subtítulos. En Multivista permite cambiar el audio o intercambiar señales. Fuera del reproductor, Menú alterna la vista FF y la clásica.
- Ajustes incluye el modo ligero, reproducción y acceso a los controles parentales. El modo ligero usa una sola miniatura. El servidor y el formato de vídeo condicionan la vista previa.
- La interfaz FF se aplica al modo televisor. Los formularios nativos, la autenticación, el PIN, la selección de pistas y las superficies de vídeo conservan componentes de la base. No se ha validado en un Fire TV físico.

## Código y compilación

Este repositorio contiene las modificaciones de XUPER FF. El motor y las bibliotecas originales proceden del APK 2.1 verificado. No se dispone del proyecto Kotlin original completo. El código recuperado de las versiones anteriores está en Smali y los paneles de esta revisión están en Java.

| Ruta | Contenido |
| --- | --- |
| src/Panels.java | Ajustes, acciones de fichas, deportes, archivos, reproducción y Multivista |
| src/Api.java | Declaraciones para compilar contra las clases existentes. Se excluyen del DEX final |
| src/ffTitles.smali | Consulta paginada al índice local |
| ui/ | Cinema, FilmStrip y Guide con sus clases auxiliares |
| player/ | FastTV, la línea de tiempo y el panel de avance |
| channels/ | Integración de canales de República Dominicana |
| tests/ | Verificación de referencias y pruebas de funciones de navegación |

Para compilar en Linux usa Java 21, Python 3, curl, Apktool 2.11.1, ECJ 3.39.0, Android SDK 36 y Build Tools 36.0.0. Configura estas rutas locales antes de ejecutar el script.

```bash
export PATH="$ANDROID_HOME/build-tools/36.0.0:$PATH"
export ANDROID_JAR="$ANDROID_HOME/platforms/android-36/android.jar"
export APKTOOL="$HOME/tools/apktool.jar"
export ECJ="$HOME/tools/ecj.jar"
bash build.sh
```

El script descarga la base de GitHub si falta, verifica su SHA-256, ensambla los cambios y genera `build/aligned.apk`. Para obtener un APK instalable define además `KEYSTORE` y `PASSWORD_FILE` con rutas absolutas al almacén de claves y a un archivo de contraseña privado antes de compilar. La firma se comprueba con apksigner. Mantén esos archivos fuera del repositorio. Una firma diferente no actualiza una instalación existente con el mismo identificador.

## Verificación pendiente en dispositivo

Probar las rutas del mando, abrir y cerrar el PIN, reproducir una película y una serie, avanzar a 1 h 55 min, comprobar la guía, alternar las dos señales y medir el tiempo de carga en el televisor. El rendimiento depende del dispositivo, del catálogo y de cada señal.
