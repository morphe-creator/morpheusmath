import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/flame_test.dart';

void main() {
  test('나트륨은 노랑, 칼륨은 보라, 구리는 청록이다', () {
    expect(FlameMetalSpec.sodium.colorKo, '노랑');
    expect(FlameMetalSpec.potassium.colorKo, '보라');
    expect(FlameMetalSpec.copper.colorKo, '청록');
    expect(FlameMetalSpec.lithium.colorKo, '진홍');
    expect(FlameMetalSpec.strontium.colorKo, '빨강');
    expect(FlameMetalSpec.calcium.colorKo, '주황빛 빨강');
    expect(FlameMetalSpec.barium.colorKo, '황록');
  });

  test('같은 금속이면 염의 이름이 달라도 규격은 하나다', () {
    expect(FlameMetalSpec.of(FlameMetal.sodium).saltKo, contains('나트륨'));
    expect(FlameMetalSpec.all.map((s) => s.symbol).toSet().length, 7);
  });

  test('선을 넣으면 겉불꽃에서 금속색으로 바뀐다', () {
    final run = FlameTestRun(metal: FlameMetal.copper);
    expect(run.showingColor, isFalse);
    run.start();
    for (var i = 0; i < 80; i++) {
      run.step(0.05);
    }
    expect(run.mix, 1);
    expect(run.showingColor, isTrue);
    expect(run.finished, isTrue);
    expect(run.wowAsset(FlameActor.heukseol), contains('flame_heuk_cu'));
    expect(run.wowAsset(FlameActor.eunseol), contains('flame_eun_cu'));
  });
}
