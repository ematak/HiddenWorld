import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/gameplay/presentation/widgets/hint_nudge.dart';

void main() {
  void play(HintNudgeRules rules, int seconds) {
    for (var i = 0; i < seconds; i++) {
      rules.tick();
    }
  }

  test('a hint is offered after 10 seconds without a find', () {
    final rules = HintNudgeRules();
    play(rules, 9);
    expect(rules.showing, isFalse);
    play(rules, 1);
    expect(rules.showing, isTrue);
  });

  test('a find starts the wait again and takes the offer down', () {
    final rules = HintNudgeRules();
    play(rules, 8);
    rules.progress();
    play(rules, 8);
    expect(rules.showing, isFalse);
    play(rules, 2);
    expect(rules.showing, isTrue);
    expect(rules.progress(), isTrue);
    expect(rules.showing, isFalse);
  });

  test('an offer left alone goes after a while', () {
    final rules = HintNudgeRules();
    play(rules, 10);
    play(rules, 7);
    expect(rules.showing, isTrue);
    play(rules, 1);
    expect(rules.showing, isFalse);
  });

  test('comes at most twice in a play', () {
    final rules = HintNudgeRules();
    var offers = 0;
    for (var i = 0; i < 600; i++) {
      final wasUp = rules.showing;
      rules.tick();
      if (rules.showing && !wasUp) offers++;
    }
    expect(offers, 2);
  });
}
