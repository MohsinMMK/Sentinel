import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';
import 'glass_card.dart';

/// Settings bottom sheet using Material 3 design.
/// 
/// Uses SwitchListTile and modern Material 3 components.
class SettingsModal extends StatelessWidget {

  const SettingsModal({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: controller.closeSettings,
      child: ColoredBox(
        color: colorScheme.scrim.withValues(alpha: 0.5),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () {}, // Prevent tap from closing
                child: GlassCard(
                  backgroundColor: theme.brightness == Brightness.dark 
                    ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.95) 
                    : colorScheme.surface.withValues(alpha: 0.95),
                  padding: const EdgeInsets.all(24),
                  borderRadius: 32,
                  margin: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colorScheme.outline.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Settings',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _SettingToggle(
                        title: 'Dark Mode',
                        subtitle: 'Adjust app appearance',
                        value: controller.isDarkMode,
                        onChanged: controller.toggleTheme,
                      ),
                      const SizedBox(height: 12),
                      _SettingToggle(
                        title: 'Push Notifications',
                        subtitle: 'Get alerts for shifts',
                        value: controller.pushNotifications,
                        onChanged: () => controller.toggleSetting('push'),
                      ),
                      const SizedBox(height: 12),
                      _SettingToggle(
                        title: 'Critical Alerts',
                        subtitle: 'SOS overrides Do Not Disturb',
                        value: controller.criticalAlerts,
                        onChanged: () => controller.toggleSetting('critical'),
                      ),
                      if (controller.hasPermission(Permission.viewAuditLog)) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              controller
                                ..closeSettings()
                                ..openAuditLog();
                            },
                            icon: const Icon(Icons.shield, size: 18),
                            label: const Text(
                              'Activity Log',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (controller.hasPermission(Permission.manageUsers)) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              controller
                                ..closeSettings()
                                ..openAdminPanel();
                            },
                            icon: const Icon(Icons.admin_panel_settings, size: 18),
                            label: const Text(
                              'Manage Users',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: controller.closeSettings,
                          child: const Text(
                            'Done',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingToggle extends StatelessWidget {

  const _SettingToggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onChanged,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: value,
                onChanged: (_) => onChanged(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
