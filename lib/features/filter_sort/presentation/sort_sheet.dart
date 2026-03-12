import 'package:flutter/material.dart';

import '../data/models/filter_preference.dart';

/// Bottom sheet for selecting a sort type.
/// Returns the selected [SortType], or null if dismissed.
class SortSheet extends StatelessWidget {
  const SortSheet({super.key, required this.currentSort});

  final SortType currentSort;

  /// Show the sort sheet and return the selected sort type.
  static Future<SortType?> show(
    BuildContext context, {
    required SortType currentSort,
  }) {
    return showModalBottomSheet<SortType>(
      context: context,
      builder: (context) => SortSheet(currentSort: currentSort),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Sort Tasks',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Divider(),
          RadioGroup<SortType>(
            groupValue: currentSort,
            onChanged: (value) {
              if (value != null) {
                Navigator.of(context).pop(value);
              }
            },
            child: Column(
              children: SortType.values
                  .map(
                    (sort) => RadioListTile<SortType>(
                      title: Text(sort.displayLabel),
                      value: sort,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
