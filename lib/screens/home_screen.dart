import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lieu.dart';
import '../providers/favoris_model.dart';
import '../widgets/erreur_reseau.dart';
import '../widgets/home_header.dart';
import '../widgets/search_box.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_title.dart';
import '../widgets/lieu_card.dart';
import '../services/lieux_service.dart';
import 'mes_visites_screen.dart';
import 'favoris_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _onglet = 0; // l'état : l'onglet choisi
  String _categorie = 'Tout'; // l'état : la catégorie choisie
  String _recherche = ''; // l'état : le texte de la recherche
  late Future<List<Lieu>> _futurLieux;

  @override
  void initState() {
    super.initState();
    // EF6 : les lieux viennent du fichier JSON hébergé sur GitHub
    _futurLieux = LieuxService.getLieux();
  }

  Future<void> _recharger() async {
    final futur = LieuxService.getLieux(forceRefresh: true);
    setState(() {
      _futurLieux = futur;
      // Pendant le rechargement le champ de recherche est détruit :
      // on remet aussi les filtres à zéro pour rester cohérent.
      _categorie = 'Tout';
      _recherche = '';
    });
    try {
      await futur;
    } catch (_) {}
  }

  List<Lieu> _filtrer(List<Lieu> toutes) {
    final mot = _recherche.trim().toLowerCase();
    return toutes.where((l) {
      final bonneCategorie = _categorie == 'Tout' || l.categorie == _categorie;
      final texte = '${l.nom} ${l.region} ${l.categorie}'.toLowerCase();
      return bonneCategorie && texte.contains(mot);
    }).toList();
  }

  // --- Gestion des écrans selon l'onglet sélectionné ---
  Widget _afficherOnglet() {
    switch (_onglet) {
      case 0:
        return _construireExplorer();
      case 1:
        return const SafeArea(child: FavorisScreen());
      case 2:
        return const MesVisitesScreen();
      default:
        return _construireExplorer();
    }
  }

  Widget _construireExplorer() {
    return SafeArea(
      child: FutureBuilder<List<Lieu>>(
        future: _futurLieux,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErreurReseau(
              message: 'Impossible de charger les lieux.',
              indice:
                  'Vérifiez votre connexion et l\'adresse du fichier GitHub (api_config.dart).',
              onReessayer: _recharger,
            );
          }
          final lieux = snapshot.data!;
          final filtrees = _filtrer(lieux);

          // Les catégories sont déduites des lieux chargés :
          // un lieu ajouté dans le JSON GitHub fait apparaître sa catégorie.
          final categories = [
            'Tout',
            ...{
              for (final l in lieux)
                if (l.categorie.isNotEmpty) l.categorie
            },
          ];

          return RefreshIndicator(
            onRefresh: _recharger,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                const HomeHeader(prenom: 'visiteur'),
                const SizedBox(height: 20),
                SearchBox(
                  onChanged: (texte) => setState(() => _recherche = texte),
                ),
                const SizedBox(height: 24),
                if (lieux.isNotEmpty) HeroBanner(lieu: lieux.first),
                const SizedBox(height: 24),
                const SectionTitle(titre: 'Catégories'),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final c in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: _categorie == c,
                            onSelected: (_) {
                              setState(() {
                                _categorie = c; // mémoriser la catégorie choisie
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                const SectionTitle(titre: 'Lieux à découvrir'),
                const SizedBox(height: 12),
                if (filtrees.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('Aucun lieu trouvé.')),
                  ),
                for (final d in filtrees) LieuCard(lieu: d),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // nombre de favoris, lu avec watch pour que le badge se mette à jour
    final nombre = context.watch<FavorisModel>().nombre;

    return Scaffold(
      body: _afficherOnglet(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _onglet,
        onTap: (index) {
          setState(() {
            _onglet = index; // mémoriser l'onglet choisi
          });
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Explorer',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: nombre > 0,
              label: Text('$nombre'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Favoris',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            label: 'Mes visites',
          ),
        ],
      ),
    );
  }
}
