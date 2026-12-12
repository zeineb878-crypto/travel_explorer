import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Favoris partagés par Explore, Detail et (bientôt) My Trips : c'est de
// l'état d'app, donc un provider (SM-01). On stocke country.id, pas le
// code, parce que certains pays ont un code vide (voir AI_LOG, entrée 2).
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorite_ids';

  final Set<String> _ids = {}; // Set = pas de doublon possible

  int get count => _ids.length;
  List<String> get ids => _ids.toList();
  bool isFavorite(String id) => _ids.contains(id);

  // Appelé une fois au démarrage (main.dart) : relit les favoris sauvegardés
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _ids.addAll(prefs.getStringList(_key) ?? []);
    notifyListeners();
  }

  Future<void> toggle(String id) async {
    if (_ids.contains(id)) {
      _ids.remove(id);
    } else {
      _ids.add(id);
    }
    notifyListeners(); // l'écran se met à jour tout de suite...

    // ...puis on sauvegarde sur le téléphone (PE-02)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.toList());
  }
}