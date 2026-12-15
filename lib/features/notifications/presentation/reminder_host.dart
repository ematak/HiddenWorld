import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/clock_provider.dart';
import '../../economy/domain/gifts.dart';
import '../../mini_games/domain/mini_games.dart';
import '../../progress/application/progress_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/domain/app_settings.dart';
import '../application/reminder_providers.dart';
import '../domain/reminder_plan.dart';
import '../domain/teasers.dart';

/// A test build can see reminders at once: built with
/// `--dart-define=REMINDER_DEMO=true`, leaving the game also plans one
/// invitation a minute later and the gift reminder two minutes later.
const _demo = bool.fromEnvironment('REMINDER_DEMO');

/// Sits above every screen: no reminders while the game is open, a fresh
/// plan of them each time the player leaves it.
class ReminderHost extends ConsumerStatefulWidget {
  const ReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderHost> createState() => _ReminderHostState();
}

class _ReminderHostState extends ConsumerState<ReminderHost> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final service = ref.read(reminderServiceProvider);
    unawaited(service.cancelAll());
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_replan()),
      onShow: () => unawaited(service.cancelAll()),
    );
  }

  Future<void> _replan() async {
    final service = ref.read(reminderServiceProvider);
    final settings =
        ref.read(settingsStreamProvider).value ?? const AppSettings();
    if (!settings.reminders) {
      await service.cancelAll();
      return;
    }
    final now = ref.read(clockProvider)();
    final wallet = ref.read(progressRepositoryProvider);
    final giftTaken = await wallet.watchGiftClaimed(Gift.daily(now)).first;
    final games = await MiniGamesStatus.load(wallet, now);
    await service.replan([
      if (_demo) ...[
        PlannedReminder(
          id: 900,
          at: now.add(const Duration(minutes: 1)),
          title: teaserTitle,
          body: teasers.first,
        ),
        PlannedReminder(
          id: 901,
          at: now.add(const Duration(minutes: 2)),
          title: giftTitle,
          body: giftLines.first,
        ),
      ],
      ...planReminders(now: now, giftTakenToday: giftTaken),
      ...planStreakReminders(
        now: now,
        streak: games.streak,
        doneToday: games.dailyDone,
      ),
    ]);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
