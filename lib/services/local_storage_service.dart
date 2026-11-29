import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class LocalStorageService {
  static const String _favoritesKey = 'dapurkita_favorites';
  static const String _historyKey = 'dapurkita_search_history';

  Future<List<Meal>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Meal.fromLocalJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveFavoritesList(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(meals.map((m) => m.toLocalJson()).toList());
    await prefs.setString(_favoritesKey, encoded);
  }

  Future<bool> isFavorite(String mealId) async {
    final favorites = await getFavorites();
    return favorites.any((m) => m.id == mealId);
  }

  Future<bool> toggleFavorite(Meal meal) async {
    final favorites = await getFavorites();
    final index = favorites.indexWhere((m) => m.id == meal.id);
    if (index >= 0) {
      favorites.removeAt(index);
      await _saveFavoritesList(favorites);
      return false;
    } else {
      favorites.insert(0, meal);
      await _saveFavoritesList(favorites);
      return true;
    }
  }

  Future<void> savePersonalNote(Meal meal, String note) async {
    final favorites = await getFavorites();
    final index = favorites.indexWhere((m) => m.id == meal.id);
    if (index >= 0) {
      favorites[index] = favorites[index].copyWith(personalNote: note.trim());
    } else {
      favorites.insert(0, meal.copyWith(personalNote: note.trim()));
    }
    await _saveFavoritesList(favorites);
  }

  Future<String> getPersonalNote(String mealId) async {
    final favorites = await getFavorites();
    final match = favorites.where((m) => m.id == mealId);
    if (match.isEmpty) return '';
    return match.first.personalNote;
  }

  Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? [];
  }

  Future<void> addSearchHistory(String query) async {
    final clean = query.trim();
    if (clean.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_historyKey) ?? [];
    history.removeWhere((item) => item.toLowerCase() == clean.toLowerCase());
    history.insert(0, clean);
    if (history.length > 8) {
      history.removeRange(8, history.length);
    }
    await prefs.setStringList(_historyKey, history);
  }

  Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey);
    await prefs.remove(_historyKey);
  }
}
