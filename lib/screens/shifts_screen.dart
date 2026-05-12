import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';

/// Shifts and Swap Board screen using Material 3.
/// 
/// Features calendar ribbon, shift management, and swap requests.
class ShiftsScreen extends StatelessWidget {

  const ShiftsScreen({super.key, required this.controller});
  final AppController controller;

  Color _getShiftColor(String? colorName, ColorScheme colorScheme) => switch (colorName) {
      'indigo' => colorScheme.primary,
      'emerald' => const Color(0xFF10B981),
      'amber' => const Color(0xFFF59E0B),
      'rose' => const Color(0xFFE11D48),
      'purple' => const Color(0xFF8B5CF6),
      _ => colorScheme.outline,
    };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Schedule',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const Gap(4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Manage your upcoming shifts and swaps.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (controller.hasPermission(Permission.createShifts))
                        FilledButton.icon(
                          onPressed: controller.openCreateShift,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Create'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Segmented Control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: 'My Schedule',
                        isActive: controller.shiftsTab == ShiftsTab.schedule,
                        onTap: () => controller.setShiftsTab(ShiftsTab.schedule),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _SegmentButton(
                            label: 'Swap Board',
                            isActive: controller.shiftsTab == ShiftsTab.board,
                            onTap: () => controller.setShiftsTab(ShiftsTab.board),
                          ),
                          if (controller.pendingIncomingSwapsCount > 0)
                            Positioned(
                              top: 8,
                              right: 16,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: colorScheme.error,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: controller.shiftsTab == ShiftsTab.board
                                      ? colorScheme.surface
                                      : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(16),
            // Content
            Expanded(
              child: switch (controller.shiftsTab) {
                ShiftsTab.schedule => _buildScheduleView(context, colorScheme, theme),
                ShiftsTab.board => _buildSwapBoardView(context, colorScheme, theme),
              },
            ),
          ],
        );
      },
    );

  Widget _buildScheduleView(BuildContext context, ColorScheme colorScheme, ThemeData theme) => Column(
      children: [
        // Calendar Ribbon
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.weekCalendar.length,
            itemBuilder: (context, index) {
              final day = controller.weekCalendar[index];
              final isSelected = day.fullDate == controller.selectedScheduleDate;
              
              return GestureDetector(
                onTap: () => controller.selectScheduleDate(day.fullDate),
                child: Container(
                  width: 64,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withValues(
                              blue: colorScheme.primary.b * 0.9
                            ),
                          ],
                        )
                      : null,
                    color: isSelected 
                      ? null 
                      : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ] : null,
                    border: !isSelected ? Border.all(
                      color: colorScheme.outline.withValues(alpha: 0.1),
                    ) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day.dayName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isSelected 
                            ? colorScheme.onPrimary.withValues(alpha: 0.8) 
                            : colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        day.dayNum,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: isSelected 
                            ? colorScheme.onPrimary 
                            : colorScheme.onSurface,
                        ),
                      ),
                      const Gap(4),
                      if (day.hasShift)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isSelected 
                              ? colorScheme.onPrimary 
                              : colorScheme.primary,
                            shape: BoxShape.circle,
                            boxShadow: isSelected ? null : [
                              BoxShadow(
                                color: colorScheme.primary.withValues(alpha: 0.5),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Gap(16),
        // Shift List
        Expanded(
          child: controller.filteredUpcomingShifts.isEmpty
              ? Center(
                  child: GlassCard(
                    padding: const EdgeInsets.all(32),
                    margin: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.calendar_today,
                            size: 28,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(16),
                        Text(
                          'Off Duty',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'No shifts scheduled for this day.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.filteredUpcomingShifts.length,
                  itemBuilder: (context, index) {
                    final shift = controller.filteredUpcomingShifts[index];
                    final color = _getShiftColor(shift.color, colorScheme);
                    
                    return GestureDetector(
                      onTap: () => controller.openShiftDetails(shift),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                          border: Border(
                            left: BorderSide(
                              color: color,
                              width: 6,
                            ),
                            top: BorderSide(
                              color: colorScheme.outline.withValues(alpha: 0.1),
                            ),
                            right: BorderSide(
                              color: colorScheme.outline.withValues(alpha: 0.1),
                            ),
                            bottom: BorderSide(
                              color: colorScheme.outline.withValues(alpha: 0.1),
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.shadow.withValues(alpha: 0.05),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shift.role,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: color,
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
                                        shift.location,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  shift.time,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                if ((shift.tasks?.isNotEmpty ?? false) || (shift.notes?.isNotEmpty ?? false))
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'DETAILS',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: colorScheme.onPrimaryContainer,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );

  Widget _buildSwapBoardView(BuildContext context, ColorScheme colorScheme, ThemeData theme) {
    final incomingRequests = controller.swapRequests
        .where((r) => r.type == SwapRequestType.incoming)
        .toList();
    final outgoingRequests = controller.swapRequests
        .where((r) => r.type == SwapRequestType.outgoing)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Incoming Requests
          Text(
            'ACTION NEEDED',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: colorScheme.onSurfaceVariant,
              letterSpacing: 2,
            ),
          ),
          const Gap(12),
          if (incomingRequests.isEmpty)
            const GlassCard(
              padding: EdgeInsets.all(32),
              child: Center(
                child: _EmptyRequestsMessage(message: 'No incoming requests.'),
              ),
            )
          else
            ...incomingRequests.map((req) => _buildSwapRequestCard(context, req, theme, colorScheme, true)),
          const Gap(24),
          // My Requests
          Text(
            'MY REQUESTS',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: colorScheme.onSurfaceVariant,
              letterSpacing: 2,
            ),
          ),
          const Gap(12),
          if (outgoingRequests.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: _EmptyRequestsMessage(message: "You haven't requested any coverage."),
            )
          else
            ...outgoingRequests.map((req) => _buildSwapRequestCard(context, req, theme, colorScheme, false)),
          const Gap(100),
        ],
      ),
    );
  }

  Widget _buildSwapRequestCard(BuildContext context, SwapRequest req, ThemeData theme, ColorScheme colorScheme, bool isIncoming) {
    final color = _getShiftColor(req.shift.color, colorScheme);
    final statusColor = switch (req.status) {
      SwapRequestStatus.pending => const Color(0xFFF59E0B),
      SwapRequestStatus.approved => const Color(0xFF10B981),
      SwapRequestStatus.declined => colorScheme.error,
    };

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: req.colleague.backgroundColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          req.colleague.initials,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: req.colleague.textColor,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: switch (req.colleague.availabilityStatus) {
                            'available' => const Color(0xFF10B981),
                            'on_shift' => const Color(0xFFF59E0B),
                            _ => Colors.grey,
                          },
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: isIncoming ? req.colleague.name : 'You asked ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: isIncoming 
                              ? ' asked you to cover:' 
                              : ' ${req.colleague.name} to cover:',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      req.shift.role,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                    Text(
                      '${req.shift.date} • ${req.shift.time}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if ((req.shift.notes?.isNotEmpty ?? false) && req.status == SwapRequestStatus.pending)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '"${req.shift.notes}"',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const Gap(16),
          if (isIncoming && req.status == SwapRequestStatus.pending && controller.hasPermission(Permission.approveSwaps))
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.respondToSwap(req.id, SwapRequestStatus.declined),
                    child: const Text('Decline'),
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => controller.respondToSwap(req.id, SwapRequestStatus.approved),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    req.status.displayName.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: statusColor,
                      letterSpacing: 1,
                    ),
                  ),
                  if (!isIncoming && req.status == SwapRequestStatus.pending) ...[
                    const Gap(12),
                    GestureDetector(
                      onTap: () => controller.cancelSwapRequest(req.id),
                      child: Text(
                        'CANCEL',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: colorScheme.error,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {

  const _SegmentButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive
            ? colorScheme.surface
            : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isActive ? [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: theme.brightness == Brightness.dark ? 0.3 : 0.1),
              blurRadius: 4,
            ),
          ] : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isActive
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _EmptyRequestsMessage extends StatelessWidget {

  const _EmptyRequestsMessage({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
