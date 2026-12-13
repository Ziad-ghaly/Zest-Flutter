# Zest

A Flutter recipe app for Android. Enter your name, explore recipes by meal, search ingredients, open cooking instructions and save favorite dishes. Use the moon button to switch themes and pull down to refresh.

[Download Zest for Android](https://github.com/Ziad-ghaly/Zest-Flutter/releases/latest/download/Zest.apk) · [Arabic code walkthrough](PRACTICAL_AR.md)

| Welcome | Discover | Details | Saved | Dark mode |
|---|---|---|---|---|
| ![Welcome](shots/welcome.png) | ![Discover](shots/discover.png) | ![Recipe](shots/details.png) | ![Saved](shots/saved.png) | ![Dark](shots/dark.png) |

Screenshots use a five-recipe test fixture.

## Run

Use Flutter 3.47.9 with Dart 3.13.7 and an Android SDK. Connect a phone or start an emulator.

```sh
flutter pub get
flutter run
flutter test
dart analyze
flutter build apk --release
```

Output is `build/app/outputs/flutter-apk/app-release.apk`. This classroom release uses the Flutter development signing key.

## How it works

- **go_router** redirects first-time visitors to /welcome. Discover (/) and Saved (/saved) share the Catalog widget. Opening /recipe/:id passes a recipe ID to Details.
- **dio** requests [DummyJSON recipes](https://dummyjson.com/recipes?limit=0). The small catalog of 50 dishes fits in one request so ingredient searches cover every dish. The first five photos are bundled from the DummyJSON CDN. Loading the catalog on a fresh start requires internet access.
- **flutter_riverpod** shares the recipe request and stores profile, favorites and theme state. RecipeData handles loading, errors, retry and empty results. Search and meal selection live inside Catalog.
- **shared_preferences** persists the name, saved IDs and theme. Onboarding does not authenticate an identity.
- Flutter Hero animates the dish photo. RefreshIndicator reloads the catalog. Titles use bundled Roboto Condensed Bold with the license in assets.

Widget tests exercise onboarding, search, navigation, theme and favorites across a new provider scope at three widths. A separate test simulates a network failure, retry and pull-to-refresh.
