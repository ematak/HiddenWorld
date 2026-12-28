import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/game_ui.dart';
import '../domain/journey.dart';

/// Where a message shows on the map: over the button that leads on, which
/// must stay free to tap.
const overTheWayOn = EdgeInsets.fromLTRB(16, 0, 16, 112);

/// A short answer to a tap on the map.
void sayOnMap(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: overTheWayOn,
        ),
      );

/// The sign of a place on a map: ticked when done, green and hopping when it
/// is the way on, plain where the player has been, with a lock otherwise.
class MapPlate extends StatelessWidget {
  const MapPlate({
    super.key,
    required this.state,
    required this.title,
    required this.label,
    required this.onTap,
    this.detail,
  });

  final LandmarkState state;
  final String title;

  /// Read out by screen readers.
  final String label;

  /// Under the title.
  final Widget? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = state == LandmarkState.done;
    final found = done || state == LandmarkState.visited;
    final next = state == LandmarkState.next;
    final plate = DecoratedBox(
      decoration: BoxDecoration(
        color: next
            ? const Color(0xF22E7D32)
            : found
            ? const Color(0xE65A3A22)
            : const Color(0xB33A2A1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: next || found
              ? const Color(0xFFE0B84E)
              : const Color(0x99C9B79F),
          width: next ? 2.5 : 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            if (done)
              const GameIcon(GameArt.check, size: 22)
            else if (!found)
              Icon(
                next ? Icons.play_arrow : Icons.lock,
                size: next ? 22 : 14,
                color: next ? Colors.white : const Color(0xFFE6D8C3),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: gameLettering(next ? 18 : 13)),
                ?detail,
              ],
            ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          // Room for a fingertip.
          padding: const EdgeInsets.all(8),
          child: _Hopping(
            active: next,
            child: _Stamp(on: found, child: plate),
          ),
        ),
      ),
    );
  }
}

/// The levels of a place, a dot each: gold once finished.
class LevelDots extends StatelessWidget {
  const LevelDots({super.key, required this.done});

  final List<bool> done;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 3),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final finished in done)
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: finished ? GameArt.gold : const Color(0x59000000),
              border: Border.all(
                color: finished
                    ? const Color(0xFF7A4B12)
                    : const Color(0xCCFFFFFF),
                width: 1.2,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Hops gently while active, to call the player.
class _Hopping extends StatefulWidget {
  const _Hopping({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_Hopping> createState() => _HoppingState();
}

class _HoppingState extends State<_Hopping>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_Hopping old) {
    super.didUpdateWidget(old);
    _update();
  }

  void _update() {
    if (!widget.active || MediaQuery.disableAnimationsOf(context)) {
      _hop
        ..stop()
        ..value = 0;
    } else if (!_hop.isAnimating) {
      unawaited(_hop.repeat());
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _hop,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, -9 * math.sin(_hop.value * math.pi).abs()),
      child: child,
    ),
    child: widget.child,
  );
}

/// Comes down on the map like a stamp when a place has just been finished;
/// a place finished before simply stands there.
class _Stamp extends StatefulWidget {
  const _Stamp({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<_Stamp> createState() => _StampState();
}

class _StampState extends State<_Stamp> with SingleTickerProviderStateMixin {
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );

  @override
  void didUpdateWidget(_Stamp old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on && !MediaQuery.disableAnimationsOf(context)) {
      // Out of sight it waits: nothing ticks on a covered screen.
      unawaited(_fall.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: CurvedAnimation(parent: _fall, curve: const Interval(0, 0.4)),
    child: ScaleTransition(
      scale: Tween<double>(
        begin: 2.4,
        end: 1,
      ).animate(CurvedAnimation(parent: _fall, curve: Curves.bounceOut)),
      child: widget.child,
    ),
  );
}
