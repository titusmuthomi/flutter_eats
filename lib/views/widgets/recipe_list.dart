import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tito_eats/controllers/favorites_controller.dart';
import 'package:tito_eats/models/recipe.dart';
import 'package:tito_eats/views/recipe_detail.dart';
import 'package:tito_eats/views/widgets/recipe_card.dart';

/// Pull-to-refresh list of recipe cards wired to favorites and navigation.
class RecipeList extends StatelessWidget {
  final List<Recipe> recipes;
  final Future<void> Function()? onRefresh;
  final String emptyMessage;

  const RecipeList({
    super.key,
    required this.recipes,
    required this.emptyMessage,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesController.to;
    final list = recipes.isEmpty
        ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: 300,
                child: Center(
                  child: Text(emptyMessage, textAlign: TextAlign.center),
                ),
              ),
            ],
          )
        : Obx(() {
            // Read the observable here so Obx tracks it (the item builder
            // below runs lazily, outside this build).
            final favIds = favs.favorites.map((r) => r.id).toSet();
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  isFavorite: favIds.contains(recipe.id),
                  onFavorite: () => favs.toggle(recipe),
                  onTap: () => Get.to(() => RecipeDetailPage(recipe: recipe)),
                );
              },
            );
          });
    if (onRefresh == null) return list;
    return RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}
