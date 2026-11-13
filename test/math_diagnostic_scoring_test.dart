import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_axis.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_models.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/math_diagnostic_scoring.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';

MathDiagnosticItemResult _item({
  required String id,
  required MathDiagnosticAxis axis,
  required int difficulty,
  required bool correct,
  int elapsedMs = 0,
  bool speedBlock = false,
  CurriculumProgressTab tab = CurriculumProgressTab.middle1Term1,
  String lane = '단원',
}) {
  return MathDiagnosticItemResult(
    levelId: id,
    axis: axis,
    tab: tab,
    laneTitle: lane,
    difficulty: difficulty,
    correct: correct,
    elapsedMs: elapsedMs,
    speedBlock: speedBlock,
  );
}

void main() {
  const thresholds = MathDiagnosticSpeedThresholds(
    sSeconds: 5,
    cSeconds: 15,
    aSeconds: 10,
  );

  test('이해 점수는 난이도 가중 정답률이고, 4문항 미만은 측정 부족이다', () {
    final items = [
      _item(id: 'A', axis: MathDiagnosticAxis.number, difficulty: 1, correct: true),
      _item(id: 'B', axis: MathDiagnosticAxis.number, difficulty: 3, correct: false),
      _item(id: 'C', axis: MathDiagnosticAxis.number, difficulty: 2, correct: true),
    ];
    // (1*1 + 2*0 + 1.5*1) / (1+2+1.5) * 100 = 2.5/4.5*100
    final scored = scoreUnderstandingAxis(
      axis: MathDiagnosticAxis.number,
      items: items,
    );
    expect(scored.score, closeTo(100 * 2.5 / 4.5, 0.0001));
    expect(scored.insufficient, isTrue);
    expect(scored.labelKo, '측정 부족');
  });

  test('범위에 없는 축은 점수가 없고, 속도 지수는 S·C 경계를 따른다', () {
    expect(
      scoreUnderstandingAxis(
        axis: MathDiagnosticAxis.data,
        items: const [],
        presentInRange: false,
      ).missing,
      isTrue,
    );
    expect(speedFactor(correct: false, elapsedSeconds: 1, sSeconds: 5, cSeconds: 15), 0);
    expect(speedFactor(correct: true, elapsedSeconds: 4, sSeconds: 5, cSeconds: 15), 1);
    expect(speedFactor(correct: true, elapsedSeconds: 10, sSeconds: 5, cSeconds: 15), 0.5);
    expect(speedFactor(correct: true, elapsedSeconds: 15, sSeconds: 5, cSeconds: 15), 0);

    final speedItems = [
      _item(
        id: 'S1',
        axis: MathDiagnosticAxis.number,
        difficulty: 1,
        correct: true,
        elapsedMs: 4000,
        speedBlock: true,
      ),
      _item(
        id: 'S2',
        axis: MathDiagnosticAxis.number,
        difficulty: 1,
        correct: true,
        elapsedMs: 10000,
        speedBlock: true,
      ),
    ];
    final speed = scoreSpeedBlock(
      items: speedItems,
      thresholdsFor: (_) => thresholds,
    )!;
    expect(speed.score, closeTo(75, 0.0001));
    expect(speed.inTimeCount, 2);
    expect(speed.averageSeconds, closeTo(7, 0.0001));
  });

  test('약한 단원은 정답률 50% 미만이거나 낮음 축의 오답 단원이다', () {
    final items = [
      _item(
        id: 'WEAK',
        axis: MathDiagnosticAxis.equation,
        difficulty: 2,
        correct: false,
      ),
      _item(
        id: 'WEAK',
        axis: MathDiagnosticAxis.equation,
        difficulty: 2,
        correct: false,
      ),
      _item(
        id: 'OK',
        axis: MathDiagnosticAxis.function,
        difficulty: 1,
        correct: true,
      ),
      _item(
        id: 'OK',
        axis: MathDiagnosticAxis.function,
        difficulty: 1,
        correct: true,
      ),
      _item(
        id: 'OK',
        axis: MathDiagnosticAxis.function,
        difficulty: 1,
        correct: true,
      ),
      _item(
        id: 'OK',
        axis: MathDiagnosticAxis.function,
        difficulty: 1,
        correct: true,
      ),
    ];
    final card = scoreDiagnostic(
      items: items,
      axesInRange: {
        MathDiagnosticAxis.equation,
        MathDiagnosticAxis.function,
      },
      thresholdsFor: (_) => thresholds,
    );
    expect(card.weakUnits.map((e) => e.levelId), ['WEAK']);
    expect(card.axisScores[MathDiagnosticAxis.geometry]?.missing, isTrue);
  });

  test('첫 진단은 무료이고, 이후에는 2문항당 노랑별 1개다', () {
    expect(
      mathDiagnosticStarCost(questionCount: 30, isFirstFree: true),
      0,
    );
    expect(
      mathDiagnosticStarCost(questionCount: 30, isFirstFree: false),
      15,
    );
    expect(
      mathDiagnosticStarCost(questionCount: 20, isFirstFree: false),
      10,
    );
  });

  test('결과는 최근 5회만 남기고 JSON으로 왕복한다', () {
    MathDiagnosticRun run(String id) => MathDiagnosticRun(
          id: id,
          completedAtMs: 1,
          kind: MathDiagnosticKind.reviewAllPrior,
          target: MathDiagnosticTarget.m2,
          questionCount: 20,
          items: const [],
          axisScores: const {MathDiagnosticAxis.number: 80},
          overallScore: 80,
        );
    var store = const MathDiagnosticStore();
    for (var i = 1; i <= 6; i++) {
      store = appendDiagnosticRun(store, run('r$i'));
    }
    expect(store.runs.map((e) => e.id), ['r6', 'r5', 'r4', 'r3', 'r2']);
    expect(store.hasUsedFreeDiagnostic, isTrue);
    final json = store.toJson();
    final back = MathDiagnosticStore.fromJson(json);
    expect(back.runs.map((e) => e.id), store.runs.map((e) => e.id));
    final fromResults = MathDiagnosticStore.fromJson({
      'results': [run('legacy').toJson()],
      'hasUsedFreeDiagnostic': true,
    });
    expect(fromResults.runs.map((e) => e.id), ['legacy']);
  });
}
