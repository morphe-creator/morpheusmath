import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

import 'math_diagnostic_test_helpers.dart';

void main() {
  test('삼각함수 그래프 단원은 도형 분류여도 함수 축이다', () {
    final level = diagLevel(
      id: 'H-GEO-06',
      category: OperationCategory.trigonometry,
      tab: MathSkillTab.geometry,
      band: GradeBand.high,
    );
    expect(diagnosticAxisOf(level), MathDiagnosticAxis.function);
    expect(isHighGeoFunctionOverride('H-GEO-06'), isTrue);
    expect(isHighGeoFunctionOverride('H-GEO-02'), isFalse);
  });

  test('연산·식·방정식·함수·도형·확통 분류가 각 축으로 간다', () {
    expect(
      diagnosticAxisOfCategory(OperationCategory.addition),
      MathDiagnosticAxis.number,
    );
    expect(
      diagnosticAxisOfCategory(OperationCategory.factorization),
      MathDiagnosticAxis.expression,
    );
    expect(
      diagnosticAxisOfCategory(OperationCategory.quadraticEquation),
      MathDiagnosticAxis.equation,
    );
    expect(
      diagnosticAxisOfCategory(OperationCategory.linearFunction),
      MathDiagnosticAxis.function,
    );
    expect(
      diagnosticAxisOfCategory(OperationCategory.triangleSimilarity),
      MathDiagnosticAxis.geometry,
    );
    expect(
      diagnosticAxisOfCategory(OperationCategory.probability),
      MathDiagnosticAxis.data,
    );
  });

  test('확통 축은 레이더에 넣지 않고, 속도는 계산형만 뽑는다', () {
    expect(MathDiagnosticAxis.data.onRadar, isFalse);
    expect(MathDiagnosticAxis.speed.onRadar, isTrue);
    expect(MathDiagnosticAxis.function.onRadar, isTrue);

    final add = diagLevel(id: 'E-ADD-01', category: OperationCategory.addition);
    final fn = diagLevel(
      id: 'M-LIN-01',
      category: OperationCategory.linearFunction,
      tab: MathSkillTab.functions,
    );
    final pattern = diagLevel(id: 'E-PAT-01', category: OperationCategory.pattern);
    expect(isSpeedEligible(add), isTrue);
    expect(isSpeedEligible(fn), isFalse);
    expect(isSpeedEligible(pattern), isFalse);
  });

  test('막대 색은 학습지 톤이고 우주풍 시안을 쓰지 않는다', () {
    expect(MathDiagnosticAxis.number.barColorValue, 0xFF287BC1);
    expect(
      MathDiagnosticAxis.values.map((a) => a.barColorValue),
      isNot(contains(0xFF7DD3FC)),
    );
  });

  test('이해 라벨 기준은 80/50이다', () {
    expect(understandingLabel(80), '높음');
    expect(understandingLabel(79.9), '보통');
    expect(understandingLabel(50), '보통');
    expect(understandingLabel(49.9), '낮음');
    expect(difficultyWeight(1), 1.0);
    expect(difficultyWeight(2), 1.5);
    expect(difficultyWeight(3), 2.0);
  });
}
