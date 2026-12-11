import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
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
  final ByteData data;
  try {
    data = await rootBundle.load(asset);
  } on Object catch (error) {
    throw LevelFormatException(asset, ['scene image cannot be read: $error']);
  }

  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  try {
    final frame = await codec.getNextFrame();
    ref.onDispose(frame.image.dispose);
    return frame.image;
  } finally {
    codec.dispose();
  }
}, retry: noRetry);
