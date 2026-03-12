import 'package:drift/drift.dart';

/// Drift table definition for TODO lists.
/// Maps to the `TodoList` domain model.
class TodoListsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
