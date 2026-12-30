import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/retry_policies.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../../journey/application/journey_providers.dart';
import '../domain/treasure.dart';

/// The treasures of the story. What is found of them follows from the
/// finished levels, so nothing more is saved.
final treasuresProvider = FutureProvider<Treasures>((ref) async {
  final cities = ref.watch(cityContentsProvider);
  final journey = await ref.watch(journeyProvider.future);
  final raw = await rootBundle.loadString('assets/levels/treasures.json');
  return Treasures.fromJson([
    jsonDecode(raw) as Map<String, dynamic>,
    for (final city in cities) ?city.treasures,
  ], journey);
}, retry: noRetry);
