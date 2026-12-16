import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
import '../domain/memory_game.dart';
import '../domain/mini_games.dart';
import 'mini_game_ui.dart';

/// The memory cards: 16 cards face down, 8 pairs of the game's objects.
class MemoryGameScreen extends ConsumerStatefulWidget {
  const MemoryGameScreen({super.key, this.random});

  /// For tests: a fixed deal.
  final math.Random? random;

  /// Pairs on the table.
  static const int pairs = 8;

  @override
  ConsumerState<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends ConsumerState<MemoryGameScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  MemoryGame? _game;
  bool _finished = false;

  /// How long two cards that do not match stay up.
  static const Duration _look = Duration(milliseconds: 750);

  void _deal(List<ObjectPicture> pictures) {
    final chosen = [...pictures]..shuffle(_random);
    setState(() {
      _finished = false;
      _game = MemoryGame.deal([
        for (final picture in chosen.take(MemoryGameScreen.pairs)) picture.icon,
      ], _random);
    });
  }

  Future<void> _turn(int place) async {
    final game = _game;
    if (game == null || _finished) return;
    final next = game.turn(place);
    if (identical(next, game)) return;
    setState(() => _game = next);
    final feedback = ref.read(gameFeedbackProvider);
    if (next.matched.length > game.matched.length) {
      feedback.found();
    } else {
      unawaited(HapticFeedback.selectionClick());
    }
    if (next.mustHide) {
      await Future<void>.delayed(_look);
      if (!mounted || !identical(_game, next)) return;
      setState(() => _game = next.hide());
    }
    if (next.isDone) await _finish(next);
  }

  Future<void> _finish(MemoryGame game) async {
    _finished = true;
    ref.read(gameFeedbackProvider).levelComplete();
    final stars = game.stars;
    final prize = MemoryGame.prizeFor(stars);
    final now = ref.read(clockProvider)();
    final paid = await payPlay(
      ref.read(progressRepositoryProvider),
      MiniGame.memory,
      now,
      gold: prize.gold,
    );
    ref.invalidate(miniGamesStatusProvider);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await showMiniGameResult(
      context,
      game: MiniGame.memory,
      title: 'Hepsini eşleştirdin!',
      stars: stars,
      text: '${game.moves} hamlede bitirdin.',
      paid: paid,
      onAgain: () {
        final pictures = ref.read(objectPicturesProvider).value;
        if (pictures != null) _deal(pictures);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pictures = ref.watch(objectPicturesProvider);
    if (_game == null && pictures.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _game == null) _deal(pictures.value!);
      });
    }
    final game = _game;
    return MiniGamePage(
      title: MiniGame.memory.title,
      subtitle: game == null
          ? null
          : 'Hamle: ${game.moves}   ·   Bulunan: '
                '${game.matched.length ~/ 2}/${game.pairs}',
      child: game == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, box) {
                const gap = 10.0;
                const columns = 4;
                final rows = (game.cards.length / columns).ceil();
                final width = math.min(
                  (box.maxWidth - 32 - (columns - 1) * gap) / columns,
                  ((box.maxHeight - 40 - (rows - 1) * gap) / rows) / 1.2,
                );
                return Center(
                  child: SizedBox(
                    width: columns * width + (columns - 1) * gap,
                    child: Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (var place = 0; place < game.cards.length; place++)
                          SizedBox(
                            width: width,
                            height: width * 1.2,
                            child: _MemoryCard(
                              picture: game.cards[place],
                              up: game.isUp(place),
                              matched: game.matched.contains(place),
                              onTap: () => _turn(place),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// One card: a green back with a question mark, or the picture.
class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.picture,
    required this.up,
    required this.matched,
    required this.onTap,
  });

  final String picture;
  final bool up;
  final bool matched;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: !up,
      label: up ? 'Açık kart' : 'Kapalı kart',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: up ? 1 : 0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeInOut,
          builder: (context, turn, _) {
            final front = turn >= 0.5;
            final angle = front ? (turn - 1) * math.pi : turn * math.pi;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(angle),
              child: front ? _face() : _back(),
            );
          },
        ),
      ),
    );
  }

  Widget _back() => Container(
    decoration: _frame(
      const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3E8E41), Color(0xFF1B5E20)],
      ),
      const Color(0xFFE0B84E),
    ),
    alignment: Alignment.center,
    child: FittedBox(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          '?',
          style: embossedLettering(40, edge: const Color(0xFF0F3A12)),
        ),
      ),
    ),
  );

  Widget _face() => Container(
    decoration: _frame(
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF8E6), Color(0xFFEBD8B0)],
      ),
      matched ? const Color(0xFF43A047) : const Color(0xFF8A5A14),
    ),
    padding: const EdgeInsets.all(6),
    child: Image.asset(
      picture,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  );

  static BoxDecoration _frame(Gradient fill, Color edge) => BoxDecoration(
    gradient: fill,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: edge, width: 3),
    boxShadow: const [
      BoxShadow(color: Color(0x88000000), offset: Offset(0, 3)),
    ],
  );
}
