import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';

/// Dashboard screen using Material 3 design system.
/// 
/// Features glassmorphic cards, quick actions, and real-time stats.
class DashboardScreen extends StatelessWidget {
  final AppController controller;

  const DashboardScreen({super.key, required this.controller});

  Color _getShiftColor(String? colorName, ColorScheme colorScheme) {
    return switch (colorName) {
      'indigo' => colorScheme.primary,
      'emerald' => const Color(0xFF10B981),
      'amber' => const Color(0xFFF59E0B),
      'rose' => const Color(0xFFE11D48),
      'purple' => const Color(0xFF8B5CF6),
      _ => colorScheme.outline,
    };
  }

  Color _getSystemStatusColor(BuildingSystemStatus status, ColorScheme colorScheme) {
    return switch (status) {
      BuildingSystemStatus.operational => const Color(0xFF10B981),
      BuildingSystemStatus.warning => const Color(0xFFF59E0B),
      BuildingSystemStatus.error => colorScheme.error,
    };
  }

  IconData _getSystemIcon(BuildingSystemIconType type) {
    return switch (type) {
      BuildingSystemIconType.elevator => Icons.elevator,
      BuildingSystemIconType.hvac => Icons.ac_unit,
      BuildingSystemIconType.garage => Icons.garage,
      BuildingSystemIconType.fire => Icons.local_fire_department,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final nextShift = controller.nextShift;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good ${controller.greeting},',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    controller.userName.split(' ').first,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                      height: 1.2,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    '${controller.userRoleDisplay} • Main Desk',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Gap(24),
              // Clock In Widget
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: controller.isClockedIn
                          ? const Color(0xFF10B981).withOpacity(0.2)
                          : colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.access_time,
                        color: controller.isClockedIn
                          ? const Color(0xFF10B981)
                          : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.isClockedIn ? 'Shift Active' : 'Not Clocked In',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const Gap(2),
                          Text(
                            controller.isClockedIn 
                              ? 'Duration: ${controller.clockInDuration}'
                              : 'Tap to start shift',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: controller.isClockedIn
                                ? const Color(0xFF10B981)
                                : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: controller.toggleClockIn,
                      style: FilledButton.styleFrom(
                        backgroundColor: controller.isClockedIn
                          ? colorScheme.surfaceContainerHighest
                          : const Color(0xFF10B981),
                        foregroundColor: controller.isClockedIn
                          ? colorScheme.onSurfaceVariant
                          : Colors.white,
                        elevation: controller.isClockedIn ? 0 : 4,
                      ),
                      child: const Text(
                        'Start',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(24),
              // Quick Actions
              Text(
                'QUICK ACTIONS',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              ),
              const Gap(12),
              if (controller.hasPermission(Permission.createLogs))
                Row(
                  children: [
                    _QuickActionButton(
                      icon: Icons.inventory_2_outlined,
                      label: 'Log\nPackage',
                      color: Colors.blue,
                      onTap: () => controller.openAddLog(LogEntryType.package),
                    ),
                    const Gap(12),
                    _QuickActionButton(
                      icon: Icons.people_outline,
                      label: 'New\nVisitor',
                      color: Colors.amber,
                      onTap: () => controller.openAddLog(LogEntryType.visitor),
                    ),
                    const Gap(12),
                    _QuickActionButton(
                      icon: Icons.build_outlined,
                      label: 'Report\nIssue',
                      color: Colors.teal,
                      onTap: () => controller.openAddLog(LogEntryType.maintenance),
                    ),
                    const Gap(12),
                    _QuickActionButton(
                      icon: Icons.warning_amber_outlined,
                      label: 'Log\nIncident',
                      color: Colors.red,
                      onTap: () => controller.openAddLog(LogEntryType.incident),
                    ),
                  ],
                ),
              const Gap(24),
              // Building Systems
              Text(
                'BUILDING SYSTEMS',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              ),
              const Gap(12),
              SizedBox(
                height: 130,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.buildingSystems.length,
                  itemBuilder: (context, index) {
                    final system = controller.buildingSystems[index];
                    final statusColor = _getSystemStatusColor(system.status, colorScheme);
                    final canFix = system.status != BuildingSystemStatus.operational && controller.hasPermission(Permission.resolveIssues);
                    
                    return GestureDetector(
                      onTap: canFix ? () => controller.resolveSystemIssue(system.id) : null,
                      child: GlassCard(
                        width: 140,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _getSystemIcon(system.iconType),
                                    size: 18,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: statusColor.withOpacity(0.5),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              system.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const Gap(4),
                            Text(
                              system.status == BuildingSystemStatus.operational 
                                ? 'Operational'
                                : 'Tap to Fix',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Gap(24),
              // Stats Grid
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.inventory_2_outlined,
                      iconColor: colorScheme.primary,
                      value: controller.pendingTasksCount.toString(),
                      label: 'Pending Packages',
                    ),
                  ),
                  const Gap(16),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.people_outline,
                      iconColor: const Color(0xFF10B981),
                      value: controller.activeVisitorsCount.toString(),
                      label: 'Active Visitors',
                    ),
                  ),
                ],
              ),
              const Gap(24),
              // Current Shift
              if (nextShift != null)
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CURRENT SHIFT',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: colorScheme.primary,
                          letterSpacing: 2,
                        ),
                      ),
                      const Gap(12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nextShift.role,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                const Gap(4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const Gap(4),
                                    Text(
                                      nextShift.location,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              nextShift.time,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              const Gap(100), // Bottom padding for nav bar
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final MaterialColor color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.shade100.withOpacity(
                    theme.brightness == Brightness.dark ? 0.2 : 0.8
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: theme.brightness == Brightness.dark 
                    ? color.shade400 
                    : color.shade600,
                  size: 20,
                ),
              ),
              const Gap(8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  iconColor.withOpacity(theme.brightness == Brightness.dark ? 0.4 : 0.2),
                  iconColor.withOpacity(theme.brightness == Brightness.dark ? 0.2 : 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
          ),
          const Gap(16),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const Gap(4),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
