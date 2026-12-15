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
import '../domain/mini_games.dart';
import '../domain/word_game.dart';
import 'mini_game_ui.dart';

/// The word game: a pictured object whose name is put together from its
/// shuffled letters, five words a round.
class WordGameScreen extends ConsumerStatefulWidget {
  const WordGameScreen({super.key, this.random});

  /// For tests: fixed words and letters.
  final math.Random? random;

  @override
  ConsumerState<WordGameScreen> createState() => _WordGameScreenState();
}

class _WordGameScreenState extends ConsumerState<WordGameScreen> {
  late final math.Random _random = widget.random ?? math.Random();

  List<ObjectPicture> _round = const [];
  int _index = 0;
  int _right = 0;
  WordPuzzle? _puzzle;

  /// A full answer that was wrong: the boxes shake red.
  bool _wrong = false;

  /// The word was found; the next one comes after a moment.
  bool _solved = false;
  bool _finished = false;

  void _start(List<ObjectPicture> pictures) {
    final words = [
      for (final picture in pictures)
        if (WordPuzzle.fits(picture.name)) picture,
    ]..shuffle(_random);
    setState(() {
      _round = words.take(WordPuzzle.perRound).toList();
      _index = 0;
      _right = 0;
      _finished = false;
      _show();
    });
  }

  void _show() {
    _solved = false;
    _wrong = false;
    _puzzle = WordPuzzle.of(_round[_index].name, _random);
  }

  Future<void> _check(WordPuzzle puzzle) async {
    if (!puzzle.isFull) return;
    if (puzzle.isRight) {
      ref.read(gameFeedbackProvider).found();
      setState(() {
        _solved = true;
        _right++;
      });
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (mounted) await _next();
      return;
    }
    ref.read(gameFeedbackProvider).missed();
    setState(() => _wrong = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted || !identical(_puzzle, puzzle)) return;
    setState(() {
      _wrong = false;
      _puzzle = puzzle.clearWrong();
    });
  }

  void _place(int tile) {
    final puzzle = _puzzle;
    if (puzzle == null || _solved || _wrong) return;
    final next = puzzle.place(tile);
    if (identical(next, puzzle)) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _puzzle = next);
    unawaited(_check(next));
  }

  void _takeBack(int slot) {
    final puzzle = _puzzle;
    if (puzzle == null || _solved || _wrong) return;
    setState(() => _puzzle = puzzle.takeBack(slot));
  }

  /// A letter given away for a hint.
  Future<void> _hint() async {
    final puzzle = _puzzle;
    if (puzzle == null || _solved || _wrong) return;
    final next = puzzle.reveal();
    if (next == null) return;
    final spent = await ref
        .read(progressRepositoryProvider)
        .trySpendFreeHint(
          referenceId: 'words:${puzzle.answer}',
          at: ref.read(clockProvider)(),
        );
    if (!mounted) return;
    if (!spent) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'İpucun kalmadı. Bölümlerden ve günlük ödüllerden ipucu '
              'kazanabilirsin.',
            ),
          ),
        );
      return;
    }
    ref.read(gameFeedbackProvider).hint();
    setState(() => _puzzle = next);
    unawaited(_check(next));
  }

  Future<void> _skip() async {
    if (_solved || _wrong) return;
    await _next();
  }

  Future<void> _next() async {
    if (_index + 1 < _round.length) {
      setState(() {
        _index++;
        _show();
      });
      return;
    }
    if (_finished) return;
    setState(() => _finished = true);
    ref.read(gameFeedbackProvider).levelComplete();
    final prize = WordPuzzle.prizeFor(_right);
    final paid = await payPlay(
      ref.read(progressRepositoryProvider),
      MiniGame.words,
      ref.read(clockProvider)(),
      gold: prize.gold,
    );
    ref.invalidate(miniGamesStatusProvider);
    if (!mounted) return;
    await showMiniGameResult(
      context,
      title: _right == _round.length ? 'Hepsini bildin!' : 'Tur bitti!',
      stars: _right >= _round.length
          ? 3
          : _right >= _round.length - 2
          ? 2
          : 1,
      text: '${_round.length} kelimeden $_right tanesini buldun.',
      paid: paid?.gift,
      onAgain: () {
        final pictures = ref.read(objectPicturesProvider).value;
        if (pictures != null) _start(pictures);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pictures = ref.watch(objectPicturesProvider);
    if (_puzzle == null && pictures.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _puzzle == null) _start(pictures.value!);
      });
    }
    final puzzle = _puzzle;
    return MiniGamePage(
      title: MiniGame.words.title,
      subtitle: puzzle == null
          ? null
          : 'Kelime ${_index + 1}/${_round.length}   ·   Doğru: $_right',
      child: puzzle == null
          ? const Center(child: CircularProgressIndicator())
          : _board(puzzle),
    );
  }

  Widget _board(WordPuzzle puzzle) {
    final hints = ref.watch(freeHintsProvider).value ?? 0;
    return LayoutBuilder(
      builder: (context, box) {
        final longest = puzzle.wordLengths.reduce(math.max);
        final slot = math.min((box.maxWidth - 32) / longest - 6, 46.0);
        final picture = math.min(box.maxHeight * 0.32, 200.0);
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: picture,
              height: picture,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3D6),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _solved
                      ? const Color(0xFF43A047)
                      : const Color(0xFFE0B84E),
                  width: 4,
                ),
              ),
              child: Image.asset(
                _round[_index].icon,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const Spacer(),
            _Slots(
              puzzle: puzzle,
              size: slot,
              wrong: _wrong,
              solved: _solved,
              onTap: _takeBack,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var tile = 0; tile < puzzle.tiles.length; tile++)
                    _Tile(
                      letter: puzzle.tiles[tile],
                      size: math.min(slot + 4, 50),
                      used: puzzle.isUsed(tile),
                      onTap: () => _place(tile),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                ArtButton(
                  label: 'İpucu ($hints)',
                  icon: GameArt.hint,
                  color: ArtButtonColor.orange,
                  height: 48,
                  minWidth: 140,
                  onPressed: _solved || _wrong ? null : _hint,
                ),
                ArtButton(
                  label: 'Pas',
                  color: ArtButtonColor.blue,
                  height: 48,
                  minWidth: 110,
                  onPressed: _solved || _wrong ? null : _skip,
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

/// The boxes of the answer, word by word.
class _Slots extends StatelessWidget {
  const _Slots({
    required this.puzzle,
    required this.size,
    required this.wrong,
    required this.solved,
    required this.onTap,
  });

  final WordPuzzle puzzle;
  final double size;
  final bool wrong;
  final bool solved;
  final void Function(int slot) onTap;

  @override
  Widget build(BuildContext context) {
    var slot = 0;
    final words = <Widget>[];
    for (final length in puzzle.wordLengths) {
      words.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [for (var i = 0; i < length; i++) _box(slot++)],
        ),
      );
    }
    return Semantics(
      label: solved ? 'Doğru: ${puzzle.answer}' : 'Cevap kutuları',
      child: TweenAnimationBuilder<double>(
        key: ValueKey(wrong),
        tween: Tween(begin: 0, end: wrong ? 1 : 0),
        duration: const Duration(milliseconds: 420),
        builder: (context, shake, child) => Transform.translate(
          offset: Offset(math.sin(shake * math.pi * 6) * 10 * (1 - shake), 0),
          child: child,
        ),
        child: Column(spacing: 10, children: words),
      ),
    );
  }

  Widget _box(int slot) {
    final letter = puzzle.letterAt(slot);
    final hinted = puzzle.revealed.contains(slot);
    final color = solved
        ? const Color(0xFF66BB6A)
        : wrong
        ? const Color(0xFFF08A7E)
        : hinted
        ? const Color(0xFFFFE08A)
        : const Color(0xFFFFF8E6);
    return GestureDetector(
      onTap: () => onTap(slot),
      child: Container(
        width: size,
        height: size * 1.15,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF8A5A14), width: 2.5),
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Text(
              letter ?? '',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: solved ? Colors.white : GameArt.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A letter to place; faded once placed.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.letter,
    required this.size,
    required this.used,
    required this.onTap,
  });

  final String letter;
  final double size;
  final bool used;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: !used,
      label: 'Harf $letter',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: used ? null : onTap,
        child: AnimatedOpacity(
          opacity: used ? 0.25 : 1,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5CB85C), Color(0xFF2E7D32)],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE0B84E), width: 2.5),
              boxShadow: const [
                BoxShadow(color: Color(0x88000000), offset: Offset(0, 3)),
              ],
            ),
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  letter,
                  style: embossedLettering(26, edge: const Color(0xFF0F3A12)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
