import 'package:flutter/material.dart';

/// Affiche l'image d'un lieu, qu'il s'agisse d'un asset local
/// (« assets/images/... ») ou d'une URL (« https://... »).
/// Si l'image est introuvable, une icône remplace le plantage.
class LieuImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;

  const LieuImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget remplacement(BuildContext context, Object error, StackTrace? trace) {
      return Container(
        width: width,
        height: height,
        color: cs.surfaceContainerHighest,
        child: Center(
          child: Icon(Icons.image_not_supported_outlined,
              color: cs.onSurfaceVariant),
        ),
      );
    }

    if (source.startsWith('http')) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: remplacement,
        loadingBuilder: (context, child, progression) {
          if (progression == null) return child;
          return Container(
            width: width,
            height: height,
            color: cs.surfaceContainerHighest,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
      );
    }

    if (source.isEmpty) {
      return remplacement(context, 'vide', null);
    }

    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: remplacement,
    );
  }
}
