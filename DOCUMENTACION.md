EXPLICACIÓN DETALLADA DE LA ARQUITECTURA
----------------------------------------------------------------

Este documento desglosa qué hace cada clase en la aplicación, usando los nombres de archivo y clase específicos de tu proyecto para que puedas identificarlos directamente.

----------------------------------------------------------------

Capa de Servicios: El Origen de los Datos y la Lógica
-------------------------------------------------------
Esta capa es la base. Se encarga de comunicarse con APIs externas (Spotify) y de descubrir dispositivos en la red local.

Clase `spotify_player_service.dart` (Clase: `SpotifyPlayerService`)

- Función: Es el puente de comunicación principal con la API de Spotify. Se encarga de todas las operaciones relacionadas con la cuenta del usuario, la reproducción y los dispositivos oficiales de Spotify.
- Razón de su existencia: Centraliza toda la lógica de Spotify en un solo lugar. Evita que la `PlayerPage` tenga que hacer llamadas `http` directamente, manteniendo el código de la UI limpio y enfocado en presentar datos.
- Relaciones:
  - Es llamado por: `PlayerPage`. La página del reproductor usa una instancia de este servicio para obtener playlists, buscar dispositivos de Spotify Connect, transferir la reproducción, etc.
  - No llama a otras clases del proyecto. Su comunicación es hacia el exterior (la API de Spotify).

Clase `device_discovery_service.dart` (Clase: `DeviceDiscoveryService`)

- Función: Su única tarea es escanear la red local en busca de dispositivos multimedia que no son necesariamente de Spotify. Utiliza protocolos como mDNS (para encontrar servicios como `_spotify-connect`, `_googlecast`) y SSDP/UPnP (común en Smart TVs y altavoces).
- Razón de su existencia: Abstrae la complejidad del descubrimiento de redes. La `PlayerPage` no necesita saber sobre sockets, datagramas o protocolos de red; simplemente llama a `discovery.scanAll()` y espera una lista de dispositivos.
- Relaciones:
  - Es llamado por: `PlayerPage`. La página del reproductor lo usa para encontrar dispositivos adicionales en la red.
  - Utiliza: La clase `NetworkDevice` para modelar los dispositivos que encuentra.
  - No llama a otras clases del proyecto.

----------------------------------------------------------------

Capa de Modelo: La Estructura de los Datos
---------------------------------------------
Esta capa define cómo se ven los datos dentro de la aplicación.

Clase `UnifiedDevice` (definida en `player_page.dart`)

- Función: Es un "molde" unificado para cualquier dispositivo reproducible, ya sea uno oficial de Spotify Connect o uno encontrado en la red local.
- Razón de su existencia: Permite tratar a todos los dispositivos de manera similar en la lista de la UI, aunque internamente se manejen de forma diferente. Simplifica la gestión de la lista `_allDevices` en `PlayerPage`.
- Relaciones:
  - Es creada por: `PlayerPage`, dentro del método `_loadAllDevices`, a partir de los datos crudos que vienen de `SpotifyPlayerService` y `DeviceDiscoveryService`.
  - Es utilizada por: `PlayerPage` para construir la lista de dispositivos en `_buildUnifiedDevicesTab`.

Clase `NetworkDevice` (definida en `device_discovery_service.dart`)

- Función: Es el molde específico para un dispositivo encontrado en la red local a través de mDNS o SSDP. Contiene información como su nombre, tipo de protocolo y dirección de red.
- Razón de su existencia: Proporciona una estructura clara para los resultados del escaneo de red antes de que se conviertan en `UnifiedDevice`.
- Relaciones:
  - Es creada por: `DeviceDiscoveryService` durante los procesos de escaneo `_discoverMdns` y `_discoverSsdp`.
  - Es utilizada por: `PlayerPage` indirectamente, cuando los datos de `NetworkDevice` se usan para crear un `UnifiedDevice`.

----------------------------------------------------------------

Capa de Presentación (UI): La Cara de la App
------------------------------------------------
Lo que el usuario final ve y con lo que interactúa.

Clase `player_page.dart` (Clase: `PlayerPage` y `_PlayerPageState`)

- Función: Es el cerebro y el corazón de la aplicación. Es una pantalla `StatefulWidget` que gestiona el estado de casi todo: la canción actual, las listas de reproducción, las canciones de una playlist y, lo más importante, la lista completa de dispositivos.
- Razón de su existencia: Sirve como el controlador principal que orquesta las llamadas a los servicios, gestiona los estados de carga (`_loadingDevices`, etc.) y reconstruye la interfaz de usuario (`setState`) para reflejar los cambios.
- Relaciones:
  - Utiliza: `SpotifyPlayerService` y `DeviceDiscoveryService` para obtener todos sus datos.
  - Crea y gestiona: La lista de `UnifiedDevice`.
  - Construye: La interfaz de usuario completa, incluyendo los controles de reproducción, la barra de búsqueda y el `TabBar` con las diferentes listas.
  - Navega a: `SearchResultsPage` cuando el usuario realiza una búsqueda.

Clase `search_results_page.dart` (Clase: `SearchResultsPage`)

- Función: Muestra los resultados de una búsqueda realizada en la `PlayerPage`.
- Razón de su existencia: Separa la lógica y la UI de los resultados de búsqueda de la pantalla principal del reproductor, manteniendo el código más organizado.
- Relaciones:
  - Recibe: Una instancia de `SpotifyPlayerService` desde `PlayerPage` para poder realizar la búsqueda y reproducir las canciones resultantes.
  - Es llamada desde: `PlayerPage` cuando el usuario envía un término de búsqueda.
