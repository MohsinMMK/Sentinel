import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_controller.dart';
import '../models/models.dart';

/// Animated SOS button with haptic feedback.
///
/// Features:
/// - Scale animation on press
/// - Pulsing glow animation when idle
/// - Haptic feedback (heavy impact) on trigger
/// - Material 3 error color scheme integration
/// - Responsive positioning
class SosButton extends StatefulWidget {
  final AppController controller;

  const SosButton({super.key, required this.controller});

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Scale animation for press feedback
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Pulsing glow animation
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.3, end: 0.6),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.6, end: 0.3),
        weight: 1,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start pulsing animation
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animationController.animateTo(
      0.5,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeInOut,
    );
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _triggerSos();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _animationController.repeat();
  }

  Future<void> _triggerSos() async {
    // Provide haptic feedback if enabled
    if (widget.controller.hapticFeedback) {
      await HapticFeedback.heavyImpact();
      // Add a second lighter feedback for emphasis
      await Future.delayed(const Duration(milliseconds: 50));
      await HapticFeedback.mediumImpact();
    }

    // Reset animation and trigger SOS
    _animationController.repeat();
    widget.controller.triggerSos();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Use Material 3 error colors
    final errorColor = colorScheme.error;
    final errorContainer = colorScheme.errorContainer;

    if (!widget.controller.hasPermission(Permission.triggerSos)) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 100,
      right: 20,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _isPressed ? 0.9 : _scaleAnimation.value,
            child: GestureDetector(
              onTapDown: _handleTapDown,
              onTapUp: _handleTapUp,
              onTapCancel: _handleTapCancel,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      errorColor,
                      errorColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  // Animated shadow for pulsing effect
                  boxShadow: [
                    BoxShadow(
                      color: errorColor.withOpacity(
                        _isPressed ? 0.6 : _glowAnimation.value,
                      ),
                      blurRadius: _isPressed ? 30 : 20,
                      spreadRadius: _isPressed ? 4 : 0,
                      offset: const Offset(0, 8),
                    ),
                    // Inner glow
                    BoxShadow(
                      color: errorContainer.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                  ],
                  border: Border.all(
                    color: colorScheme.onError.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.emergency_rounded,
                    color: colorScheme.onError,
                    size: 28,
                    key: ValueKey(_isPressed),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Alternative SOS button with ripple effect for larger screens
class SosButtonLarge extends StatefulWidget {
  final AppController controller;
  final VoidCallback? onTrigger;

  const SosButtonLarge({
    super.key,
    required this.controller,
    this.onTrigger,
  });

  @override
  State<SosButtonLarge> createState() => _SosButtonLargeState();
}

class _SosButtonLargeState extends State<SosButtonLarge>
    with TickerProviderStateMixin {
  late AnimationController _rippleController;
  late AnimationController _pressController;
  late Animation<double> _rippleAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _pressController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _rippleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(
      CurvedAnimation(
        parent: _rippleController,
        curve: Curves.easeInOut,
      ),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(
      CurvedAnimation(
        parent: _pressController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  Future<void> _handlePress() async {
    _pressController.forward();
    
    if (widget.controller.hapticFeedback) {
      await HapticFeedback.heavyImpact();
    }
    
    await Future.delayed(const Duration(milliseconds: 100));
    _pressController.reverse();
    
    widget.controller.triggerSos();
    widget.onTrigger?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final errorColor = colorScheme.error;

    return AnimatedBuilder(
      animation: Listenable.merge([_rippleController, _pressController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTap: _handlePress,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ripple effect
                Container(
                  width: 80 * _rippleAnimation.value,
                  height: 80 * _rippleAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: errorColor.withOpacity(0.1),
                  ),
                ),
                // Main button
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        errorColor,
                        errorColor.withOpacity(0.85),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: errorColor.withOpacity(0.4),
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
        );
      },
    );
  }
}
