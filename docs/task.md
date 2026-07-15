## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `pickupbot`）
* 通知判定ロジック（時刻・曜日・繰り返し・重複防止：純粋ロジック）
* メイン画面（現在時刻・予定の追加/オンオフ/削除・通知履歴）
* 通知発火（実際に音が鳴る・止めるまで鳴り続けるアラーム式＋停止バナー＋履歴）
* 音はWebの音声機能で自作WAVを再生（条件付きインポートでテストも通る）
* 繰り返し（毎日／平日／一回）対応
* Googleカレンダー連携（方式A：予定作成リンクを新タブで開く・繰り返しも反映）
* `flutter analyze` クリア / テスト合格（widget＋ロジック＋カレンダーURL）/ Webビルド成功

## 作業中

* 動作確認・調整（通知の見え方など）

## 未着手

### Phase 4: ブラッシュアップ
* [ ] ブラウザのプッシュ通知（要 flutter_local_notifications 等。導入は要相談）
* [ ] Googleカレンダーとの双方向同期（OAuth・APIキー・ライブラリが必要。要相談）
* [ ] 設定の保存（端末に残す：要 shared_preferences 等。要相談）
* [ ] 曜日の個別選択（月・水・金 など）
* [ ] 予定の編集（現状は削除＋追加）
* [ ] Web版としての最適化

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 制限: 通知は「アプリ（タブ）を開いている間」に鳴ります。OSプッシュ通知や
  保存は外部ライブラリが必要なため未対応（課題）。
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/bot/models.dart` … 予定（Reminder）・繰り返し種別
  * `lib/bot/reminder_logic.dart` … 通知すべきかの判定（純粋ロジック）
  * `lib/bot/home_screen.dart` … メイン画面（時計・追加・履歴・タイマー）
* テスト:
  * `test/widget_test.dart` … 画面表示
  * `test/reminder_logic_test.dart` … 通知判定
