import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class PKCEHelper {
  static String generateCodeVerifier() {
    final rand = Random.secure();
    final values = List<int>.generate(64, (_) => rand.nextInt(256));
    return base64UrlEncode(values).replaceAll('=', '');
  }

  static String generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }
}
