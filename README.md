# Mi Spotify App

Un cliente de Spotify moderno y funcional construido con Flutter. Esta aplicación permite a los usuarios interactuar con su biblioteca de Spotify, buscar música y controlar la reproducción en diferentes dispositivos, utilizando la [API Web de Spotify](https://developer.spotify.com/documentation/web-api/).

## Tabla de Contenidos

-   [Características Clave](#características-clave)
-   [Capturas de Pantalla](#capturas-de-pantalla)
-   [Arquitectura y Tecnologías](#arquitectura-y-tecnologías)
-   [Estructura del Proyecto](#estructura-del-proyecto)
-   [Guía de Inicio Rápido](#guía-de-inicio-rápido)
    -   [Prerrequisitos](#prerrequisitos)
    -   [Configuración de la App de Spotify](#configuración-de-la-app-de-spotify)
    -   [Configuración del Entorno Local](#configuración-del-entorno-local)
    -   [Configuración Nativa (Android & iOS)](#configuración-nativa-android--ios)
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
-   **Gestión de Secretos**: [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) para cargar variables de entorno desde un archivo `.env`.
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
-   `.env`: **(Archivo local, no versionado)** Contiene las credenciales de la API.
-   `.env.example`: Plantilla para el archivo `.env`.

## Guía de Inicio Rápido

Sigue estos pasos para configurar y ejecutar el proyecto en tu máquina local.

### Prerrequisitos

-   [Git](https://git-scm.com/) instalado.
-   [Flutter SDK](https://flutter.dev/docs/get-started/install) (versión 3.x.x o superior) instalado y configurado en tu `PATH`.
-   Una cuenta de Spotify (se recomienda Premium para un acceso completo a la API).
-   Un editor de código como [VS Code](https://code.visualstudio.com/) con la extensión de Flutter.

### Configuración de la App de Spotify

1.  Ve al [Dashboard de Desarrolladores de Spotify](https://developer.spotify.com/dashboard) y haz clic en "Create App".
2.  Copia tu `Client ID` y `Client Secret`. Los necesitarás más adelante.
3.  Ve a "Edit Settings" y en el campo `Redirect URIs`, añade la siguiente URL: `mi.spotify.app://callback`. Este es un esquema de URL personalizado que permitirá a Spotify redirigir al usuario de vuelta a tu aplicación después de iniciar sesión.

### Configuración del Entorno Local

1.  **Clona el repositorio:**
    ```sh
    git clone https://github.com/tu-usuario/mi_spotify_app.git
    cd mi_spotify_app
    ```

2.  **Configura las credenciales:**
    -   En la raíz del proyecto, crea una copia del archivo `.env.example` y renómbrala a `.env`.
    -   Abre el archivo `.env` y reemplaza los placeholders con tus credenciales de Spotify:
        ```
        SPOTIFY_CLIENT_ID="TU_CLIENT_ID_DE_SPOTIFY"
        SPOTIFY_CLIENT_SECRET="TU_CLIENT_SECRET_DE_SPOTIFY"
        SPOTIFY_REDIRECT_URI="mi.spotify.app://callback"
        ```
    -   **Importante**: El archivo `.env` está incluido en `.gitignore` para evitar exponer tus credenciales. Nunca compartas este archivo.

### Configuración Nativa (Android & iOS)

Para que la redirección de la autenticación de Spotify funcione, necesitas realizar una configuración específica en las plataformas nativas.

#### Android

1.  Abre el archivo `android/app/src/main/AndroidManifest.xml`.
2.  Dentro de la etiqueta `<activity>` principal (la que tiene el `android.intent.action.MAIN`), añade el siguiente `<intent-filter>` para registrar el esquema de URL personalizado. Esto permite que la app responda cuando Spotify redirige a `mi.spotify.app://callback`.

    ```xml
    <!-- android/app/src/main/AndroidManifest.xml -->
    <activity ...>
        <!-- ... otros intent-filter ... -->
        <intent-filter>
            <action android:name="android.intent.action.VIEW" />
            <category android:name="android.intent.category.DEFAULT" />
            <category android:name="android.intent.category.BROWSABLE" />
            <data android:scheme="mi.spotify.app" android:host="callback" />
        </intent-filter>
    </activity>
    ```

#### iOS

1.  Abre el proyecto de iOS en Xcode (`ios/Runner.xcworkspace`).
2.  Selecciona `Runner` en el navegador de proyectos, luego ve a la pestaña `Info`.
3.  Expande la sección `URL Types` y haz clic en el botón `+` para añadir un nuevo tipo de URL.
4.  En el campo `URL Schemes`, introduce `mi.spotify.app`. El campo `Identifier` puede dejarse en blanco o puedes usar el identificador de tu bundle (ej. `com.example.miSpotifyApp`).

    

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
