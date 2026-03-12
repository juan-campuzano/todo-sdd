import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../todo_list/data/repositories/todo_repository.dart';
import '../data/models/app_settings.dart';

/// Provider for application settings, backed by Drift database.
final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsNotifier, AppSettings>(() {
      return AppSettingsNotifier();
    });

class AppSettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  FutureOr<AppSettings> build() async {
    final repo = ref.watch(todoRepositoryProvider);
    return repo.getAppSettings();
  }

  /// Update theme mode and persist to DB.
  Future<void> setThemeMode(AppThemeMode mode) async {
    final current = state.value ?? const AppSettings();
    final updated = current.copyWith(themeMode: mode);
    final repo = ref.read(todoRepositoryProvider);
    await repo.saveAppSettings(updated);
    state = AsyncData(updated);
  }

  /// Toggle notifications and persist to DB.
  Future<void> setNotifications({required bool enabled}) async {
    final current = state.value ?? const AppSettings();
    final updated = current.copyWith(notificationsOn: enabled);
    final repo = ref.read(todoRepositoryProvider);
    await repo.saveAppSettings(updated);
    state = AsyncData(updated);
  }
}
