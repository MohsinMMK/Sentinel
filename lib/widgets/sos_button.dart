import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';

/// Animated SOS button with haptic feedback.
///
/// Uses [RepeatingAnimationBuilder] (Flutter 3.41+) for the idle pulse
/// so no [AnimationController] lifecycle management is needed:
/// https://api.flutter.dev/flutter/widgets/RepeatingAnimationBuilder-class.html
///
/// Press feedback uses [AnimatedScale] which auto-animates scale changes.
class SosButton extends StatefulWidget {

  const SosButton({super.key, required this.controller});
  final AppController controller;

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton> {
  bool _isPressed = false;

  Future<void> _triggerSos() async {
    if (widget.controller.hapticFeedback) {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 50));
      await HapticFeedback.mediumImpact();
    }
    widget.controller.triggerSos();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final errorColor = colorScheme.error;
    final errorContainer = colorScheme.errorContainer;

    if (!widget.controller.hasPermission(Permission.triggerSos)) {
      return const SizedBox.shrink();
    }

    // Pulsing glow via RepeatingAnimationBuilder — no AnimationController needed.
    return RepeatingAnimationBuilder<double>(
      animatable: Tween<double>(begin: 0.3, end: 0.6),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeInOut,
      repeatMode: RepeatMode.reverse,
      builder: (context, glowValue, child) => AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            _triggerSos();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  errorColor,
                  errorColor.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: errorColor.withValues(
                    alpha: _isPressed ? 0.6 : glowValue,
                  ),
                  blurRadius: _isPressed ? 30 : 20,
                  spreadRadius: _isPressed ? 4 : 0,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: errorContainer.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
              border: Border.all(
                color: colorScheme.onError.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.emergency_rounded,
              color: colorScheme.onError,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

/// Alternative SOS button with ripple effect for larger screens.
///
/// Uses [RepeatingAnimationBuilder] for the expanding ripple and
/// [AnimatedScale] for press feedback.
class SosButtonLarge extends StatefulWidget {

  const SosButtonLarge({
    super.key,
    required this.controller,
    this.onTrigger,
  });
  final AppController controller;
  final VoidCallback? onTrigger;

  @override
  State<SosButtonLarge> createState() => _SosButtonLargeState();
}

class _SosButtonLargeState extends State<SosButtonLarge> {
  bool _isPressed = false;

  Future<void> _handlePress() async {
    setState(() => _isPressed = true);

    if (widget.controller.hapticFeedback) {
      await HapticFeedback.heavyImpact();
    }

    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    setState(() => _isPressed = false);

    widget.controller.triggerSos();
    widget.onTrigger?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final errorColor = colorScheme.error;

    return RepeatingAnimationBuilder<double>(
      animatable: Tween<double>(begin: 0.8, end: 1.2),
      duration: const Duration(milliseconds: 2000),
      curve: Curves.easeInOut,
      repeatMode: RepeatMode.reverse,
      builder: (context, rippleScale, child) => AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: GestureDetector(
          onTap: _handlePress,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 80 * rippleScale,
                height: 80 * rippleScale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: errorColor.withValues(alpha: 0.1),
                ),
              ),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      errorColor,
                      errorColor.withValues(alpha: 0.85),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: errorColor.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.emergency_rounded,
                  color: colorScheme.onError,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
