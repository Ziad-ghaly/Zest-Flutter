import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/state.dart';
import 'screens/welcome.dart';
import 'screens/catalog.dart';
import 'screens/details.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [storageProvider.overrideWithValue(prefs)],
      child: const Zest(),
    ),
  );
}

final routerProvider = Provider((ref) {
  final router = GoRouter(
    redirect: (context, state) {
      final welcome = state.uri.path == '/welcome';
      if (ref.read(profileProvider).isEmpty) {
        return welcome ? null : '/welcome';
      }
      return welcome ? '/' : null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const Welcome()),
      GoRoute(path: '/', builder: (_, _) => const Catalog()),
      GoRoute(path: '/saved', builder: (_, _) => const Catalog(saved: true)),
      GoRoute(
        path: '/recipe/:id',
        builder: (_, s) =>
            Details(id: int.tryParse(s.pathParameters['id']!) ?? -1),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class Zest extends ConsumerWidget {
  const Zest({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Zest',
      routerConfig: ref.watch(routerProvider),
      themeMode: ref.watch(darkProvider) ? ThemeMode.dark : ThemeMode.light,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff203d32),
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xffd8eea4) : const Color(0xff203d32),
          surface: dark ? const Color(0xff10231d) : const Color(0xfffffaf2),
          secondary: dark ? const Color(0xffffb891) : const Color(0xffa74422),
        );
    const title = TextStyle(
      fontFamily: 'ZestTitle',
      fontWeight: FontWeight.bold,
    );
    return ThemeData(
      colorScheme: scheme,
      textTheme: TextTheme(
        headlineLarge: title.copyWith(fontSize: 34),
        headlineSmall: title.copyWith(fontSize: 24),
        titleMedium: const TextStyle(fontWeight: FontWeight.bold, height: 1.2),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 54))),
      ),
    );
  }
}
