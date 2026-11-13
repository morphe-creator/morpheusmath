import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  test('limit levels H-LIM-01~15 exist', () {
    final lim = highCalculusSkillLevels
        .where((l) => l.id.startsWith('H-LIM-'))
        .toList();
    expect(lim.length, 15);
    expect(lim.map((l) => l.id).toList(), [
      'H-LIM-01', 'H-LIM-02', 'H-LIM-03', 'H-LIM-05', 'H-LIM-04',
      'H-LIM-14', 'H-LIM-09', 'H-LIM-10', 'H-LIM-11', 'H-LIM-12',
      'H-LIM-06', 'H-LIM-07', 'H-LIM-08', 'H-LIM-13', 'H-LIM-15',
    ]);
    for (final level in lim) {
      expect(level.category, OperationCategory.limit);
    }
  });

  test('continuity levels H-CONT-01~10 exist after limits', () {
    final cont = highCalculusSkillLevels
        .where((l) => l.id.startsWith('H-CONT-'))
        .toList();
    expect(cont.length, 10);
    for (var i = 0; i < cont.length; i++) {
      expect(cont[i].id, 'H-CONT-${(i + 1).toString().padLeft(2, '0')}');
      expect(cont[i].levelNumber, i + 1);
      expect(cont[i].category, OperationCategory.continuity);
      expect(cont[i].implemented, isTrue);
    }
  });

  test('tree order: lim15 then cont then der', () {
    final ids = highCalculusSkillLevels.map((l) => l.id).toList();
    expect(ids.indexOf('H-LIM-15'), lessThan(ids.indexOf('H-CONT-01')));
    expect(ids.indexOf('H-CONT-10'), lessThan(ids.indexOf('H-DER-01')));
    expect(ids.indexOf('H-DER-12'), lessThan(ids.indexOf('H-INT-01')));
  });

  test('derivative levels 신판 23개와 고3 확장 2개가 있다', () {
    final ids = highCalculusSkillLevels.map((l) => l.id).toList();
    final der = highCalculusSkillLevels
        .where((l) => l.id.startsWith('H-DER-'))
        .toList();
    expect(der.length, 25);
    for (final l in der) {
      expect(l.category, OperationCategory.derivative);
      expect(
        l.implemented,
        !const {'H-DER-20', 'H-DER-21'}.contains(l.id),
        reason: l.id,
      );
    }
    // 지도 번호 1..25 순
    final byN = [...der]..sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
    for (var i = 0; i < byN.length; i++) {
      expect(byN[i].levelNumber, i + 1);
    }
    // 신판 기본 1~14 뒤에 심화 15~19, 모의 20~21, 고3 확장이 이어진다.
    expect(ids.indexOf('H-DER-03'), lessThan(ids.indexOf('H-DER-17')));
    expect(ids.indexOf('H-DER-17'), lessThan(ids.indexOf('H-DER-04')));
    expect(ids.indexOf('H-DER-17'), lessThan(ids.indexOf('H-DER-18')));
    expect(ids.indexOf('H-DER-18'), lessThan(ids.indexOf('H-DER-04')));
    expect(ids.indexOf('H-DER-09'), lessThan(ids.indexOf('H-DER-10')));
    expect(ids.indexOf('H-DER-10'), lessThan(ids.indexOf('H-DER-22')));
    expect(ids.indexOf('H-DER-22'), lessThan(ids.indexOf('H-DER-23')));
    expect(ids.indexOf('H-DER-23'), lessThan(ids.indexOf('H-DER-16')));
    expect(ids.indexOf('H-DER-16'), lessThan(ids.indexOf('H-DER-11')));
    expect(ids.indexOf('H-DER-12'), lessThan(ids.indexOf('H-DER-13')));
    expect(ids.indexOf('H-DER-13'), lessThan(ids.indexOf('H-DER-14')));
    expect(ids.indexOf('H-DER-19'), lessThan(ids.indexOf('H-DER-06')));
    expect(ids.indexOf('H-DER-06'), lessThan(ids.indexOf('H-DER-20')));
    expect(ids.indexOf('H-DER-21'), lessThan(ids.indexOf('H-DER-06-H3')));
  });

  test('H-DER-01~19 generate problems with explanations', () {
    final gen = HighCalculusProblemGenerator();
    for (var i = 1; i <= 19; i++) {
      final id = 'H-DER-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 8);
      expect(ps.length, 8, reason: id);
      for (final p in ps) {
        expect(p.question.trim().isNotEmpty, isTrue, reason: id);
        expect(p.answer.trim().isNotEmpty, isTrue, reason: id);
        expect(p.explanation.trim().length, greaterThan(15), reason: id);
      }
    }
  });

  test('P0 levels have generous S-grade time', () {
    for (final id in ['H-DER-13', 'H-DER-14', 'H-DER-15', 'H-DER-16']) {
      final lv = highCalculusSkillLevels.firstWhere((l) => l.id == id);
      expect(lv.sGradeSeconds, greaterThanOrEqualTo(18), reason: id);
    }
  });

  test('MathProblemGenerator routes H-DER levels', () {
    final gen = MathProblemGenerator();
    for (final id in [
      'H-DER-01',
      'H-DER-04',
      'H-DER-08',
      'H-DER-13',
      'H-DER-16',
      'H-DER-17',
      'H-DER-22',
      'H-DER-23',
      'H-DER-12',
    ]) {
      expect(gen.generate(id, 3).length, 3, reason: id);
    }
  });

  test('H-LIM-14/15 generate', () {
    final gen = HighCalculusProblemGenerator();
    for (final id in ['H-LIM-14', 'H-LIM-15']) {
      final ps = gen.generate(id, 10);
      expect(ps.length, 10, reason: id);
      for (final p in ps) {
        expect(p.explanation.length, greaterThan(15), reason: id);
      }
    }
  });

  test('H-CONT-01~10 generate problems with explanations', () {
    final gen = HighCalculusProblemGenerator();
    for (var i = 1; i <= 10; i++) {
      final id = 'H-CONT-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 8);
      expect(ps.length, 8, reason: id);
      for (final p in ps) {
        expect(p.question.trim().isNotEmpty, isTrue, reason: id);
        expect(p.answer.trim().isNotEmpty, isTrue, reason: id);
        expect(p.explanation.trim().length, greaterThan(15), reason: id);
      }
    }
  });

  test('MathProblemGenerator routes new lim/cont levels', () {
    final gen = MathProblemGenerator();
    for (final id in [
      'H-LIM-14',
      'H-LIM-15',
      'H-CONT-08',
      'H-CONT-09',
      'H-CONT-10',
    ]) {
      expect(gen.generate(id, 3).length, 3, reason: id);
    }
  });

  test('integral levels follow Word 01~26 order', () {
    final ints = highCalculusSkillLevels
        .where((l) => l.id.startsWith('H-INT-'))
        .toList();
    const expected = [
      'H-INT-01',
      'H-INT-02',
      'H-INT-03',
      'H-INT-13',
      'H-INT-14',
      'H-INT-14-1',
      'H-INT-04',
      'H-INT-05',
      'H-INT-06',
      'H-INT-07',
      'H-INT-15',
      'H-INT-15-1',
      'H-INT-08',
      'H-INT-16',
      'H-INT-17',
      'H-INT-17-1',
      'H-INT-09',
      'H-INT-10',
      'H-INT-18',
      'H-INT-18-1',
      'H-INT-11',
      'H-INT-19',
      'H-INT-19-1',
      'H-INT-12',
      'H-INT-20',
      'H-INT-20-1',
    ];
    expect(ints.length, 26);
    expect(ints.map((l) => l.id).toList(), expected);
    for (var i = 0; i < ints.length; i++) {
      expect(ints[i].category, OperationCategory.integral);
      expect(ints[i].implemented, isTrue);
      expect(ints[i].levelNumber, i + 1);
    }
  });

  test('H-INT-01~12 generate problems with explanations', () {
    final gen = HighCalculusProblemGenerator();
    for (var i = 1; i <= 12; i++) {
      final id = 'H-INT-${i.toString().padLeft(2, '0')}';
      final ps = gen.generate(id, 8);
      expect(ps.length, 8, reason: id);
      for (final p in ps) {
        expect(p.question.trim().isNotEmpty, isTrue, reason: id);
        expect(p.answer.trim().isNotEmpty, isTrue, reason: id);
        expect(p.explanation.trim().length, greaterThan(15), reason: id);
      }
    }
  });

  test('MathProblemGenerator routes H-INT levels', () {
    final gen = MathProblemGenerator();
    for (final id in ['H-INT-01', 'H-INT-04', 'H-INT-08', 'H-INT-12']) {
      expect(gen.generate(id, 3).length, 3, reason: id);
    }
  });
}
