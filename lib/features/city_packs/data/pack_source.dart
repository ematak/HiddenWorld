import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/pack_offer.dart';

/// Where cities are downloaded from.
abstract interface class PackSource {
  /// The cities there are, in the order of the journey.
  Future<List<PackOffer>> offers();

  /// Downloads [offer] into [part], going on after what it already holds.
  /// [onProgress] gets the bytes there so far.
  Future<void> download(
    PackOffer offer,
    File part, {
    required void Function(int bytes) onProgress,
  });
}

/// Cities on a plain web server: a list, and a file for each city, wherever
/// the list says it is.
class WebPackSource implements PackSource {
  WebPackSource({
    Uri? list,
    this.patience = const Duration(seconds: 30),
    this.pause = const Duration(seconds: 2),
  }) : list = list ?? Uri.parse(_list);

  static const String _list = String.fromEnvironment(
    'PACK_LIST',
    defaultValue: 'https://ematak.github.io/kayip-eser/packs.json',
  );

  final Uri list;

  /// How long the server may be silent.
  final Duration patience;

  /// Before a broken connection is tried again; longer each time.
  final Duration pause;

  /// Broken connections in a row, without a byte more, before giving up.
  static const int _tries = 4;

  HttpClient _client() => HttpClient()..connectionTimeout = patience;

  @override
  Future<List<PackOffer>> offers() async {
    final client = _client();
    try {
      final request = await client.getUrl(list).timeout(patience);
      final response = await request.close().timeout(patience);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('status ${response.statusCode}', uri: list);
      }
      final text = await utf8.decodeStream(response).timeout(patience);
      final json = jsonDecode(text) as Map<String, dynamic>;
      return [
        for (final raw in json['packs'] as List)
          // Plain http only from a list that is itself on a test server.
          ?PackOffer.tryParse(raw, plainHttp: list.scheme == 'http'),
      ];
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> download(
    PackOffer offer,
    File part, {
    required void Function(int bytes) onProgress,
  }) async {
    final client = _client();
    try {
      var failures = 0;
      while (true) {
        final before = await part.exists() ? await part.length() : 0;
        try {
          if (await _goOn(client, offer, part, onProgress)) return;
          throw HttpException('ended early', uri: offer.url);
        } on FileSystemException {
          // No room, most likely: trying again would not help.
          rethrow;
        } on Exception {
          final now = await part.exists() ? await part.length() : 0;
          failures = now > before ? 1 : failures + 1;
          if (failures >= _tries) rethrow;
          await Future<void>.delayed(pause * failures);
        }
      }
    } finally {
      client.close(force: true);
    }
  }

  /// One connection's worth; whether the file is whole then.
  Future<bool> _goOn(
    HttpClient client,
    PackOffer offer,
    File part,
    void Function(int bytes) onProgress,
  ) async {
    var have = await part.exists() ? await part.length() : 0;
    if (have == offer.bytes) return true;
    if (have > offer.bytes) {
      await part.delete();
      have = 0;
    }
    final request = await client.getUrl(offer.url).timeout(patience);
    if (have > 0) {
      request.headers.set(HttpHeaders.rangeHeader, 'bytes=$have-');
    }
    final response = await request.close().timeout(patience);
    final goesOn =
        response.statusCode == HttpStatus.partialContent &&
        (response.headers
                .value(HttpHeaders.contentRangeHeader)
                ?.startsWith('bytes $have-') ??
            false);
    if (!goesOn && response.statusCode != HttpStatus.ok) {
      // What is there does not fit the server's file: from the start.
      if (have > 0) await part.delete();
      throw HttpException('status ${response.statusCode}', uri: offer.url);
    }
    if (!goesOn) have = 0;
    final file = await part.open(
      mode: goesOn ? FileMode.append : FileMode.write,
    );
    try {
      await for (final chunk in response.timeout(patience)) {
        if (have + chunk.length > offer.bytes) {
          throw HttpException('longer than promised', uri: offer.url);
        }
        await file.writeFrom(chunk);
        have += chunk.length;
        onProgress(have);
      }
    } finally {
      await file.close();
    }
    return have == offer.bytes;
  }
}
