import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finserve/screens/about_screen.dart';
import 'package:finserve/theme/app_theme.dart';

void main() {
  testWidgets('AboutScreen renders project details, formula, steps, and tech stack',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: AboutScreen()),
      ),
    );

    expect(find.text('finserve — Household Food Cost Ratio'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
    expect(find.text('Problem Statement'), findsOneWidget);
    expect(find.text('Expected Outcome'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Formula'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.pump();
    expect(find.text('Formula'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('SQLite (sqflite)'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.pump();

    expect(find.text('How to Use'), findsOneWidget);
    expect(find.text('Technologies Used'), findsOneWidget);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('Material 3'), findsOneWidget);
    expect(find.text('SQLite (sqflite)'), findsOneWidget);
  });
}
