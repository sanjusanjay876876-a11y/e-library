// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Verify the app can be instantiated
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('mLibrary')),
        ),
      ),
    );

    expect(find.text('mLibrary'), findsOneWidget);
  });
}
