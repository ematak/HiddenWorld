import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../audio/domain/sound.dart';
import '../domain/swap_puzzle.dart';
import 'play_shell.dart';

/// "Yapboz": the place's picture in tiles that have changed places.
class SwapPuzzleScreen extends StatelessWidget {
  const SwapPuzzleScreen({super.key, required this.levelId, this.random});

  final String levelId;

  /// For tests: a fixed shuffle.
  final math.Random? random;

  @override
  Widget build(BuildContext context) => PlayShell(
    levelId: levelId,
    music: Music.puzzle,
    rule:
        'Yapboz: Parçaların yeri karışmış. Bir parçayı sürükleyip başka bir '
        'parçanın üstüne bırak, yer değiştirsinler. Birbirine uyan parçalar '
        'yapışır ve birlikte taşınır. Yerini bulan kilitlenir. Süre yok.',
    builder: (_, parts) => _Puzzle(parts: parts, random: random),
  );
}

class _Puzzle extends ConsumerStatefulWidget {
  const _Puzzle({required this.parts, this.random});

  final PlayParts parts;
  final math.Random? random;

  @override
  ConsumerState<_Puzzle> createState() => _PuzzleState();
}

class _PuzzleState extends ConsumerState<_Puzzle> {
  late SwapPuzzle _puzzle = SwapPuzzle.deal(widget.random ?? math.Random());
  int _hints = PlayBar.freeHints;

  /// The place whose piece is under the finger, and how far it has moved.
  int? _held;
  Offset _moved = Offset.zero;

  /// A place picked with a tap: the next tap swaps.
  int? _picked;

  /// The piece moved last: it glides over the others.
  int? _last;

  /// The whole picture is being looked at.
  bool _peeking = false;
  Timer? _peek;

  @override
  void dispose() {
    _peek?.cancel();
    super.dispose();
  }

  int? _placeAt(Offset point, Size size) {
    if (!(Offset.zero & size).contains(point)) return null;
    final column = point.dx * _puzzle.columns ~/ size.width;
    final row = point.dy * _puzzle.rows ~/ size.height;
    return row * _puzzle.columns + column;
  }

  void _show(SwapPuzzle next) {
    final before = _puzzle;
    if (identical(next, before)) return;
    if (next.homeCount > before.homeCount) {
      ref.read(gameFeedbackProvider).found();
    } else {
      unawaited(HapticFeedback.selectionClick());
    }
    _puzzle = next;
    if (next.isDone) {
      // Time to see the picture whole.
      Timer(const Duration(milliseconds: 1500), () {
        if (mounted) widget.parts.onDone(stars: next.stars, misses: 0);
      });
    }
  }

  void _drop(Size size) {
    final from = _held;
    if (from == null) return;
    final tile = Size(size.width / _puzzle.columns, size.height / _puzzle.rows);
    final middle = Offset(
      (from % _puzzle.columns + 0.5) * tile.width,
      (from ~/ _puzzle.columns + 0.5) * tile.height,
    );
    final to = _placeAt(middle + _moved, size);
    setState(() {
      _last = _puzzle.pieces[from];
      _held = null;
      _moved = Offset.zero;
      if (to != null) _show(_puzzle.swap(from, to));
    });
  }

  void _tap(Offset point, Size size) {
    final place = _placeAt(point, size);
    if (place == null || _puzzle.isHome(place)) return;
    setState(() {
      final from = _picked;
      if (from == null) {
        _picked = place;
        return;
      }
      _picked = null;
      _last = _puzzle.pieces[from];
      _show(_puzzle.swap(from, place));
    });
  }

  void _hint() {
    if (_puzzle.isDone) return;
    ref.read(gameFeedbackProvider).hint();
    setState(() {
      _hints--;
      _picked = null;
      _show(_puzzle.hint());
    });
  }

  void _look() {
    _peek?.cancel();
    setState(() => _peeking = true);
    _peek = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _peeking = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.parts.scene;
    return Column(
      children: [
        PlayBar(
          progress: '${_puzzle.homeCount} / ${_puzzle.pieces.length}',
          hints: _hints,
          onHint: _hint,
          extra: ArtButton(
            label: 'Resme Bak',
            color: ArtButtonColor.blue,
            height: 40,
            minWidth: 110,
            onPressed: _look,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
            child: Center(
              child: AspectRatio(
                aspectRatio: scene.width / scene.height,
                child: LayoutBuilder(
                  builder: (_, box) => _board(scene, box.biggest),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _board(ui.Image scene, Size size) {
    final tile = Size(size.width / _puzzle.columns, size.height / _puzzle.rows);
    final held = _held == null ? const <int>{} : _puzzle.groupOf(_held!);
    final picked = _picked == null ? const <int>{} : _puzzle.groupOf(_picked!);
    // The piece that moved last, and the one held, over the others.
    final places = List.generate(_puzzle.pieces.length, (i) => i)
      ..sort((a, b) => _rank(a, held).compareTo(_rank(b, held)));
    return Semantics(
      label: 'Yapboz',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) => _tap(details.localPosition, size),
        onPanStart: (details) {
          final place = _placeAt(details.localPosition, size);
          if (place == null || _puzzle.isHome(place) || _peeking) return;
          setState(() {
            _picked = null;
            _held = place;
            _moved = Offset.zero;
          });
        },
        onPanUpdate: (details) {
          if (_held != null) setState(() => _moved += details.delta);
        },
        onPanEnd: (_) => _drop(size),
        onPanCancel: () => setState(() => _held = null),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final place in places)
              AnimatedPositioned(
                key: ValueKey(_puzzle.pieces[place]),
                duration: held.contains(place)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                left:
                    place % _puzzle.columns * tile.width +
                    (held.contains(place) ? _moved.dx : 0),
                top:
                    place ~/ _puzzle.columns * tile.height +
                    (held.contains(place) ? _moved.dy : 0),
                width: tile.width,
                height: tile.height,
                child: AnimatedScale(
                  scale: held.length == 1 && place == _held ? 1.08 : 1,
                  duration: const Duration(milliseconds: 120),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _PiecePainter(
                        scene: scene,
                        puzzle: _puzzle,
                        piece: _puzzle.pieces[place],
                        home: _puzzle.isHome(place),
                        lit: held.contains(place) || picked.contains(place),
                        place: place,
                      ),
                    ),
                  ),
                ),
              ),
            if (_peeking)
              Positioned.fill(
                child: RawImage(
                  image: scene,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                ),
              ),
          ],
        ),
      ),
    );
  }

  int _rank(int place, Set<int> held) => held.contains(place)
      ? 2
      : _puzzle.pieces[place] == _last
      ? 1
      : 0;
}

class _PiecePainter extends CustomPainter {
  _PiecePainter({
    required this.scene,
    required this.puzzle,
    required this.piece,
    required this.home,
    required this.lit,
    required this.place,
  });

  final ui.Image scene;
  final SwapPuzzle puzzle;
  final int piece;

  /// In its place: its edges are gone, so the picture grows together.
  final bool home;
  final bool lit;
  final int place;

  @override
  void paint(Canvas canvas, Size size) {
    final width = scene.width / puzzle.columns;
    final height = scene.height / puzzle.rows;
    final area = Offset.zero & size;
    canvas.drawImageRect(
      scene,
      Rect.fromLTWH(
        piece % puzzle.columns * width,
        piece ~/ puzzle.columns * height,
        width,
        height,
      ),
      // A hair wider at home, so no seam shows between neighbours.
      home ? area.inflate(0.4) : area,
      Paint()..filterQuality = FilterQuality.medium,
    );
    if (home) return;
    // An edge on every side but those a joined piece is on.
    final edge = Paint()
      ..strokeWidth = lit ? 4 : 1.5
      ..strokeCap = StrokeCap.square
      ..color = lit ? const Color(0xFFFFD54F) : const Color(0xE6FFF1D0);
    final r = area.deflate(lit ? 2 : 0.75);
    final column = place % puzzle.columns;
    bool open(int other) => puzzle.joined(place, other);
    if (column == 0 || !open(place - 1)) {
      canvas.drawLine(r.topLeft, r.bottomLeft, edge);
    }
    if (column == puzzle.columns - 1 || !open(place + 1)) {
      canvas.drawLine(r.topRight, r.bottomRight, edge);
    }
    if (place < puzzle.columns || !open(place - puzzle.columns)) {
      canvas.drawLine(r.topLeft, r.topRight, edge);
    }
    if (place >= puzzle.pieces.length - puzzle.columns ||
        !open(place + puzzle.columns)) {
      canvas.drawLine(r.bottomLeft, r.bottomRight, edge);
    }
  }

  @override
  bool shouldRepaint(_PiecePainter old) =>
      old.home != home || old.lit != lit || old.puzzle != puzzle;
}
