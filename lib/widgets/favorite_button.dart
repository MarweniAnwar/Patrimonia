import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lieu.dart';
import '../providers/favoris_model.dart';

class FavoriteButton extends StatelessWidget {
  final Lieu lieu;
  const FavoriteButton({super.key, required this.lieu});

  @override
  Widget build(BuildContext context) {
    // watch : écoute le modèle, le widget est reconstruit à chaque changement
    final favori = context.watch<FavorisModel>().estFavori(lieu);

    return IconButton(
      icon: Icon(favori ? Icons.favorite : Icons.favorite_border),
      color: Colors.red,
      onPressed: () {
        // read : agit sur le modèle, sans écouter
        final ajoute = context.read<FavorisModel>().basculer(lieu);

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(ajoute ? 'Ajouté aux favoris' : 'Retiré des favoris'),
            duration: const Duration(seconds: 1),
          ));
      },
    );
  }
}