import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/database/app_database.dart';

part 'todo_list.freezed.dart';

@freezed
abstract class TodoList with _$TodoList {
  const factory TodoList({
    required int id,
    required String name,
    required DateTime createdAt,
    @Default(0) int pendingCount,
  }) = _TodoList;

  /// Create from Drift-generated row.
  factory TodoList.fromRow(TodoListsTableData row, {int pendingCount = 0}) {
    return TodoList(
      id: row.id,
      name: row.name,
      createdAt: row.createdAt,
      pendingCount: pendingCount,
    );
  }

  /// Convert to Drift companion for inserts.
  static TodoListsTableCompanion toCompanion({required String name}) {
    return TodoListsTableCompanion.insert(name: name);
  }
}
