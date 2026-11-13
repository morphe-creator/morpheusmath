import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

const ids = <String>[
  'H-SET-01',
  'H-SET-02',
  'H-SET-03',
  'H-SET-04',
  'H-SET-05',
  'H-SET-06',
  'H-SET-07',
  'H-SET-08',
  'H-PROP-01',
  'H-PROP-02',
  'H-PROP-03',
  'H-PROP-04',
  'H-PROP-05',
  'H-PROP-06',
  'H-PROP-07',
  'H-PROP-08',
  'H-PROP-09',
  'H-PROP-10',
];

void main() {
  group('H-SET · H-PROP 개념 정리 dual', () {
    test('18 ID hasTheory · 4+ dual · 제목', () {
      for (final id in ids) {
        expect(HighCommonMath2TheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighCommonMath2TheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          expect(
            p.contains('<<<LEFT>>>') || DualPaneText.tryParse(p) != null,
            isTrue,
            reason: id,
          );
        }
        final title = HighCommonMath2TheoryPages.headerTitle(id);
        expect(title.trim(), isNotEmpty, reason: id);
        expect(title, isNot(equals('공통수학2 — 개념 정리')), reason: id);
      }
      expect(HighCommonMath2TheoryPages.hasTheory('H-SET-09'), isFalse);
      expect(HighCommonMath2TheoryPages.pagesFor('H-SET-09'), isEmpty);
    });

    test('사용자 문구에 A^c · ^2 없음', () {
      for (final id in ids) {
        final j = HighCommonMath2TheoryPages.pagesFor(id).join('\n');
        expect(j.contains('A^c'), isFalse, reason: id);
        expect(j.contains('^2'), isFalse, reason: id);
      }
    });

    test('H-SET-01 대화·왜 톤 (공식 나열만 아님)', () {
      final j = HighCommonMath2TheoryPages.pagesFor('H-SET-01').join('\n');
      expect(j.contains('앞에서'), isTrue);
      expect(j.contains('대화'), isTrue);
      expect(j.contains('왜'), isTrue);
      expect(j.contains('반례') || j.contains('실수'), isTrue);
      expect(j.contains('예쁘다'), isTrue);
      expect(j.contains('5의 약수'), isTrue);
    });

    test('SET-04·07 학생용 설명에 onlyA 같은 내부 이름을 쓰지 않는다', () {
      for (final id in ['H-SET-04', 'H-SET-07']) {
        final j = HighCommonMath2TheoryPages.pagesFor(id).join('\n');
        expect(j.contains('onlyA'), isFalse, reason: id);
        expect(j.contains('onlyB'), isFalse, reason: id);
        expect(j.contains('A에만'), isTrue, reason: id);
      }
      final gen = HighSetPropositionGenerator(random: Random(4));
      for (final p in gen.generate('H-SET-04', 30)) {
        expect(p.explanation.contains('onlyA'), isFalse, reason: p.explanation);
        expect(
          p.explanation.contains('only B'),
          isFalse,
          reason: p.explanation,
        );
      }
      for (final p in gen.generate('H-SET-07', 24)) {
        expect(p.explanation.contains('onlyA'), isFalse, reason: p.explanation);
      }
    });

    test('SET-04·05·06·07 역할이 갈림', () {
      final s4 = HighCommonMath2TheoryPages.pagesFor('H-SET-04').join();
      final s5 = HighCommonMath2TheoryPages.pagesFor('H-SET-05').join();
      final s6 = HighCommonMath2TheoryPages.pagesFor('H-SET-06').join();
      final s7 = HighCommonMath2TheoryPages.pagesFor('H-SET-07').join();
      expect(s4.contains('합집합') || s4.contains('∪'), isTrue);
      expect(s5.contains('여집합'), isTrue);
      expect(s5.contains('차집합'), isTrue);
      expect(s6.contains('드모르간 법칙'), isTrue);
      expect(s6.contains('벤 다이어그램'), isTrue);
      expect(s6.contains('여 Aᶜ'), isFalse);
      expect(s6.contains('벤 색칠'), isFalse);
      expect(s7.contains('역산') || s7.contains('세 칸'), isTrue);
    });

    test('PROP-05·06·07 역할이 갈림', () {
      final p5 = HighCommonMath2TheoryPages.pagesFor('H-PROP-05').join();
      final p6 = HighCommonMath2TheoryPages.pagesFor('H-PROP-06').join();
      final p7 = HighCommonMath2TheoryPages.pagesFor('H-PROP-07').join();
      expect(p5.contains('대우') && p5.contains('역'), isTrue);
      expect(p6.contains('충분') && p6.contains('필요'), isTrue);
      expect(p7.contains('귀류'), isTrue);
    });

    test('H-PROP 오른쪽은 수를 넣어 말하는 반말이다', () {
      String rightOf(String id) => HighCommonMath2TheoryPages.pagesFor(
        id,
      ).map((p) => DualPaneText.tryParse(p)!.right).join('\n');

      final p1 = rightOf('H-PROP-01');
      expect(p1.contains('x=2와 x=0을 각각 대입해보면'), isTrue);
      expect(p1.contains('0+1=3이 아니니까 거짓이야'), isTrue);
      expect(p1.contains('구분할 수 없기 때문에 명제가 아니야'), isTrue);
      expect(p1.contains('오늘은 월요일이다는 명제일까'), isTrue);
      expect(p1.contains('맥락 의존적인 명제'), isTrue);
      expect(p1.contains('참과 거짓이 모두 가능하다고 해서 명제가 아닌 것은 아니야'), isTrue);
      expect(p1.contains('여기는 학교이다'), isTrue);
      expect(p1.contains('나는 학생이다'), isTrue);
      expect(p1.contains('대한민국의 수도는 서울이다'), isTrue);
      expect(p1.contains('8은 홀수이다'), isTrue);
      expect(p1.contains('오늘 최고 기온'), isFalse);
      expect(p1.contains('이 식당은 맛있다'), isFalse);

      for (var n = 1; n <= 8; n++) {
        final id = 'H-PROP-0$n';
        final right = rightOf(id);
        expect(right.contains('입니다'), isFalse, reason: id);
        expect(right.contains('합니다'), isFalse, reason: id);
        expect(right.contains('쉬운 말'), isFalse, reason: id);
        expect(right.contains('같이 풀어'), isFalse, reason: id);
      }

      final p4 = rightOf('H-PROP-04');
      expect(p4.contains('어떤 학생은 합격하지 않았다'), isTrue);
      expect(p4.contains('x≤0'), isTrue);

      final spoken5 = rightOf('H-PROP-05');
      expect(spoken5.contains('−2'), isTrue);
      expect(spoken5.contains('대우'), isTrue);
      expect(spoken5.contains('역'), isTrue);
    });
  });

  group('H-SET · H-PROP 생성기 스모크', () {
    test('H-PROP 문제 해설은 수를 넣어 말하는 반말이다', () {
      final gen = HighSetPropositionGenerator(random: Random(3));
      for (var n = 1; n <= 8; n++) {
        final id = 'H-PROP-0$n';
        final ps = gen.generate(id, 36);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          final parsed = DualPaneText.tryParse(p.explanation);
          expect(parsed, isNotNull, reason: '$id ${p.question}');
          final right = parsed!.right;
          expect(right.contains('입니다'), isFalse, reason: '$id $right');
          expect(right.contains('합니다'), isFalse, reason: '$id $right');
          expect(right.contains('→'), isFalse, reason: '$id $right');
        }
      }
      final spoken = gen.generate('H-PROP-01', 40);
      expect(spoken.any((p) => p.explanation.contains('명제가 아니야')), isTrue);
      const contextBound = ['오늘은', '그 사람', '이 수는', '이 식당', '오늘 기분', '오늘 최고'];
      for (var seed = 0; seed < 8; seed++) {
        final ps = HighSetPropositionGenerator(
          random: Random(seed),
        ).generate('H-PROP-01', 48);
        for (final p in ps) {
          final text = '${p.question}\n${p.explanation}';
          for (final phrase in contextBound) {
            expect(text.contains(phrase), isFalse, reason: p.question);
          }
        }
      }
    });

    test('H-SET-01 · H-SET-06 · H-PROP-01 · H-PROP-05 문제 생성', () {
      final gen = HighSetPropositionGenerator();
      for (final id in ['H-SET-01', 'H-SET-06', 'H-PROP-01', 'H-PROP-05']) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });

    test('H-PROP-01 · H-PROP-03 이진 문항은 isOxQuiz O/X', () {
      final gen = HighSetPropositionGenerator(random: Random(7));
      final p01 = gen.generate('H-PROP-01', 24);
      final p03 = gen.generate('H-PROP-03', 24);
      final ox01 = p01.where((p) => p.question.contains('(O/X)')).toList();
      final ox03 = p03.where((p) => p.question.contains('(O/X)')).toList();
      expect(ox01, isNotEmpty);
      expect(ox03, isNotEmpty);
      for (final p in [...ox01, ...ox03]) {
        expect(p.isOxQuiz, isTrue, reason: p.question);
        expect(['O', 'X'], contains(p.answer), reason: p.question);
        expect(hidesAnswerInputTabs(p), isTrue, reason: p.question);
      }
      for (final p in [...p01, ...p03]) {
        expect(['예', '아니오', '참', '거짓'], isNot(contains(p.answer)));
      }
    });

    test('H-SET-01 집합 판별 OX는 isOxQuiz O/X', () {
      final gen = HighSetPropositionGenerator(random: Random(11));
      final ps = gen.generate('H-SET-01', 40);
      final ox = ps.where((p) => p.isOxQuiz).toList();
      expect(ox, isNotEmpty);
      for (final p in ox) {
        expect(['O', 'X'], contains(p.answer), reason: p.question);
        expect(p.question.contains('집합이다'), isTrue, reason: p.question);
        expect(hidesAnswerInputTabs(p), isTrue, reason: p.question);
      }
    });

    test('H-SET-03에 멱집합 표현 없음 (교과 범위 밖)', () {
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-SET-03'),
        isNot(contains('멱집합')),
      );
      expect(
        HighCommonMath2TheoryPages.headerTitle('H-SET-03'),
        contains('부분집합 개수'),
      );
      expect(highSetSkillLevels[2].titleKo, isNot(contains('멱집합')));
      expect(highSetSkillLevels[2].titleKo, contains('부분집합 개수'));

      final theory = HighCommonMath2TheoryPages.pagesFor('H-SET-03').join('\n');
      expect(theory.contains('멱집합'), isFalse);
      expect(theory.contains('P(A)'), isFalse);

      final gen = HighSetPropositionGenerator(random: Random(3));
      for (final p in gen.generate('H-SET-03', 40)) {
        expect(p.question.contains('멱집합'), isFalse, reason: p.question);
        expect(p.explanation.contains('멱집합'), isFalse, reason: p.explanation);
      }
    });

    test('H-SET-03 문제 풀이 {1, 2}에 치우치지 않고 고유 문항이 많다', () {
      final gen = HighSetPropositionGenerator(random: Random(11));
      final ps = gen.generate('H-SET-03', 48);
      expect(ps.length, 48);
      expect(
        ps.map((p) => p.question).toSet().length,
        greaterThanOrEqualTo(24),
      );
      final only12Equal = ps
          .where(
            (p) =>
                p.question.contains('A = {1, 2}, B = {2, 1}') ||
                p.question.contains('A = {1, 2}, B = {1, 2}'),
          )
          .length;
      expect(only12Equal, lessThan(6));
      expect(ps.any((p) => p.question.contains('진부분집합')), isTrue);
      expect(ps.any((p) => p.question.contains('포함하는 것')), isTrue);
      expect(ps.any((p) => p.question.contains('∅ ⊂')), isTrue);
    });

    test('H-SET-03 상등·H-PROP-02 진리집합은 객관식(키패드 입력 불가 방지)', () {
      final gen = HighSetPropositionGenerator(random: Random(3));
      final s03 = gen.generate('H-SET-03', 40);
      final equal = s03.where((p) => p.question.contains('A와 B의 관계는')).toList();
      expect(equal, isNotEmpty);
      for (final p in equal) {
        expect(['1', '2', '3', '4'], contains(p.answer), reason: p.question);
        expect(p.question.contains('A = B'), isTrue, reason: p.question);
        expect(multipleChoiceOptionCount(p), 4, reason: p.question);
      }

      final p02 = gen.generate('H-PROP-02', 40);
      final truth = p02.where((p) => p.question.contains('진리집합은?')).toList();
      expect(truth, isNotEmpty);
      for (final p in truth) {
        expect(['1', '2', '3', '4'], contains(p.answer), reason: p.question);
        expect(
          RegExp(r'\{[−-]?\d+(,\s*[−-]?\d+)*\}').hasMatch(p.question),
          isTrue,
          reason: p.question,
        );
        expect(multipleChoiceOptionCount(p), 4, reason: p.question);
      }
    });
  });
}
