import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/tickets'))       return 1;
    if (loc.startsWith('/chat'))          return 2;
    if (loc.startsWith('/notifications')) return 3;
    if (loc.startsWith('/profile'))       return 4;
    return 0; // /home
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) {
          switch (i) {
            case 0: context.go('/home');          break;
            case 1: context.go('/tickets');       break;
            case 2: context.go('/chat');          break;
            case 3: context.go('/notifications'); break;
            case 4: context.go('/profile');       break;
          }
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.work_outline),
              selectedIcon: const Icon(Icons.work), label: 'nav_jobs'.tr()),
          NavigationDestination(icon: const Icon(Icons.confirmation_number_outlined),
              selectedIcon: const Icon(Icons.confirmation_number), label: 'nav_tickets'.tr()),
          NavigationDestination(icon: const Icon(Icons.chat_bubble_outline),
              selectedIcon: const Icon(Icons.chat_bubble), label: 'nav_chat'.tr()),
          NavigationDestination(icon: const Icon(Icons.notifications_outlined),
              selectedIcon: const Icon(Icons.notifications), label: 'nav_notifications'.tr()),
          NavigationDestination(icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person), label: 'nav_profile'.tr()),
        ],
      ),
    );
  }
}
