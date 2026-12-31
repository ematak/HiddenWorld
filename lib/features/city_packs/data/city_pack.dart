import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../domain/city_content.dart';
import '../domain/pack_offer.dart';

/// A pack file that is not one, or not whole.
class PackFormatException implements Exception {
  const PackFormatException(this.message);

  final String message;

  @override
  String toString() => 'PackFormatException: $message';
}

/// One downloaded city: its levels, map and pictures in a single file, read
/// where they lie, never unpacked.
///
/// The file is made by `tool/packs/build_pack.py`: "KEPK", the length of the
/// header in four bytes (big-endian), the header as JSON, then the contents
/// one after another. The header gives each one's place, counted from the
/// end of the header.
class CityPack {
  CityPack._(
    this._file,
    this.id,
    this.version,
    this.order,
    this._start,
    this._places,
  );

  static const String _magic = 'KEPK';

  /// Larger than any real header; a broken length must not fill the memory.
  static const int _longestHeader = 8 * 1024 * 1024;

  /// Reads the header of [file] and checks that all it promises is there.
  static Future<CityPack> open(File file) async {
    final reader = await file.open();
    try {
      final length = await reader.length();
      final head = await reader.read(8);
      if (head.length < 8 || latin1.decode(head.sublist(0, 4)) != _magic) {
        throw const PackFormatException('not a city pack');
      }
      final size = ByteData.sublistView(head).getUint32(4);
      final start = 8 + size;
      if (size > _longestHeader || start > length) {
        throw const PackFormatException('broken header');
      }
      final header = jsonDecode(
        utf8.decode(await reader.read(size)),
      ) as Map<String, dynamic>;
      if (header['format'] != PackOffer.packFormat) {
        throw PackFormatException('format ${header['format']}');
      }
      final id = header['id'] as String;
      final places = <String, (int, int)>{};
      for (final MapEntry(key: name, :value)
          in (header['files'] as Map<String, dynamic>).entries) {
        final [offset as int, bytes as int] = value as List;
        if (offset < 0 || bytes < 0 || start + offset + bytes > length) {
          throw PackFormatException('"$name" is cut off');
        }
        // A pack adds to the game; it can never replace what is in it.
        if (name != contentFile && !name.startsWith('packs/$id/')) {
          throw PackFormatException('"$name" is not of this pack');
        }
        places[name] = (offset, bytes);
      }
      if (!places.containsKey(contentFile)) {
        throw const PackFormatException('no content');
      }
      final pack = CityPack._(
        file,
        id,
        header['version'] as int,
        header['order'] as int,
        start,
        places,
      );
      pack.content = CityContent.fromJson(
        id,
        jsonDecode(utf8.decode(await pack.read(contentFile)))
            as Map<String, dynamic>,
      );
      return pack;
    } on PackFormatException {
      rethrow;
    } on FileSystemException {
      rethrow;
    } on Object catch (error) {
      // FormatException or TypeError from a wrong header.
      throw PackFormatException('$error');
    } finally {
      await reader.close();
    }
  }

  /// What the city adds to the game: levels, its place on the map, its
  /// treasures.
  static const String contentFile = 'content.json';

  final File _file;
  final String id;
  final int version;

  /// Cities follow each other by this.
  final int order;
  final int _start;
  final Map<String, (int, int)> _places;

  late final CityContent content;

  bool has(String name) => _places.containsKey(name);

  Future<Uint8List> read(String name) async {
    final (offset, bytes) = _places[name]!;
    final reader = await _file.open();
    try {
      await reader.setPosition(_start + offset);
      final data = await reader.read(bytes);
      if (data.length != bytes) {
        throw PackFormatException('"$name" is cut off');
      }
      return data;
    } finally {
      await reader.close();
    }
  }
}
