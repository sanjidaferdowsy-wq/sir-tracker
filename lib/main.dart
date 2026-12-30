import 'package:flutter/material.dart';
import 'models/sir_request.dart';
import 'screens/home_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/request_form_screen.dart';
import 'screens/requests_screen.dart';
import 'screens/settings_screen.dart';
import 'state/sir_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SirStore();
  runApp(SirTrackerApp(store: store));
  store.init();
}

class SirTrackerApp extends StatelessWidget {
  final SirStore store;

  const SirTrackerApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SIR Tracker',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: store.themeMode,
          home: store.isLoaded
              ? MainShell(store: store)
              : const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final SirStore store;

  const MainShell({super.key, required this.store});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  SirType? _pendingTypeFilter;
  SirStatus? _pendingStatusFilter;

  void _openRequests({SirType? type, SirStatus? status}) {
    setState(() {
      _pendingTypeFilter = type;
      _pendingStatusFilter = status;
      _tabIndex = 1;
    });
  }

  void _openCreateForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RequestFormScreen(store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.s;

    final screens = [
      HomeScreen(
        store: widget.store,
        onOpenRequests: _openRequests,
      ),
      RequestsScreen(
        store: widget.store,
        initialType: _pendingTypeFilter,
        initialStatus: _pendingStatusFilter,
      ),
      ReportsScreen(store: widget.store),
      SettingsScreen(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: screens,
      ),
      floatingActionButton: (_tabIndex == 0 || _tabIndex == 1)
          ? FloatingActionButton.extended(
              onPressed: _openCreateForm,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                s.newRequest,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) {
          setState(() {
            _tabIndex = idx;
            if (idx != 1) {
              _pendingTypeFilter = null;
              _pendingStatusFilter = null;
            }
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: s.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.assignment_outlined),
            selectedIcon: const Icon(Icons.assignment_rounded),
            label: s.navRequests,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: const Icon(Icons.pie_chart_rounded),
            label: s.navReports,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: s.navSettings,
          ),
        ],
      ),
    );
  }
}
