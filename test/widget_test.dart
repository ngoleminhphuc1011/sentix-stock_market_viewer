
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:sentix/main.dart';
import 'package:sentix/database/database_helper.dart';

void main() {
  testWidgets('SENTIX home screen loads', (WidgetTester tester) async {
    // We need to provide DatabaseHelper since it's used in main.dart
    // For a real test, you'd mock this. Here we just pump the widget.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<DatabaseHelper>.value(value: DatabaseHelper.instance),
        ],
        child: const SentixApp(),
      ),
    );

    // Verify that our app name is found.
    expect(find.text('S E N T I X'), findsOneWidget);
    expect(find.text('Luxury Stock Sentiment Tracker'), findsOneWidget);
  });
}
