import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../gameplay/application/scene_image_provider.dart';
import '../../level/application/level_providers.dart';

/// The pictures of the tile game, ready to draw: [pictures] are the things
/// on the tiles, and [names] what they are called, both by asset path. The
/// tiles lie as [board] says.
typedef RelicArt = ({
  ui.Image chest,
  ui.Image shelf,
  Map<String, ui.Image> pictures,
  Map<String, String> names,
  int board,
});

/// The art of the tile level with the given id, which has tiles of its own.
/// Decoded once for a game, freed with it.
final relicArtProvider = FutureProvider.autoDispose.family<RelicArt, String>((
  ref,
  levelId,
) async {
  final catalog = await ref.watch(levelCatalogProvider.future);
  return _load(
    ref,
    catalog.levelById(levelId)!.tiles!,
    catalog.turnOf(levelId),
  );
}, retry: noRetry);

/// Kinds of tiles in a game.
const int _kinds = 32;

/// The art of a game with tiles from all the tile levels, mixed by the given
/// number, on another board each time.
final mixedRelicArtProvider = FutureProvider.autoDispose.family<RelicArt, int>((
  ref,
  mix,
) async {
  final catalog = await ref.watch(levelCatalogProvider.future);
  // One of each name: two different keys would look like a pair.
  final byName = {
    for (final world in catalog.worlds)
      for (final level in world.levels)
        for (final MapEntry(key: picture, value: name)
            in (level.tiles ?? const {}).entries)
          name: picture,
  };
  final names = byName.keys.toList()..shuffle(math.Random(mix));
  return _load(ref, {
    for (final name in names.take(_kinds)) byName[name]!: name,
  }, mix);
}, retry: noRetry);

Future<RelicArt> _load(Ref ref, Map<String, String> names, int board) async {
  const folder = 'assets/images/plays';
  final images = await Future.wait([
    ref.watch(sceneImageProvider('$folder/chest.webp').future),
    ref.watch(sceneImageProvider('$folder/shelf.webp').future),
    for (final picture in names.keys)
      ref.watch(sceneImageProvider(picture).future),
  ]);
  return (
    chest: images[0],
    shelf: images[1],
    pictures: Map.fromIterables(names.keys, images.skip(2)),
    names: names,
    board: board,
  );
}
