import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/weather_service.dart';

// La météo n'est utilisée que sur l'écran de détail : un FutureBuilder
// suffit, pas besoin de provider (cours session 5, "FutureBuilder or Provider?").
// StatefulWidget parce que le Future doit être créé UNE fois, dans initState,
// et pas dans build() (PS-03).
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.lat, required this.lng});

  final double? lat;
  final double? lng;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  final _service = WeatherService();
  Future<Weather>? _future; // reste null si le pays n'a pas de coordonnées

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final lat = widget.lat;
    final lng = widget.lng;
    if (lat == null || lng == null) return;
    _future = _service.fetch(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    if (_future == null) {
      return _box(const Text('No coordinates for this country'));
    }

    return FutureBuilder<Weather>(
      future: _future,
      builder: (context, snapshot) {
        // 1. Chargement
        if (snapshot.connectionState != ConnectionState.done) {
          return _box(const Center(child: CircularProgressIndicator()));
        }

        // 2. Erreur : message + Retry seulement si ça peut marcher
        if (snapshot.hasError) {
          final e = snapshot.error;
          final message =
          e is ApiException ? e.message : 'Could not load the weather';
          final canRetry = e is ApiException ? e.canRetry : true;

          return _box(
            Column(
              children: [
                Text(message, textAlign: TextAlign.center),
                if (canRetry)
                  TextButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    // nouveau Future -> le FutureBuilder recommence
                    onPressed: () => setState(() => _load()),
                  ),
              ],
            ),
          );
        }

        // 3. Données
        final w = snapshot.data!;
        return _box(
          Row(
            children: [
              Icon(_iconFor(w), size: 48, color: Colors.orange),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${w.temperature.toStringAsFixed(1)} °C',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(w.description),
                    Text(
                      'Wind ${w.windSpeed.toStringAsFixed(0)} km/h',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Même cadre pour les 3 états : la carte ne "saute" pas en hauteur
  Widget _box(Widget child) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }

  // L'icône est un choix d'affichage : elle reste dans le widget, pas dans le modèle
  IconData _iconFor(Weather w) => switch (w.code) {
    0 => w.isDay ? Icons.wb_sunny : Icons.nightlight_round,
    1 || 2 => Icons.wb_cloudy,
    3 => Icons.cloud,
    45 || 48 => Icons.foggy,
    >= 51 && <= 67 => Icons.water_drop,
    >= 71 && <= 77 => Icons.ac_unit,
    >= 80 && <= 82 => Icons.water_drop,
    85 || 86 => Icons.ac_unit,
    >= 95 => Icons.thunderstorm,
    _ => Icons.help_outline,
  };
}