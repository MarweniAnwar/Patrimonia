import 'package:flutter/material.dart';

import '../models/lieu.dart';
import '../models/meteo.dart';
import '../services/meteo_service.dart';

/// EF6 — Carte météo d'un lieu (Open-Meteo) : météo actuelle + 4 jours.
class MeteoCard extends StatefulWidget {
  final Lieu lieu;

  const MeteoCard({super.key, required this.lieu});

  @override
  State<MeteoCard> createState() => _MeteoCardState();
}

class _MeteoCardState extends State<MeteoCard> {
  late Future<Meteo> _futur;

  static const _jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

  @override
  void initState() {
    super.initState();
    _futur = _demander();
  }

  Future<Meteo> _demander() =>
      MeteoService.getMeteo(widget.lieu.latitude, widget.lieu.longitude);

  void _recharger() {
    setState(() {
      _futur = _demander();
    });
  }

  IconData _icone(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 2) return Icons.wb_cloudy;
    if (code == 3) return Icons.cloud;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 51 && code <= 57) return Icons.grain;
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
      return Icons.water_drop;
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return Icons.ac_unit;
    }
    if (code >= 95) return Icons.thunderstorm;
    return Icons.cloud_queue;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Meteo>(
          future: _futur,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Row(
                children: [
                  Icon(Icons.cloud_off, color: cs.error),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Météo indisponible.')),
                  TextButton(
                    onPressed: _recharger,
                    child: const Text('Réessayer'),
                  ),
                ],
              );
            }
            return _contenu(context, snapshot.data!);
          },
        ),
      ),
    );
  }

  Widget _contenu(BuildContext context, Meteo m) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Icon(_icone(m.code), size: 52, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m.temperature.round()}°C',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    m.libelle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Ressenti ${m.ressenti.round()}°',
                    style: const TextStyle(fontSize: 13)),
                Text('Humidité ${m.humidite}%',
                    style: const TextStyle(fontSize: 13)),
                Text('Vent ${m.vent.round()} km/h',
                    style: const TextStyle(fontSize: 13)),
              ],
            ),
          ],
        ),
        const Divider(height: 24),
        Row(
          children: [
            for (var i = 0; i < m.previsions.length; i++)
              Expanded(child: _jour(context, m.previsions[i], i)),
          ],
        ),
      ],
    );
  }

  Widget _jour(BuildContext context, PrevisionJour p, int index) {
    final cs = Theme.of(context).colorScheme;
    final etiquette = index == 0 ? 'Auj.' : _jours[p.date.weekday - 1];

    return Column(
      children: [
        Text(etiquette, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Icon(_icone(p.code), size: 24, color: cs.primary),
        const SizedBox(height: 6),
        Text(
          '${p.tMax.round()}° / ${p.tMin.round()}°',
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
