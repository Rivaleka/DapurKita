class MealIngredient {
  final String name;
  final String measure;

  const MealIngredient({
    required this.name,
    required this.measure,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'measure': measure,
      };

  factory MealIngredient.fromJson(Map<String, dynamic> json) {
    return MealIngredient(
      name: json['name']?.toString() ?? '',
      measure: json['measure']?.toString() ?? '',
    );
  }
}

class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final List<MealIngredient> ingredients;
  final String personalNote;

  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.ingredients,
    this.personalNote = '',
  });

  Meal copyWith({
    String? personalNote,
  }) {
    return Meal(
      id: id,
      name: name,
      category: category,
      area: area,
      instructions: instructions,
      thumbnail: thumbnail,
      ingredients: ingredients,
      personalNote: personalNote ?? this.personalNote,
    );
  }

  Map<String, dynamic> toLocalJson() => {
        'id': id,
        'name': name,
        'category': category,
        'area': area,
        'instructions': instructions,
        'thumbnail': thumbnail,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'personalNote': personalNote,
      };

  factory Meal.fromLocalJson(Map<String, dynamic> json) {
    final rawList = json['ingredients'] as List<dynamic>? ?? [];
    return Meal(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
      instructions: json['instructions']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      ingredients: rawList
          .map((item) => MealIngredient.fromJson(item as Map<String, dynamic>))
          .toList(),
      personalNote: json['personalNote']?.toString() ?? '',
    );
  }
}
