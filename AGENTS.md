# AGENTS.md

## Project overview

Runway is a local-first Flutter app for forecasting recurring bills against a user's paycheck schedule. Account and expense data are stored with Isar; Supabase is used for authentication, premium status, and support FAQs.

## Project map

- `lib/views/` contains app screens
- `lib/components/` contains reusable UI and onboarding pieces.
- `lib/models/` contains Isar entities, repositories, account state, and expense logic.
- `lib/extensions/` contains date helpers and paycheck/expense snapshot calculations.
- `lib/style/` defines the app theme, accent palettes, and custom `AppColors` theme extension.
- `test/model/` contains the current unit tests for recurring dates and periods.

## Development and verification

- Flutter commands may need write access to the Flutter SDK's `bin/cache` directory.
- Install dependencies with `flutter pub get`.
- Run static checks with `flutter analyze`.
- Run the full test suite with `flutter test`. Add or update tests for changed behavior; especially cover recurring-date boundaries and paycheck forecast calculations.
- Verify Android changes with `flutter build apk --debug`.
- Android builds require the Android SDK and a supported JDK. Use the checked-in Gradle wrapper; keep the wrapper, Android Gradle Plugin, Flutter Gradle plugin, and Kotlin setup compatible. Current Android configuration uses Gradle 9.5.0, AGP 9.3.1, AGP built-in Kotlin, and the legacy AGP DSL for plugin compatibility. Recheck Flutter's migration guidance before changing these settings.
- If changing Isar models, update the source model and regenerate the corresponding checked-in `.g.dart` files with `dart run build_runner build --delete-conflicting-outputs`. Review generated changes; do not hand-edit generated files.

## Dart and Flutter conventions

- Follow `analysis_options.yaml` and the enabled `flutter_lints` rules. Format changed Dart files with `dart format`.
- Use `package:material_ui/material_ui.dart` for Material widgets and theme types. Do not reintroduce `package:flutter/material.dart` imports.
- Keep UI in widgets/components and keep recurring-date, expense, and forecast calculations in the model/extension layer.
- Prefer the existing Provider-based state and Isar repository patterns over introducing another state or persistence system for a small feature.
- Avoid logging account, bill, or amount data; this app handles sensitive financial information.

## Visual design

- Preserve the established Material 3 design, Encode Sans Semi Condensed font, spacing and typography constants in `AppTheme`, and existing light/dark themes.
- Use `AppTheme.buildTheme`, `ColorSet`/`ColorSetProvider`, `context.colors`, and `context.accents` for styling. Keep premium accent palettes and existing gradient treatments working in both brightness modes.
- Avoid adding one-off hard-coded brand colors, spacing, or typography when an existing theme token or accent is appropriate.

## Domain and data guidance

- Recurrence supports daily, weekly, biweekly, monthly, and yearly schedules. Preserve inclusive/exclusive date-window behavior and month-end/leap-year handling when changing date math.
- Keep expense snapshots and paycheck calculations consistent across the dashboard and bills view; add focused model tests when changing their logic.
- Account and expense data also have JSON import/export paths. When changing persisted fields, review Isar generation and JSON serialization/import compatibility together.
- Keep the local-first behavior intact. Do not add a network dependency to core bill entry or forecasting without a clear product requirement.
