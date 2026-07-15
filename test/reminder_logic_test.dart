// 通知判定ロジック（reminder_logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:pickupbot/bot/models.dart';
import 'package:pickupbot/bot/reminder_logic.dart';

void main() {
  // 2026-06-22 は月曜、2026-06-21 は日曜
  final monday = DateTime(2026, 6, 22, 17, 0);
  final sunday = DateTime(2026, 6, 21, 17, 0);

  group('曜日判定', () {
    test('毎日は曜日を問わない', () {
      expect(matchesDay(RepeatType.daily, sunday), isTrue);
    });
    test('平日は月曜OK・日曜NG', () {
      expect(matchesDay(RepeatType.weekdays, monday), isTrue);
      expect(matchesDay(RepeatType.weekdays, sunday), isFalse);
    });
  });

  group('予定時刻の判定', () {
    test('時刻が一致し有効なら due', () {
      final r = Reminder(hour: 17, minute: 0, label: 'お迎え');
      expect(isDueAt(r, monday), isTrue);
    });
    test('オフなら due ではない', () {
      final r = Reminder(hour: 17, minute: 0, label: 'お迎え', enabled: false);
      expect(isDueAt(r, monday), isFalse);
    });
    test('時刻がズレていれば due ではない', () {
      final r = Reminder(hour: 18, minute: 0, label: 'お迎え');
      expect(isDueAt(r, monday), isFalse);
    });
  });

  group('発火（重複防止）', () {
    test('同じ分に二度は鳴らさない', () {
      final r = Reminder(hour: 17, minute: 0, label: 'お迎え');
      expect(shouldFire(r, monday), isTrue);
      r.lastFired = monday; // いま鳴らした
      expect(shouldFire(r, monday.add(const Duration(seconds: 30))), isFalse);
    });
    test('次の分になればまた鳴らせる（毎分の例ではないが分が変われば可）', () {
      final r = Reminder(hour: 17, minute: 0, label: 'お迎え');
      r.lastFired = monday;
      // 17:01 は時刻不一致なので due ではない（=鳴らない）
      expect(shouldFire(r, DateTime(2026, 6, 22, 17, 1)), isFalse);
    });
  });
}
