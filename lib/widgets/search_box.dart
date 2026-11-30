import 'package:flutter/material.dart';

class SearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  const SearchBox({super.key, required this.onChanged, this.controller});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ctrl = controller;

    return TextField(
      controller: ctrl,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Rechercher un lieu',
        prefixIcon: Icon(Icons.search, color: cs.onSurfaceVariant),
        // Croix pour effacer la recherche (visible seulement s'il y a du texte)
        suffixIcon: ctrl == null
            ? null
            : ValueListenableBuilder<TextEditingValue>(
                valueListenable: ctrl,
                builder: (context, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    tooltip: 'Effacer',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      ctrl.clear();
                      onChanged('');
                    },
                  );
                },
              ),
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}