import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  static const _key = 'favorite_ids';

  // Halaman yang mendengarkan ValueNotifier ini akan ikut berubah otomatis
  static final ValueNotifier<Set<int>> favorites = ValueNotifier<Set<int>>({});

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    favorites.value = saved.map((e) => int.parse(e)).toSet();
  }

  static bool isFavorite(int id) => favorites.value.contains(id);

  static Future<void> toggle(int id) async {
    final updated = Set<int>.from(favorites.value);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    favorites.value = updated;
    await _save();
  }

  static Future<void> clear() async {
    favorites.value = {};
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      favorites.value.map((e) => e.toString()).toList(),
    );
  }
}