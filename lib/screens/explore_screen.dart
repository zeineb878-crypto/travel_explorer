import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/country_card.dart';
import 'detail_screen.dart';
import 'my_trip_screen.dart';
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountryProvider>();
    // watch aussi les favoris : un cœur changé sur Detail se voit ici (SM-03)
    final favs = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          // Nombre de favoris. Étape 10 : en faire un bouton vers My Trips
          IconButton(
            tooltip: 'My Trips',
            icon: Badge(
              label: Text('${favs.count}'),
              isLabelVisible: favs.count > 0,
              child: const Icon(Icons.favorite),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyTripsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _searchBar(context),
          _filters(context, p),
          // Erreur pendant un rafraîchissement : on garde la liste visible
          if (p.error != null && p.hasData)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.errorContainer,
              padding: const EdgeInsets.all(8),
              child: Text(p.error!.message, textAlign: TextAlign.center),
            ),
          Expanded(child: _body(context, p, favs)),
        ],
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Search a country or a capital',
          border: OutlineInputBorder(),
        ),
        onChanged: (value) => context.read<CountryProvider>().setQuery(value),
      ),
    );
  }

  Widget _filters(BuildContext context, CountryProvider p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: DropdownButton<String>(
              isExpanded: true,
              value: p.region,
              items: p.regions
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<CountryProvider>().setRegion(value);
                }
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButton<CountrySort>(
              isExpanded: true,
              value: p.sort,
              items: const [
                DropdownMenuItem(
                    value: CountrySort.name, child: Text('Sort by name')),
                DropdownMenuItem(
                    value: CountrySort.population,
                    child: Text('Sort by population')),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<CountryProvider>().setSort(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(
      BuildContext context, CountryProvider p, FavoritesProvider favs) {
    // Premier chargement : spinner
    if (p.loading && !p.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    // Erreur sans aucune donnée : message + Retry (si utile)
    if (p.error != null && !p.hasData) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.error!.message),
            const SizedBox(height: 8),
            if (p.error!.canRetry)
              ElevatedButton(
                onPressed: () => context.read<CountryProvider>().load(),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    final list = p.countries;

    return RefreshIndicator(
      onRefresh: () => context.read<CountryProvider>().load(),
      child: list.isEmpty
      // un ListView est nécessaire pour que le "pull" fonctionne
          ? ListView(
        children: const [
          SizedBox(height: 120),
          Center(child: Text('No country found')),
        ],
      )
          : GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 0.9,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: list.length,
        itemBuilder: (context, i) => CountryCard(
          country: list[i],
          isFavorite: favs.isFavorite(list[i].id),
          onFavoriteTap: () =>
              context.read<FavoritesProvider>().toggle(list[i].id),
          // Étape 9 : on ouvre le détail en lui donnant le pays touché
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailScreen(country: list[i]),
            ),
          ),
        ),
      ),
    );
  }
}