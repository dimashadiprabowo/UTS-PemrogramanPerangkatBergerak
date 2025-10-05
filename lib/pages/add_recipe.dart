import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/recipe_model.dart';

class AddRecipePage extends StatefulWidget {
  const AddRecipePage({super.key});

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final ingredientsController = TextEditingController();
  final stepsController = TextEditingController();
  final durationController = TextEditingController();

  String? _imagePath;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final fileName = DateTime.now().millisecondsSinceEpoch.toString() + '.png';
    final savedImage = await File(pickedFile.path).copy('${appDir.path}/$fileName');

    setState(() {
      _imagePath = savedImage.path;
    });
  }

  //validasi form
  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate() || _imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi semua field dan pilih gambar")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final recipesString = prefs.getString('recipes');
    List<Map<String, dynamic>> recipeList = [];

    if (recipesString != null) {
      recipeList = List<Map<String, dynamic>>.from(json.decode(recipesString));
    }

    final newRecipe = RecipeModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: titleController.text,
      imageUrl: _imagePath!,
      category: categoryController.text,
      description: descriptionController.text,
      ingredients: ingredientsController.text.split(','),
      steps: stepsController.text.split(','),
      duration: durationController.text,
    );

    recipeList.add(newRecipe.toJson());
    await prefs.setString('recipes', json.encode(recipeList));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Resep berhasil disimpan!")),
      );
      Navigator.pop(context, newRecipe);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Resep")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: _imagePath != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(_imagePath!),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
                    : Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey[200],
                  ),
                  child: const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              TextFormField(
                controller: ingredientsController,
                decoration: const InputDecoration(
                  labelText: 'Bahan (pisahkan dengan koma)',
                ),
              ),
              TextFormField(
                controller: stepsController,
                decoration: const InputDecoration(
                  labelText: 'Langkah-langkah (pisahkan dengan koma)',
                ),
              ),
              TextFormField(
                controller: durationController,
                decoration: const InputDecoration(labelText: 'Durasi (contoh: 15 min)'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveRecipe,
                child: const Text("Simpan Resep"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
