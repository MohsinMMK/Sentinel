import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/models/models.dart';

void main() {
  group('ShiftTask', () {
    test('copyWith updates fields', () {
      final task = ShiftTask(id: 't1', desc: 'Patrol lobby');
      final updated = task.copyWith(completed: true);

      expect(updated.id, 't1');
      expect(updated.desc, 'Patrol lobby');
      expect(updated.completed, true);
    });

    test('defaults completed to false', () {
      final task = ShiftTask(id: 't1', desc: 'Check cameras');
      expect(task.completed, false);
    });
  });

  group('Shift', () {
    test('copyWith updates fields', () {
      final shift = Shift(
        id: 's1',
        day: 'Monday',
        date: 'Jan 1',
        fullDate: '2024-01-01',
        time: '08:00 - 16:00',
        role: 'Guard',
        location: 'Lobby',
      );
      final updated = shift.copyWith(color: 'emerald', notes: 'Bring ID');

      expect(updated.id, 's1');
      expect(updated.color, 'emerald');
      expect(updated.notes, 'Bring ID');
      expect(updated.role, 'Guard');
    });

    test('isToday defaults to false', () {
      final shift = Shift(
        id: 's1',
        day: 'Monday',
        date: 'Jan 1',
        fullDate: '2024-01-01',
        time: '08:00 - 16:00',
        role: 'Guard',
        location: 'Lobby',
      );
      expect(shift.isToday, false);
    });
  });

  group('WeekDay', () {
    test('copyWith updates hasShift', () {
      final day = WeekDay(fullDate: '2024-01-01', dayName: 'Mon', dayNum: '1');
      final updated = day.copyWith(hasShift: true);

      expect(updated.hasShift, true);
      expect(updated.isToday, false);
    });
  });
}
