/// Prévision d'une journée.
class PrevisionJour {
  final DateTime date;
  final int code; // code météo WMO
  final double tMax;
  final double tMin;

  const PrevisionJour({
    required this.date,
    required this.code,
    required this.tMax,
    required this.tMin,
  });
}

/// Météo actuelle + prévisions, lue depuis la réponse d'Open-Meteo.
class Meteo {
  final double temperature;
  final double ressenti;
  final int humidite;
  final double vent; // km/h
  final int code; // code météo WMO
  final List<PrevisionJour> previsions;

  const Meteo({
    required this.temperature,
    required this.ressenti,
    required this.humidite,
    required this.vent,
    required this.code,
    required this.previsions,
  });

  factory Meteo.fromJson(Map<String, dynamic> json) {
    final cur = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final dates = daily['time'] as List<dynamic>;
    final codes = daily['weather_code'] as List<dynamic>;
    final maxs = daily['temperature_2m_max'] as List<dynamic>;
    final mins = daily['temperature_2m_min'] as List<dynamic>;

    return Meteo(
      temperature: (cur['temperature_2m'] as num).toDouble(),
      ressenti: (cur['apparent_temperature'] as num).toDouble(),
      humidite: (cur['relative_humidity_2m'] as num).round(),
      vent: (cur['wind_speed_10m'] as num).toDouble(),
      code: (cur['weather_code'] as num).toInt(),
      previsions: [
        for (var i = 0; i < dates.length; i++)
          PrevisionJour(
            date: DateTime.parse(dates[i] as String),
            code: (codes[i] as num).toInt(),
            tMax: (maxs[i] as num).toDouble(),
            tMin: (mins[i] as num).toDouble(),
          ),
      ],
    );
  }

  String get libelle => libelleCode(code);

  /// Traduction des codes météo WMO utilisés par Open-Meteo.
  static String libelleCode(int code) {
    switch (code) {
      case 0:
        return 'Ciel dégagé';
      case 1:
        return 'Plutôt dégagé';
      case 2:
        return 'Partiellement nuageux';
      case 3:
        return 'Couvert';
      case 45:
      case 48:
        return 'Brouillard';
      case 51:
      case 53:
      case 55:
        return 'Bruine';
      case 56:
      case 57:
        return 'Bruine verglaçante';
      case 61:
        return 'Pluie faible';
      case 63:
        return 'Pluie modérée';
      case 65:
        return 'Forte pluie';
      case 66:
      case 67:
        return 'Pluie verglaçante';
      case 71:
      case 73:
      case 75:
        return 'Neige';
      case 77:
        return 'Grains de neige';
      case 80:
      case 81:
      case 82:
        return 'Averses';
      case 85:
      case 86:
        return 'Averses de neige';
      case 95:
        return 'Orage';
      case 96:
      case 99:
        return 'Orage avec grêle';
      default:
        return 'Conditions inconnues';
    }
  }
}
