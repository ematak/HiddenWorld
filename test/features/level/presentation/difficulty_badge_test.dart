import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/level_difficulty.dart';
import 'package:hidden_world/features/level/presentation/difficulty_badge.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, LevelDifficulty difficulty) => tester
      .pumpWidget(MaterialApp(home: DifficultyBadge(difficulty: difficulty)));

  testWidgets('harder levels are named', (tester) async {
    await pump(tester, LevelDifficulty.challenging);
    expect(find.text('Zorlu'), findsOneWidget);

    await pump(tester, LevelDifficulty.hard);
    expect(find.text('Usta'), findsOneWidget);
  });

  testWidgets('a normal level shows nothing', (tester) async {
    await pump(tester, LevelDifficulty.normal);
    expect(find.text('Normal'), findsNothing);
  });

  testWidgets('the compact badge keeps the name for screen readers', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DifficultyBadge(difficulty: LevelDifficulty.hard, compact: true),
      ),
    );
    expect(find.text('Usta'), findsNothing);
    expect(find.bySemanticsLabel('Usta'), findsOneWidget);
  });

  testWidgets('the prominent badge over the scene names the level kind', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DifficultyBadge(
          difficulty: LevelDifficulty.challenging,
          prominent: true,
        ),
      ),
    );
    expect(find.text('Zorlu bölüm'), findsOneWidget);
  });

  test('harder levels have their own colour, a normal one none', () {
    final challenging = DifficultyBadge.colorOf(LevelDifficulty.challenging);
    final hard = DifficultyBadge.colorOf(LevelDifficulty.hard);

    expect(DifficultyBadge.colorOf(LevelDifficulty.normal), isNull);
    expect(challenging, isNotNull);
    expect(hard, isNotNull);
    expect(challenging, isNot(hard));
  });
}
