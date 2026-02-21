import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../widgets/glass_card.dart';

class ReportsScreen extends StatelessWidget {
  final AppController controller;

  const ReportsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        final stats = controller.dailyStats;
        final totalIncidents = stats.fold(0, (sum, s) => sum + s.incidentCount);
        final totalSos = stats.fold(0, (sum, s) => sum + s.sosCount);
        final totalShifts = stats.fold(0, (sum, s) => sum + s.shiftCount);
        final totalSwaps = stats.fold(0, (sum, s) => sum + s.swapCount);
        final totalApproved = stats.fold(0, (sum, s) => sum + s.approvedSwaps);
        final swapRate = totalSwaps > 0 ? ((totalApproved / totalSwaps) * 100).round() : 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reports',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const Gap(4),
              Text(
                'Analytics and activity overview.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const Gap(16),
              // Period selector
              Row(
                children: ['7d', '30d', '90d'].map((period) {
                  final isActive = controller.reportsPeriod == period;
                  final label = switch (period) {
                    '7d' => '7 Days',
                    '30d' => '30 Days',
                    _ => '90 Days',
                  };
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(label),
                      selected: isActive,
                      onSelected: (_) => controller.setReportsPeriod(period),
                      selectedColor: colorScheme.primaryContainer,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isActive ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Gap(16),
              // Summary cards
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.warning_amber,
                      iconColor: const Color(0xFFF59E0B),
                      value: '$totalIncidents',
                      label: 'Incidents',
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.sos,
                      iconColor: const Color(0xFFE11D48),
                      value: '$totalSos',
                      label: 'SOS Events',
                    ),
                  ),
                ],
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.calendar_today,
                      iconColor: const Color(0xFF6366F1),
                      value: '$totalShifts',
                      label: 'Shifts',
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.swap_horiz,
                      iconColor: const Color(0xFF10B981),
                      value: '$swapRate%',
                      label: 'Swap Rate',
                    ),
                  ),
                ],
              ),
              const Gap(24),
              // Incident Trend chart
              Text(
                'INCIDENT TREND',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              ),
              const Gap(12),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: stats.isEmpty
                    ? SizedBox(
                        height: 120,
                        child: Center(
                          child: Text(
                            'No data available.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : SizedBox(
                        height: 120,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: stats.map((s) {
                            final maxCount = stats.fold(0, (m, s) {
                              final total = s.logCount;
                              return total > m ? total : m;
                            });
                            final height = maxCount > 0 ? (s.logCount / maxCount) * 100.0 : 0.0;
                            final barColor = s.incidentCount > 0
                                ? const Color(0xFFE11D48)
                                : s.logCount > 0
                                    ? colorScheme.primary
                                    : colorScheme.outline.withOpacity(0.3);
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 1),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      height: height.clamp(2.0, 100.0),
                                      decoration: BoxDecoration(
                                        color: barColor,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ),
              const Gap(24),
              // Recent logs
              Text(
                'RECENT ACTIVITY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              ),
              const Gap(12),
              ...controller.conciergeLogs.take(10).map((log) {
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              log.title,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              log.subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        log.time,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Gap(100),
            ],
          ),
        );
      },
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
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const Gap(12),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: colorScheme.onSurface,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
