import 'package:flutter/material.dart';
import '../services/spotify_player_service.dart';

class SearchResultsPage extends StatefulWidget {
  final SpotifyPlayerService player;
  final String query;

  const SearchResultsPage({
    super.key,
    required this.player,
    required this.query,
  });

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  List<dynamic> _albums = [];
  List<dynamic> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    try {
      final result = await widget.player.search(widget.query);
      _albums = result["albums"] ?? [];
      _tracks = result["tracks"] ?? [];
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _playTrack(String uri) async {
    await widget.player.play(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Resultados de '${widget.query}'"),
        backgroundColor: Colors.black87,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    labelColor: Colors.green,
                    unselectedLabelColor: Colors.white70,
                    tabs: const [
                      Tab(text: "Álbumes"),
                      Tab(text: "Tracks"),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [_buildAlbums(), _buildTracks()],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAlbums() {
    return ListView.builder(
      itemCount: _albums.length,
      itemBuilder: (_, i) {
        final a = _albums[i];

        final img = (a["images"] != null && a["images"].isNotEmpty)
            ? a["images"][0]["url"]
            : null;

        return ListTile(
          leading: img != null
              ? Image.network(img, width: 60, height: 60)
              : Icon(Icons.album, color: Colors.white),
          title: Text(a["name"], style: TextStyle(color: Colors.white)),
          subtitle: Text(
            a["artists"].map((x) => x["name"]).join(", "),
            style: TextStyle(color: Colors.grey),
          ),
        );
      },
    );
  }

  Widget _buildTracks() {
    return ListView.builder(
      itemCount: _tracks.length,
      itemBuilder: (_, i) {
        final t = _tracks[i];

        final img =
            (t["album"]["images"] != null && t["album"]["images"].isNotEmpty)
            ? t["album"]["images"][2]["url"]
            : null;

        return ListTile(
          leading: img != null
              ? Image.network(img, width: 55, height: 55)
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
