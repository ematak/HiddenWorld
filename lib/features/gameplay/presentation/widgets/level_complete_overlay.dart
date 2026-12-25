import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/game_ui.dart';
import '../../../../core/widgets/star_rating.dart';
import '../../../level/domain/level.dart';
import '../../../monetization/presentation/rewarded_ad_button.dart';
import '../../../progress/domain/level_progress.dart';

/// A glimpse of the next level: when its place was made, a question about
/// it, and its scene picture, shown blurred.
typedef NextStop = ({String? era, String teaser, String scene});

/// Shown over the scene when every object has been found: a little
/// celebration (turning light, falling confetti, stars that pop in one by
/// one, gold that counts up), then the way on to the next level, or home
/// after the last one. A finished level is not played again.
///
/// With animations turned down on the device everything is shown at once.
class LevelCompleteOverlay extends StatefulWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.misses,
    required this.elapsed,
    this.score = 0,
    this.bestCombo = 0,
    required this.reward,
    required this.onExit,
    this.onNext,
    this.onDoubleGold,
    this.exitLabel = 'Haritaya Dön',
    this.story,
    this.nextStop,
  });

  /// The next place, for a level that has one to be curious about.
  final NextStop? nextStop;

  /// The thing worth knowing about the level's place, if it has one.
  final LevelStory? story;

  final int misses;
  final Duration elapsed;

  /// Points of the play, and its longest combo.
  final int score;
  final int bestCombo;

  /// The save in progress; its result fills in the stars and gold.
  final Future<LevelReward>? reward;
  final VoidCallback onExit;

  /// Opens the next level; null after the last one.
  final VoidCallback? onNext;

  /// The button that leaves.
  final String exitLabel;

  /// Shows a rewarded ad and, once watched, adds the level's gold again;
  /// completes with whether it did. Null hides the offer.
  final Future<bool> Function(int gold)? onDoubleGold;

  @override
  State<LevelCompleteOverlay> createState() => _LevelCompleteOverlayState();
}

class _LevelCompleteOverlayState extends State<LevelCompleteOverlay>
    with TickerProviderStateMixin {
  /// The window coming in: backdrop, ribbon, panel, details, buttons.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  /// The result: stars popping in, then the gold counting up.
  late final AnimationController _result = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );

  /// Confetti falling once.
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );

  /// The light behind the stars, turning slowly while the window is open.
  late final AnimationController _rays = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  /// The light behind the stars, drawn once: turning a picture is cheap,
  /// drawing the rays afresh on every frame was not.
  ui.Image? _raysImage;

  static const double _raysSize = 420;

  bool _still = false;
  LevelReward? _reward;
  Object? _error;

  /// The second page is up: what is worth knowing about this place, and a
  /// glimpse of the next. On a page of its own, as both have to be read.
  bool _telling = false;

  /// The ad for double gold has paid out.
  bool _doubled = false;

  Future<void> _doubleGold(int gold) async {
    final doubled = await widget.onDoubleGold!(gold);
    if (!mounted) return;
    setState(() => _doubled = doubled);
    if (!doubled) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(adUnavailableMessage)));
    }
  }

  @override
  void initState() {
    super.initState();
    widget.reward?.then(
      (reward) {
        if (!mounted) return;
        setState(() => _reward = reward);
        _startResult();
      },
      onError: (Object error) {
        if (mounted) setState(() => _error = error);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    _raysImage ??= _drawRays(MediaQuery.devicePixelRatioOf(context));
    if (_still) {
      for (final c in [_intro, _result, _confetti]) {
        c.value = 1;
      }
      _rays.stop();
    } else {
      if (_intro.value == 0) _intro.forward();
      if (!_rays.isAnimating) _rays.repeat();
    }
  }

  void _startResult() {
    if (_still) {
      _result.value = 1;
      return;
    }
    // After the window has landed.
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _result.forward();
      _confetti.forward();
    });
  }

  @override
  void dispose() {
    for (final c in [_intro, _result, _confetti, _rays]) {
      c.dispose();
    }
    _raysImage?.dispose();
    super.dispose();
  }

  static ui.Image _drawRays(double pixelRatio) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);
    const _RaysPainter().paint(canvas, const Size.square(_raysSize));
    final side = (_raysSize * pixelRatio).ceil();
    final picture = recorder.endRecording();
    final image = picture.toImageSync(side, side);
    picture.dispose();
    return image;
  }

  Animation<double> _part(
    AnimationController parent,
    double from,
    double to, [
    Curve curve = Curves.easeOut,
  ]) => CurvedAnimation(
    parent: parent,
    curve: Interval(from, to, curve: curve),
  );

  @override
  Widget build(BuildContext context) {
    final onNext = widget.onNext;
    final reward = _reward;
    final tellsMore =
        !_telling && (widget.story != null || widget.nextStop != null);
    final canDouble =
        widget.onDoubleGold != null && reward != null && reward.gold > 0;
    final backdrop = _part(_intro, 0, 0.3);
    final ribbon = _part(_intro, 0.15, 0.65, Curves.elasticOut);
    final panel = _part(_intro, 0.05, 0.5, Curves.easeOutBack);
    final details = _part(_intro, 0.5, 0.85);
    final buttons = _part(_intro, 0.7, 1, Curves.easeOutBack);

    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: backdrop,
          child: const ColoredBox(color: Color(0xA6000000)),
        ),
        // Shrinks on small screens instead of filling them.
        FitOnScreen(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              // Light behind the window, turning.
              Positioned(
                top: -60,
                // Its own layer: turning it repaints nothing else.
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: FadeTransition(
                      opacity: panel,
                      child: RotationTransition(
                        turns: _rays,
                        child: RawImage(
                          image: _raysImage,
                          width: _raysSize,
                          height: _raysSize,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.low,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: ScaleTransition(
                  scale: panel,
                  child: ArtPanel(
                    padding: const EdgeInsets.fromLTRB(36, 64, 36, 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_telling) ...[
                          if (widget.story case final story?)
                            _FactCard(story: story),
                          if (widget.nextStop case final stop?) ...[
                            const SizedBox(height: 14),
                            _NextStopCard(stop: stop),
                          ],
                        ] else ...[
                          _Result(
                            reward: _reward,
                            error: _error,
                            progress: _result,
                          ),
                          if (canDouble) ...[
                            const SizedBox(height: 10),
                            FadeTransition(
                              opacity: details,
                              child: _doubled
                                  ? Text(
                                      'Altının ikiye katlandı: '
                                      '+${reward.gold} altın',
                                      textAlign: TextAlign.center,
                                      style: gameLettering(
                                        20,
                                        color: GameArt.gold,
                                      ),
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Kısa bir reklam izlersen '
                                          'altının ikiye katlanır.',
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 6),
                                        RewardedAdButton(
                                          label:
                                              'Reklam İzle: '
                                              '+${reward.gold} Altın',
                                          icon: GameArt.coin,
                                          height: 48,
                                          minWidth: 220,
                                          onWatch: () =>
                                              _doubleGold(reward.gold),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          FadeTransition(
                            opacity: details,
                            child: _Details(
                              score: widget.score,
                              record: _reward?.record,
                              bestCombo: widget.bestCombo,
                              elapsed: widget.elapsed,
                              misses: widget.misses,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        ScaleTransition(
                          scale: buttons,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              if (onNext != null || tellsMore)
                                ArtButton(
                                  label: widget.exitLabel,
                                  icon: GameArt.map,
                                  onPressed: widget.onExit,
                                  color: ArtButtonColor.blue,
                                  height: 52,
                                  minWidth: 150,
                                ),
                              ArtButton(
                                label: tellsMore
                                    ? 'Devam'
                                    : onNext == null
                                    ? widget.exitLabel
                                    : 'Sonraki Bölüm',
                                onPressed: tellsMore
                                    ? () => setState(() => _telling = true)
                                    : onNext ?? widget.onExit,
                                height: 52,
                                minWidth: 170,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ScaleTransition(
                scale: ribbon,
                child: ArtRibbon(
                  !_telling
                      ? 'Harikasın!'
                      : widget.story != null
                      ? 'Biliyor muydun?'
                      : 'Sıradaki Durak',
                  width: 320,
                ),
              ),
            ],
          ),
        ),
        IgnorePointer(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _confetti,
              builder: (context, _) => _confetti.value == 0 || _still
                  ? const SizedBox.shrink()
                  : CustomPaint(
                      size: Size.infinite,
                      painter: _ConfettiPainter(_confetti.value),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Biliyor muydun?": the thing worth knowing about the level's place.
class _FactCard extends StatelessWidget {
  const _FactCard({required this.story});

  final LevelStory story;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x66FFF3C4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB98A3A), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          children: [
            if (story.outroTitle case final title?)
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            const SizedBox(height: 4),
            Text(
              story.outro,
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Sıradaki durak": a blurred glimpse of the next place, its time and a
/// question about it. The name is kept for the next level's own card.
class _NextStopCard extends StatelessWidget {
  const _NextStopCard({required this.stop});

  final NextStop stop;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final era = stop.era;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF3A2416),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB98A3A), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: SizedBox(
              height: 130,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: 5,
                      sigmaY: 5,
                      tileMode: TileMode.clamp,
                    ),
                    // Blurred anyway: a small decode is all it needs.
                    child: Image.asset(
                      stop.scene,
                      fit: BoxFit.cover,
                      cacheWidth: 160,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const ColoredBox(color: Color(0x40000000)),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Sıradaki durak', style: gameLettering(18)),
                      if (era != null)
                        Text(
                          era,
                          style: gameLettering(32, color: GameArt.gold),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Text(
              stop.teaser,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: const Color(0xFFFFF3DC)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stars, then the gold counting up, then a new best if there is one.
class _Result extends StatelessWidget {
  const _Result({
    required this.reward,
    required this.error,
    required this.progress,
  });

  final LevelReward? reward;
  final Object? error;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return const Text(
        'Sonuç kaydedilemedi.',
        style: TextStyle(color: Color(0xFFB3261E)),
      );
    }
    final reward = this.reward;
    if (reward == null) {
      return const SizedBox(
        height: 64,
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFF9A6B00)),
        ),
      );
    }
    final stars = CurvedAnimation(
      parent: progress,
      curve: const Interval(0, 0.65),
    );
    final gold = CurvedAnimation(
      parent: progress,
      curve: const Interval(0.55, 0.95, curve: Curves.easeOut),
    );
    final record = CurvedAnimation(
      parent: progress,
      curve: const Interval(0.85, 1, curve: Curves.elasticOut),
    );
    return Column(
      children: [
        StarRating(stars: reward.stars, size: 64, reveal: stars),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: gold,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Transform.scale(
                scale: 1 + math.sin(gold.value * math.pi) * 0.25,
                child: const GameIcon(GameArt.coin, size: 34),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '+${(reward.gold * gold.value).round()} altın',
                    style: gameLettering(24, color: GameArt.gold),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Beating the best points of every level before; the very first
        // level has nothing to beat.
        if (reward.isNewRecord && reward.previousRecord != null)
          ScaleTransition(
            scale: record,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Yeni rekor!',
                style: gameLettering(20, color: const Color(0xFFFF8A3D)),
              ),
            ),
          ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.score,
    required this.record,
    required this.bestCombo,
    required this.elapsed,
    required this.misses,
  });

  final int score;

  /// The most points of any level so far; null until the save is done.
  final int? record;
  final int bestCombo;
  final Duration elapsed;
  final int misses;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          [
            'Puan: $score',
            if (record case final record?) 'Rekor: $record',
          ].join('  ·  '),
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text('En uzun kombo: x$bestCombo', style: text.bodySmall),
        const SizedBox(height: 2),
        Text(
          'Süre: ${formatDuration(elapsed)}  ·  Hatalı dokunuş: $misses',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

/// Soft golden rays from the centre, fading outwards.
class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  static const int _rays = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: const [Color(0x99FFE08A), Color(0x00FFE08A)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    const sweep = math.pi / _rays;
    for (var i = 0; i < _rays; i++) {
      final start = i * 2 * sweep;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..arcTo(
            Rect.fromCircle(center: center, radius: radius),
            start,
            sweep,
            false,
          )
          ..close(),
        paint,
      );
    }
    canvas.drawCircle(
      center,
      radius * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0x88FFF3C4), Color(0x00FFF3C4)],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.45)),
    );
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => false;
}

/// Paper confetti falling across the screen; [t] runs from 0 to 1.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  static const List<Color> _colors = [
    Color(0xFFE74C3C),
    Color(0xFFF1C40F),
    Color(0xFF2ECC71),
    Color(0xFF3498DB),
    Color(0xFFE67E22),
    Color(0xFF9B59B6),
  ];

  /// The same pieces every frame: a fixed seed.
  static final List<_Piece> _pieces = () {
    final random = math.Random(7);
    return [
      for (var i = 0; i < 90; i++)
        _Piece(
          x: random.nextDouble(),
          delay: random.nextDouble() * 0.35,
          speed: 0.7 + random.nextDouble() * 0.6,
          sway: random.nextDouble() * 2 * math.pi,
          spin: (random.nextDouble() - 0.5) * 14,
          size: 6 + random.nextDouble() * 7,
          color: _colors[i % _colors.length],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    // Fades out over the last fifth.
    final fade = t > 0.8 ? (1 - t) / 0.2 : 1.0;
    // Every piece is two triangles of one batch: one draw for all of them.
    final positions = Float32List(_pieces.length * 12);
    final colors = Int32List(_pieces.length * 6);
    var n = 0;
    for (final p in _pieces) {
      final life = (t - p.delay) / (1 - p.delay);
      if (life <= 0) continue;
      final y = -20 + life * p.speed * (size.height + 40);
      final x = p.x * size.width + math.sin(p.sway + life * 9) * 18;
      final angle = p.spin * life;
      // Turning paper: its width shrinks and grows.
      final halfW = p.size / 2 * math.cos(p.sway + life * 12);
      final halfH = p.size * 0.55 / 2;
      final cos = math.cos(angle), sin = math.sin(angle);
      Offset corner(double dx, double dy) =>
          Offset(x + dx * cos - dy * sin, y + dx * sin + dy * cos);
      final a = corner(-halfW, -halfH);
      final b = corner(halfW, -halfH);
      final c = corner(halfW, halfH);
      final d = corner(-halfW, halfH);
      for (final v in [a, b, c, a, c, d]) {
        positions[n * 2] = v.dx;
        positions[n * 2 + 1] = v.dy;
        colors[n] = p.color.withValues(alpha: fade).toARGB32();
        n++;
      }
    }
    if (n == 0) return;
    canvas.drawVertices(
      ui.Vertices.raw(
        VertexMode.triangles,
        Float32List.sublistView(positions, 0, n * 2),
        colors: Int32List.sublistView(colors, 0, n),
      ),
      BlendMode.dst,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}

class _Piece {
  const _Piece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.sway,
    required this.spin,
    required this.size,
    required this.color,
  });

  final double x;
  final double delay;
  final double speed;
  final double sway;
  final double spin;
  final double size;
  final Color color;
}

/// "1:05" style minutes and seconds.
String formatDuration(Duration duration) {
  final seconds = duration.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
