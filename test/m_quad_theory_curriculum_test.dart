import "package:flutter_test/flutter_test.dart";
import "package:morpheusmath/features/math_training/data/middle_equation_levels.dart";
import "package:morpheusmath/features/math_training/data/middle_problem_generator.dart";
import "package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart";
import "package:morpheusmath/features/math_training/domain/equation_skill_tree.dart";

void main() {
  test("M-QUAD-01~04 levels exist and generate", () {
    final quads = middleEquationSkillLevels
        .where((e) => e.id.startsWith("M-QUAD-"))
        .toList();
    expect(quads.length, 28);
    expect(quads[0].titleKo, "이차방정식 구분");
    expect(quads[1].titleKo, "식을 전개하기");
    expect(quads[2].titleKo, "인수분해형");
    final byId = {for (final e in quads) e.id: e};
    expect(byId["M-QUAD-04"]!.titleKo, "공통인수");
    expect(byId["M-QUAD-28"]!.titleKo, "이차방정식 종합");

    final gen = MiddleEquationGenerator();
    for (final id in [
      "M-QUAD-01",
      "M-QUAD-02",
      "M-QUAD-03",
      "M-QUAD-04",
      "M-QUAD-26",
    ]) {
      final ps = gen.generate(id, 5);
      expect(ps.length, 5, reason: id);
    }
  });

  test("M-QUAD curriculum progression titles", () {
    final ordered = middleEquationSkillLevels
        .where((e) => e.id.startsWith("M-QUAD-"))
        .toList()
      ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
    final titles = ordered.map((e) => e.titleKo).toList();
    expect(titles.indexOf("이차방정식 구분"), 0);
    expect(titles.indexOf("식을 전개하기"), 1);
    expect(titles.indexOf("완전제곱식 만들기"), lessThan(titles.indexOf("근의 공식")));
    expect(titles.indexOf("근의 공식"), lessThan(titles.indexOf("다항식=다항식 구분")));
    expect(titles.indexOf("다항식=다항식 구분"), lessThan(titles.indexOf("판별식")));
    expect(titles.indexOf("판별식"), lessThan(titles.indexOf("두 근의 합과 곱")));
    // ③ 근과 계수 → ④ 대입 → 종합 → 활용
    expect(titles.indexOf("두 근의 합과 곱"), lessThan(titles.indexOf("해가 주어진 상수")));
    expect(titles.indexOf("해가 주어진 상수"), lessThan(titles.indexOf("이차방정식 종합")));
    expect(titles.indexOf("이차방정식 종합"), lessThan(titles.indexOf("넓이 기본")));
    expect(titles.indexOf("넓이 기본"), greaterThan(titles.indexOf("판별식")));
  });

  /// 풀이 순서: 인수분해 → 근의 공식 → 근과 계수 → 대입
  test("M-QUAD solving-order ladder in level progression", () {
    final ordered = middleEquationSkillLevels
        .where((e) => e.id.startsWith("M-QUAD-"))
        .toList()
      ..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
    final byId = {for (final e in ordered) e.id: e.levelNumber};

    // ① 인수분해 계열 (03~08) 이 공식(10) 보다 앞
    expect(byId["M-QUAD-03"]!, lessThan(byId["M-QUAD-10"]!));
    expect(byId["M-QUAD-08"]!, lessThan(byId["M-QUAD-09"]!));
    // ② 완전제곱 만들기 → 근의 공식 → 판별식
    expect(byId["M-QUAD-09"]!, lessThan(byId["M-QUAD-10"]!));
    expect(byId["M-QUAD-10"]!, lessThan(byId["M-QUAD-11"]!));
    // ③ 근과 계수(13) → ④ 대입(12)
    expect(byId["M-QUAD-11"]!, lessThan(byId["M-QUAD-13"]!));
    expect(byId["M-QUAD-13"]!, lessThan(byId["M-QUAD-12"]!));
    expect(byId["M-QUAD-12"]!, lessThan(byId["M-QUAD-28"]!));
    expect(byId["M-QUAD-28"]!, lessThan(byId["M-QUAD-14"]!));
  });

  test("스킬 트리·진도별에 종합(M-QUAD-28)이 들어간다", () {
    final quad = equationSkillTreeSections
        .firstWhere((s) => s.branch == EquationSkillBranch.quadraticEquation);
    expect(quad.levelIds, contains("M-QUAD-28"));
    expect(quad.levelIds.indexOf("M-QUAD-12"),
        lessThan(quad.levelIds.indexOf("M-QUAD-28")));
    expect(quad.levelIds.indexOf("M-QUAD-28"),
        lessThan(quad.levelIds.indexOf("M-QUAD-14")));
    final progressIds =
        CurriculumProgressTree.lanesFor(CurriculumProgressTab.middle3Term1)
            .expand((l) => l.levelIds)
            .toList();
    expect(progressIds, contains("M-QUAD-28"));
  });
}
