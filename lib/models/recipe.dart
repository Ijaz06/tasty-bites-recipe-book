
class Recipe {
  final int id;
  final String name;
  final String category;
  final int timeMinutes;
  final int servings;
  final bool vegetarian;
  final String imageAsset;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.timeMinutes,
    required this.servings,
    required this.vegetarian,
    required this.imageAsset,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      timeMinutes: json['time_minutes'],
      servings: json['servings'],
      vegetarian: json['vegetarian'],
      imageAsset: json['image_asset'],
      imageUrl: json['image_url'],
      ingredients: List<String>.from(json['ingredients']),
      steps: List<String>.from(json['steps']),
    );
  }
}
