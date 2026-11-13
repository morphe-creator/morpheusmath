import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';

List<String> _opts(String q) => q
    .split('\n')
    .where((l) => RegExp(r'^\d+\. ').hasMatch(l.trim()))
    .map((l) => l.replaceFirst(RegExp(r'^\s*\d+\.\s*'), '').trim())
    .toList();

List<int> _terms(String q) => RegExp(r'\((-?\d+)\)')
    .allMatches(q.split('\n').first)
    .map((m) => int.parse(m.group(1)!))
    .toList();

void main() {
  test('M-ADD-02 개념이 차례 계산·묶기·교환/결합·수직선 단계를 담는다', () {
    final pages = MiddleAddSubTheoryPages.pagesFor('M-ADD-02');
    expect(pages.length, greaterThanOrEqualTo(7));
    final j = pages.join();
    expect(j.contains('왼쪽부터'), isTrue);
    expect(j.contains('같은 부호'), isTrue);
    expect(j.contains('교환') || j.contains('결합'), isTrue);
    expect(j.contains('__DIAGRAM:madd02_step1__'), isTrue);
    expect(j.contains('__DIAGRAM:madd02_step2__'), isTrue);
    expect(j.contains('문제 시작'), isTrue);
    expect(
      MiddleAddSubTheoryPages.headerTitle('M-ADD-02').contains('같은 부호'),
      isTrue,
    );
  });

  test('20문항: 앞은 개념 객관식, 뒤는 3~5항 계산, 고유', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-02', 20);
    expect(ps.length, 20);
    expect(ps.map((p) => p.question).toSet().length, 20);
    expect(ps.take(6).every((p) => p.question.contains('\n1. ')), isTrue);
    final calc = ps.where((p) => !p.question.contains('\n1. ')).toList();
    expect(calc.length, greaterThanOrEqualTo(8));
    for (final p in calc) {
      expect(_terms(p.question).length, inInclusiveRange(3, 5), reason: p.question);
    }
    expect(ps.any((p) => p.question.contains('옳지 않은')), isTrue);
    expect(ps.any((p) => p.question.contains('묶어 계산할 수 있는 이유')), isTrue);
    expect(ps.any((p) => p.question.contains('양수, 음수, 0')), isTrue);
  });

  test('계산 정답이 항의 합과 같고 해설에 묶기가 있다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-02', 20);
    final calc = ps.where((p) => !p.question.contains('\n1. ')).toList();
    expect(calc, isNotEmpty);
    for (final p in calc) {
      final ts = _terms(p.question);
      final sum = ts.fold(0, (a, b) => a + b);
      expect(int.parse(p.answer), sum, reason: p.question);
      expect(p.explanation.contains('묶기') || p.explanation.contains('양수'), isTrue);
    }
  });

  test('방법 문항: 정답은 잘못된 방법(절댓값만 합)이다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-02', 24);
    final method = ps.where((p) => p.question.contains('옳지 않은')).toList();
    expect(method, isNotEmpty);
    for (final p in method) {
      final opts = _opts(p.question);
      final ans = int.parse(p.answer);
      expect(
        MiddleIntegerGenerator.add02BadMethodIsTheAnswer(opts[ans - 1]),
        isTrue,
        reason: opts[ans - 1],
      );
      for (var i = 0; i < opts.length; i++) {
        if (i == ans - 1) continue;
        expect(
          MiddleIntegerGenerator.add02BadMethodIsTheAnswer(opts[i]),
          isFalse,
          reason: '올바른 방법이 오답이어야 함: ${opts[i]}',
        );
      }
    }
  });

  test('원리 문항: 정답만 교환·결합, 오답은 거짓', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-02', 24);
    final prin = ps.where((p) => p.question.contains('묶어 계산할 수 있는 이유')).toList();
    expect(prin, isNotEmpty);
    for (final p in prin) {
      final opts = _opts(p.question);
      final ans = int.parse(p.answer);
      expect(
        MiddleIntegerGenerator.add02PrincipleIsCorrect(opts[ans - 1]),
        isTrue,
        reason: opts[ans - 1],
      );
      for (var i = 0; i < opts.length; i++) {
        if (i == ans - 1) continue;
        expect(
          MiddleIntegerGenerator.add02PrincipleIsCorrect(opts[i]),
          isFalse,
          reason: opts[i],
        );
      }
    }
  });

  test('부호 판단이 실제 합과 같다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-02', 24);
    final sign = ps.where((p) => p.question.contains('양수, 음수, 0')).toList();
    expect(sign, isNotEmpty);
    for (final p in sign) {
      final sum = _terms(p.question).fold(0, (a, b) => a + b);
      final expectLabel = sum > 0
          ? '양수'
          : sum < 0
              ? '음수'
              : '0';
      expect(_opts(p.question)[int.parse(p.answer) - 1], expectLabel);
    }
  });

  test('계산 문항 수직선은 첫 항→합으로 파싱된다', () {
    final gen = MiddleIntegerGenerator();
    final ps = gen.generate('M-ADD-02', 20);
    final calc = ps.where((p) => !p.question.contains('\n1. ')).toList();
    expect(calc, isNotEmpty);
    for (final p in calc) {
      final ts = _terms(p.question);
      final line = parseMiddleIntegerNumberLine(
        question: p.question,
        answer: p.answer,
        levelId: 'M-ADD-02',
      );
      expect(line, isNotNull, reason: p.question);
      expect(line!.start, ts.first);
      expect(line.end, ts.fold(0, (a, b) => a + b));
    }
  });
}
