import 'package:flutter_test/flutter_test.dart';
import 'package:ai_virtual_dietitian/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Check HomeScreen UI elements', (WidgetTester tester) async {
    // Build our DietitianApp and trigger a frame.
    await tester.pumpWidget(const DietitianApp());

    // Verify the Home screen app bar title is displayed.
    expect(find.text('AI Virtual Dietitian'), findsOneWidget);

    // Verify cards on HomeScreen exist (update titles if needed)
    expect(find.text('Diet Recommendations'), findsOneWidget);
    expect(find.text('Dietitian AI Chat'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
