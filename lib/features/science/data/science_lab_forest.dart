import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_subject_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 과학실험소 맵. 학습소와 별도로 연다.
class ScienceLabForest {
  ScienceLabForest._();

  static ScienceLevel _lab(String id) => PhysicsForest.byId(id)!;

  static List<ScienceMapZone> zonesFor(PhysicsDomain domain) {
    return switch (domain) {
      PhysicsDomain.physics => physicsZones,
      PhysicsDomain.chemistry => chemistryZones,
      PhysicsDomain.mechEnergy ||
      PhysicsDomain.biology ||
      PhysicsDomain.earth ||
      PhysicsDomain.general =>
        const [],
    };
  }

  static List<ScienceMapZone> get zones => [
        ...physicsZones,
        ...chemistryZones,
      ];

  static List<ScienceMapZone> get physicsZones => [
        ScienceMapZone(
          id: 'lab-motion',
          titleKo: '움직임 실험',
          subtitleKo: '가로수가 스치고, 아래로 놓인다',
          accentValue: 0xFF64B5F6,
          levels: [
            _lab(ForceMechanicsCycle2.labId),
            _lab(PhysicsForest.fallLabId),
            _lab(PhysicsForest.projectileLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-energy',
          titleKo: '에너지 실험',
          subtitleKo: '말뚝에 박히는 일',
          accentValue: 0xFFFFD54F,
          levels: [
            _lab(PhysicsForest.pileLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-fluid',
          titleKo: '유체 실험',
          subtitleKo: '짐과 잠기는 높이, 찌르는 압력',
          accentValue: 0xFF4DB6AC,
          levels: [
            _lab(PhysicsForest.pressureLabId),
            _lab(PhysicsForest.boatLabId),
            _lab(PhysicsForest.gasLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-heat',
          titleKo: '열 실험',
          subtitleKo: '세 길, 바이메탈, 물의 느림',
          accentValue: 0xFFFF8A65,
          levels: [
            _lab(PhysicsForest.heatLabId),
            _lab(PhysicsForest.expandLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-electric',
          titleKo: '전기 실험',
          subtitleKo: '전하, 닫힌 길, 유도 전류',
          accentValue: 0xFFFFB74D,
          levels: [
            _lab(PhysicsForest.chargeLabId),
            _lab(PhysicsForest.circuitLabId),
            _lab(PhysicsForest.magnetLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-optics',
          titleKo: '광학 실험',
          subtitleKo: '거울과 렌즈, 상과 스크린',
          accentValue: 0xFFE1BEE7,
          levels: [
            _lab(PhysicsForest.mirrorLabId),
            _lab(PhysicsForest.lensLabId),
          ],
        ),
      ];

  static List<ScienceMapZone> get chemistryZones => [
        ScienceMapZone(
          id: 'lab-chem-acid',
          titleKo: '산·염기 실험',
          subtitleKo: '다양한 산·염기와 반대 방향',
          accentValue: 0xFFCE93D8,
          levels: [
            _lab(ScienceSubjectForest.neutralizationLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-chem-redox',
          titleKo: '산화환원 실험',
          subtitleKo: '금속의 자리바꿈',
          accentValue: 0xFFBA68C8,
          levels: [
            _lab(ScienceSubjectForest.redoxLabId),
          ],
        ),
        ScienceMapZone(
          id: 'lab-chem-flame',
          titleKo: '확인 실험',
          subtitleKo: '불꽃색으로 금속을 가른다',
          accentValue: 0xFFFFCC80,
          levels: [
            _lab(ScienceSubjectForest.flameLabId),
          ],
        ),
      ];
}
