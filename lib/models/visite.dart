import 'lieu.dart';

/// TP4 — Résultat du formulaire de visite.
/// Il est créé par VisiteScreen puis renvoyé à l'écran précédent
/// avec Navigator.pop(context, visite).
class Visite {
  final String? id;
  final Lieu lieu;
  final String nom;
  final String email;
  final String telephone;
  final DateTime dateVisite;
  final int visiteurs;

  const Visite({
    this.id,
    required this.lieu,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.dateVisite,
    required this.visiteurs,
  });

  Map<String, dynamic> toJson() {
    return {
      'lieuId': lieu.id, // l'id suffit
      'nom': nom,
      'email': email,
      'telephone': telephone,
      'dateVisite': dateVisite.toIso8601String(),
      'visiteurs': visiteurs,
      if (id != null) 'id': id,
    };
  }

  /// Le lieu n'est plus « embarqué » par json-server (les lieux viennent de
  /// GitHub) : ApiService le retrouve avec lieuId et le passe ici.
  factory Visite.fromJson(Map<String, dynamic> json, {required Lieu lieu}) {
    return Visite(
      id: json['id']?.toString(),
      lieu: lieu,
      nom: json['nom'] as String? ?? '',
      email: json['email'] as String? ?? '',
      telephone: json['telephone'] as String? ?? '',
      dateVisite: json['dateVisite'] != null
          ? DateTime.parse(json['dateVisite'] as String)
          : DateTime.now(),
      visiteurs: (json['visiteurs'] as num?)?.toInt() ?? 1,
    );
  }
}
