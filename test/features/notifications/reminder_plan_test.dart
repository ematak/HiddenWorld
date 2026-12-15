import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/notifications/domain/reminder_plan.dart';
import 'package:hidden_world/features/notifications/domain/teasers.dart';

void main() {
  List<PlannedReminder> plan(DateTime now, {bool giftTaken = false}) =>
      planReminders(now: now, giftTakenToday: giftTaken);

  test('nothing at night: every reminder is between 10:00 and 19:00', () {
    for (final r in plan(DateTime(2026, 12, 15, 8))) {
      expect(r.at.hour, inInclusiveRange(10, 19));
      expect(r.at.minute, 0);
    }
  });

  test('a morning player gets the whole day, then three busy days', () {
    final reminders = plan(DateTime(2026, 12, 15, 7));
    final today = reminders.where((r) => r.at.day == 15).toList();
    expect(today.map((r) => r.at.hour), [10, 13, 16, 19]);
    expect(today.last.title, giftTitle);
    // Days 0 to 2: four each; days 3 to 6: the gift only.
    expect(reminders, hasLength(3 * 4 + 4));
    expect(
      reminders.where((r) => r.at.day >= 18).every((r) => r.title == giftTitle),
      isTrue,
    );
  });

  test('invitations wait three hours after leaving, the gift one hour', () {
    final reminders = plan(DateTime(2026, 12, 15, 14));
    final today = reminders.where((r) => r.at.day == 15).toList();
    // 16:00 is only two hours away; the gift at 19:00 stays.
    expect(today.map((r) => r.at.hour), [19]);
    expect(today.single.title, giftTitle);
  });

  test('with today\'s gift taken, 19:00 today is an invitation', () {
    final today = plan(
      DateTime(2026, 12, 15, 7),
      giftTaken: true,
    ).where((r) => r.at.day == 15).toList();
    expect(today.last.at.hour, 19);
    expect(today.last.title, teaserTitle);
    expect(today.every((r) => r.title == teaserTitle), isTrue);
  });

  test('nothing past a week', () {
    final now = DateTime(2026, 12, 15, 20);
    for (final r in plan(now)) {
      expect(r.at.difference(now).inDays, lessThan(daysPlanned));
    }
  });

  test('ids are unique and the words change from slot to slot', () {
    final reminders = plan(DateTime(2026, 12, 15, 7));
    expect(reminders.map((r) => r.id).toSet(), hasLength(reminders.length));
    final teased = reminders.where((r) => r.title == teaserTitle);
    expect(teased.map((r) => r.body).toSet(), hasLength(teased.length));
  });

  test('every line is short enough to read at a glance', () {
    for (final line in [...teasers, ...giftLines]) {
      expect(line.length, lessThanOrEqualTo(90), reason: line);
    }
  });

  group('streak reminders', () {
    test('a streak not kept today: a reminder at 18:00 today', () {
      final plan = planStreakReminders(
        now: DateTime(2026, 12, 15, 9),
        streak: 3,
        doneToday: false,
      );
      expect(plan.single.at, DateTime(2026, 12, 15, 18));
      expect(plan.single.title, streakTitle);
      expect(plan.single.body, contains('3 günlük serin'));
    });

    test('kept today: a reminder at 18:00 tomorrow', () {
      final plan = planStreakReminders(
        now: DateTime(2026, 12, 15, 20),
        streak: 4,
        doneToday: true,
      );
      expect(plan.single.at, DateTime(2026, 12, 16, 18));
      expect(plan.single.body, contains('5. güne'));
    });

    test('too late today, or no streak: nothing', () {
      expect(
        planStreakReminders(
          now: DateTime(2026, 12, 15, 17, 30),
          streak: 2,
          doneToday: false,
        ),
        isEmpty,
      );
      expect(
        planStreakReminders(
          now: DateTime(2026, 12, 15, 9),
          streak: 0,
          doneToday: false,
        ),
        isEmpty,
      );
    });

    test('its ids stay apart from the other reminders', () {
      final ids = {
        for (final r in planReminders(
          now: DateTime(2026, 12, 15, 8),
          giftTakenToday: false,
        ))
          r.id,
      };
      for (final done in [false, true]) {
        final streak = planStreakReminders(
          now: DateTime(2026, 12, 15, 8),
          streak: 1,
          doneToday: done,
        );
        expect(ids, isNot(contains(streak.single.id)));
      }
    });
  });
}
