import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';

/// 고등 도형 직선 줄기(Lv18~25): 1x·0x·동치 보기(−1배) 금지.
final _badUnitCoeff = RegExp(r'(?<![0-9.])[+−\-]?1[xy]\b');
final _badZeroCoeff = RegExp(r'(?<![0-9.])[+−\-]?0[xy]\b');
final _badZeroConst = RegExp(r'[+＋]\s*0\s*=');

const _lineIds = [
  'H-GEO-55',
  'H-GEO-56',
  'H-GEO-57',
  'H-GEO-36',
  'H-GEO-37',
  'H-GEO-58',
  'H-GEO-59',
  'H-GEO-39',
];

void main() {
  final gen = HighGeometryProblemGenerator(random: Random(7));

  List<String> _options(String q) => RegExp(r'^\d+\.\s+(.+)$', multiLine: true)
      .allMatches(q)
      .map((m) => m.group(1)!.trim())
      .toList();

  (int, int, int)? _parseGen(String s) {
    var t = s.replaceAll(' ', '').replaceAll('−', '-');
    if (!t.endsWith('=0')) return null;
    t = t.substring(0, t.length - 2);
    if (t.isEmpty) return null;
    if (!t.startsWith('+') && !t.startsWith('-')) t = '+$t';
    int a = 0, b = 0, c = 0;
    final re = RegExp(r'([+-])(\d*)([xy]?)');
    for (final m in re.allMatches(t)) {
      final sign = m.group(1) == '-' ? -1 : 1;
      final digits = m.group(2)!;
      final v = m.group(3)!;
      final n = digits.isEmpty ? 1 : int.parse(digits);
      if (v == 'x') {
        a = sign * n;
      } else if (v == 'y') {
        b = sign * n;
      } else {
        c = sign * n;
      }
    }
    if (a == 0 && b == 0) return null;
    return (a, b, c);
  }

  bool _sameLine((int, int, int) p, (int, int, int) q) {
    return p.$1 * q.$2 == q.$1 * p.$2 &&
        p.$1 * q.$3 == q.$1 * p.$3 &&
        p.$2 * q.$3 == q.$2 * p.$3;
  }

  test('직선 줄기 문제·해설에 1x·1y·0x·0y·+0= 가 없다', () {
    for (final id in _lineIds) {
      final ps = gen.generate(id, 80);
      expect(ps.length, 80, reason: id);
      for (final p in ps) {
        final text = '${p.question}\n${p.explanation}';
        expect(
          _badUnitCoeff.firstMatch(text),
          isNull,
          reason: '$id ${ _badUnitCoeff.firstMatch(text)?.group(0)}\n$text',
        );
        expect(
          _badZeroCoeff.firstMatch(text),
          isNull,
          reason: '$id ${ _badZeroCoeff.firstMatch(text)?.group(0)}\n$text',
        );
        expect(
          _badZeroConst.firstMatch(text),
          isNull,
          reason: '$id\n$text',
        );
      }
    }
  });

  test('H-GEO-57 일반형 보기는 −1배가 다른 선택지로 나오지 않는다', () {
    final ps = gen.generate('H-GEO-57', 80);
    var generalCount = 0;
    for (final p in ps) {
      if (!p.question.contains('ax+by+c=0')) continue;
      generalCount++;
      final opts = _options(p.question);
      expect(opts.toSet().length, opts.length, reason: p.question);
      final parsed = opts.map(_parseGen).toList();
      for (var i = 0; i < parsed.length; i++) {
        for (var j = i + 1; j < parsed.length; j++) {
          final a = parsed[i];
          final b = parsed[j];
          if (a == null || b == null) continue;
          expect(
            _sameLine(a, b),
            isFalse,
            reason: '동치 보기 ${opts[i]} 와 ${opts[j]}\n${p.question}',
          );
        }
      }
    }
    expect(generalCount, greaterThan(8));
  });

  test('H-GEO-39 일반형 거리 줄기는 약분된 ax+by+c=0 이다', () {
    int gcd(int a, int b) {
      a = a.abs();
      b = b.abs();
      while (b != 0) {
        final t = a % b;
        a = b;
        b = t;
      }
      return a == 0 ? 1 : a;
    }

    final ps = gen.generate('H-GEO-39', 80);
    var general = 0;
    for (final p in ps) {
      final m = RegExp(r'직선 (.+?) 까지').firstMatch(p.question);
      if (m == null) continue;
      final parsed = _parseGen(m.group(1)!);
      if (parsed == null) continue;
      general++;
      final g = gcd(gcd(parsed.$1, parsed.$2), parsed.$3);
      expect(g, 1, reason: p.question);
      expect(
        parsed.$1 > 0 || (parsed.$1 == 0 && parsed.$2 > 0),
        isTrue,
        reason: p.question,
      );
    }
    expect(general, greaterThan(4));
  });

  test('H-GEO-39 루트 답은 객관식이고 분모 유리화·약분된다', () {
    int gcd(int a, int b) {
      a = a.abs();
      b = b.abs();
      while (b != 0) {
        final t = a % b;
        a = b;
        b = t;
      }
      return a == 0 ? 1 : a;
    }

    bool squareFree(int n) {
      for (var i = 2; i * i <= n; i++) {
        if (n % (i * i) == 0) return false;
      }
      return n > 1;
    }

    final ps = gen.generate('H-GEO-39', 80);
    var radicalMc = 0;
    for (final p in ps) {
      final parsed = int.tryParse(p.answer);
      final isMc = parsed != null && parsed >= 1 && parsed <= 4;
      if (!isMc) {
        expect(
          p.answer.contains('√'),
          isFalse,
          reason: '주관식에 루트: ${p.answer}\n${p.question}',
        );
        final frac = RegExp(r'^(-?\d+)/(\d+)$').firstMatch(p.answer);
        if (frac != null) {
          expect(
            gcd(int.parse(frac.group(1)!), int.parse(frac.group(2)!)),
            1,
            reason: '약분 안 된 분수 ${p.answer}\n${p.question}',
          );
        }
        continue;
      }
      for (final opt in _options(p.question)) {
        expect(
          opt.contains('/√'),
          isFalse,
          reason: '분모 미유리화 $opt\n${p.question}',
        );
        expect(
          RegExp(r'√(?:4|9|16|25|36|49|64|81|100)\b').hasMatch(opt),
          isFalse,
          reason: '완전제곱 근호 $opt\n${p.question}',
        );
        final rad = RegExp(
          r'^(?:(\d+))?√(\d+)(?:/(\d+))?$',
        ).firstMatch(opt);
        if (rad != null) {
          radicalMc++;
          final coeff = int.parse(rad.group(1) ?? '1');
          final inside = int.parse(rad.group(2)!);
          final den = int.parse(rad.group(3) ?? '1');
          expect(squareFree(inside), isTrue, reason: opt);
          expect(gcd(coeff, den), 1, reason: opt);
        }
      }
    }
    expect(radicalMc, greaterThan(8));

    const textbookRadicals = {
      '√2',
      '2√2',
      '√2/2',
      '3√2/2',
      '√5',
      '√5/5',
      '2√5/5',
      '3√5/5',
      '4√5/5',
    };
    for (final p in ps) {
      if (!p.question.contains('점 (0, 0)')) continue;
      final opts = _options(p.question);
      expect(opts.length, 4, reason: p.question);
      expect(opts.toSet().length, 4, reason: p.question);
      final idx = int.parse(p.answer);
      expect(textbookRadicals.contains(opts[idx - 1]), isTrue, reason: p.question);
    }
  });
}
