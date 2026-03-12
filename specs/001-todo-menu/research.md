# Research Findings: TODO List Menu

**Feature**: 001-todo-menu | **Date**: 2026-03-12 | **Status**: Complete

---

## 1. Flutter Drawer Best Practices

### Decision: Use `Drawer` widget inside `Scaffold.drawer` with `ListView` for dynamic content

**Rationale:**

- Flutter's built-in `Drawer` widget is the standard Material Design navigation drawer. It handles animation (250ms slide-in), scrim overlay, and back-gesture dismissal out of the box with no custom animation code needed.
- The `Drawer` wraps a `Column` or `ListView`. For this app: a fixed header area (app name/branding), a scrollable `ListView.builder` for dynamic TODO list tiles, a `Divider`, and fixed bottom items (filter/sort, settings).
- `ListView.builder` is mandatory for the list items — it lazily builds only visible tiles, satisfying the 100+ lists performance requirement (SC-005).
- Individual list tiles should use `ListTile` with `title` (list name), `trailing` (pending count badge), `onTap` (navigate), and `onLongPress` (context menu for rename/delete). Truncation of long names is handled via `ListTile`'s built-in `overflow: TextOverflow.ellipsis` on the `Text` widget.
- A `FloatingActionButton` or `IconButton` in the drawer header handles "Create New List."
- Drawer state (open/close) is managed by `Scaffold` automatically via `Scaffold.of(context).openDrawer()` / `Navigator.pop(context)`. No need for a separate state management solution for drawer visibility.
- After a navigation action, call `Navigator.pop(context)` (or `context.pop()`) to close the drawer before navigating, preventing the drawer from remaining open during route transitions.

**Alternatives Considered:**

| Alternative | Why Not |
|---|---|
| `NavigationDrawer` (Material 3) | Viable option, but more opinionated about destination-based navigation. Our drawer has dynamic list items + CRUD actions, not fixed destinations. Standard `Drawer` gives more flexibility. |
| Custom `AnimatedContainer` sidebar | Over-engineering for mobile. Standard Drawer handles animations, gestures, scrim overlay. |
| Bottom Navigation + Drawer hybrid | Unnecessary complexity for a TODO app with one primary hierarchy. |
| `SliverList` inside `CustomScrollView` | Overkill; `ListView.builder` covers the scrolling needs. Slivers are useful for complex scroll effects we don't need. |

**Key Implementation Notes:**

- Empty state: when `todoLists.isEmpty`, replace the `ListView.builder` with a centered `EmptyStateWidget` showing guidance text and a prominent "Create First List" button.
- Loading state: show a `CircularProgressIndicator` (or shimmer) briefly on first load while the database initializes.
- Selected list highlighting: use `ListTile.selected` property bound to comparing the current route's list ID with each tile's list ID.
- Debounce rapid taps: `ListTile.onTap` should guard against double-navigation by checking if the drawer is already closing or using a simple boolean flag.

---

## 2. Riverpod Patterns for Menu State

### Decision: Use `AsyncNotifierProvider` (Riverpod 3.0 unified API) for entity CRUD, `NotifierProvider` for selected-list state

**Rationale:**

Riverpod 3.0 (current stable, released 2025) has unified the API significantly:
- `StateNotifierProvider` and `StateProvider` are **deprecated** (moved to `package:riverpod/legacy.dart`). Do not use for new code.
- `AutoDisposeNotifier`, `FamilyNotifier` are **merged into the base `Notifier` class**. There is only one `Notifier`, one `AsyncNotifier`, one `Ref`.
- The recommended pattern for entity CRUD is an **`AsyncNotifierProvider`** with class-based notifier. The `build()` method loads initial data from the database; public methods (`addList`, `renameList`, `deleteList`) perform mutations and update `state`.

**Provider Architecture for this Feature:**

| Provider | Type | Purpose |
|---|---|---|
| `isarProvider` | `Provider<Isar>` (keepAlive) | Isar database instance, initialized at app startup |
| `todoListsProvider` | `AsyncNotifierProvider<TodoListsNotifier, List<TodoList>>` (keepAlive) | All TODO lists with pending counts. CRUD methods live here. |
| `selectedListIdProvider` | `NotifierProvider<SelectedListIdNotifier, int?>` (keepAlive) | Currently selected list ID. Synced with router state. |
| `selectedListProvider` | `Provider<TodoList?>` | Derived provider that watches `todoListsProvider` + `selectedListIdProvider` and returns the current list. No separate DB call. |
| `filterPreferenceProvider(listId)` | `AsyncNotifierProvider.family` | Per-list filter/sort preferences. Family parameter is the list ID. |

**Key Riverpod 3.0 Patterns Applied:**

1. **Class-based notifiers for side effects**: Riverpod's DO/DON'T guide explicitly says Notifier classes should have public methods for mutations. Function-based providers are for read-only derived state.
2. **`keepAlive: true`** for core data providers: The todo list and database providers should persist for the app's lifetime, not auto-dispose.
3. **`ref.watch` for reactivity**: The drawer widget watches `todoListsProvider` and rebuilds when lists change. `AsyncValue` pattern handles loading/error/data states.
4. **Optimistic updates**: CRUD methods update `state` immediately, then persist to DB. On error, roll back state.
5. **Riverpod 3.0's built-in offline persistence** (experimental): Riverpod 3.0 has a new `persist()` API inside `build()` that caches provider state to a database. This could simplify the Isar integration but is marked experimental. **Recommendation: Do not use for now**; manage Isar persistence explicitly via the repository pattern for stability.

**Code Generation Decision:**

Riverpod's official docs now state: "Only [use code generation] if you already use code-generation for other things." Since this project already uses freezed and (likely) Isar's generator, code generation is a reasonable choice. However, the non-codegen syntax is simpler and faster to iterate on.

**Recommendation**: Use **non-code-generation syntax** for Riverpod providers. The explicit `AsyncNotifierProvider<T, S>` declarations are clear and avoid adding another `build_runner` dependency chain. Use codegen for freezed and Isar only.

**Alternatives Considered:**

| Alternative | Why Not |
|---|---|
| `StateNotifierProvider` | Deprecated in Riverpod 3.0, moved to `legacy.dart`. |
| Riverpod code generation (`@riverpod`) | Adds build_runner complexity; docs no longer strongly recommend it since Dart macros were cancelled. |
| BLoC pattern | Unnecessary boilerplate for this scope. Riverpod Notifiers achieve the same with less code. |
| Riverpod's experimental `persist()` | Not stable; API may change without major version bump. Too risky for production. |

---

## 3. Local Database: Isar Status & Alternatives

### Decision: **Use Drift (SQLite) instead of Isar** for local persistence

**Rationale — Isar is effectively abandoned:**

- Isar v4 was planned but **never released**. The official repo has received only minimal maintenance commits since 2023.
- Community discussions (July 2025) confirm: "It's not coming" (re: v4). The maintainer is doing bare-minimum work.
- A community fork (`isar-community`) exists but lacks the backing and momentum of the original.
- Multiple community members and the accepted answer on GitHub recommend **migrating away from Isar**.
- Freezed + Isar compatibility is a known pain point requiring `build.yaml` ordering hacks and `@Collection(ignore: {'copyWith'})` workarounds.
- Isar requires mutable classes with `late` fields, which conflicts philosophically with freezed's immutable models.

**Why Drift over other alternatives:**

| Database | Pros | Cons | Verdict |
|---|---|---|---|
| **Drift** (SQLite) | Actively maintained; type-safe queries; migrations built-in; reactive streams; works with freezed via converter layer; excellent docs; Riverpod 3.0's official `riverpod_sqflite` uses SQLite | SQL-based (slightly more verbose schema definition) | **Recommended** |
| **ObjectBox** | Fast NoSQL; good Flutter support; actively maintained | Proprietary license for commercial use; binary size overhead; less community adoption than Drift | Good alternative if NoSQL is preferred |
| **Hive** | Simple key-value; fast reads | Limited querying; v2 (Hive CE) has unclear maintenance; no relational queries; poor for TODO-list relationships | Not suitable |
| **Isar** | Fast NoSQL; good DX when it works | Abandoned; v4 never shipped; security concerns from lack of maintenance | **Do not use** |
| **sqflite + manual SQL** | Full control; no codegen | Boilerplate; no type safety; manual mapping | Too low-level |

**Drift-specific advantages for this project:**

1. **Reactive streams**: `watchAll()`, `watchSingle()` integrate naturally with Riverpod's `StreamProvider` or manual `ref.listen`.
2. **Type-safe queries**: Compile-time query validation. Filter/sort operations (FR-009, FR-010) are clean with Drift's query builder.
3. **Schema migrations**: Built-in versioned migrations for evolving the data model.
4. **Multiplatform**: iOS, Android, desktop, web (via `drift/wasm`).
5. **Alignment with Riverpod ecosystem**: Riverpod 3.0's official offline persistence package (`riverpod_sqflite`) uses SQLite/sqflite, signaling the maintainer's preference.

**Impact on plan.md**: The project structure references Isar throughout. This needs updating: rename `isar_database.dart` → `app_database.dart`, update model layer to use Drift table definitions, and update repository patterns.

### Decision (if Isar is retained per project constraints): Use separate model layers

If the team decides to keep Isar despite the risks:

- **Do NOT use freezed models directly as Isar collections.** Isar requires mutable classes with a `late int id` field and no `copyWith` conflicts. freezed generates immutable classes with `copyWith`.
- Use a **two-layer model approach**: freezed models for the domain/presentation layer, separate Isar collection classes for the data layer, with mapping functions between them.
- Configure `build.yaml` so freezed runs before isar_generator.
- Use `@Collection(ignore: {'copyWith'})` annotation on shared models if attempting a single-model approach.

---

## 4. go_router with Drawer Navigation

### Decision: Use `ShellRoute` with a shared `Scaffold` + `Drawer`, route-based list selection

**Rationale:**

- `ShellRoute` is go_router's built-in mechanism for persistent UI elements across routes. It provides an inner `Navigator` while keeping an outer shell (with Drawer) stable.
- The Drawer lives in the `ShellRoute`'s builder, not in individual page widgets. This prevents the Drawer from rebuilding/reanimating on every route change.
- Route structure:

```
/                         → Redirect to /lists or show empty state
/lists                    → Empty state / default view (ShellRoute child)
/lists/:listId            → TodoListScreen for specific list (ShellRoute child)
/settings                 → SettingsScreen (outside ShellRoute, full-screen)
```

- The `:listId` route parameter becomes the source of truth for selected list. The `selectedListIdProvider` reads from the router state, not the other way around.
- go_router 17.x is the current stable version. The package is considered "feature-complete" by the Flutter team, so no breaking changes expected.

**Key Patterns:**

1. **ShellRoute builder**: Returns a `Scaffold` with `drawer: MenuDrawer()` and `body: child` (the routed page).
2. **Drawer closes before navigation**: In `ListTile.onTap`, call `Navigator.pop(context)` to close the drawer, then `context.go('/lists/$listId')`.
3. **Selected list sync**: Use `GoRouterState.of(context)` or a Riverpod provider that reads the current route's `pathParameters['listId']` to highlight the selected list in the drawer.
4. **Settings as separate route**: Settings is a full-screen route outside the `ShellRoute`, so the Drawer is not visible there. Standard push navigation with back button.

**Alternatives Considered:**

| Alternative | Why Not |
|---|---|
| `StatefulShellRoute` | Designed for bottom navigation with separate navigators per tab. Overkill for a Drawer + single content area. |
| No ShellRoute (Drawer in every page) | Drawer rebuilds on every navigation; state loss; duplicated code. |
| `Navigator 2.0` directly | go_router already abstracts this. No benefit to using raw Router/RouteInformationParser. |

---

## 5. Freezed with Database Models

### Decision: Use separate model layers — freezed for domain, Drift tables for persistence

**Rationale:**

- **freezed models are immutable** (`@freezed class` generates unmodifiable classes with `copyWith`, `==`, `hashCode`, `toString`). This is ideal for Riverpod state (which relies on `==` for notifications in 3.0).
- **Database ORMs require mutable or schema-specific classes.** Drift uses Dart table definitions (extending `Table`); Isar uses mutable classes with `@collection`. Neither maps 1:1 to freezed output.
- A clean two-layer approach:

| Layer | Model Type | Purpose |
|---|---|---|
| Domain / Presentation | freezed `@freezed class TodoList` | Used in providers, widgets, business logic. Immutable, value equality. |
| Data / Persistence | Drift `Table` definition + generated row class | Database schema, queries, migrations. |
| Mapping | Extension methods or static factory | `TodoList.fromRow(TodoListRow row)` and `toCompanion()` for inserts/updates. |

**Benefits:**

1. **No coupling** between database schema and domain model. Database schema can evolve independently (add columns, change types) with mapping logic absorbing the change.
2. **Testing**: Domain models can be tested without database dependencies.
3. **Riverpod 3.0 compatibility**: freezed's `==` override ensures `updateShouldNotify` works correctly with Riverpod's unified `==`-based notification system.
4. **No `build.yaml` ordering hacks**: With separate classes, freezed and Drift generators don't interfere with each other.

**If using Isar (not recommended):**

- freezed + Isar in a single class is technically possible but fragile:
  - Requires `@Collection(ignore: {'copyWith'})` and `build.yaml` ordering.
  - The `id` field handling is awkward (freezed makes it `final`; Isar wants `late`).
  - Community reports of breakage across Isar/freezed version updates.
- Two-layer approach is strongly recommended even with Isar.

**Alternatives Considered:**

| Alternative | Why Not |
|---|---|
| Single model for both layers | Coupling, fragile codegen ordering, Isar mutability conflicts |
| json_serializable only (no freezed) | Loses `copyWith`, `==`, `hashCode`, pattern matching, sealed unions |
| Manual data classes | Boilerplate; error-prone `==`/`hashCode`; freezed does this better |

---

## Summary of Decisions

| # | Topic | Decision | Confidence |
|---|---|---|---|
| 1 | Drawer pattern | Standard `Drawer` + `ListView.builder` in `Scaffold.drawer` | High |
| 2 | Riverpod providers | `AsyncNotifierProvider` (Riverpod 3.0) for CRUD; no code generation; `keepAlive` for core providers | High |
| 3 | Local database | **Drift (SQLite)** instead of Isar — Isar is abandoned, Drift is actively maintained and aligned with Riverpod ecosystem | High |
| 4 | Router + Drawer | `ShellRoute` with shared `Scaffold`; route params as source of truth for selected list | High |
| 5 | Model layers | Separate freezed domain models + Drift table definitions; mapping layer between them | High |

## Impact on Plan

The current plan references Isar as the persistence layer. If the Drift recommendation is accepted:

1. Replace `isar` dependency with `drift` + `drift_dev` + `sqlite3_flutter_libs`
2. Rename `lib/shared/database/isar_database.dart` → `lib/shared/database/app_database.dart` (Drift database class)
3. Model files change: `todo_list.dart` and `todo_item.dart` become freezed domain models; a new `lib/shared/database/tables/` directory holds Drift table definitions
4. Repository layer stays the same structurally but uses Drift queries instead of Isar queries
5. Remove `isar_flutter_libs`, `isar`, and `build.yaml` ordering config for Isar generator
