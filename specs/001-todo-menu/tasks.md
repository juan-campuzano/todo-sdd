# Tasks: TODO List Menu

**Input**: Design documents from `/specs/001-todo-menu/`
**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/ ✅, quickstart.md ✅

**Tests**: Not explicitly requested in the feature specification. Test tasks are omitted.

**Organization**: Tasks are grouped by user story (P1→P4) to enable independent implementation and testing.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4)
- Exact file paths included for each task

## Path Conventions

- **Mobile (Flutter)**: `lib/` for source, `test/` for tests, `integration_test/` for integration tests
- Feature-based architecture: `lib/features/{feature}/{layer}/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization, dependencies, and tooling

- [ ] T001 Create Flutter project and initialize directory structure per plan.md (`flutter create todo_app`)
- [ ] T002 Add all dependencies per quickstart.md (`flutter_riverpod`, `go_router`, `drift`, `sqlite3_flutter_libs`, `freezed_annotation`, `path_provider`, `path`, dev: `drift_dev`, `build_runner`, `freezed`, `mocktail`)
- [ ] T003 [P] Configure linting rules and analysis options in `analysis_options.yaml`
- [ ] T004 [P] Create feature directory scaffold: `lib/features/menu/`, `lib/features/todo_list/`, `lib/features/filter_sort/`, `lib/features/settings/`, `lib/shared/`, `lib/app/`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Database, domain models, repository, routing, and app shell — MUST be complete before any user story

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Database Layer

- [ ] T005 Define Drift table `TodoListsTable` in `lib/shared/database/tables/todo_lists_table.dart` (id, name, createdAt; per data-model.md)
- [ ] T006 [P] Define Drift table `TodoItemsTable` in `lib/shared/database/tables/todo_items_table.dart` (id, listId FK, title, isCompleted, createdAt, dueDate?, priority?; cascade delete on listId)
- [ ] T007 [P] Define Drift table `FilterPrefsTable` in `lib/shared/database/tables/filter_preferences_table.dart` (id, listId FK unique, filterType, sortType; cascade delete on listId)
- [ ] T008 Create `AppDatabase` class with all tables and `appDatabaseProvider` in `lib/shared/database/app_database.dart`
- [ ] T009 Run `dart run build_runner build --delete-conflicting-outputs` to generate Drift code

### Domain Models (freezed)

- [ ] T010 [P] Create `Priority` enum in `lib/features/todo_list/data/models/todo_item.dart`
- [ ] T011 [P] Create `FilterType` and `SortType` enums in `lib/features/filter_sort/data/models/filter_preference.dart`
- [ ] T012 [P] Create freezed `TodoList` domain model with `fromRow()`/`toCompanion()` mapping in `lib/features/todo_list/data/models/todo_list.dart`
- [ ] T013 [P] Create freezed `TodoItem` domain model with `fromRow()`/`toCompanion()` mapping in `lib/features/todo_list/data/models/todo_item.dart`
- [ ] T014 [P] Create freezed `FilterPreference` domain model with `fromRow()`/`toCompanion()` mapping in `lib/features/filter_sort/data/models/filter_preference.dart`
- [ ] T015 [P] Create freezed `AppSettings` domain model in `lib/features/settings/data/models/app_settings.dart` (ThemeMode enum, notificationsOn bool)
- [ ] T016 Run `dart run build_runner build --delete-conflicting-outputs` to generate freezed code

### Repository

- [ ] T017 Implement `TodoRepository` with Drift CRUD operations in `lib/features/todo_list/data/repositories/todo_repository.dart` (getAllLists, getListById, createList, renameList, deleteList, getItemsForList, createItem, toggleItem, deleteItem, getFilterPreference, setFilterPreference)

### Routing & App Shell

- [ ] T018 Define light/dark themes in `lib/app/theme.dart`
- [ ] T019 [P] Configure `GoRouter` with `ShellRoute` (MenuDrawer scaffold), `/lists`, `/lists/:listId`, and `/settings` routes in `lib/app/router.dart`
- [ ] T020 [P] Create `MaterialApp.router` configuration in `lib/app/app.dart` (reads theme from `appSettingsProvider`)
- [ ] T021 Wire `ProviderScope` and app entry point in `lib/main.dart`
- [ ] T022 [P] Create shared `LoadingIndicator` widget in `lib/shared/widgets/loading_indicator.dart`

**Checkpoint**: Foundation ready — database, models, repository, router, and app shell are functional. User story implementation can now begin.

---

## Phase 3: User Story 1 — View and Navigate TODO Lists (Priority: P1) 🎯 MVP

**Goal**: User opens the menu (Drawer), sees all TODO lists with pending counts, and navigates to any list.

**Independent Test**: Open the app → open the Drawer → see list of TODO lists with names and pending counts → tap a list → navigates to that list's screen → tap a different list → navigates there. If no lists exist, empty state with guidance is shown.

**Acceptance Criteria**: FR-001, FR-002, FR-003, FR-013, FR-014, SC-001, SC-005

### Implementation for User Story 1

- [ ] T023 [US1] Implement `todoListsProvider` (`AsyncNotifierProvider` with `build()` loading all lists, including `pendingCount`) in `lib/features/todo_list/providers/todo_list_providers.dart`
- [ ] T024 [US1] Implement `selectedListIdProvider` (`NotifierProvider<int?>` synced with route `:listId` param) in `lib/features/todo_list/providers/todo_list_providers.dart`
- [ ] T025 [US1] Implement `selectedListProvider` (derived `Provider<TodoList?>` watching lists + selectedId) in `lib/features/todo_list/providers/todo_list_providers.dart`
- [ ] T026 [P] [US1] Create `MenuListTile` widget (list name with `TextOverflow.ellipsis`, trailing pending count badge, `onTap` to navigate, `selected` highlighting) in `lib/features/menu/presentation/menu_list_tile.dart`
- [ ] T027 [P] [US1] Create `EmptyStateWidget` (guidance text + "Create First List" button) in `lib/features/menu/presentation/empty_state_widget.dart`
- [ ] T028 [US1] Create `MenuDrawer` widget (header with app title, `ListView.builder` of `MenuListTile`s, empty state, divider, settings tile) in `lib/features/menu/presentation/menu_drawer.dart`
- [ ] T029 [US1] Create `TodoListScreen` placeholder (displays list name and tasks; full implementation is incremental) in `lib/features/todo_list/presentation/todo_list_screen.dart`
- [ ] T030 [US1] Wire `MenuDrawer` into the `ShellRoute` builder in `lib/app/router.dart`
- [ ] T031 [US1] Handle loading state (show `LoadingIndicator` while `todoListsProvider` is loading) and debounce rapid taps in drawer in `lib/features/menu/presentation/menu_drawer.dart`

**Checkpoint**: User Story 1 complete — app launches with a Drawer showing all lists (or empty state), user can tap to navigate between lists. Core menu value delivered (MVP).

---

## Phase 4: User Story 2 — Create and Manage TODO Lists (Priority: P2)

**Goal**: User creates new lists, renames existing lists, and deletes lists with confirmation — all from the menu.

**Independent Test**: Tap "Create New List" → enter name → list appears in drawer. Long-press a list → rename it → name updates. Long-press → delete → confirm → list removed and tasks cascade-deleted. Try creating with empty name → validation error shown.

**Acceptance Criteria**: FR-004, FR-005, FR-006, FR-007, FR-008, SC-002, SC-003, SC-006

### Implementation for User Story 2

- [ ] T032 [P] [US2] Create `CreateListDialog` (`AlertDialog` with `TextField`, validation for non-empty name, returns `String?`) in `lib/features/todo_list/presentation/create_list_dialog.dart`
- [ ] T033 [P] [US2] Create `DeleteConfirmDialog` (`AlertDialog` showing list name, returns `bool`) in `lib/features/todo_list/presentation/delete_confirm_dialog.dart`
- [ ] T034 [US2] Add CRUD mutation methods (`addList`, `renameList`, `deleteList`) to `TodoListsNotifier` in `lib/features/todo_list/providers/todo_list_providers.dart`
- [ ] T035 [US2] Add "Create New List" button to `MenuDrawer` header that opens `CreateListDialog` in `lib/features/menu/presentation/menu_drawer.dart`
- [ ] T036 [US2] Add long-press context menu on `MenuListTile` with rename/delete options in `lib/features/menu/presentation/menu_list_tile.dart`
- [ ] T037 [US2] Wire rename flow: long-press → "Rename" → `CreateListDialog` (pre-filled) → `renameList()` in `lib/features/menu/presentation/menu_list_tile.dart`
- [ ] T038 [US2] Wire delete flow: long-press → "Delete" → `DeleteConfirmDialog` → `deleteList()` → show empty state if last list removed in `lib/features/menu/presentation/menu_list_tile.dart`
- [ ] T039 [US2] Handle navigation after delete: if deleted list was selected, redirect to `/lists` in `lib/features/menu/presentation/menu_list_tile.dart`

**Checkpoint**: User Story 2 complete — full CRUD for lists. Users can create, rename, and delete lists from the drawer. Combined with US1, this delivers a fully navigable and manageable list structure.

---

## Phase 5: User Story 3 — Filter and Sort Tasks (Priority: P3)

**Goal**: User applies filters (all/active/completed) and sort orders (creation date/due date/priority) to the current list, and preferences persist per list.

**Independent Test**: Add tasks with varying completion status, due dates, and priorities → open Filter sheet → select "Active" → only incomplete tasks shown → open Sort sheet → select "Due Date" → tasks reorder → navigate away and back → filter/sort still applied.

**Acceptance Criteria**: FR-009, FR-010, FR-011, SC-004

### Implementation for User Story 3

- [ ] T040 [US3] Implement `filterPreferenceProvider(listId)` (`AsyncNotifierProvider.family`) in `lib/features/filter_sort/providers/filter_sort_providers.dart`
- [ ] T041 [P] [US3] Create `FilterSheet` (bottom sheet listing `FilterType` options, returns selected `FilterType?`) in `lib/features/filter_sort/presentation/filter_sheet.dart`
- [ ] T042 [P] [US3] Create `SortSheet` (bottom sheet listing `SortType` options, returns selected `SortType?`) in `lib/features/filter_sort/presentation/sort_sheet.dart`
- [ ] T043 [US3] Add "Filter" and "Sort" action tiles to `MenuDrawer` (visible only when a list is selected) in `lib/features/menu/presentation/menu_drawer.dart`
- [ ] T044 [US3] Wire filter/sort selection: tapping Filter/Sort tiles opens respective sheet → applies preference via `filterPreferenceProvider` in `lib/features/menu/presentation/menu_drawer.dart`
- [ ] T045 [US3] Apply filter and sort to `TodoListScreen` task display (watch `filterPreferenceProvider`, filter/sort items from repository accordingly) in `lib/features/todo_list/presentation/todo_list_screen.dart`

**Checkpoint**: User Story 3 complete — filter/sort is functional, persisted per list, and visible on the todo list screen.

---

## Phase 6: User Story 4 — Application Settings (Priority: P4)

**Goal**: User navigates to settings from the menu, toggles theme (light/dark/system), and adjusts notification preferences. Changes persist across restarts.

**Independent Test**: Open drawer → tap "Settings" → settings screen appears → toggle theme to dark → app immediately shows dark theme → close settings → reopen app → dark theme still active.

**Acceptance Criteria**: FR-012, SC-006

### Implementation for User Story 4

- [ ] T046 [US4] Define Drift table for `AppSettings` (singleton row: id=1, themeMode, notificationsOn) in `lib/shared/database/tables/app_settings_table.dart` and register in `AppDatabase`
- [ ] T047 [US4] Run `dart run build_runner build --delete-conflicting-outputs` to regenerate Drift code with AppSettings table
- [ ] T048 [US4] Implement `appSettingsProvider` (`AsyncNotifierProvider` with `setThemeMode`, `setNotifications`) in `lib/features/settings/providers/settings_providers.dart`
- [ ] T049 [US4] Create `SettingsScreen` (theme toggle: system/light/dark radio buttons, notification toggle switch) in `lib/features/settings/presentation/settings_screen.dart`
- [ ] T050 [US4] Wire theme reactivity: `app.dart` watches `appSettingsProvider` and applies `ThemeMode` to `MaterialApp.router` in `lib/app/app.dart`
- [ ] T051 [US4] Ensure "Settings" tile in `MenuDrawer` navigates to `/settings` route (closes drawer first) in `lib/features/menu/presentation/menu_drawer.dart`

**Checkpoint**: User Story 4 complete — settings screen accessible, theme and notification preferences persist across app restarts.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Edge cases, performance, cleanup, and validation across all user stories

- [ ] T052 [P] Handle long list names with `TextOverflow.ellipsis` and max 255 char validation across all input fields in `lib/features/menu/presentation/menu_list_tile.dart` and `lib/features/todo_list/presentation/create_list_dialog.dart`
- [ ] T053 [P] Optimize `ListView.builder` in `MenuDrawer` for 100+ lists performance (verify lazy rendering, add key to tiles) in `lib/features/menu/presentation/menu_drawer.dart`
- [ ] T054 [P] Add error handling and user-facing error states (SnackBar) for database failures across providers
- [ ] T055 Code cleanup: remove unused imports, ensure consistent naming, verify all providers are properly scoped (`keepAlive` vs `autoDispose`)
- [ ] T056 Run `quickstart.md` verification checklist end-to-end: app launches, empty state, create list, navigate, rename, delete, filter, sort, settings, persistence

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion — **BLOCKS all user stories**
- **User Stories (Phases 3–6)**: All depend on Foundational phase completion
  - User stories can proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3 → P4)
- **Polish (Phase 7)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) — No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) — Adds CRUD to the same `MenuDrawer` from US1, but independently testable
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) — Adds filter/sort to `MenuDrawer` and `TodoListScreen`, independently testable
- **User Story 4 (P4)**: Can start after Foundational (Phase 2) — Completely independent (new screen, new table, new provider)

### Within Each User Story

- Models/enums before providers
- Providers before UI widgets
- Individual widgets before integration into `MenuDrawer`
- Core implementation before edge-case handling

### Parallel Opportunities

- T003 and T004 can run in parallel (Setup phase)
- T005, T006, T007 can run in parallel (different table files)
- T010–T015 can run in parallel (different model files)
- T018, T019, T020, T022 can run in parallel (different app files)
- T026 and T027 can run in parallel (different widget files)
- T032 and T033 can run in parallel (different dialog files)
- T041 and T042 can run in parallel (different sheet files)
- Once Foundational completes, US1–US4 can start in parallel (different features)

---

## Parallel Example: User Story 1

```
# Launch these widgets in parallel (different files):
T026: Create MenuListTile in lib/features/menu/presentation/menu_list_tile.dart
T027: Create EmptyStateWidget in lib/features/menu/presentation/empty_state_widget.dart

# Then integrate sequentially:
T028: Create MenuDrawer (depends on T026, T027)
T030: Wire MenuDrawer into ShellRoute (depends on T028)
```

## Parallel Example: User Story 2

```
# Launch these dialogs in parallel (different files):
T032: Create CreateListDialog in lib/features/todo_list/presentation/create_list_dialog.dart
T033: Create DeleteConfirmDialog in lib/features/todo_list/presentation/delete_confirm_dialog.dart

# Then wire sequentially:
T034: Add CRUD methods to provider (depends on T032, T033 for UI flow)
T035–T039: Wire interactions (depends on T034)
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL — blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently — app launches, drawer shows lists, navigation works
5. Deploy/demo if ready

### Incremental Delivery

1. Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → **MVP delivered** (view & navigate)
3. Add User Story 2 → Test independently → List management added
4. Add User Story 3 → Test independently → Filter/sort added
5. Add User Story 4 → Test independently → Settings added
6. Polish → Final validation
7. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Once Foundational is done:
   - Developer A: User Story 1 (P1 — MVP)
   - Developer B: User Story 4 (P4 — fully independent)
   - Developer C: User Story 2 (P2 — extends drawer)
3. User Story 3 can start once US1's `TodoListScreen` exists (to apply filters)

---

## Notes

- [P] tasks = different files, no dependencies on other in-progress tasks
- [US*] label maps task to specific user story for traceability
- Each user story is independently completable and testable
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- The spec does not request tests explicitly — test tasks are omitted but can be added later
- `build_runner` tasks (T009, T016, T047) must run after their respective code changes
