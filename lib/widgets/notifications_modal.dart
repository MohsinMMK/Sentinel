import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import 'glass_card.dart';

class NotificationsModal extends StatelessWidget {
  final AppController controller;

  const NotificationsModal({super.key, required this.controller});

  IconData _iconForType(String type) {
    return switch (type) {
      'sos' => Icons.warning_amber_rounded,
      'swap' => Icons.swap_horiz_rounded,
      'system' => Icons.settings_rounded,
      _ => Icons.notifications_outlined,
    };
  }

  Color _colorForType(String type, ColorScheme colorScheme) {
    return switch (type) {
      'sos' => colorScheme.error,
      'swap' => const Color(0xFF6366F1),
      'system' => const Color(0xFFF59E0B),
      _ => colorScheme.primary,
    };
  }

  String _timeAgo(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final notifications = controller.notifications;

    return GestureDetector(
      onTap: () => controller.closeNotificationPanel(),
      child: Container(
        color: Colors.black.withOpacity(0.3),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () {}, // absorb taps
              child: Container(
                width: 380,
                margin: const EdgeInsets.only(top: 80, right: 16, bottom: 80),
                decoration: BoxDecoration(
                  color: isDark
                      ? colorScheme.surface.withOpacity(0.95)
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withOpacity(0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withOpacity(0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Notifications',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          if (controller.unreadNotificationCount > 0)
                            GestureDetector(
                              onTap: () => controller.markAllNotificationsRead(),
                              child: Text(
                                'Mark all read',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: colorScheme.outlineVariant.withOpacity(0.3)),
                    // List
                    Flexible(
                      child: notifications.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.notifications_none_rounded,
                                    size: 48,
                                    color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                                  ),
                                  const Gap(12),
                                  Text(
                                    'No notifications yet',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: notifications.length,
                              separatorBuilder: (_, __) => Divider(
                                height: 1,
                                indent: 20,
                                endIndent: 20,
                                color: colorScheme.outlineVariant.withOpacity(0.2),
                              ),
                              itemBuilder: (context, index) {
                                final n = notifications[index];
                                final typeColor = _colorForType(n.type, colorScheme);
                                return GestureDetector(
                                  onTap: () => controller.markNotificationRead(n.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                    color: n.isRead
                                        ? Colors.transparent
                                        : colorScheme.primaryContainer.withOpacity(0.08),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: typeColor.withOpacity(0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            _iconForType(n.type),
                                            size: 18,
                                            color: typeColor,
                                          ),
                                        ),
                                        const Gap(12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                n.title,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  fontWeight: n.isRead ? FontWeight.w500 : FontWeight.bold,
                                                  color: colorScheme.onSurface,
                                                ),
                                              ),
                                              const Gap(2),
                                              Text(
                                                n.body,
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: colorScheme.onSurfaceVariant,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const Gap(4),
                                              Text(
                                                _timeAgo(n.createdAt),
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!n.isRead)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            margin: const EdgeInsets.only(top: 6),
                                            decoration: BoxDecoration(
                                              color: colorScheme.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
