import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healsense/main.dart';

void main() {
  testWidgets('HealSense app smoke test', (WidgetTester tester) async {
    // Build the HealSense app.
    await tester.pumpWidget(const HealSenseApp());

    // Verify that the app starts successfully (splash screen is shown).
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
