// 초등 전 레벨(add_/sub_/mul_/div_/div_adv_, E- 보강 레벨) 문제를 많이 만들어
// 문제 글에서 정답을 다시 계산해 보고, 틀린 정답·잘못된 대분수·지저분한 수 표기 등을 찾습니다.
// 식으로 읽을 수 없는 문장제는 건너뛰고 개수만 셉니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

import 'support/elementary_answer_checker.dart';

const _batches = 4;
const _perBatch = 50; // 레벨마다 200문제

/// 음수 답이 의도된 레벨 (수직선 단원)
const _negativeAllowed = {'E-NUM-04'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('정답 비교는 끝자리 0 표기와 무관 (15 = 15.0, 0.7 = 0.70)', () {
    expect(numericAnswersEqual('15', '15.0'), isTrue);
    expect(numericAnswersEqual('15.0', '15'), isTrue);
    expect(numericAnswersEqual('0.7', '0.70'), isTrue);
    expect(numericAnswersEqual('0.70', '0.7'), isTrue);
    expect(numericAnswersEqual('30', '30.0'), isTrue);
  });

  test('검사기 자체 점검', () {
    expect(invalidMixedNumbers('2 6/5 ÷ 3'), ['2 6/5']);
    expect(invalidMixedNumbers('2 1/5 ÷ 3'), isEmpty);
    expect(checkProblem('6 ÷ 0.2 = ?', '3.0').status, CheckStatus.mismatch);
    expect(checkProblem('6 ÷ 0.2 = ?', '30').status, CheckStatus.ok);
    expect(checkProblem('□/20 = 3/5 ÷ 4 일 때 □는?', '3').status, CheckStatus.ok);
    expect(checkProblem('0.01 + 0.5 = ?', '0.61').status, CheckStatus.mismatch);
    expect(checkProblem('43 ÷ 6 = ?', '7R1').status, CheckStatus.ok);
    expect(isUncleanNumber('15.0'), isTrue);
    expect(isUncleanNumber('15'), isFalse);
    expect(
      fractionAnswerWithoutFractionInQuestion('케이크 8조각에서 6조각을 먹으면?', '2/13'),
      isTrue,
    );
  });

  test(
    '초등 전 레벨: 문제와 정답이 서로 맞음',
    () {
      final levels = allSkillLevels
          .where((l) => l.gradeBand == GradeBand.elementary)
          .toList();
      final generator = MathProblemGenerator();
      final counts = <CheckStatus, int>{};
      final failures = <String>[];
      var total = 0;

      for (final level in levels) {
        final id = level.id;
        final basic = RegExp(r'^(add|sub)_').hasMatch(id);
        for (var b = 0; b < _batches; b++) {
          for (final p in generator.generate(id, _perBatch)) {
            total++;
            final q = p.question.replaceAll('\n', ' / ');
            final r = checkProblem(p.question, p.answer);
            counts[r.status] = (counts[r.status] ?? 0) + 1;
            if (r.status == CheckStatus.mismatch) {
              failures.add('[$id] 정답 불일치: $q → ${p.answer} '
                  '(계산 ${r.expected} / 정답 ${r.actual}, ${r.how})');
            }
            for (final t in [p.question, p.answer, p.explanation]) {
              final bad = invalidMixedNumbers(t);
              if (bad.isNotEmpty) {
                failures.add('[$id] 잘못된 대분수 ${bad.join(', ')}: $q → ${p.answer}');
                break;
              }
            }
            if (isUncleanNumber(p.answer, question: p.question)) {
              failures.add('[$id] 지저분한 수 표기: $q → ${p.answer}');
            }
            final av = parseAnswer(p.question, p.answer);
            if (av != null && av.unit.isNotEmpty && p.answer.contains('/')) {
              failures.add('[$id] 분수 답에 단위가 붙어 입력 비교 실패: $q → ${p.answer}');
            }
            if (av != null && av.value.n < 0 && !_negativeAllowed.contains(id)) {
              failures.add('[$id] 초등 음수 답: $q → ${p.answer}');
            }
            if (basic && fractionAnswerWithoutFractionInQuestion(p.question, p.answer)) {
              failures.add('[$id] 문장제에 분수가 없음(분모 누락): $q → ${p.answer}');
            }
          }
        }
      }

      final unique = failures.toSet().toList();
      // ignore: avoid_print
      print('초등 레벨 ${levels.length}개, 문제 $total개 검사 | '
          '재계산 일치 ${counts[CheckStatus.ok] ?? 0}, '
          '불일치 ${counts[CheckStatus.mismatch] ?? 0}, '
          '낱말 추정 불일치(참고) ${counts[CheckStatus.wordHeuristicMiss] ?? 0}, '
          '식으로 못 읽음 ${counts[CheckStatus.unparsed] ?? 0}, '
          '숫자 아닌 답 ${counts[CheckStatus.nonNumericAnswer] ?? 0}, '
          '분자/분모 묻기 ${counts[CheckStatus.special] ?? 0}');

      expect(levels.length, greaterThan(200));
      expect(counts[CheckStatus.ok] ?? 0, greaterThan(10000));
      expect(unique, isEmpty, reason: unique.take(40).join('\n'));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
