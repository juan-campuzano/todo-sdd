import 'package:flutter/material.dart';

/// Confirmation dialog before deleting a TODO list.
/// Returns `true` if the user confirms, `null`/`false` otherwise.
class DeleteConfirmDialog extends StatelessWidget {
  const DeleteConfirmDialog({super.key, required this.listName});

  /// Name of the list to be deleted (shown in the message).
  final String listName;

  /// Show this dialog and return whether the user confirmed deletion.
  static Future<bool> show(
    BuildContext context, {
    required String listName,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => DeleteConfirmDialog(listName: listName),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      icon: Icon(
        Icons.warning_amber_rounded,
        color: theme.colorScheme.error,
        size: 36,
      ),
      title: const Text('Delete List?'),
      content: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Are you sure you want to delete '),
            TextSpan(
              text: '"$listName"',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text: '? All tasks in this list will be permanently removed.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
