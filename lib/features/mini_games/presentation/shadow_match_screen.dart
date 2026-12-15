import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../audio/application/game_feedback.dart';
import '../../gameplay/presentation/widgets/lives_hearts.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';
import '../domain/shadow_match.dart';
import 'mini_game_ui.dart';

/// The shadow match: each picture dragged onto its own shadow.
class ShadowMatchScreen extends ConsumerStatefulWidget {
  const ShadowMatchScreen({super.key, this.random});

  /// For tests: fixed rounds.
  final math.Random? random;

  @override
  ConsumerState<ShadowMatchScreen> createState() => _ShadowMatchScreenState();
}

class _ShadowMatchScreenState extends ConsumerState<ShadowMatchScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  ShadowMatch? _game;

  /// The shadows and the pictures of this round, each in its own order.
  List<String> _shadows = const [];
  List<String> _tray = const [];

  /// A shadow that just took a wrong picture: it shakes red.
  String? _wrongShadow;
  bool _finished = false;

  void _start(List<ObjectPicture> pool) {
    final game = ShadowMatch.deal([for (final p in pool) p.icon], _random);
    _finished = false;
    _show(game);
  }

  void _show(ShadowMatch game) {
    setState(() {
      _game = game;
      _shadows = [...game.shadows]..shuffle(_random);
      _tray = [...game.pictures]..shuffle(_random);
      _wrongShadow = null;
    });
  }

  Future<void> _drop(String picture, String shadow) async {
    final game = _game;
    if (game == null || _finished) return;
    final (:next, :right) = game.drop(picture, shadow);
    final feedback = ref.read(gameFeedbackProvider);
    if (right) {
      feedback.found();
      setState(() => _game = next);
    } else {
      feedback.missed();
      setState(() {
        _game = next;
        _wrongShadow = shadow;
      });
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (mounted) setState(() => _wrongShadow = null);
      if (next.isLost && mounted) await _finish(next);
      return;
    }
    if (!next.roundDone) return;
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    if (next.isDone) {
      await _finish(next);
    } else {
      ref.read(gameFeedbackProvider).hint();
      _show(next.nextRound());
    }
  }

  Future<void> _finish(ShadowMatch game) async {
    if (_finished) return;
    _finished = true;
    final won = game.isDone;
    if (won) ref.read(gameFeedbackProvider).levelComplete();
    final paid = won
        ? await payPlay(
            ref.read(progressRepositoryProvider),
            MiniGame.shadows,
            ref.read(clockProvider)(),
            gold: ShadowMatch.prizeFor(game.mistakes).gold,
          )
        : null;
    ref.invalidate(miniGamesStatusProvider);
    if (!mounted) return;
    await showMiniGameResult(
      context,
      title: !won
          ? 'Hata hakkın bitti'
          : game.mistakes == 0
          ? 'Hiç şaşırmadın!'
          : 'Hepsini eşleştirdin!',
      stars: won ? game.stars : 0,
      text: won
          ? '${game.mistakes} hatayla bitirdin.'
          : 'Gölgelere iyi bak: bazıları ters, bazıları eğik!',
      paid: paid?.gift,
      unpaidText: won
          ? 'Bugünkü ödüllü oyunların bitti. Yarın yine gel!'
          : 'Bitirince altın kazanırsın.',
      onAgain: () {
        final pool = ref.read(objectPicturesProvider).value;
        if (pool != null) _start(pool);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pool = ref.watch(objectPicturesProvider).value;
    if (_game == null && pool != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _game == null) _start(pool);
      });
    }
    final game = _game;
    return MiniGamePage(
      title: MiniGame.shadows.title,
      subtitle: 'Her resmi kendi gölgesinin üstüne sürükle.',
      child: game == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, box) {
                final perRow = _shadows.length > 6 ? 4 : 3;
                final card = math.min(
                  104.0,
                  (box.maxWidth - 24 - 14 * perRow) / perRow,
                );
                return Column(
                  children: [
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 16,
                      children: [
                        Text(
                          'Tur ${game.round + 1}/${game.rounds.length}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFFF1D0),
                          ),
                        ),
                        LivesHearts(
                          left: ShadowMatch.lives - game.mistakes,
                          total: ShadowMatch.lives,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final shadow in _shadows)
                          _Shadow(
                            key: ValueKey('shadow:$shadow'),
                            picture: shadow,
                            size: card,
                            look: game.lookOf(shadow),
                            filled: game.placed.contains(shadow),
                            wrong: _wrongShadow == shadow,
                            onDrop: (picture) => _drop(picture, shadow),
                          ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 28),
                      decoration: const BoxDecoration(
                        color: Color(0x55000000),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final picture in _tray)
                            game.placed.contains(picture)
                                ? SizedBox(
                                    width: card * 0.9,
                                    height: card * 0.9,
                                  )
                                : _Piece(
                                    key: ValueKey('piece:$picture'),
                                    picture: picture,
                                    size: card * 0.9,
                                  ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// A picture as a black shadow.
Widget _silhouette(String picture) => ColorFiltered(
  colorFilter: const ColorFilter.mode(Color(0xFF20160C), BlendMode.srcIn),
  child: Image.asset(
    picture,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const SizedBox.shrink(),
  ),
);

Widget _picture(String picture) => Image.asset(
  picture,
  fit: BoxFit.contain,
  excludeFromSemantics: true,
  errorBuilder: (_, _, _) => const SizedBox.shrink(),
);

/// A shadow to drop its picture on; shows the picture once matched.
class _Shadow extends StatelessWidget {
  const _Shadow({
    super.key,
    required this.picture,
    required this.size,
    required this.look,
    required this.filled,
    required this.wrong,
    required this.onDrop,
  });

  final String picture;
  final double size;

  /// How the shadow is drawn; a matched picture stands upright.
  final ShadowLook look;
  final bool filled;
  final bool wrong;
  final ValueChanged<String> onDrop;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: filled ? 'Eşleşmiş gölge' : 'Gölge',
      excludeSemantics: true,
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => !filled,
        onAcceptWithDetails: (details) => onDrop(details.data),
        builder: (context, hovering, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: size,
          height: size,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: wrong
                ? const Color(0xFFF08A7E)
                : filled
                ? const Color(0xFFC8E6A0)
                : hovering.isNotEmpty
                ? const Color(0xFFFFE9A8)
                : const Color(0xFFF3E3C0),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: filled ? const Color(0xFF66BB6A) : const Color(0xFF8A5A14),
              width: 3,
            ),
            boxShadow: filled
                ? const [
                    BoxShadow(
                      color: Color(0xAAFFE082),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: filled
                ? KeyedSubtree(key: const ValueKey(1), child: _picture(picture))
                : KeyedSubtree(
                    key: const ValueKey(0),
                    child: Transform.rotate(
                      angle: look.turn,
                      child: Transform.flip(
                        flipX: look.flip,
                        child: _silhouette(picture),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A picture to drag onto its shadow.
class _Piece extends StatelessWidget {
  const _Piece({super.key, required this.picture, required this.size});

  final String picture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0B84E), width: 3),
        boxShadow: const [
          BoxShadow(color: Color(0x88000000), offset: Offset(0, 3)),
        ],
      ),
      child: _picture(picture),
    );
    return Semantics(
      label: 'Resim',
      excludeSemantics: true,
      child: Draggable<String>(
        data: picture,
        feedback: Material(
          type: MaterialType.transparency,
          child: Transform.scale(scale: 1.1, child: face),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: face),
        child: face,
      ),
    );
  }
}
