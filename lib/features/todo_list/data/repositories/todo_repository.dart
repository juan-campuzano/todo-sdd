import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables/app_settings_table.dart';
import '../../../filter_sort/data/models/filter_preference.dart';
import '../../../settings/data/models/app_settings.dart';
import '../models/todo_item.dart';
import '../models/todo_list.dart';

/// Repository handling all Drift CRUD operations for the TODO app.
class TodoRepository {
  TodoRepository(this._db);

  final AppDatabase _db;

  // ── TodoList operations ──

  /// Get all TODO lists with their pending (incomplete) item counts.
  Future<List<TodoList>> getAllLists() async {
    final pendingCount = _db.todoItemsTable.id.count(
      filter: _db.todoItemsTable.isCompleted.equals(false),
    );

    final query =
        _db.selectOnly(_db.todoListsTable).join([
            leftOuterJoin(
              _db.todoItemsTable,
              _db.todoItemsTable.listId.equalsExp(_db.todoListsTable.id),
            ),
          ])
          ..addColumns([
            _db.todoListsTable.id,
            _db.todoListsTable.name,
            _db.todoListsTable.createdAt,
            pendingCount,
          ])
          ..groupBy([_db.todoListsTable.id])
          ..orderBy([OrderingTerm.asc(_db.todoListsTable.createdAt)]);

    final rows = await query.get();
    return rows.map((row) {
      return TodoList(
        id: row.read(_db.todoListsTable.id)!,
        name: row.read(_db.todoListsTable.name)!,
        createdAt: row.read(_db.todoListsTable.createdAt)!,
        pendingCount: row.read(pendingCount)!,
      );
    }).toList();
  }

  /// Get a single list by ID.
  Future<TodoList?> getListById(int id) async {
    final query = _db.select(_db.todoListsTable)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;

    // Get pending count
    final countExpr = _db.todoItemsTable.id.count(
      filter: _db.todoItemsTable.isCompleted.equals(false),
    );
    final countQuery = _db.selectOnly(_db.todoItemsTable)
      ..addColumns([countExpr])
      ..where(_db.todoItemsTable.listId.equals(id));
    final countRow = await countQuery.getSingle();
    final pending = countRow.read(countExpr) ?? 0;

    return TodoList.fromRow(row, pendingCount: pending);
  }

  /// Create a new list. Returns the created list.
  Future<TodoList> createList(String name) async {
    final id = await _db
        .into(_db.todoListsTable)
        .insert(TodoList.toCompanion(name: name));
    final row = await (_db.select(
      _db.todoListsTable,
    )..where((t) => t.id.equals(id))).getSingle();
    return TodoList.fromRow(row);
  }

  /// Rename an existing list.
  Future<void> renameList(int id, String newName) async {
    await (_db.update(_db.todoListsTable)..where((t) => t.id.equals(id))).write(
      TodoListsTableCompanion(name: Value(newName)),
    );
  }

  /// Delete a list (cascade deletes items and filter preferences).
  Future<void> deleteList(int id) async {
    await (_db.delete(_db.todoListsTable)..where((t) => t.id.equals(id))).go();
  }

  // ── TodoItem operations ──

  /// Get all items for a given list.
  Future<List<TodoItem>> getItemsForList(int listId) async {
    final query = _db.select(_db.todoItemsTable)
      ..where((t) => t.listId.equals(listId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(TodoItem.fromRow).toList();
  }

  /// Create a new item in a list.
  Future<TodoItem> createItem({
    required int listId,
    required String title,
    DateTime? dueDate,
    Priority? priority,
  }) async {
    final id = await _db
        .into(_db.todoItemsTable)
        .insert(
          TodoItem.toCompanion(
            listId: listId,
            title: title,
            dueDate: dueDate,
            priority: priority,
          ),
        );
    final row = await (_db.select(
      _db.todoItemsTable,
    )..where((t) => t.id.equals(id))).getSingle();
    return TodoItem.fromRow(row);
  }

  /// Toggle the completion status of an item.
  Future<void> toggleItem(int id) async {
    final row = await (_db.select(
      _db.todoItemsTable,
    )..where((t) => t.id.equals(id))).getSingle();
    await (_db.update(_db.todoItemsTable)..where((t) => t.id.equals(id))).write(
      TodoItemsTableCompanion(isCompleted: Value(!row.isCompleted)),
    );
  }

  /// Delete an item.
  Future<void> deleteItem(int id) async {
    await (_db.delete(_db.todoItemsTable)..where((t) => t.id.equals(id))).go();
  }

  // ── FilterPreference operations ──

  /// Get filter preference for a list, or return defaults.
  Future<FilterPreference> getFilterPreference(int listId) async {
    final query = _db.select(_db.filterPreferencesTable)
      ..where((t) => t.listId.equals(listId));
    final row = await query.getSingleOrNull();
    if (row != null) return FilterPreference.fromRow(row);

    // Return defaults
    return FilterPreference(
      id: 0,
      listId: listId,
      filterType: FilterType.all,
      sortType: SortType.createdAt,
    );
  }

  /// Set filter preference for a list (upsert).
  Future<void> setFilterPreference({
    required int listId,
    required FilterType filterType,
    required SortType sortType,
  }) async {
    await _db
        .into(_db.filterPreferencesTable)
        .insertOnConflictUpdate(
          FilterPreferencesTableCompanion.insert(
            listId: listId,
            filterType: Value(filterType.toDrift()),
            sortType: Value(sortType.toDrift()),
          ),
        );
  }

  // ── AppSettings operations ──

  /// Get app settings (singleton row, id=1). Returns defaults if not found.
  Future<AppSettings> getAppSettings() async {
    final query = _db.select(_db.appSettingsTable)
      ..where((t) => t.id.equals(1));
    final row = await query.getSingleOrNull();
    if (row == null) return const AppSettings();

    return AppSettings(
      themeMode: _themeFromDrift(row.themeMode),
      notificationsOn: row.notificationsOn,
    );
  }

  /// Save app settings (upsert singleton row id=1).
  Future<void> saveAppSettings(AppSettings settings) async {
    await _db
        .into(_db.appSettingsTable)
        .insertOnConflictUpdate(
          AppSettingsTableCompanion(
            id: const Value(1),
            themeMode: Value(_themeToDrift(settings.themeMode)),
            notificationsOn: Value(settings.notificationsOn),
          ),
        );
  }

  AppThemeMode _themeFromDrift(ThemeModeSetting s) => switch (s) {
    ThemeModeSetting.system => AppThemeMode.system,
    ThemeModeSetting.light => AppThemeMode.light,
    ThemeModeSetting.dark => AppThemeMode.dark,
  };

  ThemeModeSetting _themeToDrift(AppThemeMode m) => switch (m) {
    AppThemeMode.system => ThemeModeSetting.system,
    AppThemeMode.light => ThemeModeSetting.light,
    AppThemeMode.dark => ThemeModeSetting.dark,
  };
}

/// Riverpod provider for TodoRepository.
final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TodoRepository(db);
});
