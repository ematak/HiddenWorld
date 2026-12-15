import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reminder_service.dart';

/// Overridden in main with the phone's notifications; nothing in tests.
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => const NoReminderService(),
);

/// Whether the phone lets the game show notifications now. Invalidate it
/// after asking.
final remindersAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(reminderServiceProvider).allowed(),
);
