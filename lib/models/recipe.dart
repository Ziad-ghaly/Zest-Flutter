class Recipe {
  final int id, minutes, servings;
  final String name, image, cuisine, difficulty;
  final double rating;
  final List<String> ingredients, steps, meals;
  Recipe.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      image = json['image'],
      cuisine = json['cuisine'],
      difficulty = json['difficulty'],
      minutes = json['prepTimeMinutes'] + json['cookTimeMinutes'],
      servings = json['servings'],
      rating = (json['rating'] as num).toDouble(),
      ingredients = List<String>.from(json['ingredients']),
      steps = List<String>.from(json['instructions']),
      meals = List<String>.from(json['mealType'])
          .map((m) => m == 'Snacks' ? 'Snack' : m)
          .toList();
  bool matches(String query, String meal) =>
      (meal == 'All' || meals.contains(meal)) &&
      [name, cuisine, ...ingredients].any(
        (value) => value.toLowerCase().contains(query.trim().toLowerCase()),
      );
}
