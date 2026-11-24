import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/coop_provider.dart';
import '../../models/user_model.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'dashboard/dashboard_screen.dart';
import 'inventory/inventory_screen.dart';
import 'alerts/alerts_screen.dart';
import 'staff/staff_management_screen.dart';
import 'camera/live_video_screen.dart';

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
                child: const Icon(Icons.notifications_active_rounded, color: AppTheme.dangerRose, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 13),
                    ),
                    Text(
                      event.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.darkTextSecondary, fontSize: 11),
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
    final unacknowledgedAlerts = coop.alerts.where((a) => !a.acknowledged).length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        // Screens list adapts based on Role and Device (Dual-Ledger Inventory is desktop-only)
        final screens = [
          const DashboardScreen(),
          if (isManager) const StaffManagementScreen(),
          if (isDesktop) const InventoryScreen(),
          const AlertsScreen(),
        ];

        final safeIndex = _currentIndex >= screens.length ? 0 : _currentIndex;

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
                // Official Logo Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                    errorBuilder: (context, error, stackTrace) => const AppLogo(height: 22),
                  ),
                ),
                if (isDesktop) ...[
                  const SizedBox(width: 10),
                  const Text(
                    '• IoT Duck Coop & Charity Infaq System',
                    style: TextStyle(fontSize: 11, color: AppTheme.darkTextMuted),
                  ),
                ],
              ],
            ),
            actions: [
              // User Role Dropdown Pill
              PopupMenuButton<UserRole>(
                tooltip: 'Switch Role',
                onSelected: (role) => auth.switchRole(role),
                itemBuilder: (ctx) => const [
                  PopupMenuItem(
                    value: UserRole.farmManager,
                    child: Row(
                      children: [
                        Icon(Icons.admin_panel_settings_rounded, color: AppTheme.primaryTeal, size: 18),
                        SizedBox(width: 8),
                        Text('Farm Manager (Admin)', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: UserRole.caretaker,
                    child: Row(
                      children: [
                        Icon(Icons.engineering_rounded, color: AppTheme.duckYellow, size: 18),
                        SizedBox(width: 8),
                        Text('Caretaker (Field Staff)', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.duckYellow.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.duckYellow.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        auth.isFarmManager ? Icons.admin_panel_settings_rounded : Icons.engineering_rounded,
                        color: AppTheme.duckYellow,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        auth.isFarmManager ? 'Manager' : 'Caretaker',
                        style: const TextStyle(
                          color: AppTheme.duckYellow,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: AppTheme.duckYellow, size: 16),
                    ],
                  ),
                ),
              ),

              // Dedicated Live Camera Feed Shortcut
              IconButton(
                icon: const Icon(Icons.videocam_rounded, color: AppTheme.duckYellow, size: 21),
                tooltip: 'Live Video Feed (ESP32-CAM)',
                padding: const EdgeInsets.symmetric(horizontal: 6),
                constraints: const BoxConstraints(),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LiveVideoScreen()),
                  );
                },
              ),
              const SizedBox(width: 4),

              // Push Notification Engine Test Shortcut
              IconButton(
                icon: const Icon(Icons.notifications_active_rounded, color: AppTheme.primaryTeal, size: 19),
                tooltip: 'Test Push Notifications',
                padding: const EdgeInsets.symmetric(horizontal: 6),
                constraints: const BoxConstraints(),
                onPressed: () async {
                  await NotificationService().sendTestPushNotification();
                },
              ),
              const SizedBox(width: 4),

              // Logout Button
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: AppTheme.darkTextMuted, size: 19),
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
                    border: Border(
                      right: BorderSide(color: Color(0xFF26334D)),
                    ),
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
                    destinations: [
                      const NavigationRailDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded, color: AppTheme.duckYellow),
                        label: Text('Coop'),
                      ),
                      if (isManager)
                        const NavigationRailDestination(
                          icon: Icon(Icons.people_outline_rounded),
                          selectedIcon: Icon(Icons.people_rounded, color: AppTheme.duckYellow),
                          label: Text('Staff'),
                        ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.egg_outlined),
                        selectedIcon: Icon(Icons.egg_rounded, color: AppTheme.duckYellow),
                        label: Text('Dual-Ledger'),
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
                ),
              Expanded(
                child: screens[safeIndex],
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF141A27),
                    border: Border(top: BorderSide(color: Color(0xFF26334D))),
                  ),
                  child: NavigationBar(
                    selectedIndex: safeIndex,
                    backgroundColor: Colors.transparent,
                    indicatorColor: AppTheme.duckYellow.withValues(alpha: 0.25),
                    height: 64,
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                    onDestinationSelected: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    destinations: [
                      const NavigationDestination(
                        icon: Icon(Icons.home_outlined, size: 20),
                        selectedIcon: Icon(Icons.home_rounded, color: AppTheme.duckYellow, size: 22),
                        label: 'Coop',
                      ),
                      if (isManager)
                        const NavigationDestination(
                          icon: Icon(Icons.people_outline_rounded, size: 20),
                          selectedIcon: Icon(Icons.people_rounded, color: AppTheme.duckYellow, size: 22),
                          label: 'Staff',
                        ),
                      NavigationDestination(
                        icon: Badge(
                          isLabelVisible: unacknowledgedAlerts > 0,
                          label: Text('$unacknowledgedAlerts'),
                          backgroundColor: AppTheme.dangerRose,
                          child: const Icon(Icons.notifications_outlined, size: 20),
                        ),
                        selectedIcon: Badge(
                          isLabelVisible: unacknowledgedAlerts > 0,
                          label: Text('$unacknowledgedAlerts'),
                          backgroundColor: AppTheme.dangerRose,
                          child: const Icon(Icons.notifications_rounded, color: AppTheme.duckYellow, size: 22),
                        ),
                        label: 'Alerts',
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
