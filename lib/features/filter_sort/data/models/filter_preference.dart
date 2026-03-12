import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables/filter_preferences_table.dart'
    as tables;

part 'filter_preference.freezed.dart';

/// Which tasks to display in a list view.
enum FilterType {
  all,
  active,
  completed;

  String get displayLabel => switch (this) {
    FilterType.all => 'All Tasks',
    FilterType.active => 'Active',
    FilterType.completed => 'Completed',
  };

  tables.FilterType toDrift() => switch (this) {
    FilterType.all => tables.FilterType.all,
    FilterType.active => tables.FilterType.active,
    FilterType.completed => tables.FilterType.completed,
  };

  static FilterType fromDrift(tables.FilterType f) => switch (f) {
    tables.FilterType.all => FilterType.all,
    tables.FilterType.active => FilterType.active,
    tables.FilterType.completed => FilterType.completed,
  };
}

/// How to order tasks in a list view.
enum SortType {
  createdAt,
  dueDate,
  priority;

  String get displayLabel => switch (this) {
    SortType.createdAt => 'Date Created',
    SortType.dueDate => 'Due Date',
    SortType.priority => 'Priority',
  };

  tables.SortType toDrift() => switch (this) {
    SortType.createdAt => tables.SortType.createdAt,
    SortType.dueDate => tables.SortType.dueDate,
    SortType.priority => tables.SortType.priority,
  };

  static SortType fromDrift(tables.SortType s) => switch (s) {
    tables.SortType.createdAt => SortType.createdAt,
    tables.SortType.dueDate => SortType.dueDate,
    tables.SortType.priority => SortType.priority,
  };
}

@freezed
abstract class FilterPreference with _$FilterPreference {
  const factory FilterPreference({
    required int id,
    required int listId,
    required FilterType filterType,
    required SortType sortType,
  }) = _FilterPreference;

  factory FilterPreference.fromRow(FilterPreferencesTableData row) {
    return FilterPreference(
      id: row.id,
      listId: row.listId,
      filterType: FilterType.fromDrift(row.filterType),
      sortType: SortType.fromDrift(row.sortType),
    );
  }
}
