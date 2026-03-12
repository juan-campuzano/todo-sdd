import 'package:drift/drift.dart' hide JsonKey;
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables/todo_items_table.dart' as tables;

part 'todo_item.freezed.dart';

/// Priority enum for domain model layer.
/// Maps to the Drift table's Priority enum.
enum Priority {
  low,
  medium,
  high;

  /// Sort order: high = 1 (first), medium = 2, low = 3 (last).
  int get sortOrder => switch (this) {
    Priority.high => 1,
    Priority.medium => 2,
    Priority.low => 3,
  };

  /// Convert to Drift table enum.
  tables.Priority toDrift() => switch (this) {
    Priority.low => tables.Priority.low,
    Priority.medium => tables.Priority.medium,
    Priority.high => tables.Priority.high,
  };

  /// Convert from Drift table enum.
  static Priority fromDrift(tables.Priority p) => switch (p) {
    tables.Priority.low => Priority.low,
    tables.Priority.medium => Priority.medium,
    tables.Priority.high => Priority.high,
  };
}

@freezed
abstract class TodoItem with _$TodoItem {
  const factory TodoItem({
    required int id,
    required int listId,
    required String title,
    required bool isCompleted,
    required DateTime createdAt,
    DateTime? dueDate,
    Priority? priority,
  }) = _TodoItem;

  /// Create from Drift-generated row.
  factory TodoItem.fromRow(TodoItemsTableData row) {
    return TodoItem(
      id: row.id,
      listId: row.listId,
      title: row.title,
      isCompleted: row.isCompleted,
      createdAt: row.createdAt,
      dueDate: row.dueDate,
      priority: row.priority != null ? Priority.fromDrift(row.priority!) : null,
    );
  }

  /// Convert to Drift companion for inserts/updates.
  static TodoItemsTableCompanion toCompanion({
    required int listId,
    required String title,
    DateTime? dueDate,
    Priority? priority,
  }) {
    return TodoItemsTableCompanion.insert(
      listId: listId,
      title: title,
      dueDate: Value(dueDate),
      priority: Value(priority?.toDrift()),
    );
  }
}
