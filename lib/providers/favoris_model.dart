import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lieu.dart';

/// Favoris partagés par tous les écrans.
class FavorisModel extends ChangeNotifier {
  // favoris rangés par id : Map<String, Lieu>
  final Map<String, Lieu> _favoris = {};

  bool estFavori(Lieu l) {
    return _favoris.containsKey(l.id);
  }

  List<Lieu> get liste => List.unmodifiable(_favoris.values);

  int get nombre => _favoris.length;

  // ajoute ou retire, prévient les écouteurs, renvoie true si ajouté
  bool basculer(Lieu l) {
    final ajoute = !_favoris.containsKey(l.id);
    if (ajoute) {
      _favoris[l.id] = l;
    } else {
      _favoris.remove(l.id);
    }
    _sauvegarder();
    notifyListeners();
    return ajoute;
  }

  // TP7 : disque -> mémoire (appelé au démarrage dans main.dart)
  Future<void> charger() async {
    final prefs = await SharedPreferences.getInstance();
    final textes = prefs.getStringList('favoris') ?? [];
    for (final texte in textes) {
      final l = Lieu.fromJson(jsonDecode(texte) as Map<String, dynamic>);
      _favoris[l.id] = l;
    }
    notifyListeners();
  }

  // TP7 : mémoire -> disque (appelé à chaque changement)
  Future<void> _sauvegarder() async {
    final prefs = await SharedPreferences.getInstance();
    final textes = _favoris.values.map((l) => jsonEncode(l.toJson())).toList();
    await prefs.setStringList('favoris', textes);
  }
}
