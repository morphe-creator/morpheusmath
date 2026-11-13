import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/neutralization.dart';

void pump(TitrationRun run, double seconds, [double dt = 0.05]) {
  final n = (seconds / dt).ceil();
  for (var i = 0; i < n; i++) {
    run.step(dt);
  }
}

void main() {
  test('같은 농도면 중화점 부피는 비커 부피와 같다', () {
    final run = TitrationRun(
      const TitrationConfig(flaskMl: 50, flaskM: 0.1, titrantM: 0.1),
    );
    expect(run.equivalenceMl, closeTo(50, 0.01));
    expect(run.acidInFlask, isTrue);
    expect(run.mmolH, closeTo(5, 0.01));
    expect(run.mmolCl, closeTo(5, 0.01));
  });

  test('강산-강염기 전도도는 중화점에서 가장 낮다', () {
    final run = TitrationRun(
      const TitrationConfig(
        flaskMl: 40,
        flaskM: 0.1,
        titrantM: 0.1,
        dropMl: 2,
        intervalS: 0.4,
      ),
    );
    run.start();
    var minK = run.conductivity;
    var minAdded = 0.0;
    pump(run, 90);
    for (final sample in run.samples) {
      if (sample.conductivity < minK) {
        minK = sample.conductivity;
        minAdded = sample.addedMl;
      }
    }
    expect(run.finished, isTrue);
    expect(minAdded, closeTo(run.equivalenceMl, 2.5));
    expect(run.passedEquivalence, isTrue);
  });

  test('한방울마다 온도가 오르다 중화점 이후에는 거의 열이 없다', () {
    final run = TitrationRun(
      const TitrationConfig(flaskMl: 30, dropMl: 2, intervalS: 0.5),
    );
    run.start();
    double? atEq;
    var lastHeat = run.temperatureC;
    var heatAfterEq = 0.0;
    const dt = 0.05;
    final n = (90 / dt).ceil();
    for (var i = 0; i < n; i++) {
      run.step(dt);
      if (run.nearEquivalence) atEq ??= run.temperatureC;
      if (run.passedEquivalence) {
        heatAfterEq += math.max(0.0, run.temperatureC - lastHeat);
      }
      lastHeat = run.temperatureC;
      if (run.finished) break;
    }
    expect(atEq, isNotNull);
    expect(atEq!, greaterThan(TitrationRun.roomC + 2));
    expect(heatAfterEq, lessThan(1.2));
  });

  test('비커가 염기면 처음에는 수산화 이온이 있고 수소 이온이 없다', () {
    final run = TitrationRun(
      const TitrationConfig(role: TitrationRole.baseFlask),
    );
    expect(run.mmolOH, greaterThan(0));
    expect(run.mmolH, 0);
    expect(run.titrantIon, SolutionIon.hydrogen);
    expect(run.indicatorPink, greaterThan(0));
  });

  test('방울이 떨어지는 동안에는 반응하지 않고 액면에 닿아야 중화된다', () {
    final run = TitrationRun(
      const TitrationConfig(dropMl: 1, intervalS: 0.4),
    );
    run.start();
    final h0 = run.mmolH;
    pump(run, 0.42);
    expect(run.dropPhase, TitrationDropPhase.falling);
    expect(run.mmolH, closeTo(h0, 0.001));
    pump(run, 0.40);
    expect(run.dropPhase, TitrationDropPhase.reacting);
    expect(run.mmolH, lessThan(h0));
    expect(run.reactAnim, lessThan(0.5));
  });

  test('약산은 같은 농도 강산보다 수소 이온과 전도도가 적다', () {
    final strong = TitrationRun(
      const TitrationConfig(acid: AcidKind.hcl, flaskM: 0.1),
    );
    final weak = TitrationRun(
      const TitrationConfig(acid: AcidKind.acetic, flaskM: 0.1),
    );
    expect(weak.mmolH, lessThan(strong.mmolH));
    expect(weak.mmolHA, greaterThan(1));
    expect(weak.conductivity, lessThan(strong.conductivity));
  });

  test('비커와 뷰렛을 바꾸면 반대 방향이 된다', () {
    final run = TitrationRun(
      const TitrationConfig(
        role: TitrationRole.acidFlask,
        acid: AcidKind.acetic,
        base: BaseKind.ammonia,
      ),
    );
    expect(run.flaskFormula, 'CH₃COOH');
    expect(run.buretteFormula, 'NH₃');
    run.apply(run.config.swapped());
    expect(run.acidInFlask, isFalse);
    expect(run.flaskFormula, 'NH₃');
    expect(run.buretteFormula, 'CH₃COOH');
    expect(run.titrantIon, SolutionIon.acetic);
  });

  test('입자 수는 이온 mmol에 비례한다', () {
    final run = TitrationRun();
    expect(run.particleTarget(SolutionIon.hydrogen), greaterThan(8));
    expect(run.particleTarget(SolutionIon.hydroxide), 0);
    expect(run.particleTarget(SolutionIon.sodium), 0);
    expect(run.particleTarget(SolutionIon.chloride), greaterThan(8));
  });
}
