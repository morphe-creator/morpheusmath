import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/stroke_tracing_canvas.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';

Map<String, List<StrokeGuide>> _loadKana() {
  final result = <String, List<StrokeGuide>>{};
  for (final name in [
    'hiragana_pilot.json',
    'hiragana_rest.json',
    'katakana_pilot.json',
    'katakana_rest.json',
  ]) {
    final file = File('assets/second_language/$name');
    if (!file.existsSync()) continue;
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final unit in (json['units'] as List).cast<Map<String, dynamic>>()) {
      for (final c in (unit['characters'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        final strokes = (c['strokes'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(StrokeGuide.fromJson)
            .toList();
        if (strokes.isNotEmpty) result[c['char'] as String] = strokes;
      }
    }
  }
  return result;
}

List<List<Offset>> _points(List<StrokeGuide> guides) => [
  for (final g in guides) [for (final p in g.points) p],
];

/// 크기·위치를 바꾸고, 살짝 기울이고, 흔들림을 더한 손글씨 흉내.
List<List<Offset>> _handwriting(
  List<List<Offset>> strokes, {
  double scale = 1,
  Offset shift = Offset.zero,
  double rotateDeg = 0,
  double jitter = 0,
  bool joinAll = false,
  int seed = 1,
}) {
  final rng = math.Random(seed);
  final th = rotateDeg * math.pi / 180;
  final out = <List<Offset>>[];
  for (final s in strokes) {
    out.add([
      for (final p in s)
        () {
          final x = (p.dx - 0.5) * scale;
          final y = (p.dy - 0.5) * scale;
          return Offset(
            0.5 + x * math.cos(th) - y * math.sin(th) + shift.dx + (rng.nextDouble() * 2 - 1) * jitter,
            0.5 + x * math.sin(th) + y * math.cos(th) + shift.dy + (rng.nextDouble() * 2 - 1) * jitter,
          );
        }(),
    ]);
  }
  if (joinAll && out.length > 1) {
    return [
      [for (final s in out) ...s],
    ];
  }
  return out;
}

void main() {
  final kana = _loadKana();

  test('가이드 데이터(あ 포함)를 읽을 수 있다', () {
    expect(kana['あ'], isNotNull);
    expect(kana['あ']!.length, 3);
  });

  test('あ: 작게·구석에·기울여 써도, 획을 이어 써도 통과한다', () {
    final guide = kana['あ']!;
    final base = _points(guide);
    expect(matchesJapaneseFreehandShape(base, guide), isTrue);
    expect(
      matchesJapaneseFreehandShape(
        _handwriting(base, scale: 0.5, shift: const Offset(0.18, -0.12)),
        guide,
      ),
      isTrue,
      reason: '칸 구석에 작게 쓴 あ',
    );
    expect(
      matchesJapaneseFreehandShape(
        _handwriting(base, scale: 1.15, rotateDeg: 8, jitter: 0.012),
        guide,
      ),
      isTrue,
      reason: '조금 기울고 흔들린 あ',
    );
    expect(
      matchesJapaneseFreehandShape(_handwriting(base, joinAll: true), guide),
      isTrue,
      reason: '획을 이어 한 획으로 쓴 あ',
    );
  });

  test('あ 자리에 전혀 다른 글자나 낙서는 통과하지 않는다', () {
    final guide = kana['あ']!;
    for (final other in ['い', 'う', 'く', 'し', 'つ', 'こ']) {
      final strokes = kana[other];
      if (strokes == null) continue;
      expect(
        matchesJapaneseFreehandShape(_points(strokes), guide),
        isFalse,
        reason: '$other 를 あ 로 인정하면 안 된다',
      );
    }
    expect(
      matchesJapaneseFreehandShape(const [
        [Offset(0.2, 0.5), Offset(0.8, 0.5)],
      ], guide),
      isFalse,
      reason: '가로줄 하나',
    );
    expect(
      matchesJapaneseFreehandShape(const [
        [Offset(0.2, 0.2), Offset(0.8, 0.3), Offset(0.2, 0.5), Offset(0.8, 0.6), Offset(0.2, 0.8)],
      ], guide),
      isFalse,
      reason: '지그재그 낙서',
    );
    expect(
      matchesJapaneseFreehandShape(const [
        [Offset(0.5, 0.5), Offset(0.52, 0.51)],
      ], guide),
      isFalse,
      reason: '아주 작은 표시',
    );
  });

  test('여러 글자: 손글씨 변형은 대부분 통과하고, 다른 글자는 대부분 걸러진다', () {
    var genuine = 0;
    var genuineOk = 0;
    var impostor = 0;
    var impostorRejected = 0;
    final chars = kana.keys.toList();
    for (final target in chars) {
      final guide = kana[target]!;
      final base = _points(guide);
      for (final variant in [
        _handwriting(base, scale: 0.55, shift: const Offset(-0.12, 0.1)),
        _handwriting(base, rotateDeg: -7, jitter: 0.01, seed: 4),
        _handwriting(base, joinAll: true, scale: 0.8),
      ]) {
        genuine++;
        if (matchesJapaneseFreehandShape(variant, guide)) genuineOk++;
      }
      for (final other in chars) {
        if (other == target) continue;
        impostor++;
        if (!matchesJapaneseFreehandShape(_points(kana[other]!), guide)) {
          impostorRejected++;
        }
      }
    }
    // ignore: avoid_print
    print('genuine $genuineOk/$genuine, impostor rejected $impostorRejected/$impostor');
    expect(genuineOk / genuine, greaterThan(0.85));
    expect(impostorRejected / impostor, greaterThan(0.95));
  });

  test('인식 후보 비교는 공백을 무시한다', () {
    expect(japaneseInkCandidatesContain([' あ '], 'あ'), isTrue);
    expect(japaneseInkCandidatesContain(['お', 'あ'], 'あ'), isTrue);
    expect(japaneseInkCandidatesContain(['お'], 'あ'), isFalse);
  });

  test('ML Kit 입력은 위치·크기와 무관하게 가운데 같은 크기로 정규화된다', () {
    final small = [
      [const Offset(10, 12), const Offset(40, 14)],
      [const Offset(24, 4), const Offset(26, 50)],
    ];
    final big = [
      [for (final p in small[0]) p * 3 + const Offset(120, 80)],
      [for (final p in small[1]) p * 3 + const Offset(120, 80)],
    ];
    final a = normalizeJapaneseInkForRecognition(small);
    final b = normalizeJapaneseInkForRecognition(big);
    expect(a.size, const Size(256, 256));
    for (var s = 0; s < a.strokes.length; s++) {
      for (var i = 0; i < a.strokes[s].length; i++) {
        expect(a.strokes[s][i].dx, closeTo(b.strokes[s][i].dx, 0.01));
        expect(a.strokes[s][i].dy, closeTo(b.strokes[s][i].dy, 0.01));
      }
    }
    final xs = [for (final s in a.strokes) ...s.map((p) => p.dx)];
    final ys = [for (final s in a.strokes) ...s.map((p) => p.dy)];
    final span = math.max(
      xs.reduce(math.max) - xs.reduce(math.min),
      ys.reduce(math.max) - ys.reduce(math.min),
    );
    expect(span, closeTo(184, 0.01));
    expect((xs.reduce(math.max) + xs.reduce(math.min)) / 2, closeTo(128, 0.01));
  });
}
