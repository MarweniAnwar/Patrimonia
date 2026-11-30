import 'package:flutter/foundation.dart';

class ApiConfig {
  
  static const int port = 3000;

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:$port';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port';
    }
    return 'http://localhost:$port';
  }

  
 static const String githubUser = 'MarweniAnwar';
static const String githubRepo = 'Patrimonia';
static const String githubBranch = 'main';

  static const String lieuxJsonUrl =
      'https://raw.githubusercontent.com/MarweniAnwar/Patrimonia/main/lieux.json';

  // ---------------------------------------------------------------
  // EF6 — Open-Meteo (gratuit, sans clé d'API)
  // ---------------------------------------------------------------
  static const String meteoHost = 'api.open-meteo.com';
  static const String meteoPath = '/v1/forecast';

  /// Durée maximale d'attente d'une réponse.
  static const Duration timeout = Duration(seconds: 8);
}
