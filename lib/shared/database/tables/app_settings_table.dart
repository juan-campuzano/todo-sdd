import 'package:drift/drift.dart';

/// Drift table for application settings.
/// Singleton row pattern: only one row with id = 1.
class AppSettingsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get themeMode => intEnum<ThemeModeSetting>().withDefault(
    Constant(ThemeModeSetting.system.index),
  )();
  BoolColumn get notificationsOn =>
      boolean().withDefault(const Constant(true))();
}

/// Persisted theme mode (mirrors AppThemeMode without domain import).
enum ThemeModeSetting { system, light, dark }
