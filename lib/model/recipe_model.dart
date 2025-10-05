class RecipeModel {
  final String id;
  final String title;
  final String imageUrl;
  final String category;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final String duration;

  RecipeModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.category,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'imageUrl': imageUrl,
    'category': category,
    'description': description,
    'ingredients': ingredients,
    'steps': steps,
    'duration': duration,
  };

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      ingredients: List<String>.from(json['ingredients'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      duration: json['duration'] ?? '',
    );
  }
}
