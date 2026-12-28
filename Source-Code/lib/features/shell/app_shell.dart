import "package:material_ui/material_ui.dart";
import "../../theme/theme_controller.dart";
import "../dashboard/dashboard_screen.dart";
import "../board/board_screen.dart";
import "../guides/guides_screen.dart";
import "../activity/activity_screen.dart";
import "../progress/progress_screen.dart";

class AppShell extends StatefulWidget {
  final ThemeController themeController;
  const AppShell({super.key, required this.themeController});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final ValueNotifier<int> _tabRefresh = ValueNotifier<int>(0);

  static const _titles = ["Dashboard", "Board", "Guides", "Activity", "Progress"];

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard_rounded),
      label: "Dashboard",
    ),
    NavigationDestination(
      icon: Icon(Icons.view_kanban_outlined),
      selectedIcon: Icon(Icons.view_kanban_rounded),
      label: "Board",
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book_rounded),
      label: "Guides",
    ),
    NavigationDestination(
      icon: Icon(Icons.psychology_outlined),
      selectedIcon: Icon(Icons.psychology_rounded),
      label: "Activity",
    ),
    NavigationDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights_rounded),
      label: "Progress",
    ),
  ];

  @override
  void dispose() {
    _tabRefresh.dispose();
    super.dispose();
  }

  void _selectTab(int i) {
    if (i < 0 || i >= _titles.length) return;
    setState(() => _index = i);
    _tabRefresh.value++;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(refreshListenable: _tabRefresh, onNavigateTab: _selectTab),
      BoardScreen(refreshListenable: _tabRefresh),
      GuidesScreen(refreshListenable: _tabRefresh),
      ActivityScreen(refreshListenable: _tabRefresh),
      ProgressScreen(refreshListenable: _tabRefresh),
    ];

    final wide = MediaQuery.sizeOf(context).width >= 840;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.health_and_safety_rounded, size: 22, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(width: 8),
            Text(_titles[_index]),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Theme mode (${widget.themeController.mode.name})",
            icon: Icon(_themeIcon(widget.themeController.mode)),
            onPressed: _cycleTheme,
          ),
          IconButton(
            tooltip: "About",
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: "Needora",
              applicationVersion: "1.0.0",
              applicationLegalese:
                  "Offline-first relief request prioritization & readiness companion.\nEducational decision-support tool — confirm with local emergency responders.",
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: _selectTab,
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: Text("Dashboard")),
                      NavigationRailDestination(icon: Icon(Icons.view_kanban_outlined), selectedIcon: Icon(Icons.view_kanban_rounded), label: Text("Board")),
                      NavigationRailDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: Text("Guides")),
                      NavigationRailDestination(icon: Icon(Icons.psychology_outlined), selectedIcon: Icon(Icons.psychology_rounded), label: Text("Activity")),
                      NavigationRailDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: Text("Progress")),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: IndexedStack(index: _index, children: pages)),
                ],
              )
            : IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _selectTab,
              destinations: _destinations,
            ),
    );
  }

  void _cycleTheme() {
    final next = switch (widget.themeController.mode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    widget.themeController.setMode(next);
  }

  IconData _themeIcon(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto_rounded,
        ThemeMode.light => Icons.light_mode_rounded,
        ThemeMode.dark => Icons.dark_mode_rounded,
      };
}
