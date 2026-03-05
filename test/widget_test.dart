import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lde/main.dart';

void main() {
  testWidgets('Flash-Lessons smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FlashLessonsApp());

    // Verify that our app bar title is present.
    expect(find.text('Flutter Flash-Lessons'), findsWidgets);

    // Verify that the helper text is present.
    expect(find.text('Select Topics:'), findsOneWidget);

    // Verify that the Navigation chip is present.
    expect(find.text('Navigation'), findsOneWidget);

    // Verify Sparkles icon is present on the FAB.
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
  });
}
