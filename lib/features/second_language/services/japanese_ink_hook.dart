/// 선택적 일본어 필기 인식(ML Kit Digital Ink `ja` 모델) 확장 훅.
///
/// Android/iOS에서 필요 시 바로 연결할 수 있으며, 미지원 환경(데스크톱·웹·테스트)에서는
/// 안전하게 빈 후보 목록을 반환한다.
library;

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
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
        if (!FamilyAccessPolicy.externalAiAndMediaAllowed) return false;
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
      // 칸 구석에 작게 쓴 글자도 같은 크기·가운데 위치로 맞춰 인식률을 높인다.
      final prepared = normalizeJapaneseInkForRecognition(strokes);
      final ink = Ink();
      var timestamp = 0;
      for (final rawStroke in prepared.strokes) {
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
          width: prepared.size.width,
          height: prepared.size.height,
        ),
      );
      final candidates = await recognizer.recognize(ink, context: context);
      if (_disposed) return const [];
      return candidates
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toSet()
          .take(10)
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

/// 인식 전에 필기를 정사각형 쓰기 영역 가운데로 옮기고 크기를 맞춘 결과.
class NormalizedJapaneseInk {
  const NormalizedJapaneseInk({required this.strokes, required this.size});

  final List<List<Offset>> strokes;
  final Size size;
}

/// 필기 전체가 차지한 영역을 기준으로 비율을 유지한 채 [targetSpan] 크기로 맞추고
/// [area] 정사각형 가운데에 놓는다. 가로·세로 비율은 바꾸지 않아
/// 「い」처럼 홀쭉한 글자가 「こ」처럼 보이지 않게 한다.
NormalizedJapaneseInk normalizeJapaneseInkForRecognition(
  List<List<Offset>> strokes, {
  double area = 256,
  double targetSpan = 184,
}) {
  var minX = double.infinity, minY = double.infinity;
  var maxX = -double.infinity, maxY = -double.infinity;
  var any = false;
  for (final s in strokes) {
    for (final p in s) {
      if (!p.dx.isFinite || !p.dy.isFinite) continue;
      any = true;
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }
  }
  final span = any ? (maxX - minX) > (maxY - minY) ? (maxX - minX) : (maxY - minY) : 0.0;
  if (!any || span < 1e-3) {
    return NormalizedJapaneseInk(strokes: strokes, size: Size(area, area));
  }
  final scale = targetSpan / span;
  final cx = (minX + maxX) / 2;
  final cy = (minY + maxY) / 2;
  return NormalizedJapaneseInk(
    strokes: [
      for (final s in strokes)
        [
          for (final p in s)
            Offset(
              area / 2 + (p.dx - cx) * scale,
              area / 2 + (p.dy - cy) * scale,
            ),
        ],
    ],
    size: Size(area, area),
  );
}
