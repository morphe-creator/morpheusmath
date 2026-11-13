import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_abs_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

List<String> _optionsOf(String question) => question
    .split('\n')
    .where((l) => RegExp(r'^\d+\. ').hasMatch(l.trim()))
    .map((l) => l.replaceFirst(RegExp(r'^\s*\d+\.\s*'), '').trim())
    .toList();

bool _isMc(String q) => q.contains('\n1. ');

void main() {
  final gen = MathProblemGenerator();

  test('M-ABS-01 유형 선택 창에 3가지 큰 유형이 나온다', () {
    final types = quadraticProblemTypesFor('M-ABS-01');
    expect(types.map((t) => t.id).toList(), MiddleAbsProblemGenerator.allTypeIds);
    expect(types.map((t) => t.labelKo).toList(), [
      '절댓값의 이해',
      '절댓값이 든 식의 계산',
      '절댓값으로 수 찾기',
    ]);
    expect(isMiddleQuadraticFunctionLevel('M-ABS-01'), isTrue);
  });

  test('selectedTypeIds: 비어 있으면 전체, 쉼표 목록은 표준 순서', () {
    expect(MiddleAbsProblemGenerator.selectedTypeIds(null),
        MiddleAbsProblemGenerator.allTypeIds);
    expect(MiddleAbsProblemGenerator.selectedTypeIds('abs_find,abs_understand'),
        ['abs_understand', 'abs_find']);
    expect(MiddleAbsProblemGenerator.selectedTypeIds('엉뚱한값'),
        MiddleAbsProblemGenerator.allTypeIds);
  });

  test('유형 1 절댓값의 이해: 구하기·거리·크기 비교, 질문이 고유', () {
    final ps = gen.generate('M-ABS-01', 18, typeId: 'abs_understand');
    expect(ps.length, 18);
    expect(ps.map((p) => p.question).toSet().length, 18);
    expect(ps.any((p) => p.question.contains('가장 작은 것은')), isTrue);
    expect(ps.any((p) => p.question.contains('떨어진 점의 절댓값')), isTrue);
    expect(ps.any((p) => p.question.contains('이하인 정수')), isTrue);
    expect(ps.any((p) => p.question.contains('절댓값이 더 큰 수')), isTrue);
    for (final p in ps) {
      expect(p.question.contains('|x|='), isFalse, reason: p.question);
    }
  });

  test('유형 1 새 문항: 정답 검산', () {
    final ps = gen.generate('M-ABS-01', 30, typeId: 'abs_understand');
    for (final p in ps) {
      final q = p.question;
      if (q.contains('이하인 정수')) {
        final k = int.parse(RegExp(r'절댓값이 (\d+) 이하').firstMatch(q)!.group(1)!);
        expect(int.parse(p.answer), 2 * k + 1, reason: q);
      }
      if (q.contains('떨어진 점의 절댓값')) {
        final k = int.parse(RegExp(r'(\d+)칸').firstMatch(q)!.group(1)!);
        expect(int.parse(p.answer), k, reason: q);
      }
      if (q.contains('가장 작은 것은')) {
        final opts = _optionsOf(q);
        int v(String s) => int.parse(s.replaceAll('−', '-'));
        final chosen = opts[int.parse(p.answer) - 1];
        for (final o in opts) {
          expect(v(chosen).abs() <= v(o).abs(), isTrue, reason: q);
        }
        expect(opts.toSet().length, 4);
      }
      final dec = RegExp(r'^\|(−?)(\d\.\d)\| 의 값은').firstMatch(q);
      if (dec != null) expect(p.answer, dec.group(2), reason: q);
    }
  });

  test('유형 2 절댓값이 든 식의 계산: 모두 주관식, 정답 검산, 거리로 설명', () {
    final ps = gen.generate('M-ABS-01', 24, typeId: 'abs_expr');
    expect(ps.length, 24);
    expect(ps.map((p) => p.question).toSet().length, 24);
    for (final p in ps) {
      expect(_isMc(p.question), isFalse, reason: p.question);
      expect(p.question.contains('^'), isFalse);
      expect(p.explanation.contains('거리') || p.explanation.contains('떨어져'),
          isTrue, reason: p.explanation);
      final inner = RegExp(r'^\|(−\d+)\+(\d+)\| 의 값은').firstMatch(p.question);
      if (inner != null) {
        final a = -int.parse(inner.group(1)!.substring(1));
        final b = int.parse(inner.group(2)!);
        expect(int.parse(p.answer), (a + b).abs(), reason: p.question);
      }
      final fr = RegExp(r'^\|−(\d+)/(\d+)\|\+\|(\d+)/(\d+)\| 의 값은').firstMatch(p.question);
      if (fr != null) {
        final q = int.parse(fr.group(2)!);
        expect(fr.group(4), fr.group(2));
        expect(int.parse(p.answer) * q,
            int.parse(fr.group(1)!) + int.parse(fr.group(3)!), reason: p.question);
      }
      final mx = RegExp(r'^−\|−(\d+)\|\+\|(\d+)\|×\|−(\d+)\| 의 값은').firstMatch(p.question);
      if (mx != null) {
        final a = int.parse(mx.group(1)!);
        final b = int.parse(mx.group(2)!);
        final c = int.parse(mx.group(3)!);
        expect(int.parse(p.answer), -a + b * c, reason: p.question);
      }
    }
    expect(ps.any((p) => RegExp(r'\|−\d+/\d+\|').hasMatch(p.question)), isTrue);
    expect(ps.any((p) => p.question.contains('×')), isTrue);
  });

  test('유형 3 절댓값으로 수 찾기: 두 개·0 하나뿐·없음 검산', () {
    final ps = gen.generate('M-ABS-01', 24, typeId: 'abs_find');
    expect(ps.length, 24);
    expect(ps.map((p) => p.question).toSet().length, 24);
    for (final p in ps) {
      final q = p.question;
      final sign = RegExp(r'^\|x\|=(\d+)이고 x([<>])0일 때').firstMatch(q);
      if (sign != null) {
        final k = int.parse(sign.group(1)!);
        expect(int.parse(p.answer), sign.group(2) == '<' ? -k : k, reason: q);
      }
      if (q.contains('두 점 사이의 거리')) {
        final k = int.parse(RegExp(r'절댓값이 (\d+)인').firstMatch(q)!.group(1)!);
        expect(int.parse(p.answer), 2 * k, reason: q);
      }
      final zero = RegExp(r'^\|x\|=0, \|y\|=(\d+)이고 y([<>])0일 때').firstMatch(q);
      if (zero != null) {
        final k = int.parse(zero.group(1)!);
        expect(int.parse(p.answer), zero.group(2) == '<' ? -k : k, reason: q);
        expect(p.explanation.contains('하나뿐'), isTrue);
      }
      if (q.contains('만족하는 수 x가 없는 것은')) {
        final opts = _optionsOf(q);
        expect(opts.length, 4);
        final chosen = opts[int.parse(p.answer) - 1];
        expect(RegExp(r'^\|x\|=−\d+$').hasMatch(chosen), isTrue, reason: q);
        expect(opts.where((o) => o.contains('=−')).length, 1, reason: q);
        expect(opts.contains('|x|=0'), isTrue);
      }
      if (q.contains('하나뿐일 때, a의 값')) {
        final opts = _optionsOf(q);
        expect(opts[int.parse(p.answer) - 1], '0', reason: q);
        expect(opts.toSet().length, 4);
      }
    }
    expect(ps.any((p) => p.question.contains('만족하는 수 x가 없는 것은')), isTrue);
    expect(ps.any((p) => p.question.contains('하나뿐일 때, a의 값')), isTrue);
    expect(ps.any((p) => p.question.contains('인 수를 모두')), isTrue);
  });

  test('유형 조합과 전체 시험: 선택한 유형만, 전체는 세 유형이 모두 나온다', () {
    final two = gen.generate('M-ABS-01', 12, typeId: 'abs_expr,abs_find');
    expect(two.length, 12);
    expect(two.any((p) => p.question.contains('이하인 정수')), isFalse);
    expect(two.any((p) => p.question.contains('|x|')), isTrue);
    final all = gen.generate('M-ABS-01', 18,
        typeId: MiddleAbsProblemGenerator.allTypeIds.join(','));
    final whole = gen.generate('M-ABS-01', 18);
    for (final ps in [all, whole]) {
      expect(ps.length, 18);
      expect(ps.any((p) => p.question.contains('가장 작은 것은') ||
          p.question.contains('이유를 가장 바르게')), isTrue);
      expect(ps.any((p) => p.question.contains('×') ||
          p.question.contains('+')), isTrue);
      expect(ps.any((p) => p.question.contains('|x|')), isTrue);
    }
  });

  test('개념 쪽: 핵심 강조와 개념이해 문항의 정답 위치가 고르다', () {
    final pages = MiddleNumberTheoryPages.pagesFor('M-ABS-01');
    final joined = pages.join('\n');
    expect(joined.contains('★ 핵심 문답'), isTrue);
    expect(joined.contains('하나뿐'), isTrue);
    final mcs = [
      for (final p in pages)
        if (TheoryMcPage.tryParse(p) != null) TheoryMcPage.tryParse(p)!,
    ];
    expect(mcs.length, 19);
    for (final m in mcs) {
      expect(m.correctIndex, inInclusiveRange(0, m.options.length - 1));
      expect(m.options.toSet().length, m.options.length);
    }
    final four = mcs.where((m) => m.options.length == 4).toList();
    expect(four.length, 13);
    final counts = List<int>.filled(4, 0);
    for (final m in four) {
      counts[m.correctIndex]++;
    }
    expect(counts.every((c) => c >= 2), isTrue, reason: '$counts');
    expect(mcs.where((m) => m.options.length == 2).length, 6);
  });
}
