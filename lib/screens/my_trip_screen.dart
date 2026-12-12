import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../widgets/country_flag.dart';
import 'detail_screen.dart';

// 3e écran (NV-03) : les favoris et les voyages prévus.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch x3 : l'écran se met à jour si l'un des trois change
    final countries = context.watch<CountryProvider>();
    final favIds = context.watch<FavoritesProvider>().ids;
    final trips = context.watch<TripsProvider>().trips;

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _title(context, 'Favorites (${favIds.length})'),
          if (favIds.isEmpty) _empty('Tap ♥ on a country to see it here'),
          for (final id in favIds)
            _favoriteTile(context, id, countries.countryById(id)),
          const SizedBox(height: 24),
          _title(context, 'Planned trips (${trips.length})'),
          if (trips.isEmpty) _empty('Open a country and tap "Plan a trip"'),
          for (final trip in trips)
            _tripTile(context, trip, countries.countryById(trip.countryId)),
        ],
      ),
    );
  }

  Widget _title(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _empty(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(text, style: const TextStyle(color: Colors.grey)),
    );
  }

  // country peut être null si la liste des pays n'est pas encore chargée
  Widget _favoriteTile(BuildContext context, String id, Country? country) {
    return Card(
      child: ListTile(
        leading: SizedBox(
          width: 56,
          height: 40,
          child: country == null
              ? const Icon(Icons.flag_outlined)
              : ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CountryFlag(country: country),
          ),
        ),
        title: Text(country?.name ?? id),
        subtitle: Text(country?.capital ?? ''),
        trailing: IconButton(
          tooltip: 'Remove from favorites',
          icon: const Icon(Icons.favorite, color: Colors.red),
          onPressed: () => context.read<FavoritesProvider>().toggle(id),
        ),
        onTap: country == null ? null : () => _openDetail(context, country),
      ),
    );
  }

  // Pas de CountryFlag ici : un même pays peut être en favori ET en voyage,
  // et deux Hero avec le même tag sur un écran font planter l'animation.
  Widget _tripTile(BuildContext context, Trip trip, Country? country) {
    final dates =
        '${formatDate(trip.start)} → ${formatDate(trip.end)} · ${trip.days} days';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.flight_takeoff),
        title: Text(country?.name ?? trip.countryId),
        subtitle: Text(trip.notes.isEmpty ? dates : '$dates\n${trip.notes}'),
        isThreeLine: trip.notes.isNotEmpty,
        trailing: IconButton(
          tooltip: 'Delete trip',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => context.read<TripsProvider>().remove(trip.id),
        ),
        onTap: country == null ? null : () => _openDetail(context, country),
      ),
    );
  }

  void _openDetail(BuildContext context, Country country) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
    );
  }
}