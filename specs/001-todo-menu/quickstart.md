# Quickstart: TODO List Menu

**Feature**: 001-todo-menu | **Date**: 2026-03-12

## Prerequisites

- Flutter SDK 3.x installed (`flutter --version`)
- Dart SDK 3.x (bundled with Flutter)
- An iOS Simulator or Android Emulator running, or a physical device connected
- An IDE with Flutter support (VS Code + Flutter extension, or Android Studio)

## 1. Create the Flutter Project

```bash
flutter create todo_app
cd todo_app
```

## 2. Add Dependencies

```bash
# Core dependencies
flutter pub add flutter_riverpod
flutter pub add go_router
flutter pub add drift
flutter pub add sqlite3_flutter_libs
flutter pub add freezed_annotation
flutter pub add path_provider
flutter pub add path

# Dev dependencies (code generation)
flutter pub add --dev drift_dev
flutter pub add --dev build_runner
flutter pub add --dev freezed
flutter pub add --dev mocktail
```

## 3. Generate Code

After defining freezed models and Drift tables:

```bash
dart run build_runner build --delete-conflicting-outputs
```

For continuous generation during development:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

## 4. Run the App

```bash
flutter run
```

## 5. Run Tests

```bash
# Unit and widget tests
flutter test

# Integration tests (requires running device/emulator)
flutter test integration_test/
```

## Key Files to Implement (in order)

1. **Database layer**: `lib/shared/database/tables/` → Define Drift tables, then `lib/shared/database/app_database.dart`
2. **Domain models**: `lib/features/todo_list/data/models/` → freezed models + mapping extensions
3. **Repository**: `lib/features/todo_list/data/repositories/todo_repository.dart`
4. **Providers**: Start with `todo_list_providers.dart`, then `menu_providers.dart`
5. **Router**: `lib/app/router.dart` → ShellRoute with Drawer
6. **Menu UI**: `lib/features/menu/presentation/menu_drawer.dart`
7. **List screen**: `lib/features/todo_list/presentation/todo_list_screen.dart`
8. **Filter/Sort**: `lib/features/filter_sort/`
9. **Settings**: `lib/features/settings/`

## Verification Checklist

- [ ] App launches and shows the Drawer menu
- [ ] Empty state displays when no lists exist
- [ ] Can create a new TODO list from the menu
- [ ] Can navigate to a list by tapping it
- [ ] Can rename a list via long-press context menu
- [ ] Can delete a list with confirmation
- [ ] Filter and sort options work on the active list
- [ ] Settings screen accessible from menu
- [ ] Theme toggle applies immediately
- [ ] All data persists across app restarts
