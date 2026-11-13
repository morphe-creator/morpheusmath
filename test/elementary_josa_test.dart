// 초등 문제 글의 조사·활용 오류 검사.
// 예: '조각를'(받침 뒤 를), '피자을'(받침 없는 말 뒤 을), '쓰으면', '공이(가)', '5/7조각',
// 풀이의 중복 등식('= 19/5 = 19/5'), 초등 글의 'LCM'/'GCD' 표기.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_text_polish.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/korean_josa.dart';

import 'support/korean_josa_checker.dart';

const _perLevel = 150;

/// 알려진 나쁜 표기 (문제·풀이 어디에도 나오면 안 됨)
final _knownBad = <String, RegExp>{
  '조사 괄호 표기': RegExp(r'\((?:가|를|을|이|은|는|와|과|으)\)'),
  '받침 뒤 를': RegExp(r'(?:조각|사탕|구슬|연필|공책|빵|떡|귤|병|컵|장|권|명)를(?=[\s,.?!]|$)'),
  '받침 없는 말 뒤 을': RegExp(r'(?:피자|사과|주스|우유|케이크|쿠키|자두|배|종이|밀가루)을(?=[\s,.?!]|$)'),
  '모음 줄기 + 으면': RegExp(r'(?:쓰|나누|주|마시|자르|따르|만들|사|오|가|보|타|하)으면'),
  '분수+조각': RegExp(r'\d+/\d+조각'),
  '중복 등식': RegExp(r'=\s*(\d+(?:\.\d+)?(?:/\d+)?)\s*=\s*\1(?![\d./])'),
  'LCM/GCD 영문 표기': RegExp(r'\b(?:LCM|GCD)\b'),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('조사 고르기', () {
    test('받침 유무·숫자·분수·단위', () {
      expect(eulReul('조각'), '조각을');
      expect(eulReul('피자'), '피자를');
      expect(iGa('공'), '공이');
      expect(iGa('쪽지'), '쪽지가');
      expect(eunNeun('3kg'), '3kg은');
      expect(eulReul('2L'), '2L를');
      expect(eulReul('10'), '10을');
      expect(eulReul('5/7'), '5/7를'); // 칠분의 오
      expect(eulReul('6/14'), '6/14을'); // 십사분의 육
      expect(euroRo('7'), '7로'); // 칠 (ㄹ 받침)
      expect(euroRo('3'), '3으로');
      expect(euroRo('2'), '2로');
      expect(gwaWa('조각'), '조각과');
      expect(gwaWa('피자'), '피자와');
    });

    test('-(으)면 활용', () {
      expect(verbMyeon('쓰'), '쓰면');
      expect(verbMyeon('나누'), '나누면');
      expect(verbMyeon('먹'), '먹으면');
      expect(verbMyeon('만들'), '만들면');
    });

    test('fixKoreanJosa 가 알려진 오류를 고침', () {
      expect(fixKoreanJosa('조각를 먹었다'), '조각을 먹었다');
      expect(fixKoreanJosa('피자을 먹었다'), '피자를 먹었다');
      expect(fixKoreanJosa('공이(가) 3개'), '공이 3개');
      expect(fixKoreanJosa('연필을 쓰으면'), '연필을 쓰면');
      expect(fixKoreanJosa('사탕을 나누으면'), '사탕을 나누면');
      expect(fixKoreanJosa('3 를 더하면'), '3을 더하면');
    });

    test('중복 등식 정리', () {
      expect(collapseDuplicateEqualities('7/5 + 12/5 = 19/5 = 19/5'), '7/5 + 12/5 = 19/5');
      expect(collapseDuplicateEqualities('2×1 = 2 = 2'), '2×1 = 2');
      expect(collapseDuplicateEqualities('14/12 = 7/6'), '14/12 = 7/6');
      expect(collapseDuplicateEqualities('= 2 = 23'), '= 2 = 23');
    });

    test('검사기 자체 점검', () {
      expect(findJosaIssues('조각를 먹었습니다.'), isNotEmpty);
      expect(findJosaIssues('피자을 먹었습니다.'), isNotEmpty);
      expect(findJosaIssues('공이(가) 있습니다.'), isNotEmpty);
      expect(findJosaIssues('연필을 쓰으면'), isNotEmpty);
      expect(findJosaIssues('0.8 를 더하면'), isNotEmpty);
      expect(findJosaIssues('피자 한 판의 5/7가 남아 있었는데 1/7을 먹었습니다.'), isEmpty);
      expect(findJosaIssues('주스 8/7 L 중에서 3/7 L를 마셨습니다.'), isEmpty);
    });
  });

  test('초등 전 레벨 문제·풀이에 조사·활용 오류가 없음', () {
    final levels = allSkillLevels
        .where((l) => l.gradeBand == GradeBand.elementary)
        .toList();
    expect(levels, isNotEmpty);
    final g = MathProblemGenerator();
    final problems = <String>[];
    for (final l in levels) {
      for (final p in g.generate(l.id, _perLevel)) {
        final q = p.question.replaceAll('\n', ' / ');
        for (final i in findJosaIssues(p.question)) {
          problems.add('${l.id} [문제] $i | $q');
        }
        for (final i in findJosaIssues(p.explanation)) {
          problems.add('${l.id} [풀이] $i | $q');
        }
        _knownBad.forEach((name, re) {
          for (final field in [p.question, p.explanation]) {
            final m = re.firstMatch(field);
            if (m != null) {
              problems.add('${l.id} $name «${m.group(0)}» | $q');
              break;
            }
          }
        });
      }
    }
    expect(
      problems,
      isEmpty,
      reason: problems.take(40).join('\n'),
    );
  });
}
