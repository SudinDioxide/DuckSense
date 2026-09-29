import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/coop_provider.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'dashboard/dashboard_screen.dart';
import 'inventory/inventory_screen.dart';
import 'analytics/analytics_screen.dart';
import 'alerts/alerts_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    InventoryScreen(),
    AnalyticsScreen(),
    AlertsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final coop = context.watch<CoopProvider>();
    final user = auth.currentUser;
    final unacknowledgedAlerts = coop.alerts.where((a) => !a.acknowledged).length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        return Scaffold(
          backgroundColor: AppTheme.darkBg,
          appBar: AppBar(
            backgroundColor: AppTheme.darkBg,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.duckYellow.withValues(alpha: 0.25),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 22,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const AppLogo(height: 22),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DuckSense',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.darkTextPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'IoT Duck Coop & Charity Infaq System',
                      style: TextStyle(fontSize: 10, color: AppTheme.darkTextMuted),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              // Role Switcher & User Pill
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.darkCardBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      auth.isFarmManager ? Icons.admin_panel_settings_rounded : Icons.engineering_rounded,
                      color: auth.isFarmManager ? AppTheme.primaryTeal : AppTheme.accentAmber,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      user?.roleDisplayName ?? 'User',
                      style: TextStyle(
                        color: auth.isFarmManager ? AppTheme.primaryTeal : AppTheme.accentAmber,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<UserRole>(
                      tooltip: 'Switch Demo Role',
                      icon: const Icon(Icons.swap_horiz_rounded, size: 16, color: AppTheme.darkTextMuted),
                      padding: EdgeInsets.zero,
                      onSelected: (role) {
                        auth.switchRole(role);
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: UserRole.farmManager,
                          child: Text('Switch to Farm Manager (Admin)'),
                        ),
                        const PopupMenuItem(
                          value: UserRole.caretaker,
                          child: Text('Switch to Caretaker (Field Staff)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.logout_rounded, color: AppTheme.darkTextMuted, size: 20),
                tooltip: 'Logout',
                onPressed: () => auth.logout(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (isDesktop)
                NavigationRail(
                  selectedIndex: _currentIndex,
                  backgroundColor: AppTheme.darkBg,
                  labelType: NavigationRailLabelType.all,
                  selectedLabelTextStyle: const TextStyle(
                    color: AppTheme.primaryTeal,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: AppTheme.darkTextMuted,
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                  indicatorColor: AppTheme.duckYellow.withValues(alpha: 0.2),
                  onDestinationSelected: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded, color: AppTheme.duckYellow),
                      label: Text('Dashboard'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.volunteer_activism_outlined),
                      selectedIcon: Icon(Icons.volunteer_activism_rounded, color: AppTheme.duckYellow),
                      label: Text('Dual-Ledger'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.analytics_outlined),
                      selectedIcon: Icon(Icons.analytics_rounded, color: AppTheme.duckYellow),
                      label: Text('Analytics'),
                    ),
                    NavigationRailDestination(
                      icon: Badge(
                        isLabelVisible: unacknowledgedAlerts > 0,
                        label: Text('$unacknowledgedAlerts'),
                        backgroundColor: AppTheme.dangerRose,
                        child: const Icon(Icons.notifications_outlined),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: unacknowledgedAlerts > 0,
                        label: Text('$unacknowledgedAlerts'),
                        backgroundColor: AppTheme.dangerRose,
                        child: const Icon(Icons.notifications_rounded, color: AppTheme.duckYellow),
                      ),
                      label: const Text('Alerts'),
                    ),
                  ],
                ),
              Expanded(
                child: _screens[_currentIndex],
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _currentIndex,
                  backgroundColor: AppTheme.darkCard,
                  indicatorColor: AppTheme.duckYellow.withValues(alpha: 0.2),
                  onDestinationSelected: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded, color: AppTheme.duckYellow),
                      label: 'Dashboard',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.volunteer_activism_outlined),
                      selectedIcon: Icon(Icons.volunteer_activism_rounded, color: AppTheme.duckYellow),
                      label: 'Dual Ledger',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.analytics_outlined),
                      selectedIcon: Icon(Icons.analytics_rounded, color: AppTheme.duckYellow),
                      label: 'Analytics',
                    ),
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: unacknowledgedAlerts > 0,
                        label: Text('$unacknowledgedAlerts'),
                        backgroundColor: AppTheme.dangerRose,
                        child: const Icon(Icons.notifications_outlined),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: unacknowledgedAlerts > 0,
                        label: Text('$unacknowledgedAlerts'),
                        backgroundColor: AppTheme.dangerRose,
                        child: const Icon(Icons.notifications_rounded, color: AppTheme.duckYellow),
                      ),
                      label: 'Alerts',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
