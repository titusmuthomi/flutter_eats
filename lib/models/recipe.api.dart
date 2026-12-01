import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tito_eats/config/api_config.dart';
import 'package:tito_eats/models/recipe.dart';

class RecipeApi {
  /// Fetches recipes matching [query] from the configured API.
  static Future<List<Recipe>> getRecipe({
    String query = ApiConfig.defaultQuery,
    http.Client? client,
  }) async {
    final headers = <String, String>{};
    if (ApiConfig.usesRapidApi) {
      if (ApiConfig.rapidApiKey.isEmpty) {
        throw Exception(
            'Missing RapidAPI key. Run with --dart-define=RAPIDAPI_KEY=<key> '
            'or set --dart-define=API_BASE_URL to your own server.');
      }
      headers['x-rapidapi-key'] = ApiConfig.rapidApiKey;
      headers['x-rapidapi-host'] = Uri.parse(ApiConfig.baseUrl).host;
      headers['useQueryString'] = 'true';
    }

    final base = Uri.parse(ApiConfig.baseUrl);
    final uri = base.replace(
      path: '${base.path.replaceAll(RegExp(r'/+$'), '')}${ApiConfig.feedPath}',
      queryParameters: {'q': query},
    );

    final c = client ?? http.Client();
    try {
      final response = await c.get(uri, headers: headers);
      if (response.statusCode != 200) {
        throw Exception('Failed to load recipes (${response.statusCode})');
      }
      return parseFeed(response.body);
    } finally {
      if (client == null) c.close();
    }
  }

  /// Parses a feed response body into recipes.
  static List<Recipe> parseFeed(String body) {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final details = <dynamic>[];
    for (final item in (data['feed'] as List? ?? const [])) {
      final content = item['content'];
      // Skip feed entries that are not recipes (ads, tracking cards, ...).
      if (content != null && content['details'] != null) {
        details.add(content['details']);
      }
    }
    return Recipe.recipesFromSnapshot(details);
  }
}
