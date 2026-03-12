# Navigation Contract: TODO List Menu

**Feature**: 001-todo-menu | **Date**: 2026-03-12

## Route Definitions

All navigation paths exposed by the menu feature. Uses go_router with ShellRoute.

### Route Table

| Route              | Screen            | Shell | Description                          |
|--------------------|-------------------|-------|--------------------------------------|
| `/`                | Redirect          | —     | Redirects to `/lists`                |
| `/lists`           | EmptyState/Default| Yes   | Shows empty state or default view    |
| `/lists/:listId`   | TodoListScreen    | Yes   | Displays tasks for a specific list   |
| `/settings`        | SettingsScreen    | No    | Full-screen settings (no drawer)     |

### ShellRoute Structure

```
ShellRoute (builder: ScaffoldWithDrawer)
├── /lists           → DefaultScreen
└── /lists/:listId   → TodoListScreen

GoRoute (outside shell)
└── /settings        → SettingsScreen
```

### Parameters

| Parameter | Type   | Source       | Validation               |
|-----------|--------|--------------|--------------------------|
| `:listId` | int    | Path param   | Must be valid TodoList.id; redirect to `/lists` if not found |

---

## Riverpod Provider Contracts

Public providers that other features can depend on.

### Core Providers

| Provider                 | Type                                         | Lifecycle  | Description                                    |
|--------------------------|----------------------------------------------|------------|------------------------------------------------|
| `appDatabaseProvider`    | `Provider<AppDatabase>`                      | keepAlive  | Drift database instance                        |
| `todoListsProvider`      | `AsyncNotifierProvider<..., List<TodoList>>`  | keepAlive  | All TODO lists with pending counts             |
| `selectedListIdProvider` | `NotifierProvider<..., int?>`                | keepAlive  | Currently selected list ID (synced with route)  |
| `selectedListProvider`   | `Provider<TodoList?>`                        | autoDispose| Derived: current list from lists + selectedId   |

### Feature Providers

| Provider                          | Type                                             | Lifecycle  | Description                           |
|-----------------------------------|--------------------------------------------------|------------|---------------------------------------|
| `filterPreferenceProvider(listId)`| `AsyncNotifierProvider.family<..., FilterPref, int>` | autoDispose | Per-list filter/sort preference   |
| `appSettingsProvider`             | `AsyncNotifierProvider<..., AppSettings>`         | keepAlive  | App-level settings (theme, etc.)      |

### Provider Methods (Mutations)

**TodoListsNotifier**:
| Method                       | Parameters            | Returns       | Side Effects                          |
|------------------------------|-----------------------|---------------|---------------------------------------|
| `addList(name)`              | `String name`         | `Future<void>`| Creates list in DB, updates state     |
| `renameList(id, newName)`    | `int id, String name` | `Future<void>`| Updates list in DB, updates state     |
| `deleteList(id)`             | `int id`              | `Future<void>`| Cascade deletes list + items + filter |

**FilterPreferenceNotifier**:
| Method                        | Parameters                    | Returns       | Side Effects                    |
|-------------------------------|-------------------------------|---------------|---------------------------------|
| `setFilter(filterType)`       | `FilterType filterType`       | `Future<void>`| Persists preference to DB       |
| `setSort(sortType)`           | `SortType sortType`           | `Future<void>`| Persists preference to DB       |

**AppSettingsNotifier**:
| Method                        | Parameters                    | Returns       | Side Effects                    |
|-------------------------------|-------------------------------|---------------|---------------------------------|
| `setThemeMode(mode)`          | `ThemeMode mode`              | `Future<void>`| Persists to DB, triggers rebuild|
| `setNotifications(enabled)`   | `bool enabled`                | `Future<void>`| Persists to DB                  |

---

## Widget Contracts

### MenuDrawer

The primary widget exposed by the menu feature.

**Input Props**: None (reads providers internally)

**Rendered Sections**:

| Section           | Condition                   | Content                                      |
|-------------------|-----------------------------|----------------------------------------------|
| Header            | Always                      | App title + "Create New List" button         |
| List Items        | `todoLists.isNotEmpty`      | Scrollable `ListTile` per list               |
| Empty State       | `todoLists.isEmpty`         | Guidance text + "Create First List" button   |
| Divider           | Always                      | Visual separator                             |
| Filter/Sort       | Selected list exists        | "Filter" and "Sort" action tiles             |
| Settings          | Always                      | "Settings" navigation tile                   |

**User Interactions**:

| Interaction            | Trigger          | Action                                    |
|------------------------|------------------|-------------------------------------------|
| Tap list tile          | `onTap`          | Close drawer → navigate to `/lists/:id`   |
| Long-press list tile   | `onLongPress`    | Show context menu (rename/delete)         |
| Tap "Create New List"  | `onTap`          | Show `CreateListDialog`                   |
| Tap "Filter"           | `onTap`          | Show `FilterSheet` (bottom sheet)         |
| Tap "Sort"             | `onTap`          | Show `SortSheet` (bottom sheet)           |
| Tap "Settings"         | `onTap`          | Close drawer → navigate to `/settings`    |

### Dialogs & Sheets

| Widget               | Type          | Input                 | Output                      |
|-----------------------|---------------|-----------------------|-----------------------------|
| `CreateListDialog`   | AlertDialog   | Optional initial name | `String?` (null = cancelled)|
| `DeleteConfirmDialog`| AlertDialog   | List name             | `bool` (true = confirmed)   |
| `FilterSheet`        | BottomSheet   | Current `FilterType`  | `FilterType?`               |
| `SortSheet`          | BottomSheet   | Current `SortType`    | `SortType?`                 |
