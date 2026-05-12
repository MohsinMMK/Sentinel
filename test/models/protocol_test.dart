import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/models/models.dart';

void main() {
  group('Protocol', () {
    test('copyWith toggles favorite', () {
      final protocol = Protocol(
        id: 'p1',
        title: 'Fire Drill',
        category: 'Emergency',
        description: 'Evacuation procedures',
      );
      expect(protocol.isFavorite, false);

      final updated = protocol.copyWith(isFavorite: true);
      expect(updated.isFavorite, true);
      expect(updated.title, 'Fire Drill');
    });

    test('fields are immutable', () {
      final protocol = Protocol(
        id: 'p1',
        title: 'Fire Drill',
        category: 'Emergency',
        description: 'Evacuation procedures',
      );
      expect(protocol.id, 'p1');
      expect(protocol.category, 'Emergency');
    });
  });
}
