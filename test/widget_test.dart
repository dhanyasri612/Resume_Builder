// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:resume_builder/main.dart';

void main() {
  testWidgets('Shows Firebase setup screen when config is missing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ResumeBuilderApp());
    await tester.pumpAndSettle();

    expect(find.text('Firebase Setup Required'), findsOneWidget);
    expect(
      find.textContaining('Firebase Auth scaffold is ready'),
      findsOneWidget,
    );
  });
}
