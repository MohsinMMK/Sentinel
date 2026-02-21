import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/app_controller.dart';
import 'glass_card.dart';

/// SOS emergency confirmation dialog using Material 3.
/// 
/// Uses FilledButton and modern Material 3 alert patterns.
class SosDialog extends StatelessWidget {
  final AppController controller;

  const SosDialog({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: () => controller.cancelSosConfirmation(),
      child: Container(
        color: colorScheme.scrim.withOpacity(0.6),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Center(
            child: GestureDetector(
              onTap: () {}, // Prevent tap from closing
              child: GlassCard(
                backgroundColor: theme.brightness == Brightness.dark 
                  ? colorScheme.surfaceContainerHighest.withOpacity(0.95) 
                  : colorScheme.surface.withOpacity(0.95),
                padding: const EdgeInsets.all(32),
                margin: const EdgeInsets.all(24),
                borderRadius: 32,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: colorScheme.onErrorContainer,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Trigger SOS?',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'This will immediately alert all available units and notify local emergency services.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => controller.activateSos(),
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.error,
                          foregroundColor: colorScheme.onError,
                          elevation: 4,
                        ),
                        child: const Text(
                          'Confirm Emergency',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => controller.cancelSosConfirmation(),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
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
