import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tito_eats/controllers/favorites_controller.dart';
import 'package:tito_eats/models/recipe.dart';
import 'package:tito_eats/views/widgets/recipe_image.dart';

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesController.to;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name, overflow: TextOverflow.ellipsis),
        actions: [
          Obx(() => IconButton(
                tooltip: 'Toggle favorite',
                icon: Icon(favs.isFavorite(recipe)
                    ? Icons.favorite
                    : Icons.favorite_border),
                onPressed: () => favs.toggle(recipe),
              )),
        ],
      ),
      body: ListView(
        children: [
          SizedBox(
            height: 240,
            child: Hero(
              tag: 'recipe-image-${recipe.id}',
              child: RecipeImage(url: recipe.images),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recipe.name, style: textTheme.headline5),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                        avatar: const Icon(Icons.star, size: 18),
                        label: Text(recipe.rating.toStringAsFixed(1))),
                    Chip(
                        avatar: const Icon(Icons.schedule, size: 18),
                        label: Text(recipe.totalTime)),
                    if (recipe.servings != null)
                      Chip(
                          avatar: const Icon(Icons.people, size: 18),
                          label: Text('${recipe.servings} servings')),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Ingredients', style: textTheme.headline6),
                const SizedBox(height: 8),
                if (recipe.ingredients.isEmpty)
                  const Text('No ingredient information available.')
                else
                  for (final line in recipe.ingredients)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(child: Text(line)),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
