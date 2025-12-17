import 'package:flutter/material.dart';
import 'package:mi_spotify_app/pages/search_results_page.dart';
import '../services/spotify_player_service.dart';
import '../services/device_discovery_service.dart';

class UnifiedDevice {
  final String name;
  final String type;
  final String? address;
  final String? spotifyId;
  final bool isActive;

  UnifiedDevice({
    required this.name,
    required this.type,
    this.address,
    this.spotifyId,
    this.isActive = false,
  });
}

class PlayerPage extends StatefulWidget {
  final String accessToken;
  final String refreshToken;

  const PlayerPage({
    super.key,
    required this.accessToken,
    required this.refreshToken,
  });

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final discovery = DeviceDiscoveryService();

  UnifiedDevice? _selectedDevice; // ⭐ Dispositivo red seleccionado

  late SpotifyPlayerService _player;

  Map<String, dynamic>? _currentTrack;

  List<dynamic> _playlists = [];
  List<dynamic> _tracks = [];
  List<UnifiedDevice> _allDevices = [];

  bool _loadingDevices = false;
  bool _loadingPlaylists = false;
  bool _loadingTracks = false;
  bool _loadingNetworkDevices = false;

  @override
  void initState() {
    super.initState();
    _player = SpotifyPlayerService(widget.accessToken);
    _updateCurrentlyPlaying();
    _loadPlaylists();
    // Iniciar la búsqueda de dispositivos al entrar en la página
    _loadAllDevices();
  }

  /// 🔹 CARGA COMBINADA DE DISPOSITIVOS DE FORMA PROGRESIVA
  Future<void> _loadAllDevices() async {
    setState(() {
      _loadingDevices = true;
      _loadingNetworkDevices = true;
      _allDevices = [];
    });

    // ==========================================================
    // 1️⃣ Spotify Connect (rápido)
    // ==========================================================
    try {
      final spotifyDevices = await _player.getDevices();
      if (!mounted) return;

      setState(() {
        for (var d in spotifyDevices) {
          _allDevices.add(
            UnifiedDevice(
              name: d["name"],
              type: "Spotify Connect",
              spotifyId: d["id"],
              isActive: d["is_active"] ?? false,
            ),
          );
        }
        _loadingDevices = false;
      });
    } catch (e) {
      print("‼️ ERROR Spotify Connect: $e");
      if (mounted) setState(() => _loadingDevices = false);
    }

    // ==========================================================
    // 2️⃣ Red local (mDNS + SSDP) — lento
    // ==========================================================
    try {
      final networkDevices = await discovery.scanAll();
      if (!mounted) return;

      final spotifyDeviceNames = _allDevices
          .where((d) => d.spotifyId != null)
          .map((d) => d.name.toLowerCase())
          .toList();

      setState(() {
        for (var n in networkDevices) {
          final address = n.hostname ?? n.ipv4 ?? n.ipv6;

          if (address == null) continue;

          final isSpotifyDuplicate = spotifyDeviceNames.contains(
            n.name.toLowerCase(),
          );

          final isNetworkDuplicate = _allDevices.any(
            (d) => d.address == address,
          );

          if (!isSpotifyDuplicate && !isNetworkDuplicate) {
            _allDevices.add(
              UnifiedDevice(
                name: n.name,
                type: n.type, // 👈 correcto, NO ipv4
                address: address,
                isActive: false,
              ),
            );
          }
        }
      });
    } catch (e) {
      print("Error escaneando red: $e");
    } finally {
      if (mounted) {
        setState(() {
          _loadingNetworkDevices = false;
        });
      }
    }
  }

  /// 🔹 TAB UNIFICADO (Spotify + red)
  Widget _buildUnifiedDevicesTab() {
    if (_loadingDevices && _allDevices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 10),
            Text(
              "Buscando dispositivos Spotify...",
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    if (_allDevices.isEmpty && !_loadingDevices && !_loadingNetworkDevices) {
      return Center(
        child: Text(
          "No se encontraron dispositivos",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    // Separamos los dispositivos para mayor claridad en la UI
    final spotifyConnectDevices = _allDevices
        .where((d) => d.spotifyId != null)
        .toList();
    final networkDevices = _allDevices
        .where((d) => d.spotifyId == null)
        .toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              // --- SECCIÓN DE SPOTIFY CONNECT (FIABLE) ---
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 0, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Spotify Connect",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh, color: Colors.white70),
                      onPressed: _loadAllDevices,
                      tooltip: "Refrescar lista de dispositivos",
                    ),
                  ],
                ),
              ),
              if (_loadingDevices)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              if (spotifyConnectDevices.isEmpty && !_loadingDevices)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Text(
                    "No se encontraron dispositivos de Spotify Connect. Asegúrate de que Spotify esté abierto en otro dispositivo.",
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ...spotifyConnectDevices.map((d) {
                return ListTile(
                  leading: Icon(Icons.cast_connected, color: Colors.green),
                  title: Text(
                    d.name,
                    style: TextStyle(
                      color: d.isActive ? Colors.green : Colors.white,
                      fontWeight: d.isActive
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    "Dispositivo de Spotify",
                    style: TextStyle(color: Colors.grey),
                  ),
                  onTap: () => _transferPlayback(d.spotifyId!),
                  trailing: d.isActive
                      ? Text("Activo", style: TextStyle(color: Colors.green))
                      : null,
                );
              }),

              // --- SECCIÓN DE DISPOSITIVOS DE RED (EXPERIMENTAL) ---
              if (networkDevices.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: Text(
                    "Otros dispositivos en la red",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ...networkDevices.map((d) {
                // Lógica de selección más estricta para evitar múltiples selecciones.
                final bool isSelected =
                    _selectedDevice != null &&
                    _selectedDevice!.name == d.name &&
                    _selectedDevice!.address == d.address;

                return ListTile(
                  leading: Icon(Icons.speaker, color: Colors.white54),
                  title: Text(
                    d.name,
                    style: TextStyle(
                      color: isSelected ? Colors.blueAccent : Colors.white,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(d.type, style: TextStyle(color: Colors.grey)),
                  onTap: () {
                    // Esta es la parte simulada. No puede reproducir Spotify.
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Este dispositivo no es compatible con Spotify Connect. La reproducción directa no es posible.",
                        ),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    setState(() {
                      // Al seleccionar un dispositivo de red, deseleccionamos el de Spotify.
                      _selectedDevice = d;
                      _allDevices = _allDevices.map((dev) {
                        return UnifiedDevice(
                          name: dev.name,
                          type: dev.type,
                          address: dev.address,
                          spotifyId: dev.spotifyId,
                          isActive: false, // Desactiva todos los de Spotify
                        );
                      }).toList();
                    });
                  },
                  trailing: isSelected
                      ? Icon(Icons.check, color: Colors.blueAccent)
                      : null,
                );
              }),
            ],
          ),
        ),
        if (_loadingNetworkDevices)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Text(
                  "Buscando en la red...",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _updateCurrentlyPlaying() async {
    try {
      final track = await _player.getCurrentlyPlaying();
      if (mounted) setState(() => _currentTrack = track);
    } catch (_) {}
  }

  /// 🔹 Transferir reproducción a un Spotify Connect
  Future<void> _transferPlayback(String deviceId) async {
    try {
      await _player.transferPlayback(deviceId);
      await Future.delayed(Duration(milliseconds: 600));

      _updateCurrentlyPlaying();

      setState(() {
        // Al transferir a un dispositivo Spotify, deseleccionamos cualquier dispositivo de red.
        _selectedDevice = null;
        _allDevices = _allDevices.map((d) {
          return UnifiedDevice(
            name: d.name,
            type: d.type,
            address: d.address,
            spotifyId: d.spotifyId,
            isActive: d.spotifyId == deviceId,
          );
        }).toList();
      });
    } catch (e) {
      print("Transfer error: $e");
    }
  }

  Future<void> _loadPlaylists() async {
    setState(() => _loadingPlaylists = true);
    try {
      _playlists = await _player.getPlaylists();
    } catch (_) {}
    setState(() => _loadingPlaylists = false);
  }

  Future<void> _loadTracks(String playlistId) async {
    setState(() => _loadingTracks = true);
    try {
      _tracks = await _player.getPlaylistTracks(playlistId);
    } catch (_) {}
    setState(() => _loadingTracks = false);
  }

  /// 🔹 Reproducir en dispositivo de red (Implementado)
  Future<void> _playOnNetworkDevice(String trackUri) async {
    if (_selectedDevice == null || _selectedDevice!.address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Por favor, selecciona un dispositivo de red primero."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final deviceName = _selectedDevice!.name;
    final deviceAddress = _selectedDevice!.address!;
    final deviceType = _selectedDevice!.type;

    print(
      "Iniciando reproducción de '$trackUri' en: $deviceName ($deviceAddress)",
    );

    try {
      // Aquí es donde llamarías a la lógica de reproducción real.
      // Lo simularemos con una llamada a un método en tu `DeviceDiscoveryService`.
      // Este método necesitaría la URI de la canción y la información del dispositivo.
      final success = await discovery.playOnDevice(
        deviceAddress,
        deviceType,
        trackUri,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Reproduciendo en '$deviceName'"),
            backgroundColor: Colors.blue,
          ),
        );
        // Pausar el reproductor de Spotify si estaba activo.
        // Lo envolvemos en un try-catch para ignorar el error si no hay un dispositivo activo.
        try {
          await _player.pause();
        } catch (e) {
          print(
            "No se pudo pausar el reproductor de Spotify (probablemente no estaba activo): $e",
          );
        }
      } else {
        throw Exception("No se pudo conectar con el dispositivo.");
      }
    } catch (e) {
      print("Error al reproducir en dispositivo de red: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al reproducir en '$deviceName'."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _playTrack(String uri) async {
    // Si hay un dispositivo de red seleccionado, intentar reproducir en él.
    if (_selectedDevice != null && _selectedDevice!.spotifyId == null) {
      await _playOnNetworkDevice(uri);
      return;
    }

    // Si no, usar el reproductor de Spotify.
    await _player.play(uri);
    await Future.delayed(Duration(milliseconds: 500));
    _updateCurrentlyPlaying();
  }

  Future<void> _play() async {
    await _player.play();
    _updateCurrentlyPlaying();
  }

  Future<void> _pause() async {
    await _player.pause();
    _updateCurrentlyPlaying();
  }

  Future<void> _nextTrack() async {
    try {
      await _player.next();
      await Future.delayed(Duration(milliseconds: 300));
      _updateCurrentlyPlaying();
    } catch (err) {
      print("ERROR NEXT: $err");
    }
  }

  Future<void> _previousTrack() async {
    try {
      await _player.previous();
      await Future.delayed(Duration(milliseconds: 300));
      _updateCurrentlyPlaying();
    } catch (err) {
      print("ERROR PREVIOUS: $err");
    }
  }

  Future<void> _logout() async {
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final track = _currentTrack?["item"];
    final trackName = track?["name"] ?? "Nada reproduciendo";
    final artistName = track?["artists"]?[0]?["name"] ?? "";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: TextField(
          style: TextStyle(color: Colors.white),
          cursorColor: Colors.green,
          decoration: InputDecoration(
            hintText: "Buscar álbum / track",
            hintStyle: TextStyle(color: Colors.white54),
            border: InputBorder.none,
          ),
          onSubmitted: (q) {
            if (q.trim().isEmpty) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SearchResultsPage(player: _player, query: q.trim()),
              ),
            );
          },
        ),
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: _logout)],
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          SizedBox(height: 20),
          Text(trackName, style: TextStyle(color: Colors.white, fontSize: 22)),
          Text(artistName, style: TextStyle(color: Colors.grey, fontSize: 18)),
          SizedBox(height: 20),

          // -----------------------
          // CONTROLES DE PLAYBACK
          // -----------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                color: Colors.white,
                icon: Icon(Icons.skip_previous),
                iconSize: 40,
                onPressed: _previousTrack,
              ),
              SizedBox(width: 20),
              IconButton(
                color: Colors.white,
                icon: Icon(Icons.play_arrow),
                iconSize: 50,
                onPressed: _play,
              ),
              SizedBox(width: 20),
              IconButton(
                color: Colors.white,
                icon: Icon(Icons.pause),
                iconSize: 50,
                onPressed: _pause,
              ),
              SizedBox(width: 20),
              IconButton(
                color: Colors.white,
                icon: Icon(Icons.skip_next),
                iconSize: 40,
                onPressed: _nextTrack,
              ),
            ],
          ),

          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadAllDevices,
            icon: Icon(Icons.cast),
            label: Text("Buscar dispositivos en la red"),
          ),

          // -----------------------
          // TABS
          // -----------------------
          Expanded(
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  TabBar(
                    labelColor: Colors.green,
                    unselectedLabelColor: Colors.white70,
                    tabs: [
                      Tab(text: "Dispositivos"),
                      Tab(text: "Playlists"),
                      Tab(text: "Tracks"),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildUnifiedDevicesTab(),
                        _buildPlaylistsTab(),
                        _buildTracksTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistsTab() {
    if (_loadingPlaylists) return Center(child: CircularProgressIndicator());
    return ListView.builder(
      itemCount: _playlists.length,
      itemBuilder: (_, i) {
        final p = _playlists[i];
        final image = (p["images"] != null && p["images"].isNotEmpty)
            ? p["images"][0]["url"]
            : null;

        return ListTile(
          leading: image != null
              ? Image.network(image, width: 55, height: 55)
              : Icon(Icons.music_note, color: Colors.white),
          title: Text(p["name"], style: TextStyle(color: Colors.white)),
          subtitle: Text(
            "${p["tracks"]["total"]} canciones",
            style: TextStyle(color: Colors.grey),
          ),
          onTap: () => _loadTracks(p["id"]),
        );
      },
    );
  }

  Widget _buildTracksTab() {
    if (_loadingTracks) return Center(child: CircularProgressIndicator());

    return ListView.builder(
      itemCount: _tracks.length,
      itemBuilder: (_, i) {
        final t = _tracks[i]["track"];
        if (t == null) return SizedBox.shrink();

        final image =
            (t["album"]["images"] != null && t["album"]["images"].isNotEmpty)
            ? t["album"]["images"][2]["url"]
            : null;

        return ListTile(
          leading: image != null
              ? Image.network(image, width: 55, height: 55)
              : Icon(Icons.music_note, color: Colors.white),
          title: Text(t["name"], style: TextStyle(color: Colors.white)),
          subtitle: Text(
            t["artists"].map((a) => a["name"]).join(", "),
            style: TextStyle(color: Colors.grey),
          ),
          trailing: Icon(Icons.play_arrow, color: Colors.white),
          onTap: () => _playTrack(t["uri"]),
        );
      },
    );
  }
}
