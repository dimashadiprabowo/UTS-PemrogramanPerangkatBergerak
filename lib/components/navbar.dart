import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recepi_book/model/recipe_model.dart';

class MyNavbar extends StatefulWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const MyNavbar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  State<MyNavbar> createState() => _MyNavbarState();
}

class _MyNavbarState extends State<MyNavbar> {
  List<String> categories = ["Semua"];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('recipes');

    if (data != null) {
      final decoded = json.decode(data) as List;
      final recipes = decoded.map((e) => RecipeModel.fromJson(e)).toList();
      final uniqueCategories = recipes.map((r) => r.category).toSet().toList();

      setState(() {
        categories = ["Semua", ...uniqueCategories];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = widget.selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ChoiceChip(
              selectedColor: Colors.deepPurple,
              backgroundColor: Colors.grey[200],
              label: Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => widget.onCategorySelected(category),
            ),
          );
        },
      ),
    );
  }
}