import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reminder_service.dart';

/// Overridden in main with the phone's notifications; nothing in tests.
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => const NoReminderService(),
);
