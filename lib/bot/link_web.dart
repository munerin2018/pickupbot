// =============================================================
// link_web.dart
// Web版：URLをブラウザの新しいタブで開きます。
// window.open はポップアップブロックで失敗することがあるため、
// 一時的な <a target="_blank"> を作ってクリックする方式にしています
// （ユーザー操作直後のクリックとして扱われ、ブロックされにくい）。
// dart:html はSDK同梱のため外部ライブラリではありません。
// =============================================================

// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

// URLを新しいタブで開く
void openInNewTab(String url) {
  final anchor = html.AnchorElement(href: url)
    ..target = '_blank'
    ..rel = 'noopener noreferrer';
  html.document.body?.append(anchor); // 一時的にDOMへ
  anchor.click(); // クリックして開く
  anchor.remove(); // すぐ片付ける
}
