// This is a basic Flutter widget test for EduLink.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:edulink/app.dart';

void main() {
  testWidgets('EduLink app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const App());

    // Verify that the app loads successfully
    // The app should show the login screen or splash screen
    await tester.pumpAndSettle();

    // Basic smoke test - app should render without errors
    expect(find.byType(App), findsOneWidget);
  });
}
