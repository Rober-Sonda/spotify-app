# Mi Spotify App

Una aplicación de cliente de Spotify construida con Flutter.

## Características

-   Navegación por la biblioteca de música.
-   Reproducción de canciones.
-   Control de reproducción.
-   Cambio de dispositivo de audio.

### Cambio de Dispositivo de Audio

Esta funcionalidad permite a los usuarios ver una lista de sus dispositivos de audio disponibles (por ejemplo, altavoces, TV, ordenador) y transferir la reproducción de audio a cualquiera de ellos con un solo toque.

La lista de dispositivos se muestra en un `ModalBottomSheet` que se activa desde la pantalla del reproductor. La gestión del estado se realiza a través de un `MusicPlayerService` que utiliza el patrón `ChangeNotifier` y `Provider` para comunicar los cambios a la interfaz de usuario.

## Estructura del Proyecto

-   `lib/models`: Contiene las clases de modelo de datos (ej. `AudioDevice`).
-   `lib/services`: Contiene la lógica de negocio y la comunicación con APIs (ej. `MusicPlayerService`).
-   `lib/ui`: Contiene los widgets y pantallas de la interfaz de usuario.
-   `lib/main.dart`: El punto de entrada de la aplicación.

## Cómo empezar

1.  Clona el repositorio.
2.  Asegúrate de tener Flutter instalado.
3.  Ejecuta `flutter pub get` para instalar las dependencias.
4.  Ejecuta `flutter run` para iniciar la aplicación.
