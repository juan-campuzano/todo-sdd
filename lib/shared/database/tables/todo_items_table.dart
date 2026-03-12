import 'package:drift/drift.dart';

import 'todo_lists_table.dart';

/// Drift table definition for TODO items.
/// Maps to the `TodoItem` domain model.
class TodoItemsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId =>
      integer().references(TodoListsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 500)();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get dueDate => dateTime().nullable()();
  IntColumn get priority => intEnum<Priority>().nullable()();
}

/// Priority levels for sorting TODO items.
enum Priority { low, medium, high }
