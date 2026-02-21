import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';

/// Material 3 status bar displaying time and system indicators.
///
/// Features:
/// - Displays current time from controller
/// - Shows connectivity and battery status icons
/// - Adapts to SOS state with error color scheme
/// - Uses Theme.of(context).colorScheme for proper theming
/// - Responsive layout that works on all screen sizes
class StatusBar extends StatelessWidget {
  final AppController controller;

  const StatusBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isSosActive = controller.sosState == SosState.active;

    // Material 3 color scheme integration
    final backgroundColor = isSosActive
        ? colorScheme.errorContainer
        : isDark
            ? colorScheme.surface.withOpacity(0.5)
            : colorScheme.surface.withOpacity(0.5);

    final foregroundColor = isSosActive
        ? colorScheme.onErrorContainer
        : colorScheme.onSurfaceVariant;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: isSosActive
                ? colorScheme.error.withOpacity(0.3)
                : colorScheme.outlineVariant.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: ClipRect(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Current time with live updates from controller
            _TimeDisplay(
              timeString: controller.currentTimeString,
              foregroundColor: foregroundColor,
              isSosActive: isSosActive,
            ),
            
            // System status icons
            _StatusIcons(
              color: foregroundColor,
              isSosActive: isSosActive,
            ),
          ],
        ),
      ),
    );
  }
}

/// Time display widget with Material 3 typography
class _TimeDisplay extends StatelessWidget {
  final String timeString;
  final Color foregroundColor;
  final bool isSosActive;

  const _TimeDisplay({
    required this.timeString,
    required this.foregroundColor,
    required this.isSosActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        // Pulse indicator when SOS is active
        if (isSosActive) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
        
        // Time text
        Text(
          timeString,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: foregroundColor,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

/// System status icons (signal, wifi, battery)
class _StatusIcons extends StatelessWidget {
  final Color color;
  final bool isSosActive;

  const _StatusIcons({
    required this.color,
    required this.isSosActive,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cellular signal
        Icon(
          Icons.signal_cellular_alt,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 6),
        
        // WiFi
        Icon(
          Icons.wifi,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 6),
        
        // Battery with filled style
        Icon(
          Icons.battery_full_rounded,
          size: 16,
          color: isSosActive ? Colors.red : color,
        ),
      ],
    );
  }
}
