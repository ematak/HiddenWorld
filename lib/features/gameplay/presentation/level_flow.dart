import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../journey/application/journey_providers.dart';
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_difficulty.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/domain/level_progress.dart';
import '../../treasure_road/application/treasure_road_providers.dart';
import '../../treasure_road/presentation/chest_opening.dart';
import 'widgets/level_complete_overlay.dart';

/// What finishing, losing and leaving a level of the game brings, whatever
/// is done in it: the save and its gold, the step along the treasure road,
/// the ads, and a glimpse of the next place.
mixin LevelFlow<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Set for a play outside the game's levels: it takes no step along the
  /// treasure road and has no next place.
  bool get isSpecial => false;

  /// The finished level is being left (maybe after an ad).
  bool _leaving = false;

  /// The step along the treasure road this level's finish takes.
  Future<void>? _roadStep;

  /// The chest this finish reached, opened and collected; once.
  Future<void>? _chest;

  /// Opens that chest once the result has been seen.
  Timer? _chestTimer;

  /// How long the result window plays (stars, gold) before a chest the
  /// finish reached opens over it.
  static const Duration _chestDelay = Duration(milliseconds: 3200);

  @override
  void dispose() {
    _chestTimer?.cancel();
    super.dispose();
  }

  /// How hard [level] is, from its place in the game.
  LevelDifficulty difficultyOf(Level level) =>
      ref.read(levelCatalogProvider).value?.difficultyOf(level.id) ??
      LevelDifficulty.normal;

  /// Saves a finish of [level] and pays for it. [stars] is given by plays
  /// that count them their own way.
  Future<LevelReward> finishLevel(
    Level level, {
    required int misses,
    int? stars,
    int score = 0,
    required Duration elapsed,
    required DateTime completedAt,
  }) {
    final number = ref.read(levelCatalogProvider).value?.numberOf(level.id);
    if (number != null) {
      ref.read(interstitialPolicyProvider).recordFinished(number);
    }
    // One step along the treasure road; a chest it reaches opens once the
    // result has been seen.
    _roadStep = ref.read(treasureRoadRepositoryProvider).advance();
    _chestTimer = Timer(_chestDelay, () {
      if (mounted && !_leaving) unawaited(_openReachedChest());
    });
    return ref
        .read(progressRepositoryProvider)
        .recordCompletion(
          level: level,
          misses: misses,
          stars: stars,
          score: score,
          elapsed: elapsed,
          completedAt: completedAt,
          difficulty: difficultyOf(level),
        );
  }

  Future<void> _openReachedChest() => _chest ??= _showReachedChest();

  Future<void> _showReachedChest() async {
    await _roadStep;
    final ready =
        (await ref.read(treasureRoadRepositoryProvider).watch().first).ready;
    if (ready.isEmpty || !mounted) return;
    await showChestOpening(context, chest: ready.first, autoOpen: true);
  }

  /// Leaves a finished level, after a full-screen ad when one is due, and
  /// after the chest the finish reached, if the player leaves before it
  /// opened.
  Future<void> leaveFinished(VoidCallback go) async {
    if (_leaving) return;
    _leaving = true;
    if (!isSpecial) await _openReachedChest();
    final policy = ref.read(interstitialPolicyProvider);
    final now = ref.read(clockProvider)();
    if (!ref.read(adsRemovedProvider) && policy.shouldShow(now)) {
      if (await ref.read(adServiceProvider).showInterstitial()) {
        policy.recordShown(ref.read(clockProvider)());
      }
    }
    if (mounted) go();
  }

  /// Lost and not going on: back to the last chest on the road.
  void fallBack() {
    if (isSpecial) return;
    unawaited(ref.read(treasureRoadRepositoryProvider).fall());
  }

  /// Steps on the treasure road that [fallBack] would lose. For builds.
  int watchRoadAtStake() =>
      isSpecial ? 0 : ref.watch(roadStateProvider).value?.atStake ?? 0;

  /// Shows a rewarded ad; once watched, pays [gold] again for the play of
  /// [level] finished at [completedAt].
  Future<bool> doubleGold(Level level, int gold, DateTime? completedAt) async {
    if (!await ref.read(adServiceProvider).showRewarded()) return false;
    await ref
        .read(progressRepositoryProvider)
        .claimGift(
          Gift(
            reason: LedgerReason.adReward,
            referenceId: 'double:${level.id}@${completedAt?.toIso8601String()}',
            gold: gold,
          ),
          at: ref.read(clockProvider)(),
        );
    return true;
  }

  /// What the end of [level] says about the one after it; null when that
  /// one tells no story, or is not loaded yet. For builds.
  NextStop? watchNextStop(Level level) {
    if (isSpecial) return null;
    final catalog = ref.watch(levelCatalogProvider).value;
    if (catalog?.numberOf(level.id) == null) return null;
    final next = catalog!.levelAfter(level.id);
    if (next == null) return _comingStop(level);
    final after = ref.watch(levelProvider(next.level.id)).value;
    final teaser = after?.story?.teaser;
    if (after == null || teaser == null) return null;
    return (era: after.story?.era, teaser: teaser, scene: after.scene.asset);
  }

  /// After the last level of the journey: what the game will bring next.
  NextStop? _comingStop(Level level) {
    if (level.story == null) return null;
    final journey = ref.watch(journeyProvider).value;
    final map = journey?.homeFor(level.id)?.map;
    if (journey?.coming == null || map == null) return null;
    return (era: 'Yakında', teaser: journey!.coming!, scene: map.picture);
  }
}
