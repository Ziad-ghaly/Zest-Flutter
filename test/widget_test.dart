import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zest/main.dart';
import 'package:zest/providers/state.dart';
import 'package:zest/models/recipe.dart';

void main() {
  final recipes = (jsonDecode(
    File('test/sample.json').readAsStringSync(),
  ) as List).map((item) => Recipe.fromJson(item)).toList();
  for (final width in [320, 390, 900]) {
    testWidgets('Onboarding, search, details and saved recipes at $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(
        width.toDouble(),
        width == 320 ? 568 : 844,
      );
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      Widget app() => ProviderScope(
        overrides: [
          storageProvider.overrideWithValue(prefs),
          recipesProvider.overrideWith((ref) async => recipes),
        ],
        child: const Zest(),
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Start cooking'));
      await tester.tap(find.text('Start cooking'));
      await tester.pumpAndSettle();
      expect(find.text('Enter at least two characters.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Ziad');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Switch theme'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'mozzarella');
      await tester.pumpAndSettle();
      expect(find.text(recipes[1].name), findsNothing);
      await tester.ensureVisible(find.text(recipes.first.name));
      await tester.tap(find.text(recipes.first.name));
      await tester.pumpAndSettle();
      expect(find.text('Ingredients'), findsOneWidget);
      await tester.tap(find.byTooltip('Save recipe'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('Saved'))).brightness,
        Brightness.dark,
      );
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text(recipes.first.name), findsOneWidget);
      expect(find.text(recipes[1].name), findsNothing);
    });
  }

  testWidgets('Retry a failed request, then pull down to refresh', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'name': 'Ziad'});
    final prefs = await SharedPreferences.getInstance();
    int calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageProvider.overrideWithValue(prefs),
          recipesProvider.overrideWith((ref) async {
            calls++;
            if (calls == 1) {
              throw Exception('Offline');
            }
            return recipes;
          }),
        ],
        child: const Zest(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text(recipes.first.name), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(calls, 3);
  });
}
