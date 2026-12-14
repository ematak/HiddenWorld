import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/domain/game_session.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/object_tray.dart';
import 'package:hidden_world/features/level/domain/level.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/level_fixtures.dart';

void main() {
  // Test level (100 x 50 px): the cup covers x 40..60, y 20..30.
  final t0 = DateTime(2026, 1, 1, 12);

  HiddenObject withPicture(HiddenObject object) => object.copyWith(
    icon: 'assets/images/objects/${object.id}.png',
    clue: 'Riddle of ${object.id}',
  );

  GameSession start({required bool pictures}) {
    final level = testLevel();
    return GameSession.start(
      pictures
          ? level.copyWith(objects: level.objects.map(withPicture).toList())
          : level,
      startedAt: t0,
    );
  }

  Future<void> pump(
    WidgetTester tester,
    GameSession session, {
    Set<String> pending = const {},
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ObjectTray(session: session, pending: pending),
      ),
    ),
  );

  testWidgets('objects with a picture show it, named for screen readers', (
    tester,
  ) async {
    await pump(tester, start(pictures: true));

    expect(find.byType(Image), findsNWidgets(2));
    // No writing under the pictures: a long press names them.
    expect(find.text('Fincan'), findsNothing);
    expect(find.byType(Chip), findsNothing);
    expect(find.bySemanticsLabel('Fincan'), findsOneWidget);
  });

  testWidgets('objects without a picture fall back to their name', (
    tester,
  ) async {
    await pump(tester, start(pictures: false));

    expect(find.byType(Image), findsNothing);
    expect(find.widgetWithText(Chip, 'Fincan'), findsOneWidget);
  });

  testWidgets('found objects move behind the ones still to find', (
    tester,
  ) async {
    final (session, _) = start(pictures: true).tap(
      (x: 50.0, y: 25.0),
      tolerance: 1,
      at: t0.add(const Duration(seconds: 5)),
    );
    await pump(tester, session);

    expect(
      tester.getTopLeft(find.byTooltip('Object key')).dx,
      lessThan(tester.getTopLeft(find.byTooltip('Fincan')).dx),
    );
  });

  testWidgets('a found object still flying to the list is not ticked yet', (
    tester,
  ) async {
    final (found, _) = start(pictures: false).tap(
      (x: 50.0, y: 25.0),
      tolerance: 1,
      at: t0.add(const Duration(seconds: 5)),
    );

    await pump(tester, found, pending: {'cup'});
    expect(find.byIcon(Icons.check), findsNothing);

    await pump(tester, found);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
