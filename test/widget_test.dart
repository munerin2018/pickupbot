// 画面が表示されることを確認する簡単なテストです。
// （1秒タイマーを使うので、最後に別画面へ差し替えてタイマーを止めます）

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pickupbot/main.dart';

void main() {
  testWidgets('タイトルと初期の予定が表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const PickupBotApp());
    await tester.pump();

    expect(find.text('お迎えbot'), findsOneWidget);
    expect(find.text('追加'), findsOneWidget);
    // 初期予定（保育園お迎え・平日）の「平日」は一意に出るはず
    expect(find.text('平日'), findsOneWidget);

    // 後片付け：HomeScreen を破棄して周期タイマーを止める
    await tester.pumpWidget(const SizedBox());
  });
}
