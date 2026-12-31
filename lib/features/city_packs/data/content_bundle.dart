import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'city_pack.dart';

/// The game's own assets and those of the downloaded cities, as one: a path
/// under `packs/` is read from its city, everything else from the game.
class ContentBundle extends AssetBundle {
  ContentBundle(this._game, this._packs);

  final AssetBundle _game;
  final List<CityPack> _packs;

  CityPack? _packOf(String key) {
    if (!key.startsWith('packs/')) return null;
    for (final pack in _packs) {
      if (pack.has(key)) return pack;
    }
    return null;
  }

  @override
  Future<ByteData> load(String key) {
    final pack = _packOf(key);
    if (pack == null) return _game.load(key);
    return pack.read(key).then(ByteData.sublistView);
  }

  @override
  Future<ui.ImmutableBuffer> loadBuffer(String key) {
    final pack = _packOf(key);
    if (pack == null) return _game.loadBuffer(key);
    return pack.read(key).then(ui.ImmutableBuffer.fromUint8List);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      _packOf(key) == null
      ? _game.loadString(key, cache: cache)
      : super.loadString(key, cache: cache);

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) => _packOf(key) == null
      ? _game.loadStructuredData(key, parser)
      : loadString(key).then(parser);

  // The list of the game's assets, read for every picture shown, comes at
  // once from the game's own cache.
  @override
  Future<T> loadStructuredBinaryData<T>(
    String key,
    FutureOr<T> Function(ByteData data) parser,
  ) => _game.loadStructuredBinaryData(key, parser);

  @override
  void evict(String key) => _game.evict(key);

  @override
  void clear() => _game.clear();
}
