import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/recipe_widgets.dart';
import '../models/recipe.dart';

class Details extends StatelessWidget {
  final int id;
  const Details({super.key, required this.id});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: BackButton(
        onPressed: () => context.canPop() ? context.pop() : context.go('/'),
      ),
      title: const Text('Recipe'),
    ),
    body: SafeArea(
      child: RecipeData(
        builder: (items) {
          final recipe = items.where((r) => r.id == id).firstOrNull;
          if (recipe == null) {
            return const Center(child: Text('Recipe not found.'));
          }
          return _Instructions(recipe);
        },
      ),
    ),
  );
}

class _Instructions extends StatelessWidget {
  final Recipe recipe;
  const _Instructions(this.recipe);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            AspectRatio(
              aspectRatio: 1.35,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(tag: recipe.id, child: DishPhoto(recipe)),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: SaveButton(recipe.id),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '${recipe.cuisine.toUpperCase()}   /   ${recipe.difficulty.toUpperCase()}',
              style: theme.textTheme.labelLarge!.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            Text(recipe.name, style: theme.textTheme.headlineLarge),
            const SizedBox(height: 10),
            Text(
              '${recipe.minutes} min   •   Serves ${recipe.servings}   •   ★ ${recipe.rating}',
            ),
            const SizedBox(height: 22),
            Text('Ingredients', style: theme.textTheme.headlineSmall),
            for (final item in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Text('•   $item'),
              ),
            const SizedBox(height: 24),
            Text('Method', style: theme.textTheme.headlineSmall),
            for (final (index, step) in recipe.steps.indexed)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text('${index + 1}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(step, style: theme.textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
