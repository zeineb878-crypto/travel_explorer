import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

enum CountrySort { name, population }

class CountryProvider extends ChangeNotifier {
  CountryProvider({CountryService? service})
      : _service = service ?? CountryService();

  final CountryService _service;

  // --- État privé ---
  List<Country> _all = [];
  bool _loading = false;
  ApiException? _error;
  String _query = '';
  String _region = 'All';
  CountrySort _sort = CountrySort.name;

  // --- Lecture publique (getters) ---
  bool get loading => _loading;
  ApiException? get error => _error;
  bool get hasData => _all.isNotEmpty;
  String get query => _query;
  String get region => _region;
  CountrySort get sort => _sort;

  // Liste des régions pour le menu : All + les régions trouvées, triées
  List<String> get regions =>
      ['All', ...{for (final c in _all) c.region}.toList()..sort()];

  // Liste affichée : recherche + filtre région + tri
  List<Country> get countries {
    final q = _query.toLowerCase();
    final list = _all.where((c) {
      final matchesQuery = c.name.toLowerCase().contains(q) ||
          c.capital.toLowerCase().contains(q);
      final matchesRegion = _region == 'All' || c.region == _region;
      return matchesQuery && matchesRegion;
    }).toList();

    switch (_sort) {
      case CountrySort.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case CountrySort.population:
        list.sort((a, b) => b.population.compareTo(a.population));
    }
    return list;
  }

  // Retrouver un pays par son id (servira pour les favoris et My Trips)
  Country? countryById(String id) {
    for (final c in _all) {
      if (c.id == id) return c;
    }
    return null;
  }

  // --- Actions ---
  Future<void> load() async {
    if (_loading) return; // évite de lancer 2 chargements en même temps
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _all = await _service.fetchAll();
    } on ApiException catch (e) {
      _error = e;
    } catch (_) {
      _error = ApiException('Unexpected error');
    }

    _loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String value) {
    _region = value;
    notifyListeners();
  }

  void setSort(CountrySort value) {
    _sort = value;
    notifyListeners();
  }
}