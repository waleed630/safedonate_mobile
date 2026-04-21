import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/user_model.dart';

/// Role-aware bottom navigation (mirrors the product brief).
class MainScaffold extends StatelessWidget {
  const MainScaffold({
    super.key,
    required this.currentPath,
    required this.role,
    required this.body,
  });

  final String currentPath;
  final UserRole role;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final paths = <String>[];
    final destinations = <NavigationDestination>[];

    void add(String path, NavigationDestination dest) {
      paths.add(path);
      destinations.add(dest);
    }

    add(
      '/campaigns',
      const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
    );
    if (role == UserRole.admin) {
      add(
        '/admin',
        const NavigationDestination(icon: Icon(Icons.shield_outlined), selectedIcon: Icon(Icons.shield), label: 'Admin'),
      );
    }
    if (role == UserRole.fundraiser || role == UserRole.admin) {
      add(
        '/analytics',
        const NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Analytics'),
      );
    }
    add(
      '/messages',
      const NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat), label: 'Messages'),
    );
    add(
      '/donations',
      const NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Donations'),
    );
    add(
      '/profile',
      const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
    );

    var idx = paths.indexWhere((p) => currentPath == p || currentPath.startsWith('$p/'));
    if (idx < 0) idx = 0;

    return Scaffold(
      body: body,
      floatingActionButton: role == UserRole.fundraiser && currentPath.startsWith('/campaigns')
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/campaigns/create'),
              backgroundColor: AppColors.accent,
              icon: const Icon(Icons.add),
              label: const Text('Create'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx.clamp(0, paths.length - 1),
        onDestinationSelected: (i) => context.go(paths[i]),
        destinations: destinations,
      ),
    );
  }
}
