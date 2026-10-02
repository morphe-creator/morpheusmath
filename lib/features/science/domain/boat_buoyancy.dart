/// 부력 실험 — 밀려난 물의 무게가 부력. g = 10 N/kg. 공식 목록이 아니다.
class BoatBuoyancy {
  BoatBuoyancy._();

  static const double gNPerKg = 10;
  static const double rhoFreshKgPerL = 1.0;
  static const double rhoSeaKgPerL = 1.1;
  static const double rhoMin = 1.0;
  static const double rhoMax = 1.40;
  static const double emptyMassKg = 6;
  static const double blockMassKg = 5;
  static const double hullVolumeL = 20;
  static const int maxCargo = 3;
  static const double settleSeconds = 3.0;
  static const double wreckSinkSeconds = 2.1;

  /// 실험·연습 공통 전제. 민물/바닷물을 말하지 않으면 뜨고 가라앉음이 비어 있다.
  static const String labPremiseKo =
      '이 실험: 물 밀도 1.0~1.4, 짐 최대 3, g=10, 뜨면 부력≥배의 무게';

  static double clampRho(double rho) => rho.clamp(rhoMin, rhoMax);

  static double fluidDensityKgPerL(bool seawater) =>
      seawater ? rhoSeaKgPerL : rhoFreshKgPerL;

  static double totalMassKg(int cargoCount) =>
      emptyMassKg + cargoCount.clamp(0, maxCargo) * blockMassKg;

  static double weightN(int cargoCount) => totalMassKg(cargoCount) * gNPerKg;

  static double maxBuoyancyN(bool seawater) =>
      maxBuoyancyAtRho(fluidDensityKgPerL(seawater));

  static double maxBuoyancyAtRho(double rho) =>
      hullVolumeL * clampRho(rho) * gNPerKg;

  static double displacedVolumeL(int cargoCount, bool seawater) =>
      displacedVolumeAtRho(cargoCount, fluidDensityKgPerL(seawater));

  static double displacedVolumeAtRho(int cargoCount, double rho) {
    final need = weightN(cargoCount) / (clampRho(rho) * gNPerKg);
    if (need > hullVolumeL) return hullVolumeL;
    if (need < 0) return 0;
    return need;
  }

  static double buoyancyN(int cargoCount, bool seawater) =>
      buoyancyAtRho(cargoCount, fluidDensityKgPerL(seawater));

  static double buoyancyAtRho(int cargoCount, double rho) =>
      displacedVolumeAtRho(cargoCount, rho) * clampRho(rho) * gNPerKg;

  static bool isWreck(int cargoCount, bool seawater) =>
      isWreckAtRho(cargoCount, fluidDensityKgPerL(seawater));

  static bool isWreckAtRho(int cargoCount, double rho) =>
      weightN(cargoCount) > maxBuoyancyAtRho(rho) + 1e-9;

  /// 0 = 거의 떠 있음, 1 = 선체가 잠김. 침몰이면 물 속으로 더 내려간다.
  static double draftFraction(int cargoCount, bool seawater) =>
      draftFractionAtRho(cargoCount, fluidDensityKgPerL(seawater));

  static double draftFractionAtRho(int cargoCount, double rho) {
    final frac = displacedVolumeAtRho(cargoCount, rho) / hullVolumeL;
    if (isWreckAtRho(cargoCount, rho)) return 2.08;
    return frac;
  }

  static double settleDuration({
    required int cargoCount,
    required bool seawater,
    required bool rising,
  }) =>
      settleDurationAtRho(
        cargoCount: cargoCount,
        rho: fluidDensityKgPerL(seawater),
        rising: rising,
      );

  static double settleDurationAtRho({
    required int cargoCount,
    required double rho,
    required bool rising,
  }) {
    if (!rising && isWreckAtRho(cargoCount, rho)) return wreckSinkSeconds;
    return settleSeconds;
  }

  /// 아래로 남는 힘. 뜨면 0, 침몰이면 물중 - 최대 부력.
  static double remainingDownN(int cargoCount, bool seawater) =>
      remainingDownAtRho(cargoCount, fluidDensityKgPerL(seawater));

  static double remainingDownAtRho(int cargoCount, double rho) {
    final left = weightN(cargoCount) - buoyancyAtRho(cargoCount, rho);
    if (left < 0.05) return 0;
    return left;
  }

  static String densityLabel(double rho) {
    final r = clampRho(rho);
    if (r < 1.04) return '물';
    if (r < 1.16) return '바닷물 정도';
    return '진한 소금물';
  }

  /// 중1: g=10. 지금 배·짐·밀도로 잠기는 양을 풀어 쓴다.
  static String analysisKo({required int cargoCount, required double rho}) {
    final r = clampRho(rho);
    final n = cargoCount.clamp(0, maxCargo);
    final mass = totalMassKg(n);
    final w = weightN(n);
    final vmax = hullVolumeL;
    final bMax = maxBuoyancyAtRho(r);
    final v = displacedVolumeAtRho(n, r);
    final b = buoyancyAtRho(n, r);
    final frac = (v / vmax * 100);
    final wreck = isWreckAtRho(n, r);
    final left = remainingDownAtRho(n, r);
    final buf = StringBuffer()
      ..writeln('지금 배')
      ..writeln('빈 배 ${formatNum(emptyMassKg)} kg, 상자 ${formatNum(blockMassKg)} kg × $n개.')
      ..writeln('질량 ${formatNum(mass)} kg, 무게(물중) ${formatNum(mass)} × ${formatNum(gNPerKg)} = ${formatNum(w)} N.')
      ..writeln('')
      ..writeln('물의 밀도')
      ..writeln('${densityLabel(r)} ρ=${r.toStringAsFixed(2)} kg/L.')
      ..writeln('선체가 다 잠기면 밀어낼 수 있는 물은 ${formatNum(vmax)} L.')
      ..writeln('그때 부력은 ${formatNum(vmax)} × ${r.toStringAsFixed(2)} × ${formatNum(gNPerKg)} = ${formatNum(bMax)} N.')
      ..writeln('')
      ..writeln('얼마나 잠기나');
    if (wreck) {
      buf
        ..writeln('무게 ${formatNum(w)} N이 최대 부력 ${formatNum(bMax)} N보다 크다.')
        ..writeln('선체를 다 잠가도 부력이 모자란다.')
        ..writeln('아래로 남는 힘 ${formatNum(left)} N. 가라앉는다.');
    } else {
      buf
        ..writeln('뜰 때는 부력 = 무게가 될 때까지만 잠긴다.')
        ..writeln('밀려난 부피 = ${formatNum(w)} ÷ (${r.toStringAsFixed(2)} × ${formatNum(gNPerKg)}) = ${formatNum(v)} L.')
        ..writeln('잠긴 비율 = ${formatNum(v)} ÷ ${formatNum(vmax)} ≈ ${frac.toStringAsFixed(0)}%.')
        ..writeln('부력 ${formatNum(b)} N = 물중 ${formatNum(w)} N. 더 내려가지 않는다.');
    }
    return buf.toString().trim();
  }

  static String reactionLine(int cargoCount, {bool wreck = false}) {
    if (wreck) return 'SOS! 구명조끼 입었어!';
    return switch (cargoCount.clamp(0, maxCargo)) {
      0 => '괜찮아. 잘 떠 있어.',
      1 => '어? 조금 잠기는데.',
      2 => '잠깐! 너무 잠기잖아!',
      _ => '짐이 세 개인데… 진한 물이라 겨우 떠 있어.',
    };
  }

  static String formatNum(double value) {
    if ((value - value.round()).abs() < 1e-6) {
      return '${value.round()}';
    }
    return value.toStringAsFixed(1);
  }
}
