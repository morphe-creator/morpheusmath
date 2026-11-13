import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

void main() {
  test('학년별: 교과 순서로 학년과 단원이 나오고 레벨 ID는 중복 없이 모두 포함된다', () {
    final roots = MathHomeworkCatalog.byGrade();
    final titles = roots.map((n) => n.titleKo).toList();

    int idx(String t) => titles.indexOf(t);
    expect(idx('중1'), greaterThanOrEqualTo(0));
    expect(idx('중1') < idx('중2'), isTrue);
    expect(idx('중2') < idx('중3'), isTrue);
    expect(idx('중3') < idx('공통수학1'), isTrue);
    expect(idx('공통수학1') < idx('공통수학2'), isTrue);

    final m1 = roots.firstWhere((n) => n.titleKo == '중1');
    final units = m1.children.map((n) => n.titleKo).toList();
    expect(units.first, '1학기 · 소인수분해');
    expect(
      units.indexOf('1학기 · 일차방정식') < units.indexOf('2학기 · 기본 도형'),
      isTrue,
    );

    final ids = [for (final r in roots) ...r.leafIds];
    expect(ids.toSet().length, ids.length);
    final implemented = {
      for (final l in allSkillLevels)
        if (l.implemented) l.id,
    };
    expect(ids.toSet(), implemented);
    for (final g in roots) {
      expect(g.children, isNotEmpty, reason: g.titleKo);
      if (g.children.any((u) => u.titleKo == MathHomeworkCatalog.otherUnitTitle)) {
        expect(g.children.last.titleKo, MathHomeworkCatalog.otherUnitTitle);
      }
    }

    final m3 = roots.firstWhere((n) => n.titleKo == '중3');
    final irr = m3.children.firstWhere(
      (u) => u.titleKo == MathHomeworkCatalog.irrationalUnitTitle,
    );
    for (final op in ['ADD', 'SUB', 'MUL', 'DIV']) {
      for (var i = 7; i <= 11; i++) {
        final id = 'M-$op-${i.toString().padLeft(2, '0')}';
        if (!implemented.contains(id)) continue;
        expect(irr.leafIds, contains(id));
        expect(m1.leafIds, isNot(contains(id)));
      }
    }

    // ignore: avoid_print
    print('GRADES: ${[for (final g in roots) '${g.titleKo}(${g.leafIds.length})']}');
    final unplaced = MathHomeworkCatalog.unplacedLevels();
    // ignore: avoid_print
    print('UNPLACED ${unplaced.length}: ${[for (final l in unplaced) '${l.id} -> ${roots.firstWhere((g) => g.leafIds.contains(l.id)).titleKo}']}');
  });

  test('개념별: 같은 레벨 집합을 영역 → 범주로 묶는다', () {
    final grade = {for (final r in MathHomeworkCatalog.byGrade()) ...r.leafIds};
    final concept = MathHomeworkCatalog.byConcept();
    final ids = [for (final r in concept) ...r.leafIds];
    expect(ids.toSet().length, ids.length);
    expect(ids.toSet(), grade);
    expect(concept.first.titleKo, '수와 연산 · 식');
    for (final area in concept) {
      for (final cat in area.children) {
        expect(cat.children, isNotEmpty);
        expect(cat.children.every((c) => c.isLeaf), isTrue);
      }
    }
  });
}
