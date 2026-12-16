import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/mini_games/presentation/mini_game_ui.dart';

void main() {
  test('a round under way points to the next play', () {
    expect(
      roundText(played: 1, total: 3, justPaid: true),
      '1/3 tamamlandı. Sıradaki bölüm seni bekliyor!',
    );
    expect(
      roundText(played: 2, total: 3, justPaid: true),
      '2/3 tamamlandı. Sıradaki bölüm seni bekliyor!',
    );
  });

  test('the last play of the day says see you tomorrow', () {
    expect(
      roundText(played: 3, total: 3, justPaid: true),
      '3/3 tamamlandı! Yarın yine bekleriz.',
    );
    expect(
      roundText(played: 3, total: 3, justPaid: false),
      '3/3 tamamlandı! Şimdi ödülsüz oynuyorsun, yarın yine bekleriz.',
    );
  });

  test('a game played once a day has no count', () {
    expect(
      roundText(played: 1, total: 1, justPaid: true),
      'Bugünkü görev tamam! Yarın yine bekleriz.',
    );
  });
}
