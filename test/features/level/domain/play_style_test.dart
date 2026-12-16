import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/level/domain/play_style.dart';

void main() {
  test('the first levels are plain, then every 7th has the flashlight', () {
    expect([
      for (var n = 1; n < PlayStyle.firstStyled; n++) PlayStyle.forNumber(n),
    ], everyElement(PlayStyle.normal));
    expect(PlayStyle.forNumber(7), PlayStyle.flashlight);
    expect(PlayStyle.forNumber(14), PlayStyle.flashlight);
    expect(PlayStyle.forNumber(4), PlayStyle.normal);
    expect(PlayStyle.forNumber(6), PlayStyle.normal);
    expect(PlayStyle.flashlight.intro, isNotEmpty);
  });
}
