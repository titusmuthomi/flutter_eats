import 'package:flutter/material.dart';
import 'package:tito_eats/config/api_config.dart';
import 'package:tito_eats/controllers/favorites_controller.dart';
import 'package:tito_eats/models/recipe.api.dart';
import 'package:tito_eats/models/recipe.dart';
import 'package:tito_eats/views/widgets/recipe_list.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  List<Recipe> _recipes = [];
  bool _isLoading = true;
  String? _error;
  String _query = ApiConfig.defaultQuery;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    FavoritesController.to; // make sure favorites are loaded
    getRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> getRecipes() async {
    try {
      final recipes = await RecipeApi.getRecipe(query: _query);
      if (!mounted) return;
      setState(() {
        _recipes = recipes;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _search(String value) {
    final q = value.trim();
    if (q.isEmpty) return;
    setState(() {
      _query = q;
      _isLoading = true;
      _error = null;
    });
    getRecipes();
  }

  Widget _buildFeed() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  getRecipes();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    return RecipeList(
      recipes: _recipes,
      onRefresh: getRecipes,
      emptyMessage: 'No recipes found for "$_query".',
    );
  }

  Widget _buildFavorites() {
    return Obx(() => RecipeList(
          recipes: FavoritesController.to.favorites.toList(),
          emptyMessage: 'No favorites yet.\nTap the heart on a recipe to save it.',
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.restaurant_menu),
            SizedBox(width: 10),
            Text("Tito's Kitchen"),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_tab == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: 'Search recipes',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.clear),
                    onPressed: _searchController.clear,
                  ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          Expanded(child: _tab == 0 ? _buildFeed() : _buildFavorites()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}
