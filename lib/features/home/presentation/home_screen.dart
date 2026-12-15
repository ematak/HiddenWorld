import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/event_button.dart';
import '../../../core/widgets/game_ui.dart';
import '../../daily_cards/presentation/daily_cards_screen.dart';
import '../../economy/domain/gifts.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level_catalog.dart';
import '../../level/domain/level_difficulty.dart';
import '../../level/presentation/difficulty_badge.dart';
import '../../mini_games/presentation/mini_games_screen.dart';
import '../../notifications/presentation/reminder_prompt.dart';
import '../../progress/application/progress_providers.dart';
import '../../treasure_road/presentation/treasure_road_button.dart';
import '../../update/app_update.dart';

/// A test build can open one level again: built with
/// `--dart-define=REPLAY_LEVEL=s01_r2`, "Haydi Başlayalım!" opens that level, whatever
/// has been played. Empty, and so without effect, in a normal build.
const _replayLevel = String.fromEnvironment('REPLAY_LEVEL');

/// The level "Haydi Başlayalım!" opens: the first not finished, or in a test build the
/// replay level.
({int number, LevelEntry level})? _nextToPlay(
  LevelCatalog catalog,
  Set<String> finished,
) {
  if (_replayLevel.isEmpty) return catalog.nextToPlay(finished);
  final skipped = finished.toSet()..remove(_replayLevel);
  var next = catalog.nextToPlay(skipped);
  while (next != null && next.level.id != _replayLevel) {
    skipped.add(next.level.id);
    next = catalog.nextToPlay(skipped);
  }
  return next ?? catalog.nextToPlay(finished);
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  /// The button that opens the next level.
  static const Key playKey = Key('home-play');

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _remindersChecked = false;

  @override
  void initState() {
    super.initState();
    // Paid once per player; later visits find it already claimed.
    unawaited(_claim(const Gift.welcome(), 'Hoş geldin!'));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(offerUpdateOnce(context, ref));
    });
  }

  /// After the first finished level, once: may the game send reminders?
  void _checkReminders(bool anyFinished) {
    if (_remindersChecked || !anyFinished) return;
    _remindersChecked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(askForRemindersOnce(context, ref));
    });
  }

  Future<void> _claim(Gift gift, String message) async {
    final paid = await ref
        .read(progressRepositoryProvider)
        .claimGift(gift, at: ref.read(clockProvider)());
    if (!paid || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$message +${gift.gold} altın kazandın.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    // The splash screen has already loaded the catalog.
    final catalog = ref.watch(levelCatalogProvider).value;
    // Levels are played in order, each once: "Haydi Başlayalım!" opens the first one not
    // yet finished. Null while the saved progress loads.
    final progress = ref.watch(levelProgressProvider).value;
    final next = progress == null || catalog == null
        ? null
        : _nextToPlay(catalog, progress.keys.toSet());
    final accent = next == null
        ? null
        : DifficultyBadge.colorOf(LevelDifficulty.forNumber(next.number));
    final allDone =
        progress != null &&
        next == null &&
        (catalog?.worlds.isNotEmpty ?? false);
    final dailyClaimed = ref.watch(dailyGiftClaimedProvider).value ?? true;
    _checkReminders(progress?.isNotEmpty ?? false);
    final difficulty = next == null
        ? null
        : LevelDifficulty.forNumber(next.number);

    return Scaffold(
      body: MenuBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 8,
                        children: [
                          // The most points of any level: the bolt of the
                          // score in play.
                          StatChip(
                            icon: GameArt.bolt,
                            value: ref.watch(bestScoreProvider),
                            label: 'Rekor',
                          ),
                          StatChip(
                            icon: GameArt.star,
                            value: ref.watch(totalStarsProvider),
                            label: 'Yıldız',
                          ),
                          // The gold opens the store.
                          StatChip(
                            icon: GameArt.coin,
                            value: ref.watch(goldBalanceProvider).value ?? 0,
                            label: 'Altın',
                            onTap: () => context.go(AppRoutes.store),
                          ),
                        ],
                      ),
                    ),
                    const Expanded(flex: 5, child: _FloatingLogo()),
                    // The events, down the left side over the picture.
                    Expanded(
                      flex: 6,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: FittedBox(
                            alignment: Alignment.topLeft,
                            fit: BoxFit.scaleDown,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 12,
                              children: [
                                const TreasureRoadButton(),
                                _DailyGiftButton(claimed: dailyClaimed),
                                const MiniGamesButton(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    _Breathing(
                      active: next != null,
                      child: ArtButton(
                        key: HomeScreen.playKey,
                        label: next == null
                            ? 'Haydi Başlayalım!'
                            : 'Bölüm ${next.number}',
                        height: 76,
                        minWidth: 260,
                        // A harder next level colours the button.
                        color: accent == null
                            ? ArtButtonColor.green
                            : ArtButtonColor.orange,
                        onPressed: next == null
                            ? null
                            : () => context.go(AppRoutes.level(next.level.id)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (next != null)
                      _Line(
                        child: ArtCounter(
                          icon: difficulty == LevelDifficulty.hard
                              ? GameArt.flame
                              : difficulty == LevelDifficulty.challenging
                              ? GameArt.bolt
                              : GameArt.star,
                          height: 44,
                          child: Text(next.level.title),
                        ),
                      )
                    else if (allDone)
                      _Line(
                        child: ArtCounter(
                          icon: GameArt.star,
                          height: 44,
                          child: const Text(
                            'Tüm bölümleri bitirdin. Yenileri yakında!',
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The daily gift on the home screen: "Al!" while today's gift waits,
/// after that the time until tomorrow's.
class _DailyGiftButton extends ConsumerStatefulWidget {
  const _DailyGiftButton({required this.claimed});

  /// Today's free card was picked.
  final bool claimed;

  @override
  ConsumerState<_DailyGiftButton> createState() => _DailyGiftButtonState();
}

class _DailyGiftButtonState extends ConsumerState<_DailyGiftButton> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // The countdown moves by the minute; at midnight the gift is back.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      if (widget.claimed && _left() <= Duration.zero) {
        ref.invalidate(dailyGiftClaimedProvider);
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Duration _left() {
    final now = ref.read(clockProvider)();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }

  @override
  Widget build(BuildContext context) {
    final left = _left();
    final minutes = math.max(0, (left.inSeconds / 60).ceil());
    return EventButton(
      label: 'Günlük ödül',
      caption: widget.claimed ? '${minutes ~/ 60}s ${minutes % 60}d' : 'Al!',
      waiting: !widget.claimed,
      onPressed: () => showDailyCards(context),
      picture: const FittedBox(child: GameIcon(GameArt.gift, size: 60)),
    );
  }
}

/// Keeps a line of the menu clear of the screen's edges.
class _Line extends StatelessWidget {
  const _Line({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: child,
  );
}

/// The title, drifting gently up and down.
class _FloatingLogo extends StatefulWidget {
  const _FloatingLogo();

  @override
  State<_FloatingLogo> createState() => _FloatingLogoState();
}

class _FloatingLogoState extends State<_FloatingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Still for players who turned animations down.
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift
        ..stop()
        ..value = 0.5;
    } else if (!_drift.isAnimating) {
      _drift.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      // Its own layer: the drift then moves the logo without painting the
      // rest of the screen again on every frame.
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _drift,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, Curves.easeInOut.transform(_drift.value) * 8 - 4),
            child: child,
          ),
          child: Semantics(
            header: true,
            label: 'Gizli Dünya',
            child: Image.asset(
              GameArt.logo,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  Center(child: Text('Gizli Dünya', style: gameLettering(40))),
            ),
          ),
        ),
      ),
    );
  }
}

/// Grows and shrinks a little, again and again, to draw the eye.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_Breathing old) {
    super.didUpdateWidget(old);
    _update();
  }

  /// Breathes while active, unless the player turned animations down.
  void _update() {
    final moving = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (moving && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!moving) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Its own layer, so breathing repaints only itself.
    return RepaintBoundary(
      child: ScaleTransition(
        scale: Tween(
          begin: 1.0,
          end: 1.05,
        ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
        child: widget.child,
      ),
    );
  }
}

/// A counter with an icon; changes count up or down instead of jumping, so
/// the player sees what they earned or spent.
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  /// Picture of what is counted.
  final String icon;
  final int value;
  final String label;

  /// Gets more (shown with a "+"); null for a plain counter.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      button: onTap != null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ArtCounter(
          icon: icon,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value.toDouble()),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            builder: (context, shown, _) => Text(
              onTap == null ? '${shown.round()}' : '${shown.round()}  +',
            ),
          ),
        ),
      ),
    );
  }
}
