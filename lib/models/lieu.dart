class Lieu {
  final String id;
  final String nom;
  final String region;
  final String categorie;

  /// Chemin d'asset local (« assets/images/... ») OU URL http(s).
  final String image;
  final String description;
  final double latitude;
  final double longitude;

  const Lieu({
    required this.id,
    required this.nom,
    required this.region,
    required this.categorie,
    required this.image,
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  /// Lieu de remplacement quand une visite référence un lieu introuvable.
  factory Lieu.inconnu(String id) {
    return Lieu(
      id: id,
      nom: 'Lieu inconnu',
      region: '',
      categorie: '',
      image: '',
      description: '',
      latitude: 0,
      longitude: 0,
    );
  }

  /// Lecture tolérante : le fichier JSON est édité à la main sur GitHub,
  /// un champ oublié ne doit pas faire planter toute l'application.
  factory Lieu.fromJson(Map<String, dynamic> json) {
    return Lieu(
      id: json['id'].toString(),
      nom: json['nom'] as String? ?? 'Sans nom',
      region: json['region'] as String? ?? '',
      categorie: json['categorie'] as String? ?? '',
      image: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'region': region,
      'categorie': categorie,
      'image': image,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
