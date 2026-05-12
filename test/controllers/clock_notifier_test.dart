import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/controllers/clock_notifier.dart';

void main() {
  group('ClockNotifier', () {
    test('initial value is close to now', () {
      final before = DateTime.now();
      final clock = ClockNotifier();
      final after = DateTime.now();

      expect(clock.value.isAfter(before) || clock.value.isAtSameMomentAs(before), true);
      expect(clock.value.isBefore(after) || clock.value.isAtSameMomentAs(after), true);

      clock.dispose();
    });

    test('currentTimeString returns h:mm a format', () {
      final clock = ClockNotifier();
      final timeStr = clock.currentTimeString;

      // e.g., "2:30 PM" or "12:30 AM"
      expect(timeStr.contains(':'), true);
      expect(timeStr.contains('M'), true); // AM/PM

      clock.dispose();
    });

    test('greeting returns morning/afternoon/evening', () {
      final clock = ClockNotifier();
      final greeting = clock.greeting;

      expect(
        ['morning', 'afternoon', 'evening'].contains(greeting),
        true,
        reason: 'Greeting was "$greeting"',
      );

      clock.dispose();
    });

    test('clockInDuration returns 00:00:00 when null', () {
      final clock = ClockNotifier();
      expect(clock.clockInDuration(null), '00:00:00');
      clock.dispose();
    });

    test('clockInDuration formats elapsed time', () async {
      final clock = ClockNotifier();
      final start = DateTime.now().subtract(const Duration(hours: 2, minutes: 30));
      final duration = clock.clockInDuration(start);

      expect(duration.startsWith('02:'), true);
      clock.dispose();
    });

    test('dispose cancels timer safely', () {
      final clock = ClockNotifier();
      expect(() => clock.dispose(), returnsNormally);
    });
  });
}
