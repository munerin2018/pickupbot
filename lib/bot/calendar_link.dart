// =============================================================
// calendar_link.dart
// 「予定」からGoogleカレンダーの“予定作成リンク”を作る純粋ロジックです。
// このURLを開くと、内容・日時・繰り返しが入力済みの作成画面が開きます。
// （外部ライブラリ・ログイン不要。一方向＝こちら→カレンダー）
// =============================================================

import 'models.dart';

// 2桁ゼロ埋め
String _two(int n) => n.toString().padLeft(2, '0');

// Googleカレンダーが使う日時形式 "YYYYMMDDTHHMMSS"
String _formatDateTime(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}${_two(d.month)}${_two(d.day)}'
    'T${_two(d.hour)}${_two(d.minute)}00';

// 繰り返し設定に対応する RRULE（once は繰り返しなし＝null）
String? _recurRule(RepeatType repeat) {
  switch (repeat) {
    case RepeatType.once:
      return null;
    case RepeatType.daily:
      return 'RRULE:FREQ=DAILY';
    case RepeatType.weekdays:
      return 'RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR';
  }
}

// 予定からGoogleカレンダーの作成リンクを組み立てる。
//   now … 「今」。予定時刻が今日すでに過ぎていれば翌日を開始日にする。
//   予定の長さは仮に30分とする。
String googleCalendarUrl(Reminder r, DateTime now) {
  var start = DateTime(now.year, now.month, now.day, r.hour, r.minute);
  if (!start.isAfter(now)) {
    start = start.add(const Duration(days: 1)); // 過ぎていたら翌日
  }
  final end = start.add(const Duration(minutes: 30));

  // ※ Uri.https を使うと dates の区切り「/」が %2F に変換され、Google が
  //   うまく解釈できないことがある。そのためクエリは手動で組み立て、
  //   日時の「/」はそのまま残す（日時は数字とTのみで安全）。
  final dates = '${_formatDateTime(start)}/${_formatDateTime(end)}';
  final parts = <String>[
    'action=TEMPLATE',
    'text=${Uri.encodeComponent(r.label)}',
    'dates=$dates',
    'details=${Uri.encodeComponent('お迎えbotから登録')}',
  ];
  final recur = _recurRule(r.repeat);
  if (recur != null) {
    parts.add('recur=${Uri.encodeComponent(recur)}');
  }

  return 'https://calendar.google.com/calendar/render?${parts.join('&')}';
}
