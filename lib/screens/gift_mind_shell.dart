import 'package:material_ui/material_ui.dart';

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

class _GiftMindShellState extends State<GiftMindShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _tabFadeController;
  late final Animation<double> _tabFadeAnimation;

  @override
  void initState() {
    super.initState();
    _tabFadeController = AnimationController(
      vsync: this,
      duration: AppMotion.micro,
      value: 1.0,
    );
    _tabFadeAnimation = CurvedAnimation(
      parent: _tabFadeController,
      curve: AppMotion.easeOut,
    );
  }

  @override
  void dispose() {
    _tabFadeController.dispose();
    super.dispose();
  }

  void _onSelectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    if (AppMotion.enabled(context)) {
      _tabFadeController.forward(from: 0.35);
    } else {
      _tabFadeController.value = 1.0;
    }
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
    final stack = IndexedStack(
      index: _currentIndex,
      children: pages,
    );

    return Scaffold(
      body: animate
          ? FadeTransition(opacity: _tabFadeAnimation, child: stack)
          : stack,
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
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'People',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event_rounded),
              label: 'Upcoming',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded),
              label: 'Stats',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
