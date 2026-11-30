import 'package:flutter/material.dart';
import '../models/lieu.dart';
import '../widgets/favorite_button.dart';
import 'visite_screen.dart';
import '../models/visite.dart';
import '../models/avis.dart';
import 'avis_screen.dart';
import '../services/api_service.dart';
import '../widgets/lieu_image.dart';
import '../widgets/meteo_card.dart';

/// Écran de détail d'un lieu.
class DetailScreen extends StatefulWidget {
  final Lieu lieu;

  const DetailScreen({super.key, required this.lieu});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int _visiteurs = 1;

  final List<Avis> _avisList = [
    const Avis(
      auteur: 'Sarra',
      note: 5,
      commentaire:
          'Site magnifique, une visite inoubliable. Je recommande vivement !',
    ),
    const Avis(
      auteur: 'Karim',
      note: 4,
      commentaire:
          'Très bonne visite, guide sympathique. Un peu de monde en été.',
    ),
  ];

  Future<void> _ajouterVisite() async {
    final visite = await Navigator.push<Visite>(
      context,
      MaterialPageRoute(
        builder: (context) => VisiteScreen(
          lieu: widget.lieu,
          visiteurs: _visiteurs,
        ),
      ),
    );

    if (visite == null) return;
    if (!mounted) return;

    final String id;
    try {
      id = await ApiService.creerVisite(visite);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Envoi impossible : json-server est-il lancé ?'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: const Text('Visite confirmée'),
        content: Text(
          '${visite.nom}, votre visite à ${visite.lieu.nom} est '
          'enregistrée pour ${visite.visiteurs} visiteur(s).\n\n'
          'Un e-mail de confirmation sera envoyé à ${visite.email}.\n\n'
          'N° de visite :\n$id',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Parfait'),
          ),
        ],
      ),
    );
  }

  Future<void> _laisserAvis() async {
    final avis = await Navigator.push<Avis>(
      context,
      MaterialPageRoute(
        builder: (context) => AvisScreen(lieu: widget.lieu),
      ),
    );

    if (avis == null) return;
    if (!mounted) return;

    setState(() {
      _avisList.insert(0, avis);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Merci pour votre avis !')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.lieu;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 340,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: 'image-${d.id}',
                  child: LieuImage(source: d.image),
                ),
                Positioned(
                  top: 48,
                  left: 16,
                  child: _BoutonRond(
                    child: IconButton(
                      tooltip: 'Retour',
                      onPressed: () => Navigator.pop(context),
                      color: Colors.black87, // visible sur le rond blanc, même en mode sombre
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                ),
                // CORRIGÉ : plus de const, et on passe la lieu `d`
                Positioned(
                  top: 48,
                  right: 16,
                  child: _BoutonRond(child: FavoriteButton(lieu: d)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.nom,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.place_outlined,
                                  size: 18, color: cs.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(d.region,
                                  style: TextStyle(color: cs.onSurfaceVariant)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _InfoTile(
                          icone: Icons.category_outlined,
                          label: 'Type',
                          valeur: d.categorie),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoTile(
                          icone: Icons.my_location,
                          label: 'Latitude',
                          valeur: '${d.latitude}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoTile(
                          icone: Icons.explore_outlined,
                          label: 'Longitude',
                          valeur: '${d.longitude}'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Météo sur place',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                MeteoCard(lieu: d),
                const SizedBox(height: 24),
                Text('À propos',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(d.description,
                    style: TextStyle(height: 1.5, color: cs.onSurfaceVariant)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text('Visiteurs',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    IconButton.outlined(
                      onPressed: _visiteurs > 1
                          ? () => setState(() => _visiteurs--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '$_visiteurs',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: () => setState(() => _visiteurs++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Avis (${_avisList.length})',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      onPressed: _laisserAvis,
                      icon: const Icon(Icons.rate_review_outlined),
                      label: const Text('Laisser un avis'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _avisList.isEmpty
                    ? const Text('Soyez le premier à donner votre avis.')
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _avisList.length,
                        itemBuilder: (context, index) {
                          final avis = _avisList[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 0,
                            color: cs.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: cs.primaryContainer,
                                        child: Text(
                                          avis.auteur[0].toUpperCase(),
                                          style: TextStyle(
                                            color: cs.onPrimaryContainer,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          avis.auteur,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                      ),
                                      Row(
                                        children: List.generate(
                                          5,
                                          (i) => Icon(
                                            i < avis.note
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: Colors.amber,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(avis.commentaire),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _ajouterVisite,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text('Ajouter une visite'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoutonRond extends StatelessWidget {
  final Widget child;

  const _BoutonRond({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: child,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icone;
  final String label;
  final String valeur;

  const _InfoTile({
    required this.icone,
    required this.label,
    required this.valeur,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: cs.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icone, color: cs.primary),
          const SizedBox(height: 6),
          Text(label,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          Text(valeur, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}