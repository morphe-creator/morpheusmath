/// 선택적 일본어 필기 인식(ML Kit Digital Ink `ja` 모델) 확장 훅.
///
/// Android/iOS에서 필요 시 바로 연결할 수 있으며, 미지원 환경(데스크톱·웹·테스트)에서는
/// 안전하게 빈 후보 목록을 반환한다.
library;

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';

abstract interface class JapaneseInkRecognizer {
  bool get isSupported;
  Future<List<String>> recognizeCandidates(
    List<List<Offset>> strokes,
    Size canvasSize,
  );
  Future<void> dispose();
}

/// ML Kit `ja` 모델 기반 구현.
class MlKitJapaneseInkRecognizer implements JapaneseInkRecognizer {
  static const _languageCode = 'ja';
  final _modelManager = DigitalInkRecognizerModelManager();
  DigitalInkRecognizer? _recognizer;
  Future<bool>? _preparing;
  bool _disposed = false;

  @override
  bool get isSupported => !_disposed && digitalInkSupported;

  Future<bool> _ensureReady() async {
    if (!isSupported) return false;
    if (_recognizer != null) return true;
    final existing = _preparing;
    if (existing != null) return existing;
    final scheduled = _prepareModel();
    _preparing = scheduled;
    try {
      return await scheduled;
    } finally {
      if (identical(_preparing, scheduled)) _preparing = null;
    }
  }

  Future<bool> _prepareModel() async {
    try {
      var downloaded = await _modelManager.isModelDownloaded(_languageCode);
      if (_disposed) return false;
      if (!downloaded) {
        downloaded = await _modelManager.downloadModel(_languageCode);
      }
      if (!downloaded || _disposed) return false;
      _recognizer ??= DigitalInkRecognizer(languageCode: _languageCode);
      return true;
    } catch (e) {
      debugPrint('MlKitJapaneseInkRecognizer._ensureReady: $e');
      return false;
    }
  }

  @override
  Future<List<String>> recognizeCandidates(
    List<List<Offset>> strokes,
    Size canvasSize,
  ) async {
    if (strokes.every((s) => s.length < 2) ||
        !canvasSize.width.isFinite ||
        !canvasSize.height.isFinite ||
        canvasSize.isEmpty ||
        !await _ensureReady()) {
      return const [];
    }
    final recognizer = _recognizer;
    if (recognizer == null || _disposed) return const [];
    try {
      final ink = Ink();
      var timestamp = 0;
      for (final rawStroke in strokes) {
        if (rawStroke.length < 2 ||
            rawStroke.any((p) => !p.dx.isFinite || !p.dy.isFinite)) {
          continue;
        }
        final stroke = Stroke();
        for (final pt in rawStroke) {
          stroke.points.add(StrokePoint(x: pt.dx, y: pt.dy, t: timestamp));
          timestamp += 15;
        }
        ink.strokes.add(stroke);
        timestamp += 60;
      }
      if (ink.strokes.isEmpty) return const [];
      final context = DigitalInkRecognitionContext(
        writingArea: WritingArea(
          width: canvasSize.width,
          height: canvasSize.height,
        ),
      );
      final candidates = await recognizer.recognize(ink, context: context);
      if (_disposed) return const [];
      return candidates
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toSet()
          .take(5)
          .toList(growable: false);
    } catch (e) {
      debugPrint('MlKitJapaneseInkRecognizer.recognizeCandidates: $e');
      return const [];
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    final recognizer = _recognizer;
    _recognizer = null;
    try {
      await recognizer?.close();
    } catch (_) {}
  }
}
