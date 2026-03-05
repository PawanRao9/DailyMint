// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:dailymint/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
  await tester.pumpWidget(const DailyMintApp());

    // Verify that the app launches successfully.
  expect(find.text('DailyMint'), findsWidgets);
  });
}
