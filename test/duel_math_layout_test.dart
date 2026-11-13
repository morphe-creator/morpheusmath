import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_math_layout.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  DuelQuestion q({
    Map<String, dynamic> geometry = const {},
    Map<String, dynamic> function = const {},
  }) => DuelQuestion(
    id: 'q',
    prompt: '발문',
    sentence: '',
    options: const ['1', '2', '3', '4'],
    correctIndex: 0,
    geometry: geometry,
    function: function,
  );

  test('도형이나 그래프가 있으면 오른쪽 칸에 둔다', () {
    expect(
      DuelMathLayout.visualOnRight(hasGeometry: true, showGraph: false),
      isTrue,
    );
    expect(
      DuelMathLayout.visualOnRight(hasGeometry: false, showGraph: true),
      isTrue,
    );
    expect(
      DuelMathLayout.fromQuestion(q(geometry: const {'kind': 'triangle'})),
      isTrue,
    );
    expect(
      DuelMathLayout.fromQuestion(
        q(function: const {'kind': 'slopeFromGraph', 'showGraph': true}),
      ),
      isTrue,
    );
    expect(
      DuelMathLayout.fromQuestion(q(function: const {'kind': 'slopeRank'})),
      isTrue,
    );
  });

  test('도형과 그래프가 없으면 보기를 오른쪽 정답란에 둔다', () {
    expect(
      DuelMathLayout.visualOnRight(hasGeometry: false, showGraph: false),
      isFalse,
    );
    expect(DuelMathLayout.fromQuestion(q()), isFalse);
    expect(
      DuelMathLayout.fromQuestion(
        q(function: const {'kind': 'linearIdentify', 'showGraph': false}),
      ),
      isFalse,
    );
  });

  test('도형이 있으면 그래프를 숨겨도 오른쪽 칸을 쓴다', () {
    expect(
      DuelMathLayout.fromQuestion(
        q(
          geometry: const {'kind': 'triangle'},
          function: const {'kind': 'linearIdentify', 'showGraph': false},
        ),
      ),
      isTrue,
    );
  });

  test('연산 풀이와 같은 좌우 너비', () {
    expect(DuelMathLayout.leftFlex(highSchoolTablet: false), 1);
    expect(DuelMathLayout.rightFlex(highSchoolTablet: false), 1);
    expect(DuelMathLayout.leftFlex(highSchoolTablet: true), 2);
    expect(DuelMathLayout.rightFlex(highSchoolTablet: true), 3);
  });

  test('태블릿에서 고른 단원이 모두 고등일 때만 오른쪽을 넓힌다', () {
    GradeBand? high(String id) => GradeBand.high;
    expect(
      DuelMathLayout.isHighSchoolTablet(
        tablet: true,
        stageIds: const ['H-EQ-01', 'H-FN-02'],
        gradeOf: high,
      ),
      isTrue,
    );
    expect(
      DuelMathLayout.isHighSchoolTablet(
        tablet: false,
        stageIds: const ['H-EQ-01'],
        gradeOf: high,
      ),
      isFalse,
    );
    expect(
      DuelMathLayout.isHighSchoolTablet(
        tablet: true,
        stageIds: const <String>[],
        gradeOf: high,
      ),
      isFalse,
    );
    expect(
      DuelMathLayout.isHighSchoolTablet(
        tablet: true,
        stageIds: const ['H-EQ-01', 'M-EQ-01'],
        gradeOf: (id) =>
            id.startsWith('H-') ? GradeBand.high : GradeBand.middle,
      ),
      isFalse,
    );
  });
}
