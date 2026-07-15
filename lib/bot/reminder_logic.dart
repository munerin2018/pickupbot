// =============================================================
// reminder_logic.dart
// 「いま通知を鳴らすべきか」の判定だけを集めたファイル（純粋ロジック）。
// 画面には触れないので、自動テストもしやすくなっています。
// =============================================================

import 'models.dart';

// その曜日に鳴らしてよいか
//   once / daily … 曜日は問わない（true）
//   weekdays     … 月〜金のみ（DateTime.weekday は 月=1〜日=7）
bool matchesDay(RepeatType repeat, DateTime now) {
  switch (repeat) {
    case RepeatType.once:
    case RepeatType.daily:
      return true;
    case RepeatType.weekdays:
      return now.weekday >= DateTime.monday && now.weekday <= DateTime.friday;
  }
}

// いまが「予定の時刻」か（有効・時刻一致・曜日一致）
bool isDueAt(Reminder r, DateTime now) {
  return r.enabled &&
      now.hour == r.hour &&
      now.minute == r.minute &&
      matchesDay(r.repeat, now);
}

// 2つの時刻が「同じ分」か（秒以下は無視）
bool sameMinute(DateTime a, DateTime b) {
  return a.year == b.year &&
      a.month == b.month &&
      a.day == b.day &&
      a.hour == b.hour &&
      a.minute == b.minute;
}

// 実際に鳴らすべきか（予定時刻 かつ その分にはまだ鳴らしていない）
bool shouldFire(Reminder r, DateTime now) {
  if (!isDueAt(r, now)) return false;
  if (r.lastFired != null && sameMinute(r.lastFired!, now)) return false;
  return true;
}
