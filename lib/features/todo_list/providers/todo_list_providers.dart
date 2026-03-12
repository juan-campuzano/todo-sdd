import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/todo_list.dart';
import '../data/repositories/todo_repository.dart';

/// Provider for all TODO lists with pending counts.
/// keepAlive: persists across navigation.
final todoListsProvider =
    AsyncNotifierProvider<TodoListsNotifier, List<TodoList>>(() {
      return TodoListsNotifier();
    });

class TodoListsNotifier extends AsyncNotifier<List<TodoList>> {
  @override
  FutureOr<List<TodoList>> build() async {
    final repo = ref.watch(todoRepositoryProvider);
    return repo.getAllLists();
  }

  /// Create a new list.
  Future<void> addList(String name) async {
    final repo = ref.read(todoRepositoryProvider);
    try {
      await repo.createList(name.trim());
      ref.invalidateSelf();
      await future;
    } on Exception {
      rethrow;
    }
  }

  /// Rename an existing list.
  Future<void> renameList(int id, String newName) async {
    final repo = ref.read(todoRepositoryProvider);
    try {
      await repo.renameList(id, newName.trim());
      ref.invalidateSelf();
      await future;
    } on Exception {
      rethrow;
    }
  }

  /// Delete a list (cascade deletes items and filter prefs).
  Future<void> deleteList(int id) async {
    final repo = ref.read(todoRepositoryProvider);
    try {
      await repo.deleteList(id);
      ref.invalidateSelf();
      await future;
    } on Exception {
      rethrow;
    }
  }

  /// Refresh pending counts (call after item changes).
  Future<void> refreshCounts() async {
    ref.invalidateSelf();
    await future;
  }
}

/// Currently selected list ID, synced with route :listId parameter.
final selectedListIdProvider = NotifierProvider<SelectedListIdNotifier, int?>(
  () {
    return SelectedListIdNotifier();
  },
);

class SelectedListIdNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) {
    state = id;
  }
}

/// Derived provider: the currently selected TodoList object.
final selectedListProvider = Provider<TodoList?>((ref) {
  final selectedId = ref.watch(selectedListIdProvider);
  final listsAsync = ref.watch(todoListsProvider);

  if (selectedId == null) return null;

  return listsAsync.whenOrNull(
    data: (lists) {
      try {
        return lists.firstWhere((l) => l.id == selectedId);
      } catch (_) {
        return null;
      }
    },
  );
});
