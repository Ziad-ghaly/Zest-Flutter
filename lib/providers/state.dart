import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';

final storageProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('Initialize preferences first'),
);
final serviceProvider = Provider((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  ref.onDispose(() => dio.close(force: true));
  return RecipeService(dio);
});
final recipesProvider = FutureProvider<List<Recipe>>(
  (ref) => ref.watch(serviceProvider).fetch(),
  retry: (count, error) => null,
);

final profileProvider = NotifierProvider<Profile, String>(Profile.new);

class Profile extends Notifier<String> {
  @override
  String build() => ref.watch(storageProvider).getString('name') ?? '';
  Future<bool> save(String name) async {
    final value = name.trim();
    if (await ref.read(storageProvider).setString('name', value)) {
      state = value;
      return true;
    }
    return false;
  }
}

final savedProvider = NotifierProvider<Saved, Set<int>>(Saved.new);

class Saved extends Notifier<Set<int>> {
  @override
  Set<int> build() => (ref.watch(storageProvider).getStringList('saved') ?? [])
      .map(int.parse)
      .toSet();
  Future<bool> toggle(int id) async {
    final next = {...state};
    if (!next.add(id)) {
      next.remove(id);
    }
    final previous = state;
    state = next;
    final ok = await ref
        .read(storageProvider)
        .setStringList('saved', next.map((id) => id.toString()).toList());
    if (!ok && identical(next, state)) {
      state = previous;
    }
    return ok;
  }
}

final darkProvider = NotifierProvider<DarkMode, bool>(DarkMode.new);

class DarkMode extends Notifier<bool> {
  @override
  bool build() => ref.watch(storageProvider).getBool('dark') ?? false;
  void toggle() {
    state = !state;
    ref.read(storageProvider).setBool('dark', state);
  }
}
