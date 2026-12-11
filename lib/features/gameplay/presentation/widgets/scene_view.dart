import 'package:flame/extensions.dart';
import 'package:flame/game.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/hidden_object_game.dart';

/// Hosts the game and turns Flutter gestures into camera moves and taps.
///
/// Flutter's gesture arena tells a tap from the start of a pan or pinch, so
/// dragging the scene never registers as a wrong tap.
class SceneView extends StatefulWidget {
  const SceneView({super.key, required this.game, this.acceptTaps = true});

  final HiddenObjectGame game;

  /// False once the level is over: the scene can still be looked at.
  final bool acceptTaps;

  @override
  State<SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<SceneView> {
  /// Mouse-wheel zoom step for desktop and web.
  static const double _wheelZoomStep = 1.1;

  double _lastScale = 1;

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final game = widget.game;
    game.panBy(details.focalPointDelta.toVector2());
    if (details.scale != _lastScale) {
      game.zoomBy(
        details.scale / _lastScale,
        details.localFocalPoint.toVector2(),
      );
      _lastScale = details.scale;
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final factor = event.scrollDelta.dy < 0
        ? _wheelZoomStep
        : 1 / _wheelZoomStep;
    widget.game.zoomBy(factor, event.localPosition.toVector2());
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _onPointerSignal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: widget.acceptTaps
            ? (details) => widget.game.tapAt(details.localPosition.toVector2())
            : null,
        onScaleStart: (_) => _lastScale = 1,
        onScaleUpdate: _onScaleUpdate,
        child: GameWidget(game: widget.game),
      ),
    );
  }
}
