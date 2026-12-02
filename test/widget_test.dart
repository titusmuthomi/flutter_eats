import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tito_eats/controllers/favorites_controller.dart';
import 'package:tito_eats/main.dart';
import 'package:tito_eats/models/recipe.api.dart';
import 'package:tito_eats/models/recipe.dart';
import 'package:tito_eats/views/recipe_detail.dart';
import 'package:tito_eats/views/widgets/recipe_card.dart';

const _recipe = Recipe(
  id: 'r1',
  name: 'Chicken Soup',
  images: '',
  rating: 4.5,
  totalTime: '30 min',
  ingredients: ['1 chicken', '2 carrots'],
  servings: 4,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
  });

  testWidgets('App shows title, search and loading indicator', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text("Tito's Kitchen"), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('RecipeCard shows info and reacts to taps', (tester) async {
    var tapped = false, faved = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: RecipeCard(
          recipe: _recipe,
          onTap: () => tapped = true,
          onFavorite: () => faved = true,
        ),
      ),
    ));

    expect(find.text('Chicken Soup'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    expect(faved, isTrue);
    await tester.tap(find.text('Chicken Soup'));
    expect(tapped, isTrue);
  });

  testWidgets('Detail page lists ingredients', (tester) async {
    await tester.pumpWidget(
        const GetMaterialApp(home: RecipeDetailPage(recipe: _recipe)));

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('1 chicken'), findsOneWidget);
    expect(find.text('4 servings'), findsOneWidget);
  });

  test('Recipe.fromJson parses API details', () {
    final recipe = Recipe.fromJson({
      'name': 'Chicken Soup',
      'globalId': 'abc',
      'images': [
        {'hostedLargeUrl': 'https://example.com/a.jpg'}
      ],
      'rating': 4,
      'totalTime': '30 min',
      'numberOfServings': 2,
      'ingredientLines': [
        {'wholeLine': '1 onion'}
      ],
    });

    expect(recipe.id, 'abc');
    expect(recipe.images, 'https://example.com/a.jpg');
    expect(recipe.rating, 4.0);
    expect(recipe.servings, 2);
    expect(recipe.ingredients, ['1 onion']);
  });

  test('Recipe.fromJson tolerates missing fields', () {
    final recipe = Recipe.fromJson({'name': 'Bare'});
    expect(recipe.images, '');
    expect(recipe.rating, 0.0);
    expect(recipe.totalTime, 'N/A');
  });

  test('Recipe map round trip', () {
    final copy = Recipe.fromMap(_recipe.toMap());
    expect(copy.toMap(), _recipe.toMap());
  });

  test('RecipeApi.parseFeed skips non-recipe entries', () {
    final body = jsonEncode({
      'feed': [
        {'content': {'details': {'name': 'A'}}},
        {'type': 'ad'},
        {'content': {}},
      ]
    });
    final recipes = RecipeApi.parseFeed(body);
    expect(recipes.length, 1);
    expect(recipes.first.name, 'A');
  });

  test('FavoritesController toggles and persists', () async {
    final controller = FavoritesController();
    await controller.load();
    expect(controller.isFavorite(_recipe), isFalse);

    await controller.toggle(_recipe);
    expect(controller.isFavorite(_recipe), isTrue);

    final reloaded = FavoritesController();
    await reloaded.load();
    expect(reloaded.favorites.map((r) => r.id), ['r1']);

    await reloaded.toggle(_recipe);
    expect(reloaded.favorites, isEmpty);
  });
}
