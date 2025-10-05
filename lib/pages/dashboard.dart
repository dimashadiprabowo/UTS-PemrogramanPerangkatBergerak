import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recepi_book/components/navbar.dart';
import 'package:recepi_book/model/recipe_model.dart';
import 'package:recepi_book/pages/add_recipe.dart';
import 'package:recepi_book/pages/detail_page.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List<RecipeModel> _recipes = [];
  String _selectedCategory = "Semua";

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('recipes');

    if (data != null) {
      final decoded = json.decode(data) as List;
      setState(() {
        _recipes = decoded.map((e) => RecipeModel.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'recipes',
      json.encode(_recipes.map((e) => e.toJson()).toList()),
    );
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  Future<void> _goToAddRecipe() async {
    final newRecipe = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddRecipePage()),
    );

    if (newRecipe != null && newRecipe is RecipeModel) {
      setState(() {
        _recipes.add(newRecipe);
      });
      await _saveRecipes();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredRecipes = _selectedCategory == "Semua"
        ? _recipes
        : _recipes.where((r) => r.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resep Makanan'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          MyNavbar(
            selectedCategory: _selectedCategory,
            onCategorySelected: _onCategorySelected,
          ),
          _buildMainPage(context, filteredRecipes),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _goToAddRecipe,
      ),
    );
  }

  Widget _buildMainPage(BuildContext context, List<RecipeModel> recipeList) {
    if (recipeList.isEmpty) {
      return Expanded(
        child: Center(
          child: Text(
            'Belum ada resep',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ),
      );
    }

    //Listview
    return Expanded(
      child: ListView.builder(
        itemCount: recipeList.length,
        itemBuilder: (context, index) {
          final recipe = recipeList[index];
          final isLocalImage = File(recipe.imageUrl).existsSync();

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: isLocalImage
                    ? Image.file(
                  File(recipe.imageUrl),
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                )
                    : Image.network(
                  recipe.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    width: 60,
                    height: 60,
                    child: const Icon(Icons.restaurant_menu, color: Colors.grey),
                  ),
                ),
              ),
              title: Text(
                recipe.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    recipe.category,
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    recipe.description,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.timer, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        recipe.duration,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailPage(recipe: recipe),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}