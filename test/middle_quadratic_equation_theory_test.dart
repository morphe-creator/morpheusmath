import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_quadratic_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

const ids = <String>[
  'M-QUAD-01',
  'M-QUAD-02',
  'M-QUAD-03',
  'M-QUAD-04',
  'M-QUAD-05',
  'M-QUAD-06',
  'M-QUAD-07',
  'M-QUAD-08',
  'M-QUAD-09',
  'M-QUAD-10',
  'M-QUAD-11',
  'M-QUAD-12',
  'M-QUAD-13',
  'M-QUAD-14',
  'M-QUAD-15',
  'M-QUAD-16',
  'M-QUAD-17',
  'M-QUAD-18',
  'M-QUAD-19',
  'M-QUAD-20',
  'M-QUAD-21',
  'M-QUAD-22',
  'M-QUAD-23',
  'M-QUAD-24',
  'M-QUAD-25',
  'M-QUAD-26',
  'M-QUAD-27',
  'M-QUAD-28',
];

void main() {
  group('M-QUAD 개념 정리 dual', () {
    test('01~28 hasTheory · 4+ dual · 제목', () {
      for (final id in ids) {
        expect(MiddleQuadraticEquationTheoryPages.hasTheory(id), isTrue,
            reason: id);
        final pages = MiddleQuadraticEquationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: '$id page count');
        var dual = 0;
        for (final p in pages) {
          expect(p.trim(), isNotEmpty, reason: id);
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          dual++;
        }
        expect(dual, greaterThanOrEqualTo(4), reason: '$id dual count');
        final title = MiddleQuadraticEquationTheoryPages.headerTitle(id);
        expect(title, isNot(equals('이차방정식 — 개념 정리')), reason: id);
      }
      expect(MiddleQuadraticEquationTheoryPages.hasTheory('M-QUAD-99'), isFalse);
      expect(MiddleQuadraticEquationTheoryPages.hasTheory('M-EQ-01'), isFalse);
      expect(MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-99'), isEmpty);
    });

    test('사용자 문구에 캐럿 ^ 없음', () {
      for (final id in ids) {
        final j = MiddleQuadraticEquationTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^'), isFalse, reason: id);
      }
    });

    test('01~28 실제 표시 문장은 비격식 대화체다', () {
      final formal = RegExp(
        r'(습니다|ㅂ니다|입니다|합니다|됩니다|하세요|보세요|합시다|봅시다)',
      );
      for (final id in ids) {
        final text = MiddleQuadraticEquationTheoryPages.pagesFor(id).join('\n');
        final matches = formal.allMatches(text).map((m) => m.group(0)).join(', ');
        expect(formal.hasMatch(text), isFalse, reason: '$id: $matches');
      }
    });

    test('10은 완전제곱 또는 유도, 11은 판별 또는 개수', () {
      final p10 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-10').join();
      final p11 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-11').join();
      expect(p10.contains('완전제곱') || p10.contains('유도'), isTrue);
      expect(p10.contains('짝수 근의 공식'), isTrue);
      expect(p10.contains('같은 결과') || p10.contains('결과는 같'), isTrue);
      expect(p11.contains('판별') || p11.contains('개수'), isTrue);
    });

    test('28 종합은 적용 순서·문제점·짝수 공식·대입 요약', () {
      final p28 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-28').join();
      expect(p28.contains('공통인수'), isTrue);
      expect(p28.contains('인수분해'), isTrue);
      expect(p28.contains('짝수 근의 공식'), isTrue);
      expect(p28.contains('근과 계수'), isTrue);
      expect(p28.contains('대입'), isTrue);
      expect(p28.contains('문제점'), isTrue);
      expect(MiddleQuadraticEquationTheoryPages.headerTitle('M-QUAD-28'),
          contains('종합'));
    });

    test('ID 맵을 바꾸지 않음: 12 상수, 13 합·곱, 26 다항식, 27 합·곱 인수분해', () {
      expect(MiddleQuadraticEquationTheoryPages.headerTitle('M-QUAD-12'),
          contains('해가 주어진 상수'));
      expect(MiddleQuadraticEquationTheoryPages.headerTitle('M-QUAD-13'),
          contains('두 근의 합·곱'));
      expect(MiddleQuadraticEquationTheoryPages.headerTitle('M-QUAD-26'),
          contains('다항식=다항식'));
      expect(MiddleQuadraticEquationTheoryPages.headerTitle('M-QUAD-27'),
          contains('합·곱 인수분해'));
    });

    test('22·23은 개념이해와 생성기 대표 예제 페이지를 가진다', () {
      for (final id in ['M-QUAD-22', 'M-QUAD-23']) {
        final pages = MiddleQuadraticEquationTheoryPages.pagesFor(id);
        final mcPages = pages.map(TheoryMcPage.tryParse).whereType<TheoryMcPage>();
        expect(mcPages, hasLength(3), reason: id);
        expect(mcPages.first.badge, startsWith('개념이해'), reason: id);
        expect(mcPages.where((p) => p.badge == '개념이해 객관식').length, 1,
            reason: id);
        expect(mcPages.last.badge, contains('연산문제 대표 예제'), reason: id);
        for (final page in mcPages) {
          expect(page.options.length == 2 || page.options.length == 4, isTrue,
              reason: id);
          expect(page.correctIndex, inInclusiveRange(0, 3), reason: id);
        }
      }
    });

    test('01~28은 개념정리 뒤 개념이해 OX·객관식과 생성기 대표 예제를 가진다', () {
      for (final id in ids) {
        final pages = MiddleQuadraticEquationTheoryPages.pagesFor(id);
        final parsed = pages.map(TheoryMcPage.tryParse).whereType<TheoryMcPage>();
        final interactive = parsed
            .where((page) =>
                page.badge.startsWith('개념이해') ||
                page.badge.startsWith('연산문제 대표 예제'))
            .toList();
        expect(interactive, hasLength(3), reason: id);
        expect(
          interactive.where((page) => page.badge == '개념이해 OX'),
          hasLength(1),
          reason: id,
        );
        expect(
          interactive.where((page) => page.badge == '개념이해 객관식'),
          hasLength(1),
          reason: id,
        );
        expect(
          interactive.where((page) => page.badge.startsWith('연산문제 대표 예제')),
          hasLength(1),
          reason: id,
        );
        for (final page in interactive) {
          expect(page.options.toSet().length, page.options.length, reason: id);
          expect(
            page.correctIndex,
            inInclusiveRange(0, page.options.length - 1),
            reason: id,
          );
          expect(page.explanation, isNotEmpty, reason: id);
        }
      }
    });

    test('개념 객관식·생성기 대표 예제의 정답 위치와 최장 보기 편향을 점검한다', () {
      final positionCounts = <int, int>{};
      var total = 0;
      var longestCorrect = 0;

      for (final id in ids) {
        final pages = MiddleQuadraticEquationTheoryPages.pagesFor(id);
        final parsed = pages.map(TheoryMcPage.tryParse).whereType<TheoryMcPage>();
        for (final page in parsed.where((page) =>
            page.badge == '개념이해 객관식' || page.badge.startsWith('연산문제 대표 예제'))) {
          total++;
          positionCounts.update(page.correctIndex, (value) => value + 1,
              ifAbsent: () => 1);
          final longest = page.options
              .map((option) => option.runes.length)
              .reduce((a, b) => a > b ? a : b);
          if (page.options[page.correctIndex].runes.length == longest) {
            longestCorrect++;
          }
        }
      }

      expect(total, 56);
      expect(positionCounts.length, greaterThanOrEqualTo(3));
      expect(longestCorrect / total, lessThan(0.5));
      // ignore: avoid_print
      print('QUAD 객관식 정답 위치=$positionCounts, 최장 정답=$longestCorrect/$total');
    });

    test('개념이해 OX 정답이 O 한쪽으로 몰리지 않는다', () {
      final counts = <int, int>{};
      for (final id in ids) {
        final ox = MiddleQuadraticEquationTheoryPages.pagesFor(id)
            .map(TheoryMcPage.tryParse)
            .whereType<TheoryMcPage>()
            .firstWhere((page) => page.badge == '개념이해 OX');
        counts.update(ox.correctIndex, (value) => value + 1,
            ifAbsent: () => 1);
      }

      expect(counts[0], greaterThanOrEqualTo(8));
      expect(counts[1], greaterThanOrEqualTo(8));
      expect(counts.values.reduce((a, b) => a + b), ids.length);
      // ignore: avoid_print
      print('QUAD OX 정답 위치=$counts');
    });

    test('07≠08≠09≠10 풀이 길이 구별', () {
      final p07 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-07').join();
      final p08 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-08').join();
      final p09 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-09').join();
      final p10 = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-10').join();
      expect(p07.contains('x²=k') || p07.contains('x² = k'), isTrue);
      expect(p08.contains('(x+a)²') || p08.contains('(x+a)²=b'), isTrue);
      expect(p09.contains('(b/2)') || p09.contains('완전제곱'), isTrue);
      expect(p10.contains('유도'), isTrue);
      expect(p07, isNot(equals(p08)));
      expect(p08, isNot(equals(p09)));
      expect(p09, isNot(equals(p10)));
    });

    test('01 8페이지 문항과 보기 하나하나를 확인한다', () {
      final pages = MiddleQuadraticEquationTheoryPages.pagesFor('M-QUAD-01');
      expect(pages.length, 9);

      // 1~6페이지 개념정리 뒤: 7페이지 OX, 8페이지 개념 객관식,
      // 9페이지 생성기 대표 예제.
      final page8 = TheoryMcPage.tryParse(pages[7]);
      expect(page8, isNotNull);
      expect(page8!.badge, '개념이해 객관식');
      expect(page8.stem, '다음 중 이차방정식의 정의에 대한 설명으로 옳은 것을 고르세요.');
      expect(page8.options.toSet().length, page8.options.length);
      expect(page8.options, contains('정리한 식이 ax²+bx+c=0이고 a≠0이면 이차방정식이다.'));
      expect(page8.options, contains('x²항이 존재하면 이차방정식이다.'));
      expect(page8.options, contains('이차항, 일차항, 상수항이 모두 있어야 이차방정식이다.'));
      expect(page8.options, contains('최고차항이 x³이면 이차방정식이다.'));
      expect(page8.correctIndex, inInclusiveRange(0, 3));
      expect(page8.options[page8.correctIndex],
          '정리한 식이 ax²+bx+c=0이고 a≠0이면 이차방정식이다.');
      expect(page8.explanation, contains('최고차항'));
    });
  });

  group('M-QUAD-01 생성 문항 개별 검산', () {
    test('생성된 각 문항은 이차방정식 1개와 비이차식 3개를 가진다', () {
      final generated = MiddleEquationGenerator(
        random: Random(20261030),
      ).generate('M-QUAD-01', 200);
      expect(generated, hasLength(200));

      final optionPattern = RegExp(r'^\s*(\d+)\.\s*(.+?)\s*$');
      for (final problem in generated) {
        final options = <String>[];
        for (final line in problem.question.split('\n')) {
          final match = optionPattern.firstMatch(line);
          if (match != null) options.add(match.group(2)!);
        }
        final answer = int.parse(problem.answer) - 1;

        expect(options, hasLength(4), reason: problem.question);
        expect(options.toSet().length, 4, reason: problem.question);
        expect(answer, inInclusiveRange(0, 3), reason: problem.question);

        final correct = options[answer];
        expect(correct, contains('x²'), reason: problem.question);
        expect(correct, isNot(contains('x³')), reason: problem.question);
        expect(correct, isNot(contains('1/x')), reason: problem.question);

        final wrongs = [
          for (var i = 0; i < options.length; i++)
            if (i != answer) options[i],
        ];
        expect(wrongs.any((option) => option.contains('x³')), isTrue,
            reason: problem.question);
        expect(wrongs.any((option) => option.contains('1/x')), isTrue,
            reason: problem.question);
        expect(wrongs.any((option) => !option.contains('x²')), isTrue,
            reason: problem.question);
        expect(problem.explanation, contains(correct), reason: problem.question);
      }
    });
  });

  group('M-QUAD 생성기 스모크', () {
    test('01 · 10 · 11 · 14 · 20 · 27 문제 생성', () {
      final gen = MiddleEquationGenerator();
      for (final id in [
        'M-QUAD-01',
        'M-QUAD-10',
        'M-QUAD-11',
        'M-QUAD-14',
        'M-QUAD-20',
        'M-QUAD-27',
        'M-QUAD-28',
      ]) {
        final ps = gen.generate(id, 4);
        expect(ps, isNotEmpty, reason: id);
        expect(ps.length, greaterThanOrEqualTo(3), reason: id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });

    test('28 해설은 DualPane · 공통인수O/X 순서 요약', () {
      final gen = MiddleEquationGenerator();
      final ps = gen.generate('M-QUAD-28', 10);
      expect(ps.length, 10);
      for (final p in ps) {
        final dual = DualPaneText.tryParse(p.explanation);
        expect(dual, isNotNull, reason: p.question);
        expect(dual!.left.contains('공통인수'), isTrue, reason: p.question);
        expect(
          dual.left.contains('공통인수O') || dual.left.contains('공통인수X'),
          isTrue,
          reason: dual.left,
        );
      }
      final joined = ps.map((p) => p.explanation).join('\n');
      expect(joined.contains('짝수 근의 공식'), isTrue);
      expect(joined.contains('근과 계수') || joined.contains('대입'), isTrue);
    });

    test('10 짝수계수 해설에 짝수 근의 공식', () {
      final gen = MiddleEquationGenerator();
      var sawEven = false;
      var sawOdd = false;
      for (var t = 0; t < 8 && !(sawEven && sawOdd); t++) {
        final ps = gen.generate('M-QUAD-10', 40);
        for (final p in ps) {
          final dual = DualPaneText.tryParse(p.explanation);
          if (dual == null) continue;
          if (dual.left.contains('짝수계수')) sawEven = true;
          if (dual.left.contains('홀수계수')) sawOdd = true;
        }
      }
      expect(sawEven, isTrue, reason: '짝수 계수 문항이 나와야 합니다');
      expect(sawOdd, isTrue, reason: '홀수 계수 문항이 나와야 합니다');
    });
  });
}
