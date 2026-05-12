import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';

/// Material 3 [NavigationBar] with glassmorphic backdrop.
///
/// Uses [NavigationBar] and [NavigationDestination] per official M3 docs:
/// https://api.flutter.dev/flutter/material/NavigationBar-class.html
/// https://api.flutter.dev/flutter/material/NavigationDestination-class.html
///
/// Badges use the [Badge] widget:
/// https://api.flutter.dev/flutter/material/Badge-class.html
class BottomNav extends StatefulWidget {

  const BottomNav({super.key, required this.controller});
  final AppController controller;

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late int _lastSwapsCount;
  late int _lastTasksCount;
  late bool _lastCanViewReports;
  late ViewType _lastView;
  late List<NavigationDestination> _destinations;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    _lastSwapsCount = controller.pendingIncomingSwapsCount;
    _lastTasksCount = controller.pendingTasksCount;
    _lastCanViewReports = controller.hasPermission(Permission.viewReports);
    _lastView = controller.currentView;
    _destinations = _buildDestinations();
    _selectedIndex = _computeIndex(_destinations);
  }

  List<NavigationDestination> _buildDestinations() {
    final controller = widget.controller;
    return <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: controller.pendingIncomingSwapsCount > 0,
          child: const Icon(Icons.calendar_today_outlined),
        ),
        selectedIcon: Badge(
          isLabelVisible: controller.pendingIncomingSwapsCount > 0,
          child: const Icon(Icons.calendar_today_rounded),
        ),
        label: 'Shifts',
      ),
      NavigationDestination(
        icon: Badge(
          isLabelVisible: controller.pendingTasksCount > 0,
          child: const Icon(Icons.people_outline),
        ),
        selectedIcon: Badge(
          isLabelVisible: controller.pendingTasksCount > 0,
          child: const Icon(Icons.people_rounded),
        ),
        label: 'Desk',
      ),
      const NavigationDestination(
        icon: Icon(Icons.shield_outlined),
        selectedIcon: Icon(Icons.shield_rounded),
        label: 'Safety',
      ),
      if (controller.hasPermission(Permission.viewReports))
        const NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: 'Reports',
        ),
    ];
  }

  int _computeIndex(List<NavigationDestination> destinations) {
    final viewIndex = switch (widget.controller.currentView) {
      ViewType.dashboard => 0,
      ViewType.shifts => 1,
      ViewType.concierge => 2,
      ViewType.safety => 3,
      ViewType.reports => 4,
    };
    return viewIndex.clamp(0, destinations.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final swaps = controller.pendingIncomingSwapsCount;
    final tasks = controller.pendingTasksCount;
    final canViewReports = controller.hasPermission(Permission.viewReports);
    final view = controller.currentView;

    if (swaps != _lastSwapsCount ||
        tasks != _lastTasksCount ||
        canViewReports != _lastCanViewReports ||
        view != _lastView) {
      _lastSwapsCount = swaps;
      _lastTasksCount = tasks;
      _lastCanViewReports = canViewReports;
      _lastView = view;
      _destinations = _buildDestinations();
      _selectedIndex = _computeIndex(_destinations);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.8),
        border: Border(
          top: BorderSide(
            color: colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => controller.setView(switch (i) {
              0 => ViewType.dashboard,
              1 => ViewType.shifts,
              2 => ViewType.concierge,
              3 => ViewType.safety,
              _ => ViewType.reports,
            }),
            backgroundColor: Colors.transparent,
            elevation: 0,
            destinations: _destinations,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            indicatorColor: colorScheme.primaryContainer,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}
