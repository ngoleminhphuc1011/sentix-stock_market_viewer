import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentix/features/navigation/widgets/sentix_dynamic_header.dart';

void main() {
  group('SentixDynamicHeader Widget Tests', () {
    testWidgets('renders centered SENTIX and greeting in expanded state (progress = 0.0)',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SentixDynamicHeader(
              progress: 0.0,
              userName: 'Alexander Vance',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Brand Title
      expect(find.text('SENTIX'), findsOneWidget);

      // Centered greeting is visible
      expect(find.textContaining('Alexander Vance'), findsOneWidget);
    });

    testWidgets('renders compact top-left SENTIX and top-right profile pill (progress = 1.0)',
        (WidgetTester tester) async {
      bool profileTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SentixDynamicHeader(
              progress: 1.0,
              userName: 'Zen',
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

      // Tap profile pill on top-right
      await tester.tap(find.text('Zen'));
      await tester.pumpAndSettle();

      expect(profileTapped, isTrue);
    });

    testWidgets('renders custom userAvatarAsset in top-right profile pill when compact',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SentixDynamicHeader(
              progress: 1.0,
              userName: 'Zen',
              userAvatarAsset: 'assets/icon/Trader.png',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
    });
  });
}
