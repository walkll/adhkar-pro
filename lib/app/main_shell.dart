import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/adhkar/presentation/screens/home_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/statistics/presentation/providers/statistics_providers.dart';
import '../features/statistics/presentation/screens/statistics_screen.dart';
import '../features/statistics/presentation/widgets/milestone_celebration_dialog.dart';
import '../features/tasbeeh/presentation/screens/tasbeeh_screen.dart';
import 'theme/app_colors.dart';

/// Root 4-tab bottom navigation shell hosting Home, Tasbeeh, Statistics, and
/// Settings while listening globally for milestone streak celebrations.
class MainShell extends ConsumerStatefulWidget {
  /// Creates a [MainShell].
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    ref.listen<int?>(pendingMilestoneProvider, (previous, next) {
      if (next != null && mounted) {
        ref.read(pendingMilestoneProvider.notifier).state = null;
        MilestoneCelebrationDialog.show(context, next);
      }
    });

    final pages = <Widget>[
      HomeScreen(
        onOpenStatistics: () => setState(() => _currentIndex = 2),
        onOpenSettings: () => setState(() => _currentIndex = 3),
      ),
      const TasbeehScreen(),
      const StatisticsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded),
            label: 'المسبحة',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'الإحصائيات',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}
