# Code contributing

Thanks for taking a look at Runway. This guide covers running the app and making code changes.

## Prerequisites

- Flutter SDK with a Dart version matching the `^3.11.0` constraint in `pubspec.yaml`
- Android SDK and JDK 17 for Android builds

## Run the app

From the repository root:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter devices
flutter run
```

Choose a device explicitly if needed:

```sh
flutter run -d <device-id>
```

Build an Android debug APK with:

```sh
flutter build apk --debug
```

The Android Gradle wrapper is checked in. Android uses Gradle 9.5.0 and Android Gradle Plugin 9.3.1. Release builds use signing properties from `android/key.properties` when present; do not commit signing credentials.

Support FAQs are bundled in `assets/support_faqs.toml`. Startup, account and bill data, settings, and forecasts work locally without a backend.

## Before submitting code

Run the analyzer and test suite:

```sh
flutter analyze
flutter test
```

Format Dart files you change:

```sh
dart format lib test
```

When changing an Isar model, regenerate its checked-in schema files and review the generated diff:

```sh
dart run build_runner build --delete-conflicting-outputs
```

Update JSON import/export compatibility when changing persisted fields. Add focused tests for changed date, bill, or paycheck forecast behavior, including recurring-date boundaries where relevant.

## Project structure

| Path | Purpose |
| --- | --- |
| `lib/views/` | Home, Bills, account, settings, and support screens |
| `lib/components/` | Reusable dashboard, bill list, forms, navigation, and onboarding widgets |
| `lib/models/` | Isar entities and repositories, account state, recurring dates, and forecast snapshots |
| `lib/extensions/` | Date helpers and bill/paycheck forecast calculations |
| `lib/style/` | Material 3 themes, accent palettes, and app color extensions |
| `lib/utils/` | Date and currency formatting, dialogs, and messages |
| `test/` | Model, repository, forecast, serialization, and widget tests |
| `assets/` | Runway logo and Encode Sans Semi Condensed font family |

## Project conventions

- Keep UI in widgets and components; keep recurring-date and forecast calculations in the model and extension layers.
- Use `package:material_ui/material_ui.dart` for Material widgets and theme types.
- Prefer the existing Provider state and Isar repository patterns.
- Preserve local-first behavior. Core bill entry and forecasts should not depend on a network connection.
- Avoid logging account, bill, or amount data.
- Preserve inclusive/exclusive date-window behavior and month-end/leap-year handling in recurrence calculations.

## Dependencies

### App dependencies

| Package | Used for |
| --- | --- |
| `material_ui` | Material widgets and theme types |
| `provider` | Account and palette state |
| `isar_community`, `isar_community_flutter_libs` | Local database and Flutter platform libraries |
| `path_provider` | Finding the app documents directory for the database |
| `shared_preferences` | Small app settings |
| `file_picker` | Local backup import and export |
| `intl` | Currency and date formatting |
| `flutter_svg` | SVG logo and loading artwork |
| `toml` | Parsing bundled support FAQs |
| `url_launcher` | Opening support email and policy links |
| `cupertino_icons` | Declared icon package; no direct use in `lib/` is currently present |

### Development dependencies

| Package | Used for |
| --- | --- |
| `flutter_test` | Flutter and Dart tests |
| `flutter_lints` | Static analysis rules |
| `isar_community_generator` | Generating Isar collection schemas |
| `build_runner` | Running code generation |
