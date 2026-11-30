import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/meteo.dart';

/// EF6 — Météo d'un lieu via l'API gratuite Open-Meteo (sans clé).
class MeteoService {
  static Future<Meteo> getMeteo(double latitude, double longitude) async {
    final uri = Uri.https(ApiConfig.meteoHost, ApiConfig.meteoPath, {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current':
          'temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '4',
    });

    final reponse = await http.get(uri).timeout(ApiConfig.timeout);

    if (reponse.statusCode != 200) {
      throw Exception('Erreur ${reponse.statusCode} (Open-Meteo)');
    }

    return Meteo.fromJson(
      jsonDecode(utf8.decode(reponse.bodyBytes)) as Map<String, dynamic>,
    );
  }
}
