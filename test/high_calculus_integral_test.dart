import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/calculus_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_integral_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/integral_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('H-INT-01~12 theory pages and titles', () {
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      final pages = HighCalculusIntegralTheoryPages.pagesFor(id);
      final title = HighCalculusIntegralTheoryPages.titleFor(id);
      expect(pages.length, greaterThanOrEqualTo(4), reason: id);
      expect(title, isNotNull, reason: id);
      // 신판 Word 이식 단원은 마지막이 개념이해 문항이다(integral_p1_port_test).
      if (IntegralTheoryP1.handles(id)) continue;
      expect(
        pages.last.contains('유형별 예제 ·') ||
            pages.last.contains('문제 시작') ||
            pages.last.contains('연습'),
        isTrue,
        reason: id,
      );
    }
  });

  test('적분1은 원시함수 가족 그래프와 설명을 사용한다',
      skip: IntegralTheoryP1.handles('H-INT-01') ? '신판 Word 이식 단원' : false, () {
    final text = HighCalculusIntegralTheoryPages.pagesFor('H-INT-01').join();
    expect(text.contains('calc_antiderivative'), isTrue);
    expect(text.contains('calc_tangent'), isFalse);
    expect(text.contains('F(x)와 F(x)+C의 도함수는 같으므로'), isTrue);
    expect(text.contains('F(x)를 f(x)의 원시함수라고 해.'), isTrue);
    expect(text.contains('(x²+4)′=2x'), isTrue);
    expect(text.contains('∫ 3 dx = 3x+C'), isTrue);
    expect(text.contains('H(x)=x²+x는 H′(x)=2x+1'), isTrue);
    expect(
      CalculusTheoryDiagrams.extrasFor(
        '__DIAGRAM:calc_antiderivative__',
      )?.labels.last,
      '원시함수는 상수만큼 위아래로 이동해도 도함수는 같아.',
    );
  });

  test('H-INT-01~12 foundation theory is detailed (6 pages)', () {
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      final pages = HighCalculusIntegralTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
    }
  });

  test('integral curriculum keywords in theory', () {
    final i1 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-01').join();
    final i2 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-02').join();
    final i3 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-03').join();
    final i4 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-04').join();
    final i5 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-05').join();
    final i6 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-06').join();
    final i7 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-07').join();
    final i8 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-08').join();
    final i9 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-09').join();
    final i10 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-10').join();
    final i11 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-11').join();
    final i12 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-12').join();
    expect(i1.contains('부정적분') && i1.contains('적분상수'), isTrue);
    // 신판 Word 이식 단원은 Word 용어를 쓴다(xⁿ, 실수배).
    expect(i2.contains('x^n') || i2.contains('거듭제곱') || i2.contains('xⁿ'), isTrue);
    expect(i3.contains('선형성') || i3.contains('상수배') || i3.contains('실수배'), isTrue);
    expect(i4.contains('정적분') && i4.contains('F(b)'), isTrue);
    expect(i5.contains('[F') || i5.contains('F(b)'), isTrue);
    // 신판 Word 09(H-INT-06)는 '미적분학의 기본정리'를 쓰고, 구판 용어 제1형·제2형은 쓰지 않는다.
    expect(i6.contains('미적분학의 기본정리') || i6.contains('제1형') || i6.contains('제2형'), isTrue);
    expect(i7.contains('구간') || i7.contains('분할'), isTrue);
    expect(i8.contains('∫_a^x') || i8.contains('위끝'), isTrue);
    expect(i9.contains('넓이') && i9.contains('|f(x)|'), isTrue);
    expect(i10.contains('위') && i10.contains('아래'), isTrue);
    expect(i11.contains('변위') && i11.contains('거리'), isTrue);
    expect(
      i12.contains('체크') || i12.contains('실수') || i12.contains('종합'),
      isTrue,
    );
  });

  test('적분의 원시함수 표기는 F(x), 도함수 표기는 F′(x), 적분기호는 ∫', () {
    final theory = StringBuffer();
    for (var i = 1; i <= 12; i++) {
      // 신판 Word 이식 단원은 Word 표기(F′=f 등)를 그대로 쓴다.
      if (IntegralTheoryP1.handles('H-INT-${i.toString().padLeft(2, '0')}')) {
        continue;
      }
      theory.write(
        HighCalculusIntegralTheoryPages.pagesFor(
          'H-INT-${i.toString().padLeft(2, '0')}',
        ).join('\n'),
      );
    }
    final generated = StringBuffer();
    final gen = HighCalculusProblemGenerator();
    for (var i = 1; i <= 12; i++) {
      for (final problem in gen.generate(
        'H-INT-${i.toString().padLeft(2, '0')}',
        12,
      )) {
        generated
          ..writeln(problem.question)
          ..writeln(problem.explanation);
      }
    }
    expect(generated.toString().contains('∞'), isFalse);
    // 정적분값 0만으로 영함수라고 단정할 수 없다는 개념 문항의
    // 정상적인 표현인 "단정할 수 없다"는 허용한다.
    expect(generated.toString().contains('미정'), isFalse);
    final text = '$theory\n$generated';
    expect(text.contains('F='), isFalse);
    expect(text.contains('F+C'), isFalse);
    expect(RegExp(r"F'\s*\(").hasMatch(text), isFalse);
    expect(text.contains('F′='), isFalse);
    expect(text.contains('F′(x)'), isTrue);
    final bareF = RegExp(r'(?<![A-Za-z])F(?![A-Za-z(′])');
    final baref = RegExp(r'(?<![A-Za-z])f(?![A-Za-z(′])');
    expect(bareF.hasMatch(theory.toString()), isFalse);
    expect(baref.hasMatch(theory.toString()), isFalse);
    expect(bareF.hasMatch(generated.toString()), isFalse);
    expect(baref.hasMatch(generated.toString()), isFalse);
    expect(text.contains('∫'), isTrue);
    expect(text.contains('∫_'), isFalse);
    expect(RegExp(r'x\^').hasMatch(text), isFalse);
    expect(text.contains('x^{'), isFalse);
    expect(text.contains(']_'), isFalse);
    expect(RegExp(r'(?<![A-Za-z0-9])1x').hasMatch(text), isFalse);
  });

  test('H-INT-01~12 generate varied problems with explanations', () {
    final gen = HighCalculusProblemGenerator();
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 16);
      expect(ps.length, 16, reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, greaterThanOrEqualTo(7), reason: id);
      for (final p in ps) {
        expect(p.question.trim().isNotEmpty, isTrue, reason: id);
        expect(p.answer.trim().isNotEmpty, isTrue, reason: id);
        expect(p.explanation.length, greaterThan(20), reason: id);
        // 5지선다: 답은 1~5 번호, 보기는 문항에 포함
        final n = int.tryParse(p.answer);
        expect(n, isNotNull, reason: id);
        expect(n! >= 1 && n <= 5, isTrue, reason: id);
        expect(p.question.contains('1.'), isTrue, reason: id);
      }
    }
  });

  test('H-INT-01~12 generate 8+ with explanations', () {
    final gen = HighCalculusProblemGenerator();
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 10);
      expect(ps.length, 10, reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in ps) {
        expect(p.explanation.length, greaterThan(15), reason: id);
      }
    }
  });

  test('적분1 개념문제의 보기 후보를 섞고 길이를 균형 있게 유지한다', () {
    final problems = HighCalculusProblemGenerator(
      random: Random(20261020),
    ).generate('H-INT-01', 64);
    final signatures = <String>{};
    final optionPattern = RegExp(r'^\d+\. (.+)$', multiLine: true);

    for (final problem in problems) {
      final options = optionPattern
          .allMatches(problem.question)
          .map((match) => match.group(1)!)
          .toList();
      expect(options.length, 5, reason: problem.question);
      expect(options.toSet().length, 5);

      final answerIndex = int.parse(problem.answer) - 1;
      expect(answerIndex, inInclusiveRange(0, 4));
      final correctLength = options[answerIndex].runes.length;
      final lengthGap = options
          .map((option) => (option.runes.length - correctLength).abs())
          .reduce(max);
      expect(lengthGap, lessThanOrEqualTo(20));
      signatures.add(options.join('|'));
    }

    expect(signatures.length, greaterThan(8));
  });

  test('적분1의 4개 핵심 유형은 유형별 20개 이상의 문항 변형을 가진다', () {
    final problems = HighCalculusProblemGenerator(
      random: Random(20261020),
    ).generate('H-INT-01', 80);
    final stems = List.generate(4, (_) => <String>{});

    for (var i = 0; i < problems.length; i++) {
      final stem = problems[i].question.split('\n(답:').first;
      stems[i % 4].add(stem);
    }

    for (final variants in stems) {
      expect(variants.length, greaterThanOrEqualTo(20));
    }
    final allText = problems.map((p) => p.question).join('\n');
    expect(allText.contains('+C 없이 한 함수'), isFalse);
  });

  test('적분 전체 문항 변형 수를 감사한다', () {
    final gen = HighCalculusProblemGenerator(random: Random(20261020));
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      final problems = gen.generate(id, 120);
      final stems = problems
          .map((p) => p.question.split('\n(답:').first)
          .toSet();
      expect(
        stems.length,
        greaterThanOrEqualTo(20),
        reason: '$id must provide at least 20 distinct question variants',
      );
    }
  });

  test('적분 전체 생성 문항의 수식 기호를 표준 표기로 정규화한다', () {
    final gen = HighCalculusProblemGenerator(random: Random(20261020));
    final text = StringBuffer();
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      for (final problem in gen.generate(id, 24)) {
        text.writeln(problem.question);
        text.writeln(problem.answer);
        text.writeln(problem.explanation);
      }
    }
    final all = text.toString();
    expect(all.contains('d/dx'), isFalse);
    expect(all.contains("s'"), isFalse);
    expect(all.contains("K'"), isFalse);
    expect(all.contains("x^"), isFalse);
  });

  test('H-INT-01~04 sample keywords appear in problem pool', () {
    final gen = HighCalculusProblemGenerator();
    final bag = StringBuffer();
    for (final id in ['H-INT-01', 'H-INT-02', 'H-INT-03', 'H-INT-04']) {
      for (final p in gen.generate(id, 16)) {
        bag.writeln(p.question);
        bag.writeln(p.explanation);
      }
    }
    final t = bag.toString();
    expect(t.contains('부정적분') || t.contains('F′'), isTrue);
    expect(t.contains('x^n') || t.contains('거듭제곱') || t.contains('∫'), isTrue);
    expect(t.contains('선형성') || t.contains('상수배') || t.contains('∫ k'), isTrue);
    expect(t.contains('F(b)') || t.contains('정적분'), isTrue);
  });

  test('H-INT-05~08 sample keywords appear in problem pool', () {
    final gen = HighCalculusProblemGenerator();
    final bag = StringBuffer();
    for (final id in ['H-INT-05', 'H-INT-06', 'H-INT-07', 'H-INT-08']) {
      for (final p in gen.generate(id, 16)) {
        bag.writeln(p.question);
        bag.writeln(p.explanation);
      }
    }
    final t = bag.toString();
    expect(t.contains('[F') || t.contains('F(b)') || t.contains('정적분'), isTrue);
    expect(t.contains('기본정리') || t.contains('제1형') || t.contains('G′'), isTrue);
    expect(t.contains('분할') || t.contains('∫_a^b') || t.contains('방향'), isTrue);
    expect(t.contains('∫_a^x') || t.contains('위끝') || t.contains('연쇄'), isTrue);
  });

  test('H-INT-09~12 sample keywords appear in problem pool', () {
    final gen = HighCalculusProblemGenerator();
    final bag = StringBuffer();
    for (final id in ['H-INT-09', 'H-INT-10', 'H-INT-11', 'H-INT-12']) {
      for (final p in gen.generate(id, 16)) {
        bag.writeln(p.question);
        bag.writeln(p.explanation);
      }
    }
    final t = bag.toString();
    expect(t.contains('넓이') || t.contains('|f|') || t.contains('x축'), isTrue);
    expect(t.contains('위') || t.contains('교점') || t.contains('f−g'), isTrue);
    expect(t.contains('변위') || t.contains('거리') || t.contains('속도'), isTrue);
    expect(
      t.contains('부정적분') || t.contains('기본정리') || t.contains('F(b)'),
      isTrue,
    );
  });

  test('H-INT full audit: theory keywords + numerical hard cases', () {
    // 구분구적·부등식·양쪽 끝·부호 바뀌는 넓이·거리
    final i4 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-04').join();
    final i7 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-07').join();
    final i8 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-08').join();
    expect(
      i4.contains('구분구적') ||
          i4.contains('직사각형') ||
          (i4.contains('정적분') && i4.contains('아래끝')),
      isTrue,
    );
    if (!IntegralTheoryP1.handles('H-INT-07')) {
      expect(i7.contains('부등식') || i7.contains('≤'), isTrue);
    } else {
      // 신판 Word 10은 구간 나누기·끝 바꾸기·같은 구간 합치기를 다룬다.
      expect(i7.contains('구간') && i7.contains('끝'), isTrue);
    }
    expect(
      i8.contains('F(a)=0') || i8.contains('끝점 x') || i8.contains('−f(x)'),
      isTrue,
    );

    final gen = HighCalculusProblemGenerator();
    final bag9 = StringBuffer();
    final bag11 = StringBuffer();
    final bag7 = StringBuffer();
    final bag8 = StringBuffer();
    for (final p in gen.generate('H-INT-09', 24)) {
      bag9.writeln(p.question);
      bag9.writeln(p.explanation);
    }
    for (final p in gen.generate('H-INT-11', 24)) {
      bag11.writeln(p.question);
      bag11.writeln(p.explanation);
    }
    for (final p in gen.generate('H-INT-07', 24)) {
      bag7.writeln(p.question);
    }
    for (final p in gen.generate('H-INT-08', 24)) {
      bag8.writeln(p.question);
    }
    expect(
      bag9.toString().contains('x−1') || bag9.toString().contains('절댓값'),
      isTrue,
    );
    expect(
      bag11.toString().contains('이동거리') || bag11.toString().contains('|v|'),
      isTrue,
    );
    expect(
      bag7.toString().contains('f≤g') || bag7.toString().contains('≤'),
      isTrue,
    );
    expect(
      bag8.toString().contains('2x') ||
          bag8.toString().contains('−f') ||
          bag8.toString().contains('− f'),
      isTrue,
    );
  });

  test('all H-INT levels implemented in skill tree', () {
    final ints = highCalculusSkillLevels
        .where((l) => l.id.startsWith('H-INT-'))
        .toList();
    expect(ints.length, greaterThanOrEqualTo(12));
    for (final l in ints.take(12)) {
      expect(l.implemented, isTrue, reason: l.id);
      expect(l.category, OperationCategory.integral, reason: l.id);
      expect(l.horizontalLayout, isTrue, reason: l.id);
    }
    const unlockedNew = {'H-INT-13', 'H-INT-14', 'H-INT-14-1', 'H-INT-15', 'H-INT-15-1', 'H-INT-16', 'H-INT-17', 'H-INT-17-1', 'H-INT-18', 'H-INT-18-1', 'H-INT-19', 'H-INT-19-1', 'H-INT-20', 'H-INT-20-1'};
    for (final l in ints.skip(12)) {
      expect(
        l.implemented,
        unlockedNew.contains(l.id) ? isTrue : isFalse,
        reason: l.id,
      );
      expect(l.category, OperationCategory.integral, reason: l.id);
    }
  });

  test('H-INT-01~11 theory is dual-pane story (앞에서 / 왜 / 예 / 실수 / 다음)', () {
    for (var i = 1; i <= 11; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      if (IntegralTheoryP1.handles(id)) continue; // 신판 Word 대화형
      final pages = HighCalculusIntegralTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
      final all = pages.join();
      expect(all.contains('앞에서 이어서'), isTrue, reason: id);
      expect(all.contains('실수') || all.contains('반례'), isTrue, reason: id);
      expect(all.contains('다음') || all.contains('문제 시작'), isTrue, reason: id);
    }
    // INT-12 is shorter 종합 but still 6 pages
    final p12 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-12');
    expect(p12.length, greaterThanOrEqualTo(6));
    expect(p12.join().contains('체크') || p12.join().contains('종합'), isTrue);
  });

  test('H-INT-01~12 개념 설명은 친구 반말', () {
    final ban = RegExp('습니다|입니다|합니다|세요|해요|돼요|예요|이에요');
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      if (IntegralTheoryP1.handles(id)) continue; // 신판 Word는 해요체
      final all = HighCalculusIntegralTheoryPages.pagesFor(id).join('\n');
      expect(ban.hasMatch(all), isFalse, reason: id);
    }
  });

  test('H-INT-01 hooks DER; H-INT-06 is FTC bridge', () {
    final i1 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-01').join();
    expect(i1.contains('미분의 역') || i1.contains('도함수'), isTrue);
    expect(i1.contains('적분상수'), isTrue);
    final i6 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-06').join();
    expect(
      i6.contains('미적분학의 기본정리') || (i6.contains('제1형') && i6.contains('제2형')),
      isTrue,
    );
    expect(i6.contains('미분') && i6.contains('적분'), isTrue);
  });

  test('H-INT-07 절댓값·짝홀, H-INT-09 축 아래 in theory', () {
    final i9 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-09').join();
    // 구판 H-INT-07의 절댓값·짝홀 설명은 신판 Word 10(정적분의 성질)에 없고,
    // Word 11 → H-INT-15로 옮겨질 내용이다.
    if (!IntegralTheoryP1.handles('H-INT-07')) {
      final i7 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-07').join();
      expect(i7.contains('절댓값') && i7.contains('영점'), isTrue);
      expect(i7.contains('짝함수') && i7.contains('홀함수'), isTrue);
    }
    expect(i9.contains('축 아래') || i9.contains('부호'), isTrue);
    expect(i9.contains('|f(x)|') && i9.contains('넓이'), isTrue);
    // 구판 H-INT-05에 있던 짝·홀함수 설명은 신판 Word 08(다항 정적분)에 없고,
    // Word 11 → H-INT-15로 옮겨질 내용이다.
    if (!IntegralTheoryP1.handles('H-INT-05')) {
      final i5 = HighCalculusIntegralTheoryPages.pagesFor('H-INT-05').join();
      expect(i5.contains('짝함수') && i5.contains('홀함수'), isTrue);
    }
  });

  test('쎈 types exist as real problems: 절댓값 / 축 아래 / 짝홀함수', () {
    final gen = HighCalculusProblemGenerator();

    final bag7 = StringBuffer();
    for (final p in gen.generate('H-INT-07', 16)) {
      bag7.writeln(p.question);
      bag7.writeln(p.explanation);
    }
    final t7 = bag7.toString();
    expect(
      t7.contains('|x|') ||
          t7.contains('|2x|') ||
          t7.contains('절댓값') ||
          t7.contains('|x−'),
      isTrue,
    );
    expect(t7.contains('짝함수') || t7.contains('홀함수'), isTrue);

    final bag5 = StringBuffer();
    for (final p in gen.generate('H-INT-05', 16)) {
      bag5.writeln(p.question);
      bag5.writeln(p.explanation);
    }
    final t5 = bag5.toString();
    expect(
      t5.contains('짝함수') || t5.contains('홀함수') || t5.contains('대칭'),
      isTrue,
    );

    final bag9 = StringBuffer();
    for (final p in gen.generate('H-INT-09', 16)) {
      bag9.writeln(p.question);
      bag9.writeln(p.explanation);
    }
    final t9 = bag9.toString();
    expect(t9.contains('넓이'), isTrue);
    expect(
      t9.contains('정적분 값') ||
          t9.contains('|∫') ||
          t9.contains('축 아래') ||
          t9.contains('부호'),
      isTrue,
    );
    // 넓이 문항이 정적분 0과 구분되는지
    expect(t9.contains('S') || t9.contains('넓이'), isTrue);
  });

  test('정적분값 0의 함수 조건과 반례 유형이 실제 문항으로 나온다', () {
    if (!IntegralTheoryP1.handles('H-INT-07')) {
      final theory = HighCalculusIntegralTheoryPages.pagesFor('H-INT-07').join();
      expect(theory.contains('정적분값이 0이라고 f(x)=0인 건 아니야'), isTrue);
      expect(theory.contains('같은 부호 조건'), isTrue);
    }

    final gen = HighCalculusProblemGenerator(
      random: Random(20261030),
    );
    final bag = StringBuffer();
    for (final id in ['H-INT-07', 'H-INT-12']) {
      for (final p in gen.generate(id, 120)) {
        bag
          ..writeln(p.question)
          ..writeln(p.explanation);
      }
    }
    final text = bag.toString();
    expect(text.contains('f(x)=0이라고 단정할 수 없다'), isTrue);
    expect(text.contains('연속이고 f(x)≥0'), isTrue);
    expect(text.contains('정적분값이 0'), isTrue);
  });

  test('H-INT-06/08 FTC F′ compute appears', () {
    final gen = HighCalculusProblemGenerator();
    final bag = StringBuffer();
    for (final id in ['H-INT-06', 'H-INT-08']) {
      for (final p in gen.generate(id, 16)) {
        bag.writeln(p.question);
        bag.writeln(p.explanation);
      }
    }
    final t = bag.toString();
    expect(
      t.contains('F′(x)') || t.contains('G′(x)') || t.contains('H′(x)'),
      isTrue,
    );
    expect(t.contains('∫_') || t.contains('제1형') || t.contains('FTC'), isTrue);
  });

  test('F(x) 그래프 해석 유형이 적분 연산에 연결된다', () {
    final gen = HighCalculusProblemGenerator();
    final modes = <String>{};
    for (final id in ['H-INT-06', 'H-INT-08']) {
      for (final p in gen.generate(id, 120)) {
        final mode = p.geometryExtras?.labels.first;
        if (mode == 'F_graph_value' || mode == 'F_graph_monotonic') {
          modes.add(mode!);
          expect(p.question.contains('그래프'), isTrue);
          expect(p.answer, isNotEmpty);
        }
      }
    }
    expect(modes, containsAll(['F_graph_value', 'F_graph_monotonic']));
  });

  test('H-INT-08 [심화] 양쪽 끝 변수 문항은 기본 묶음에서 빠지고 심화 메서드로 남는다', () {
    final gen = HighCalculusProblemGenerator();
    for (final p in gen.generate('H-INT-08', 120)) {
      expect(p.question.contains('2x}'), isFalse, reason: p.question);
    }
    final adv = gen.int8BothEndsAdvancedAt(3);
    expect(adv.question.contains('[심화]'), isTrue);
    expect(adv.explanation.contains('K′(x)='), isTrue);
  });
}
