import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hidden_world/features/city_packs/domain/city_content.dart';

/// The later cities as they lie in `cities/`, before `tool/packs/build_pack.py`
/// makes a download of each: their content is checked like the game's own.
final List<CityContent> laterCities = [
  for (final folder in _folders)
    CityContent.fromJson(
      _idOf(folder),
      jsonDecode(File('${folder.path}/content.json').readAsStringSync())
          as Map<String, dynamic>,
    ),
];

final List<Directory> _folders = [
  if (Directory('cities').existsSync())
    for (final entry in Directory('cities').listSync())
      if (entry is Directory && File('${entry.path}/content.json').existsSync())
        entry,
];

String _idOf(Directory folder) =>
    folder.uri.pathSegments.lastWhere((segment) => segment.isNotEmpty);

/// The game's assets, and under `packs/<city>/` the files of that city.
class WholeGameBundle extends AssetBundle {
  static final RegExp _city = RegExp('^packs/([^/]+)/');

  @override
  Future<ByteData> load(String key) async {
    final city = _city.firstMatch(key);
    if (city == null) return rootBundle.load(key);
    final file = File(
      'cities/${city[1]}/files/${key.substring(city[0]!.length)}',
    );
    return ByteData.sublistView(file.readAsBytesSync());
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async => parser(await loadString(key));
}
