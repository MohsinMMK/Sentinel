import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';

/// Material 3 AppBar-style header with glass morphism effect.
/// 
/// Features:
/// - Uses Theme.of(context).colorScheme for proper theme integration
/// - Supports both light and dark themes
/// - Adapts to SOS state with emergency colors
/// - Responsive layout with proper Material 3 spacing
class AppHeader extends StatelessWidget {

  const AppHeader({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isSosActive = controller.sosState == SosState.active;
    
    // Material 3 color adaptations
    final backgroundColor = isSosActive
        ? colorScheme.error
        : isDark
            ? colorScheme.surface.withValues(alpha: 0.7)
            : colorScheme.surface.withValues(alpha: 0.7);
    
    final foregroundColor = isSosActive
        ? colorScheme.onError
        : colorScheme.onSurface;
    
    final borderColor = isDark
        ? colorScheme.outlineVariant.withValues(alpha: 0.2)
        : colorScheme.outlineVariant.withValues(alpha: 0.5);

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: borderColor,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Title with Material 3 typography
              Text(
                isSosActive ? 'EMERGENCY ACTIVE' : 'Sentinel',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: foregroundColor,
                  letterSpacing: -0.5,
                ),
              ),
              
              // Action buttons
              if (isSosActive)
                _ResolveButton(
                  onTap: controller.resolveSos,
                  colorScheme: colorScheme,
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Notification bell
                    GestureDetector(
                      onTap: controller.openNotificationPanel,
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.notifications_outlined,
                              color: foregroundColor,
                              size: 24,
                            ),
                            if (controller.unreadNotificationCount > 0)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: colorScheme.error,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                  child: Text(
                                    controller.unreadNotificationCount > 9
                                        ? '9+'
                                        : '${controller.unreadNotificationCount}',
                                    style: TextStyle(
                                      color: colorScheme.onError,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // User avatar
                    _UserAvatarButton(
                      userName: controller.userName,
                      onTap: controller.openSettings,
                      colorScheme: colorScheme,
                      isDark: isDark,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resolve SOS button with Material 3 filled button style
class _ResolveButton extends StatelessWidget {

  const _ResolveButton({
    required this.onTap,
    required this.colorScheme,
  });
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.onError.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.onError.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          'RESOLVE',
          style: TextStyle(
            color: colorScheme.onError,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
      ),
    );
}

/// User avatar button with gradient background
class _UserAvatarButton extends StatelessWidget {

  const _UserAvatarButton({
    required this.userName,
    required this.onTap,
    required this.colorScheme,
    required this.isDark,
  });
  final String userName;
  final VoidCallback onTap;
  final ColorScheme colorScheme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    // Generate initials from user name
    final initials = userName
        .split(' ')
        .where((n) => n.isNotEmpty)
        .map((n) => n[0].toUpperCase())
        .take(2)
        .join();

    // Use primary color from theme for consistency
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    final onPrimaryContainer = colorScheme.onPrimaryContainer;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [primaryColor.withValues(alpha: 0.3), primaryColor.withValues(alpha: 0.1)]
                : [primaryContainer, primaryContainer.withValues(alpha: 0.7)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isDark
                ? colorScheme.outline.withValues(alpha: 0.2)
                : colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Center(
          child: Text(
            initials,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? primaryColor : onPrimaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
