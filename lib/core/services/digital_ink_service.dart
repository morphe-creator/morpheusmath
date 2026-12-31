import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart';

bool get digitalInkSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// 필기 인식 후처리 모드
enum InkRecognitionMode {
  /// 수학 답안 — 숫자·기호 우선 (O→0 등)
  math,

  /// 영어 단어 — 알파벳만 허용 (0→o 등 숫자→문자 보정)
  letters,

  /// 한글 낱말. ML Kit 한국어(ko) 모델.
  korean,
}

/// ML Kit digital ink — 숫자·문자(변수)·기호 모두 인식 지원 (en-US model + relaxed normalize)
/// handwriting input now supports full numbers, letters, symbols for expressions.
class DigitalInkService {
  DigitalInkService._();

  static final DigitalInkService instance = DigitalInkService._();

  static const _languageCode = 'en-US';
  static const _koreanLanguageCode = 'ko';

  final _modelManager = DigitalInkRecognizerModelManager();
  DigitalInkRecognizer? _recognizer;
  DigitalInkRecognizer? _koreanRecognizer;
  Future<void>? _prepareFuture;
  Future<void>? _koreanPrepareFuture;
  String? _lastError;

  /// 개발·지원 시 필기 모델 준비 실패 원인을 확인하기 위한 상태입니다.
  String? get lastError => _lastError;
  bool get isReady => _recognizer != null;

  Future<void> ensureReady() {
    if (!digitalInkSupported) {
      return Future.value();
    }
    return _prepareFuture ??= _prepare().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      // 실패한 Future를 캐시하지 않고 다음 호출에서 다시 시도합니다.
      // 화면 진입 시 unawaited로 호출되므로 예외를 다시 던지면 앱 로그에
      // 처리되지 않은 비동기 예외가 남고, 사용자는 원인을 알 수 없습니다.
      _prepareFuture = null;
      _lastError = error.toString();
      debugPrint('DigitalInkService: prepare failed: $error');
    });
  }

  Future<void> _prepare() async {
    _lastError = null;
    final downloaded = await _modelManager.isModelDownloaded(_languageCode);
    debugPrint(
      'DigitalInkService: model=$_languageCode downloaded=$downloaded',
    );
    if (!downloaded) {
      if (!FamilyAccessPolicy.externalAiAndMediaAllowed) throw StateError('Offline ink model is not installed');
      debugPrint('DigitalInkService: downloading model=$_languageCode');
      final ok = await _modelManager.downloadModel(
        _languageCode,
        isWifiRequired: false,
      );
      if (!ok && !await _modelManager.isModelDownloaded(_languageCode)) {
        throw StateError('디지털 잉크 모델 다운로드가 완료되지 않았습니다.');
      }
    }
    _recognizer ??= DigitalInkRecognizer(languageCode: _languageCode);
    debugPrint('DigitalInkService: ready model=$_languageCode');
  }

  /// 국어 어휘 필기. 수학용 en-US 모델과 인식기를 나누어 둔다.
  Future<void> ensureKoreanReady() {
    if (!digitalInkSupported) return Future.value();
    return _koreanPrepareFuture ??= _prepareKorean().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _koreanPrepareFuture = null;
      _lastError = error.toString();
      debugPrint('DigitalInkService: korean prepare failed: $error');
    });
  }

  Future<void> _prepareKorean() async {
    _lastError = null;
    final downloaded = await _modelManager.isModelDownloaded(
      _koreanLanguageCode,
    );
    if (!downloaded) {
      if (!FamilyAccessPolicy.externalAiAndMediaAllowed) throw StateError('Offline ink model is not installed');
      final ok = await _modelManager.downloadModel(
        _koreanLanguageCode,
        isWifiRequired: false,
      );
      if (!ok && !await _modelManager.isModelDownloaded(_koreanLanguageCode)) {
        throw StateError('한국어 디지털 잉크 모델 다운로드가 완료되지 않았습니다.');
      }
    }
    _koreanRecognizer ??= DigitalInkRecognizer(
      languageCode: _koreanLanguageCode,
    );
  }

  Future<String?> recognize({
    required Ink ink,
    double? writingWidth,
    double? writingHeight,
    InkRecognitionMode mode = InkRecognitionMode.math,
  }) async {
    if (!digitalInkSupported || ink.strokes.isEmpty) return null;
    if (mode == InkRecognitionMode.korean) {
      return _recognizeKorean(
        ink: ink,
        writingWidth: writingWidth,
        writingHeight: writingHeight,
      );
    }
    await ensureReady();
    final recognizer = _recognizer;
    if (recognizer == null) {
      debugPrint(
        'DigitalInkService: recognize skipped; model not ready: $_lastError',
      );
      return null;
    }

    try {
      final candidates = await recognizer.recognize(
        ink,
        context: _writingContext(writingWidth, writingHeight),
      );
      if (candidates.isEmpty) return null;
      return normalizeInkRecognition(candidates.first.text, mode: mode);
    } catch (error) {
      debugPrint('DigitalInkService: recognize failed: $error');
      return null;
    }
  }

  /// 상위 인식 후보를 정규화해 중복 없이 반환한다.
  /// 첫 항목은 비어 있지 않다면 [recognize]와 같은 문자열이다.
  Future<List<String>> recognizeCandidates({
    required Ink ink,
    double? writingWidth,
    double? writingHeight,
    InkRecognitionMode mode = InkRecognitionMode.math,
    int maxCandidates = 10,
  }) async {
    if (!digitalInkSupported || ink.strokes.isEmpty) return const [];
    if (mode == InkRecognitionMode.korean) {
      return _recognizeKoreanCandidates(
        ink: ink,
        writingWidth: writingWidth,
        writingHeight: writingHeight,
        maxCandidates: maxCandidates,
      );
    }
    await ensureReady();
    final recognizer = _recognizer;
    if (recognizer == null) return const [];
    try {
      final candidates = await recognizer.recognize(
        ink,
        context: _writingContext(writingWidth, writingHeight),
      );
      return _uniqueNormalized(candidates, mode, maxCandidates);
    } catch (error) {
      debugPrint('DigitalInkService: recognizeCandidates failed: $error');
      return const [];
    }
  }

  Future<List<String>> _recognizeKoreanCandidates({
    required Ink ink,
    double? writingWidth,
    double? writingHeight,
    int maxCandidates = 10,
  }) async {
    await ensureKoreanReady();
    final recognizer = _koreanRecognizer;
    if (recognizer == null) return const [];
    try {
      final candidates = await recognizer.recognize(
        ink,
        context: _writingContext(writingWidth, writingHeight),
      );
      return _uniqueNormalized(
        candidates,
        InkRecognitionMode.korean,
        maxCandidates,
      );
    } catch (error) {
      debugPrint(
        'DigitalInkService: recognizeKoreanCandidates failed: $error',
      );
      return const [];
    }
  }

  List<String> _uniqueNormalized(
    List<RecognitionCandidate> candidates,
    InkRecognitionMode mode,
    int maxCandidates,
  ) {
    final out = <String>[];
    final seen = <String>{};
    for (final candidate in candidates) {
      if (out.length >= maxCandidates) break;
      final text = normalizeInkRecognition(candidate.text, mode: mode);
      if (text.isEmpty) continue;
      final key = text.toLowerCase();
      if (seen.add(key)) out.add(text);
    }
    return out;
  }

  Future<String?> _recognizeKorean({
    required Ink ink,
    double? writingWidth,
    double? writingHeight,
  }) async {
    await ensureKoreanReady();
    final recognizer = _koreanRecognizer;
    if (recognizer == null) return null;
    try {
      final candidates = await recognizer.recognize(
        ink,
        context: _writingContext(writingWidth, writingHeight),
      );
      if (candidates.isEmpty) return null;
      return normalizeInkRecognition(
        candidates.first.text,
        mode: InkRecognitionMode.korean,
      );
    } catch (error) {
      debugPrint('DigitalInkService: korean recognize failed: $error');
      return null;
    }
  }

  DigitalInkRecognitionContext? _writingContext(
    double? writingWidth,
    double? writingHeight,
  ) {
    if (writingWidth == null ||
        writingHeight == null ||
        writingWidth <= 0 ||
        writingHeight <= 0) {
      return null;
    }
    return DigitalInkRecognitionContext(
      writingArea: WritingArea(width: writingWidth, height: writingHeight),
    );
  }

  Future<void> dispose() async {
    await _recognizer?.close();
    await _koreanRecognizer?.close();
    _recognizer = null;
    _koreanRecognizer = null;
    _prepareFuture = null;
    _koreanPrepareFuture = null;
  }
}

/// 필기·채점 공통: 다양한 마이너스/대시 문자를 ASCII `-` 로 통일
String normalizeMathMinusChars(String raw) {
  return raw
      .replaceAll('−', '-') // U+2212 minus
      .replaceAll('–', '-') // en dash
      .replaceAll('—', '-') // em dash
      .replaceAll('－', '-') // fullwidth
      .replaceAll('﹣', '-')
      .replaceAll('‐', '-') // hyphen
      .replaceAll('‑', '-') // non-breaking hyphen
      .replaceAll('‒', '-') // figure dash
      .replaceAll('¯', '-') // sometimes misread bar
      .replaceAll('˗', '-');
}

String normalizeInkRecognition(
  String raw, {
  InkRecognitionMode mode = InkRecognitionMode.math,
}) {
  if (mode == InkRecognitionMode.korean) {
    return _normalizeKoreanInkRecognition(raw);
  }
  if (mode == InkRecognitionMode.letters) {
    return _normalizeLettersInkRecognition(raw);
  }

  var text = raw.trim().replaceAll(' ', '');
  text = normalizeMathMinusChars(text);
  const replacements = {
    '×': '*',
    '÷': '/',
    '√': '√',
    'O': '0',
    'o': '0',
    // 단독 l/I 는 1 이지만, 선행 부호 자리의 오인식은 아래에서 보정
    'S': '5',
    's': '5',
  };
  for (final entry in replacements.entries) {
    text = text.replaceAll(entry.key, entry.value);
  }

  // support text "sqrt" -> symbol
  text = text
      .replaceAll('sqrt', '√')
      .replaceAll('Sqrt', '√')
      .replaceAll('SQRT', '√');

  // 선행 부호 오인식: t, _, ~, l, I 가 숫자 앞에 오면 마이너스로
  text = text.replaceFirstMapped(RegExp(r'^[tT_~lI](?=\d)'), (_) => '-');
  // 선행 1이 사실 마이너스인 경우: "1 3" 이 아니라 "13" 으로 붙는 문제는
  // 분리 불가. "l3" → 위에서 -3.

  // now allow numbers, letters (variables), and common math symbols
  final buffer = StringBuffer();
  for (final codeUnit in text.runes) {
    final char = String.fromCharCode(codeUnit);
    if (RegExp(
      r'[\dA-Za-z+\-*/^√.()\[\]{}<>=%,R]',
      caseSensitive: false,
    ).hasMatch(char)) {
      // 숫자 앞이 아닌 단독 l/I 는 1 로 (기존 동작 유지)
      if (char == 'l' || char == 'I') {
        buffer.write('1');
      } else if (char == 'r' || char == 'R') {
        buffer.write('R');
      } else {
        buffer.write(char);
      }
    }
  }
  var result = buffer.toString();
  // "--3" → "-3", "+-3" → "-3"
  while (result.contains('--')) {
    result = result.replaceAll('--', '-');
  }
  result = result.replaceAll('+-', '-').replaceAll('-+', '-');
  return result;
}

String _normalizeKoreanInkRecognition(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.runes) {
    final syllable = rune >= 0xAC00 && rune <= 0xD7A3;
    final jamo = rune >= 0x1100 && rune <= 0x11FF;
    final compat = rune >= 0x3130 && rune <= 0x318F;
    if (syllable || jamo || compat) buffer.writeCharCode(rune);
  }
  return buffer.toString();
}

/// 영어 단어 필기 — 알파벳만 유지, 숫자 오인식은 문자로 보정
String _normalizeLettersInkRecognition(String raw) {
  var text = raw.trim().replaceAll(' ', '');

  // ML Kit이 O/l/S 등을 숫자로 반환하는 경우가 많음
  const digitToLetter = {'0': 'o', '1': 'l', '5': 's'};

  final buffer = StringBuffer();
  for (final codeUnit in text.runes) {
    final char = String.fromCharCode(codeUnit);
    if (RegExp(r'[A-Za-z]').hasMatch(char)) {
      buffer.write(char);
    } else if (digitToLetter.containsKey(char)) {
      buffer.write(digitToLetter[char]);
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
      stroke.points.add(StrokePoint(x: point.dx, y: point.dy, t: elapsed));
      elapsed += 16;
    }
    ink.strokes.add(stroke);
  }
  return ink;
}
