import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Live clock notifier that updates every second.
///
/// Uses [ValueNotifier] so widgets can listen selectively via
/// ValueListenableBuilder per official Flutter docs:
/// https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html
class ClockNotifier extends ValueNotifier<DateTime> {
  ClockNotifier() : super(DateTime.now()) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      value = DateTime.now();
    });
  }

  Timer? _timer;

  String get currentTimeString => DateFormat('h:mm a').format(value);

  String get greeting {
    final hour = value.hour;
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }

  String clockInDuration(DateTime? clockInTime) {
    if (clockInTime == null) return '00:00:00';
    final diff = value.difference(clockInTime);
    final hours = diff.inHours.toString().padLeft(2, '0');
    final mins = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
