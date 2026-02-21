import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';

/// Material 3 navigation bar with glassmorphic effect.
/// 
/// Uses NavigationBar component from Material 3.
class BottomNav extends StatelessWidget {
  final AppController controller;

  const BottomNav({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    
    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: isDark 
          ? theme.colorScheme.surface.withOpacity(0.8) 
          : theme.colorScheme.surface.withOpacity(0.8),
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.1),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                isActive: controller.currentView == ViewType.dashboard,
                hasBadge: false,
                onTap: () => controller.setView(ViewType.dashboard),
              ),
              _NavItem(
                icon: Icons.calendar_today_outlined,
                activeIcon: Icons.calendar_today_rounded,
                label: 'Shifts',
                isActive: controller.currentView == ViewType.shifts,
                hasBadge: controller.pendingIncomingSwapsCount > 0,
                onTap: () => controller.setView(ViewType.shifts),
              ),
              _NavItem(
                icon: Icons.people_outline,
                activeIcon: Icons.people_rounded,
                label: 'Desk',
                isActive: controller.currentView == ViewType.concierge,
                hasBadge: controller.pendingTasksCount > 0,
                onTap: () => controller.setView(ViewType.concierge),
              ),
              _NavItem(
                icon: Icons.shield_outlined,
                activeIcon: Icons.shield_rounded,
                label: 'Safety',
                isActive: controller.currentView == ViewType.safety,
                hasBadge: false,
                onTap: () => controller.setView(ViewType.safety),
              ),
              if (controller.hasPermission(Permission.viewReports))
                _NavItem(
                  icon: Icons.bar_chart_outlined,
                  activeIcon: Icons.bar_chart_rounded,
                  label: 'Reports',
                  isActive: controller.currentView == ViewType.reports,
                  hasBadge: false,
                  onTap: () => controller.setView(ViewType.reports),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final bool hasBadge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.hasBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 32,
            decoration: BoxDecoration(
              color: isActive
                ? colorScheme.primaryContainer
                : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive 
                    ? colorScheme.onPrimaryContainer 
                    : colorScheme.onSurfaceVariant,
                  size: 22,
                ),
                if (hasBadge)
                  Positioned(
                    top: 4,
                    right: 12,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isActive 
                            ? colorScheme.primaryContainer 
                            : (theme.brightness == Brightness.dark 
                                ? colorScheme.surface 
                                : Colors.white),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: isActive 
                ? colorScheme.onSurface 
                : colorScheme.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
