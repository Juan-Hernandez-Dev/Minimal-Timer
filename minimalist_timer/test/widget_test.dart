import 'package:flutter_test/flutter_test.dart';

import 'package:minimalist_timer/main.dart';

void main() {
  testWidgets('App launches with tab navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MinimalistTimerApp());

    // Verify that tabs are present
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Pomodoro'), findsOneWidget);

    // Verify Timer tab content is visible
    expect(find.text('Focus Timer'), findsOneWidget);
  });
}
