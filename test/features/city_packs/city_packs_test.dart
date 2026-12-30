import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/city_packs/application/city_pack_providers.dart';
import 'package:hidden_world/features/city_packs/data/city_pack.dart';
import 'package:hidden_world/features/city_packs/data/pack_library.dart';
import 'package:hidden_world/features/city_packs/data/pack_source.dart';
import 'package:hidden_world/features/city_packs/domain/pack_offer.dart';
import 'package:hidden_world/features/journey/application/journey_providers.dart';
import 'package:hidden_world/features/level/application/level_providers.dart';
import 'package:hidden_world/features/treasures/application/treasure_providers.dart';

/// A pack as `tool/packs/build_pack.py` makes it: a city with one level.
Uint8List _pack({
  String id = 'efes',
  int version = 1,
  int format = 1,
  String level = 'e1',
  Map<String, List<int>> more = const {},
  int cut = 0,
}) {
  final files = <String, List<int>>{
    'content.json': utf8.encode(
      jsonEncode({
        'levels': [
          {
            'id': level,
            'title': 'Celsus',
            'asset': 'assets/levels/history/level_06.json',
            'kind': 'puzzle',
            'story': {'intro': 'a', 'outro': 'b'},
            'picture': 'packs/$id/p.webp',
          },
        ],
        'place': {
          'title': 'Efes',
          'sign': {
            'marker': [1, 1],
            'middle': [2, 2],
            'road': <Object>[],
          },
          'map': {
            'picture': 'packs/$id/map.jpg',
            'depth': 'packs/$id/depth.png',
            'width': 10,
            'height': 10,
          },
          'landmarks': [
            {
              'title': 'Celsus',
              'era': '2. yüzyıl',
              'marker': [1, 1],
              'middle': [2, 2],
              'road': <Object>[],
              'levels': [level],
            },
          ],
        },
        'treasures': {
          'medallion': {'title': 'M', 'picture': 'x', 'ending': 'son'},
          'treasures': [
            {
              'place': 'Celsus',
              'title': 'Heykel',
              'picture': 'x',
              'about': '',
              'clues': ['ipucu'],
            },
          ],
        },
      }),
    ),
    'packs/$id/p.webp': [1, 2, 3, 4],
    ...more,
  };
  var offset = 0;
  final index = <String, List<int>>{};
  final body = BytesBuilder();
  for (final MapEntry(:key, :value) in files.entries) {
    index[key] = [offset, value.length];
    offset += value.length;
    body.add(value);
  }
  final header = utf8.encode(
    jsonEncode({
      'format': format,
      'id': id,
      'version': version,
      'order': 1,
      'files': index,
    }),
  );
  final length = ByteData(4)..setUint32(0, header.length);
  final all = [
    ...latin1.encode('KEPK'),
    ...length.buffer.asUint8List(),
    ...header,
    ...body.takeBytes(),
  ];
  return Uint8List.fromList(all.sublist(0, all.length - cut));
}

/// A web server for one pack that can break off, forget how to go on, or
/// lie.
class _Server {
  _Server(this.bytes);

  final Uint8List bytes;
  late final HttpServer _http;

  /// Bytes sent before the connection breaks, one for each request.
  final List<int> breaks = [];
  bool ranges = true;
  String? sha;
  int listStatus = 200;
  final List<String?> asked = [];

  Uri get list => Uri.parse('http://127.0.0.1:${_http.port}/packs.json');

  Future<void> start() async {
    _http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _http.listen((request) async {
      final response = request.response;
      if (request.uri.path == '/packs.json') {
        response
          ..statusCode = listStatus
          ..write(
            jsonEncode({
              'packs': [
                {'id': 'future', 'format': 99},
                {
                  'format': 1,
                  'id': 'efes',
                  'title': 'Efes',
                  'version': 1,
                  'order': 1,
                  'url': 'http://127.0.0.1:${_http.port}/efes',
                  'bytes': bytes.length,
                  'sha256': sha ?? '${sha256.convert(bytes)}',
                },
              ],
            }),
          );
        await response.close();
        return;
      }
      final range = request.headers.value('range');
      asked.add(range);
      var from = 0;
      if (range != null && ranges) {
        from = int.parse(range.substring(6, range.length - 1));
        response
          ..statusCode = HttpStatus.partialContent
          ..headers.set(
            'content-range',
            'bytes $from-${bytes.length - 1}/${bytes.length}',
          );
      }
      response.contentLength = bytes.length - from;
      if (breaks.isEmpty) {
        response.add(bytes.sublist(from));
        await response.close();
      } else {
        final socket = await response.detachSocket();
        socket.add(bytes.sublist(from, from + breaks.removeAt(0)));
        await socket.flush();
        socket.destroy();
      }
    });
  }

  Future<void> stop() => _http.close(force: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late PackLibrary library;
  late _Server server;

  setUp(() async {
    // The binding answers every request with 400 otherwise.
    HttpOverrides.global = null;
    folder = await Directory.systemTemp.createTemp('packs');
    library = PackLibrary(folder);
    server = _Server(_pack());
    await server.start();
  });
  tearDown(() async {
    await server.stop();
    await folder.delete(recursive: true);
  });

  ProviderContainer game({bool free = true}) {
    final container = ProviderContainer(
      overrides: [
        packLibraryProvider.overrideWithValue(library),
        packSourceProvider.overrideWithValue(
          WebPackSource(list: server.list, pause: Duration.zero),
        ),
        freeNetworkProvider.overrideWithValue(() async => free),
      ],
    );
    addTearDown(container.dispose);
    container.listen(cityPacksProvider, (_, _) {});
    return container;
  }

  CityPacks state(ProviderContainer game) => game.read(cityPacksProvider);
  CityPacksNotifier packs(ProviderContainer game) =>
      game.read(cityPacksProvider.notifier);
  File file(String name) => File('${folder.path}/$name');

  test('a city comes by itself on Wi-Fi and joins the game', () async {
    final container = game();
    final before = await container.read(levelCatalogProvider.future);
    expect((await container.read(journeyProvider.future)).places[1].map, null);

    await packs(container).look(near: true);
    expect(state(container).step, PackStep.ready);
    // Nothing changes under a level being played.
    expect(state(container).installed, isEmpty);

    await packs(container).activate();
    final catalog = await container.read(levelCatalogProvider.future);
    final last = before.worlds.last.levels.last.id;
    expect(catalog.levelAfter(last)?.level.id, 'e1');
    expect(catalog.numberOf('e1'), before.leftAfter({}) + 1);
    final level = await container.read(levelRepositoryProvider).loadLevel('e1');
    expect(level.scene.asset, 'packs/efes/p.webp');

    final journey = await container.read(journeyProvider.future);
    expect(
      [for (final p in journey.places) p.title],
      ['İstanbul', 'Efes', 'Kapadokya'],
    );
    expect(journey.homeFor('e1')?.title, 'Efes');

    // Its story has a medallion of its own; the first one stays whole.
    final treasures = await container.read(treasuresProvider.future);
    expect(treasures.stories, hasLength(2));
    final find = treasures.findAt('e1', {})!;
    expect(find.sliceCount, 1);
    expect(find.medallion.ending, 'son');

    final bundle = container.read(contentBundleProvider);
    final picture = await bundle.load('packs/efes/p.webp');
    expect(Uint8List.sublistView(picture), [1, 2, 3, 4]);
    expect(
      await bundle.loadString('assets/levels/journey.json'),
      await rootBundle.loadString('assets/levels/journey.json'),
    );
    await expectLater(
      () => bundle.load('packs/efes/no.webp'),
      throwsFlutterError,
    );
  });

  test('without Wi-Fi the player is asked, once', () async {
    final container = game(free: false);
    await packs(container).look(near: true);
    expect(state(container).step, PackStep.offered);
    expect(server.asked, isEmpty);
    expect(packs(container).shouldAsk, isTrue);
    await packs(container).setAsked();
    expect(packs(container).shouldAsk, isFalse);
    await packs(container).download();
    expect(state(container).step, PackStep.ready);
  });

  test('far from the end nothing is offered', () async {
    final container = game();
    await packs(container).look(near: false);
    expect(state(container).step, PackStep.none);
    expect(server.asked, isEmpty);
  });

  test('without a list the game just goes on', () async {
    server.listStatus = 404;
    final container = game();
    await packs(container).look(near: true);
    expect(state(container).step, PackStep.none);
  });

  test('a broken connection goes on where it was', () async {
    server.breaks.addAll([100, 50]);
    final container = game();
    await packs(container).look(near: true);
    expect(state(container).step, PackStep.ready);
    expect(server.asked, [null, 'bytes=100-', 'bytes=150-']);
  });

  test('a connection lost for good can be tried again', () async {
    server.breaks.addAll([100, 0, 0, 0, 0, 0, 0]);
    final container = game();
    await packs(container).look(near: true);
    expect(state(container).step, PackStep.failed);
    expect(state(container).percent, greaterThan(0));
    server.breaks.clear();
    await packs(container).download();
    expect(state(container).step, PackStep.ready);
    expect(server.asked.last, 'bytes=100-');
  });

  test('a server that cannot go on sends all of it again', () async {
    server
      ..breaks.add(100)
      ..ranges = false;
    final container = game();
    await packs(container).look(near: true);
    expect(state(container).step, PackStep.ready);
  });

  test('a file that is not the promised one is thrown away', () async {
    server.sha = '0' * 64;
    final container = game();
    await packs(container).look(near: true);
    expect(state(container).step, PackStep.failed);
    expect(folder.listSync(), isEmpty);
  });

  test('a newer version takes over at the next start', () async {
    await file('efes-1.pack').writeAsBytes(_pack());
    await file('efes-2.pack').writeAsBytes(_pack(version: 2));
    final open = await library.open();
    expect(open.single.version, 2);
    expect(file('efes-1.pack').existsSync(), isFalse);
  });

  test('a broken pack goes, the others stay', () async {
    await file('efes-1.pack').writeAsBytes(_pack(cut: 1));
    await file('side-1.pack').writeAsBytes(_pack(id: 'side', level: 's1'));
    final open = await library.open();
    expect(open.single.id, 'side');
    expect(file('efes-1.pack').existsSync(), isFalse);
  });

  test('a pack cannot replace what is in the game', () async {
    final bad = file('efes-1.pack');
    await bad.writeAsBytes(
      _pack(
        more: {
          'assets/levels/catalog.json': [1],
        },
      ),
    );
    await expectLater(CityPack.open(bad), throwsA(isA<PackFormatException>()));
  });

  test('a city whose levels clash is left out', () async {
    final first = (await game().read(levelCatalogProvider.future))
        .worlds
        .first
        .levels
        .first
        .id;
    await file('efes-1.pack').writeAsBytes(_pack(level: first));
    final open = await library.open();
    final container = ProviderContainer(
      overrides: [firstPacksProvider.overrideWithValue(open)],
    );
    addTearDown(container.dispose);
    final catalog = await container.read(levelCatalogProvider.future);
    expect(catalog.worlds, hasLength(1));
  });

  test('only a safe offer is taken', () {
    Map<String, dynamic> offer(String url, {String id = 'efes'}) => {
      'format': 1,
      'id': id,
      'title': 'Efes',
      'version': 1,
      'url': url,
      'bytes': 3 * 1024 * 1024,
      'sha256': 'a' * 64,
    };
    expect(PackOffer.tryParse(offer('https://a.b/c'))?.size, '3 MB');
    expect(PackOffer.tryParse(offer('http://a.b/c')), isNull);
    expect(PackOffer.tryParse(offer('https://a.b/c', id: '../x')), isNull);
    expect(PackOffer.tryParse('x'), isNull);
  });
}
