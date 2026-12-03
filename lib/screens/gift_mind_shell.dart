import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import 'dashboard_screen.dart';
import 'people_list_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'upcoming_screen.dart';

/// Root Material 3 NavigationBar shell switching between GiftMind's 5 tabs.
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

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onSelectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'People',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Upcoming',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
