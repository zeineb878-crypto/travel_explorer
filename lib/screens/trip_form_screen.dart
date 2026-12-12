import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';

// Formulaire pour planifier un voyage (PE-01).
// StatefulWidget : les dates choisies et le texte des notes sont de l'état
// LOCAL (un seul écran), donc setState suffit. On n'envoie au provider
// qu'au moment de "Save".
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.country});

  final Country country;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _notes = TextEditingController();
  DateTimeRange? _dates; // null tant que l'utilisateur n'a pas choisi

  @override
  void dispose() {
    _notes.dispose(); // un controller doit toujours être libéré
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final picked = await showDateRangePicker(
      context: context,
      firstDate: today, // pas de voyage dans le passé
      lastDate: DateTime(now.year + 3),
      initialDateRange: _dates,
    );
    if (picked != null) setState(() => _dates = picked);
  }

  void _save() {
    final dates = _dates;
    if (dates == null) return;

    context.read<TripsProvider>().add(
      Trip(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        countryId: widget.country.id,
        start: dates.start,
        end: dates.end,
        notes: _notes.text.trim(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trip to ${widget.country.name} saved')),
    );
    Navigator.pop(context); // retour au détail
  }

  @override
  Widget build(BuildContext context) {
    final dates = _dates;

    return Scaffold(
      appBar: AppBar(title: const Text('Plan a trip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.place),
            title: Text(widget.country.name),
            subtitle: const Text('Destination'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.date_range),
            label: Text(dates == null
                ? 'Choose dates'
                : '${formatDate(dates.start)} → ${formatDate(dates.end)}'),
            onPressed: _pickDates,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'Hotel, places to visit...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          // null = bouton grisé tant qu'il n'y a pas de dates
          ElevatedButton(
            onPressed: dates == null ? null : _save,
            child: const Text('Save trip'),
          ),
        ],
      ),
    );
  }
}