import 'package:drift/drift.dart';

import 'todo_lists_table.dart';

/// Drift table definition for filter preferences.
/// Each list has at most one filter preference (unique listId).
class FilterPreferencesTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer().unique().references(
    TodoListsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get filterType =>
      intEnum<FilterType>().withDefault(Constant(FilterType.all.index))();
  IntColumn get sortType =>
      intEnum<SortType>().withDefault(Constant(SortType.createdAt.index))();
}

/// Which tasks to display in a list view.
enum FilterType { all, active, completed }

/// How to order tasks in a list view.
enum SortType { createdAt, dueDate, priority }
