import 'package:flutter/material.dart';

import '../models/country.dart';
import 'country_flag.dart';

// La carte ne lit pas le provider elle-même : l'écran lui donne
// isFavorite et onFavoriteTap. Elle reste simple et réutilisable (MS-01).
class CountryCard extends StatelessWidget {
  const CountryCard({
    super.key,
    required this.country,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final Country country;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              // Stack : le cœur est posé par-dessus le drapeau
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CountryFlag(country: country),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _heart(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    country.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    country.capital,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heart(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: Colors.white70,
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(), // sinon 48x48 minimum, trop grand ici
        iconSize: 18,
        tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: Colors.red,
        ),
        onPressed: onFavoriteTap,
      ),
    );
  }
}