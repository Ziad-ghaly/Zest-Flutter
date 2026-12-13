import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/recipe.dart';
import '../providers/state.dart';
import '../widgets/recipe_widgets.dart';

class Catalog extends ConsumerStatefulWidget {
  final bool saved;
  const Catalog({super.key, this.saved = false});
  @override
  ConsumerState<Catalog> createState() => _CatalogState();
}

class _CatalogState extends ConsumerState<Catalog> {
  String _meal = 'All', _query = '';
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ids = ref.watch(savedProvider);
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.saved ? 1 : 0,
        indicatorColor: theme.colorScheme.primaryContainer,
        onDestinationSelected: (index) {
          if ((index == 1) != widget.saved) {
            context.go(index == 1 ? '/saved' : '/');
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
      body: SafeArea(
        child: RecipeData(
          builder: (all) {
            final items = all
                .where(
                  (r) =>
                      (!widget.saved || ids.contains(r.id)) &&
                      r.matches(_query, _meal),
                )
                .toList();
            return RefreshIndicator(
              onRefresh: () async {
                try {
                  ref.invalidate(recipesProvider);
                  await ref.read(recipesProvider.future);
                } catch (_) {
                  // RecipeData displays the provider error and retry button.
                }
              },
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(18),
                    children: [
                      Row(
                        children: [
                          Icon(Icons.eco, color: theme.colorScheme.secondary),
                          const SizedBox(width: 5),
                          Text('Zest', style: theme.textTheme.headlineSmall),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Hi, ${ref.watch(profileProvider)}',
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Switch theme',
                            onPressed: ref.read(darkProvider.notifier).toggle,
                            icon: Icon(
                              ref.watch(darkProvider)
                                  ? Icons.light_mode
                                  : Icons.dark_mode_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        widget.saved ? 'Saved recipes' : 'What’s cooking?',
                        style: theme.textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search recipes or ingredients',
                        ),
                      ),
                      _Meals(
                        selected: _meal,
                        onSelect: (value) => setState(() => _meal = value),
                      ),

                      if (items.isEmpty)
                        Center(
                          child: Text(
                            widget.saved && ids.isEmpty
                                ? 'Bookmark a recipe to save it here.'
                                : 'No matches. Try another search.',
                          ),
                        )
                      else
                        _Grid(items),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Meals extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _Meals({required this.selected, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    const meals = [
      'All',
      'Breakfast',
      'Lunch',
      'Dinner',
      'Snack',
      'Dessert',
      'Side Dish',
      'Appetizer',
      'Beverage',
    ];
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 76,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: meals.length,
        itemBuilder: (context, index) {
          final active = meals[index] == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              showCheckmark: false,
              selected: active,
              selectedColor: colors.primary,
              labelStyle: TextStyle(
                color: active ? colors.onPrimary : colors.primary,
              ),
              shape: const StadiumBorder(),
              label: Text(meals[index]),
              onSelected: (_) => onSelect(meals[index]),
            ),
          );
        },
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  final List<Recipe> items;
  const _Grid(this.items);
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final columns = (constraints.maxWidth / (140 * scale)).floor().clamp(
        1,
        4,
      );
      final width = (constraints.maxWidth - 14 * (columns - 1)) / columns;
      return GridView.builder(
        shrinkWrap: true,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 14,
          mainAxisExtent: width * .92 + 100 * scale,
        ),
        itemBuilder: (_, i) => _Tile(items[i]),
      );
    },
  );
}

class _Tile extends StatelessWidget {
  final Recipe recipe;
  const _Tile(this.recipe);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push('/recipe/${recipe.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1 / .92,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(tag: recipe.id, child: DishPhoto(recipe)),
                  Positioned(right: 3, top: 3, child: SaveButton(recipe.id)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            recipe.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                const Icon(Icons.schedule, size: 15),
                Text(' ${recipe.minutes} min    '),
                Icon(
                  Icons.star_rounded,
                  size: 17,
                  color: theme.colorScheme.secondary,
                ),
                Text(' ${recipe.rating}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
