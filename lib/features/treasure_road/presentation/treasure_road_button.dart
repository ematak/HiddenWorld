import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/event_button.dart';
import '../../../core/widgets/game_ui.dart';
import '../application/treasure_road_providers.dart';
import '../domain/treasure_road.dart';
import 'chest_picture.dart';

/// The treasure road's button on the home screen: the next chest and how
/// far the player has come. It opens the road; a chest newly reached opens
/// the road by itself, once, as soon as the home screen is in front.
class TreasureRoadButton extends ConsumerStatefulWidget {
  const TreasureRoadButton({super.key});

  @override
  ConsumerState<TreasureRoadButton> createState() => _TreasureRoadButtonState();
}

class _TreasureRoadButtonState extends ConsumerState<TreasureRoadButton>
    with SingleTickerProviderStateMixin {
  /// A chest ready to open rocks, to catch the eye.
  late final AnimationController _rock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// The chests the road was already opened for, as "round#chest".
  final Set<String> _led = {};

  void _update(RoadState state, {required bool inFront}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ready = state.ready;
      if (ready.isEmpty) {
        _rock
          ..stop()
          ..value = 0;
        return;
      }
      if (!_rock.isAnimating && !MediaQuery.disableAnimationsOf(context)) {
        unawaited(_rock.repeat());
      }
      final key = '${state.round}#${ready.first}';
      if (inFront && _led.add(key)) context.go(AppRoutes.treasureRoad);
    });
  }

  @override
  void dispose() {
    _rock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roadStateProvider).value ?? const RoadState();
    // Depends on the route: built again when the home screen comes back
    // to the front, and a chest reached meanwhile is shown then.
    // And on the tab shown, with nothing covering the menus: tabs and
    // screens out of sight have their tickers off.
    final inFront =
        (ModalRoute.isCurrentOf(context) ?? true) &&
        TickerMode.valuesOf(context).enabled;
    _update(state, inFront: inFront);
    final ready = state.ready;
    final next = ready.isNotEmpty
        ? ready.first
        : TreasureRoad.chestSteps.indexWhere((s) => s > state.step);
    final chest = next < 0 ? TreasureRoad.chestSteps.length - 1 : next;
    return EventButton(
      label: 'Hazine Yolu',
      caption: ready.isNotEmpty
          ? 'Aç!'
          : '${state.step}/${TreasureRoad.length}',
      waiting: ready.isNotEmpty,
      onPressed: () => context.go(AppRoutes.treasureRoad),
      picture: AnimatedBuilder(
        animation: _rock,
        builder: (context, child) => Transform.rotate(
          angle: _rock.value < 0.35
              ? math.sin(_rock.value / 0.35 * math.pi * 2) * 0.14
              : 0,
          child: child,
        ),
        child: FittedBox(
          child: ChestPicture(kind: TreasureRoad.kindOf(chest), size: 60),
        ),
      ),
    );
  }
}

/// How the treasure road works.
Future<void> showRoadRules(BuildContext context) => showDialog<void>(
  context: context,
  barrierColor: const Color(0xA6000000),
  builder: (context) => Material(
    type: MaterialType.transparency,
    child: FitOnScreen(
      maxWidth: 420,
      child: ArtPanel(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
        // The full width of the panel, so its contents sit in the middle.
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ChestPicture(kind: ChestKind.golden, size: 90),
              const SizedBox(height: 10),
              const Text(
                'Hazine Yolu',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: GameArt.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bitirdiğin her bölüm seni bir adım ilerletir. 3. ve 6. '
                'adımda birer sandık, 10. adımda büyük hazine seni bekler.\n\n'
                'Canın biter de vazgeçersen son ulaştığın sandığa geri '
                'düşersin. Reklam izleyip devam edersen yerinde kalırsın.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ArtButton(
                label: 'Anladım',
                color: ArtButtonColor.green,
                height: 50,
                minWidth: 180,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);
