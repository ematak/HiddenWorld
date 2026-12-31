import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/pack_offer.dart';
import 'city_pack.dart';

/// The downloaded cities on the phone.
class PackLibrary {
  PackLibrary(this.folder);

  /// The library in the game's own folder. It is kept out of the phone's
  /// backup: the cities can be downloaded again, and their size would keep
  /// the player's progress from being backed up. On Android the rules in
  /// `res/xml` do that.
  static Future<PackLibrary> onPhone() async {
    final support = await getApplicationSupportDirectory();
    final folder = Directory('${support.path}/packs');
    await folder.create(recursive: true);
    if (Platform.isIOS) {
      try {
        await _files.invokeMethod<void>('excludeFromBackup', folder.path);
      } on Object catch (error) {
        debugPrint('Packs stay in the backup: $error');
      }
    }
    return PackLibrary(folder);
  }

  static const MethodChannel _files = MethodChannel('kayip_eser/files');

  final Directory folder;

  static final RegExp _name = RegExp(r'^([a-z0-9_]+)-(\d+)\.pack$');

  String _path(PackOffer offer) =>
      '${folder.path}/${offer.id}-${offer.version}';

  /// Where [offer] is gathered until it is whole.
  File partOf(PackOffer offer) => File('${_path(offer)}.part');

  File _asked(PackOffer offer) => File('${folder.path}/${offer.id}.asked');

  /// Whether the player was asked once already to download the city.
  bool wasAsked(PackOffer offer) => _asked(offer).existsSync();

  Future<void> setAsked(PackOffer offer) => _asked(offer).create();

  /// The newest good pack of every city, in the order of the journey. Older
  /// ones make room; a broken one goes, to be downloaded again.
  Future<List<CityPack>> open() async {
    final files = <(int, File)>[
      await for (final entry in folder.list())
        if (entry is File)
          if (_name.firstMatch(entry.uri.pathSegments.last) case final match?)
            (int.parse(match[2]!), entry),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    final packs = <String, CityPack>{};
    for (final (_, file) in files) {
      try {
        final pack = await CityPack.open(file);
        if (packs.containsKey(pack.id)) {
          await file.delete();
        } else {
          packs[pack.id] = pack;
        }
      } on PackFormatException catch (error) {
        debugPrint('${file.path}: $error');
        await file.delete();
      }
    }
    return packs.values.toList()..sort((a, b) => a.order.compareTo(b.order));
  }

  /// Takes the finished download of [offer] in, if it is what was promised;
  /// otherwise it is thrown away.
  Future<void> install(PackOffer offer) async {
    final part = partOf(offer);
    final path = part.path;
    // Off the main thread: the city is large.
    final sum = await Isolate.run(
      () async => '${await sha256.bind(File(path).openRead()).first}',
    );
    if (sum != offer.sha256) {
      await part.delete();
      throw PackFormatException('checksum of ${offer.id} is wrong');
    }
    final pack = await CityPack.open(part);
    if (pack.id != offer.id || pack.version != offer.version) {
      await part.delete();
      throw PackFormatException('${offer.id} is another pack');
    }
    await part.rename('${_path(offer)}.pack');
    // Halves of other versions are of no use any more.
    await for (final entry in folder.list()) {
      final name = entry.uri.pathSegments.last;
      if (entry is File &&
          name.startsWith('${offer.id}-') &&
          name.endsWith('.part')) {
        await entry.delete();
      }
    }
  }
}
