import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import 'about_screen.dart';
import 'calculate_screen.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';

/// Main Material 3 navigation shell preserving tab state via IndexedStack.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  int _dashboardRefreshTrigger = 0;
  int _historyRefreshTrigger = 0;
  late final AnimationController _navigationTransition;

  @override
  void initState() {
    super.initState();
    _navigationTransition = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 1,
    );
  }

  @override
  void dispose() {
    _navigationTransition.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
      if (index == 0) {
        _dashboardRefreshTrigger++;
      } else if (index == 2) {
        _historyRefreshTrigger++;
      }
    });
    _navigationTransition.forward(from: 0);
  }

  void _handleCalculationSaved() {
    setState(() {
      _dashboardRefreshTrigger++;
      _historyRefreshTrigger++;
    });
  }

  void _handleHistoryChanged() {
    setState(() {
      _dashboardRefreshTrigger++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onStartCalculate: () => _selectTab(1),
        refreshTrigger: _dashboardRefreshTrigger,
      ),
      CalculateScreen(onCalculationSaved: _handleCalculationSaved),
      HistoryScreen(
        refreshTrigger: _historyRefreshTrigger,
        onHistoryChanged: _handleHistoryChanged,
      ),
      const AboutScreen(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: FadeTransition(
              opacity: Tween<double>(begin: 0.72, end: 1).animate(
                CurvedAnimation(
                  parent: _navigationTransition,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: IndexedStack(index: _selectedIndex, children: screens),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Calculate',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
