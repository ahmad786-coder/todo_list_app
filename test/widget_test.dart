import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:task_master/main.dart';

void main() {
  testWidgets('App smoke test - renders homepage', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text("All To-Do's"), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });
}
