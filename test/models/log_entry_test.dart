import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/models/models.dart';

void main() {
  group('LogEntry', () {
    test('copyWith updates status', () {
      final log = LogEntry(
        id: 'l1',
        type: LogEntryType.visitor,
        title: 'John Doe',
        subtitle: 'Package delivery',
        time: '10:00 AM',
        date: '2024-01-01',
      );
      final updated = log.copyWith(status: LogEntryStatus.completed);

      expect(updated.status, LogEntryStatus.completed);
      expect(updated.title, 'John Doe');
    });

    test('default status is pending', () {
      final log = LogEntry(
        id: 'l1',
        type: LogEntryType.incident,
        title: 'Alarm',
        subtitle: 'Fire alarm triggered',
        time: '11:00 AM',
        date: '2024-01-01',
      );
      expect(log.status, LogEntryStatus.pending);
    });
  });

  group('LogEntryTypeExtension', () {
    test('display names are correct', () {
      expect(LogEntryType.visitor.displayName, 'visitor');
      expect(LogEntryType.package.displayName, 'package');
      expect(LogEntryType.incident.displayName, 'incident');
      expect(LogEntryType.request.displayName, 'request');
      expect(LogEntryType.maintenance.displayName, 'maintenance');
    });

    test('fromString parses correctly', () {
      expect(LogEntryTypeExtension.fromString('package'), LogEntryType.package);
      expect(LogEntryTypeExtension.fromString('incident'), LogEntryType.incident);
      expect(LogEntryTypeExtension.fromString('UNKNOWN'), LogEntryType.visitor);
    });
  });

  group('LogEntryStatusExtension', () {
    test('display names are correct', () {
      expect(LogEntryStatus.pending.displayName, 'pending');
      expect(LogEntryStatus.completed.displayName, 'completed');
      expect(LogEntryStatus.active.displayName, 'active');
    });
  });
}
