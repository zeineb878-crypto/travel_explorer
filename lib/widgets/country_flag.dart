import 'package:flutter/material.dart';

import '../models/country.dart';

// Drapeau réutilisé par la carte (Explore) et l'écran de détail.
// Stateful : il doit se souvenir du nombre d'essais pour réessayer
// quand le serveur refuse l'image (trop de drapeaux demandés d'un coup).
class CountryFlag extends StatefulWidget {
  const CountryFlag({super.key, required this.country});

  final Country country;

  @override
  State<CountryFlag> createState() => _CountryFlagState();
}

class _CountryFlagState extends State<CountryFlag> {
  static const _maxRetries = 2;
  int _attempt = 0; // 0 = premier essai
  bool _retryScheduled = false; // évite de programmer 2 essais en même temps

  void _scheduleRetry() {
    if (_retryScheduled || _attempt >= _maxRetries) return;
    _retryScheduled = true;

    // On attend un peu (1 s, puis 3 s) pour ne pas surcharger le serveur
    Future.delayed(Duration(seconds: 1 + _attempt * 2), () {
      if (!mounted) return; // la carte a pu disparaître (scroll)
      setState(() {
        _attempt++;
        _retryScheduled = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'flag-${widget.country.id}',
      child: _image(context),
    );
  }

  Widget _image(BuildContext context) {
    final placeholder = Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.flag_outlined, size: 40)),
    );

    final url = widget.country.flagUrl;
    if (url.isEmpty) return placeholder; // ex : Abkhazia

    // Une URL un peu différente à chaque essai, sinon Flutter
    // pourrait réutiliser l'échec précédent au lieu de redemander l'image
    final separator = url.contains('?') ? '&' : '?';
    final tryUrl = _attempt == 0 ? url : '$url${separator}retry=$_attempt';

    return Image.network(
      tryUrl,
      key: ValueKey(_attempt), // nouvel essai = nouveau widget Image
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Flag error for ${widget.country.name} '
            '(try ${_attempt + 1}): $error');
        _scheduleRetry();
        return placeholder;
      },
    );
  }
}