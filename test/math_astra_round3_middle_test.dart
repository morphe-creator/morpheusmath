import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1_algebra.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term1_linear.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term2_similar.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_term1_factor.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

void require(bool value, String name) {
  if (!value) throw StateError(name);
}

ElemStage stage(ElemUnit u, String type) =>
    u.allTrees.expand((t) => t.stages).singleWhere((s) => s.typeId == type);

int parseNum(String x) => int.parse(x.replaceAll('−', '-'));

const snippets = <String, (String, List<String>)>{
  'm1-letter': ('중1-문식-01', ['x ÷ 3은 {x/3}', '3 × (−2) = −6']),
  'm1-equation': ('중1-일방-01', ['모든 x가 만족하는 0 = 0', '0이 아닌 같은 수']),
  'm1-construct': (
    '중1-작도-01',
    ['만나는 점 하나를 Q', 'AB 길이의 절반보다 큰', 'O와 다른 교점 P', '반직선 OP'],
  ),
  'm2-linfn': ('중2-일차함수-01', ['정해지므로 함수지만', '새 그래프의 식은 y = 2x + 3']),
  'm2-similar': ('중2-닮음-01', ['닮음비 1 : 1', '합동인 두 정사각형도 닮았어']),
  'm3-quadeq': (
    '중3-이차방정식-01',
    ['양변이 같은지', '우변을 0으로 만든 식', 'x = 3 또는 x = −4', '길이는 양수'],
  ),
  'm3-trig': (
    '중3-삼각비-01',
    ['앞의 예와 다른 직각삼각형', 'AB = 5 cm, BC = 4 cm, AC = 3 cm'],
  ),
};

void main() {
  for (final MapEntry(:key, value: (id, expected)) in snippets.entries) {
    test('$key uses the corrected lesson text in the app data parser', () {
      final raw = File('docs/elementary_concepts/$key.md').readAsStringSync();
      final plan = ElemConceptMarkdown.parseDocument(raw)
          .singleWhere((l) => l.treeId == id)
          .plan!;
      final voice = plan.steps
          .expand((s) => s.beats)
          .map((b) => b.speech)
          .join('\n');
      for (final sample in expected) {
        require(voice.contains(sample), '$key missing $sample');
      }
    });
  }

  test('the concept summaries match the revised scope', () {
    require(unitM1Letter.trees.first.summary.contains('나누는 수를 분모'), 'letter');
    require(unitM1Equation.trees.first.summary.contains('해가 그대로'), 'equation');
    require(
      unitM2Similar.trees.first.summary.contains('1 : 1도 가능'),
      'similarity',
    );
  });

  test(
    'C038 and C040–C042 leave answers intact and repair the presentations',
    () {
      final c38 = stage(unitM1Letter, 'M1-LET-01-C').gen(Random(20330440), 1);
      require(
        c38.answer == '9a' && c38.prompt.contains('곱 9 × a에서'),
        c38.prompt,
      );
      require(c38.prompt.contains('수를 문자 앞에 쓰는 약속'), c38.prompt);
      final equations = stage(unitM1Equation, 'M1-EQ-01-C');
      final c40 = equations.gen(Random(20330500), 0);
      final c41 = equations.gen(Random(20330501), 1);
      final c42 = equations.gen(Random(20330502), 2);
      require(
        c40.prompt == 'x − 3 = −13의 해는?' && c40.answer == '-10',
        c40.prompt,
      );
      require(c40.explanation.contains('양변에 3을 더하면'), c40.explanation);
      require(c41.prompt == '−4x = −12의 해는?' && c41.answer == '3', c41.prompt);
      require(c41.explanation.contains('−4로 나눠요'), c41.explanation);
      require(
        c42.prompt == '−9x + 11 = −7에서 x = −1일 때, 왼쪽 식의 값은?' &&
            c42.answer == '20',
        c42.prompt,
      );
      require(
        c42.explanation.contains('우변은 −7') &&
            c42.explanation.contains('대입한 −1은 이 방정식의 해가 아니에요.'),
        c42.explanation,
      );
    },
  );

  test('C049 and C052 keep the same seeds and the same keys', () {
    final c49 = stage(unitM2Linfn, 'M2-LIN-01-C').gen(Random(20340561), 0);
    require(c49.answer == '자연수 x의 약수 y', c49.prompt);
    require(c49.explanation.contains('1, 2, 3, 6'), c49.explanation);
    final c52 = stage(unitM3Factor, 'M3-FAC-01-C').gen(Random(20350439), 0);
    require(
      c52.answer == '-10' && c52.prompt.contains('(x − 5)^{2}'),
      c52.prompt,
    );
    require(c52.prompt.contains('전개하여'), c52.prompt);
  });

  test(
    'the equation explanation is chosen by the actual equality, not a guess',
    () {
      final eq = stage(unitM1Equation, 'M1-EQ-01-C');
      final read = RegExp(
        r'^([−-]?\d+)x [−+] \d+ = ([−-]?\d+)에서 x = ([−-]?\d+)일 때,',
      );
      var trueCase = 0, falseCase = 0;
      for (var seed = 0; seed < 180; seed++) {
        final p = eq.gen(Random(seed), 2);
        final m = read.firstMatch(p.prompt)!;
        final rhs = parseNum(m[2]!);
        if (rhs == int.parse(p.answer)) {
          trueCase++;
          require(p.explanation.contains('이 방정식의 해예요.'), p.explanation);
        } else {
          falseCase++;
          require(p.explanation.contains('이 방정식의 해가 아니에요.'), p.explanation);
        }
      }
      require(trueCase > 0 && falseCase > 0, 'need both branches');
    },
  );

  test(
    'all four function distractor explanations include a counterexample',
    () {
      final gen = stage(unitM2Linfn, 'M2-LIN-01-C');
      const expected = {
        '자연수 x의 약수 y': '1, 2, 3, 6',
        '자연수 x보다 작은 홀수 y': '1과 3',
        '절댓값이 x인 수 y': '−2와 2',
        '자연수 x의 배수 y': '3도 있고 6도',
      };
      final seen = <String>{};
      for (var seed = 0; seed < 180; seed++) {
        final p = gen.gen(Random(seed), 0);
        seen.add(p.answer);
        require(p.explanation.contains(expected[p.answer]!), p.explanation);
        require(p.choices!.where((x) => x == p.answer).length == 1, p.prompt);
        require(p.choices!.every((x) => !x.contains('똑같이 나누어')), p.prompt);
      }
      require(
        seen.length == expected.length,
        'need all 4 counterexample branches',
      );
    },
  );
}
