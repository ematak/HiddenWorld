import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/app/router/app_routes.dart';
import 'package:hidden_world/features/gameplay/domain/game_mode.dart';

void main() {
  test('classic levels keep a short URL', () {
    expect(AppRoutes.level('w', 'l'), '/home/worlds/w/levels/l');
  });

  test('other modes travel as a query parameter', () {
    expect(
      AppRoutes.level('w', 'l', mode: GameMode.timed),
      '/home/worlds/w/levels/l?mode=timed',
    );
  });

  test('mode ids round-trip and unknown ids are rejected', () {
    for (final mode in GameMode.values) {
      expect(GameMode.fromId(mode.id), mode);
    }
    expect(GameMode.fromId('arcade'), isNull);
    expect(GameMode.fromId(null), isNull);
  });
}
