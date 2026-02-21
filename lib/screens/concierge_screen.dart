import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';

/// Concierge/Desk Log screen using Material 3.
/// 
/// Features searchable logs with filtering and status management.
class ConciergeScreen extends StatelessWidget {
  final AppController controller;

  const ConciergeScreen({super.key, required this.controller});

  Color _getLogTypeColor(LogEntryType type, ColorScheme colorScheme) {
    return switch (type) {
      LogEntryType.package => Colors.blue,
      LogEntryType.visitor => Colors.amber,
      LogEntryType.maintenance => Colors.teal,
      LogEntryType.incident => const Color(0xFFE11D48),
      LogEntryType.request => Colors.purple,
    };
  }

  Color _getLogTypeContainerColor(LogEntryType type, ColorScheme colorScheme, bool isDark) {
    final color = _getLogTypeColor(type, colorScheme);
    return color.withOpacity(isDark ? 0.2 : 0.1);
  }

  IconData _getLogTypeIcon(LogEntryType type) {
    return switch (type) {
      LogEntryType.package => Icons.inventory_2_outlined,
      LogEntryType.visitor => Icons.people_outline,
      LogEntryType.maintenance => Icons.build_outlined,
      LogEntryType.incident => Icons.warning_amber_outlined,
      LogEntryType.request => Icons.help_outline,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Desk Log',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  if (controller.hasPermission(Permission.createLogs))
                    FilledButton(
                      onPressed: controller.openAddLog,
                      child: const Text(
                        'Add New',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: controller.updateLogSearchQuery,
                  style: TextStyle(color: colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search logs...',
                    hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                    prefixIcon: Icon(
                      Icons.search,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),
            const Gap(16),
            // Filter Chips
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Date Filter Dropdown
                  _FilterDropdown(
                    value: controller.logDateFilter,
                    items: const ['All Time', 'Today', 'Last 24 Hours', 'Past 7 Days', 'Custom Range'],
                    onChanged: controller.updateLogDateFilter,
                  ),
                  const Gap(8),
                  // Status Filter Dropdown
                  _FilterDropdown(
                    value: controller.logStatusFilter,
                    items: const ['All', 'pending', 'active', 'completed'],
                    onChanged: controller.updateLogStatusFilter,
                  ),
                  const Gap(8),
                  // Type Chips
                  ...controller.logTypes.map((type) {
                    final isSelected = controller.logTypeFilter == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        showCheckmark: false,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        selectedColor: colorScheme.primary,
                        side: BorderSide(
                          color: isSelected 
                            ? colorScheme.primary 
                            : colorScheme.outline.withOpacity(0.2),
                        ),
                        label: Text(
                          type[0].toUpperCase() + type.substring(1),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isSelected 
                              ? colorScheme.onPrimary 
                              : colorScheme.onSurfaceVariant,
                          ),
                        ),
                        onSelected: (_) => controller.updateLogTypeFilter(type),
                      ),
                    );
                  }),
                ],
              ),
            ),
            // Custom Date Range
            if (controller.logDateFilter == 'Custom Range')
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectDate(context, true),
                        child: _DateInput(
                          label: 'START DATE',
                          value: controller.customDateStart != null
                            ? '${controller.customDateStart!.month}/${controller.customDateStart!.day}/${controller.customDateStart!.year}'
                            : 'Select...',
                        ),
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _selectDate(context, false),
                        child: _DateInput(
                          label: 'END DATE',
                          value: controller.customDateEnd != null
                            ? '${controller.customDateEnd!.month}/${controller.customDateEnd!.day}/${controller.customDateEnd!.year}'
                            : 'Select...',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const Gap(8),
            // Logs List
            Expanded(
              child: controller.filteredConciergeLogs.isEmpty
                  ? Center(
                      child: GlassCard(
                        padding: const EdgeInsets.all(32),
                        margin: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.search,
                                size: 28,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Gap(16),
                            Text(
                              'No logs found',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const Gap(4),
                            Text(
                              'Try adjusting your filters.',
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
                      itemCount: controller.filteredConciergeLogs.length,
                      itemBuilder: (context, index) {
                        final log = controller.filteredConciergeLogs[index];
                        final isSos = log.title == 'EMERGENCY SOS TRIGGERED';
                        final typeColor = _getLogTypeColor(log.type, colorScheme);
                        
                        return GlassCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isSos)
                                Container(
                                  width: 4,
                                  height: 60,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    color: colorScheme.error,
                                    borderRadius: BorderRadius.circular(2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorScheme.error.withOpacity(0.5),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isSos 
                                    ? colorScheme.errorContainer 
                                    : _getLogTypeContainerColor(log.type, colorScheme, isDark),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isSos ? Icons.warning_amber : _getLogTypeIcon(log.type),
                                  color: isSos 
                                    ? colorScheme.error 
                                    : typeColor,
                                  size: 22,
                                ),
                              ),
                              const Gap(12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      log.title,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: isSos 
                                          ? colorScheme.error 
                                          : colorScheme.onSurface,
                                      ),
                                    ),
                                    const Gap(2),
                                    Text(
                                      log.subtitle,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const Gap(8),
                                    if (log.status != LogEntryStatus.completed)
                                      GestureDetector(
                                        onTap: () => controller.markLogCompleted(log.id),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primaryContainer,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            'Mark Done',
                                            style: theme.textTheme.labelSmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: colorScheme.onPrimaryContainer,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.check,
                                              size: 14,
                                              color: Color(0xFF10B981),
                                            ),
                                            const Gap(4),
                                            Text(
                                              'Completed',
                                              style: theme.textTheme.labelSmall?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: const Color(0xFF10B981),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    controller.formatLogDate(log.date),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: colorScheme.onSurfaceVariant,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const Gap(4),
                                  Text(
                                    log.time,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
    );
    if (picked != null) {
      if (isStart) {
        controller.updateCustomDateStart(picked);
      } else {
        controller.updateCustomDateEnd(picked);
      }
    }
  }
}

class _FilterDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          dropdownColor: colorScheme.surfaceContainerHighest,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurfaceVariant,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                item[0].toUpperCase() + item.substring(1),
                style: const TextStyle(fontSize: 12),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

class _DateInput extends StatelessWidget {
  final String label;
  final String value;

  const _DateInput({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: colorScheme.primary,
              letterSpacing: 1,
            ),
          ),
          const Gap(4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              Icon(
                Icons.calendar_today,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
