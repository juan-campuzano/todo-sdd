import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../filter_sort/data/models/filter_preference.dart';
import '../../filter_sort/providers/filter_sort_providers.dart';
import '../data/models/todo_item.dart';
import '../data/models/todo_list.dart';
import '../data/repositories/todo_repository.dart';
import '../providers/todo_list_providers.dart';

/// Provider for items of a specific list, auto-refreshed.
final todoItemsProvider = FutureProvider.family<List<TodoItem>, int>((
  ref,
  listId,
) {
  final repo = ref.watch(todoRepositoryProvider);
  return repo.getItemsForList(listId);
});

/// Screen for displaying a TODO list's items with filter/sort applied.
class TodoListScreen extends ConsumerStatefulWidget {
  const TodoListScreen({super.key, required this.listId});

  final int listId;

  @override
  ConsumerState<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends ConsumerState<TodoListScreen> {
  @override
  void initState() {
    super.initState();
    // Sync the selected list ID provider with the route parameter.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedListIdProvider.notifier).select(widget.listId);
    });
  }

  @override
  void didUpdateWidget(covariant TodoListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listId != widget.listId) {
      ref.read(selectedListIdProvider.notifier).select(widget.listId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedList = ref.watch(selectedListProvider);

    if (selectedList == null) {
      return const Center(child: Text('List not found'));
    }

    return _ListContent(todoList: selectedList);
  }
}

class _ListContent extends ConsumerWidget {
  const _ListContent({required this.todoList});

  final TodoList todoList;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(todoItemsProvider(todoList.id));
    final filterPrefAsync = ref.watch(filterPreferenceProvider(todoList.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            todoList.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: itemsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error: $error')),
            data: (items) {
              final filterPref = filterPrefAsync.asData?.value;
              final filteredItems = _applyFilter(
                items,
                filterPref?.filterType ?? FilterType.all,
              );
              final sortedItems = _applySort(
                filteredItems,
                filterPref?.sortType ?? SortType.createdAt,
              );

              if (sortedItems.isEmpty) {
                return _EmptyTaskState(todoList: todoList);
              }

              return ListView.builder(
                itemCount: sortedItems.length,
                itemBuilder: (context, index) {
                  final item = sortedItems[index];
                  return CheckboxListTile(
                    key: ValueKey(item.id),
                    value: item.isCompleted,
                    title: Text(
                      item.title,
                      style: item.isCompleted
                          ? const TextStyle(
                              decoration: TextDecoration.lineThrough,
                            )
                          : null,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: _buildSubtitle(item),
                    onChanged: (value) async {
                      final repo = ref.read(todoRepositoryProvider);
                      await repo.toggleItem(item.id);
                      ref.invalidate(todoItemsProvider(todoList.id));
                      await ref
                          .read(todoListsProvider.notifier)
                          .refreshCounts();
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget? _buildSubtitle(TodoItem item) {
    final parts = <String>[];
    if (item.dueDate != null) {
      final d = item.dueDate!;
      parts.add('Due: ${d.month}/${d.day}/${d.year}');
    }
    if (item.priority != null) {
      parts.add(item.priority!.name.toUpperCase());
    }
    if (parts.isEmpty) return null;
    return Text(parts.join(' · '));
  }

  List<TodoItem> _applyFilter(List<TodoItem> items, FilterType filterType) {
    return switch (filterType) {
      FilterType.all => items,
      FilterType.active => items.where((i) => !i.isCompleted).toList(),
      FilterType.completed => items.where((i) => i.isCompleted).toList(),
    };
  }

  List<TodoItem> _applySort(List<TodoItem> items, SortType sortType) {
    final sorted = List<TodoItem>.from(items);
    switch (sortType) {
      case SortType.createdAt:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case SortType.dueDate:
        sorted.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
      case SortType.priority:
        sorted.sort((a, b) {
          final aPriority = a.priority?.sortOrder ?? 999;
          final bPriority = b.priority?.sortOrder ?? 999;
          return aPriority.compareTo(bPriority);
        });
    }
    return sorted;
  }
}

class _EmptyTaskState extends StatelessWidget {
  const _EmptyTaskState({required this.todoList});

  final TodoList todoList;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add tasks to "${todoList.name}"',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
