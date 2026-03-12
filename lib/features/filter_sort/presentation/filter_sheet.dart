import 'package:flutter/material.dart';

import '../data/models/filter_preference.dart';

/// Bottom sheet for selecting a filter type.
/// Returns the selected [FilterType], or null if dismissed.
class FilterSheet extends StatelessWidget {
  const FilterSheet({super.key, required this.currentFilter});

  final FilterType currentFilter;

  /// Show the filter sheet and return the selected filter type.
  static Future<FilterType?> show(
    BuildContext context, {
    required FilterType currentFilter,
  }) {
    return showModalBottomSheet<FilterType>(
      context: context,
      builder: (context) => FilterSheet(currentFilter: currentFilter),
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
              'Filter Tasks',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Divider(),
          RadioGroup<FilterType>(
            groupValue: currentFilter,
            onChanged: (value) {
              if (value != null) {
                Navigator.of(context).pop(value);
              }
            },
            child: Column(
              children: FilterType.values
                  .map(
                    (filter) => RadioListTile<FilterType>(
                      title: Text(filter.displayLabel),
                      value: filter,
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
