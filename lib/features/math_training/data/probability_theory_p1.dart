// 신판 Word 기준 확률 개념 페이지 디스패처.
// 이식이 끝난 단원만 [pagesFor]에서 반환한다.
import 'package:morpheusmath/features/math_training/data/probability_unit01_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit02_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit03_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit04_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit05_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit06_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit07_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit08_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit09_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit10_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit11_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit12_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit13_theory_p1.dart';
import 'package:morpheusmath/features/math_training/data/probability_unit14_theory_p1.dart';

abstract final class ProbabilityTheoryP1 {
  static bool handles(String levelId) =>
      levelId == 'M-PR-01' ||
      levelId == 'M-PR-03' ||
      levelId == 'M-PR-04' ||
      levelId == 'M-PR-05' ||
      levelId == 'M-PR-18' ||
      levelId == 'M-PR-06' ||
      levelId == 'M-PR-19' ||
      levelId == 'M-PR-07' ||
      levelId == 'M-PR-10' ||
      levelId == 'M-PR-11' ||
      levelId == 'M-PR-14' ||
      levelId == 'M-PR-16' ||
      levelId == 'M-PR-15' ||
      levelId == 'M-PR-17';

  static List<String> pagesFor(String levelId) => switch (levelId) {
    'M-PR-01' => ProbabilityUnit01TheoryP1.pages(),
    'M-PR-03' => ProbabilityUnit02TheoryP1.pages(),
    'M-PR-04' => ProbabilityUnit03TheoryP1.pages(),
    'M-PR-05' => ProbabilityUnit04TheoryP1.pages(),
    'M-PR-18' => ProbabilityUnit05TheoryP1.pages(),
    'M-PR-06' => ProbabilityUnit06TheoryP1.pages(),
    'M-PR-19' => ProbabilityUnit07TheoryP1.pages(),
    'M-PR-07' => ProbabilityUnit08TheoryP1.pages(),
    'M-PR-10' => ProbabilityUnit09TheoryP1.pages(),
    'M-PR-11' => ProbabilityUnit10TheoryP1.pages(),
    'M-PR-14' => ProbabilityUnit11TheoryP1.pages(),
    'M-PR-16' => ProbabilityUnit12TheoryP1.pages(),
    'M-PR-15' => ProbabilityUnit13TheoryP1.pages(),
    'M-PR-17' => ProbabilityUnit14TheoryP1.pages(),
    _ => const <String>[],
  };

  static String? titleFor(String levelId) => switch (levelId) {
    'M-PR-01' => '확률1 (사건과 경우의 수)',
    'M-PR-03' => '확률2 (합의 법칙)',
    'M-PR-04' => '확률3 (곱의 법칙)',
    'M-PR-05' => '확률4 (한 줄로 세우기)',
    'M-PR-18' => '확률5 (숫자 카드로 수 만들기)',
    'M-PR-06' => '확률6 (대표 뽑기)',
    'M-PR-19' => '확률7 (색칠하는 방법)',
    'M-PR-07' => '확률8 (확률의 뜻과 성질)',
    'M-PR-10' => '확률9 (어떤 사건이 일어나지 않을 확률)',
    'M-PR-11' => '확률10 (사건 A 또는 B가 일어날 확률)',
    'M-PR-14' => '확률11 (두 사건이 동시에 일어날 확률)',
    'M-PR-16' => '확률12 (연속하여 꺼내는 경우의 확률)',
    'M-PR-15' => '확률13 (경우의 수와 확률 종합 [기본 모의])',
    'M-PR-17' => '확률14 (기댓값 — 실생활의 평균 [심화])',
    _ => null,
  };
}
