import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/filter_preference.dart';
import '../../todo_list/data/repositories/todo_repository.dart';

/// Family provider for filter/sort preferences per list.
/// Auto-disposes when no longer watched.
final filterPreferenceProvider = FutureProvider.family<FilterPreference, int>((
  ref,
  listId,
) {
  final repo = ref.watch(todoRepositoryProvider);
  return repo.getFilterPreference(listId);
});
