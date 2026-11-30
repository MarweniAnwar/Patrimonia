import 'package:flutter/material.dart';
import '../models/lieu.dart';
import '../screens/detail_screen.dart';
import 'lieu_image.dart';

class HeroBanner extends StatelessWidget {
  final Lieu lieu;

  const HeroBanner({super.key, required this.lieu});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 200,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Couche 1 : l'image
            LieuImage(source: lieu.image),

            // Couche 2 : dégradé pour la lisibilité du texte blanc
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),

            // Couche 3 : badge de catégorie.
            // mainAxisSize.min : sans cela, la Row occupait toute la largeur
            // et le badge s'étirait sur toute la bannière.
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  lieu.categorie,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            // Couche 4 : textes
            Positioned(
              left: 20,
              right: 130,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'LIEU DU MOIS',
                    style: textTheme.labelSmall?.copyWith(
                        color: Colors.white70, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lieu.nom,
                    style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lieu.region,
                    style:
                        textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Couche 5 : bouton « Découvrir »
            Positioned(
              right: 16,
              bottom: 20,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailScreen(lieu: lieu),
                    ),
                  );
                },
                child: const Text('Découvrir'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
