import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/app_motion.dart';
import 'dashboard_screen.dart';
import 'people_list_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'upcoming_screen.dart';

/// Root Material 3 NavigationBar shell switching smoothly between GiftMind's
/// 5 destinations while preserving per-tab state.
class GiftMindShell extends StatefulWidget {
  const GiftMindShell({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<GiftMindShell> createState() => _GiftMindShellState();
}

class _GiftMindShellState extends State<GiftMindShell> {
  int _currentIndex = 0;

  void _onSelectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        controller: widget.controller,
        onNavigateTab: _onSelectTab,
      ),
      PeopleListScreen(controller: widget.controller),
      UpcomingScreen(controller: widget.controller),
      StatsScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    final animate = AppMotion.enabled(context);

    return Scaffold(
      body: AnimatedSwitcher(
        duration: animate ? AppMotion.micro : Duration.zero,
        switchInCurve: AppMotion.easeOut,
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.adaptiveBorder(context)),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onSelectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(PhosphorIconsRegular.house),
              selectedIcon: Icon(PhosphorIconsFill.house),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(PhosphorIconsRegular.users),
              selectedIcon: Icon(PhosphorIconsFill.users),
              label: 'People',
            ),
            NavigationDestination(
              icon: Icon(PhosphorIconsRegular.calendarHeart),
              selectedIcon: Icon(PhosphorIconsFill.calendarHeart),
              label: 'Upcoming',
            ),
            NavigationDestination(
              icon: Icon(PhosphorIconsRegular.chartBar),
              selectedIcon: Icon(PhosphorIconsFill.chartBar),
              label: 'Stats',
            ),
            NavigationDestination(
              icon: Icon(PhosphorIconsRegular.gearSix),
              selectedIcon: Icon(PhosphorIconsFill.gearSix),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
