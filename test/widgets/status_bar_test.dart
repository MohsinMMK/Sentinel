import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinel/controllers/app_controller.dart';
import 'package:sentinel/widgets/status_bar.dart';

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

  group('StatusBar', () {
    testWidgets('renders time display', (tester) async {
      await pumpMaterialWidget(
        tester,
        StatusBar(controller: controller),
      );

      // Should find time text (HH:mm format)
      expect(find.byType(StatusBar), findsOneWidget);
      expect(find.textContaining(':'), findsOneWidget);
    });

    testWidgets('renders status icons', (tester) async {
      await pumpMaterialWidget(
        tester,
        StatusBar(controller: controller),
      );

      // Signal, WiFi, Battery icons
      expect(find.byIcon(Icons.signal_cellular_alt), findsOneWidget);
      expect(find.byIcon(Icons.wifi), findsOneWidget);
      expect(find.byIcon(Icons.battery_full_rounded), findsOneWidget);
    });
  });
}
