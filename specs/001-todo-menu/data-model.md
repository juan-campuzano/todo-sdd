# Data Model: TODO List Menu

**Feature**: 001-todo-menu | **Date**: 2026-03-12

## Entity Relationship Diagram

```
┌─────────────────┐       ┌─────────────────┐
│    TodoList      │       │    TodoItem      │
├─────────────────┤       ├─────────────────┤
│ id: int (PK, AI)│──1:N──│ id: int (PK, AI)│
│ name: string    │       │ listId: int (FK) │
│ createdAt: date │       │ title: string    │
└─────────────────┘       │ isCompleted: bool│
                          │ createdAt: date  │
                          │ dueDate: date?   │
                          │ priority: enum?  │
                          └─────────────────┘

┌─────────────────────┐   ┌─────────────────┐
│ FilterPreference    │   │   AppSettings    │
├─────────────────────┤   ├─────────────────┤
│ id: int (PK, AI)    │   │ id: int (PK)    │
│ listId: int (FK, UQ)│   │ themeMode: enum │
│ filterType: enum    │   │ notificationsOn: │
│ sortType: enum      │   │   bool          │
└─────────────────────┘   └─────────────────┘
```

## Entities

### TodoList

A named collection of TODO items that the user creates to organize tasks.

| Field     | Type     | Constraints              | Description                    |
|-----------|----------|--------------------------|--------------------------------|
| id        | int      | Primary key, auto-increment | Unique identifier            |
| name      | string   | Non-empty, max 255 chars | User-given name for the list   |
| createdAt | DateTime | Non-null, default: now   | When the list was created      |

**Relationships**:
- Has many `TodoItem` (one-to-many, cascade delete)
- Has zero or one `FilterPreference` (one-to-one, cascade delete)

**Derived fields** (computed, not stored):
- `pendingCount`: Count of `TodoItem` where `isCompleted == false` for this list

**Validation rules**:
- `name` must be non-empty after trimming whitespace (FR-005)
- `name` length must not exceed 255 characters

---

### TodoItem

A single task belonging to a TODO list.

| Field       | Type      | Constraints              | Description                      |
|-------------|-----------|--------------------------|----------------------------------|
| id          | int       | Primary key, auto-increment | Unique identifier              |
| listId      | int       | Foreign key → TodoList.id, non-null | The parent list           |
| title       | string    | Non-empty, max 500 chars | Task description                 |
| isCompleted | bool      | Non-null, default: false | Whether the task is done         |
| createdAt   | DateTime  | Non-null, default: now   | When the task was created        |
| dueDate     | DateTime? | Nullable                 | Optional deadline for the task   |
| priority    | Priority? | Nullable, enum           | Optional priority level          |

**Relationships**:
- Belongs to one `TodoList` (many-to-one)

**Validation rules**:
- `title` must be non-empty after trimming whitespace
- `dueDate`, if provided, should not be in the past at creation time (warning only, not blocking)

---

### FilterPreference

The saved filter and sort state for a specific list. Persisted so users return to their last view.

| Field      | Type       | Constraints                      | Description                    |
|------------|------------|----------------------------------|--------------------------------|
| id         | int        | Primary key, auto-increment      | Unique identifier              |
| listId     | int        | Foreign key → TodoList.id, unique | One preference per list       |
| filterType | FilterType | Non-null, default: all           | Which tasks to show            |
| sortType   | SortType   | Non-null, default: createdAt     | How to order tasks             |

**Relationships**:
- Belongs to one `TodoList` (one-to-one)

---

### AppSettings

User-level preferences. Singleton row (only one record in the table).

| Field           | Type      | Constraints            | Description                   |
|-----------------|-----------|------------------------|-------------------------------|
| id              | int       | Primary key, value: 1  | Always 1 (singleton)          |
| themeMode       | ThemeMode | Non-null, default: system | Light, dark, or system      |
| notificationsOn | bool      | Non-null, default: true | Whether reminders are enabled |

---

## Enumerations

### Priority

Task priority levels for sorting.

| Value  | Display Label | Sort Order |
|--------|---------------|------------|
| low    | Low           | 3 (last)   |
| medium | Medium        | 2          |
| high   | High          | 1 (first)  |

### FilterType

Which tasks to display in a list view.

| Value     | Display Label  | Behavior                         |
|-----------|----------------|----------------------------------|
| all       | All Tasks      | Show all items                   |
| active    | Active         | Show only `isCompleted == false` |
| completed | Completed      | Show only `isCompleted == true`  |

### SortType

How to order tasks in a list view.

| Value     | Display Label    | Behavior                              |
|-----------|------------------|---------------------------------------|
| createdAt | Date Created     | Newest first (descending)             |
| dueDate   | Due Date         | Earliest due date first; nulls last   |
| priority  | Priority         | High → Medium → Low → null; nulls last|

### ThemeMode

Application visual theme.

| Value  | Behavior                            |
|--------|-------------------------------------|
| system | Follow device OS setting            |
| light  | Always light theme                  |
| dark   | Always dark theme                   |

---

## State Transitions

### TodoItem Completion

```
┌──────────┐    toggle     ┌───────────┐
│  Active   │─────────────▶│ Completed │
│(default)  │◀─────────────│           │
└──────────┘    toggle     └───────────┘
```

- Toggling completion updates `isCompleted` field
- Toggling recomputes the parent list's `pendingCount`
- If a filter is active, the item may appear/disappear from view after toggle

### TodoList Lifecycle

```
                  create
    ┌──────────────────────────────┐
    ▼                              │
┌──────────┐  rename  ┌──────────┐│
│  Exists   │─────────▶│  Exists  ││
│           │◀─────────│(renamed) ││
└──────────┘          └──────────┘│
    │                              │
    │ delete (confirmed)           │
    ▼                              │
┌──────────┐                      │
│ Deleted   │ (cascade: items +    │
│           │  filter pref removed)│
└──────────┘                      │
```

---

## Database Layer Mapping (Drift)

Domain models (freezed) map to Drift tables as follows:

| Domain Model       | Drift Table            | Mapping                                     |
|--------------------|------------------------|----------------------------------------------|
| `TodoList`         | `TodoListsTable`       | `TodoList.fromRow()` / `.toCompanion()`      |
| `TodoItem`         | `TodoItemsTable`       | `TodoItem.fromRow()` / `.toCompanion()`      |
| `FilterPreference` | `FilterPrefsTable`     | `FilterPreference.fromRow()` / `.toCompanion()` |
| `AppSettings`      | `AppSettingsTable`     | `AppSettings.fromRow()` / `.toCompanion()`   |

Foreign key constraints with `ON DELETE CASCADE` ensure referential integrity when a list is deleted.
