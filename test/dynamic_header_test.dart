import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentix/features/navigation/widgets/sentix_dynamic_header.dart';

void main() {
  group('SentixDynamicHeader Widget Tests', () {
    testWidgets('renders compact top-left SENTIX and top-right profile pill with avatar and tap response',
        (WidgetTester tester) async {
      bool profileTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SentixDynamicHeader(
              progress: 1.0,
              userName: 'Zen',
              userAvatarAsset: 'assets/icon/Trader.png',
              onProfileTap: () {
                profileTapped = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Brand Title
      expect(find.text('SENTIX'), findsOneWidget);

      // Compact user name pill
      expect(find.text('Zen'), findsOneWidget);

      // Custom avatar asset image rendered
      expect(find.byType(Image), findsOneWidget);

      // Tap profile pill on top-right
      await tester.tap(find.text('Zen'));
      await tester.pumpAndSettle();

      expect(profileTapped, isTrue);
    });
  });
}
