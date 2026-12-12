import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../widgets/country_flag.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';
import '../widgets/trip_budget_card.dart';

// Étape 9 : écran de détail (NV-01, NV-02).
// Le bouton retour est ajouté tout seul par l'AppBar après Navigator.push.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    // watch : le cœur se redessine quand le favori change (SM-03)
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            // read : dans un callback on agit, on n'écoute pas
            onPressed: () =>
                context.read<FavoritesProvider>().toggle(country.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: CountryFlag(country: country),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            country.name,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _infoRow(Icons.location_city, 'Capital', country.capital),
                _infoRow(Icons.public, 'Region', country.region),
                _infoRow(Icons.people, 'Population',
                    _formatNumber(country.population)),
                _infoRow(Icons.square_foot, 'Area',
                    country.area > 0 ? '${_formatNumber(country.area)} km²' : '-'),
                _infoRow(Icons.payments, 'Currency',
                    country.currency.isEmpty ? '-' : country.currency),
                _infoRow(Icons.place, 'Coordinates', _coordinates()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TripFormScreen(country: country),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Les coordonnées de REST Countries sont le CENTRE du pays,
          // pas la capitale : on l'écrit pour ne pas tromper l'utilisateur.
          Text(
            'Weather now (center of the country)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          WeatherCard(lat: country.lat, lng: country.lng),
          const SizedBox(height: 16),
          TripBudgetCard(country: country),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  String _coordinates() {
    final lat = country.lat;
    final lng = country.lng;
    if (lat == null || lng == null) return '-';
    return '${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}';
  }
}

// 11818618 -> "11 818 618" (un espace tous les 3 chiffres, en partant de la droite)
String _formatNumber(num n) {
  if (n <= 0) return '-';
  final digits = n.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final left = digits.length - i; // chiffres qui restent à écrire
    if (i > 0 && left % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}