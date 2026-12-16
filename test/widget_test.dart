import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_master/main.dart';
import 'package:task_master/services/todo_storage.dart';

void main() {
  setUp(() {
    // Fresh install: no stored tasks, no theme preference.
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  testWidgets('first launch shows stats, search and seed tasks',
      (tester) async {
    await pumpApp(tester);

    // App-bar title (the drawer header carries the same name).
    expect(find.text('Task Master'), findsWidgets);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.text("All To-Do's"), findsOneWidget);

    // Stats header.
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Remaining'), findsOneWidget);

    // Seed tasks on first launch.
    expect(find.text('Welcome to Task Master'), findsOneWidget);
    expect(find.text('Plan your day'), findsOneWidget);
  });

  testWidgets('adding a task through the form shows it in the list',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    expect(find.text('New task'), findsWidgets); // FAB label + sheet title

    await tester.enterText(
      find.byType(TextFormField).first,
      'Write widget tests',
    );
    await tester.ensureVisible(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    expect(find.text('Write widget tests'), findsOneWidget);

    // And it was persisted.
    final stored = await const TodoStorage().loadTasks();
    expect(
      stored!.any((t) => t.title == 'Write widget tests'),
      isTrue,
    );
  });

  testWidgets('empty title is rejected by form validation', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a title'), findsOneWidget);
    // Sheet is still open.
    expect(find.text('Add task'), findsOneWidget);
  });

  testWidgets('search filters the list and shows the empty state',
      (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField).first, 'Plan your');
    await tester.pumpAndSettle();
    expect(find.text('Plan your day'), findsOneWidget);
    expect(find.text('Welcome to Task Master'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'no-such-task');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Task Master'), findsOneWidget);
  });

  testWidgets('toggling a checkbox marks the task done and persists',
      (tester) async {
    await pumpApp(tester);

    final checkbox = find.byType(Checkbox).first;
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    final stored = await const TodoStorage().loadTasks();
    expect(stored!.where((t) => t.isDone), hasLength(1));
  });

  testWidgets('status filter chips switch between active and completed',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    // No seed task starts completed.
    expect(find.text('Nothing matches'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Task Master'), findsOneWidget);
  });

  testWidgets('dark mode toggle persists the preference', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(await const TodoStorage().loadDarkMode(), isTrue);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });
}
