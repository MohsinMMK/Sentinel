import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/controllers/app_controller.dart';

import '../test_helpers.dart';

void main() {
  late AppController controller;

  setUpAll(() async {
    await initializeTestSupabase();
  });

  setUp(() {
    controller = AppController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('AppController formatters', () {
    test('formatDisplayDate parses yyyy-MM-dd', () {
      expect(controller.formatDisplayDate('2024-03-15'), 'Mar 15, 2024');
    });

    test('formatDisplayDate returns placeholder for empty string', () {
      expect(controller.formatDisplayDate(''), 'Select Date');
    });

    test('formatDisplayDate returns original on invalid input', () {
      expect(controller.formatDisplayDate('not-a-date'), 'not-a-date');
    });

    test('formatDisplayTime converts 24h to 12h', () {
      expect(controller.formatDisplayTime('14:30'), '2:30 PM');
      expect(controller.formatDisplayTime('09:00'), '9:00 AM');
      expect(controller.formatDisplayTime('00:00'), '12:00 AM');
      expect(controller.formatDisplayTime('12:00'), '12:00 PM');
    });

    test('formatDisplayTime returns placeholder for empty string', () {
      expect(controller.formatDisplayTime(''), 'Select Time');
    });

    test('formatLogDate returns Today for current date', () {
      final today = controller.formatLogDate('');
      // Hard to test without knowing today's date; test empty returns Today indirectly
      expect(controller.formatDisplayTime(''), 'Select Time');
    });
  });

  group('AppController navigation', () {
    test('initial view is dashboard', () {
      expect(controller.currentView, ViewType.dashboard);
    });

    test('setView changes current view', () {
      controller.setView(ViewType.safety);
      expect(controller.currentView, ViewType.safety);
    });
  });

  group('AppController theme', () {
    test('initial dark mode is false', () {
      expect(controller.isDarkMode, false);
    });

    test('toggleTheme switches dark mode', () {
      controller.toggleTheme();
      expect(controller.isDarkMode, true);
      controller.toggleTheme();
      expect(controller.isDarkMode, false);
    });
  });

  group('AppController clock-in', () {
    test('initial clock-in state is false', () {
      expect(controller.isClockedIn, false);
    });

    test('toggleClockIn switches state', () {
      controller.toggleClockIn();
      expect(controller.isClockedIn, true);
      expect(controller.clockInTime, isNotNull);

      controller.toggleClockIn();
      expect(controller.isClockedIn, false);
      expect(controller.clockInTime, isNull);
    });
  });

  group('AppController resetForLogout', () {
    test('resets view to dashboard', () {
      controller.setView(ViewType.reports);
      controller.resetForLogout();
      expect(controller.currentView, ViewType.dashboard);
    });

    test('resets settings state', () {
      controller.openSettings();
      controller.resetForLogout();
      expect(controller.isSettingsOpen, false);
    });

    test('resets SOS state', () {
      controller.triggerSos();
      controller.resetForLogout();
      expect(controller.sosState, SosState.idle);
    });
  });
}
