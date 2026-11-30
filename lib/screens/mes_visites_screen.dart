import 'package:flutter/material.dart';
import '../models/visite.dart';
import '../services/api_service.dart';
import '../widgets/erreur_reseau.dart';
import '../widgets/lieu_image.dart';
class MesVisitesScreen extends StatefulWidget {
  const MesVisitesScreen({super.key});

  @override
  State<MesVisitesScreen> createState() => _MesVisitesScreenState();
}

class _MesVisitesScreenState extends State<MesVisitesScreen> {
  late Future<List<Visite>> _futurVisites;

  @override
  void initState() {
    super.initState();
    _futurVisites = ApiService.getVisites();
  }

  Future<void> _recharger() async {
    final futur = ApiService.getVisites();
    setState(() {
      _futurVisites = futur;
    });
    try {
      await futur;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Visite>>(
        future: _futurVisites,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErreurReseau(
              message: 'Impossible de charger vos visites.',
              indice: 'Vérifiez que json-server est lancé.',
              onReessayer: _recharger,
            );
          }

          final visites = snapshot.data!;

          if (visites.isEmpty) {
            return const Center(
              child: Text('Aucune visite pour le moment.', style: TextStyle(fontSize: 16)),
            );
          }

          return RefreshIndicator(
            onRefresh: _recharger,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: visites.length,
              itemBuilder: (context, index) {
                final r = visites[index];
                final dateFormatee = '${r.dateVisite.day.toString().padLeft(2, '0')}/${r.dateVisite.month.toString().padLeft(2, '0')}/${r.dateVisite.year}';
                
                return Dismissible(
                  key: ValueKey(r.id ?? index.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) async {
                    final visiteSupprimee = visites[index];

                
                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    final errorColor = Theme.of(context).colorScheme.error;

                    setState(() {
                      visites.removeAt(index);
                    });

                    try {
                      if (visiteSupprimee.id != null) {
                        await ApiService.supprimerVisite(visiteSupprimee.id!);
                      }
                      
                      scaffoldMessenger.showSnackBar(
                        const SnackBar(content: Text('Visite supprimée avec succès')),
                      );
                    } catch (e) {
                      scaffoldMessenger.showSnackBar(
                        SnackBar(
                          content: const Text('Erreur lors de la suppression sur le serveur'),
                          backgroundColor: errorColor,
                        ),
                      );
                      _recharger();
                    }
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: LieuImage(source: r.lieu.image, width: 80, height: 80),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.lieu.nom,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text('Visite le $dateFormatee', style: const TextStyle(color: Colors.grey)),
                                const SizedBox(height: 2),
                                Text('${r.visiteurs} visiteur(s)', style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}