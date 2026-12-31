import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../gameplay/application/scene_image_provider.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_catalog.dart';

/// The two pictures of a "Farkı Bul" level: the place with everything in it,
/// and the same with every difference changed.
typedef TwoPictures = ({ui.Image picture, ui.Image changed});

/// Draws them from the search level's own scene and layers and the few parts
/// that differ, so the game need not carry two whole pictures more for every
/// such level. Freed with the level screen.
final differencePicturesProvider = FutureProvider.autoDispose
    .family<TwoPictures, ({Level level, DifferencePictures differences})>((
      ref,
      of,
    ) async {
      final (:level, :differences) = of;
      final scene = ref.watch(sceneImageProvider(level.scene.asset).future);
      final sprites = ref.watch(objectSpritesProvider(level).future);
      final parts = ref.watch(sceneImageProvider(differences.parts).future);
      final place = await _placeOf(level, await scene, await sprites);
      try {
        final cut = await parts;
        final picture = await _withParts(place, cut, differences.cuts, 0);
        ref.onDispose(picture.dispose);
        final changed = await _withParts(
          place,
          cut,
          differences.cuts,
          cut.height / 2,
        );
        ref.onDispose(changed.dispose);
        return (picture: picture, changed: changed);
      } finally {
        place.dispose();
      }
    }, retry: noRetry);

/// The scene with every object of [level] in it.
Future<ui.Image> _placeOf(
  Level level,
  ui.Image scene,
  Map<String, ui.Image> sprites,
) {
  final things = [
    for (final object in [...level.objects, ...level.decor])
      if (object.sprite case final sprite?)
        (sprite: sprite, image: sprites[object.id]!),
  ]..sort((a, b) => a.sprite.layer.compareTo(b.sprite.layer));
  return _drawn(scene, (canvas) {
    for (final (:sprite, :image) in things) {
      // On whole pixels, as they were cut out: nothing gets softer.
      final corner = ui.Offset(
        (sprite.left * scene.width).roundToDouble(),
        (sprite.top * scene.height).roundToDouble(),
      );
      canvas.drawImage(image, corner, ui.Paint());
    }
  });
}

/// [place] with the parts of [cut] in it that begin at [half].
Future<ui.Image> _withParts(
  ui.Image place,
  ui.Image cut,
  List<List<int>> cuts,
  double half,
) => _drawn(place, (canvas) {
  for (final [x, y, width, height, u, v] in cuts) {
    final size = ui.Size(width.toDouble(), height.toDouble());
    canvas.drawImageRect(
      cut,
      ui.Offset(u.toDouble(), v + half) & size,
      ui.Offset(x.toDouble(), y.toDouble()) & size,
      ui.Paint(),
    );
  }
});

/// A new picture: [below], and on it what [draw] draws.
Future<ui.Image> _drawn(
  ui.Image below,
  void Function(ui.Canvas canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawImage(below, ui.Offset.zero, ui.Paint());
  draw(canvas);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(below.width, below.height);
  } finally {
    picture.dispose();
  }
}
