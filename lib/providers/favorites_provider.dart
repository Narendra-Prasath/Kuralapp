import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kural.dart';
import '../data/kurals_data.dart';

class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'kural-favorites';
  List<int> _favorites = [];

  List<int> get favorites => _favorites;

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey);
    if (stored != null) {
      _favorites = stored.map((s) => int.parse(s)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _favorites.map((n) => n.toString()).toList(),
    );
  }

  bool isFavorited(int kuralNumber) {
    return _favorites.contains(kuralNumber);
  }

  void toggleFavorite(int kuralNumber) {
    if (isFavorited(kuralNumber)) {
      _favorites.remove(kuralNumber);
    } else {
      _favorites.add(kuralNumber);
    }
    _saveFavorites();
    notifyListeners();
  }

  List<Kural> getFavoriteKurals() {
    final service = KuralsDataService();
    return service.allKurals
        .where((k) => _favorites.contains(k.number))
        .toList();
  }
}
