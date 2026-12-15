import 'teasers.dart';

/// One reminder to show at [at], while the game is not open.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  /// Stable within one plan, so a new plan replaces the old one.
  final int id;
  final DateTime at;
  final String title;
  final String body;

  @override
  String toString() => 'PlannedReminder($id, $at, $title)';
}

/// Plans the reminders for a player who leaves the game at [now].
///
/// For the next three days: invitations to play at 10:00, 13:00 and 16:00,
/// and at 19:00 the daily gift (or one more invitation, today, if the gift
/// was already taken). After three days away, only the gift reminder, once
/// a day, for a week; then nothing, the game does not nag forever.
///
/// Nothing at night: the latest reminder is at 19:00. Invitations come no
/// sooner than three hours after the player left, the gift reminder no
/// sooner than one hour.
List<PlannedReminder> planReminders({
  required DateTime now,
  required bool giftTakenToday,
}) {
  final plan = <PlannedReminder>[];
  final today = DateTime(now.year, now.month, now.day);
  for (var day = 0; day < daysPlanned; day++) {
    final date = DateTime(today.year, today.month, today.day + day);
    final serial = _daySerial(date);
    final busyDay = day < busyDays;
    for (var slot = 0; slot < _hours.length; slot++) {
      final isGiftSlot = slot == _hours.length - 1;
      if (!busyDay && !isGiftSlot) continue;
      final at = DateTime(date.year, date.month, date.day, _hours[slot]);
      final gift = isGiftSlot && !(day == 0 && giftTakenToday);
      final wait = gift ? const Duration(hours: 1) : const Duration(hours: 3);
      if (at.isBefore(now.add(wait))) continue;
      final pick = serial * _hours.length + slot;
      plan.add(
        PlannedReminder(
          id: day * 10 + slot,
          at: at,
          title: gift ? giftTitle : teaserTitle,
          body: gift
              ? giftLines[pick % giftLines.length]
              : teasers[pick % teasers.length],
        ),
      );
    }
  }
  return plan;
}

/// Days ahead that get reminders at all.
const int daysPlanned = 7;

/// Days ahead with invitations to play, not only the gift reminder.
const int busyDays = 3;

/// The hours of the day's reminders; the last one is the gift's.
const List<int> _hours = [10, 13, 16, 19];

/// Counts days, so that each day picks other lines.
int _daySerial(DateTime date) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(2026)).inDays;

/// The hour of the streak reminder: before the evening gift reminder, early
/// enough to play the daily puzzle.
const int streakHour = 18;

/// Ids of the streak reminders, apart from [planReminders]' ids.
const int _streakTodayId = 100;
const int _streakTomorrowId = 101;

/// Keeps a streak of daily puzzles going. [streak] counts the days in a
/// row so far, today included if [doneToday].
///
/// Not done today, with a streak: today at [streakHour], that the streak
/// ends tonight. Done today: tomorrow at [streakHour], that it can grow.
/// No streak, nothing; and like the rest, not sooner than an hour after
/// the player left.
List<PlannedReminder> planStreakReminders({
  required DateTime now,
  required int streak,
  required bool doneToday,
}) {
  if (streak <= 0) return const [];
  final day = doneToday ? 1 : 0;
  final at = DateTime(now.year, now.month, now.day + day, streakHour);
  if (at.isBefore(now.add(const Duration(hours: 1)))) return const [];
  return [
    PlannedReminder(
      id: doneToday ? _streakTomorrowId : _streakTodayId,
      at: at,
      title: streakTitle,
      body: doneToday
          ? '$streak gün üst üste! Bugünkü Günün Bulmacası ile serini '
                '${streak + 1}. güne taşı.'
          : '$streak günlük serin bu gece bitmesin: Günün Bulmacası seni '
                'bekliyor.',
    ),
  ];
}
