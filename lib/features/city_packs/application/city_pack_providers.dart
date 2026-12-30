import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/city_pack.dart';
import '../data/content_bundle.dart';
import '../data/pack_library.dart';
import '../data/pack_source.dart';
import '../domain/city_content.dart';
import '../domain/pack_offer.dart';

/// The phone's library and what it held at the start, set in `main`. Without
/// one (in tests, or when the phone's folder cannot be used) the game has
/// the cities it came with.
final packLibraryProvider = Provider<PackLibrary?>((ref) => null);
final firstPacksProvider = Provider<List<CityPack>>((ref) => const []);

final packSourceProvider = Provider<PackSource>((ref) => WebPackSource());

/// Whether a download now costs the player no mobile data.
final freeNetworkProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    try {
      final networks = await Connectivity().checkConnectivity();
      return networks.contains(ConnectivityResult.wifi) ||
          networks.contains(ConnectivityResult.ethernet);
    } on Object {
      // Not known: ask first.
      return false;
    }
  },
);

/// How far the next city is.
enum PackStep {
  /// There is none, or it is not known yet.
  none,

  /// It can be downloaded.
  offered,
  downloading,

  /// The connection broke; it goes on from there when tried again.
  failed,

  /// The phone is full.
  noRoom,

  /// On the phone; it joins the game when the player is back at the map.
  ready,
}

class CityPacks {
  const CityPacks({
    required this.installed,
    this.offer,
    this.step = PackStep.none,
    this.received = 0,
  });

  /// The cities in the game.
  final List<CityPack> installed;

  /// The city [step] is about.
  final PackOffer? offer;
  final PackStep step;

  /// Bytes of [offer] on the phone.
  final int received;

  /// How much of [offer] is there, 0..100.
  int get percent =>
      offer == null ? 0 : (received * 100 / offer!.bytes).floor();

  CityPacks to(PackStep step, {PackOffer? offer, int? received}) => CityPacks(
    installed: installed,
    offer: offer ?? this.offer,
    step: step,
    received: received ?? this.received,
  );
}

final cityPacksProvider = NotifierProvider<CityPacksNotifier, CityPacks>(
  CityPacksNotifier.new,
);

/// Looks for the next city, downloads it and takes it into the game.
class CityPacksNotifier extends Notifier<CityPacks> {
  /// The next city is looked for once this few levels are left. A test build
  /// can look from the start: `--dart-define=NEAR_THE_END=999`.
  static const int nearTheEnd = int.fromEnvironment(
    'NEAR_THE_END',
    defaultValue: 12,
  );

  /// Before a list that did not come is asked for again.
  static const Duration _rest = Duration(minutes: 1);

  bool _found = false;
  bool _updated = false;
  Stopwatch? _sinceLook;

  @override
  CityPacks build() => CityPacks(installed: ref.watch(firstPacksProvider));

  /// Looks for the next city if the player is [near] it, and for better
  /// versions of those here; each once a launch. On a free network the
  /// download starts by itself; otherwise the player is asked.
  Future<void> look({required bool near}) async {
    final library = ref.read(packLibraryProvider);
    final resting = _sinceLook != null && _sinceLook!.elapsed < _rest;
    final done = _found || (_updated && !near);
    if (library == null || done || resting) return;
    _sinceLook = Stopwatch()..start();
    final List<PackOffer> offers;
    final bool free;
    try {
      offers = await ref.read(packSourceProvider).offers();
      free = await ref.read(freeNetworkProvider)();
    } on Object catch (error) {
      debugPrint('No list of cities: $error');
      return;
    }
    if (!ref.mounted) return;
    _found = near;
    final versions = {for (final p in state.installed) p.id: p.version};
    final next = offers.where((o) => !versions.containsKey(o.id)).firstOrNull;
    if (near && next != null) {
      final part = library.partOf(next);
      state = state.to(
        PackStep.offered,
        offer: next,
        received: part.existsSync() ? part.lengthSync() : 0,
      );
      if (free) await download();
      return;
    }
    final newer = offers
        .where((o) => o.version > (versions[o.id] ?? o.version))
        .firstOrNull;
    _updated = _updated || newer == null;
    if (newer != null && free && !_updated) await _update(library, newer);
  }

  /// A better version of a city that is here comes quietly, and is used
  /// from the next start on.
  Future<void> _update(PackLibrary library, PackOffer offer) async {
    _updated = true;
    try {
      await ref
          .read(packSourceProvider)
          .download(offer, library.partOf(offer), onProgress: (_) {});
      await library.install(offer);
    } on Object catch (error) {
      debugPrint('No update of ${offer.id}: $error');
    }
  }

  /// Whether to ask the player now; once for each city.
  bool get shouldAsk {
    final offer = state.offer;
    final library = ref.read(packLibraryProvider);
    return library != null &&
        offer != null &&
        state.step == PackStep.offered &&
        !library.wasAsked(offer);
  }

  Future<void> setAsked() async {
    try {
      await ref.read(packLibraryProvider)?.setAsked(state.offer!);
    } on FileSystemException {
      // Asked again another time.
    }
  }

  /// Downloads the offered city, or goes on with it.
  Future<void> download() async {
    final library = ref.read(packLibraryProvider);
    final offer = state.offer;
    if (library == null || offer == null) return;
    if (state.step
        case PackStep.none || PackStep.downloading || PackStep.ready) {
      return;
    }
    state = state.to(PackStep.downloading);
    try {
      await ref
          .read(packSourceProvider)
          .download(
            offer,
            library.partOf(offer),
            onProgress: (bytes) {
              if (!ref.mounted) return;
              final before = state.percent;
              final now = state.to(PackStep.downloading, received: bytes);
              // The screens hear of whole percents only.
              if (now.percent != before) state = now;
            },
          );
      await library.install(offer);
      if (ref.mounted) state = state.to(PackStep.ready, received: offer.bytes);
    } on FileSystemException catch (error) {
      debugPrint('No room for ${offer.id}: $error');
      if (ref.mounted) state = state.to(PackStep.noRoom);
    } on Object catch (error) {
      debugPrint('Download of ${offer.id} failed: $error');
      if (ref.mounted) state = state.to(PackStep.failed);
    }
  }

  /// Takes the downloaded city into the game. Only at the map: a level being
  /// played must not have its content change under it.
  Future<void> activate() async {
    final library = ref.read(packLibraryProvider);
    if (library == null || state.step != PackStep.ready) return;
    state = state.to(PackStep.none);
    final packs = await library.open();
    if (ref.mounted) state = CityPacks(installed: packs);
  }
}

/// What the downloaded cities add, in the order of the journey.
final cityContentsProvider = Provider<List<CityContent>>(
  (ref) => [
    for (final pack in ref.watch(
      cityPacksProvider.select((packs) => packs.installed),
    ))
      pack.content,
  ],
);

/// Everything the game reads its content from.
final contentBundleProvider = Provider<AssetBundle>(
  (ref) => ContentBundle(
    rootBundle,
    ref.watch(cityPacksProvider.select((packs) => packs.installed)),
  ),
);
