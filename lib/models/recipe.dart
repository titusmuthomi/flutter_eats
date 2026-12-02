class Recipe {
  final String id;
  final String name;
  final String images;
  final double rating;
  final String totalTime;
  final List<String> ingredients;
  final int? servings;

  const Recipe({
    required this.id,
    required this.name,
    required this.images,
    required this.rating,
    required this.totalTime,
    this.ingredients = const [],
    this.servings,
  });

  /// Builds a recipe from the `content.details` object of a feed entry.
  factory Recipe.fromJson(dynamic json) {
    final name = (json['name'] as String?) ?? 'Untitled recipe';
    final images = json['images'];
    String image = '';
    if (images is List && images.isNotEmpty) {
      image = (images[0]['hostedLargeUrl'] as String?) ?? '';
    }
    final lines = json['ingredientLines'];
    final ingredients = <String>[];
    if (lines is List) {
      for (final l in lines) {
        final text = l is Map ? l['wholeLine'] : l;
        if (text is String && text.trim().isNotEmpty) ingredients.add(text.trim());
      }
    }
    return Recipe(
      id: (json['globalId'] ?? json['id'] ?? name).toString(),
      name: name,
      images: image,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalTime: (json['totalTime'] as String?) ?? 'N/A',
      ingredients: ingredients,
      servings: (json['numberOfServings'] as num?)?.toInt(),
    );
  }

  /// Restores a recipe saved with [toMap].
  factory Recipe.fromMap(Map<String, dynamic> map) {
    return Recipe(
      id: map['id'] as String,
      name: map['name'] as String,
      images: (map['images'] as String?) ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      totalTime: (map['totalTime'] as String?) ?? 'N/A',
      ingredients: List<String>.from(map['ingredients'] as List? ?? const []),
      servings: (map['servings'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'images': images,
        'rating': rating,
        'totalTime': totalTime,
        'ingredients': ingredients,
        'servings': servings,
      };

  static List<Recipe> recipesFromSnapshot(List snapshot) {
    return snapshot.map((data) => Recipe.fromJson(data)).toList();
  }

  @override
  String toString() =>
      'Recipe {name: $name, image: $images, rating: $rating, totalTime: $totalTime}';
}
