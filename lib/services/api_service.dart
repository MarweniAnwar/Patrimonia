import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/lieu.dart';
import '../models/visite.dart';
import 'lieux_service.dart';

/// json-server : uniquement les VISITES.
/// (Les lieux viennent de GitHub, voir LieuxService.)
class ApiService {
  static Uri _url(String chemin) => Uri.parse('${ApiConfig.baseUrl}$chemin');

  static Future<String> creerVisite(Visite visite) async {
    final reponse = await http
        .post(
          _url('/visites'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(visite.toJson()),
        )
        .timeout(ApiConfig.timeout);

    if (reponse.statusCode != 201) {
      throw Exception(
          'Erreur lors de la création de la visite : ${reponse.statusCode}');
    }

    final Map<String, dynamic> creee =
        jsonDecode(utf8.decode(reponse.bodyBytes));
    return creee['id'].toString();
  }

  static Future<List<Visite>> getVisites() async {
    final reponse = await http.get(_url('/visites')).timeout(ApiConfig.timeout);

    if (reponse.statusCode != 200) {
      throw Exception(
          'Erreur ${reponse.statusCode} lors de la récupération des visites');
    }

    // On retrouve le lieu de chaque visite grâce à lieuId.
    // Si GitHub est injoignable, les visites restent affichables.
    List<Lieu> lieux = [];
    try {
      lieux = await LieuxService.getLieux();
    } catch (_) {}
    final parId = {for (final l in lieux) l.id: l};

    final List<dynamic> liste = jsonDecode(utf8.decode(reponse.bodyBytes));
    return liste.map((e) {
      final json = e as Map<String, dynamic>;
      final lieuId = json['lieuId']?.toString() ?? '';
      return Visite.fromJson(json, lieu: parId[lieuId] ?? Lieu.inconnu(lieuId));
    }).toList();
  }

  static Future<void> supprimerVisite(String id) async {
    final reponse =
        await http.delete(_url('/visites/$id')).timeout(ApiConfig.timeout);

    if (reponse.statusCode != 200) {
      throw Exception(
          'Erreur ${reponse.statusCode} lors de la suppression de la visite');
    }
  }
}
