import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/menu/presentation/menu_drawer.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/todo_list/presentation/todo_list_screen.dart';

/// GoRouter configuration with ShellRoute for persistent Drawer.
final GoRouter router = GoRouter(
  initialLocation: '/lists',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return _ScaffoldWithDrawer(child: child);
      },
      routes: [
        GoRoute(
          path: '/lists',
          builder: (context, state) {
            return const _DefaultScreen();
          },
          routes: [
            GoRoute(
              path: ':listId',
              builder: (context, state) {
                final listId = int.tryParse(
                  state.pathParameters['listId'] ?? '',
                );
                if (listId == null) {
                  return const _DefaultScreen();
                }
                return TodoListScreen(listId: listId);
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
  redirect: (context, state) {
    if (state.matchedLocation == '/') return '/lists';
    return null;
  },
);

/// Shell scaffold with Drawer navigation.
class _ScaffoldWithDrawer extends StatelessWidget {
  const _ScaffoldWithDrawer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TODO App')),
      drawer: const MenuDrawer(),
      body: child,
    );
  }
}

/// Default screen shown when no list is selected.
class _DefaultScreen extends StatelessWidget {
  const _DefaultScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checklist, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Select a list from the menu',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Open the drawer to get started',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
