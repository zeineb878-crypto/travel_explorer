import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/trips_provider.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';

// Twist "Trip budget" : convertit un budget par jour dans la monnaie du pays.
// Stateful : le budget, les jours et la monnaie choisie sont de l'état LOCAL.
// Le taux est chargé une fois (initState) ; quand on tape un nombre, on
// recalcule seulement (pas de nouvel appel API à chaque touche).
class TripBudgetCard extends StatefulWidget {
  const TripBudgetCard({super.key, required this.country});

  final Country country;

  @override
  State<TripBudgetCard> createState() => _TripBudgetCardState();
}

class _TripBudgetCardState extends State<TripBudgetCard> {
  // Monnaies de départ proposées (toutes supportées par Frankfurter)
  static const _homeCurrencies = ['EUR', 'USD', 'GBP', 'CHF', 'CAD'];

  final _service = CurrencyService();
  final _budget = TextEditingController(text: '50');
  late final TextEditingController _days;
  String _base = 'EUR';
  Future<double>? _rate; // null si le pays n'a pas de monnaie

  @override
  void initState() {
    super.initState();
    _days = TextEditingController(text: '${_plannedDays() ?? 7}');
    _loadRate();
  }

  @override
  void dispose() {
    _budget.dispose();
    _days.dispose();
    super.dispose();
  }

  // Si un voyage est déjà prévu dans ce pays, on reprend son nombre de jours.
  // read (pas watch) : dans initState on lit une fois, on n'écoute pas.
  int? _plannedDays() {
    final trips = context.read<TripsProvider>().trips;
    for (final t in trips) {
      if (t.countryId == widget.country.id) return t.days;
    }
    return null;
  }

  void _loadRate() {
    final to = widget.country.currency;
    if (to.isEmpty) return;
    _rate = _service.fetchRate(_base, to);
  }

  @override
  Widget build(BuildContext context) {
    final to = widget.country.currency;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Trip budget',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (to.isEmpty)
              const Text('No currency for this country')
            else ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _budget,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Budget per day',
                        border: OutlineInputBorder(),
                      ),
                      // on redessine pour recalculer, sans appel API
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _base,
                    items: _homeCurrencies
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      // nouvelle monnaie de départ = nouveau taux à charger
                      setState(() {
                        _base = value;
                        _loadRate();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _days,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of days',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              FutureBuilder<double>(
                future: _rate,
                builder: (context, snapshot) {
                  // 1. Chargement
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // 2. Erreur (ex : TND pas supportée -> pas de Retry)
                  if (snapshot.hasError) {
                    final e = snapshot.error;
                    final message = e is ApiException
                        ? e.message
                        : 'Could not load the exchange rate';
                    final canRetry = e is ApiException ? e.canRetry : true;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(message),
                        if (canRetry)
                          TextButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            onPressed: () => setState(() => _loadRate()),
                          ),
                      ],
                    );
                  }

                  // 3. Taux reçu : on calcule
                  return _result(context, snapshot.data!, to);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _result(BuildContext context, double rate, String to) {
    // "12,5" ou "12.5" : on accepte la virgule française
    final perDay = double.tryParse(_budget.text.replaceAll(',', '.'));
    final days = int.tryParse(_days.text);

    if (perDay == null || perDay <= 0 || days == null || days <= 0) {
      return const Text('Enter a budget and a number of days');
    }

    final converted = perDay * rate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${converted.toStringAsFixed(2)} $to per day',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text('Total for $days days: '
            '${(converted * days).toStringAsFixed(2)} $to'),
        Text(
          '1 $_base = ${rate.toStringAsFixed(4)} $to',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}