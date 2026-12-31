import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/providers/clock_provider.dart';
import '../../city_packs/application/city_pack_providers.dart';
import '../../economy/domain/gifts.dart';
import '../../economy/domain/ledger_reason.dart';
import '../../journey/application/journey_providers.dart';
import '../../journey/domain/journey.dart' show openAllLevels;
import '../../level/application/level_providers.dart';
import '../../level/domain/level.dart';
import '../../level/domain/level_catalog.dart';
import '../../level/domain/level_difficulty.dart';
import '../../monetization/application/monetization_providers.dart';
import '../../progress/application/progress_providers.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/domain/level_progress.dart';
import '../../treasure_road/application/treasure_road_providers.dart';
import '../../treasure_road/presentation/chest_opening.dart';
import '../../treasures/application/treasure_providers.dart';
import '../../treasures/domain/treasure.dart';
import '../../treasures/presentation/treasure_find_cards.dart';
import 'widgets/level_complete_overlay.dart';

/// What finishing, losing and leaving a level of the game brings, whatever
/// is done in it: the save and its gold, the step along the treasure road,
/// the ads, and a glimpse of the next place.
mixin LevelFlow<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Set for a play outside the game's levels: it takes no step along the
  /// treasure road and has no next place.
  bool get isSpecial => false;

  /// The piece of a treasure this finish gave; set before its reward is
  /// known.
  TreasureFind? treasureFind;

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
  void initState() {
    super.initState();
    // Loaded by the time the level ends.
    if (!isSpecial) ref.read(treasuresProvider);
  }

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
    final save = ref.read(progressRepositoryProvider);
    final difficulty = difficultyOf(level);
    Future<LevelReward> record() => save.recordCompletion(
      level: level,
      misses: misses,
      stars: stars,
      elapsed: elapsed,
      completedAt: completedAt,
      difficulty: difficulty,
    );
    final treasures = ref.read(treasuresProvider).value;
    if (treasures?.of(level.id) == null) return record();
    return _recordWithPiece(treasures!, level, save, record, completedAt);
  }

  /// Saves the finish, then sees what piece it gave; the last one of a
  /// treasure pays its prize.
  Future<LevelReward> _recordWithPiece(
    Treasures treasures,
    Level level,
    ProgressRepository save,
    Future<LevelReward> Function() record,
    DateTime at,
  ) async {
    // Read afresh: the provider may rest while a level covers the map.
    final before = (await save.watchProgress().first).keys.toSet();
    final reward = await record();
    var find = treasures.findAt(level.id, before);
    if (find != null && find.completesTreasure) {
      final prize = find.treasure.prize(reward.gold);
      if (await save.claimGift(prize, at: at)) find = find.paid(prize);
    }
    if (mounted) setState(() => treasureFind = find);
    return reward;
  }

  /// Heads the opening card of a place's last level, until it is finished.
  /// For builds.
  Widget? watchFinaleBanner(Level level) {
    if (isSpecial) return null;
    final treasure = ref.watch(treasuresProvider).value?.of(level.id);
    final finished = ref.watch(levelProgressProvider).value?.keys.toSet();
    if (treasure == null || finished == null) return null;
    if (!treasure.isFinale(level.id) || finished.contains(level.id)) {
      return null;
    }
    return FinaleBanner(
      treasure: treasure,
      pieces: treasure.piecesAmong(finished),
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

  /// The level that comes after [level]: the one behind it, or where the
  /// player has got to, when an old one was played again. Null once all are
  /// finished. For builds.
  LevelEntry? _watchFollowing(Level level) {
    final catalog = ref.watch(levelCatalogProvider).value;
    if (isSpecial || catalog?.numberOf(level.id) == null) return null;
    final after = catalog!.levelAfter(level.id)?.level;
    final finished = ref.watch(levelProgressProvider).value ?? const {};
    if (openAllLevels || after == null || !finished.containsKey(after.id)) {
      return after;
    }
    // The rest of its own city comes before another one.
    final done = {...finished.keys, level.id};
    final city = ref.watch(journeyProvider).value?.homeFor(level.id);
    final here = city?.nextLevel(done);
    return (here == null ? null : catalog.levelById(here)) ??
        catalog.nextToPlay(done)?.level;
  }

  /// Opens the level after the finished [level]; null if there is none. For
  /// builds.
  VoidCallback? watchNextLevel(Level level) {
    final next = _watchFollowing(level);
    if (next == null) return null;
    return () => leaveFinished(() => context.go(AppRoutes.level(next.id)));
  }

  /// What the end of [level] says about the one after it; null when that
  /// one tells no story, or is not loaded yet. For builds.
  NextStop? watchNextStop(Level level) {
    if (isSpecial) return null;
    final catalog = ref.watch(levelCatalogProvider).value;
    if (catalog?.numberOf(level.id) == null) return null;
    final next = _watchFollowing(level);
    if (next == null) return _comingStop(level);
    final after = ref.watch(levelProvider(next.id)).value;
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
    final packs = ref.watch(cityPacksProvider);
    if (packs.step != PackStep.none) {
      return (
        era: packs.offer!.title,
        teaser: packs.step == PackStep.ready
            ? 'Yeni şehir hazır! Haritaya dön, yolculuk sürüyor.'
            : 'Yeni bir şehir seni bekliyor! Haritadan indir, yolculuk sürsün.',
        scene: map.picture,
      );
    }
    return (era: 'Yakında', teaser: journey!.coming!, scene: map.picture);
  }
}
