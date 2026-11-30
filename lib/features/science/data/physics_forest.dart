import 'package:morpheusmath/features/science/data/force_kinds_cycle1.dart';
import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/science_subject_forest.dart';
import 'package:morpheusmath/features/science/data/science_integrated2.dart';
import 'package:morpheusmath/features/science/data/science_middle1_curriculum.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등→물리2 실전서 숲. 영역마다 나무가 바뀐다.
/// 학년 라벨은 id 주석에만. 유저 제목에는 쓰지 않는다.
class PhysicsForest {
  PhysicsForest._();

  static const boatLabId = 'P-FL-03-L';
  static const gasLabId = 'P-FL-04-L';
  static const fallLabId = 'P-ME-C2-04-L';
  static const pileLabId = 'P-ME-EN-05-L';
  static const mirrorLabId = 'P-WV-02-L';
  static const lensLabId = 'P-WV-02B-L';
  static const heatLabId = 'P-TH-02-L';
  static const expandLabId = 'P-TH-03-L';
  static const pressureLabId = 'P-FL-02-L';
  static const chargeLabId = 'P-EM-01-L';
  static const circuitLabId = 'P-EM-03-L';
  static const magnetLabId = 'P-EM-05-L';
  static const projectileLabId = 'P-ME-C2-07-L';
  static const modernId = 'P-MD-01-T';

  static List<ScienceMapZone> get zones => _mergeMiddle1Zones([
    ScienceMapZone(
      id: 'force-kinds',
      titleKo: '힘의 종류',
      subtitleKo: '중1 힘의 작용 · 밀고 당기는 느낌부터',
      accentValue: 0xFF80CBC4,
      levels: ForceKindsCycle1.levels,
    ),
    ScienceMapZone(
      id: 'motion',
      titleKo: '움직임',
      subtitleKo: '위치에서 낙하까지',
      accentValue: 0xFF64B5F6,
      levels: _withAdvanced(_motion),
    ),
    ScienceMapZone(
      id: 'energy',
      titleKo: '에너지',
      subtitleKo: '다섯 나무가 모이는 강',
      accentValue: 0xFFFFD54F,
      levels: _withAdvanced(_energy),
    ),
    ScienceMapZone(
      id: 'mech-p1',
      titleKo: '물리1 역학',
      subtitleKo: '운동량, 충돌, 원운동',
      accentValue: 0xFF4FC3F7,
      levels: _withAdvanced(_mechP1),
    ),
    ScienceMapZone(
      id: 'mech-p2',
      titleKo: '물리2 역학',
      subtitleKo: '진동, 중력, 회전',
      accentValue: 0xFF29B6F6,
      levels: _withAdvanced(_mechP2),
    ),
    // 역학과 에너지(P-EY-*): 대단원 Ⅰ·Ⅱ·Ⅲ 존. _withAdvanced를 쓰지 않는다.
    ...MechEnergyCatalog.zones,
    ScienceMapZone(
      id: 'fluid',
      titleKo: '압력·기체·부력',
      subtitleKo: '중1 밀도·압력·보일·샤를·뜨고 가라앉음',
      accentValue: 0xFF4DB6AC,
      levels: _withAdvanced(_fluidMiddle1),
    ),
    ScienceMapZone(
      id: 'density',
      titleKo: '밀도',
      subtitleKo: '같은 칸에 얼마나 들어 있나',
      accentValue: 0xFF26A69A,
      levels: _withAdvanced(_fluidLater),
    ),
    ScienceMapZone(
      id: 'electric',
      titleKo: '전기',
      subtitleKo: '전하에서 자기장까지',
      accentValue: 0xFFFFB74D,
      levels: _electric,
    ),
    ScienceMapZone(
      id: 'light',
      titleKo: '빛',
      subtitleKo: '직진, 반사, 파동 다리',
      accentValue: 0xFFE1BEE7,
      levels: _light,
    ),
    ScienceMapZone(
      id: 'heat',
      titleKo: '열',
      subtitleKo: '중1 온도·이동·팽창',
      accentValue: 0xFFFF8A65,
      levels: _heatMiddle1,
    ),
    ScienceMapZone(
      id: 'thermo',
      titleKo: '열역학',
      subtitleKo: '내부에너지에서 열기관까지',
      accentValue: 0xFFFF7043,
      levels: _heatLater,
    ),
    ScienceMapZone(
      id: 'modern',
      titleKo: '현대물리',
      subtitleKo: '광전, 물질파, 핵',
      accentValue: 0xFF90A4AE,
      levels: _modern,
    ),
    ScienceMapZone(
      id: 'society',
      titleKo: '탐구와 문명',
      subtitleKo: '중1 1단원 · 과학과 인류의 지속가능한 삶',
      accentValue: 0xFFA5D6A7,
      levels: ScienceSubjectForest.society,
    ),
    ...ScienceIntegrated2.zones,
    ScienceMapZone(
      id: 'matter',
      titleKo: '물질',
      subtitleKo: '중1 입자·상태에서 특성·원자·반응까지',
      accentValue: 0xFFCE93D8,
      levels: ScienceSubjectForest.matter,
    ),
    ScienceMapZone(
      id: 'life',
      titleKo: '생명',
      subtitleKo: '중1 세포·다양성에서 에너지·유전까지',
      accentValue: 0xFF81C784,
      levels: ScienceSubjectForest.life,
    ),
    ScienceMapZone(
      id: 'earth',
      titleKo: '지구와 우주',
      subtitleKo: '중1 태양계에서 지권·별·날씨까지',
      accentValue: 0xFF90CAF9,
      levels: ScienceSubjectForest.earth,
    ),
  ]);

  /// 중1 JSON 레벨은 단원 순서로 한 번만 보여 주고, 같은 id의 기존 별만
  /// 숨긴다. JSON에 대체 레벨이 없는 기존 심화·실험 별은 그대로 유지한다.
  static List<ScienceMapZone> _mergeMiddle1Zones(
    List<ScienceMapZone> legacy,
  ) {
    final replacementIds = {
      for (final zone in ScienceMiddle1Curriculum.zones)
        for (final level in zone.levels) level.id,
    };
    return [
      ...ScienceMiddle1Curriculum.zones,
      for (final zone in legacy)
        if (zone.levels.any((level) => !replacementIds.contains(level.id)))
          ScienceMapZone(
            id: zone.id,
            titleKo: zone.titleKo,
            subtitleKo: zone.subtitleKo,
            accentValue: zone.accentValue,
            levels: [
              for (final level in zone.levels)
                if (!replacementIds.contains(level.id)) level,
            ],
          ),
    ];
  }

  static List<ScienceLevel> get allLevels => [
    for (final zone in zones) ...zone.levels,
  ];

  /// 과학학습소 맵. 실험 별은 빼 둔다.
  static List<ScienceMapZone> get learningZones => [
    for (final zone in zones)
      if (zone.levels.any((l) => !l.isLab))
        ScienceMapZone(
          id: zone.id,
          titleKo: zone.titleKo,
          subtitleKo: zone.subtitleKo,
          accentValue: zone.accentValue,
          levels: [
            for (final l in zone.levels)
              if (!l.isLab) l,
          ],
        ),
  ];

  static List<ScienceLevel> get labLevels => [
    for (final zone in zones)
      for (final l in zone.levels)
        if (l.isLab) l,
  ];

  static ScienceLevel? byId(String id) {
    for (final level in allLevels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static String topicIdOf(String levelId) {
    if (levelId.endsWith('-T') ||
        levelId.endsWith('-P') ||
        levelId.endsWith('-X') ||
        levelId.endsWith('-L') ||
        levelId.endsWith('-A')) {
      return levelId.substring(0, levelId.length - 2);
    }
    return levelId;
  }

  /// 맵에 열린 다음 별. 학습소에서는 실험 별을 건너뛴다.
  static String? nextPlayableId(String levelId) {
    final playable = [
      for (final level in allLevels)
        if (level.playable && !level.isLab) level,
    ];
    final i = playable.indexWhere((level) => level.id == levelId);
    if (i < 0 || i + 1 >= playable.length) return null;
    return playable[i + 1].id;
  }

  static String nextCtaLabel(String levelId) {
    final next = byId(nextPlayableId(levelId) ?? '');
    if (next == null) return '다음 별';
    return switch (next.kind) {
      ScienceNodeKind.practice => '연습하기',
      ScienceNodeKind.exam => '실전 풀기',
      ScienceNodeKind.advanced => '심화하기',
      ScienceNodeKind.lab => '실험하기',
      ScienceNodeKind.theory => '다음 개념',
    };
  }

  /// 연습 노드 뒤에 심화 1을 붙인다. 이미 -A 가 있으면 건너뛴다.
  static List<ScienceLevel> _withAdvanced(List<ScienceLevel> src) {
    final have = {for (final l in src) l.id};
    final out = <ScienceLevel>[];
    for (final l in src) {
      out.add(l);
      if (!l.isPractice) continue;
      final id = '${topicIdOf(l.id)}-A';
      if (have.contains(id)) continue;
      out.add(
        ScienceLevel(
          id: id,
          unitIndex: l.unitIndex,
          kind: ScienceNodeKind.advanced,
          titleKo: l.titleKo,
          subtitleKo: '심화 1',
          goalKo: '같은 주제를 함정과 두 단계로 다시 고른다.',
          playable: true,
        ),
      );
    }
    return out;
  }

  static const _m1HeatTopics = {'P-TH-01', 'P-TH-02', 'P-TH-03'};
  // 밀도(P-FL-01)는 부력 앞에 둔다. 「밀도」 구역(id 'density')은 비어 맵에서 보이지 않는다(id 유지).
  static const _m1FluidTopics = {
    'P-FL-01',
    'P-FL-02',
    'P-FL-03',
    'P-FL-04',
    'P-FL-05',
  };
  static const _m1FluidOrder = [
    'P-FL-01',
    'P-FL-02',
    'P-FL-03',
    'P-FL-04',
    'P-FL-05',
  ];

  static List<ScienceLevel> get _heatMiddle1 => [
    for (final l in _heat)
      if (_m1HeatTopics.contains(topicIdOf(l.id))) l,
  ];

  static List<ScienceLevel> get _heatLater => [
    for (final l in _heat)
      if (!_m1HeatTopics.contains(topicIdOf(l.id))) l,
  ];

  static List<ScienceLevel> get _fluidMiddle1 => [
    for (final topic in _m1FluidOrder)
      for (final l in _fluid)
        if (topicIdOf(l.id) == topic) l,
  ];

  static List<ScienceLevel> get _fluidLater => [
    for (final l in _fluid)
      if (!_m1FluidTopics.contains(topicIdOf(l.id))) l,
  ];

  static const List<ScienceLevel> _motion = [
    ScienceLevel(
      id: 'P-ME-C2-01-T',
      unitIndex: 2,
      kind: ScienceNodeKind.theory,
      titleKo: '위치·이동',
      subtitleKo: '어디 있었는지, 얼마나 옮겼는지',
      goalKo: '위치와 이동을 장면으로 가른다. 빠름은 아직 부르지 않는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-01-P',
      unitIndex: 2,
      kind: ScienceNodeKind.practice,
      titleKo: '위치·이동',
      subtitleKo: '자리와 옮긴 거리',
      goalKo: '위치와 이동을 짧은 문제로 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-02-T',
      unitIndex: 2,
      kind: ScienceNodeKind.theory,
      titleKo: '등속',
      subtitleKo: '같은 빠르기로 같은 방향',
      goalKo: '알짜힘이 이야기를 바꾸지 않으면 가로수 간격이 고르다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-02-P',
      unitIndex: 2,
      kind: ScienceNodeKind.practice,
      titleKo: '등속',
      subtitleKo: '박자가 고른 가로수',
      goalKo: '등속과 빨라지는 장면을 가른다.',
      playable: true,
    ),
    ...ForceMechanicsCycle2.levels,
    ScienceLevel(
      id: 'P-ME-C2-05-T',
      unitIndex: 2,
      kind: ScienceNodeKind.theory,
      titleKo: 'x-t 읽기',
      subtitleKo: '선은 그렸는데 창밖이 안 보이던 자리',
      goalKo: '자리-시간 그래프의 기울기가 지금 빠름임을, 창밖 가로수 박자로 되돌린다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-05-P',
      unitIndex: 2,
      kind: ScienceNodeKind.practice,
      titleKo: 'x-t 읽기',
      subtitleKo: '기울기가 지금 빠름',
      goalKo: '자리-시간 선의 기울기를 가로수 박자로 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-06-T',
      unitIndex: 2,
      kind: ScienceNodeKind.theory,
      titleKo: 'v-t 읽기',
      subtitleKo: '같은 차, 같은 창의 다른 그림',
      goalKo: '속도-시간 그래프의 기울기는 불어남, 아래 넓이는 간 거리.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-06-P',
      unitIndex: 2,
      kind: ScienceNodeKind.practice,
      titleKo: 'v-t 읽기',
      subtitleKo: '기울기=불어남, 넓이=이동',
      goalKo: '속도-시간 선의 기울기와 아래 칸을 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-04-T',
      unitIndex: 2,
      kind: ScienceNodeKind.theory,
      titleKo: '낙하',
      subtitleKo: '아래로 놓아주면',
      goalKo: '중력 이웃. 아래로 놓인 움직임을 이야기로 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: fallLabId,
      unitIndex: 2,
      kind: ScienceNodeKind.lab,
      titleKo: '자유낙하 실험',
      subtitleKo: '같은 높이에서 놓기와 수평 던지기',
      goalKo: '연직 시간은 질량을 안 가린다. 은설은 +x, 흑설은 −x. 마주 보면 부딪친다. 공기가 있으면 빨라짐이 꺾인다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-C2-04-P',
      unitIndex: 2,
      kind: ScienceNodeKind.practice,
      titleKo: '낙하',
      subtitleKo: '놓는 순간부터 아래',
      goalKo: '낙하가 중력의 이야기임을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: projectileLabId,
      unitIndex: 2,
      kind: ScienceNodeKind.lab,
      titleKo: '포물선 실험',
      subtitleKo: '30·45·60°, 높이 그래프와 수평거리',
      goalKo: '같은 속력이면 45°가 가장 멀다. 수평은 등속, 연직만 g=10.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _energy = [
    ScienceLevel(
      id: 'P-ME-EN-01-T',
      unitIndex: 3,
      kind: ScienceNodeKind.theory,
      titleKo: '일',
      subtitleKo: '힘이 밀며 자리를 옮길 때',
      goalKo: '일은 힘이 움직임을 따라 자리를 바꿀 때의 이야기.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-01-P',
      unitIndex: 3,
      kind: ScienceNodeKind.practice,
      titleKo: '일',
      subtitleKo: '밀었는데 안 움직이면',
      goalKo: '일이 생기는 장면을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-02-T',
      unitIndex: 3,
      kind: ScienceNodeKind.theory,
      titleKo: '운동에너지',
      subtitleKo: '움직임 속에 들어 있는 일',
      goalKo: '더 빠르거나 더 많이 있으면 움직임 속 일이 커진다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-02-P',
      unitIndex: 3,
      kind: ScienceNodeKind.practice,
      titleKo: '운동에너지',
      subtitleKo: '빠름과 얼마나 있는지',
      goalKo: '움직임 속 일이 언제 더 큰지 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-03-T',
      unitIndex: 3,
      kind: ScienceNodeKind.theory,
      titleKo: '위치에너지',
      subtitleKo: '높이 둔 자리에 남겨 둔 일',
      goalKo: '높이 들면 떨어질 자리가 남는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-03-P',
      unitIndex: 3,
      kind: ScienceNodeKind.practice,
      titleKo: '위치에너지',
      subtitleKo: '선반 위의 상자',
      goalKo: '높이 둔 일의 자리를 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-04-T',
      unitIndex: 3,
      kind: ScienceNodeKind.theory,
      titleKo: '역학적 에너지',
      subtitleKo: '움직임과 높이가 주고받는 강',
      goalKo: '두 일이 한 이야기처럼 오간다. 에너지 허브.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-EN-04-P',
      unitIndex: 3,
      kind: ScienceNodeKind.practice,
      titleKo: '역학적 에너지',
      subtitleKo: '언덕을 내려올 때',
      goalKo: '높이와 움직임이 주고받는 장면을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: pileLabId,
      unitIndex: 3,
      kind: ScienceNodeKind.lab,
      titleKo: '말뚝 한 일 실험',
      subtitleKo: '떨어져 박히며 한 일이 된다',
      goalKo: '위치에너지가 운동에너지로, 박히면 한 일. W=f·d=mgh.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _fluid = [
    ScienceLevel(
      id: 'P-FL-01-T',
      unitIndex: 4,
      kind: ScienceNodeKind.theory,
      titleKo: '밀도 느낌',
      subtitleKo: '같은 칸에 얼마나 들어 있나',
      goalKo: '밀도는 같은 부피에서 질량. 부력의 이웃.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-01-P',
      unitIndex: 4,
      kind: ScienceNodeKind.practice,
      titleKo: '밀도 느낌',
      subtitleKo: '같은 부피에서 질량',
      goalKo: '같은 부피에서 질량을 고르고, 어느 물인지를 전제한다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-02-T',
      unitIndex: 4,
      kind: ScienceNodeKind.theory,
      titleKo: '압력',
      subtitleKo: '같은 힘을 면적으로, 기체는 충돌',
      goalKo: '압력은 면적에 수직인 힘이다. 기체는 입자가 벽을 쳐서 민다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-02-P',
      unitIndex: 4,
      kind: ScienceNodeKind.practice,
      titleKo: '압력',
      subtitleKo: '못, 널빤지, 축구공',
      goalKo: '좁을수록, 공기가 많을수록 압력이 커지는 장면을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: pressureLabId,
      unitIndex: 4,
      kind: ScienceNodeKind.lab,
      titleKo: '압력 실험',
      subtitleKo: '같은 힘, 다른 면적, 공기에 입자',
      goalKo: '좁을수록 나무가 들어가고, 같은 칸에 공기가 늘면 벽을 더 자주 친다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-03-T',
      unitIndex: 4,
      kind: ScienceNodeKind.theory,
      titleKo: '부력',
      subtitleKo: '밀려난 물이 위로 밀어 줌',
      goalKo: '부력은 밀려난 물의 무게. 중력·밀도 이웃.',
      playable: true,
    ),
    ScienceLevel(
      id: boatLabId,
      unitIndex: 4,
      kind: ScienceNodeKind.lab,
      titleKo: '부력 실험',
      subtitleKo: '배에 짐을 올리고 덜며 잠기는 높이',
      goalKo: '민물 1.0 / 바닷물 1.1, 짐 최대 3. 뜨면 부력≥배의 무게.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-03-P',
      unitIndex: 4,
      kind: ScienceNodeKind.practice,
      titleKo: '부력',
      subtitleKo: '뜨거나 가라앉거나',
      goalKo: '어느 물인지와 부력≥배의 무게를 전제로 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-04-T',
      unitIndex: 4,
      kind: ScienceNodeKind.theory,
      titleKo: '보일: 압력과 부피',
      subtitleKo: '온도를 붙잡고 쥐면 더 밀어',
      goalKo: '온도가 같으면 칸이 줄수록 입자가 벽을 더 자주 친다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-04-P',
      unitIndex: 4,
      kind: ScienceNodeKind.practice,
      titleKo: '보일: 압력과 부피',
      subtitleKo: '주사기, 과자봉지, 기포',
      goalKo: '온도를 붙잡은 채 부피와 압력이 반대로 가는 장면을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: gasLabId,
      unitIndex: 4,
      kind: ScienceNodeKind.lab,
      titleKo: '보일·샤를·몰수 실험',
      subtitleKo: '실린더 입자, 고정핀, 넣는 기체, 절대 0도',
      goalKo: '온도를 붙잡으면 보일, 압력을 대기에 맞추면 샤를, 기체를 더 넣으면 몰수.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-05-T',
      unitIndex: 4,
      kind: ScienceNodeKind.theory,
      titleKo: '샤를: 온도와 부피',
      subtitleKo: '압력을 붙잡고 데우면 자리가 필요',
      goalKo: '압력이 같으면 온도가 오를수록 입자가 세게 밀어 칸이 넓어진다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-FL-05-P',
      unitIndex: 4,
      kind: ScienceNodeKind.practice,
      titleKo: '샤를: 온도와 부피',
      subtitleKo: '따뜻한 풍선, 식힌 페트병',
      goalKo: '압력을 붙잡은 채 온도가 부피를 밀어 올리는 장면을 고른다.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _electric = [
    ScienceLevel(
      id: 'P-EM-01-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전하의 밀고 당김',
      subtitleKo: '같은 것은 밀고, 다른 것은 당긴다',
      goalKo: '전기의 입구. 보이지 않아도 밀고 당긴다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-01-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전하의 밀고 당김',
      subtitleKo: '풍선과 머리카락',
      goalKo: '밀고 당기는 짝을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: chargeLabId,
      unitIndex: 5,
      kind: ScienceNodeKind.lab,
      titleKo: '전하 실험',
      subtitleKo: '같은 것은 밀고, 다른 것은 당긴다',
      goalKo: '두 공의 성격을 바꿔 밀고 당김을 본다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-02-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전류',
      subtitleKo: '전하가 길을 따라 흐름',
      goalKo: '전류는 전하가 전선을 따라 가는 이야기.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-02-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전류',
      subtitleKo: '길이 끊기면',
      goalKo: '전류가 흐르는 조건을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-03-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전압·저항',
      subtitleKo: '밀어 주는 높이와 길의 빽빽함',
      goalKo: '같은 길에서 미는 힘이 세면 흐름이 늘고, 길이 빽빽하면 줄어든다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-03-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전압·저항',
      subtitleKo: '같은 전선, 다른 밀기',
      goalKo: '전압과 저항이 흐름을 어떻게 바꾸는지를 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: circuitLabId,
      unitIndex: 5,
      kind: ScienceNodeKind.lab,
      titleKo: '회로 실험',
      subtitleKo: '전압·전류·저항, 도선의 길이·면적·종류',
      goalKo: '스위치를 켜 닫힌 길을 만들고, 전압과 저항이 전류를 바꾸는 장면을 본다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-04-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '자기',
      subtitleKo: '끌어당기고 밀어내는 또 다른 손',
      goalKo: '자석은 N과 S. 전기와 이웃이지만 다른 손.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-04-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '자기',
      subtitleKo: '같은 극, 다른 극',
      goalKo: '밀고 당기는 극을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-05-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전자석',
      subtitleKo: '전류가 잠시 자석이 됨',
      goalKo: '코일에 전류가 흐르면 자기 이야기가 켜진다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-05-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전자석',
      subtitleKo: '스위치를 끄면',
      goalKo: '전류가 꺼지면 자석도 꺼짐을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: magnetLabId,
      unitIndex: 5,
      kind: ScienceNodeKind.lab,
      titleKo: '유도 전류 실험',
      subtitleKo: '떨어뜨리기 · 회전, 전압과 전류 그래프',
      goalKo: '자석이 떨어지거나 돌 때 코일에 전류가 생기고, 빠를수록 커진다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-06-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전류와 자기장',
      subtitleKo: '흐르는 전하 둘레에 자기 이야기',
      goalKo: '전류 옆에 나침반이 돌아가는 장면. 중등의 심화.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-06-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전류와 자기장',
      subtitleKo: '전선 옆 나침반',
      goalKo: '전류와 자기 이야기의 이웃을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P1-01-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전기장',
      subtitleKo: '전하 둘레에 남는 밀고 당김',
      goalKo: '전기장은 단위 전하가 받는 힘의 자리.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P1-01-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전기장',
      subtitleKo: 'F=qE',
      goalKo: '전기장과 힘을 숫자로 잇는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P1-02-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '전위',
      subtitleKo: '높이처럼 남은 전기 자리',
      goalKo: '전위는 전기장의 높이. V=Ed.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P1-02-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '전위',
      subtitleKo: 'V=Ed',
      goalKo: '균일 전기장에서 전위차를 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P2-01-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '가우스',
      subtitleKo: '면으로 세는 전기 흐름',
      goalKo: '가우스 법칙. 닫힌 면의 선속은 속 전하.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P2-01-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '가우스',
      subtitleKo: 'Φ=Q/ε0, Φ=EA',
      goalKo: '선속과 전하를 잇는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P2-02-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '유도',
      subtitleKo: '변하는 자속이 전하를 민다',
      goalKo: '유도 기전력은 자속의 변화.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P2-02-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '유도',
      subtitleKo: 'ε=ΔΦ/Δt',
      goalKo: '자속 변화로 기전력을 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P2-03-T',
      unitIndex: 5,
      kind: ScienceNodeKind.theory,
      titleKo: '교류',
      subtitleKo: '밀고 당김이 박자로 바뀜',
      goalKo: '교류는 전압이 왕복하는 흐름.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-EM-P2-03-P',
      unitIndex: 5,
      kind: ScienceNodeKind.practice,
      titleKo: '교류',
      subtitleKo: 'I=V/R',
      goalKo: '실효값과 옴의 법칙을 센다.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _light = [
    ScienceLevel(
      id: 'P-WV-01-T',
      unitIndex: 6,
      kind: ScienceNodeKind.theory,
      titleKo: '빛의 직진',
      subtitleKo: '곧은 길로 오는 빛',
      goalKo: '빛의 입구. 그림자는 곧은 길이 막힐 때.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-01-P',
      unitIndex: 6,
      kind: ScienceNodeKind.practice,
      titleKo: '빛의 직진',
      subtitleKo: '손과 그림자',
      goalKo: '곧은 빛과 그림자를 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-02-T',
      unitIndex: 6,
      kind: ScienceNodeKind.theory,
      titleKo: '반사·굴절',
      subtitleKo: '튕기거나 길을 꺾음',
      goalKo: '거울은 튕기고, 물속은 길을 꺾는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-02-P',
      unitIndex: 6,
      kind: ScienceNodeKind.practice,
      titleKo: '반사·굴절',
      subtitleKo: '거울과 빨대',
      goalKo: '튕김과 꺾임을 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: mirrorLabId,
      unitIndex: 6,
      kind: ScienceNodeKind.lab,
      titleKo: '오목·볼록 거울 실험',
      subtitleKo: '물체 거리와 스크린 거리로 상을 찾는다',
      goalKo: '오목거울은 모으고 볼록거울은 퍼뜨린다. 실상은 스크린 거리를 상 거리에 맞출 때 또렷하다.',
      playable: true,
    ),
    ScienceLevel(
      id: lensLabId,
      unitIndex: 6,
      kind: ScienceNodeKind.lab,
      titleKo: '볼록·오목 렌즈 실험',
      subtitleKo: '렌즈와 스크린 사이로 상을 찾는다',
      goalKo: '볼록렌즈는 모으고 오목렌즈는 퍼뜨린다. 실상은 렌즈와 스크린 거리가 상 거리와 같을 때 맺힌다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-03-T',
      unitIndex: 6,
      kind: ScienceNodeKind.theory,
      titleKo: '파동의 느낌',
      subtitleKo: '자리가 아니라 흔들림이 흐른다',
      goalKo: '전자기와 역학을 잇는 다리. 물결만 먼저.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-03-P',
      unitIndex: 6,
      kind: ScienceNodeKind.practice,
      titleKo: '파동의 느낌',
      subtitleKo: '줄의 출렁임',
      goalKo: '물질이 통째로 가지 않아도 흔들림이 감을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-P1-01-T',
      unitIndex: 6,
      kind: ScienceNodeKind.theory,
      titleKo: '간섭',
      subtitleKo: '두 물결이 만나 커지거나 꺼짐',
      goalKo: '같은 위상이면 보강, 어긋나면 상쇄.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-P1-01-P',
      unitIndex: 6,
      kind: ScienceNodeKind.practice,
      titleKo: '간섭',
      subtitleKo: '경로차와 파장',
      goalKo: '보강·상쇄 자리를 숫자로 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-P2-01-T',
      unitIndex: 6,
      kind: ScienceNodeKind.theory,
      titleKo: '회절',
      subtitleKo: '틈을 지나며 그늘로 굽음',
      goalKo: '틈이 파장에 가까우면 그림자가 흐려진다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-WV-P2-01-P',
      unitIndex: 6,
      kind: ScienceNodeKind.practice,
      titleKo: '회절',
      subtitleKo: 'a sinθ = λ',
      goalKo: '첫 최소 자리를 센다.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _heat = [
    ScienceLevel(
      id: 'P-TH-01-T',
      unitIndex: 7,
      kind: ScienceNodeKind.theory,
      titleKo: '온도와 열평형',
      subtitleKo: '입자의 활기, 같아질 때까지 열이 흐름',
      goalKo: '온도는 입자 움직임이고, 열은 뜨거운 쪽에서 차가운 쪽으로 옮겨 평형을 만든다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-01-P',
      unitIndex: 7,
      kind: ScienceNodeKind.practice,
      titleKo: '온도와 열평형',
      subtitleKo: '활기, 열과 온도, 평형',
      goalKo: '입자 말과 열평형을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-02-T',
      unitIndex: 7,
      kind: ScienceNodeKind.theory,
      titleKo: '열이 옮기는 세 길',
      subtitleKo: '전도·대류·복사가 다른 까닭',
      goalKo: '고체 이웃, 유체 자리 바꿈, 매질 없는 복사를 길로 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-02-P',
      unitIndex: 7,
      kind: ScienceNodeKind.practice,
      titleKo: '열이 옮기는 세 길',
      subtitleKo: '냄비, 온풍, 햇볕',
      goalKo: '세 길을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: heatLabId,
      unitIndex: 7,
      kind: ScienceNodeKind.lab,
      titleKo: '열이 옮기는 세 길 실험',
      subtitleKo: '금속 막대, 공기 순환, 태양과 지구',
      goalKo: '전도·대류·복사를 장면으로 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-03-T',
      unitIndex: 7,
      kind: ScienceNodeKind.theory,
      titleKo: '비열과 열팽창',
      subtitleKo: '같은 열인데 온도가 다른 이유, 자리가 넓어지는 이유',
      goalKo: '비열은 정성으로, 팽창은 입자 거리로 읽는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-03-P',
      unitIndex: 7,
      kind: ScienceNodeKind.practice,
      titleKo: '비열과 열팽창',
      subtitleKo: '물, 뚝배기, 철길 틈, 바이메탈',
      goalKo: '비열과 팽창 장면을 고른다.',
      playable: true,
    ),
    ScienceLevel(
      id: expandLabId,
      unitIndex: 7,
      kind: ScienceNodeKind.lab,
      titleKo: '비열과 열팽창 실험',
      subtitleKo: '바이메탈, 철길 틈, 물과 기름',
      goalKo: '잘 늘어나는 쪽으로 휘고, 물은 온도가 잘 안 변한다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-P1-01-T',
      unitIndex: 7,
      kind: ScienceNodeKind.theory,
      titleKo: '내부에너지',
      subtitleKo: '분자 흔들림에 숨은 일',
      goalKo: '내부에너지는 온도 칸에 모인 일.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-P1-01-P',
      unitIndex: 7,
      kind: ScienceNodeKind.practice,
      titleKo: '내부에너지',
      subtitleKo: 'Q=mcΔT',
      goalKo: '열량과 온도 변화를 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-P2-01-T',
      unitIndex: 7,
      kind: ScienceNodeKind.theory,
      titleKo: '열역학 제1법칙',
      subtitleKo: '들어온 열, 한 일, 남은 칸',
      goalKo: 'ΔU = Q − W. 부호를 장면으로.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-P2-01-P',
      unitIndex: 7,
      kind: ScienceNodeKind.practice,
      titleKo: '열역학 제1법칙',
      subtitleKo: 'ΔU=Q−W',
      goalKo: '열과 일로 내부에너지 변화를 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-P2-02-T',
      unitIndex: 7,
      kind: ScienceNodeKind.theory,
      titleKo: '열기관',
      subtitleKo: '뜨거운 칸에서 일을 빼냄',
      goalKo: '효율 e=W/Qh. 전부 일이 되진 않는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-TH-P2-02-P',
      unitIndex: 7,
      kind: ScienceNodeKind.practice,
      titleKo: '열기관',
      subtitleKo: 'e=W/Qh',
      goalKo: '받은 열과 한 일로 효율을 센다.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _modern = [
    ScienceLevel(
      id: modernId,
      unitIndex: 8,
      kind: ScienceNodeKind.theory,
      titleKo: '광전효과',
      subtitleKo: '빛 알갱이가 전자를 밀어냄',
      goalKo: 'K=hf−W. 진동수 문턱이 있다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-MD-01-P',
      unitIndex: 8,
      kind: ScienceNodeKind.practice,
      titleKo: '광전효과',
      subtitleKo: 'K=hf−W',
      goalKo: '광자 에너지와 일함수로 K를 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-MD-02-T',
      unitIndex: 8,
      kind: ScienceNodeKind.theory,
      titleKo: '드브로이',
      subtitleKo: '움직이는 것도 물결처럼',
      goalKo: '물질파 λ=h/p.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-MD-02-P',
      unitIndex: 8,
      kind: ScienceNodeKind.practice,
      titleKo: '드브로이',
      subtitleKo: 'λ=h/p',
      goalKo: '운동량과 파장을 잇는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-MD-03-T',
      unitIndex: 8,
      kind: ScienceNodeKind.theory,
      titleKo: '핵',
      subtitleKo: '양성자·중성자가 모인 알맹이',
      goalKo: '질량수 A=Z+N. 붕괴는 알맹이가 바뀜.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-MD-03-P',
      unitIndex: 8,
      kind: ScienceNodeKind.practice,
      titleKo: '핵',
      subtitleKo: 'A=Z+N',
      goalKo: '양성자·중성자·질량수를 센다.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _mechP1 = [
    ScienceLevel(
      id: 'P-ME-P1-01-T',
      unitIndex: 9,
      kind: ScienceNodeKind.theory,
      titleKo: '운동량',
      subtitleKo: '질량과 속도가 한 묶음',
      goalKo: 'p=mv. 무겁고 빠를수록 멈추기 어렵다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-01-P',
      unitIndex: 9,
      kind: ScienceNodeKind.practice,
      titleKo: '운동량',
      subtitleKo: 'p=mv',
      goalKo: '질량과 속도로 운동량을 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-02-T',
      unitIndex: 9,
      kind: ScienceNodeKind.theory,
      titleKo: '충격량',
      subtitleKo: '힘이 시간에 걸쳐 운동량을 바꿈',
      goalKo: 'J=FΔt=Δp. 같은 변화도 시간을 늘리면 힘이 작다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-02-P',
      unitIndex: 9,
      kind: ScienceNodeKind.practice,
      titleKo: '충격량',
      subtitleKo: 'J=FΔt',
      goalKo: '힘과 시간으로 충격량을 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-03-T',
      unitIndex: 9,
      kind: ScienceNodeKind.theory,
      titleKo: '충돌',
      subtitleKo: '두 운동량이 만나 나뉨',
      goalKo: '외력이 짧으면 운동량 합이 남는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-03-P',
      unitIndex: 9,
      kind: ScienceNodeKind.practice,
      titleKo: '충돌',
      subtitleKo: '붙거나 튕기거나',
      goalKo: '충돌 전후 운동량 합을 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-04-T',
      unitIndex: 9,
      kind: ScienceNodeKind.theory,
      titleKo: '등속원운동',
      subtitleKo: '빠르기는 같고 방향이 꺾임',
      goalKo: 'a=v²/r, ω=2π/T. 중심 쪽으로 남는 손.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P1-04-P',
      unitIndex: 9,
      kind: ScienceNodeKind.practice,
      titleKo: '등속원운동',
      subtitleKo: 'a=v²/r',
      goalKo: '속도와 반지름으로 向心加速度를 센다.',
      playable: true,
    ),
  ];

  static const List<ScienceLevel> _mechP2 = [
    ScienceLevel(
      id: 'P-ME-P2-01-T',
      unitIndex: 10,
      kind: ScienceNodeKind.theory,
      titleKo: '단진동',
      subtitleKo: '되돌아오는 흔들림',
      goalKo: 'ω=2π/T. 복원력이 중심을 부른다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P2-01-P',
      unitIndex: 10,
      kind: ScienceNodeKind.practice,
      titleKo: '단진동',
      subtitleKo: 'T와 ω',
      goalKo: '주기와 각진동수를 잇는다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P2-02-T',
      unitIndex: 10,
      kind: ScienceNodeKind.theory,
      titleKo: '중력과 케플러',
      subtitleKo: '행성 자리의 당김',
      goalKo: 'v²=GM/r. 가까이일수록 궤도 속력이 크다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P2-02-P',
      unitIndex: 10,
      kind: ScienceNodeKind.practice,
      titleKo: '중력과 케플러',
      subtitleKo: 'v²=GM/r',
      goalKo: 'GM과 r로 궤도 속력을 센다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P2-03-T',
      unitIndex: 10,
      kind: ScienceNodeKind.theory,
      titleKo: '각운동',
      subtitleKo: '돌며 남기는 회전 이야기',
      goalKo: 'L=Iω. 돌리는 손이 각운동량을 바꾼다.',
      playable: true,
    ),
    ScienceLevel(
      id: 'P-ME-P2-03-P',
      unitIndex: 10,
      kind: ScienceNodeKind.practice,
      titleKo: '각운동',
      subtitleKo: 'L=Iω',
      goalKo: '관성모멘트와 각속도로 각운동량을 센다.',
      playable: true,
    ),
  ];
}
