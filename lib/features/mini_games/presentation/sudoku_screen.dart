import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../gameplay/presentation/widgets/hint_buying.dart';
import '../../gameplay/presentation/widgets/lives_hearts.dart';
import '../../progress/application/progress_providers.dart';
import '../application/mini_games_providers.dart';
import '../domain/mini_games.dart';
import '../domain/picture_sudoku.dart';
import 'mini_game_ui.dart';

/// The picture sudoku: four of the game's objects for the numbers.
class SudokuScreen extends ConsumerStatefulWidget {
  const SudokuScreen({super.key, this.random});

  /// For tests: a fixed puzzle.
  final math.Random? random;

  @override
  ConsumerState<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends ConsumerState<SudokuScreen> {
  late final math.Random _random = widget.random ?? math.Random();
  PictureSudoku? _puzzle;
  List<String> _pictures = const [];
  int? _selected;

  /// A cell that just took a wrong picture: it flashes red.
  int? _wrongCell;
  bool _finished = false;

  /// A hint being paid for: a second tap waits.
  bool _buying = false;

  void _start(List<ObjectPicture> pool) {
    final chosen = [...pool]..shuffle(_random);
    setState(() {
      _pictures = [for (final p in chosen.take(PictureSudoku.size)) p.icon];
      _puzzle = PictureSudoku.generate(_random);
      _selected = null;
      _wrongCell = null;
      _finished = false;
    });
  }

  void _select(int cell) {
    final puzzle = _puzzle;
    if (puzzle == null || _finished || puzzle.cells[cell] != null) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _selected = cell);
  }

  Future<void> _place(int picture) async {
    final puzzle = _puzzle;
    final cell = _selected;
    if (puzzle == null || cell == null || _finished) return;
    final (:next, :right) = puzzle.place(cell, picture);
    final feedback = ref.read(gameFeedbackProvider);
    if (right) {
      feedback.found();
      setState(() {
        _puzzle = next;
        _selected = null;
      });
    } else {
      feedback.missed();
      setState(() {
        _puzzle = next;
        _wrongCell = cell;
      });
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (mounted) setState(() => _wrongCell = null);
    }
    await _checkEnd(next);
  }

  Future<void> _hint() async {
    final puzzle = _puzzle;
    if (puzzle == null || _finished || _buying) return;
    final filled = puzzle.hint(_random);
    if (filled == null) return;
    _buying = true;
    final bool spent;
    try {
      spent = await spendHintOrShop(context, ref, referenceId: 'sudoku');
    } finally {
      _buying = false;
    }
    if (!mounted || !spent) return;
    ref.read(gameFeedbackProvider).hint();
    setState(() {
      _puzzle = filled.next;
      if (_selected == filled.cell) _selected = null;
    });
    await _checkEnd(filled.next);
  }

  Future<void> _checkEnd(PictureSudoku puzzle) async {
    if (_finished || !(puzzle.isSolved || puzzle.isLost)) return;
    setState(() => _finished = true);
    final won = puzzle.isSolved;
    if (won) ref.read(gameFeedbackProvider).levelComplete();
    final stars = won ? puzzle.stars : 0;
    final paid = won
        ? await payPlay(
            ref.read(progressRepositoryProvider),
            MiniGame.sudoku,
            ref.read(clockProvider)(),
            gold: PictureSudoku.prizeFor(stars).gold,
          )
        : null;
    ref.invalidate(miniGamesStatusProvider);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    await showMiniGameResult(
      context,
      title: won ? 'Tabloyu tamamladın!' : 'Hata hakkın bitti',
      stars: stars,
      text: won
          ? '${puzzle.mistakes} hatayla bitirdin.'
          : 'Bir daha dene, bu kez olur!',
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
    if (_puzzle == null && pool != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _puzzle == null) _start(pool);
      });
    }
    final puzzle = _puzzle;
    return MiniGamePage(
      title: MiniGame.sudoku.title,
      subtitle: 'Her satırda, sütunda ve kutuda her resim bir kez olsun.',
      child: puzzle == null
          ? const Center(child: CircularProgressIndicator())
          : _board(puzzle),
    );
  }

  Widget _board(PictureSudoku puzzle) {
    final hints = ref.watch(freeHintsProvider).value ?? 0;
    return LayoutBuilder(
      builder: (context, box) {
        // Whole pixels, so four cells always fit in a row.
        final cell =
            (math.min(box.maxWidth - 32, box.maxHeight - 290) /
                    PictureSudoku.size)
                .floorToDouble();
        final side = cell * PictureSudoku.size;
        return Column(
          children: [
            const SizedBox(height: 10),
            LivesHearts(
              left: PictureSudoku.lives - puzzle.mistakes,
              total: PictureSudoku.lives,
            ),
            const SizedBox(height: 10),
            Container(
              // The padding and the border round the cells.
              width: side + 14,
              height: side + 14,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF6D4C2E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE0B84E), width: 3),
              ),
              child: Wrap(
                children: [
                  for (var i = 0; i < puzzle.cells.length; i++)
                    _Cell(
                      key: ValueKey(i),
                      size: cell,
                      picture: switch (puzzle.cells[i]) {
                        final p? => _pictures[p],
                        null => null,
                      },
                      given: puzzle.given.contains(i),
                      selected: _selected == i,
                      wrong: _wrongCell == i,
                      // Thicker lines round the 2 x 2 boxes.
                      edge: EdgeInsets.only(
                        right: i % 4 == 1 ? 3 : 1,
                        left: i % 4 == 2 ? 3 : 1,
                        bottom: i ~/ 4 == 1 ? 3 : 1,
                        top: i ~/ 4 == 2 ? 3 : 1,
                      ),
                      onTap: () => _select(i),
                    ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              _selected == null
                  ? 'Boş bir kutuya dokun.'
                  : 'Bu kutuya hangi resim gelir?',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFFF1D0),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                for (var p = 0; p < _pictures.length; p++)
                  _Choice(
                    picture: _pictures[p],
                    label: 'Resim ${p + 1}',
                    size: math.min(72, (box.maxWidth - 80) / 4),
                    onTap: _selected == null || _finished
                        ? null
                        : () => _place(p),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ArtButton(
              label: 'İpucu ($hints)',
              icon: GameArt.hint,
              color: ArtButtonColor.orange,
              height: 48,
              minWidth: 150,
              onPressed: _finished ? null : _hint,
            ),
            const SizedBox(height: 22),
          ],
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    super.key,
    required this.size,
    required this.picture,
    required this.given,
    required this.selected,
    required this.wrong,
    required this.edge,
    required this.onTap,
  });

  final double size;
  final String? picture;
  final bool given;
  final bool selected;
  final bool wrong;
  final EdgeInsets edge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final picture = this.picture;
    return Semantics(
      button: picture == null,
      label: picture == null ? 'Boş kutu' : 'Dolu kutu',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          padding: edge,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: wrong
                  ? const Color(0xFFF08A7E)
                  : selected
                  ? const Color(0xFFFFE08A)
                  : given
                  ? const Color(0xFFEBD8B0)
                  : const Color(0xFFFFF8E6),
              borderRadius: BorderRadius.circular(6),
            ),
            child: picture == null
                ? null
                : Image.asset(
                    picture,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A picture to put in the selected cell.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.picture,
    required this.label,
    required this.size,
    required this.onTap,
  });

  final String picture;
  final String label;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: onTap == null ? 0.5 : 1,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0B84E), width: 3),
              boxShadow: const [
                BoxShadow(color: Color(0x88000000), offset: Offset(0, 3)),
              ],
            ),
            child: Image.asset(
              picture,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
