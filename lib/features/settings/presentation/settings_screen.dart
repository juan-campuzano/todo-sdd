import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_providers.dart';
import '../data/models/app_settings.dart';

/// Settings screen with theme toggle and notification preferences.
/// Full implementation in Phase 6 (T049). This is a functional placeholder.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (settings) => ListView(
          children: [
            const _SectionHeader(title: 'Appearance'),
            RadioGroup<AppThemeMode>(
              groupValue: settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  ref.read(appSettingsProvider.notifier).setThemeMode(value);
                }
              },
              child: Column(
                children: AppThemeMode.values
                    .map(
                      (mode) => RadioListTile<AppThemeMode>(
                        title: Text(mode.displayLabel),
                        value: mode,
                      ),
                    )
                    .toList(),
              ),
            ),
            const Divider(),
            const _SectionHeader(title: 'Notifications'),
            SwitchListTile(
              title: const Text('Enable Notifications'),
              subtitle: const Text('Get reminders for due tasks'),
              value: settings.notificationsOn,
              onChanged: (value) {
                ref
                    .read(appSettingsProvider.notifier)
                    .setNotifications(enabled: value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
