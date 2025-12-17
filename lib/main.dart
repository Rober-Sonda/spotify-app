import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'pages/login_page.dart';
import 'pages/player_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spotify Auth App',

      initialRoute: '/',

      /// SOLO definimos LoginPage como ruta fija
      routes: {'/': (_) => LoginPage()},

      /// PlayerPage debe recibir argumentos
      onGenerateRoute: (settings) {
        if (settings.name == '/player') {
          final args = settings.arguments as Map<String, dynamic>;

          return MaterialPageRoute(
            builder: (_) => PlayerPage(
              accessToken: args['accessToken'],
              refreshToken: args['refreshToken'],
            ),
          );
        }

        return null;
      },
    );
  }
}
