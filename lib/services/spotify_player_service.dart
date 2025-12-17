import 'dart:convert';
import 'package:http/http.dart' as http;

class SpotifyPlayerService {
  final String accessToken;

  SpotifyPlayerService(this.accessToken);

  // Encabezados comunes para todas las requests
  Map<String, String> get _headers => {
    "Authorization": "Bearer $accessToken",
    "Content-Type": "application/json",
  };

  // =====================================================
  //  🔹 SPOTIFY CONNECT: OBTENER DISPOSITIVOS
  // =====================================================
  Future<List<dynamic>> getDevices() async {
    final url = Uri.parse("https://api.spotify.com/v1/me/player/devices");

    final res = await http.get(url, headers: _headers);

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json["devices"] ?? [];
    } else {
      throw "Error ${res.statusCode}: ${res.body}";
    }
  }

  // =====================================================
  //  🔹 TRANSFERIR PLAYBACK A UN DISPOSITIVO
  // =====================================================
  Future<void> transferPlayback(String deviceId) async {
    final url = Uri.parse("https://api.spotify.com/v1/me/player");

    final body = jsonEncode({
      "device_ids": [deviceId],
      "play": true,
    });

    final res = await http.put(url, headers: _headers, body: body);

    if (res.statusCode != 204) {
      throw "Error al transferir reproducción: ${res.statusCode} - ${res.body}";
    }
  }

  // =====================================================
  //  🔹 OBTENER TRACK ACTUAL
  // =====================================================
  Future<Map<String, dynamic>?> getCurrentlyPlaying() async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/me/player/currently-playing",
    );

    final res = await http.get(url, headers: _headers);

    if (res.statusCode == 200 && res.body.isNotEmpty) {
      return jsonDecode(res.body);
    }
    return null;
  }

  // =====================================================
  //  🔹 CONTROLES DE PLAYBACK
  // =====================================================
  Future<void> play([String? uri]) async {
    final url = Uri.parse("https://api.spotify.com/v1/me/player/play");

    final body = uri != null
        ? jsonEncode({
            "uris": [uri],
          })
        : jsonEncode({});

    final res = await http.put(url, headers: _headers, body: body);

    if (res.statusCode != 204) {
      throw "Error al reproducir: ${res.statusCode} - ${res.body}";
    }
  }

  Future<void> pause() async {
    final url = Uri.parse("https://api.spotify.com/v1/me/player/pause");

    final res = await http.put(url, headers: _headers);

    if (res.statusCode != 204) {
      throw "Error al pausar: ${res.statusCode} - ${res.body}";
    }
  }

  Future<void> next() async {
    final url = Uri.parse("https://api.spotify.com/v1/me/player/next");
    final res = await http.post(url, headers: _headers);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      print("NEXT OK: ${res.statusCode}");
    } else {
      print("ERROR NEXT: ${res.statusCode} - ${res.body}");
    }
  }

  Future<void> previous() async {
    final url = Uri.parse("https://api.spotify.com/v1/me/player/previous");

    final res = await http.post(url, headers: _headers);

    if (res.statusCode != 204) {
      throw "Error previous: ${res.statusCode} - ${res.body}";
    }
  }

  // =====================================================
  //  🔹 SHUFFLE / REPEAT
  // =====================================================
  Future<void> setShuffle(bool shuffle) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/me/player/shuffle?state=$shuffle",
    );
    final res = await http.put(url, headers: _headers);
    if (res.statusCode != 204) throw "Error shuffle: ${res.statusCode}";
  }

  Future<void> setRepeat(String mode) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/me/player/repeat?state=$mode",
    );
    final res = await http.put(url, headers: _headers);
    if (res.statusCode != 204) throw "Error repeat: ${res.statusCode}";
  }

  // =====================================================
  //  🔹 PLAYLISTS
  // =====================================================
  Future<List<dynamic>> getPlaylists() async {
    final url = Uri.parse("https://api.spotify.com/v1/me/playlists?limit=50");

    final res = await http.get(url, headers: _headers);

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json["items"] ?? [];
    } else {
      throw "Error al cargar playlists: ${res.statusCode}";
    }
  }

  // =====================================================
  //  🔹 TRACKS DE UNA PLAYLIST
  // =====================================================
  Future<List<dynamic>> getPlaylistTracks(String playlistId) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/playlists/$playlistId/tracks?limit=100",
    );

    final res = await http.get(url, headers: _headers);

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json["items"] ?? [];
    } else {
      throw "Error al cargar tracks: ${res.statusCode}";
    }
  }

  Future<List<dynamic>> searchAlbums(String query) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/search?q=$query&type=album&limit=20",
    );

    final res = await http.get(url, headers: _headers);
    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body);
    return data["albums"]["items"] ?? [];
  }

  Future<List<dynamic>> searchTracks(String query) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/search?q=$query&type=track&limit=20",
    );

    final res = await http.get(url, headers: _headers);
    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body);
    return data["tracks"]["items"] ?? [];
  }

  Future<List<dynamic>> getAlbumTracks(String albumId) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/albums/$albumId/tracks?limit=50",
    );

    final res = await http.get(url, headers: _headers);
    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body);
    return data["items"] ?? [];
  }

  Future<Map<String, dynamic>> search(String query) async {
    final url = Uri.parse(
      "https://api.spotify.com/v1/search?q=$query&type=album,track&limit=20",
    );

    final res = await http.get(url, headers: _headers);

    if (res.statusCode != 200) {
      throw Exception("Error searching");
    }

    final json = jsonDecode(res.body);

    return {
      "albums": json["albums"]["items"],
      "tracks": json["tracks"]["items"],
    };
  }
}
