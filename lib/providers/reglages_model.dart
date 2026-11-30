import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Réglage du thème clair / sombre (utilisé par main.dart).
class ReglagesModel extends ChangeNotifier {
  bool _sombre = false;

  bool get sombre => _sombre;

  Future<void> charger() async {
    final prefs = await SharedPreferences.getInstance();
    _sombre = prefs.getBool('sombre') ?? false;
    notifyListeners();
  }

  Future<void> basculer() async {
    _sombre = !_sombre;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sombre', _sombre);
    notifyListeners();
  }
}
