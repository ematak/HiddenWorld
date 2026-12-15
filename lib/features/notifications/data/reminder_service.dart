import '../domain/reminder_plan.dart';

/// Shows reminders while the game is closed.
abstract interface class ReminderService {
  /// Whether the phone lets the game show notifications now.
  Future<bool> allowed();

  /// Asks the player to let the game show notifications (Android 13 and
  /// later); returns whether it may.
  Future<bool> askPermission();

  /// Replaces whatever was planned with [plan].
  Future<void> replan(List<PlannedReminder> plan);

  /// Takes every planned reminder back.
  Future<void> cancelAll();
}

/// Plans nothing: for tests and platforms without notifications.
class NoReminderService implements ReminderService {
  const NoReminderService();

  /// Nothing to ask for, so the game never asks.
  @override
  Future<bool> allowed() async => true;

  @override
  Future<bool> askPermission() async => true;

  @override
  Future<void> replan(List<PlannedReminder> plan) async {}

  @override
  Future<void> cancelAll() async {}
}
