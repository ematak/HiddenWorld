import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../../core/widgets/game_ui.dart';
import '../../audio/application/game_feedback.dart';
import '../application/treasure_road_providers.dart';
import '../domain/treasure_road.dart';
import 'chest_picture.dart';

/// Shows the first chest ready on the road and lets the player open it;
/// with [autoOpen] it opens by itself, and the player only collects it.
Future<void> showChestOpening(
  BuildContext context, {
  required int chest,
  bool autoOpen = false,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0xB3000000),
  builder: (context) => _ChestOpening(chest: chest, autoOpen: autoOpen),
);

class _ChestOpening extends ConsumerStatefulWidget {
  const _ChestOpening({required this.chest, this.autoOpen = false});

  final int chest;

  /// Opens without waiting for a tap, once the chest has been seen.
  final bool autoOpen;

  @override
  ConsumerState<_ChestOpening> createState() => _ChestOpeningState();
}

class _ChestOpeningState extends ConsumerState<_ChestOpening>
    with TickerProviderStateMixin {
  /// Shut: a gentle rock, asking to be opened.
  late final AnimationController _rock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  /// The opening: a shake, then the lid flies up.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  /// The rays behind the open chest.
  late final AnimationController _rays = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  ChestReward? _reward;
  bool _opening = false;

  /// The player turned animations down: a still chest, opened at once.
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _rock.stop();
    } else if (_reward == null && !_opening && !_rock.isAnimating) {
      unawaited(_rock.repeat());
    }
  }

  bool get _big => widget.chest == TreasureRoad.chestSteps.length - 1;

  @override
  void initState() {
    super.initState();
    if (widget.autoOpen) {
      // A moment to see the chest shut, then it opens.
      _autoOpen = Timer(_autoOpenDelay, () {
        if (mounted) unawaited(_openChest());
      });
    }
  }

  static const Duration _autoOpenDelay = Duration(milliseconds: 700);

  Timer? _autoOpen;

  Future<void> _openChest() async {
    if (_opening) return;
    setState(() => _opening = true);
    final reward = await ref
        .read(treasureRoadRepositoryProvider)
        .openNext(at: ref.read(clockProvider)());
    if (!mounted) return;
    if (reward == null) {
      Navigator.of(context).pop();
      return;
    }
    _rock.stop();
    if (_still) {
      _open.value = 1;
    } else {
      await _open.forward();
    }
    if (!mounted) return;
    ref.read(gameFeedbackProvider).levelComplete();
    if (!_still) unawaited(_rays.repeat());
    setState(() => _reward = reward);
  }

  @override
  void dispose() {
    _autoOpen?.cancel();
    _rock.dispose();
    _open.dispose();
    _rays.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = TreasureRoad.kindOf(widget.chest);
    final reward = _reward;
    final title = switch (kind) {
      ChestKind.wooden => 'Tahta Sandık',
      ChestKind.silver => 'Gümüş Sandık',
      ChestKind.golden => 'Büyük Hazine Sandığı',
    };
    // Sized like the play screen's windows, which fit any screen.
    return Material(
      type: MaterialType.transparency,
      child: FitOnScreen(
        maxWidth: 400,
        child: ArtPanel(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
          // The full width of the panel, so its contents sit in the middle.
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: GameArt.ink,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 190,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (reward != null)
                        AnimatedBuilder(
                          animation: _rays,
                          builder: (context, _) =>
                              ChestRaysView(turn: _rays.value),
                        ),
                      AnimatedBuilder(
                        animation: Listenable.merge([_rock, _open]),
                        builder: (context, _) => _chest(kind),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                    child: child,
                  ),
                  child: reward == null
                      ? Text(
                          _big
                              ? 'Yolun sonuna geldin! Büyük hazine seni bekliyor.'
                              : 'Hazine Yolu\'nda bir sandığa ulaştın!',
                          key: const ValueKey('shut'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        )
                      : _Contents(key: const ValueKey('open'), reward: reward),
                ),
                if (reward != null && _big) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Yeni tur başladı. Sandıklar artık daha zengin!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ],
                const SizedBox(height: 20),
                if (reward == null)
                  ArtButton(
                    label: 'Sandığı Aç',
                    color: ArtButtonColor.orange,
                    height: 56,
                    minWidth: 220,
                    onPressed: _opening ? null : _openChest,
                  )
                else
                  ArtButton(
                    label: 'Topla',
                    icon: GameArt.check,
                    color: ArtButtonColor.green,
                    height: 56,
                    minWidth: 220,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chest(ChestKind kind) {
    final size = _big ? 170.0 : 140.0;
    final t = _open.value;
    // Shut: a small rock every so often. Opening: a fast shake first.
    double angle;
    if (_opening || t > 0) {
      final shake = (t / 0.45).clamp(0.0, 1.0);
      angle = shake < 1
          ? math.sin(shake * math.pi * 8) * 0.08 * (1 - shake)
          : 0;
    } else {
      final r = _rock.value;
      angle = r < 0.3 ? math.sin(r / 0.3 * math.pi * 2) * 0.05 : 0;
    }
    final lid = Curves.easeOutBack.transform(
      ((t - 0.45) / 0.55).clamp(0.0, 1.0),
    );
    return Transform.rotate(
      angle: angle,
      child: Transform.scale(
        scale: 1 + 0.08 * lid.clamp(0, 1),
        child: ChestPicture(kind: kind, size: size, open: lid.clamp(0, 1)),
      ),
    );
  }
}

/// The rays, sized for the dialog.
class ChestRaysView extends StatelessWidget {
  const ChestRaysView({super.key, required this.turn});

  final double turn;

  @override
  Widget build(BuildContext context) => ChestRays(turn: turn, size: 230);
}

class _Contents extends StatelessWidget {
  const _Contents({super.key, required this.reward});

  final ChestReward reward;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 18,
      runSpacing: 8,
      children: [
        _Item(icon: GameArt.coin, text: '+${reward.gold} altın'),
        if (reward.hints > 0)
          _Item(icon: GameArt.hint, text: '+${reward.hints} ücretsiz ipucu'),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        GameIcon(icon, size: 34),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: GameArt.ink,
            ),
          ),
        ),
      ],
    );
  }
}
