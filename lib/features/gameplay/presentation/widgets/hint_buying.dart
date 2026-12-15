import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/clock_provider.dart';
import '../../../economy/domain/currency.dart';
import '../../../economy/domain/ledger_reason.dart';
import '../../../economy/domain/prices.dart';
import '../../../monetization/application/monetization_providers.dart';
import '../../../monetization/presentation/rewarded_ad_button.dart';
import '../../../monetization/presentation/store_screen.dart';
import '../../../progress/application/progress_providers.dart';
import 'hint_shop.dart';

/// Out of hints: the window with a hint or a pack for gold and a hint for
/// an ad, and the store when the gold is short. Completes with whether the
/// player now has a hint to use, its cost settled.
Future<bool> getHintFromShop(
  BuildContext context,
  WidgetRef ref, {
  required String referenceId,
}) async {
  final wallet = ref.read(progressRepositoryProvider);
  while (true) {
    // Waited for: a play screen does not keep the balance loaded.
    final gold = await wallet.watchBalance(Currency.gold).first;
    if (!context.mounted) return false;
    final choice = await showHintShop(context, gold: gold);
    if (!context.mounted) return false;
    if (choice != HintChoice.store) {
      return _takeHint(context, ref, choice, referenceId);
    }
    // To the store over the play; back here, the window again.
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const StoreScreen(showBack: true),
      ),
    );
    if (!context.mounted) return false;
  }
}

/// A hint held, used; with none, [getHintFromShop].
Future<bool> spendHintOrShop(
  BuildContext context,
  WidgetRef ref, {
  required String referenceId,
}) async {
  final held = await ref
      .read(progressRepositoryProvider)
      .trySpendFreeHint(
        referenceId: referenceId,
        at: ref.read(clockProvider)(),
      );
  if (held) return true;
  if (!context.mounted) return false;
  return getHintFromShop(context, ref, referenceId: referenceId);
}

/// Pays for a hint the way the player chose.
Future<bool> _takeHint(
  BuildContext context,
  WidgetRef ref,
  HintChoice? choice,
  String referenceId,
) async {
  final wallet = ref.read(progressRepositoryProvider);
  final now = ref.read(clockProvider)();
  switch (choice) {
    case HintChoice.single:
      return wallet.trySpendGold(
        Prices.hint,
        reason: LedgerReason.hint,
        referenceId: referenceId,
        at: now,
      );
    case HintChoice.pack:
      // The pack, then one of its hints used at once.
      return await wallet.tryBuyHints(
            Prices.hintPackSize,
            price: Prices.hintPack,
            referenceId: referenceId,
            at: now,
          ) &&
          await wallet.trySpendFreeHint(referenceId: referenceId, at: now);
    case HintChoice.ad:
      final earned = await ref.read(adServiceProvider).showRewarded();
      if (!earned && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text(adUnavailableMessage)));
      }
      return earned;
    case HintChoice.store:
    case null:
      return false;
  }
}
