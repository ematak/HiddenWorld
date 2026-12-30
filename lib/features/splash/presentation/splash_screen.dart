import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/game_ui.dart';
import '../../journey/application/journey_providers.dart';
import '../../level/application/level_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../../settings/application/settings_providers.dart';

/// Decodes pictures ahead of time, so screens appear whole. Tests replace
/// it: pictures never finish decoding there.
final imagePreloaderProvider =
    Provider<Future<void> Function(BuildContext, List<String>)>(
      (_) =>
          (context, assets) => Future.wait([
            for (final asset in assets)
              precacheImage(AssetImage(asset), context),
          ]),
    );

/// Width of the title on the system start screen (launch_background.xml).
const double launchTitleWidth = 160;

/// The loading screen's own pictures, ready before it starts its show.
const List<String> splashArt = [GameArt.background, GameArt.logo];

/// What the home screen shows first.
const List<String> menuArt = [
  GameArt.panel,
  GameArt.ribbon,
  GameArt.counter,
  GameArt.coin,
  GameArt.star,
  GameArt.settings,
  GameArt.gift,
  GameArt.hint,
  GameArt.map,
  GameArt.check,
  'assets/images/ui/button_green.webp',
  'assets/images/ui/button_blue.webp',
  'assets/images/ui/button_orange.webp',
];

/// Short lines shown while the game loads, one per start.
const List<String> splashTips = [
  'İki parmağınla sahneyi yakınlaştırabilirsin.',
  'Takıldığında büyüteç sana bir ipucu gösterir.',
  'Art arda hızlı bul, kombo yakala!',
  'Her gün uğra, günlük ödülünü kap.',
  'Her 5. bölüm Zorlu, her 10. bölüm Usta!',
  'Altının mı bitti? Mağazada reklam izle, altın kazan.',
];

/// The loading screen: the title swings in over the old city, a golden bar
/// fills as the save, the levels and the pictures are made ready, then the
/// home screen takes over.
///
/// With animations turned down on the device it shows no motion and goes on
/// as soon as everything is ready.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  /// Long enough to enjoy the title, short enough never to annoy.
  static const _shortest = Duration(milliseconds: 2200);

  /// The title coming in.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// Endless gentle motion: the title floating, sparkles drifting.
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  /// The bar, following the real progress smoothly.
  late final AnimationController _bar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  /// The shortest show passing; the bar never runs ahead of it, so it
  /// fills evenly even when loading is instant.
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: _shortest,
  );

  /// What the bar shows: the slower of the two.
  late final Animation<double> _shown = _Slower(_bar, _time);

  final String _tip = splashTips[math.Random().nextInt(splashTips.length)];
  bool _still = false;
  bool _started = false;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _intro.value = 1;
      _idle.stop();
    } else {
      if (!_idle.isAnimating) _idle.repeat();
    }
    if (!_started) {
      _started = true;
      // The system start screen, the title on brown, stays until this
      // screen can show the same title: no empty brown in between.
      final binding = WidgetsBinding.instance..deferFirstFrame();
      unawaited(
        ref
            .read(imagePreloaderProvider)(context, const [GameArt.logo])
            .timeout(const Duration(seconds: 2))
            .catchError((Object _) {})
            .whenComplete(binding.allowFirstFrame),
      );
      // After the first frame: loading changes this screen's state.
      binding.addPostFrameCallback((_) => unawaited(_load()));
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _idle.dispose();
    _bar.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _bar.value = 0;
    _time.value = _still ? 1 : 0;
    final preload = ref.read(imagePreloaderProvider);
    final steps = <Future<void> Function()>[
      () => ref.read(levelProgressProvider.future),
      () => ref.read(levelCatalogProvider.future),
      () => preload(context, menuArt),
      _loadMap,
    ];
    try {
      // The show starts once its own pictures can be seen.
      await preload(context, splashArt);
      if (!mounted) return;
      if (!_still) unawaited(_intro.forward());
      final shortest = _still ? null : _time.forward();
      for (final (i, step) in steps.indexed) {
        await step();
        if (!mounted) return;
        unawaited(_bar.animateTo((i + 1) / steps.length));
      }
      await shortest;
      if (!mounted) return;
      if (!_still) await _bar.animateTo(1);
      if (mounted) context.go(AppRoutes.home);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  /// The home screen's map, held until that screen has taken it over. The
  /// game opens without it, should it not load.
  Future<void> _loadMap() async {
    try {
      final journey = await ref.read(journeyProvider.future);
      final map = journey.places.map((place) => place.map).nonNulls.first;
      if (!mounted) return;
      // The very first visit opens on the country.
      final settings = ref.read(settingsStreamProvider).value;
      final first = settings != null && !settings.journeyWelcomed
          ? journey.map
          : null;
      await Future.wait([
        for (final map in [?first, map])
          () {
            ref.listenManual(mapArtProvider(map), (_, _) {});
            return ref.read(mapArtProvider(map).future);
          }(),
      ]);
    } on Object {
      // Shown without the map.
    }
  }

  void _retry() {
    ref
      ..invalidate(levelCatalogProvider)
      ..invalidate(levelProgressProvider);
    setState(() => _error = null);
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    // Listened to, so they load (an unwatched provider is paused).
    ref
      ..watch(levelProgressProvider)
      ..watch(levelCatalogProvider);
    final error = _error;
    final title = CurvedAnimation(parent: _intro, curve: Curves.elasticOut);
    final fade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.3, 1, curve: Curves.easeOut),
    );

    final scene = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, 0.25, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF3A2414),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The title as the system start screen shows it, while the
          // city gets ready; it gives way as the city fades in.
          if (error == null)
            FadeTransition(
              opacity: ReverseAnimation(scene),
              child: Center(
                child: Image.asset(
                  GameArt.logo,
                  width: launchTitleWidth,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          FadeTransition(
            // The city fades in from the brown of the system start screen.
            opacity: error != null ? const AlwaysStoppedAnimation(1) : scene,
            child: MenuBackground(
              dim: 0.15,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (!_still)
                    IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(painter: _Sparkles(_idle)),
                      ),
                    ),
                  SafeArea(
                    child: error != null
                        ? ErrorMessage(error: error, onRetry: _retry)
                        : Column(
                            children: [
                              // In the arch, above the minarets.
                              const Spacer(),
                              RepaintBoundary(
                                child: AnimatedBuilder(
                                  animation: _idle,
                                  builder: (context, child) =>
                                      Transform.translate(
                                        offset: Offset(
                                          0,
                                          math.sin(_idle.value * 2 * math.pi) *
                                              6,
                                        ),
                                        child: child,
                                      ),
                                  child: ScaleTransition(
                                    scale: title,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                      ),
                                      child: Image.asset(
                                        GameArt.logo,
                                        // Wide screens: room for the bar.
                                        height: math.min(
                                          MediaQuery.sizeOf(context).height *
                                              0.36,
                                          420,
                                        ),
                                        filterQuality: FilterQuality.medium,
                                        semanticLabel: 'Kayıp Eser',
                                        errorBuilder: (_, _, _) => Text(
                                          'Kayıp Eser',
                                          style: gameLettering(40),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(flex: 3),
                              FadeTransition(
                                opacity: fade,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                  ),
                                  child: Column(
                                    children: [
                                      _LoadingBar(progress: _shown),
                                      const SizedBox(height: 18),
                                      Text(
                                        _tip,
                                        textAlign: TextAlign.center,
                                        style: embossedLettering(
                                          17,
                                          edge: woodEdge,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Above the journal and magnifier on the ledge.
                              const Spacer(flex: 3),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A wooden bar filling with gold; a magnifier rides on its leading edge.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.progress});

  final Animation<double> progress;

  static const double _height = 34;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yükleniyor',
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final value = progress.value.clamp(0.0, 1.0);
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              const inset = 7.0;
              final fill = (width - inset * 2) * value;
              return SizedBox(
                height: _height + 20,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    const SizedBox(
                      height: _height,
                      width: double.infinity,
                      child: SlicedArt.counter(height: _height),
                    ),
                    Positioned(
                      left: inset,
                      top: 10 + inset,
                      bottom: 10 + inset + 2,
                      width: fill,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFFF0A8),
                              Color(0xFFFFC93D),
                              Color(0xFFD9901A),
                            ],
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x88FFD66B), blurRadius: 8),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: (inset + fill - 22).clamp(0.0, width - 44),
                      top: 0,
                      child: const GameIcon(GameArt.hint, size: 48),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Text(
                          '%${(value * 100).round()}',
                          style: embossedLettering(16, edge: woodEdge),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Golden motes rising slowly through the picture, like fireflies.
class _Sparkles extends CustomPainter {
  _Sparkles(this.time) : super(repaint: time);

  final Animation<double> time;

  static final List<({double x, double y, double size, double speed})> _motes =
      () {
        final random = math.Random(7);
        return [
          for (var i = 0; i < 26; i++)
            (
              x: random.nextDouble(),
              y: random.nextDouble(),
              size: 1.5 + random.nextDouble() * 2.5,
              speed: 0.5 + random.nextDouble(),
            ),
        ];
      }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    for (final mote in _motes) {
      final y = (mote.y - t * mote.speed * 0.25) % 1.0;
      final x =
          mote.x + math.sin((t * mote.speed + mote.y) * 2 * math.pi) * 0.02;
      final glow =
          0.4 + 0.6 * math.sin((t * 3 * mote.speed + mote.x) * math.pi).abs();
      final center = Offset(x * size.width, y * size.height);
      canvas
        ..drawCircle(
          center,
          mote.size * 3,
          Paint()
            ..color = const Color(0xFFFFE08A).withValues(alpha: 0.18 * glow)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        )
        ..drawCircle(
          center,
          mote.size,
          Paint()
            ..color = const Color(0xFFFFF4C8).withValues(alpha: 0.85 * glow),
        );
    }
  }

  @override
  bool shouldRepaint(_Sparkles oldDelegate) => false;
}

/// The smaller value of two animations.
class _Slower extends CompoundAnimation<double> {
  _Slower(Animation<double> a, Animation<double> b) : super(first: a, next: b);

  @override
  double get value => math.min(first.value, next.value);
}
