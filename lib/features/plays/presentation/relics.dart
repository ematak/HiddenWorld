import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../gameplay/application/scene_image_provider.dart';

/// The old things on the tiles, by the names of their pictures.
const Map<String, String> relics = {
  'iznik_plate': 'İznik tabağı',
  'copper_ewer': 'Bakır ibrik',
  'gold_coin': 'Bizans altını',
  'astrolabe': 'Usturlap',
  'amphora': 'Amfora',
  'mosque_lamp': 'Cam kandil',
  'iron_key': 'Demir anahtar',
  'turban_jewel': 'Zümrüt sorguç',
  'sealed_scroll': 'Mühürlü ferman',
  'brass_bell': 'Pirinç çan',
  'pearl_box': 'Sedef kutu',
  'coffee_pot': 'Bakır cezve',
  'marble_capital': 'Mermer sütun başlığı',
  'leather_book': 'Deri ciltli kitap',
  'hourglass': 'Kum saati',
  'medusa': 'Medusa madalyonu',
  'fez': 'Fes',
  'coffee_cup': 'Kahve fincanı',
  'oud': 'Ut',
  'dagger': 'Hançer',
  'prayer_beads': 'Kehribar tespih',
  'carpet': 'Halı',
  'gold_crown': 'Bizans tacı',
  'telescope': 'Dürbün',
  'dove_mosaic': 'Güvercin mozaiği',
  'galley': 'Kadırga',
  'hand_mirror': 'Gümüş ayna',
  'inkwell': 'Hokka ve tüy kalem',
  'star_tile': 'Yıldız çini',
  'glass_lantern': 'Cam fener',
  'glass_bottle': 'Gülsuyu şişesi',
  'helmet': 'Miğfer',
};

/// The pictures of the tile game, ready to draw.
typedef RelicArt = ({
  ui.Image chest,
  ui.Image shelf,
  Map<String, ui.Image> pictures,
});

/// Decoded once for a game, freed with it.
final relicArtProvider = FutureProvider.autoDispose<RelicArt>((ref) async {
  const folder = 'assets/images/plays';
  final images = await Future.wait([
    ref.watch(sceneImageProvider('$folder/chest.webp').future),
    ref.watch(sceneImageProvider('$folder/shelf.webp').future),
    for (final kind in relics.keys)
      ref.watch(sceneImageProvider('$folder/$kind.webp').future),
  ]);
  return (
    chest: images[0],
    shelf: images[1],
    pictures: Map.fromIterables(relics.keys, images.skip(2)),
  );
}, retry: noRetry);
