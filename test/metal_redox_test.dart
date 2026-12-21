import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/metal_redox.dart';

void main() {
  test('반응성 서열은 마그네슘이 가장 위, 금이 가장 아래다', () {
    expect(LabMetalSpec.magnesium.rank, greaterThan(LabMetalSpec.zinc.rank));
    expect(LabMetalSpec.zinc.rank, greaterThan(LabMetalSpec.iron.rank));
    expect(LabMetalSpec.iron.rank, greaterThan(LabMetalSpec.copper.rank));
    expect(LabMetalSpec.copper.rank, greaterThan(LabMetalSpec.silver.rank));
    expect(LabMetalSpec.silver.rank, greaterThan(LabMetalSpec.gold.rank));
  });

  test('마그네슘은 다른 금속 이온을 밀어내고, 금은 밀어내지 못한다', () {
    for (final ion in LabMetal.values) {
      if (ion == LabMetal.magnesium) {
        expect(LabMetalSpec.displaces(LabMetal.magnesium, ion), isFalse);
      } else {
        expect(LabMetalSpec.displaces(LabMetal.magnesium, ion), isTrue);
      }
      expect(LabMetalSpec.displaces(LabMetal.gold, ion), isFalse);
    }
  });

  test('구리는 은·금 이온을 밀어내고 아연 이온은 밀어내지 못한다', () {
    expect(LabMetalSpec.displaces(LabMetal.copper, LabMetal.silver), isTrue);
    expect(LabMetalSpec.displaces(LabMetal.copper, LabMetal.gold), isTrue);
    expect(LabMetalSpec.displaces(LabMetal.copper, LabMetal.zinc), isFalse);
    expect(LabMetalSpec.displaces(LabMetal.copper, LabMetal.iron), isFalse);
    expect(LabMetalSpec.displaces(LabMetal.copper, LabMetal.copper), isFalse);
  });

  test('자리바꿈이 있으면 진행이 늘고 조각이 줄며 석출 알갱이가 붙는다', () {
    final run = RedoxRun(solid: LabMetal.zinc, ion: LabMetal.copper);
    expect(run.reacts, isTrue);
    run.start();
    for (var i = 0; i < 4; i++) {
      run.noteDeposit(u: 0, side: 1);
      run.step(0.05);
    }
    expect(run.progress, greaterThan(0.3));
    expect(run.stripLeft, lessThan(1));
    expect(run.deposit, greaterThan(0.3));
    expect(run.grains, isNotEmpty);
  });

  test('아연이 은 이온을 밀어낼 때 은 둘에 아연 하나가 녹는다', () {
    final run = RedoxRun(solid: LabMetal.zinc, ion: LabMetal.silver);
    expect(run.dissolvePerDeposit, closeTo(0.5, 0.001));
    final first = run.noteDeposit(u: 0.1, side: 1);
    expect(first, 0);
    final second = run.noteDeposit(u: -0.2, side: -1);
    expect(second, 1);
    expect(run.grains.length, 2);
  });

  test('반응 없으면 석출 알갱이가 생기지 않는다', () {
    final run = RedoxRun(solid: LabMetal.copper, ion: LabMetal.zinc);
    run.start();
    for (var i = 0; i < 40; i++) {
      run.step(0.05);
    }
    expect(run.grains, isEmpty);
    expect(run.deposit, 0);
  });

  test('같은 석출을 시작해도 배속이 크면 결정이 더 빨리 자란다', () {
    final slow = RedoxRun(solid: LabMetal.zinc, ion: LabMetal.copper)..start();
    final fast = RedoxRun(solid: LabMetal.zinc, ion: LabMetal.copper)..start();
    slow.setPace(0.5);
    fast.setPace(4);
    slow.noteDeposit(u: 0, side: 1);
    fast.noteDeposit(u: 0, side: 1);
    for (var i = 0; i < 4; i++) {
      slow.step(0.05);
      fast.step(0.05);
    }
    expect(fast.progress, slow.progress);
    expect(fast.grains.single.grow, greaterThan(slow.grains.single.grow));
  });

  test('다시 시작해도 고른 진행 속도는 남는다', () {
    final run = RedoxRun(solid: LabMetal.zinc, ion: LabMetal.copper);
    run.setPace(3.2);
    run.start();
    run.step(0.05);
    run.reset();
    expect(run.pace, closeTo(3.2, 0.001));
    expect(run.running, isFalse);
    expect(run.progress, 0);
  });

  test('반응하지 않으면 진행이 그대로다', () {
    final run = RedoxRun(solid: LabMetal.copper, ion: LabMetal.zinc);
    expect(run.reacts, isFalse);
    run.start();
    for (var i = 0; i < 40; i++) {
      run.step(0.05);
    }
    expect(run.progress, 0);
    expect(run.stripLeft, 1);
    expect(run.deposit, 0);
    expect(run.running, isTrue);
  });
}
