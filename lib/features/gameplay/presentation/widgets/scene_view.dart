import 'dart:ui' as ui;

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
        child: Stack(
          fit: StackFit.expand,
          children: [
            SceneBackdrop(
              image: widget.game.sceneImage,
              mirrored: widget.game.level.scene.mirrored,
            ),
            GameWidget(game: widget.game),
          ],
        ),
      ),
    );
  }
}

/// A blurred, darkened copy of the scene filling the view: it shows in
/// the bands beside a scene that does not reach the screen's sides, so they
/// read as part of the picture rather than empty space.
///
/// The blur is drawn once, into a small image; nothing is blurred per
/// frame, which keeps older phones smooth.
class SceneBackdrop extends StatefulWidget {
  const SceneBackdrop({super.key, required this.image, this.mirrored = false});

  final ui.Image image;
  final bool mirrored;

  @override
  State<SceneBackdrop> createState() => _SceneBackdropState();
}

class _SceneBackdropState extends State<SceneBackdrop> {
  /// Width of the blurred image; its height follows the scene's shape.
  static const double _width = 270;

  /// How soft the copy is, in pixels of that small image.
  static const double _sigma = 7;

  late ui.Image _blurred = _blur(widget.image);

  static ui.Image _blur(ui.Image source) {
    final height = (_width * source.height / source.width).roundToDouble();
    final area = Rect.fromLTWH(0, 0, _width, height);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      // Everything drawn until restore is blurred as one layer.
      ..saveLayer(
        area,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: _sigma,
            sigmaY: _sigma,
            tileMode: TileMode.clamp,
          ),
      )
      ..drawImageRect(
        source,
        Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
        area,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
    // Darker, so the sharp scene stands out against it.
    canvas.drawRect(area, Paint()..color = const Color(0x8C1A0E06));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(_width.toInt(), height.toInt());
    picture.dispose();
    return image;
  }

  @override
  void didUpdateWidget(SceneBackdrop old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) {
      _blurred.dispose();
      _blurred = _blur(widget.image);
    }
  }

  @override
  void dispose() {
    _blurred.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final picture = RawImage(
      image: _blurred,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
    );
    return IgnorePointer(
      child: RepaintBoundary(
        child: widget.mirrored
            ? Transform.flip(flipX: true, child: picture)
            : picture,
      ),
    );
  }
}
