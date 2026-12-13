import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipe.dart';
import '../providers/state.dart';
import '../services/recipe_service.dart';

class RecipeData extends ConsumerWidget {
  final Widget Function(List<Recipe>) builder;
  const RecipeData({super.key, required this.builder});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(recipesProvider)
      .when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  error is RecipeFailure
                      ? error.message
                      : 'Could not read the recipes.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(recipesProvider),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No recipes available.'))
            : builder(items),
      );
}

class DishPhoto extends StatelessWidget {
  final Recipe recipe;
  const DishPhoto(this.recipe, {super.key});
  @override
  Widget build(BuildContext context) {
    final id = recipe.id;
    if (id >= 1 && id <= 5) {
      return Image.asset(
        id == 1 ? 'assets/pizza.webp' : 'assets/$id.webp',
        fit: BoxFit.cover,
      );
    }
    return Image.network(
      recipe.image,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ColoredBox(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: const Center(child: Icon(Icons.restaurant, size: 38)),
      ),
    );
  }
}

class SaveButton extends ConsumerWidget {
  final int id;
  const SaveButton(this.id, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedProvider.select((ids) => ids.contains(id)));
    return IconButton.filledTonal(
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.secondary,
      ),
      tooltip: saved ? 'Remove from saved' : 'Save recipe',
      onPressed: () async {
        final success = await ref.read(savedProvider.notifier).toggle(id);
        if (!success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not update saved recipes.')),
          );
        }
      },
      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
    );
  }
}
