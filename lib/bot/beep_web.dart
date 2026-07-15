// =============================================================
// beep_web.dart
// Web版の音実装。短い「ピッ」というビープ音（WAV）をコード内で生成し、
// ブラウザの <audio>（dart:html の AudioElement）で再生します。
// 音声ファイルも外部ライブラリも使いません（dart:html はSDK同梱）。
//
// このファイルはWebビルドのときだけ使われるため、
// 「Web専用ライブラリ」系の警告はこのファイル内で抑制しています。
// =============================================================

// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:html' as html;
import 'dart:math';
import 'dart:typed_data';

// ビープ音（WAV）を data URI にしたもの（最初の利用時に1回だけ生成）
final String _beepDataUri =
    'data:audio/wav;base64,${base64Encode(_buildBeepWav())}';

// 再生用の音要素（使い回す）
html.AudioElement? _audio;

html.AudioElement _element() => _audio ??= html.AudioElement(_beepDataUri);

// 音声を有効化する（ユーザー操作のタイミングで一度読み込んでおく）
void unlockAudio() {
  _element().load();
}

// ビープ音を1回鳴らす（頭から再生し直す）
void playBeep() {
  final audio = _element();
  audio.currentTime = 0;
  audio.play();
}

// -------------------------------------------------------------
// 短いビープ音のWAVデータ（16bit・モノラル）を作る
// -------------------------------------------------------------
Uint8List _buildBeepWav() {
  const sampleRate = 8000; // サンプリングレート
  const freq = 880; // 音の高さ(Hz)
  const durationMs = 200; // 長さ(ms)
  const amplitude = 9000; // 音量（16bitの範囲内）

  final numSamples = (sampleRate * durationMs / 1000).round();
  final dataSize = numSamples * 2; // 16bit = 2byte/サンプル
  final bytes = ByteData(44 + dataSize);

  // 文字列を書き込む小さなヘルパー
  void writeStr(int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      bytes.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  // WAVヘッダ
  writeStr(0, 'RIFF');
  bytes.setUint32(4, 36 + dataSize, Endian.little);
  writeStr(8, 'WAVE');
  writeStr(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little); // fmtチャンクの長さ
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, 1, Endian.little); // モノラル
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little); // バイトレート
  bytes.setUint16(32, 2, Endian.little); // ブロックサイズ
  bytes.setUint16(34, 16, Endian.little); // ビット深度
  writeStr(36, 'data');
  bytes.setUint32(40, dataSize, Endian.little);

  // 波形（矩形波）を書き込む
  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    final value = sin(2 * pi * freq * t) >= 0 ? amplitude : -amplitude;
    bytes.setInt16(44 + i * 2, value, Endian.little);
  }

  return bytes.buffer.asUint8List();
}
