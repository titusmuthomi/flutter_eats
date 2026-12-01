# tito_eats

A Flutter 101 project that loads recipes into a polished list UI. Recipes come
from either the Yummly API on RapidAPI or the sibling `flutter-eats-api`
Express server.

## Features

- Recipe feed with image loading and error placeholders
- Search (type a query and submit)
- Pull-to-refresh, retry on error, empty states
- Recipe detail screen (rating, time, servings, ingredients) with hero animation
- Favorites, persisted locally with `shared_preferences`
- Configurable API base URL

## Project layout

```
lib/
  main.dart                      app entry (GetMaterialApp)
  config/api_config.dart         API_BASE_URL / RAPIDAPI_KEY settings
  controllers/favorites_controller.dart   favorites state + persistence
  models/recipe.dart             Recipe model (API + local storage mapping)
  models/recipe.api.dart         HTTP client and feed parser
  views/home.dart                Explore / Favorites tabs, search
  views/recipe_detail.dart       detail screen
  views/widgets/                 RecipeCard, RecipeImage, RecipeList
test/widget_test.dart            widget, model, API parser and favorites tests
```

## Configuration

The API is configured at build time with `--dart-define`; no secrets live in
the source.

| Define          | Meaning                                                   | Default                          |
|-----------------|-----------------------------------------------------------|----------------------------------|
| `API_BASE_URL`  | Base URL; the app requests `<base>/feeds/list?q=<query>`  | `https://yummly2.p.rapidapi.com` |
| `RAPIDAPI_KEY`  | RapidAPI key, required only when the base URL is RapidAPI | (none)                           |

### Using RapidAPI directly

```
flutter run --dart-define=RAPIDAPI_KEY=<your_key>
```

### Using the flutter-eats-api server

The sibling repository `flutter-eats-api` can serve as `API_BASE_URL`. Start the Express server, then point the app at it. The server must serve
`/feeds/list?q=` and return the Yummly feed shape
(`{"feed": [{"content": {"details": {...}}}]}`).

```
# Android emulator (host machine is 10.0.2.2)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
# iOS simulator / desktop / web
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

Plain-HTTP URLs on a physical device or release build may need cleartext
traffic enabled for Android / an ATS exception on iOS. Web builds need CORS
enabled on the server.

## Develop

```
flutter pub get
flutter analyze
flutter test
```

## Tests

`test/widget_test.dart` covers the app shell, `RecipeCard`, the detail page,
`Recipe` parsing and map round-trip, `RecipeApi.parseFeed`, and
`FavoritesController` persistence (using mocked `shared_preferences`). Tests do
not hit the network.

## Known limitations

- Search runs on submit only (no debounce or suggestions) and is not persisted.
- Favorites are stored on-device only; there is no sync.
- Only the first image of a recipe is used; details come from the feed
  response (no separate detail request).
- The app/bundle id is `com.titoeats.app` on all platforms; change it if you
  publish under a different identity. Android release builds are signed with
  the debug keys because a release keystore is private and cannot be
  committed; add your own signing config before publishing.
- `pubspec.lock` has not been regenerated for `shared_preferences`; run
  `flutter pub get` once.
- The `linux/` and `windows/` CMake files keep a Flutter-generated TODO note
  that belongs to the Flutter tool, not this app.
