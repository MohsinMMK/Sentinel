import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';

/// Material 3 status bar displaying time and system indicators.
///
/// Uses [ValueListenableBuilder] for the clock so time updates only rebuild
/// this widget, not the entire app per:
/// https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html
class StatusBar extends StatelessWidget {

  const StatusBar({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final isSosActive = controller.sosState == SosState.active;
    final backgroundColor = isSosActive
        ? colorScheme.errorContainer
        : isDark
            ? colorScheme.surface.withValues(alpha: 0.5)
            : colorScheme.surface.withValues(alpha: 0.5);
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
                ? colorScheme.error.withValues(alpha: 0.3)
                : colorScheme.outlineVariant.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
      ),
      child: ClipRect(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Time isolated via ListenableBuilder — only rebuilds when clock changes
            ListenableBuilder(
              listenable: controller.clockNotifier,
              builder: (context, _) => _TimeDisplay(
                timeString: controller.currentTimeString,
                foregroundColor: foregroundColor,
                isSosActive: isSosActive,
              ),
            ),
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

  const _TimeDisplay({
    required this.timeString,
    required this.foregroundColor,
    required this.isSosActive,
  });
  final String timeString;
  final Color foregroundColor;
  final bool isSosActive;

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
                  color: Colors.red.withValues(alpha: 0.5),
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

  const _StatusIcons({
    required this.color,
    required this.isSosActive,
  });
  final Color color;
  final bool isSosActive;

  @override
  Widget build(BuildContext context) => Row(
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
