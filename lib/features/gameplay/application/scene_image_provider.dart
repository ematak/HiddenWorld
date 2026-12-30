import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_exceptions.dart';

/// Decoded scene image for an asset path.
///
/// Decoding here, outside Flame, means the game starts with its image ready
/// and tests can supply an image without touching the asset bundle. The
/// image's GPU memory is freed as soon as the level screen closes.
final sceneImageProvider = FutureProvider.autoDispose.family<ui.Image, String>((
  ref,
  asset,
) async {
  final image = await _decode(ref.read(contentBundleProvider), asset);
  ref.onDispose(image.dispose);
  return image;
}, retry: noRetry);

/// Decoded layers of a level's objects, by object id; objects without a
/// layer are absent. Freed with the level screen, like the scene image.
final objectSpritesProvider = FutureProvider.autoDispose
    .family<Map<String, ui.Image>, Level>((ref, level) async {
      final withSprite = [
        for (final object in [...level.objects, ...level.decor])
          if (object.sprite case final sprite?) (object.id, sprite.asset),
      ];
      final bundle = ref.read(contentBundleProvider);
      final images = await Future.wait([
        for (final (_, asset) in withSprite) _decode(bundle, asset),
      ]);
      ref.onDispose(() {
        for (final image in images) {
          image.dispose();
        }
      });
      return {
        for (var i = 0; i < withSprite.length; i++) withSprite[i].$1: images[i],
      };
    }, retry: noRetry);

Future<ui.Image> _decode(AssetBundle bundle, String asset) async {
  final ByteData data;
  try {
    data = await bundle.load(asset);
  } on Object catch (error) {
    throw LevelFormatException(asset, ['image cannot be read: $error']);
  }

  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}
