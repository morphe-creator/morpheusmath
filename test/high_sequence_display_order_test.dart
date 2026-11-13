import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

void main() {
  final byId = {
    for (final l in arithmeticSequenceSkillLevels) l.id: l,
  };

  test('등차 줄기 Lv1~13 순차·제목', () {
    expect(highArithmeticSequenceLevelIds.length, 13);
    for (var i = 0; i < highArithmeticSequenceLevelIds.length; i++) {
      final id = highArithmeticSequenceLevelIds[i];
      final level = byId[id]!;
      expect(level.levelNumber, i + 1, reason: id);
      expect(highSequenceDisplayLevel(id), i + 1, reason: id);
      expect(level.titleKo.startsWith('등차${i + 1}'), isTrue, reason: id);
      expect(level.gradeBand, GradeBand.high);
    }
  });

  test('등비 줄기 Lv1~12 순차·제목', () {
    expect(highGeometricSequenceLevelIds.length, 12);
    for (var i = 0; i < highGeometricSequenceLevelIds.length; i++) {
      final id = highGeometricSequenceLevelIds[i];
      final level = byId[id]!;
      expect(level.levelNumber, i + 1, reason: id);
      expect(highSequenceDisplayLevel(id), i + 1, reason: id);
      expect(level.titleKo.startsWith('등비${i + 1}'), isTrue, reason: id);
    }
  });

  test('시그마 줄기 Lv1~24 순차·제목', () {
    expect(highSigmaLevelIds.length, 24);
    for (var i = 0; i < highSigmaLevelIds.length; i++) {
      final id = highSigmaLevelIds[i];
      final level = byId[id]!;
      expect(level.levelNumber, i + 1, reason: id);
      expect(highSequenceDisplayLevel(id), i + 1, reason: id);
      expect(level.titleKo.startsWith('시그마${i + 1}'), isTrue, reason: id);
    }
  });

  test('시그마 커리큘럼 순서(합·차·첨자·등차 < k²) 유지', () {
    final byLv = {
      for (final e in arithmeticSequenceSkillLevels)
        if (e.id.startsWith('SIG-')) e.id: e.levelNumber,
    };
    expect(byLv['SIG-24']!, lessThan(byLv['SIG-05']!));
    expect(byLv['SIG-13']!, lessThan(byLv['SIG-05']!));
    expect(byLv['SIG-08']!, lessThan(byLv['SIG-05']!));
    expect(byLv['SIG-24']!, byLv['SIG-09']! + 1);
    expect(byLv['SIG-13']!, greaterThan(byLv['SIG-24']!));
    expect(byLv['SIG-08']!, greaterThan(byLv['SIG-13']!));
    expect(byLv['SIG-06']!, greaterThan(byLv['SIG-08']!));
  });

  test('전체 레벨 개수 49 (등차13+등비12+시그마24)', () {
    expect(arithmeticSequenceSkillLevels.length, 49);
  });
}
