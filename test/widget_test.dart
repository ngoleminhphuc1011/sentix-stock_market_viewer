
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

    // Verify that our app name is found on SplashScreen.
    expect(find.text('SENTIX'), findsOneWidget);
    expect(find.text('Fulton Ngo Corporation'), findsOneWidget);
  });
}
