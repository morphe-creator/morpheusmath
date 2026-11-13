import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/domain/boat_buoyancy.dart';

void main() {
  test('밀도 기본은 물 1.0이고 진해지면 덜 잠긴다', () {
    expect(BoatBuoyancy.rhoMin, 1.0);
    final shallow = BoatBuoyancy.draftFractionAtRho(1, 1.0);
    final deep = BoatBuoyancy.draftFractionAtRho(1, 1.4);
    expect(deep, lessThan(shallow));
    expect(BoatBuoyancy.densityLabel(1.0), '물');
  });

  test('분석 글에 무게·밀려난 부피·잠긴 비율이 나온다', () {
    final text = BoatBuoyancy.analysisKo(cargoCount: 1, rho: 1.0);
    expect(text, contains('무게(물중)'));
    expect(text, contains('밀려난 부피'));
    expect(text, contains('잠긴 비율'));
    expect(text.contains('PV=nRT'), isFalse);
  });

  test('상자 3개·물에서는 가라앉고 진한 소금물에서는 뜬다', () {
    expect(BoatBuoyancy.isWreckAtRho(3, 1.0), isTrue);
    expect(BoatBuoyancy.isWreckAtRho(3, 1.4), isFalse);
    expect(BoatBuoyancy.analysisKo(cargoCount: 3, rho: 1.0), contains('가라앉는다'));
  });
}
