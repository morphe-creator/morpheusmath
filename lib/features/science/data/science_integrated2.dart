import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고1 통합과학2 U01~U07. 각 토픽은 개념 > 연습 > 실전 > 심화 순서다.
class ScienceIntegrated2 {
  ScienceIntegrated2._();

  static const firstTopicId = 'IS2-CD-01';

  static const _topics = <_Integrated2Topic>[
    _Integrated2Topic(1, 'IS2-CD-01', '지질 시대의 환경과 생물', '10통과2-01-01'),
    _Integrated2Topic(1, 'IS2-CD-02', '대멸종과 생물다양성 변화', '10통과2-01-01'),
    _Integrated2Topic(1, 'IS2-CD-03', '변이와 자연선택', '10통과2-01-02'),
    _Integrated2Topic(1, 'IS2-CD-04', '생물다양성과 보전', '10통과2-01-02'),
    _Integrated2Topic(
      2,
      'IS2-CD-05',
      '산소의 이동과 산화·환원',
      '10통과2-01-03',
      advanced: false,
    ),
    _Integrated2Topic(2, 'IS2-CD-06', '전자의 이동과 산화·환원', '10통과2-01-03'),
    _Integrated2Topic(2, 'IS2-CD-07', '생활 속 산화·환원', '10통과2-01-03'),
    _Integrated2Topic(3, 'IS2-CD-08', '산과 염기', '10통과2-01-04', advanced: false),
    _Integrated2Topic(3, 'IS2-CD-09', '중화 반응', '10통과2-01-04'),
    _Integrated2Topic(3, 'IS2-CD-10', '에너지의 흡수와 방출', '10통과2-01-05'),
    _Integrated2Topic(4, 'IS2-EE-01', '생태계의 구성 요소와 상호 관계', '10통과2-02-01'),
    _Integrated2Topic(4, 'IS2-EE-02', '먹이 관계와 생태 피라미드', '10통과2-02-02'),
    _Integrated2Topic(4, 'IS2-EE-03', '생태계평형과 환경 변화', '10통과2-02-02'),
    _Integrated2Topic(5, 'IS2-EE-04', '지구의 에너지 흐름과 온실효과', '10통과2-02-03'),
    _Integrated2Topic(5, 'IS2-EE-05', '지구온난화와 기후변화', '10통과2-02-03'),
    _Integrated2Topic(6, 'IS2-EE-06', '태양 에너지의 생성과 전환', '10통과2-02-04'),
    _Integrated2Topic(6, 'IS2-EE-07', '전기 에너지의 생산', '10통과2-02-05'),
    _Integrated2Topic(6, 'IS2-EE-08', '에너지 전환과 효율', '10통과2-02-06'),
    _Integrated2Topic(6, 'IS2-EE-09', '신재생에너지와 지속가능한 발전', '10통과2-02-06'),
    _Integrated2Topic(7, 'IS2-FS-01', '과학의 유용성과 감염병 대응', '10통과2-03-01'),
    _Integrated2Topic(7, 'IS2-FS-02', '빅데이터의 활용', '10통과2-03-02'),
    _Integrated2Topic(7, 'IS2-FS-03', '인공지능·로봇·사물인터넷', '10통과2-03-03'),
    _Integrated2Topic(7, 'IS2-FS-04', '과학 관련 사회적 쟁점과 과학 윤리', '10통과2-03-04'),
  ];

  static const _unitTitles = {
    1: '환경 변화와 생물다양성',
    2: '산화와 환원',
    3: '산과 염기, 에너지의 출입',
    4: '생태계와 평형',
    5: '지구 환경 변화',
    6: '에너지 전환과 활용',
    7: '과학과 미래 사회',
  };

  static List<ScienceLevel> get allLevels => [
    for (var i = 0; i < _topics.length; i++) ..._levelsFor(_topics[i], 41 + i),
  ];

  static List<ScienceMapZone> get zones => [
    for (var unit = 1; unit <= 7; unit++)
      ScienceMapZone(
        id: 'integrated-science2-u${unit.toString().padLeft(2, '0')}',
        titleKo: '통합과학2 · ${_unitTitles[unit]}',
        subtitleKo: '개념 > 연습 > 실전 > 심화',
        accentValue: _accentFor(unit),
        levels: [
          for (var i = 0; i < _topics.length; i++)
            if (_topics[i].unit == unit) ..._levelsFor(_topics[i], 41 + i),
        ],
      ),
  ];

  static ScienceLevel? byId(String id) {
    for (final level in allLevels) {
      if (level.id == id) return level;
    }
    return null;
  }

  static List<ScienceLevel> _levelsFor(_Integrated2Topic topic, int index) => [
    _level(topic, index, ScienceNodeKind.theory, 'T'),
    _level(topic, index, ScienceNodeKind.practice, 'P'),
    _level(topic, index, ScienceNodeKind.exam, 'X'),
    if (topic.advanced) _level(topic, index, ScienceNodeKind.advanced, 'A'),
  ];

  static ScienceLevel _level(
    _Integrated2Topic topic,
    int index,
    ScienceNodeKind kind,
    String suffix,
  ) => ScienceLevel(
    id: '${topic.id}-$suffix',
    unitIndex: index,
    kind: kind,
    titleKo: topic.title,
    subtitleKo: '개념 > 연습 > 실전 > 심화',
    goalKo: '${topic.title}의 핵심 내용을 학습한다.',
    playable: true,
    schoolStage: ScienceSchoolStage.high,
    course: ScienceCourse.integratedScience2,
    domainKo: topic.id.contains('-EE-')
        ? '환경과 에너지'
        : topic.id.contains('-FS-')
        ? '과학과 미래 사회'
        : '변화와 다양성',
    unitTitleKo: _unitTitles[topic.unit],
    achievementStandards: [topic.standard],
  );

  static int _accentFor(int unit) => const {
    1: 0xFF8E7CC3,
    2: 0xFFE57373,
    3: 0xFFFFB74D,
    4: 0xFF81C784,
    5: 0xFF64B5F6,
    6: 0xFFFFD54F,
    7: 0xFF4DB6AC,
  }[unit]!;
}

class _Integrated2Topic {
  const _Integrated2Topic(
    this.unit,
    this.id,
    this.title,
    this.standard, {
    this.advanced = true,
  });

  final int unit;
  final String id;
  final String title;
  final String standard;
  final bool advanced;
}
