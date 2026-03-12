import 'package:flutter/material.dart';

import '../../todo_list/data/models/todo_list.dart';

/// A single list tile in the menu drawer.
/// Displays the list name with overflow ellipsis and a pending count badge.
class MenuListTile extends StatelessWidget {
  const MenuListTile({
    super.key,
    required this.todoList,
    required this.isSelected,
    required this.onTap,
    this.onLongPress,
  });

  final TodoList todoList;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: isSelected,
      selectedTileColor: Theme.of(
        context,
      ).colorScheme.primaryContainer.withValues(alpha: 0.3),
      leading: const Icon(Icons.list_alt),
      title: Text(todoList.name, overflow: TextOverflow.ellipsis, maxLines: 1),
      trailing: todoList.pendingCount > 0
          ? Badge(
              label: Text(
                todoList.pendingCount.toString(),
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
            )
          : null,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
