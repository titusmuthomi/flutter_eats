import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tito_eats/main.dart';
import 'package:tito_eats/models/recipe.dart';
import 'package:tito_eats/views/widgets/recipe_card.dart';

void main() {
  testWidgets('App shows title and loading indicator', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text("Tito's Kitchen"), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('RecipeCard shows recipe info', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: RecipeCard(
          title: 'Chicken Soup',
          cookTime: '30 min',
          rating: '4.5',
          thumbnailUrl: '',
        ),
      ),
    ));

    expect(find.text('Chicken Soup'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
  });

  test('Recipe.fromJson parses API details', () {
    final recipe = Recipe.fromJson({
      'name': 'Chicken Soup',
      'images': [
        {'hostedLargeUrl': 'https://example.com/a.jpg'}
      ],
      'rating': 4,
      'totalTime': '30 min',
    });

    expect(recipe.name, 'Chicken Soup');
    expect(recipe.images, 'https://example.com/a.jpg');
    expect(recipe.rating, 4.0);
    expect(recipe.totalTime, '30 min');
  });
}
