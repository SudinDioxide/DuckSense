import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/coop_provider.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'dashboard/dashboard_screen.dart';
import 'monitoring/monitoring_screen.dart';
import 'inventory/inventory_screen.dart';
import 'reports/generate_report_screen.dart';
import 'alerts/alerts_screen.dart';
import 'staff/staff_management_screen.dart';
import 'config/configuration_screen.dart';
import 'camera/live_video_screen.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
  final int badgeCount;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
    this.badgeCount = 0,
  });
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  StreamSubscription? _notifSub;

  @override
  void initState() {
    super.initState();
    _notifSub = NotificationService().onNotification.listen((event) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1E283C),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppTheme.dangerRose, width: 1.2),
          ),
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.dangerRose.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: AppTheme.dangerRose,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      event.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.darkTextSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    });
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final coop = context.watch<CoopProvider>();
    final isManager = auth.isFarmManager;
    final unacknowledgedAlerts = coop.alerts
        .where((a) => !a.acknowledged)
        .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        final navItems = <_NavItem>[
          const _NavItem(
            label: 'Coop',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            screen: DashboardScreen(),
          ),
          const _NavItem(
            label: 'Monitor',
            icon: Icons.monitor_heart_outlined,
            selectedIcon: Icons.monitor_heart_rounded,
            screen: MonitoringScreen(),
          ),
          const _NavItem(
            label: 'Inventory',
            icon: Icons.egg_outlined,
            selectedIcon: Icons.egg_rounded,
            screen: InventoryScreen(),
          ),
          if (isManager)
            const _NavItem(
              label: 'Report',
              icon: Icons.picture_as_pdf_outlined,
              selectedIcon: Icons.picture_as_pdf_rounded,
              screen: GenerateReportScreen(),
            ),
          if (isManager)
            const _NavItem(
              label: 'Staff',
              icon: Icons.people_outline_rounded,
              selectedIcon: Icons.people_rounded,
              screen: StaffManagementScreen(),
            ),
          if (isManager)
            const _NavItem(
              label: 'Config',
              icon: Icons.tune_outlined,
              selectedIcon: Icons.tune_rounded,
              screen: ConfigurationScreen(),
            ),
          _NavItem(
            label: 'Alerts',
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications_rounded,
            screen: const AlertsScreen(),
            badgeCount: unacknowledgedAlerts,
          ),
        ];

        final safeIndex = _currentIndex >= navItems.length ? 0 : _currentIndex;

        return Scaffold(
          backgroundColor: AppTheme.darkBg,
          appBar: AppBar(
            backgroundColor: const Color(0xFF141A27),
            elevation: 0,
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: Color(0xFF26334D)),
            ),
            titleSpacing: isDesktop ? 16 : 12,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.duckYellow.withValues(alpha: 0.35),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 22,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const AppLogo(height: 22),
                  ),
                ),
                if (isDesktop) ...[
                  const SizedBox(width: 10),
                  const Text(
                    '• IoT Duck Coop & Farm Management System',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.darkTextMuted,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.duckYellow.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.duckYellow.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      auth.isFarmManager
                          ? Icons.admin_panel_settings_rounded
                          : Icons.engineering_rounded,
                      color: AppTheme.duckYellow,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      auth.isFarmManager ? 'Farm Manager' : 'Caretaker',
                      style: const TextStyle(
                        color: AppTheme.duckYellow,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop)
                IconButton(
                  icon: const Icon(
                    Icons.videocam_rounded,
                    color: AppTheme.duckYellow,
                    size: 21,
                  ),
                  tooltip: 'Live Video Feed (ESP32-CAM)',
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LiveVideoScreen(),
                      ),
                    );
                  },
                ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.darkTextMuted,
                  size: 19,
                ),
                tooltip: 'Logout',
                padding: const EdgeInsets.symmetric(horizontal: 8),
                constraints: const BoxConstraints(),
                onPressed: () => auth.logout(),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: Row(
            children: [
              if (isDesktop)
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF141A27),
                    border: Border(right: BorderSide(color: Color(0xFF26334D))),
                  ),
                  child: NavigationRail(
                    selectedIndex: safeIndex,
                    backgroundColor: Colors.transparent,
                    labelType: NavigationRailLabelType.all,
                    selectedLabelTextStyle: const TextStyle(
                      color: AppTheme.duckYellow,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                    unselectedLabelTextStyle: const TextStyle(
                      color: AppTheme.darkTextMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    indicatorColor: AppTheme.duckYellow.withValues(alpha: 0.25),
                    onDestinationSelected: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    destinations: navItems.map((item) {
                      return NavigationRailDestination(
                        icon: item.badgeCount > 0
                            ? Badge(
                                label: Text('${item.badgeCount}'),
                                backgroundColor: AppTheme.dangerRose,
                                child: Icon(item.icon),
                              )
                            : Icon(item.icon),
                        selectedIcon: item.badgeCount > 0
                            ? Badge(
                                label: Text('${item.badgeCount}'),
                                backgroundColor: AppTheme.dangerRose,
                                child: Icon(
                                  item.selectedIcon,
                                  color: AppTheme.duckYellow,
                                ),
                              )
                            : Icon(
                                item.selectedIcon,
                                color: AppTheme.duckYellow,
                              ),
                        label: Text(item.label),
                      );
                    }).toList(),
                  ),
                ),
              Expanded(child: navItems[safeIndex].screen),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : Container(
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFF141A27),
                    border: Border(top: BorderSide(color: Color(0xFF26334D))),
                  ),
                  child: Row(
                    children: List.generate(navItems.length, (index) {
                      final item = navItems[index];
                      final isSelected = index == safeIndex;
                      return Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _currentIndex = index),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.duckYellow.withValues(
                                          alpha: 0.22,
                                        )
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: item.badgeCount > 0
                                    ? Badge(
                                        label: Text(
                                          '${item.badgeCount}',
                                          style: const TextStyle(fontSize: 9),
                                        ),
                                        backgroundColor: AppTheme.dangerRose,
                                        child: Icon(
                                          isSelected
                                              ? item.selectedIcon
                                              : item.icon,
                                          size: 20,
                                          color: isSelected
                                              ? AppTheme.duckYellow
                                              : AppTheme.darkTextMuted,
                                        ),
                                      )
                                    : Icon(
                                        isSelected
                                            ? item.selectedIcon
                                            : item.icon,
                                        size: 20,
                                        color: isSelected
                                            ? AppTheme.duckYellow
                                            : AppTheme.darkTextMuted,
                                      ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? AppTheme.duckYellow
                                      : AppTheme.darkTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
        );
      },
    );
  }
}
