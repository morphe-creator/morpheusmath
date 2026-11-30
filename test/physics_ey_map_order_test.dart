import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('역학과 에너지는 과학학습소에서 물리 바로 옆 갈래다', () {
    final values = PhysicsDomain.values;
    expect(values.indexOf(PhysicsDomain.mechEnergy),
        values.indexOf(PhysicsDomain.physics) + 1);
    expect(PhysicsDomain.mechEnergy.titleKo, '역학과 에너지');
    expect(PhysicsDomain.mechEnergy.zoneIds,
        ['mech-energy', 'mech-energy-heat', 'mech-energy-wave']);
    expect(PhysicsDomain.mechEnergy.zoneIds, MechEnergyCatalog.zoneIds);
    for (final id in MechEnergyCatalog.zoneIds) {
      expect(PhysicsDomain.physics.zoneIds, isNot(contains(id)));
    }
  });

  test('새 존은 학습 순서대로 개념·기본·유형 노드, 끝에 통합 모의 둘을 갖는다', () {
    final zone = PhysicsForest.learningZones
        .firstWhere((z) => z.id == MechEnergyCatalog.zoneId);
    expect(zone.titleKo, '역학과 에너지');
    expect(zone.subtitleKo, '시공간과 운동');
    const topics = [
      '01A', '01B', '02A', '02B', '03A', '03B', '04A', '04B', '05', '06',
    ];
    expect(zone.levels.map((l) => l.id).toList(), [
      for (final t in topics) ...['P-EY-$t-T', 'P-EY-$t-B', 'P-EY-$t-P'],
      'P-EY-I-M1',
      'P-EY-I-M2',
    ]);
    for (final l in zone.levels) {
      expect(l.unitIndex, 21, reason: l.id);
      expect(l.playable, isTrue, reason: l.id);
      expect(l.kind == ScienceNodeKind.advanced, isFalse, reason: l.id);
      expect(l.titleKo.contains('P-EY'), isFalse);
    }
    expect(PhysicsForest.byId('P-EY-I-M1')?.kind, ScienceNodeKind.exam);
    expect(PhysicsForest.byId('P-EY-03A-B')?.kind, ScienceNodeKind.practice);
    expect(MechEnergyCatalog.kindOf('P-EY-01A-T'), EyNodeKind.concept);
    expect(MechEnergyCatalog.kindOf('P-EY-01A-B'), EyNodeKind.basic);
    expect(MechEnergyCatalog.kindOf('P-EY-01A-P'), EyNodeKind.type);
    expect(MechEnergyCatalog.kindOf('P-EY-I-M2'), EyNodeKind.mock);
    expect(MechEnergyCatalog.kindOf('P-EY-17-T'), isNull);
  });

  test('대단원 Ⅱ·Ⅲ 존도 개념·기본·유형 순서, 끝에 통합 모의 둘이다', () {
    const cases = {
      'mech-energy-heat': (
        '열과 에너지',
        ['07', '08A', '08B', '09', '10', '11'],
        'II',
        22,
      ),
      'mech-energy-wave': (
        '탄성파와 소리',
        ['12', '13', '14', '15', '16'],
        'III',
        23,
      ),
    };
    for (final e in cases.entries) {
      final zone = PhysicsForest.learningZones.firstWhere((z) => z.id == e.key);
      final (sub, topics, roman, idx) = e.value;
      expect(zone.titleKo, '역학과 에너지');
      expect(zone.subtitleKo, sub);
      expect(zone.levels.map((l) => l.id).toList(), [
        for (final t in topics) ...['P-EY-$t-T', 'P-EY-$t-B', 'P-EY-$t-P'],
        'P-EY-$roman-M1',
        'P-EY-$roman-M2',
      ]);
      for (final l in zone.levels) {
        expect(l.unitIndex, idx, reason: l.id);
        expect(l.playable, isTrue, reason: l.id);
      }
    }
    // 다음 노드 안내는 같은 대단원 안에서만 이어진다.
    expect(MechEnergyCatalog.levelIdsWith('P-EY-06-P').last, 'P-EY-I-M2');
    expect(MechEnergyCatalog.levelIdsWith('P-EY-07-T').first, 'P-EY-07-T');
  });

  test('예전 -P(기본+유형) 기록은 -B로 옮겨지고 -P는 그대로 남는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final scores = ScienceScoreRepository(prefs);
    await scores.savePracticeBest(levelId: 'P-EY-01A-P', correct: 25, total: 28);
    await scores.savePracticeBest(levelId: 'P-EY-01B-P', correct: 17, total: 18);
    expect(await MechEnergyCatalog.migrateSplitPractice(scores), isTrue);
    expect(scores.bestFor('P-EY-01A-B')?.correct, 25);
    expect(scores.bestFor('P-EY-01A-P')?.total, 28);
    // 이미 나뉜 뒤의 유형 기록(18문항)은 옮기지 않는다.
    expect(scores.bestFor('P-EY-01B-B'), isNull);
    expect(await MechEnergyCatalog.migrateSplitPractice(scores), isFalse);
  });

  test('옛 힘역학 존과 ID는 그대로 남고 P-EY 중복·P-EY-00은 없다', () {
    final zoneIds = PhysicsForest.learningZones.map((z) => z.id).toSet();
    for (final id in ['force-kinds', 'motion', 'energy', 'mech-p1', 'mech-p2']) {
      expect(zoneIds, contains(id));
    }
    final all = PhysicsForest.allLevels.map((l) => l.id).toList();
    expect(all.toSet().length, all.length);
    expect(all.where((id) => id.startsWith('P-EY-00')), isEmpty);
    expect(all.where((id) => id.startsWith('P-EY-') && id.endsWith('-A')),
        isEmpty);
    expect(PhysicsForest.byId('P-ME-C2-04-L'), isNotNull);
  });
}
