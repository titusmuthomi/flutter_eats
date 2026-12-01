import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tito_eats/models/recipe.dart';

/// Holds the user's favorite recipes and persists them locally.
class FavoritesController extends GetxController {
  static const _key = 'favorites';

  final favorites = <Recipe>[].obs;

  static FavoritesController get to => Get.isRegistered<FavoritesController>()
      ? Get.find<FavoritesController>()
      : Get.put(FavoritesController());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? const [];
      favorites.assignAll(raw
          .map((s) => Recipe.fromMap(jsonDecode(s) as Map<String, dynamic>))
          .toList());
    } catch (_) {
      favorites.clear();
    }
  }

  bool isFavorite(Recipe recipe) => favorites.any((r) => r.id == recipe.id);

  Future<void> toggle(Recipe recipe) async {
    if (isFavorite(recipe)) {
      favorites.removeWhere((r) => r.id == recipe.id);
    } else {
      favorites.add(recipe);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
          _key, favorites.map((r) => jsonEncode(r.toMap())).toList());
    } catch (_) {
      // Persistence failure should not break the UI; state stays in memory.
    }
  }
}
