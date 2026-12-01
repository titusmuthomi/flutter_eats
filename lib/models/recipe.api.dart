import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tito_eats/models/recipe.dart';

class RecipeApi {
  /// RapidAPI key, supplied at build time:
  /// `flutter run --dart-define=RAPIDAPI_KEY=your_key`
  static const String _apiKey = String.fromEnvironment('RAPIDAPI_KEY');

  static Future<List<Recipe>> getRecipe() async {
    if (_apiKey.isEmpty) {
      throw Exception(
          'Missing RapidAPI key. Run with --dart-define=RAPIDAPI_KEY=<key>');
    }

    final uri = Uri.https(
        'yummly2.p.rapidapi.com', '/feeds/list', {'q': 'chicken soup'});

    final response = await http.get(uri, headers: {
      'x-rapidapi-key': _apiKey,
      'x-rapidapi-host': 'yummly2.p.rapidapi.com',
      'useQueryString': 'true',
    });

    if (response.statusCode != 200) {
      throw Exception('Failed to load recipes (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final details = <dynamic>[];
    for (final item in data['feed'] as List) {
      final content = item['content'];
      // Skip feed entries that are not recipes (ads, tracking cards, ...).
      if (content != null && content['details'] != null) {
        details.add(content['details']);
      }
    }

    return Recipe.recipesFromSnapshot(details);
  }
}
