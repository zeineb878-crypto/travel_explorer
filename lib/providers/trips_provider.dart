import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

// Les voyages sont partagés entre Detail (on en crée) et My Trips (on les
// affiche) : état d'app, donc un provider. Sauvegardés pour PE-02.
class TripsProvider extends ChangeNotifier {
  static const _key = 'trips';

  final List<Trip> _trips = [];

  // Lecture seule : on modifie uniquement par add() et remove()
  List<Trip> get trips => List.unmodifiable(_trips);

  // Appelé une fois au démarrage (main.dart)
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key); // null si jamais sauvegardé

    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        final loaded =
        list.map((j) => Trip.fromJson(j as Map<String, dynamic>)).toList();
        _trips.addAll(loaded);
      } catch (_) {
        // Données abîmées : on démarre avec une liste vide plutôt que planter
        debugPrint('Could not read saved trips');
      }
    }
    _sortByDate();
    notifyListeners();
  }

  Future<void> add(Trip trip) async {
    _trips.add(trip);
    _sortByDate();
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _save();
  }

  // Le voyage le plus proche en premier
  void _sortByDate() => _trips.sort((a, b) => a.start.compareTo(b.start));

  // Liste de Trip -> liste de Map -> texte JSON -> shared_preferences
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_trips.map((t) => t.toJson()).toList());
    await prefs.setString(_key, json);
  }
}