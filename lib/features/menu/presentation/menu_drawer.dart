import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/loading_indicator.dart';
import '../../filter_sort/data/models/filter_preference.dart';
import '../../filter_sort/presentation/filter_sheet.dart';
import '../../filter_sort/presentation/sort_sheet.dart';
import '../../filter_sort/providers/filter_sort_providers.dart';
import '../../todo_list/data/models/todo_list.dart';
import '../../todo_list/data/repositories/todo_repository.dart';
import '../../todo_list/presentation/create_list_dialog.dart';
import '../../todo_list/presentation/delete_confirm_dialog.dart';
import '../../todo_list/providers/todo_list_providers.dart';
import 'empty_state_widget.dart';
import 'menu_list_tile.dart';

/// Main menu drawer showing all TODO lists, empty state,
/// and navigation to settings.
class MenuDrawer extends ConsumerWidget {
  const MenuDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(todoListsProvider);
    final selectedId = ref.watch(selectedListIdProvider);

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(ref: ref),
            const Divider(height: 1),
            Expanded(
              child: listsAsync.when(
                loading: () =>
                    const LoadingIndicator(message: 'Loading lists…'),
                error: (error, _) => Center(
                  child: Text(
                    'Error loading lists:\n$error',
                    textAlign: TextAlign.center,
                  ),
                ),
                data: (lists) {
                  if (lists.isEmpty) {
                    return EmptyStateWidget(
                      onCreateFirst: () => _showCreateDialog(context, ref),
                    );
                  }

                  return ListView.builder(
                    itemCount: lists.length,
                    itemBuilder: (context, index) {
                      final list = lists[index];
                      return MenuListTile(
                        key: ValueKey(list.id),
                        todoList: list,
                        isSelected: list.id == selectedId,
                        onTap: () {
                          ref
                              .read(selectedListIdProvider.notifier)
                              .select(list.id);
                          Navigator.of(context).pop(); // close drawer
                          context.go('/lists/${list.id}');
                        },
                        onLongPress: () => _showContextMenu(
                          context,
                          ref,
                          list,
                          isSelected: list.id == selectedId,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            if (selectedId != null) ...[
              ListTile(
                leading: const Icon(Icons.filter_list),
                title: const Text('Filter'),
                onTap: () => _showFilterSheet(context, ref, selectedId),
              ),
              ListTile(
                leading: const Icon(Icons.sort),
                title: const Text('Sort'),
                onTap: () => _showSortSheet(context, ref, selectedId),
              ),
              const Divider(height: 1),
            ],
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.of(context).pop(); // close drawer
                context.go('/settings');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final name = await CreateListDialog.show(context);
    if (name != null && name.trim().isNotEmpty) {
      try {
        await ref.read(todoListsProvider.notifier).addList(name);
      } on Exception catch (e) {
        if (context.mounted) {
          _showErrorSnackBar(context, 'Failed to create list: $e');
        }
      }
    }
  }

  Future<void> _showFilterSheet(
    BuildContext context,
    WidgetRef ref,
    int listId,
  ) async {
    final pref = ref.read(filterPreferenceProvider(listId)).asData?.value;
    final currentFilter = pref?.filterType ?? FilterType.all;

    final selected = await FilterSheet.show(
      context,
      currentFilter: currentFilter,
    );
    if (selected != null && selected != currentFilter) {
      final current = await ref.read(filterPreferenceProvider(listId).future);
      final repo = ref.read(todoRepositoryProvider);
      await repo.setFilterPreference(
        listId: listId,
        filterType: selected,
        sortType: current.sortType,
      );
      ref.invalidate(filterPreferenceProvider(listId));
    }
  }

  Future<void> _showSortSheet(
    BuildContext context,
    WidgetRef ref,
    int listId,
  ) async {
    final pref = ref.read(filterPreferenceProvider(listId)).asData?.value;
    final currentSort = pref?.sortType ?? SortType.createdAt;

    final selected = await SortSheet.show(context, currentSort: currentSort);
    if (selected != null && selected != currentSort) {
      final current = await ref.read(filterPreferenceProvider(listId).future);
      final repo = ref.read(todoRepositoryProvider);
      await repo.setFilterPreference(
        listId: listId,
        filterType: current.filterType,
        sortType: selected,
      );
      ref.invalidate(filterPreferenceProvider(listId));
    }
  }

  Future<void> _showContextMenu(
    BuildContext context,
    WidgetRef ref,
    TodoList list, {
    required bool isSelected,
  }) async {
    final action = await showModalBottomSheet<_ContextAction>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                list.name,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Rename'),
              onTap: () => Navigator.of(context).pop(_ContextAction.rename),
            ),
            ListTile(
              leading: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.of(context).pop(_ContextAction.delete),
            ),
          ],
        ),
      ),
    );

    if (action == null) return;
    if (!context.mounted) return;

    switch (action) {
      case _ContextAction.rename:
        await _renameList(context, ref, list);
      case _ContextAction.delete:
        await _deleteList(context, ref, list, isSelected: isSelected);
    }
  }

  Future<void> _renameList(
    BuildContext context,
    WidgetRef ref,
    TodoList list,
  ) async {
    final newName = await CreateListDialog.show(
      context,
      initialName: list.name,
    );
    if (newName != null &&
        newName.trim().isNotEmpty &&
        newName.trim() != list.name) {
      try {
        await ref.read(todoListsProvider.notifier).renameList(list.id, newName);
      } on Exception catch (e) {
        if (context.mounted) {
          _showErrorSnackBar(context, 'Failed to rename list: $e');
        }
      }
    }
  }

  Future<void> _deleteList(
    BuildContext context,
    WidgetRef ref,
    TodoList list, {
    required bool isSelected,
  }) async {
    final confirmed = await DeleteConfirmDialog.show(
      context,
      listName: list.name,
    );
    if (!confirmed) return;

    try {
      await ref.read(todoListsProvider.notifier).deleteList(list.id);
    } on Exception catch (e) {
      if (context.mounted) {
        _showErrorSnackBar(context, 'Failed to delete list: $e');
      }
      return;
    }

    // If the deleted list was selected, navigate to the default screen.
    if (isSelected && context.mounted) {
      ref.read(selectedListIdProvider.notifier).select(null);
      context.go('/lists');
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

enum _ContextAction { rename, delete }

/// Drawer header with app title and "Create New List" button.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
      child: Row(
        children: [
          Text('TODO App', style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create New List',
            onPressed: () => _createList(context),
          ),
        ],
      ),
    );
  }

  Future<void> _createList(BuildContext context) async {
    final name = await CreateListDialog.show(context);
    if (name != null && name.trim().isNotEmpty) {
      try {
        await ref.read(todoListsProvider.notifier).addList(name);
      } on Exception catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to create list: $e'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }
}
