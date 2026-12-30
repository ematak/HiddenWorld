import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../../../core/widgets/star_rating.dart';
import '../../level/domain/level.dart';
import '../domain/journey.dart' show openAllLevels;

/// A level on the [PlaceCard]: its number in the game, what is done in it,
/// and its best stars; no stars while it has not been finished. A tile level
/// has the pictures of its [tiles]: it shows them and not its place, which
/// would look like the place's other levels.
typedef PlaceLevel = ({
  Level level,
  int? number,
  String? kind,
  int? stars,
  List<String>? tiles,
});

/// Shows [card] over a still picture of the screen as it is; completes with
/// the id of the level to play, if any.
///
/// The map behind never rests, and drawing it takes most of what a weak phone
/// can do: under this route nothing of it is drawn, so the card moves freely.
Future<String?> showPlaceCard(BuildContext context, PlaceCard card) async {
  // Nothing half drawn on the picture.
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return null;
  final screen = MediaQuery.sizeOf(context);
  RenderRepaintBoundary? whole;
  context.visitAncestorElements((element) {
    if (element.renderObject case final RenderRepaintBoundary boundary
        when boundary.size == screen) {
      whole = boundary;
    }
    return true;
  });
  final still = whole?.toImageSync(
    pixelRatio: MediaQuery.devicePixelRatioOf(context),
  );
  return Navigator.of(context, rootNavigator: true).push<String>(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 160),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (_, _, _) => _OverStill(still: still, child: card),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// [child] over the picture [still], which goes with it.
class _OverStill extends StatefulWidget {
  const _OverStill({required this.still, required this.child});

  final ui.Image? still;
  final Widget child;

  @override
  State<_OverStill> createState() => _OverStillState();
}

class _OverStillState extends State<_OverStill> {
  @override
  void dispose() {
    widget.still?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RawImage(image: widget.still, fit: BoxFit.fill),
      widget.child,
    ],
  );
}

/// A place of the map with all its levels, one short row each. The row of a
/// finished level opens to read again what it told, and its button plays it
/// again. The next level can be started; those after it are locked. What an
/// unfinished level tells stays a surprise.
///
/// However many levels a place has, the letters keep their size: the rows
/// scroll between the title and the buttons, which always stay in sight.
/// Pops with the id of the level to play, if any.
class PlaceCard extends StatefulWidget {
  const PlaceCard({
    super.key,
    required this.title,
    required this.era,
    required this.levels,
    this.nextLevel,
  });

  final String title;
  final String era;
  final List<PlaceLevel> levels;

  /// The level the game opens next, when it is at this place.
  final String? nextLevel;

  @override
  State<PlaceCard> createState() => _PlaceCardState();
}

class _PlaceCardState extends State<PlaceCard>
    with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();

  /// The level whose story is open; one at a time.
  late String? _open = switch ([
    for (final entry in widget.levels)
      if (entry.stars != null) entry.level.id,
  ]) {
    [final only] => only,
    _ => null,
  };

  /// Runs while a row opens or closes; the list follows the row meanwhile.
  late final AnimationController _moving = AnimationController(
    vsync: this,
    duration: _LevelRow.opening + const Duration(milliseconds: 60),
  )..addListener(_follow);
  BuildContext? _row;
  final GlobalKey _nextRow = GlobalKey();

  @override
  void initState() {
    super.initState();
    // The next level is in sight from the start, however many came before it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _row = _nextRow.currentContext;
      _follow();
    });
  }

  @override
  void dispose() {
    _moving.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Opens or closes a story; the [row] of an open one comes into sight.
  void _toggle(String id, BuildContext row) {
    setState(() => _open = _open == id ? null : id);
    _row = _open == null ? null : row;
    _moving.forward(from: 0);
  }

  /// Keeps the opening row in sight, frame by frame: one movement, not first
  /// an opening and then a scroll.
  void _follow() {
    final row = _row;
    if (row == null || !row.mounted || !_scroll.hasClients) return;
    final box = row.findRenderObject()!;
    final view = RenderAbstractViewport.of(box);
    final top = view.getOffsetToReveal(box, 0).offset;
    final bottom = view.getOffsetToReveal(box, 1).offset;
    final position = _scroll.position;
    // Taller than the window: its beginning counts.
    var to = position.pixels < bottom ? bottom : position.pixels;
    if (to > top) to = top;
    to = to.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (to != position.pixels) position.jumpTo(to);
  }

  void _pop([String? level]) => Navigator.of(context).pop(level);

  @override
  Widget build(BuildContext context) {
    final builder = widget.levels.firstOrNull?.level.story?.builder;
    final next = widget.nextLevel;
    return Material(
      color: Colors.black54,
      child: SafeArea(
        minimum: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 42),
                  child: ArtPanel(
                    padding: const EdgeInsets.fromLTRB(34, 54, 30, 34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.era,
                          textAlign: TextAlign.center,
                          style: gameLettering(22, color: GameArt.gold),
                        ),
                        if (builder != null)
                          Text(
                            builder,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        const SizedBox(height: 10),
                        Flexible(
                          child: Scrollbar(
                            controller: _scroll,
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              controller: _scroll,
                              padding: const EdgeInsets.only(right: 7),
                              child: Column(
                                spacing: 8,
                                children: [
                                  for (final entry in widget.levels)
                                    _LevelRow(
                                      entry,
                                      key: entry.level.id == next
                                          ? _nextRow
                                          : null,
                                      open: _open == entry.level.id,
                                      onOpen: (row) =>
                                          _toggle(entry.level.id, row),
                                      onPlay:
                                          openAllLevels ||
                                              entry.stars != null ||
                                              entry.level.id == next
                                          ? () => _pop(entry.level.id)
                                          : null,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            Flexible(
                              flex: 2,
                              child: ArtButton(
                                label: 'Tamam',
                                color: next == null
                                    ? ArtButtonColor.green
                                    : ArtButtonColor.blue,
                                onPressed: _pop,
                                height: 50,
                                minWidth: 110,
                              ),
                            ),
                            if (next != null)
                              Flexible(
                                flex: 3,
                                child: ArtButton(
                                  label: 'Sıradaki Bölüm',
                                  onPressed: () => _pop(next),
                                  height: 50,
                                  minWidth: 150,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                ArtRibbon(widget.title, width: 280),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow(
    this.entry, {
    super.key,
    required this.open,
    required this.onOpen,
    required this.onPlay,
  });

  final PlaceLevel entry;
  final bool open;
  final void Function(BuildContext row) onOpen;

  /// Null while the level is locked.
  final VoidCallback? onPlay;

  static const Duration opening = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final (:level, :number, :kind, :stars, :tiles) = entry;
    final locked = onPlay == null;
    final story = stars == null ? null : level.story;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: locked ? const Color(0x268A5A1C) : const Color(0x80FFF3C4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: locked ? const Color(0x66B98A3A) : const Color(0xFFB98A3A),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: story != null,
                  expanded: story == null ? null : open,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: story == null ? null : () => onOpen(context),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        spacing: 10,
                        children: [
                          if (MediaQuery.sizeOf(context).width >= 350)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: tiles == null
                                  ? Image.asset(
                                      level.scene.asset,
                                      width: 54,
                                      height: 54,
                                      fit: BoxFit.cover,
                                      color: locked
                                          ? const Color(0x99402A14)
                                          : null,
                                      colorBlendMode: BlendMode.srcATop,
                                      cacheWidth: 200,
                                      excludeFromSemantics: true,
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox.square(dimension: 54),
                                    )
                                  : _TilesPicture(tiles, dim: locked),
                            ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (number != null)
                                  Text(
                                    'Bölüm $number',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                if (kind != null)
                                  Text(
                                    kind,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                const SizedBox(height: 2),
                                if (stars != null)
                                  StarRating(stars: stars, size: 18)
                                else
                                  Text(
                                    switch (locked) {
                                      true => 'Kilitli',
                                      _ when openAllLevels => 'Açık',
                                      _ => 'Sıradaki',
                                    },
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: locked
                                          ? const Color(0xFF7A5A34)
                                          : const Color(0xFF2E7D32),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (story != null)
                            AnimatedRotation(
                              turns: open ? 0.5 : 0,
                              duration: opening,
                              child: const Icon(
                                Icons.expand_more,
                                size: 30,
                                color: Color(0xFF8A5A1C),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: locked
                    ? const SizedBox.square(
                        dimension: 50,
                        child: Icon(
                          Icons.lock_rounded,
                          size: 28,
                          color: Color(0xFF8A6A40),
                        ),
                      )
                    : ArtIconButton(
                        icon: GameArt.replay,
                        picture: stars != null
                            ? null
                            : const Icon(
                                Icons.play_arrow_rounded,
                                size: 32,
                                color: Colors.white,
                              ),
                        tooltip: stars != null ? 'Yeniden Oyna' : 'Oyna',
                        onPressed: onPlay,
                        size: 50,
                        green: true,
                      ),
              ),
            ],
          ),
          AnimatedSize(
            duration: opening,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: story == null || !open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(story.outro, style: _reading),
                        if (story.more case final more?) ...[
                          const SizedBox(height: 10),
                          Row(
                            spacing: 6,
                            children: [
                              const GameIcon(GameArt.hint, size: 22),
                              Text(
                                'Az bilinen',
                                style: _reading.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(more, style: _reading),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _reading = TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
}

/// The first four of the pictures [tiles], each on a tile of its own.
class _TilesPicture extends StatelessWidget {
  const _TilesPicture(this.tiles, {required this.dim});

  final List<String> tiles;
  final bool dim;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: dim ? 0.5 : 1,
    child: Container(
      width: 54,
      height: 54,
      color: const Color(0xFF6B4423),
      padding: const EdgeInsets.all(3),
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [
          for (final picture in tiles.take(4))
            Container(
              width: 23,
              height: 23,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3D6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Image.asset(
                picture,
                cacheWidth: 80,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    ),
  );
}
