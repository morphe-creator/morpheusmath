import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

int _n(String s) => int.parse(s.trim().replaceAll('−', '-'));

/// 문제 본문(조건·질문)과 보기 분리. 보기 1번이 정답.
({String c1, String ask, List<String> opts}) _split(String q) {
  final lines = q.split('\n');
  final opts = <String>[];
  final stem = <String>[];
  for (final l in lines) {
    final m = RegExp(r'^([1-4])\. (.+)$').firstMatch(l);
    if (m != null) {
      opts.add(m.group(2)!);
    } else {
      stem.add(l);
    }
  }
  return (c1: stem[0], ask: stem[1], opts: opts);
}

/// 변수쌍(x,y / m,n 등)을 a,b로 통일한 식을 계산하는 함수. 모르는 식이면 null.
int Function(int a, int b)? _fn(String e) {
  e = e.trim();
  switch (e) {
    case 'a + b':
      return (a, b) => a + b;
    case 'a − b':
      return (a, b) => a - b;
    case 'ab':
      return (a, b) => a * b;
    case 'a² + b²':
      return (a, b) => a * a + b * b;
    case 'a² − b²':
      return (a, b) => a * a - b * b;
    case '(a + b)²':
      return (a, b) => (a + b) * (a + b);
    case '(a − b)²':
      return (a, b) => (a - b) * (a - b);
  }
  final m = RegExp(r'^\(a \+ (\d)\)\(b \+ (\d)\)$').firstMatch(e);
  if (m != null && m.group(1) == m.group(2)) {
    final k = int.parse(m.group(1)!);
    return (a, b) => (a + k) * (b + k);
  }
  return null;
}

void main() {
  const id = 'M-POLY-23';
  final gen = MiddleIntegerGenerator();

  test('M-POLY-23: 요청 개수만큼 생성 · 4지선다 · 해설 · 중복 없음', () {
    for (final cnt in [6, 20, 60]) {
      final sw = Stopwatch()..start();
      final ps = gen.generate(id, cnt);
      sw.stop();
      expect(ps.length, cnt);
      expect(sw.elapsedMilliseconds, lessThan(5000));
      final stems = <String>{};
      for (final p in ps) {
        expect(multipleChoiceOptionCount(p), 4, reason: p.question);
        expect(p.explanation, isNotEmpty);
        expect(p.explanation.contains('^'), isFalse);
        expect(p.explanation.contains('적용공식'), isTrue, reason: p.explanation);
        expect(p.explanation.contains('근의 공식'), isFalse, reason: p.explanation);
        final s = _split(p.question);
        expect(stems.add('${s.c1}\n${s.ask}'), isTrue, reason: '중복: ${p.question}');
        expect(s.opts.toSet().length, 4, reason: '보기 중복: ${p.question}');
      }
    }
  });

  test('M-POLY-23: 정답이 정확하고 모든 값이 깔끔한 정수', () {
    final ps = gen.generate(id, 150);
    expect(ps.length, 150);
    final kinds = <String>{};
    for (final p in ps) {
      final s = _split(p.question);
      final q = p.question;
      // 소수·분수 값·NaN 금지 (식 안의 1/x 는 허용: 숫자/숫자 형태만 금지)
      expect('${s.c1}${s.ask}'.contains('.'), isFalse, reason: q);
      expect(q.contains('NaN') || q.contains('Infinity'), isFalse, reason: q);
      expect(RegExp(r'\d/\d').hasMatch(q), isFalse, reason: q);
      for (final o in s.opts) {
        expect(RegExp(r'^−?\d+$').hasMatch(o), isTrue, reason: '보기 형식: $o');
        expect(_n(o).abs(), lessThan(1000), reason: q);
      }
      final correct = _n(s.opts[0]);
      expect(p.answer, '1');

      // 1) x + 1/x · x − 1/x
      var m = RegExp(r'^x ([+−]) 1/x = (−?\d+) 일 때,$').firstMatch(s.c1);
      if (m != null) {
        final k = _n(m.group(2)!);
        expect(s.ask, 'x² + 1/x² 의 값은?');
        expect(correct, m.group(1) == '+' ? k * k - 2 : k * k + 2, reason: q);
        kinds.add('x${m.group(1)}1/x');
        continue;
      }
      // 2) x² ∓ kx + 1 = 0
      m = RegExp(r'^x² ([+−]) (\d+)x \+ 1 = 0 일 때,$').firstMatch(s.c1);
      if (m != null) {
        final k = int.parse(m.group(2)!);
        expect(s.ask, 'x² + 1/x² 의 값은?');
        expect(correct, k * k - 2, reason: q);
        kinds.add('x2kx1');
        continue;
      }
      // 3) x>0, x²+1/x² = w → x+1/x
      m = RegExp(r'^x > 0 이고 x² \+ 1/x² = (\d+) 일 때,$').firstMatch(s.c1);
      if (m != null) {
        final w = int.parse(m.group(1)!);
        expect(s.ask, 'x + 1/x 의 값은?');
        expect(correct * correct, w + 2, reason: q);
        expect(correct > 0, isTrue, reason: q);
        kinds.add('x>0');
        continue;
      }
      // 4) 두 문자 조건 → 정수 해(−30..30)로 모든 해에서 질문 값 검증
      final vm = RegExp(r'^([a-z]) [+−] ([a-z]) = ').firstMatch(s.c1) ??
          RegExp(r'^([a-z])² [+−] ([a-z])² = ').firstMatch(s.c1);
      expect(vm, isNotNull, reason: '알 수 없는 유형: $q');
      final u = vm!.group(1)!, v = vm.group(2)!;
      String norm(String t) => t
          .replaceAll('$u$v', 'ab')
          .replaceAll(u, 'a')
          .replaceAll(v, 'b');
      final conds = norm(s.c1.replaceAll(' 일 때,', '')).split(', ');
      final askExpr = norm(s.ask.replaceAll(' 의 값은?', ''));
      final askF = _fn(askExpr);
      expect(askF, isNotNull, reason: '질문 식 모름: $askExpr');
      final condFs = <(int Function(int, int), int)>[];
      for (final c in conds) {
        final parts = c.split(' = ');
        expect(parts.length, 2, reason: c);
        final f = _fn(parts[0]);
        expect(f, isNotNull, reason: '조건 식 모름: ${parts[0]}');
        condFs.add((f!, _n(parts[1])));
      }
      var found = 0;
      for (var a = -30; a <= 30; a++) {
        for (var b = -30; b <= 30; b++) {
          if (condFs.every((c) => c.$1(a, b) == c.$2)) {
            found++;
            expect(askF!(a, b), correct, reason: '$q  (a=$a,b=$b)');
          }
        }
      }
      expect(found, greaterThan(0), reason: '정수 해 없음: $q');
      kinds.add(askExpr);
    }
    // 12가지 유형이 고르게 나오는지(최소 10종류 이상의 질문 형태)
    expect(kinds.length, greaterThanOrEqualTo(10), reason: '$kinds');
  });

  test('M-POLY-23: 개념 정리 6쪽(dual) · 캐럿 없음 · 분수/제곱 표기', () {
    expect(MiddleNumberTheoryPages.hasTheory(id), isTrue);
    final pages = MiddleNumberTheoryPages.pagesFor(id);
    expect(pages.length, 6);
    for (final p in pages) {
      expect(DualPaneText.tryParse(p), isNotNull);
    }
    final j = pages.join('\n');
    expect(j.contains('^'), isFalse);
    expect(j.contains('1/x'), isTrue);
    expect(j.contains('a²+b²=(a+b)²−2ab'), isTrue);
    expect(MiddleNumberTheoryPages.headerTitle(id), isNot('곱셈공식·인수분해'));
  });
}
