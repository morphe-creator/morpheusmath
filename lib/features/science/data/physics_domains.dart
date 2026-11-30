import 'package:flutter/material.dart';

/// 과학실험실 큰 갈래. 중1을 넣고, 중2·중3·물리2·대학은 같은 갈래에 겹쳐 쌓는다.
/// 「역학과 에너지」는 물리 바로 옆 별도 갈래다(물리Ⅱ에 가까운 심화).
enum PhysicsDomain { physics, mechEnergy, chemistry, biology, earth, general }

extension PhysicsDomainX on PhysicsDomain {
  String get titleKo => switch (this) {
        PhysicsDomain.physics => '물리',
        PhysicsDomain.mechEnergy => '역학과 에너지',
        PhysicsDomain.chemistry => '화학',
        PhysicsDomain.biology => '생명',
        PhysicsDomain.earth => '지구과학',
        PhysicsDomain.general => '기타',
      };

  Color get mapAccent => switch (this) {
        PhysicsDomain.physics => const Color(0xFF64B5F6),
        PhysicsDomain.mechEnergy => const Color(0xFF7986CB),
        PhysicsDomain.chemistry => const Color(0xFFCE93D8),
        PhysicsDomain.biology => const Color(0xFF81C784),
        PhysicsDomain.earth => const Color(0xFF4FC3F7),
        PhysicsDomain.general => const Color(0xFFA5D6A7),
      };

  String get subtitleKo => switch (this) {
        PhysicsDomain.physics => '힘·열·기체에서 전자기·파동·현대물리까지',
        PhysicsDomain.mechEnergy => '시공간과 운동, 열과 에너지, 탄성파와 소리',
        PhysicsDomain.chemistry => '상태 변화에서 입자·반응까지',
        PhysicsDomain.biology => '세포에서 다양성·에너지·유전까지',
        PhysicsDomain.earth => '태양계에서 지권·날씨·우주까지',
        PhysicsDomain.general => '탐구 방법과 과학·문명·지속가능한 삶',
      };

  /// [PhysicsForest] 구역 id. 물리 안 구역은 나중에 학년 보기로도 가른다.
  List<String> get zoneIds => switch (this) {
        PhysicsDomain.physics => const [
            'middle1-u03',
            'middle1-u05',
            'middle1-u06',
            'force-kinds',
            'heat',
            'fluid',
            'motion',
            'energy',
            'density',
            'electric',
            'light',
            'thermo',
            'modern',
            'mech-p1',
            'mech-p2',
          ],
        PhysicsDomain.mechEnergy => const [
            'mech-energy',
            'mech-energy-heat',
            'mech-energy-wave',
          ],
        PhysicsDomain.chemistry => const ['middle1-u04', 'matter'],
        PhysicsDomain.biology => const ['middle1-u02', 'life'],
        PhysicsDomain.earth => const ['middle1-u07', 'earth'],
        PhysicsDomain.general => const [
            'middle1-u01',
            'society',
            'integrated-science2-u01',
            'integrated-science2-u02',
            'integrated-science2-u03',
            'integrated-science2-u04',
            'integrated-science2-u05',
            'integrated-science2-u06',
            'integrated-science2-u07',
          ],
      };
}
