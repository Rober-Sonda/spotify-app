import 'package:flutter/material.dart';
import '../services/spotify_auth_service.dart';
import '../services/spotify_player_service.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String? accessToken;
  String? refreshToken;

  bool _isLoading = false;
  String? _errorMsg;

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final auth = SpotifyAuthService();
      final result = await auth.login();

      if (!mounted) return;

      if (result == null) {
        setState(() {
          _errorMsg = "No se recibió código de autorización.";
          _isLoading = false;
        });
        return;
      }

      setState(() {
        accessToken = result["access_token"];
        refreshToken = result["refresh_token"];
        _isLoading = false;
      });

      // Navegar al reproductor
      Navigator.pushReplacementNamed(
        context,
        '/player',
        arguments: {"accessToken": accessToken, "refreshToken": refreshToken},
      );
    } catch (e) {
      setState(() {
        _errorMsg = "Error al autenticar: $e";
        _isLoading = false;
      });
    }
  }

  Future<void> _testPlayback() async {
    if (accessToken == null) return;

    final player = SpotifyPlayerService(accessToken!);

    try {
      await player.play("spotify:track:4cOdK2wGLETKBW3PvgPWqT");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Reproducción iniciada")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al reproducir: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = accessToken != null;

    return Scaffold(
      appBar: AppBar(title: Text("Spotify Login"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// ---- Title ----
              Text(
                "Conectá tu cuenta de Spotify",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 30),

              /// ---- Login Button ----
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                ),
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Iniciar sesión", style: TextStyle(fontSize: 16)),
              ),

              SizedBox(height: 20),

              /// ---- Error message ----
              if (_errorMsg != null)
                Text(
                  _errorMsg!,
                  style: TextStyle(color: Colors.red, fontSize: 14),
                  textAlign: TextAlign.center,
                ),

              SizedBox(height: 20),

              /// ---- Tokens OK ----
              if (isLoggedIn)
                Column(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 32),
                    SizedBox(height: 10),
                    Text(
                      "¡Conectado a Spotify!",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),

                    /// ---- Playback Test ----
                    ElevatedButton(
                      onPressed: _testPlayback,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 14,
                        ),
                      ),
                      child: Text("Probar reproducción"),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
