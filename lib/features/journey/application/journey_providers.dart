import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../domain/journey.dart';

/// The game's cities and landmarks. Override it in tests.
final journeyProvider = FutureProvider<Journey>((ref) async {
  final cities = ref.watch(cityContentsProvider);
  final raw = await rootBundle.loadString('assets/levels/journey.json');
  return Journey.fromJson(
    jsonDecode(raw) as Map<String, dynamic>,
    cities: [for (final city in cities) city.place],
  );
}, retry: noRetry);

/// A map's pictures, ready to draw.
class MapArt {
  MapArt({
    required this.picture,
    required this.depth,
    this.noise,
    this.program,
    this._nearness,
  });

  final ui.Image picture;
  final ui.Image depth;

  /// The patterns for waves and clouds.
  final ui.Image? noise;

  /// Null where the device cannot run it: the map is then a still picture.
  final ui.FragmentProgram? program;

  /// The pixels of [depth].
  final ByteData? _nearness;

  double get aspect => picture.height / picture.width;

  /// How near the map's [point] is, 0..1.
  double nearnessAt(Offset point) {
    final pixels = _nearness;
    if (pixels == null) return 0.45;
    final x = (point.dx * depth.width).floor().clamp(0, depth.width - 1);
    final y = (point.dy * depth.height).floor().clamp(0, depth.height - 1);
    return pixels.getUint8((y * depth.width + x) * 4) / 255;
  }

  void dispose() {
    picture.dispose();
    depth.dispose();
    noise?.dispose();
  }
}

/// Freed when the map closes.
final mapArtProvider = FutureProvider.autoDispose.family<MapArt, CityMap>((
  ref,
  map,
) async {
  final bundle = ref.read(contentBundleProvider);
  final (picture, depth, noise, program) = await (
    _decode(bundle, map.picture),
    _decode(bundle, map.depth),
    _decode(bundle, 'assets/images/maps/noise.png'),
    _program(),
  ).wait;
  final art = MapArt(
    picture: picture,
    depth: depth,
    noise: noise,
    program: program,
    nearness: await depth.toByteData(),
  );
  ref.onDispose(art.dispose);
  return art;
}, retry: noRetry);

Future<ui.FragmentProgram?> _program() async {
  try {
    return await ui.FragmentProgram.fromAsset('assets/shaders/relief_map.frag');
  } on Object {
    return null;
  }
}

Future<ui.Image> _decode(AssetBundle bundle, String asset) async {
  final data = await bundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}
