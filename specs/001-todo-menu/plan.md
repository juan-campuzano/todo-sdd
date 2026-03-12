# Implementation Plan: TODO List Menu

**Branch**: `001-todo-menu` | **Date**: 2026-03-12 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/001-todo-menu/spec.md`

## Summary

Build a navigable menu for a Flutter TODO list application using Riverpod for state management. The menu serves as the primary navigation and action hub — displaying all TODO lists with pending counts, enabling CRUD operations on lists, providing filter/sort controls, and linking to application settings. Local persistence via Drift (SQLite) ensures offline-first operation with type-safe queries and built-in migrations. The menu uses a Drawer pattern with go_router ShellRoute for persistent navigation.

## Technical Context

**Language/Version**: Dart 3.x / Flutter 3.x
**Primary Dependencies**: flutter_riverpod (state management), Drift (SQLite, local database), go_router (navigation), freezed (immutable domain models)
**Storage**: Drift / SQLite (local on-device relational database)
**Testing**: flutter_test (unit + widget tests), integration_test (Flutter integration tests), mocktail (mocking)
**Target Platform**: iOS and Android (mobile-first), with tablet-responsive layout support
**Project Type**: mobile-app
**Performance Goals**: 60 fps UI, menu opens within 200ms, list navigation under 300ms
**Constraints**: Offline-capable (local-only storage), <100MB memory footprint, responsive to 100+ lists
**Scale/Scope**: Single-user, local-only, ~6 screens (menu/drawer, list view, create/edit dialog, settings, filter sheet, sort sheet)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

The project constitution (`.specify/memory/constitution.md`) contains only template placeholders — no project-specific principles or constraints have been defined. Therefore, there are **no gate violations** to evaluate. All design decisions are guided by the feature specification and Flutter/Riverpod best practices.

**Status**: PASS (no constraints defined to violate)

## Project Structure

### Documentation (this feature)

```text
specs/001-todo-menu/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
└── tasks.md             # Phase 2 output (/speckit.tasks command)
```

### Source Code (repository root)

```text
lib/
├── main.dart                    # App entry point, ProviderScope, MaterialApp.router
├── app/
│   ├── app.dart                 # MaterialApp.router configuration
│   ├── router.dart              # GoRouter route definitions
│   └── theme.dart               # Light/dark theme definitions
├── features/
│   ├── menu/
│   │   ├── presentation/
│   │   │   ├── menu_drawer.dart          # Main Drawer widget
│   │   │   ├── menu_list_tile.dart       # Individual list tile in drawer
│   │   │   └── empty_state_widget.dart   # Empty state when no lists
│   │   └── providers/
│   │       └── menu_providers.dart       # Riverpod providers for menu state
│   ├── todo_list/
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── todo_list.dart        # TodoList freezed domain model
│   │   │   │   └── todo_item.dart        # TodoItem freezed domain model
│   │   │   └── repositories/
│   │   │       └── todo_repository.dart  # Drift CRUD operations
│   │   ├── presentation/
│   │   │   ├── todo_list_screen.dart     # List view screen
│   │   │   ├── create_list_dialog.dart   # Create/rename list dialog
│   │   │   └── delete_confirm_dialog.dart # Delete confirmation dialog
│   │   └── providers/
│   │       └── todo_list_providers.dart  # Riverpod providers for list state
│   ├── filter_sort/
│   │   ├── data/
│   │   │   └── models/
│   │   │       └── filter_preference.dart # Filter/sort preference model
│   │   ├── presentation/
│   │   │   ├── filter_sheet.dart         # Filter bottom sheet
│   │   │   └── sort_sheet.dart           # Sort bottom sheet
│   │   └── providers/
│   │       └── filter_sort_providers.dart # Riverpod providers for filter/sort
│   └── settings/
│       ├── data/
│       │   └── models/
│       │       └── app_settings.dart     # Settings model
│       ├── presentation/
│       │   └── settings_screen.dart      # Settings screen
│       └── providers/
│           └── settings_providers.dart   # Riverpod providers for settings
└── shared/
    ├── database/
    │   ├── app_database.dart             # Drift database class + instance provider
    │   └── tables/
    │       ├── todo_lists_table.dart      # Drift table definition for TODO lists
    │       ├── todo_items_table.dart      # Drift table definition for TODO items
    │       └── filter_preferences_table.dart # Drift table definition for filter prefs
    └── widgets/
        └── loading_indicator.dart        # Shared loading widget

test/
├── features/
│   ├── menu/
│   │   └── menu_drawer_test.dart
│   ├── todo_list/
│   │   ├── todo_repository_test.dart
│   │   └── todo_list_screen_test.dart
│   ├── filter_sort/
│   │   └── filter_sort_providers_test.dart
│   └── settings/
│       └── settings_screen_test.dart
└── shared/
    └── database/
        └── app_database_test.dart

integration_test/
└── menu_flow_test.dart
```

**Structure Decision**: Feature-based architecture following Flutter conventions. Each feature (menu, todo_list, filter_sort, settings) is self-contained with its own data, presentation, and providers layers. Riverpod providers replace traditional BLoC/service layers. Shared infrastructure (database, common widgets) lives under `lib/shared/`.

## Complexity Tracking

No constitution violations to justify — constitution contains only template placeholders.
