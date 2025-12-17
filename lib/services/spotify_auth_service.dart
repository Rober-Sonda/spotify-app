import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:app_links/app_links.dart';

class SpotifyAuthService {
  AppLinks? _appLinks;
  String? _codeVerifier;

  // Aquí guardaremos temporalmente los tokens en memoria
  String? _accessToken;
  String? _refreshToken;

  SpotifyAuthService() {
    _appLinks = AppLinks();
  }

  /// -------------------------------------------------
  /// 1) generar PKCE
  /// -------------------------------------------------
  String _generateCodeVerifier() {
    final random = Random.secure();
    final values = List<int>.generate(64, (_) => random.nextInt(256));
    return base64UrlEncode(values).replaceAll('=', '');
  }

  String _generateCodeChallenge(String verifier) {
    final hashed = sha256.convert(utf8.encode(verifier));
    return base64UrlEncode(hashed.bytes).replaceAll('=', '');
  }

  /// -------------------------------------------------
  /// 2) LOGIN PRINCIPAL QUE USA TU LoginPage
  /// -------------------------------------------------
  Future<Map<String, dynamic>?> login() async {
    final clientId = dotenv.env['SPOTIFY_CLIENT_ID'];
    final redirectUri = dotenv.env['SPOTIFY_REDIRECT_URI'];
    final scopes = dotenv.env['SCOPES']!;
    if (clientId == null || redirectUri == null) {
      throw "Variables SPOTIFY_CLIENT_ID o SPOTIFY_REDIRECT_URI no están definidas.";
    }

    // PKCE
    _codeVerifier = _generateCodeVerifier();
    final challenge = _generateCodeChallenge(_codeVerifier!);

    final authUrl =
        "https://accounts.spotify.com/authorize"
        "?client_id=$clientId"
        "&response_type=code"
        "&redirect_uri=$redirectUri"
        "&code_challenge_method=S256"
        "&code_challenge=$challenge"
        "&scope=$scopes";

    // Abre el navegador
    await launchUrl(Uri.parse(authUrl), mode: LaunchMode.externalApplication);

    // Espera el Deep Link
    final uri =
        await _appLinks!.getInitialAppLink() ??
        await _appLinks!.uriLinkStream.first;

    final code = uri?.queryParameters["code"];

    if (code == null) {
      return null;
    }

    // Cambia el code por token
    final tokens = await _exchangeCode(code, redirectUri, clientId);

    // Guardar en memoria
    _accessToken = tokens?["access_token"];
    _refreshToken = tokens?["refresh_token"];

    return tokens;
  }

  /// -------------------------------------------------
  /// 3) INTERCAMBIO CODE → TOKEN
  /// -------------------------------------------------
  Future<Map<String, dynamic>?> _exchangeCode(
    String code,
    String redirectUri,
    String clientId,
  ) async {
    final res = await http.post(
      Uri.parse("https://accounts.spotify.com/api/token"),
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: {
        "grant_type": "authorization_code",
        "code": code,
        "redirect_uri": redirectUri,
        "client_id": clientId,
        "code_verifier": _codeVerifier!,
      },
    );

    if (res.statusCode != 200) {
      print("ERROR TOKEN: ${res.body}");
      return null;
    }

    return jsonDecode(res.body);
  }

  /// -------------------------------------------------
  /// 4) LOGOUT
  /// -------------------------------------------------
  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;

    // Si luego quieres borrar algo en storage, lo haces aquí
    print("Usuario deslogueado de Spotify");
  }

  /// Opcional: obtener tokens en memoria
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
}
