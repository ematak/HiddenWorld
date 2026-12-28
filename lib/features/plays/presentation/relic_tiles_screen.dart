import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../../audio/domain/sound.dart';
import '../domain/relic_tiles.dart';
import 'play_shell.dart';
import 'relics.dart';

/// "Tarihi Mahjong": thick ivory tiles with old things on them, in layers.
/// They go to a tray of four places, where two of a kind leave.
class RelicTilesScreen extends StatelessWidget {
  const RelicTilesScreen({
    super.key,
    required this.levelId,
    this.random,
    this.special,
    this.mix,
    this.mini = false,
  });

  final PlaySpecial? special;

  /// Tiles mixed from all levels, each number another mix; null for the
  /// tiles of the level itself.
  final int? mix;

  /// A small board, for a quick game.
  final bool mini;

  final String levelId;

  /// For tests: the same tiles every time.
  final math.Random? random;

  @override
  Widget build(BuildContext context) => PlayShell(
    levelId: levelId,
    special: special,
    music: Music.mahjong,
    rule:
        'Tarihi Mahjong: Dokunduğun taş kutucuklara gider, aynı iki taş '
        'buluşunca kaybolur. Taşın üstü boş, sağı ya da solu açık olmalı; '
        'yandaki taş yarım değse de kapatır. Taşı kaydırıp altına '
        'bakabilirsin. Dört kutucuk dolarsa oyun biter. Toplam 4 yardımın '
        'var: ipucu, geri al ve karıştır aynı haktan harcar.',
    lost: (
      title: 'Kutucuklar Doldu',
      offer:
          'Pes etme! Kısa bir reklam izle: kutucuklar boşalsın, taşlar '
          'karışsın ve kaldığın yerden devam et.',
      lost: 'Dört kutucuk da doldu. Bölüme baştan başlayabilirsin.',
      icon: GameArt.replay,
    ),
    builder: (_, parts) => Consumer(
      builder: (_, ref, _) {
        final source = switch (mix) {
          final mix? => mixedRelicArtProvider(mix),
          null => relicArtProvider(levelId),
        };
        return AsyncValueView<RelicArt>(
          value: ref.watch(source),
          onRetry: () => ref.invalidate(source),
          data: (art) => _Table(
            parts: parts,
            art: art,
            random: random ?? math.Random(),
            mini: mini,
          ),
        );
      },
    ),
  );
}

class _Table extends ConsumerStatefulWidget {
  const _Table({
    required this.parts,
    required this.art,
    required this.random,
    required this.mini,
  });

  final bool mini;

  final PlayParts parts;
  final RelicArt art;
  final math.Random random;

  @override
  ConsumerState<_Table> createState() => _TableState();
}

class _TableState extends ConsumerState<_Table> with TickerProviderStateMixin {
  static const Duration _flight = Duration(milliseconds: 380);
  static const Duration _meetTime = Duration(milliseconds: 130);
  static const Duration _fade = Duration(milliseconds: 340);

  late RelicTiles _game = (widget.mini ? RelicTiles.mini : RelicTiles.hard)(
    widget.art.names.keys.toList(),
    widget.art.board,
    widget.random,
  );

  /// The tray as it is drawn: two of a kind are seen there together before
  /// they leave.
  List<int> _tray = const [];

  /// Two of a kind that move together in the tray, and where their middle
  /// is, in places of it.
  ({List<int> tiles, double slot})? _meeting;

  /// Tiles that shrink away.
  final Set<int> _fading = {};
  Timer? _settling;
  final Set<Timer> _timers = {};

  /// Where pairs left the tray.
  final List<({int id, double slot})> _bursts = [];
  int _burstId = 0;

  /// All kinds of tiles as pictures, for the size they are drawn at.
  _TileSheet? _sheet;

  _TileSheet _sheetFor(_Sizes sizes) {
    final pixels = MediaQuery.devicePixelRatioOf(context);
    final sheet = _sheet;
    if (sheet != null && sheet.fits(sizes, pixels)) return sheet;
    sheet?.dispose();
    return _sheet = _TileSheet(widget.art, sizes, pixels);
  }

  /// The tiles in the way of the one that was tapped; their rims shine.
  List<int> _shining = const [];
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// The free tile under the finger, or on its way back from there.
  int? _lifted;

  /// The finger on the board, where it came down, and if it moved since:
  /// then the player only looks what is below.
  int? _finger;
  Offset _down = Offset.zero;
  bool _slid = false;

  /// How far the tile was slid; [_back] brings it home.
  final ValueNotifier<Offset> _slide = ValueNotifier(Offset.zero);
  late final AnimationController _back =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 220),
      )..addStatusListener((status) {
        if (status.isCompleted) setState(_putBack);
      });

  void _putBack() {
    _back.stop();
    _back.value = 0;
    _lifted = null;
    _finger = null;
    _slide.value = Offset.zero;
  }

  void _press(PointerDownEvent event, _Sizes sizes) {
    if (_finger != null || _game.isOver) return;
    setState(() {
      _putBack();
      _finger = event.pointer;
      _down = event.localPosition;
      _slid = false;
      final tile = sizes.tileAt(_game, _down);
      if (tile != null && _game.isFree(tile)) _lifted = tile;
    });
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _finger) return;
    final way = event.localPosition - _down;
    if (!_slid && way.distance < _reach) return;
    _slid = true;
    if (_lifted != null) _slide.value = way;
  }

  /// A finger that trembles less than this still taps.
  static const double _reach = 12;

  void _release(PointerEvent event, _Sizes sizes) {
    if (event.pointer != _finger) return;
    _finger = null;
    if (_slid || event is PointerCancelEvent) {
      if (_lifted != null) _back.forward(from: 0);
      return;
    }
    setState(_putBack);
    _tap(_down, sizes);
  }

  @override
  void dispose() {
    _back.dispose();
    _slide.dispose();
    _sheet?.dispose();
    _settling?.cancel();
    for (final timer in _timers) {
      timer.cancel();
    }
    _shine.dispose();
    super.dispose();
  }

  void _after(Duration wait, VoidCallback then) {
    late final Timer timer;
    timer = Timer(wait, () {
      _timers.remove(timer);
      then();
    });
    _timers.add(timer);
  }

  void _tap(Offset point, _Sizes sizes) {
    if (_game.isOver) return;
    final tile = sizes.tileAt(_game, point);
    if (tile == null) return;
    if (!_game.isFree(tile)) {
      setState(() => _shining = _game.blockers(tile));
      _shine.forward(from: 0);
      return;
    }
    ref.read(gameFeedbackProvider).tileTaken();
    final partner = _game.partnerOf(tile);
    _show(_game.take(tile), [
      for (final held in _game.tray) ...[held, if (held == partner) tile],
      if (partner == null) tile,
    ]);
  }

  Future<void> _hint() async {
    if (_game.isOver) return;
    if (_game.helpsLeft == 0) {
      if (!await widget.parts.getHint() || !mounted) return;
      _game = _game.oneMoreHelp();
    }
    final pair = _game.hint;
    if (pair == null) return;
    ref.read(gameFeedbackProvider).hint();
    final (a, b) = pair;
    _show(_game.useHint(), [
      for (final held in _game.tray)
        if (held != a && held != b) held,
      a,
      b,
    ]);
  }

  /// Goes on to [next]; [tray] is what is seen in the tray until then.
  void _show(RelicTiles next, List<int> tray) {
    if (_settling?.isActive ?? false) {
      _settling!.cancel();
      _settle();
    }
    setState(() {
      _putBack();
      _game = next;
      _tray = tray;
      _shining = const [];
    });
    _settling = Timer(_flight, _meet);
    if (next.isDone) {
      _after(const Duration(milliseconds: 1500), () {
        widget.parts.onDone(stars: next.stars, misses: 0);
      });
    } else if (next.isLost) {
      _after(const Duration(milliseconds: 1100), () {
        widget.parts.onLost(() => _change(_game.revive(widget.random)));
      });
    }
  }

  /// The pair in the tray, if there is one, comes together.
  void _meet() {
    final pair = [
      for (final (slot, tile) in _tray.indexed)
        if (_game.gone.contains(tile)) (slot, tile),
    ];
    if (pair.isEmpty) return _settle();
    setState(() {
      _meeting = (
        tiles: [for (final (_, tile) in pair) tile],
        slot: pair.fold(0, (sum, p) => sum + p.$1) / pair.length,
      );
    });
    _settling = Timer(_meetTime, _settle);
  }

  void _settle() {
    final leaving = [
      for (final (slot, tile) in _tray.indexed)
        if (_game.gone.contains(tile)) (slot, tile),
    ];
    if (leaving.isNotEmpty) ref.read(gameFeedbackProvider).matched();
    setState(() {
      if (leaving.isNotEmpty) {
        _bursts.add((
          id: _burstId++,
          slot: leaving.fold(0, (sum, p) => sum + p.$1) / leaving.length,
        ));
        _fading.addAll([for (final (_, tile) in leaving) tile]);
      }
      _meeting = null;
      _tray = _game.tray;
    });
    if (leaving.isEmpty) return;
    _after(
      _fade,
      () => setState(
        () => _fading.removeAll([for (final (_, tile) in leaving) tile]),
      ),
    );
  }

  /// Where [tile] is in the tray, or null once it leaves.
  Rect? _placeOf(int tile, _Sizes sizes) {
    final meeting = _meeting;
    if (meeting != null && meeting.tiles.contains(tile)) {
      final middle = Rect.lerp(
        sizes.slot(0),
        sizes.slot(RelicTiles.slots - 1),
        meeting.slot / (RelicTiles.slots - 1),
      )!;
      // Side by side, touching.
      final side = tile == meeting.tiles.first ? -0.5 : 0.5;
      return middle.shift(Offset(side * middle.width, 0));
    }
    final slot = _tray.indexOf(tile);
    return slot < 0 ? null : sizes.slot(slot);
  }

  /// The board as it was, or mixed.
  void _change(RelicTiles next) {
    ref.read(gameFeedbackProvider).hint();
    _settling?.cancel();
    setState(() {
      _putBack();
      _game = next;
      _tray = next.tray;
      _shining = const [];
      _meeting = null;
      _fading.clear();
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PlayBar(
        progress: 'Kalan: ${_game.left}',
        hints: _game.helpsLeft,
        onHint: _hint,
        running: widget.parts.running,
        lately: _game,
        offerAfter: 25,
      ),
      Expanded(child: LayoutBuilder(builder: (_, box) => _board(box.biggest))),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            Flexible(
              child: ArtButton(
                label: 'Geri Al (${_game.helpsLeft})',
                height: 46,
                minWidth: 130,
                color: ArtButtonColor.blue,
                onPressed: _game.canUndo ? () => _change(_game.undo()) : null,
              ),
            ),
            Flexible(
              child: ArtButton(
                label: 'Karıştır (${_game.helpsLeft})',
                height: 46,
                minWidth: 130,
                onPressed: _game.canShuffle
                    ? () => _change(_game.shuffle(widget.random))
                    : null,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _board(Size size) {
    final sizes = _Sizes.fit(Size(size.width - 8, size.height - 14));
    final sheet = _sheetFor(sizes);
    final table = Rect.fromLTWH(
      (size.width - sizes.table.width) / 2,
      size.height - sizes.table.height,
      sizes.table.width,
      sizes.table.height,
    );
    final tray = Rect.fromCenter(
      center: Offset(size.width / 2, (table.top - 2) / 2),
      width: sizes.tray.width,
      height: sizes.tray.height,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 4,
          right: 4,
          top: 0,
          height: table.top + 14,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: RawImage(
              image: widget.parts.scene,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.35),
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        Positioned.fromRect(
          rect: table,
          child: Semantics(
            label: 'Taşlar',
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) => _press(event, sizes),
              onPointerMove: _move,
              onPointerUp: (event) => _release(event, sizes),
              onPointerCancel: (event) => _release(event, sizes),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _BoardPainter(
                        _game,
                        widget.art.chest,
                        sheet,
                        sizes,
                        lifted: _lifted,
                      ),
                    ),
                  ),
                  CustomPaint(
                    painter: _ShinePainter(_game, sizes, _shining, _shine),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: tray,
          child: Semantics(
            label: 'Kutucuklar: ${_game.tray.length} / ${RelicTiles.slots}',
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _TrayPainter(
                  widget.art.shelf,
                  // A warning when one more could be the last.
                  full: _game.tray.length >= RelicTiles.slots - 1,
                ),
              ),
            ),
          ),
        ),
        if (_lifted case final tile?)
          Positioned.fromRect(
            rect: sizes.face(_game.places[tile]).shift(table.topLeft),
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([_slide, _back]),
                builder: (_, child) {
                  final left = 1 - Curves.easeOutCubic.transform(_back.value);
                  return Transform.translate(
                    offset: _slide.value * left,
                    child: Transform.scale(
                      scale: 1 + 0.07 * left,
                      child: child,
                    ),
                  );
                },
                child: CustomPaint(
                  painter: _TilePainter(sheet, _game.kinds[tile]),
                ),
              ),
            ),
          ),
        for (final tile in {..._tray, ..._fading})
          _Taken(
            key: ValueKey('tile $tile'),
            sheet: sheet,
            kind: _game.kinds[tile],
            name: widget.art.names[_game.kinds[tile]]!,
            from: sizes.face(_game.places[tile]).shift(table.topLeft),
            to: _placeOf(tile, sizes)?.shift(tray.topLeft),
            // To the other one with a knock.
            flight: _meeting?.tiles.contains(tile) ?? false
                ? _meetTime
                : _flight,
            turn: tile.isEven ? 0.06 : -0.06,
            fade: _fade,
          ),
        for (final burst in _bursts)
          Positioned.fromRect(
            key: ValueKey('burst ${burst.id}'),
            rect: Rect.fromCenter(
              center:
                  Offset.lerp(
                    sizes.slot(0).center,
                    sizes.slot(RelicTiles.slots - 1).center,
                    burst.slot / (RelicTiles.slots - 1),
                  )! +
                  tray.topLeft,
              width: sizes.width * 4.6,
              height: sizes.width * 3.2,
            ),
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 640),
                onEnd: () => setState(() => _bursts.remove(burst)),
                builder: (_, t, _) => CustomPaint(painter: _Sparks(t)),
              ),
            ),
          ),
      ],
    );
  }
}

/// A tile on its way from the board to its place in the tray [to]; it moves
/// up with the others there, and shrinks away once [to] is null.
class _Taken extends StatefulWidget {
  const _Taken({
    super.key,
    required this.sheet,
    required this.kind,
    required this.name,
    required this.from,
    required this.to,
    required this.flight,
    required this.turn,
    required this.fade,
  });

  final _TileSheet sheet;
  final String kind;
  final String name;
  final Rect from;
  final Rect? to;
  final Duration flight;

  /// How far it turns while it leaves, in turns.
  final double turn;
  final Duration fade;

  @override
  State<_Taken> createState() => _TakenState();
}

class _TakenState extends State<_Taken> {
  /// The last place it had.
  late Rect _to = widget.to ?? widget.from;

  @override
  void didUpdateWidget(_Taken old) {
    super.didUpdateWidget(old);
    _to = widget.to ?? _to;
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: TweenAnimationBuilder<Rect?>(
        tween: RectTween(begin: widget.from, end: _to),
        duration: widget.flight,
        curve: Curves.easeInOutCubic,
        builder: (_, area, child) => Stack(
          clipBehavior: Clip.none,
          children: [Positioned.fromRect(rect: area!, child: child!)],
        ),
        child: AnimatedScale(
          scale: widget.to == null ? 0 : 1,
          duration: widget.fade,
          // Swells before it goes.
          curve: const Cubic(0.5, -0.9, 0.8, 0.2),
          child: AnimatedRotation(
            turns: widget.to == null ? widget.turn : 0,
            duration: widget.fade,
            child: Semantics(
              label: widget.name,
              child: CustomPaint(
                painter: _TilePainter(widget.sheet, widget.kind),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// One tile, its face as large as the canvas.
class _TilePainter extends CustomPainter {
  const _TilePainter(this.sheet, this.kind);

  final _TileSheet sheet;
  final String kind;

  @override
  void paint(Canvas canvas, Size size) => sheet.draw(canvas, size, kind);

  @override
  bool shouldRepaint(_TilePainter old) =>
      old.sheet != sheet || old.kind != kind;
}

/// Four niches in their frame, cut out of the picture of a longer shelf.
class _TrayPainter extends CustomPainter {
  const _TrayPainter(this.shelf, {required this.full});

  final ui.Image shelf;
  final bool full;

  @override
  void paint(Canvas canvas, Size size) {
    final all = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(5),
    );
    canvas.drawRRect(
      full ? all.inflate(2) : all.shift(const Offset(0, 4)),
      Paint()
        ..color = full ? const Color(0xFFFF5A36) : const Color(0xB3000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, full ? 9 : 7),
    );
    final w = shelf.width.toDouble();
    final h = shelf.height.toDouble();
    const left = _Sizes.shelfEnd + RelicTiles.slots * _Sizes.shelfStep;
    final scale = size.width / (left + _Sizes.shelfEnd);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    canvas
      ..drawImageRect(
        shelf,
        Rect.fromLTRB(0, 0, w * left, h),
        Rect.fromLTRB(0, 0, scale * left, size.height),
        paint,
      )
      ..drawImageRect(
        shelf,
        Rect.fromLTRB(w * (1 - _Sizes.shelfEnd), 0, w, h),
        Rect.fromLTRB(scale * left - 0.5, 0, size.width, size.height),
        paint,
      );
  }

  @override
  bool shouldRepaint(_TrayPainter old) =>
      old.full != full || old.shelf != shelf;
}

/// Where everything is on a table of a given size.
class _Sizes {
  const _Sizes(this.table, this.width);

  factory _Sizes.fit(Size room) {
    // Across: the tiles, their thickness and the walls of the table.
    const across = RelicTiles.columns + _thick * 2 + _wall * 2;
    const down = RelicTiles.rows * _long + _thick * 2 + _wall * 2;
    final width = math.min(
      room.width / across,
      room.height / (down + _slot * _shelfHeight / shelfStep),
    );
    return _Sizes(Size(width * across, width * down), width);
  }

  // In widths of a tile.
  static const double _long = 1.26;
  static const double _thick = 0.15;
  static const double _wall = 0.2;

  /// The picture of the shelf: its frame at an end and one niche with its
  /// wall, in widths of it, and its height.
  static const double shelfEnd = 0.0393;
  static const double shelfStep = 0.1317;
  static const double _shelfHeight = 0.208;

  /// A niche of the tray, in widths of a tile, and a tile in it.
  static const double _slot = 1.14;
  static const double _inTray = 0.76;

  final Size table;
  final double width;

  Size get tray => Size(
    width * _slot * (RelicTiles.slots + 2 * shelfEnd / shelfStep),
    width * _slot * _shelfHeight / shelfStep,
  );

  /// The face of the tile in niche [slot], on the tray.
  Rect slot(int slot) => Rect.fromCenter(
    center: Offset(
      width * (_slot * (slot + 0.5 + shelfEnd / shelfStep) - _thick * 0.3),
      tray.height / 2 - width * _thick * 0.3,
    ),
    width: width * _inTray,
    height: height * _inTray,
  );

  double get height => width * _long;
  double get thick => width * _thick;

  /// The face of a tile at [place].
  Rect face(TilePlace place) => Rect.fromLTWH(
    width * (_wall + _thick) + (place.x / 2) * width - place.layer * thick,
    width * (_wall + _thick) + (place.y / 2) * height - place.layer * thick,
    width,
    height,
  );

  /// The tile seen at [point].
  int? tileAt(RelicTiles game, Offset point) {
    int? hit;
    final gone = game.away;
    for (final (i, place) in game.places.indexed) {
      if (gone.contains(i) || !face(place).contains(point)) continue;
      if (hit == null || place.layer > game.places[hit].layer) hit = i;
    }
    return hit;
  }

  RRect round(Rect face) =>
      RRect.fromRectAndRadius(face, Radius.circular(width * 0.13));
}

/// Every kind of tile drawn once, bright and dim, in one picture. The board
/// is far too many shadows and edges to draw in every frame: from here it is
/// one call.
class _TileSheet {
  _TileSheet(RelicArt art, _Sizes sizes, this.pixels)
    : width = sizes.width,
      _cell = Size(
        ((sizes.width * (1 + _before + _after)) * pixels).ceilToDouble(),
        ((sizes.height + sizes.width * (_before + _after)) * pixels)
            .ceilToDouble(),
      ) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixels);
    for (final (i, kind) in art.pictures.keys.indexed) {
      _index[kind] = i;
      for (final dim in const [false, true]) {
        final at = _source(kind, dim: dim).topLeft / pixels;
        _drawTile(
          canvas,
          sizes,
          (at + Offset(width * _before, width * _before)) &
              Size(sizes.width, sizes.height),
          art.pictures[kind]!,
          dim: dim,
        );
      }
    }
    final rows = (art.pictures.length * 2 / _across).ceil();
    final picture = recorder.endRecording();
    image = picture.toImageSync(
      (_cell.width * _across).toInt(),
      (_cell.height * rows).toInt(),
    );
    picture.dispose();
  }

  /// Room around the face of a tile, in widths of it: its thickness and
  /// shadow lie right and below.
  static const double _before = 0.04;
  static const double _after = 0.5;
  static const int _across = 8;

  final double width;

  /// Pixels of the screen for one unit.
  final double pixels;
  final Size _cell;
  final Map<String, int> _index = {};
  late final ui.Image image;

  bool fits(_Sizes sizes, double pixels) =>
      sizes.width == width && pixels == this.pixels;

  Rect _source(String kind, {required bool dim}) {
    final i = _index[kind]! * 2 + (dim ? 1 : 0);
    return Offset((i % _across) * _cell.width, (i ~/ _across) * _cell.height) &
        _cell;
  }

  /// A bright tile whose face fills [size].
  void draw(Canvas canvas, Size size, String kind) {
    final scale = size.width / width;
    canvas.drawImageRect(
      image,
      _source(kind, dim: false),
      Offset(-_before * size.width, -_before * size.width) &
          (_cell * (scale / pixels)),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// Tiles with their faces at the given places, the first undermost.
  void drawAll(
    Canvas canvas,
    List<({Offset face, String kind, bool dim})> tiles,
  ) {
    final to = Float32List(tiles.length * 4);
    final from = Float32List(tiles.length * 4);
    // On whole pixels, so that they stay sharp.
    double snap(double at) => (at * pixels).roundToDouble() / pixels;
    for (final (i, tile) in tiles.indexed) {
      final source = _source(tile.kind, dim: tile.dim);
      to
        ..[i * 4] = 1 / pixels
        ..[i * 4 + 2] = snap(tile.face.dx - _before * width)
        ..[i * 4 + 3] = snap(tile.face.dy - _before * width);
      from
        ..[i * 4] = source.left
        ..[i * 4 + 1] = source.top
        ..[i * 4 + 2] = source.right
        ..[i * 4 + 3] = source.bottom;
    }
    canvas.drawRawAtlas(
      image,
      to,
      from,
      null,
      null,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void dispose() => image.dispose();
}

/// Draws a tile with its [face] there: ivory on dark wood, lit from the
/// upper left. One that cannot be taken is [dim].
void _drawTile(
  Canvas canvas,
  _Sizes sizes,
  Rect face,
  ui.Image picture, {
  bool dim = false,
}) {
  final w = sizes.width;
  final thick = sizes.thick;
  final body = sizes.round(face.deflate(w * 0.012));
  canvas.drawRRect(
    body.shift(Offset(thick * 1.8, thick * 2)),
    Paint()
      ..color = const Color(0x8A000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.06),
  );
  // Its thickness: wood below, ivory above.
  final steps = math.max(3, thick.ceil());
  for (var i = steps; i > 0; i--) {
    final at = i / steps;
    canvas.drawRRect(
      body.shift(Offset(thick * at, thick * at)),
      Paint()
        ..color = at > 0.55
            ? Color.lerp(
                const Color(0xFF7A4526),
                const Color(0xFF3F1F10),
                (at - 0.55) / 0.45,
              )!
            : Color.lerp(
                const Color(0xFFE2CFA4),
                const Color(0xFFAF9364),
                at / 0.55,
              )!,
    );
  }
  canvas
    ..drawRRect(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          face.topLeft,
          face.bottomRight,
          const [Color(0xFFFFFBEE), Color(0xFFF7EBCD), Color(0xFFE6D3A8)],
          const [0, 0.55, 1],
        ),
    )
    // A bevel: bright above, and a fine carved line inside.
    ..drawRRect(
      body.deflate(w * 0.015),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.03
        ..shader = ui.Gradient.linear(face.topLeft, face.bottomRight, const [
          Color(0xFFFFFFFF),
          Color(0x66B08D55),
        ]),
    )
    ..drawRRect(
      body.deflate(w * 0.065),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018
        ..color = const Color(0x55A67C3D),
    );
  final room = face.deflate(w * 0.115);
  final scale = math.min(
    room.width / picture.width,
    room.height / picture.height,
  );
  canvas.drawImageRect(
    picture,
    Rect.fromLTWH(0, 0, picture.width.toDouble(), picture.height.toDouble()),
    Rect.fromCenter(
      center: face.center,
      width: picture.width * scale,
      height: picture.height * scale,
    ),
    Paint()..filterQuality = FilterQuality.medium,
  );
  if (dim) canvas.drawRRect(body, Paint()..color = const Color(0x592B1A10));
}

/// The table and all tiles on it.
class _BoardPainter extends CustomPainter {
  const _BoardPainter(
    this.game,
    this.chest,
    this.sheet,
    this.sizes, {
    this.lifted,
  });

  final RelicTiles game;
  final ui.Image chest;
  final _TileSheet sheet;
  final _Sizes sizes;

  /// The tile that is drawn elsewhere, so that what is below it is seen.
  final int? lifted;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    final edge = RRect.fromRectAndRadius(all, const Radius.circular(12));
    canvas
      ..save()
      ..clipRRect(edge)
      // The inside of the chest: its walls and the velvet.
      ..drawImageRect(
        chest,
        Rect.fromLTRB(
          chest.width * 0.095,
          chest.height * 0.07,
          chest.width * 0.905,
          chest.height * 0.93,
        ),
        all,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore()
      ..drawRRect(
        edge.deflate(1.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFB98A3E),
      );
    sheet.drawAll(canvas, [
      for (final i in game.fromBelow)
        if (i != lifted)
          (
            face: sizes.face(game.places[i]).topLeft,
            kind: game.kinds[i],
            dim: !game.isFree(i),
          ),
    ]);
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.game != game ||
      old.lifted != lifted ||
      old.sheet != sheet ||
      old.sizes.table != sizes.table;
}

/// The rims of the tiles in the way.
class _ShinePainter extends CustomPainter {
  _ShinePainter(this.game, this.sizes, this.tiles, this.shine)
    : super(repaint: shine);

  final RelicTiles game;
  final _Sizes sizes;
  final List<int> tiles;
  final Animation<double> shine;

  @override
  void paint(Canvas canvas, Size size) {
    if (!shine.isAnimating) return;
    final alpha = 1 - shine.value;
    const color = Color(0xFFFF7A3C);
    for (final tile in tiles) {
      final rim = sizes.round(sizes.face(game.places[tile]));
      // Wide and faint to fine and bright: a glow without a costly blur.
      for (final (wide, strong) in const [
        (0.24, 0.18),
        (0.16, 0.3),
        (0.06, 1.0),
      ]) {
        canvas.drawRRect(
          rim,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = sizes.width * wide
            ..color = color.withValues(alpha: alpha * strong),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ShinePainter old) => true;
}

/// Gold sparks and a flash.
class _Sparks extends CustomPainter {
  const _Sparks(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final fade = 1 - t;
    canvas.drawOval(
      Rect.fromCenter(
        center: middle,
        width: size.width * (0.5 + 0.4 * t),
        height: size.height * (0.4 + 0.3 * t),
      ),
      Paint()
        ..shader = ui.Gradient.radial(middle, size.width * 0.4, [
          const Color(0xFFFFE9A0).withValues(alpha: 0.75 * fade),
          const Color(0x00FFC94D),
        ]),
    );
    final random = math.Random(3);
    final out = Curves.easeOutCubic.transform(t);
    // A ring that runs outwards.
    canvas.drawOval(
      Rect.fromCenter(
        center: middle,
        width: size.width * (0.25 + 0.75 * out),
        height: size.height * (0.25 + 0.75 * out),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * fade
        ..color = const Color(0xFFFFE08A).withValues(alpha: 0.9 * fade),
    );
    for (var i = 0; i < 30; i++) {
      final angle = random.nextDouble() * 2 * math.pi;
      final far = 0.25 + random.nextDouble() * 0.75;
      final at =
          middle +
          Offset(
            math.cos(angle) * size.width * 0.48 * far * out,
            math.sin(angle) * size.height * 0.48 * far * out +
                size.height * 0.18 * t * t,
          );
      final r = (2 + random.nextDouble() * 3.5) * (0.4 + 0.6 * fade);
      canvas.drawPath(
        Path()
          ..moveTo(at.dx, at.dy - r * 1.6)
          ..lineTo(at.dx + r * 0.5, at.dy - r * 0.5)
          ..lineTo(at.dx + r * 1.6, at.dy)
          ..lineTo(at.dx + r * 0.5, at.dy + r * 0.5)
          ..lineTo(at.dx, at.dy + r * 1.6)
          ..lineTo(at.dx - r * 0.5, at.dy + r * 0.5)
          ..lineTo(at.dx - r * 1.6, at.dy)
          ..lineTo(at.dx - r * 0.5, at.dy - r * 0.5)
          ..close(),
        Paint()
          ..color = Color.lerp(
            const Color(0xFFFFF6D0),
            const Color(0xFFFFB92E),
            random.nextDouble(),
          )!.withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(_Sparks old) => old.t != t;
}
