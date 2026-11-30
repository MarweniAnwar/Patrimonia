import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/reglages_model.dart';

class HomeHeader extends StatelessWidget {
  final String prenom;

  const HomeHeader({super.key, required this.prenom});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme; // la palette Material 3 du thème
    final reglages = Provider.of<ReglagesModel>(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ahlan, $prenom 👋',
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(
                'Quel lieu allez-vous\ndécouvrir ?',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 26,
          backgroundColor: cs.primaryContainer,
          child: Text(
            prenom.isEmpty ? '?' : prenom[0].toUpperCase(),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: cs.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Bascule entre les modes clair et sombre
        IconButton.filledTonal(
          icon: Icon(
            reglages.sombre ? Icons.dark_mode : Icons.light_mode,
            color: cs.onSurfaceVariant,
          ),
          onPressed: () => reglages.basculer(),
        ),
      ],
    );
  }
}
