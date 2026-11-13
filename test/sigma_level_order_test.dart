import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart";

void main() {
  test("시그마 기본원리(합·차·첨자·등차)가 거듭제곱 앞에 위치", () {
    final levels = arithmeticSequenceSkillLevels
        .where((e) => e.id.startsWith("SIG-"))
        .toList();
    final byId = {for (final e in levels) e.id: e.levelNumber};

    // 앞으로 옮긴 세 단원
    expect(byId["SIG-24"]!, lessThan(byId["SIG-05"]!)); // 합·차 < k²
    expect(byId["SIG-13"]!, lessThan(byId["SIG-05"]!)); // 첨자 < k²
    expect(byId["SIG-08"]!, lessThan(byId["SIG-05"]!)); // 등차Σ < k²

    // 성질 바로 뒤에 합·차
    expect(byId["SIG-24"]!, byId["SIG-09"]! + 1);
    // 첨자·등차는 합·차 다음 구간
    expect(byId["SIG-13"]!, greaterThan(byId["SIG-24"]!));
    expect(byId["SIG-08"]!, greaterThan(byId["SIG-13"]!));
    // 1차식·홀짝은 그 다음
    expect(byId["SIG-06"]!, greaterThan(byId["SIG-08"]!));

    // levelNumber 연속성 (시그마 구간)
    final nums = levels.map((e) => e.levelNumber).toList()..sort();
    for (var i = 1; i < nums.length; i++) {
      expect(nums[i], nums[i - 1] + 1, reason: "gap at ${nums[i - 1]}→${nums[i]}");
    }
  });
}
