import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentix/features/profile/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ProfileScreen Widget Tests', () {
    testWidgets('renders circular avatar, plus action button, and profile identity',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileScreen(userName: 'Alexander Vance'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Profile Name
      expect(find.text('Alexander Vance'), findsOneWidget);

      // Verify Verified Member Status Badge
      expect(find.text('SENTIX VERIFIED INVESTOR'), findsOneWidget);

      // Verify '+' add avatar button icon
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);

      // Verify edit pencil icon
      expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
    });

    testWidgets('tapping plus button opens avatar picker sheet and selects icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileScreen(userName: 'Alexander Vance'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on '+' button
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      // Verify modal bottom sheet opens with the real icons
      expect(find.text('Choose Profile Icon'), findsOneWidget);
      expect(find.text('Default'), findsOneWidget);
      expect(find.text('Trader'), findsOneWidget);
      expect(find.text('Executive'), findsOneWidget);
      expect(find.text('Analyst'), findsOneWidget);

      // Tap 'Trader' option
      await tester.tap(find.text('Trader'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Bottom sheet is now closed
      expect(find.text('Choose Profile Icon'), findsNothing);
    });

    testWidgets('tapping profile name opens luxury edit display name modal',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileScreen(userName: 'Alexander Vance'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on name area
      await tester.tap(find.text('Alexander Vance'));
      await tester.pumpAndSettle();

      // Verify luxury Edit Display Name modal opens
      expect(find.text('EDIT DISPLAY NAME'), findsOneWidget);
      expect(find.text('CANCEL'), findsOneWidget);
      expect(find.text('SAVE NAME'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);

      // Tap CANCEL button
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();

      // Modal is closed
      expect(find.text('EDIT DISPLAY NAME'), findsNothing);
    });
  });
}
