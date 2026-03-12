import 'package:flutter/material.dart';

/// Dialog for creating or renaming a TODO list.
/// Returns the entered name as [String?], or null if cancelled.
///
/// When [initialName] is provided, the dialog is in "rename" mode
/// with the text field pre-filled.
class CreateListDialog extends StatefulWidget {
  const CreateListDialog({super.key, this.initialName});

  /// If non-null, pre-fills the text field (rename mode).
  final String? initialName;

  /// Show this dialog and return the entered name, or null if cancelled.
  static Future<String?> show(BuildContext context, {String? initialName}) {
    return showDialog<String>(
      context: context,
      builder: (context) => CreateListDialog(initialName: initialName),
    );
  }

  @override
  State<CreateListDialog> createState() => _CreateListDialogState();
}

class _CreateListDialogState extends State<CreateListDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  bool get _isRenaming => widget.initialName != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
    if (_isRenaming) {
      // Select all text for easy replacement.
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isRenaming ? 'Rename List' : 'Create New List'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'List name',
            counterText: '',
            border: const OutlineInputBorder(),
            errorMaxLines: 2,
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () => _controller.clear(),
                );
              },
            ),
          ),
          maxLength: 255,
          validator: _validate,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isRenaming ? 'Rename' : 'Create'),
        ),
      ],
    );
  }

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name cannot be empty';
    }
    if (value.trim().length > 255) {
      return 'Name must be 255 characters or less';
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }
}
