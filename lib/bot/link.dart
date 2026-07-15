// =============================================================
// link.dart
// URLを新しいタブで開くための入口。実行環境で中身を切り替えます。
//   ・Web         … link_web.dart（ブラウザで window.open）
//   ・それ以外/テスト … link_stub.dart（何もしない）
// =============================================================

export 'link_stub.dart' if (dart.library.html) 'link_web.dart';
