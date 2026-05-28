import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart';

bool get digitalInkSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// ML Kit digital ink — 숫자·기호 위주 정답 인식용.
class DigitalInkService {
  DigitalInkService._();

  static final DigitalInkService instance = DigitalInkService._();

  static const _languageCode = 'en-US';

  final _modelManager = DigitalInkRecognizerModelManager();
  DigitalInkRecognizer? _recognizer;
  Future<void>? _prepareFuture;

  Future<void> ensureReady() {
    if (!digitalInkSupported) {
      return Future.value();
    }
    return _prepareFuture ??= _prepare();
  }

  Future<void> _prepare() async {
    if (!await _modelManager.isModelDownloaded(_languageCode)) {
      await _modelManager.downloadModel(_languageCode, isWifiRequired: false);
    }
    _recognizer ??= DigitalInkRecognizer(languageCode: _languageCode);
  }

  Future<String?> recognize({
    required Ink ink,
    double? writingWidth,
    double? writingHeight,
  }) async {
    if (!digitalInkSupported || ink.strokes.isEmpty) return null;
    await ensureReady();
    final recognizer = _recognizer;
    if (recognizer == null) return null;

    DigitalInkRecognitionContext? context;
    if (writingWidth != null &&
        writingHeight != null &&
        writingWidth > 0 &&
        writingHeight > 0) {
      context = DigitalInkRecognitionContext(
        writingArea: WritingArea(
          width: writingWidth,
          height: writingHeight,
        ),
      );
    }

    final candidates = await recognizer.recognize(ink, context: context);
    if (candidates.isEmpty) return null;
    return normalizeInkRecognition(candidates.first.text);
  }

  Future<void> dispose() async {
    await _recognizer?.close();
    _recognizer = null;
    _prepareFuture = null;
  }
}

String normalizeInkRecognition(String raw) {
  var text = raw.trim().replaceAll(' ', '');
  const replacements = {
    '×': 'x',
    '÷': '/',
    '−': '-',
    '–': '-',
    '—': '-',
    '√': '√',
    'O': '0',
    'o': '0',
    'l': '1',
    'I': '1',
    'S': '5',
    's': '5',
  };
  for (final entry in replacements.entries) {
    text = text.replaceAll(entry.key, entry.value);
  }

  final buffer = StringBuffer();
  for (final codeUnit in text.runes) {
    final char = String.fromCharCode(codeUnit);
    if (RegExp(r'[\d.\-/R√^x]', caseSensitive: false).hasMatch(char)) {
      buffer.write(char == 'r' ? 'R' : char);
    }
  }
  return buffer.toString();
}

Ink buildInkFromStrokes(List<List<Offset>> strokes) {
  final ink = Ink();
  var elapsed = 0;
  for (final points in strokes) {
    if (points.isEmpty) continue;
    final stroke = Stroke();
    for (final point in points) {
      stroke.points.add(
        StrokePoint(x: point.dx, y: point.dy, t: elapsed),
      );
      elapsed += 16;
    }
    ink.strokes.add(stroke);
  }
  return ink;
}
