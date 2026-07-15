// =============================================================
// models.dart
// お迎えbotで使う「データの形」をまとめます。
// 通知すべきかの判定は reminder_logic.dart、画面は home_screen.dart。
// =============================================================

// 繰り返しの種類
enum RepeatType {
  once, // 一回だけ（鳴ったらオフ）
  daily, // 毎日
  weekdays, // 平日（月〜金）
}

// 繰り返しの表示名
String repeatLabel(RepeatType t) {
  switch (t) {
    case RepeatType.once:
      return '一回';
    case RepeatType.daily:
      return '毎日';
    case RepeatType.weekdays:
      return '平日';
  }
}

// お迎えの予定（リマインダー）1件。
//   hour / minute … 知らせる時刻
//   label         … 内容（例: 保育園お迎え）
//   repeat        … 繰り返し方
//   enabled       … 有効か（オフなら鳴らない）
//   lastFired     … 最後に鳴った時刻（同じ分に二度鳴らさないため）
class Reminder {
  int hour;
  int minute;
  String label;
  RepeatType repeat;
  bool enabled;
  DateTime? lastFired;

  Reminder({
    required this.hour,
    required this.minute,
    required this.label,
    this.repeat = RepeatType.daily,
    this.enabled = true,
    this.lastFired,
  });

  // "07:05" のような時刻文字列
  String get timeText =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
