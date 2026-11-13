import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_stage_trees.dart';
import 'package:morpheusmath/features/math_training/data/high_common_math2_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('high function tree has 60 levels in 4 category rows', () {
    expect(highFunctionSkillLevels.length, 60);
    final byCat = <OperationCategory, int>{};
    for (final l in highFunctionSkillLevels) {
      expect(l.gradeBand, GradeBand.high);
      expect(l.tab.name, 'functions');
      byCat[l.category] = (byCat[l.category] ?? 0) + 1;
    }
    expect(byCat[OperationCategory.functionGeneral], 17);
    expect(byCat[OperationCategory.rationalFunction], 16);
    expect(byCat[OperationCategory.radicalFunction], 11);
    expect(byCat[OperationCategory.exponentialLog], 16);
  });

  test('level numbers sequential within each function row', () {
    final general = highFunctionSkillLevels
        .where(
          (l) =>
              l.category == OperationCategory.functionGeneral && !l.isAdvanced,
        )
        .toList();
    final rational = highFunctionSkillLevels
        .where((l) => l.category == OperationCategory.rationalFunction)
        .toList();
    final radical = highFunctionSkillLevels
        .where((l) => l.category == OperationCategory.radicalFunction)
        .toList();
    final expLog = highFunctionSkillLevels
        .where((l) => l.category == OperationCategory.exponentialLog)
        .toList();
    expect(
      general.map((l) => l.levelNumber).toList(),
      List.generate(8, (i) => i + 1),
    );
    expect(
      rational.map((l) => l.levelNumber).toList(),
      List.generate(16, (i) => i + 1),
    );
    expect(rational.map((l) => l.id).toList(), [
      'H-FN-01',
      'H-FN-02',
      'H-FN-47',
      'H-FN-48',
      'H-FN-03',
      'H-FN-04',
      'H-FN-05',
      'H-FN-06',
      'H-FN-07',
      'H-FN-49',
      'H-FN-08',
      'H-FN-09',
      'H-FN-10',
      'H-FN-50',
      'H-FN-11',
      'H-FN-51',
    ]);
    expect(
      radical.map((l) => l.levelNumber).toList(),
      List.generate(11, (i) => i + 1),
    );
    expect(
      expLog.map((l) => l.levelNumber).toList(),
      List.generate(16, (i) => i + 1),
    );
  });

  test('H-FN general levels are 23~30', () {
    final general = highFunctionSkillLevels
        .where(
          (l) =>
              l.category == OperationCategory.functionGeneral && !l.isAdvanced,
        )
        .map((l) => l.id)
        .toList();
    expect(general, [
      'H-FN-23',
      'H-FN-24',
      'H-FN-25',
      'H-FN-26',
      'H-FN-27',
      'H-FN-28',
      'H-FN-29',
      'H-FN-30',
    ]);
  });

  test('H-FN-01~22 and 31~46 present', () {
    final ids = highFunctionSkillLevels.map((l) => l.id).toSet();
    for (var i = 1; i <= 22; i++) {
      expect(ids.contains('H-FN-${i.toString().padLeft(2, '0')}'), isTrue);
    }
    for (var i = 31; i <= 46; i++) {
      expect(ids.contains('H-FN-${i.toString().padLeft(2, '0')}'), isTrue);
    }
    for (var i = 47; i <= 51; i++) {
      expect(ids.contains('H-FN-$i'), isTrue);
    }
  });

  test('exp-log row titles follow full curriculum order', () {
    final expLog = highFunctionSkillLevels
        .where((l) => l.category == OperationCategory.exponentialLog)
        .toList();
    expect(expLog.length, 16);
    expect(expLog[0].titleKo.startsWith('지수1'), isTrue);
    expect(expLog[3].titleKo.startsWith('지수함수1'), isTrue);
    expect(expLog[5].titleKo.contains('지수방정식'), isTrue);
    expect(expLog[6].titleKo.startsWith('로그1'), isTrue);
    expect(expLog[9].titleKo.startsWith('로그함수1'), isTrue);
    expect(expLog[11].titleKo.contains('종합'), isTrue);
    expect(
      expLog[8].titleKo.contains('자리수') || expLog[8].titleKo.contains('상용'),
      isTrue,
    );
    expect(expLog[12].titleKo.contains('로그방정식'), isTrue);
    expect(
      expLog[13].titleKo.contains('부등식') || expLog[13].titleKo.contains('크기비교'),
      isTrue,
    );
    expect(
      expLog[14].titleKo.contains('이동') ||
          expLog[14].titleKo.contains('대칭') ||
          expLog[14].titleKo.contains('교점'),
      isTrue,
    );
    expect(expLog[15].titleKo.contains('실전'), isTrue);
    for (var i = 0; i < expLog.length; i++) {
      expect(expLog[i].levelNumber, i + 1);
      expect(expLog[i].id, 'H-FN-${(31 + i).toString().padLeft(2, '0')}');
    }
  });

  test('generator covers all H-FN levels including exp-log', () {
    final gen = HighFunctionProblemGenerator();
    for (final level in highFunctionSkillLevels.where((l) => l.implemented)) {
      final ps = gen.generate(level.id, 6);
      expect(ps.length, greaterThanOrEqualTo(4), reason: level.id);
      for (final p in ps) {
        expect(p.explanation.length, greaterThan(10), reason: level.id);
      }
    }
  });

  test('theory pages for H-FN-31~46', () {
    for (var i = 31; i <= 46; i++) {
      final id = 'H-FN-${i.toString().padLeft(2, '0')}';
      final pages = HighFunctionTheoryPages.pagesFor(id);
      final title = HighFunctionTheoryPages.titleFor(id);
      expect(pages.length, greaterThanOrEqualTo(4), reason: id);
      expect(title, isNotNull, reason: id);
      expect(
        pages.last.contains('문제 시작') || pages.last.contains('연습'),
        isTrue,
        reason: id,
      );
    }
  });

  test('H-FN-31~46 foundation theory is detailed (6 pages)', () {
    for (var i = 31; i <= 46; i++) {
      final id = 'H-FN-${i.toString().padLeft(2, '0')}';
      final pages = HighFunctionTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
    }
  });

  test('H-FN-31~46 generate varied problems with explanations', () {
    final gen = HighFunctionProblemGenerator();
    for (var i = 31; i <= 46; i++) {
      final id = 'H-FN-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 16);
      expect(ps.length, greaterThanOrEqualTo(8), reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, greaterThanOrEqualTo(6), reason: id);
      for (final p in ps) {
        expect(p.explanation.length, greaterThanOrEqualTo(12), reason: id);
        final n = int.tryParse(p.answer);
        expect(n != null && n >= 1 && n <= 5, isTrue, reason: id);
      }
    }
  });

  test('H-FN-36 & 43 equation curriculum keywords', () {
    final t36 = HighFunctionTheoryPages.pagesFor('H-FN-36').join();
    final t43 = HighFunctionTheoryPages.pagesFor('H-FN-43').join();
    expect(t36.contains('치환') || t36.contains('t='), isTrue);
    expect(t36.contains('밑 통일') || t36.contains('밑'), isTrue);
    expect(t43.contains('진수') && t43.contains('검증'), isTrue);
    expect(
      t43.contains('무연근') || t43.contains('탈락') || t43.contains('조건'),
      isTrue,
    );
  });

  test('H-FN-36 & 43 equation problems include key types', () {
    final gen = HighFunctionProblemGenerator();
    final bag36 = StringBuffer();
    final bag43 = StringBuffer();
    for (final p in gen.generate('H-FN-36', 24)) {
      bag36.writeln(p.question);
      bag36.writeln(p.explanation);
    }
    for (final p in gen.generate('H-FN-43', 24)) {
      bag43.writeln(p.question);
      bag43.writeln(p.explanation);
    }
    final s36 = bag36.toString();
    final s43 = bag43.toString();
    expect(s36.contains('치환') || s36.contains('t=2'), isTrue);
    expect(s36.contains('밑') || s36.contains('2^{'), isTrue);
    expect(s43.contains('진수') || s43.contains('조건'), isTrue);
    expect(s43.contains('치환') || s43.contains('t=log'), isTrue);
    expect(s43.contains('밑') || s43.contains('log_4'), isTrue);
  });

  test('H-FN-41 same-base inverse relation in theory and problems', () {
    final t41 = HighFunctionTheoryPages.pagesFor('H-FN-41').join();
    expect(t41.contains('역함수'), isTrue);
    expect(t41.contains('y=x') || t41.contains('대칭'), isTrue);
    expect(t41.contains('log_a (a^x)') || t41.contains('a^{log'), isTrue);
    final gen = HighFunctionProblemGenerator();
    final bag = StringBuffer();
    for (final p in gen.generate('H-FN-41', 24)) {
      bag.writeln(p.question);
      bag.writeln(p.explanation);
    }
    final s = bag.toString();
    expect(s.contains('역함수') || s.contains('y=x'), isTrue);
    expect(
      s.contains('(8,3)') || s.contains('대응') || s.contains('f⁻¹'),
      isTrue,
    );
    expect(
      s.contains('a^{log') || s.contains('log_a') || s.contains('log_'),
      isTrue,
    );
  });

  test('H-FN-39 integer/fractional part & digits in theory and problems', () {
    final t39 = HighFunctionTheoryPages.pagesFor('H-FN-39').join();
    expect(t39.contains('정수부분') || t39.contains('정수 부분'), isTrue);
    expect(t39.contains('소수부분') || t39.contains('소수 부분'), isTrue);
    expect(t39.contains('자리수') || t39.contains('자리'), isTrue);
    final gen = HighFunctionProblemGenerator();
    final bag = StringBuffer();
    for (final p in gen.generate('H-FN-39', 24)) {
      bag.writeln(p.question);
      bag.writeln(p.explanation);
    }
    final s = bag.toString();
    expect(s.contains('자리수') || s.contains('정수'), isTrue);
    expect(s.contains('0.3010') || s.contains('log 2'), isTrue);
  });

  test('H-FN-44 size-compare & inequality curriculum keywords in theory', () {
    final t44 = HighFunctionTheoryPages.pagesFor('H-FN-44').join();
    expect(t44.contains('크기비교') || t44.contains('크기 비교'), isTrue);
    expect(t44.contains('부등식') && t44.contains('반전'), isTrue);
    expect(t44.contains('치환') || t44.contains('t='), isTrue);
    expect(t44.contains('양변') || t44.contains('조건'), isTrue);
  });

  test('H-FN-44 size-compare & inequality problems include key types', () {
    final gen = HighFunctionProblemGenerator();
    final bag = StringBuffer();
    for (final p in gen.generate('H-FN-44', 24)) {
      bag.writeln(p.question);
      bag.writeln(p.explanation);
    }
    final s = bag.toString();
    expect(
      s.contains('크기 비교') || s.contains('크기비교') || s.contains('> 2^'),
      isTrue,
    );
    expect(s.contains('치환') || s.contains('t=2'), isTrue);
    expect(s.contains('양변') || s.contains('반전') || s.contains('0<a<1'), isTrue);
    expect(s.contains('log') || s.contains('log_'), isTrue);
  });

  test('H-FN-45 symmetry & intersections in theory and problems', () {
    final t45 = HighFunctionTheoryPages.pagesFor('H-FN-45').join();
    expect(t45.contains('대칭') || t45.contains('교점'), isTrue);
    expect(t45.contains('이동') || t45.contains('점근'), isTrue);
    final gen = HighFunctionProblemGenerator();
    final bag = StringBuffer();
    for (final p in gen.generate('H-FN-45', 24)) {
      bag.writeln(p.question);
      bag.writeln(p.explanation);
    }
    final s = bag.toString();
    expect(s.contains('대칭') || s.contains('−x') || s.contains('교점'), isTrue);
  });

  test('H-FN-43~46 curriculum keywords in theory', () {
    final t43 = HighFunctionTheoryPages.pagesFor('H-FN-43').join();
    final t44 = HighFunctionTheoryPages.pagesFor('H-FN-44').join();
    final t45 = HighFunctionTheoryPages.pagesFor('H-FN-45').join();
    final t46 = HighFunctionTheoryPages.pagesFor('H-FN-46').join();
    expect(
      t43.contains('진수') && (t43.contains('치환') || t43.contains('log')),
      isTrue,
    );
    expect(t44.contains('부등식') && t44.contains('반전'), isTrue);
    expect(
      t45.contains('이동') || t45.contains('점근') || t45.contains('교점'),
      isTrue,
    );
    expect(
      t46.contains('실전') ||
          t46.contains('활용') ||
          t46.contains('자리수') ||
          t46.contains('검증'),
      isTrue,
    );
  });

  test('MathProblemGenerator routes H-FN including 43~46', () {
    final gen = MathProblemGenerator();
    expect(gen.generate('H-FN-23', 3).length, 3);
    expect(gen.generate('H-FN-31', 3).length, 3);
    expect(gen.generate('H-FN-42', 3).length, 3);
    expect(gen.generate('H-FN-43', 3).length, 3);
    expect(gen.generate('H-FN-44', 3).length, 3);
    expect(gen.generate('H-FN-45', 3).length, 3);
    expect(gen.generate('H-FN-46', 3).length, 3);
  });

  test('새 유리 칸은 다음 단원을 잠그고 대결실에는 아직 없다', () {
    final rational = highFunctionSkillLevels
        .where((l) => l.category == OperationCategory.rationalFunction)
        .toList();
    expect(rational.map((l) => l.id).toList(), commonMath2RationalIds);
    for (final level in rational) {
      expect(level.conceptRevised, isTrue, reason: level.id);
      expect(
        HighFunctionTheoryPages.hasTheory(level.id),
        isTrue,
        reason: level.id,
      );
    }
    expect(curriculumPlacementFor('H-FN-47')?.topic, '유리식');
    expect(curriculumPlacementFor('H-FN-49')?.topic, '유리함수');
    expect(curriculumPlacementFor('H-FN-51')?.unit, isNot(contains('지수')));

    bool unlocked(int index, bool Function(String id) cleared) {
      if (index <= 0) return true;
      for (var j = index - 1; j >= 0; j--) {
        if (!rational[j].implemented) continue;
        return cleared(rational[j].id);
      }
      return true;
    }

    bool onlyExpr12(String id) => id == 'H-FN-01' || id == 'H-FN-02';
    final i47 = rational.indexWhere((l) => l.id == 'H-FN-47');
    final i48 = rational.indexWhere((l) => l.id == 'H-FN-48');
    final i03 = rational.indexWhere((l) => l.id == 'H-FN-03');
    expect(unlocked(i47, onlyExpr12), isTrue);
    expect(unlocked(i48, onlyExpr12), isFalse);
    expect(unlocked(i03, onlyExpr12), isFalse);
    bool throughPartial(String id) =>
        onlyExpr12(id) || id == 'H-FN-47' || id == 'H-FN-48';
    expect(unlocked(i03, throughPartial), isTrue);

    final duelIds = [
      for (final band in DuelStageTrees.mathTree())
        for (final folder in band.children)
          for (final leaf in folder.children) leaf.id,
    ];
    for (final id in highRationalDuelHoldIds) {
      expect(duelIds.contains(id), isFalse, reason: id);
    }
    expect(duelIds.contains('H-FN-01'), isTrue);
    expect(duelIds.contains('H-FN-03'), isTrue);
  });
}
