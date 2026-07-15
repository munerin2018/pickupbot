// GoogleカレンダーURL生成（calendar_link.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:pickupbot/bot/calendar_link.dart';
import 'package:pickupbot/bot/models.dart';

void main() {
  // 基準時刻：2026-06-24（水）10:00
  final now = DateTime(2026, 6, 24, 10, 0);

  test('基本のURL（毎日）', () {
    final r = Reminder(hour: 17, minute: 0, label: 'お迎え', repeat: RepeatType.daily);
    final uri = Uri.parse(googleCalendarUrl(r, now));

    expect(uri.host, 'calendar.google.com');
    expect(uri.path, '/calendar/render');
    expect(uri.queryParameters['action'], 'TEMPLATE');
    expect(uri.queryParameters['text'], 'お迎え');
    expect(uri.queryParameters['dates'], '20260624T170000/20260624T173000');
    expect(uri.queryParameters['recur'], 'RRULE:FREQ=DAILY');
  });

  test('平日は BYDAY で月〜金', () {
    final r = Reminder(
        hour: 8, minute: 30, label: '登校', repeat: RepeatType.weekdays);
    final uri = Uri.parse(googleCalendarUrl(r, now));
    expect(uri.queryParameters['recur'], 'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR');
  });

  test('一回は繰り返しなし', () {
    final r = Reminder(hour: 17, minute: 0, label: '通院', repeat: RepeatType.once);
    final uri = Uri.parse(googleCalendarUrl(r, now));
    expect(uri.queryParameters.containsKey('recur'), isFalse);
  });

  test('時刻が過ぎていたら翌日になる', () {
    // 09:00 は now(10:00) より前 → 翌日 2026-06-25 になる
    final r = Reminder(hour: 9, minute: 0, label: 'お迎え', repeat: RepeatType.once);
    final uri = Uri.parse(googleCalendarUrl(r, now));
    expect(uri.queryParameters['dates'], '20260625T090000/20260625T093000');
  });
}
