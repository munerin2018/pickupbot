// =============================================================
// home_screen.dart
// お迎えbotのメイン画面。
//   ・現在時刻の表示（1秒ごとに更新）
//   ・予定（時刻・内容・繰り返し）の追加／オンオフ／削除
//   ・予定の時刻になったらアプリ内で通知（履歴＋音＋バナー）
// 判定ロジックは reminder_logic.dart に分けています。
//
// ※ ブラウザのプッシュ通知は使わず「アプリを開いている間」に鳴らします。
// =============================================================

import 'dart:async';

import 'package:flutter/material.dart';

import 'beep.dart' as beep;
import 'calendar_link.dart';
import 'link.dart' as link;
import 'models.dart';
import 'reminder_logic.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  // 予定（最初に例を1件入れておく）
  final List<Reminder> _reminders = [
    Reminder(hour: 17, minute: 0, label: '保育園お迎え', repeat: RepeatType.weekdays),
  ];

  // 通知の履歴（新しいものが上）
  final List<String> _history = [];

  // 追加フォームの入力状態
  TimeOfDay _picked = TimeOfDay.now();
  final TextEditingController _label = TextEditingController();
  RepeatType _repeat = RepeatType.daily;

  // いま鳴っているアラーム（なければ null）と、繰り返し再生用タイマー
  Reminder? _ringing;
  Timer? _ringTimer;

  @override
  void initState() {
    super.initState();
    // 1秒ごとに時刻を更新し、予定をチェックする
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ringTimer?.cancel();
    _label.dispose();
    super.dispose();
  }

  // 毎秒の処理
  void _tick() {
    final now = DateTime.now();
    setState(() => _now = now);

    for (final r in _reminders) {
      if (shouldFire(r, now)) {
        _fire(r, now);
      }
    }
  }

  // 通知を鳴らす
  void _fire(Reminder r, DateTime now) {
    r.lastFired = now;
    if (r.repeat == RepeatType.once) {
      r.enabled = false; // 一回だけならオフにする
    }

    final message = '🔔 ${r.timeText}　${r.label} の時間です';
    setState(() => _history.insert(0, message));

    _startRinging(r); // 「停止」を押すまで鳴らし続ける
  }

  // アラームを鳴らし始める（止めるまで繰り返す）
  void _startRinging(Reminder r) {
    if (_ringing != null) return; // すでに鳴っているなら重ねない
    setState(() => _ringing = r);
    beep.playBeep();
    _ringTimer?.cancel();
    _ringTimer = Timer.periodic(
      const Duration(milliseconds: 700),
      (_) => beep.playBeep(),
    );
  }

  // 鳴っているアラームを止める
  void _stopRinging() {
    _ringTimer?.cancel();
    _ringTimer = null;
    setState(() => _ringing = null);
  }

  // 時刻を選ぶ
  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _picked);
    if (picked != null) setState(() => _picked = picked);
  }

  // 予定を追加。alsoCalendar=true なら、追加と同時に
  // Googleカレンダーの作成画面も開く（＝追加したものをカレンダーにも登録）。
  void _addReminder({bool alsoCalendar = false}) {
    beep.unlockAudio(); // 操作のタイミングで音声を有効化しておく
    final label = _label.text.trim();
    final reminder = Reminder(
      hour: _picked.hour,
      minute: _picked.minute,
      label: label.isEmpty ? 'お迎え' : label,
      repeat: _repeat,
    );
    _reminders.add(reminder);
    _label.clear();
    setState(() {});

    if (alsoCalendar) {
      link.openInNewTab(googleCalendarUrl(reminder, DateTime.now()));
    }
  }

  void _deleteReminder(int index) {
    setState(() => _reminders.removeAt(index));
  }

  void _clearHistory() {
    setState(_history.clear);
  }

  // ===========================================================
  // 画面
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('お迎えbot'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: '音をテスト',
            onPressed: () {
              beep.unlockAudio();
              beep.playBeep();
            },
            icon: const Icon(Icons.volume_up),
          ),
          IconButton(
            tooltip: '履歴を消す',
            onPressed: _history.isEmpty ? null : _clearHistory,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_ringing != null) _buildRingingBanner(),
          _buildClock(),
          _buildAddForm(),
          const Divider(height: 1),
          Expanded(child: _buildReminderList()),
          const Divider(height: 1),
          Expanded(child: _buildHistory()),
        ],
      ),
    );
  }

  // 鳴っている間だけ出る「停止」バナー
  Widget _buildRingingBanner() {
    final r = _ringing!;
    return Container(
      width: double.infinity,
      color: Colors.red,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(Icons.alarm, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${r.timeText}　${r.label} の時間です！',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _stopRinging,
            icon: const Icon(Icons.stop),
            label: const Text('停止'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  // 現在時刻
  Widget _buildClock() {
    final hh = _now.hour.toString().padLeft(2, '0');
    final mm = _now.minute.toString().padLeft(2, '0');
    final ss = _now.second.toString().padLeft(2, '0');
    const week = ['月', '火', '水', '木', '金', '土', '日'];
    return Container(
      width: double.infinity,
      color: Colors.deepOrange.shade50,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text('$hh:$mm:$ss',
              style: const TextStyle(
                  fontSize: 40, fontWeight: FontWeight.bold)),
          Text('${_now.month}月${_now.day}日（${week[_now.weekday - 1]}）',
              style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  // 追加フォーム
  Widget _buildAddForm() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: _pickTime,
            icon: const Icon(Icons.schedule),
            label: Text(
              '${_picked.hour.toString().padLeft(2, '0')}:'
              '${_picked.minute.toString().padLeft(2, '0')}',
            ),
          ),
          SizedBox(
            width: 150,
            child: TextField(
              controller: _label,
              decoration: const InputDecoration(
                labelText: '内容',
                hintText: '保育園お迎え',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          DropdownButton<RepeatType>(
            value: _repeat,
            onChanged: (v) {
              if (v != null) setState(() => _repeat = v);
            },
            items: [
              for (final t in RepeatType.values)
                DropdownMenuItem(value: t, child: Text(repeatLabel(t))),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => _addReminder(),
            icon: const Icon(Icons.add_alarm),
            label: const Text('追加'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => _addReminder(alsoCalendar: true),
            icon: const Icon(Icons.event),
            label: const Text('追加＋カレンダー'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.indigo),
          ),
        ],
      ),
    );
  }

  // 予定の一覧
  Widget _buildReminderList() {
    if (_reminders.isEmpty) {
      return const Center(
        child: Text('予定がありません。上で時刻を設定して追加してください',
            style: TextStyle(color: Colors.black54)),
      );
    }
    return ListView.separated(
      itemCount: _reminders.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final r = _reminders[i];
        return ListTile(
          leading: Text(r.timeText,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          title: Text(r.label),
          subtitle: Text(repeatLabel(r.repeat)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Googleカレンダーに追加',
                icon: const Icon(Icons.event, color: Colors.indigo),
                onPressed: () =>
                    link.openInNewTab(googleCalendarUrl(r, DateTime.now())),
              ),
              Switch(
                value: r.enabled,
                activeColor: Colors.deepOrange,
                onChanged: (v) => setState(() => r.enabled = v),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () => _deleteReminder(i),
              ),
            ],
          ),
        );
      },
    );
  }

  // 通知履歴
  Widget _buildHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text('通知履歴', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: _history.isEmpty
              ? const Center(
                  child: Text('まだ通知はありません',
                      style: TextStyle(color: Colors.black45)))
              : ListView.builder(
                  itemCount: _history.length,
                  itemBuilder: (context, i) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.notifications_active,
                        color: Colors.deepOrange),
                    title: Text(_history[i]),
                  ),
                ),
        ),
      ],
    );
  }
}
