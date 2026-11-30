import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/lieu.dart';

/// EF6 — Charge les lieux depuis le fichier JSON hébergé sur GitHub.
class LieuxService {
  // Mémoire : évite de retélécharger le fichier à chaque écran
  // (utilisée aussi par ApiService pour retrouver le lieu d'une visite).
  static List<Lieu>? _cache;

  static Future<List<Lieu>> getLieux({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) return _cache!;

    var url = ApiConfig.lieuxJsonUrl;
    if (forceRefresh) {
      // GitHub garde le fichier en cache quelques minutes : un paramètre
      // différent à chaque fois force le téléchargement de la version à jour.
      url += '?t=${DateTime.now().millisecondsSinceEpoch}';
    }

    final reponse =
        await http.get(Uri.parse(url)).timeout(ApiConfig.timeout);

    if (reponse.statusCode != 200) {
      throw Exception(
          'Erreur ${reponse.statusCode} lors du chargement du fichier GitHub');
    }

    final decode = jsonDecode(utf8.decode(reponse.bodyBytes));
    // Accepte [ ... ] ou { "lieux": [ ... ] }
    final List<dynamic> liste =
        decode is Map<String, dynamic> ? decode['lieux'] as List<dynamic> : decode as List<dynamic>;

    _cache = liste
        .map((e) => Lieu.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cache!;
  }
}
