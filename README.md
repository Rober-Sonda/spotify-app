# Mi Spotify App

Un cliente de Spotify moderno y funcional construido con Flutter. Esta aplicación permite a los usuarios interactuar con su biblioteca de Spotify, buscar música y controlar la reproducción en diferentes dispositivos, utilizando la [API Web de Spotify](https://developer.spotify.com/documentation/web-api/).

## Tabla de Contenidos

-   [Características Clave](#características-clave)
-   [Capturas de Pantalla](#capturas-de-pantalla)
-   [Arquitectura y Tecnologías](#arquitectura-y-tecnologías)
-   [Estructura del Proyecto](#estructura-del-proyecto)
-   [Guía de Inicio Rápido](#guía-de-inicio-rápido)
    -   [Prerrequisitos](#prerrequisitos)
    -   [Configuración del Entorno](#configuración-del-entorno)
    -   [Instalación y Ejecución](#instalación-y-ejecución)
-   [Guía de Contribución](#guía-de-contribución)
-   [Licencia](#licencia)

## Características Clave

-   **Autenticación Segura (OAuth 2.0)**: Inicio de sesión con tu cuenta de Spotify a través del flujo de autorización estándar de la industria para una conexión segura.
-   **Biblioteca Musical Personal**: Explora tus playlists, álbumes guardados, artistas seguidos y canciones que te gustan.
-   **Búsqueda Global**: Un potente motor de búsqueda para encontrar canciones, artistas y álbumes en todo el catálogo de Spotify.
-   **Reproductor de Música Avanzado**: Controles de reproducción completos (play/pausa, siguiente/anterior), barra de progreso interactiva, modo aleatorio y repetición (canción/cola).
-   **Gestión de Cola de Reproducción**: Visualiza las próximas canciones y modifica la cola según tus preferencias.
-   **Control Multi-dispositivo**: Transfiere la reproducción de forma fluida entre tus dispositivos compatibles con Spotify Connect (altavoces, TV, ordenador) a través de un `ModalBottomSheet` intuitivo.

## Capturas de Pantalla

*Para mostrar el aspecto de la aplicación, reemplaza las URLs de abajo con enlaces a tus propias capturas de pantalla.*

| Pantalla Principal                               | Pantalla del Reproductor                         | Selección de Dispositivo                         |
| ------------------------------------------------ | ------------------------------------------------ | ------------------------------------------------ |
| ![Pantalla Principal](URL_DE_LA_IMAGEN_AQUI)     | ![Pantalla del Reproductor](URL_DE_LA_IMAGEN_AQUI) | ![Selección de Dispositivo](URL_DE_LA_IMAGEN_AQUI) |

## Arquitectura y Tecnologías

-   **Framework**: [Flutter](https://flutter.dev/) (v3.x.x)
-   **Lenguaje**: [Dart](https://dart.dev/) (v3.x.x)
-   **Arquitectura**: Arquitectura Limpia (Capas de UI, Lógica de Negocio y Datos).
-   **Gestión de Estado**: [Provider](https://pub.dev/packages/provider) para una gestión de estado reactiva y eficiente, utilizando `ChangeNotifier`.
-   **Cliente HTTP**: [dio](https://pub.dev/packages/dio) para realizar peticiones a la API de Spotify, con manejo de interceptores para la autenticación.
-   **API**: [Spotify Web API](https://developer.spotify.com/documentation/web-api/) para todas las interacciones con los datos de Spotify.

## Estructura del Proyecto

El proyecto está organizado siguiendo los principios de la Arquitectura Limpia para promover la escalabilidad, el mantenimiento y la testeabilidad.

-   `lib/main.dart`: Punto de entrada de la aplicación. Inicializa los servicios y configura los `Providers` globales.
-   `lib/models/`: Clases de modelo de datos (ej. `Track`, `Album`, `AudioDevice`) que representan las entidades de la API de Spotify. Incluye métodos `fromJson` para el parsing de JSON.
-   `lib/services/`: Lógica de negocio y comunicación con servicios externos.
    -   `spotify_service.dart`: Gestiona la autenticación (tokens) y encapsula las llamadas a la API de Spotify.
    -   `music_player_service.dart`: Un `ChangeNotifier` que gestiona el estado del reproductor de música y notifica a la UI sobre los cambios.
-   `lib/ui/`: Capa de presentación que contiene todos los elementos visuales.
    -   `screens/`: Widgets que representan una pantalla completa (ej. `home_screen.dart`, `player_screen.dart`).
    -   `widgets/`: Widgets reutilizables y componentes de UI más pequeños (ej. `track_tile.dart`, `playback_controls.dart`).
-   `lib/utils/`: Clases de utilidad, constantes, extensiones y helpers que se usan en toda la aplicación.
-   `lib/config.dart`: **(Archivo local, no versionado)** Contiene las credenciales de la API.

## Guía de Inicio Rápido

Sigue estos pasos para configurar y ejecutar el proyecto en tu máquina local.

### Prerrequisitos

-   [Git](https://git-scm.com/) instalado.
-   [Flutter SDK](https://flutter.dev/docs/get-started/install) (versión 3.x.x o superior) instalado y configurado en tu `PATH`.
-   Una cuenta de Spotify (se recomienda Premium para un acceso completo a la API).
-   Un editor de código como [VS Code](https://code.visualstudio.com/) con la extensión de Flutter.

### Configuración del Entorno

1.  **Clona el repositorio:**
    ```sh
    git clone https://github.com/tu-usuario/mi_spotify_app.git
    cd mi_spotify_app
    ```

2.  **Crea y configura tu aplicación de Spotify:**
    -   Ve al [Dashboard de Desarrolladores de Spotify](https://developer.spotify.com/dashboard) y haz clic en "Create App".
    -   Copia tu `Client ID` y `Client Secret`.
    -   Ve a "Edit Settings" y en el campo `Redirect URIs`, añade la siguiente URL: `http://localhost:8888/callback`.

3.  **Configura las credenciales en el proyecto:**
    -   Crea un nuevo archivo en `lib/config.dart`.
    -   Pega el siguiente código y reemplaza los placeholders con tus credenciales:
        ```dart
        // filepath: lib/config.dart
        const String spotifyClientId = 'TU_CLIENT_ID_DE_SPOTIFY';
        const String spotifyClientSecret = 'TU_CLIENT_SECRET_DE_SPOTIFY';
        const String spotifyRedirectUri = 'http://localhost:8888/callback';
        ```
    -   **Importante**: Para evitar exponer tus credenciales, asegúrate de que el archivo `lib/config.dart` esté incluido en tu `.gitignore`. Si el archivo `.gitignore` no lo incluye, añade la siguiente línea:
        ```
        /lib/config.dart
        ```

### Instalación y Ejecución

1.  **Instala las dependencias del proyecto:**
    *Este comando descarga todos los paquetes de Dart/Flutter necesarios definidos en `pubspec.yaml`.*
    ```sh
    flutter pub get
    ```

2.  **Ejecuta la aplicación:**
    *Este comando compila y lanza la aplicación en un emulador, simulador o dispositivo físico conectado.*
    ```sh
    flutter run
    ```

## Guía de Contribución

Las contribuciones son una parte fundamental del open source. Cualquier contribución que hagas será **muy apreciada**.

1.  Haz un **Fork** del proyecto.
2.  Crea tu **rama de funcionalidad** (`git checkout -b feature/AmazingFeature`).
3.  Haz **Commit** de tus cambios (`git commit -m 'Add some AmazingFeature'`).
4.  Haz **Push** a la rama (`git push origin feature/AmazingFeature`).
5.  Abre un **Pull Request**.

## Licencia

Distribuido bajo la Licencia MIT. Consulta el archivo `LICENSE` para más información. Si el archivo no existe, puedes crearlo con el texto estándar de la licencia MIT.
