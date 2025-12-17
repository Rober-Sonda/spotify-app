ARQUITECTURA Y FLUJO DE DATOS DE LA APLICACIÓN
----------------------------------------------------------------

Este documento ofrece una explicación detallada de la arquitectura del proyecto, el propósito de cada componente clave y cómo interactúan entre sí para que cualquier desarrollador pueda entender el sistema rápidamente.

----------------------------------------------------------------
1- FILOSOFÍA DE DISEÑO
----------------------------------------------------------------

La aplicación sigue una arquitectura por capas para separar responsabilidades, lo que facilita el mantenimiento, la depuración y la escalabilidad.

- Capa de Servicios (Lógica y Datos)
  Se comunica con el mundo exterior, como la API de Spotify y la red local. Es la única que realiza operaciones de red.

- Capa de Modelo (Estructura de Datos)
  Define la forma de los datos que usamos en la app. Son clases simples que actúan como plantillas.

- Capa de Presentación (UI)
  Dibuja la interfaz y maneja la interacción del usuario. Reacciona a los cambios de estado para redibujarse.

----------------------------------------------------------------
2- COMPONENTES PRINCIPALES POR CAPA
----------------------------------------------------------------

2-1- Capa de Servicios

---
Clase `spotify_player_service.dart`
- Clase: `SpotifyPlayerService`
- Función: Actúa como un cliente dedicado y exclusivo para la API Web de Spotify. Es el único lugar en la aplicación que sabe cómo hablar con Spotify.
- Responsabilidades:
  - Gestionar el token de acceso para autenticar todas las peticiones.
  - Obtener la lista de dispositivos compatibles con Spotify Connect (`getDevices`).
  - Transferir la reproducción entre dispositivos (`transferPlayback`).
  - Obtener playlists y canciones (`getPlaylists`, `getPlaylistTracks`).
  - Controlar el reproductor: play, pausa, siguiente, anterior.
- Razón de su existencia: Abstrae por completo la complejidad de la API de Spotify. La `PlayerPage` no necesita construir URLs o manejar cabeceras HTTP, simplemente llama a métodos con nombres claros como `_player.getDevices()`.

---
Clase `device_discovery_service.dart`
- Clase: `DeviceDiscoveryService`
- Función: Escanea activamente la red local (WiFi) para descubrir dispositivos multimedia, independientemente de si son compatibles con Spotify o no.
- Responsabilidades:
  - Descubrimiento mDNS: Busca servicios específicos como `_spotify-connect._tcp` (Spotify), `_googlecast._tcp` (Chromecast) y `_airplay._tcp` (Apple).
  - Descubrimiento SSDP-UPnP: Realiza una búsqueda más genérica en la red, utilizada por Smart TVs y otros sistemas de sonido.
  - Combinación de resultados: El método `scanAll()` ejecuta ambos tipos de escaneo y unifica los resultados.
- Razón de su existencia: Encapsula la lógica de red de bajo nivel. La `PlayerPage` no tiene que lidiar con `RawDatagramSocket` o `multicast_dns`.

2-2- Capa de Modelo

---
Clase `UnifiedDevice` (en `player_page.dart`)
- Función: Es un modelo de datos unificado que representa a cualquier dispositivo, sin importar su origen.
- Razón de su existencia: Es la clave para poder mostrar dispositivos de Spotify y dispositivos de la red en una sola lista (`_allDevices`). Permite a la `PlayerPage` manejar una lista homogénea.
- Propiedades Clave:
  - `spotifyId`: Si no es nulo, es un dispositivo oficial de Spotify Connect.
  - `address`: Si no es nulo, es un dispositivo de la red local.
  - `isActive`: Un flag de estado para la UI, que indica si el dispositivo está actualmente reproduciendo música.

---
Clase `NetworkDevice` (en `device_discovery_service.dart`)
- Función: Modela la información "cruda" de un dispositivo descubierto en la red local.
- Razón de su existencia: Sirve como un modelo de datos intermedio y técnico para el `DeviceDiscoveryService`. Contiene detalles como hostname, IPv4 e IPv6, necesarios durante el proceso de descubrimiento.

2-3- Capa de Presentación (UI)

---
Clase `player_page.dart`
- Clase: `PlayerPage` y `_PlayerPageState`
- Función: Es la pantalla principal y el "controlador" central de la aplicación. Orquesta la obtención de datos, gestiona el estado de la UI y responde a las interacciones del usuario.
- Responsabilidades:
  - Gestión de Estado: Utiliza `setState` para gestionar variables (`_allDevices`, `_currentTrack`) y flags de carga (`_loading...`). Cada llamada a `setState` provoca que la UI se redibuje con los datos más recientes.
  - Orquestación de Datos: En `_loadAllDevices`, llama a los servicios, procesa los resultados, elimina duplicados y los convierte en una lista de `UnifiedDevice`.
  - Construcción de UI: El método `build` y sus ayudantes (`_buildUnifiedDevicesTab`) dibujan la pantalla basándose en el estado actual.
  - Manejo de Interacciones: Conecta los botones (`onPressed`) y los taps en las listas (`onTap`) a las funciones lógicas (`_playTrack`, `_transferPlayback`).

---
Clase `search_results_page.dart`
- Clase: `SearchResultsPage`
- Función: Es una pantalla dedicada a mostrar los resultados de una búsqueda de canciones o álbumes.
- Razón de su existencia: Separa la funcionalidad de búsqueda de la pantalla principal, siguiendo el principio de responsabilidad única.
- Relaciones:
  - Es creada y navegada desde: `PlayerPage`.
  - Recibe: Una instancia de `SpotifyPlayerService` para poder ejecutar la búsqueda y reproducir las canciones.

----------------------------------------------------------------
3- FLUJO DE TRABAJO DETALLADO - BÚSQUEDA DE DISPOSITIVOS
----------------------------------------------------------------

Este es el flujo de eventos cuando el usuario pulsa el botón "Buscar dispositivos en la red":

1- El usuario pulsa el botón en `PlayerPage`. Se llama a la función `_loadAllDevices()`.

2- `_PlayerPageState` actualiza su estado: `_loadingDevices` y `_loadingNetworkDevices` se ponen a `true` y la lista `_allDevices` se vacía. Llama a `setState()` para mostrar un indicador de progreso en la UI.

3- `_loadAllDevices` llama a `_player.getDevices()` del `SpotifyPlayerService`. Este servicio hace una petición HTTP a la API de Spotify.

4- Cuando la API responde, `_loadAllDevices` recibe la lista de dispositivos de Spotify Connect. Crea un `UnifiedDevice` por cada uno, lo añade a `_allDevices` y llama a `setState()`. La UI se actualiza inmediatamente para mostrar estos dispositivos.

5- Simultáneamente, `_loadAllDevices` llama a `discovery.scanAll()` del `DeviceDiscoveryService`. Este servicio empieza a escanear la red local (un proceso más lento).

6- Cuando `scanAll()` termina, devuelve una lista de `NetworkDevice`. `_loadAllDevices` itera sobre ellos, filtra los que ya existen como dispositivos de Spotify Connect y crea un `UnifiedDevice` para cada nuevo dispositivo.

7- Se llama a `setState()` por última vez. La UI se actualiza para añadir los dispositivos de red a la lista, debajo de los de Spotify Connect. El indicador de "Buscando en la red..." desaparece.

----------------------------------------------------------------
4- LIMITACIONES IMPORTANTES
----------------------------------------------------------------

- La reproducción en dispositivos de red que no son Spotify Connect (los de la sección "Otros dispositivos en la red") es una **simulación**.
- Razón: La API de Spotify **no proporciona una URL de streaming de audio** para las canciones. Sin esa URL, es imposible enviar el audio a un dispositivo genérico (como una TV con DLNA).
- Consecuencia: La función `playOnDevice` en `DeviceDiscoveryService` solo imprime en consola y devuelve `true` para simular el éxito, pero no reproduce música real. La única forma fiable de reproducir es a través de los dispositivos oficiales de **Spotify Connect**.
