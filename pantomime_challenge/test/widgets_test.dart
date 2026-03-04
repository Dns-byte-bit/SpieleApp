import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantomime_challenge/widgets/achievement_badge.dart';

void main() {
  group('AchievementBadge', () {
    testWidgets('should display achievement badge', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AchievementBadge(
              id: 'test',
              title: 'Test Achievement',
              description: 'Test Description',
              icon: Icons.star,
              color: Colors.blue,
              unlocked: true,
            ),
          ),
        ),
      );

      expect(find.text('Test Achievement'), findsOneWidget);
      expect(find.text('Test Description'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('should show unlocked state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AchievementBadge(
              id: 'test',
              title: 'Test',
              description: 'Test',
              icon: Icons.star,
              color: Colors.blue,
              unlocked: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('should handle tap', (WidgetTester tester) async {
      var tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AchievementBadge(
              id: 'test',
              title: 'Test',
              description: 'Test',
              icon: Icons.star,
              color: Colors.blue,
              unlocked: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AchievementBadge));
      expect(tapped, true);
    });
  });
}

