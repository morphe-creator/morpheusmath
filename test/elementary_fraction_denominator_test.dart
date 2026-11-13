// 초등 분수 문제의 분모 범위(20 이하)와 깔끔한 분수 표기를 지킵니다.
// - 문제·정답: 보이는 모든 분수의 분모가 20 이하
// - 풀이: 분모 20 이하 (예외: 소수·백분율을 분수로 바꿀 때의 자릿값 분모 100, 1000)
// - 문제: 약분되는 분수(22/11, 2/6 등)를 그대로 내지 않음
//   (약분·기약분수 연습 문제, '약분 전' 묻기, 통분한 식 'a/b + c/d = 통분식'은 예외)
// - 정답: 기약분수 (E-FM-03 '약분하지 않고 그대로' 레벨 등 의도된 경우 제외)
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/elementary_problem_guidelines.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 레벨마다 400문제를 한 번에 생성한다. 기초 생성기는 문제 번호로 시드를 정하므로
/// 같은 개수로 여러 번 부르면 같은 문제가 되풀이된다.
const _perLevel = 400;

final _fraction = RegExp(r'(?<![\d.])(\d+)\s*/\s*(\d+)(?![\d.])');

/// 소수·백분율 → 분수 풀이의 자릿값 분모 (풀이에만 허용)
const _placeValueDenominators = {100, 1000};

/// 통분한 식: 'a/b + c/d = e/f + g/f = ?' 의 오른쪽 통분식
final _commonDenominatorChain = RegExp(
  r'=\s*\d+/\d+\s*[+−-]\s*\d+/\d+\s*=\s*\?',
);

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

Iterable<(int, int, String)> _fractions(String text) sync* {
  for (final m in _fraction.allMatches(text)) {
    yield (int.parse(m[1]!), int.parse(m[2]!), m[0]!);
  }
}

bool _reductionExercise(String q) =>
    q.contains('약분') || q.contains('기약') || q.contains('그대로');

void main() {
  test('분모 검사기 자체 점검', () {
    expect(_fractions('7/16 + 3/5').map((f) => f.$2), [16, 5]);
    expect(_fractions('0.5/2').toList(), isEmpty);
    expect(_fractions('2 1/5 ÷ 3').map((f) => f.$3), ['1/5']);
    expect(
      _commonDenominatorChain.hasMatch('1/3 + 1/2 = 2/6 + 3/6 = ?'),
      isTrue,
    );
    expect(maxElementaryDenominator, 20);
  });

  test(
    '초등 분수: 분모 20 이하, 약분되는 분수 없이 깔끔하게',
    () {
      final levels = allSkillLevels
          .where((l) => l.gradeBand == GradeBand.elementary)
          .toList();
      final generator = MathProblemGenerator();
      final failures = <String>{};
      final perLevel = <String, int>{};
      var withFractions = 0;

      for (final level in levels) {
        final id = level.id;
        for (final p in generator.generate(id, _perLevel)) {
          final q = p.question.replaceAll('\n', ' / ');
          final e = p.explanation.replaceAll('\n', ' / ');
          var hasFraction = false;
          void fail(String msg) {
            failures.add('[$id] $msg: $q → ${p.answer}');
            perLevel[id] = (perLevel[id] ?? 0) + 1;
          }

          for (final (_, d, s) in _fractions(p.question)) {
            hasFraction = true;
            if (d > maxElementaryDenominator) fail('문제 분모 > 20 ($s)');
          }
          for (final (n, d, s) in _fractions(p.answer)) {
            hasFraction = true;
            if (d > maxElementaryDenominator) fail('정답 분모 > 20 ($s)');
            if (n > 0 &&
                d > 0 &&
                _gcd(n, d) != 1 &&
                id != 'E-FM-03' &&
                !_reductionExercise(p.question)) {
              fail('정답이 기약분수가 아님 ($s)');
            }
          }
          for (final (_, d, s) in _fractions(p.explanation)) {
            if (d > maxElementaryDenominator &&
                !_placeValueDenominators.contains(d)) {
              fail('풀이 분모 > 20 ($s | $e)');
            }
          }
          if (!_reductionExercise(p.question)) {
            final shown = p.question.replaceAll(_commonDenominatorChain, '');
            for (final (n, d, s) in _fractions(shown)) {
              if (n > 0 && d > 0 && _gcd(n, d) != 1) {
                fail('문제에 약분되는 분수 ($s)');
              }
            }
          }
          if (hasFraction) withFractions++;
        }
      }

      // ignore: avoid_print
      print('초등 레벨 ${levels.length}개 × $_perLevel문제, '
          '분수가 보이는 문제 $withFractions개 | 위반 ${failures.length}건 '
          '${perLevel.isEmpty ? '' : perLevel}');
      expect(withFractions, greaterThan(5000));
      expect(failures, isEmpty, reason: failures.take(40).join('\n'));
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
