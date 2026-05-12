import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/widgets/glass_card.dart';
import '../test_helpers.dart';

void main() {
  group('GlassCard', () {
    testWidgets('renders child content', (tester) async {
      await pumpMaterialWidget(
        tester,
        const GlassCard(
          child: Text('Hello Glass'),
        ),
      );

      expect(find.text('Hello Glass'), findsOneWidget);
    });

    testWidgets('renders with custom dimensions', (tester) async {
      await pumpMaterialWidget(
        tester,
        const GlassCard(
          width: 200,
          height: 100,
          child: SizedBox.shrink(),
        ),
      );

      expect(find.byType(GlassCard), findsOneWidget);
      final glassCard = tester.widget<GlassCard>(find.byType(GlassCard));
      expect(glassCard.width, 200);
      expect(glassCard.height, 100);
    });

    testWidgets('applies border radius', (tester) async {
      await pumpMaterialWidget(
        tester,
        const GlassCard(
          borderRadius: 16,
          child: SizedBox.shrink(),
        ),
      );

      final glassCard = tester.widget<GlassCard>(find.byType(GlassCard));
      expect(glassCard.borderRadius, 16);
    });
  });
}
