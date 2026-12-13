import 'package:dio/dio.dart';

import '../models/recipe.dart';

class RecipeService {
  final Dio client;
  RecipeService(this.client);
  Future<List<Recipe>> fetch() async {
    try {
      // The whole catalog is small enough for instant ingredient searches.
      final result = await client.get<Map<String, dynamic>>(
        'https://dummyjson.com/recipes',
        queryParameters: {'limit': 0},
      );
      return (result.data!['recipes'] as List)
          .map((item) => Recipe.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw RecipeFailure(switch (e.type) {
        DioExceptionType.connectionError =>
          'Check your internet connection and try again.',
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout => 'The request timed out. Try again.',
        DioExceptionType.badResponse =>
          'The recipe server is unavailable. Try again later.',
        _ => 'Could not connect to the recipe service.',
      });
    }
  }
}

class RecipeFailure implements Exception {
  final String message;
  const RecipeFailure(this.message);
}
