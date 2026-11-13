import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 화학·생명·지구과학·기타. 중1부터 같은 갈래에 겹쳐 쌓는다.
class ScienceSubjectForest {
  ScienceSubjectForest._();

  static List<ScienceLevel> _pair({
    required String id,
    required int unit,
    required String title,
    required String theorySub,
    required String theoryGoal,
    required String practiceSub,
    required String practiceGoal,
  }) {
    return [
      ScienceLevel(
        id: '$id-T',
        unitIndex: unit,
        kind: ScienceNodeKind.theory,
        titleKo: title,
        subtitleKo: theorySub,
        goalKo: theoryGoal,
        playable: true,
      ),
      ScienceLevel(
        id: '$id-P',
        unitIndex: unit,
        kind: ScienceNodeKind.practice,
        titleKo: title,
        subtitleKo: practiceSub,
        goalKo: practiceGoal,
        playable: true,
      ),
    ];
  }

  static final List<ScienceLevel> matter = [
    ..._pair(
      id: 'C-MOT-01',
      unit: 11,
      title: '입자의 운동',
      theorySub: '스스로 움직인다는 증거, 확산과 증발',
      theoryGoal: '입자가 멈추지 않는다는 이유를 확산·증발 장면으로 읽고, 온도가 빠르기를 가름함을 남긴다.',
      practiceSub: '확산, 증발, 온도',
      practiceGoal: '퍼짐과 날아감의 증거를 고른다.',
    ),
    ..._pair(
      id: 'C-ST-01',
      unit: 11,
      title: '세 상태와 이름',
      theorySub: '배열이 모습을 정하고, 이름이 바뀌는 순간',
      theoryGoal: '고체·액체·기체의 배열과 융해·응고·기화·액화·승화를 입자 거리로 읽는다.',
      practiceSub: '세 상태, 이름, 질량',
      practiceGoal: '모습과 상태 변화의 이름을 고른다.',
    ),
    ..._pair(
      id: 'C-ST-02',
      unit: 11,
      title: '상태 변화와 열',
      theorySub: '녹는 동안 온도가 멈추는 이유',
      theoryGoal: '열이 배열을 바꾸는 데 쓰여 온도가 일정한 까닭과, 흡수·방출이 주변을 바꾸는 장면을 남긴다.',
      practiceSub: '가열 곡선, 출입, 주변',
      practiceGoal: '온도가 일정한 구간과 열의 출입을 고른다.',
    ),
    ..._pair(
      id: 'C-PROP-01',
      unit: 12,
      title: '물질의 특성',
      theorySub: '양과 무관하게 일정한 값',
      theoryGoal: '밀도·용해도·녹는점·끓는점으로 순물질과 혼합물을 가르고, 그 차이로 분리한다.',
      practiceSub: '특성 vs 양, 순수/혼합, 증류·밀도·재결정',
      practiceGoal: '끓는점·밀도·용해도와 분리 방법을 고른다.',
    ),
    ..._pair(
      id: 'C-ATOM-01',
      unit: 13,
      title: '물질의 구성',
      theorySub: '양성자가 원소를 정한다',
      theoryGoal: '원자·분자·이온과 주기율의 같은 족을 입자로 본다. 불꽃·앙금은 확인하는 추가 손.',
      practiceSub: '양성자, 족, 이온, 추가 확인',
      practiceGoal: '원소·이온을 고르고, 불꽃·앙금으로 확인한다.',
    ),
    ..._pair(
      id: 'C-RXN-01',
      unit: 14,
      title: '화학 반응',
      theorySub: '배열이 바뀌면 새 물질',
      theoryGoal: '질량 보존·일정 성분비·기체 반응과 열의 출입을 계수 비로 읽는다.',
      practiceSub: '물리/화학, 계수, 보존',
      practiceGoal: '변화의 종류와 법칙을 고른다.',
    ),
    ...matterLabs,
  ];

  static const neutralizationLabId = 'C-ACID-01-L';
  static const redoxLabId = 'C-REDOX-01-L';
  static const flameLabId = 'C-FLAME-01-L';

  static const List<ScienceLevel> matterLabs = [
    ScienceLevel(
      id: neutralizationLabId,
      unitIndex: 14,
      kind: ScienceNodeKind.lab,
      titleKo: '중화 적정',
      subtitleKo: '다양한 산·염기, 반대 방향, 중화점',
      goalKo: '염산·아세트산과 수산화 나트륨·암모니아를 비커 또는 뷰렛에 넣고, 반대 방향으로도 중화점을 본다.',
      playable: true,
    ),
    ScienceLevel(
      id: redoxLabId,
      unitIndex: 14,
      kind: ScienceNodeKind.lab,
      titleKo: '금속 산화환원',
      subtitleKo: '마그네슘에서 금까지, 자리바꿈',
      goalKo: '금속 조각에 다른 금속 이온을 넣어, 반응하는 자리와 가만히 있는 자리를 가른다.',
      playable: true,
    ),
    ScienceLevel(
      id: flameLabId,
      unitIndex: 13,
      kind: ScienceNodeKind.lab,
      titleKo: '불꽃 반응',
      subtitleKo: '겉불꽃 색으로 금속을 가른다',
      goalKo: '금속 시약을 겉불꽃에 넣어, 나트륨은 노랑·칼륨은 보라처럼 고유한 색을 본다.',
      playable: true,
    ),
  ];

  static final List<ScienceLevel> life = [
    ..._pair(
      id: 'B-CELL-01',
      unit: 21,
      title: '세포와 몸의 쌓임',
      theorySub: '방이 하는 일, 비슷한 방이 모이는 이유',
      theoryGoal: '소기관과 생김·기능을 읽고, 동물은 기관계·식물은 조직계인 까닭을 남긴다. 큰 액포는 식물에서 두드러지나 액포 자체는 식물만이 아니다.',
      practiceSub: '식물 표지, 모양, 단계',
      practiceGoal: '소기관의 일과 동물·식물 구성 단계를 고른다.',
    ),
    ..._pair(
      id: 'B-DIV-01',
      unit: 21,
      title: '다양성과 분류',
      theorySub: '변이가 다양을 만들고, 종으로 가른다',
      theoryGoal: '생태계·종·변이를 읽고, 종·5계로 나누는 이유를 남긴다. 원생생물은 핵이 있고 대부분 한 세포이며, 유글레나는 식물이 아니다.',
      practiceSub: '세 겹, 변이, 종, 5계',
      practiceGoal: '다양성의 층과 5계의 기준을 고른다.',
    ),
    ..._pair(
      id: 'B-CONS-01',
      unit: 21,
      title: '다양성을 지키다',
      theorySub: '먹이그물이 단순한 이유, 원인에 맞는 방법',
      theoryGoal: '다양성이 평형을 받치는 까닭과 감소 원인·보전 방법을 남긴다.',
      practiceSub: '평형, 원인, 실천',
      practiceGoal: '보전이 필요한 이유와 방법을 고른다.',
    ),
    ..._pair(
      id: 'B-PLANT-01',
      unit: 22,
      title: '식물과 에너지',
      theorySub: '빛으로 양분을 만든다',
      theoryGoal: '광합성과 호흡의 물질·에너지를 한 줄로 봐. 낮에 녹말, 밤에 체관. 증산은 땅의 물을 끌어올리는 더 알아보기야.',
      practiceSub: '식, BTB·아이오딘, 낮밤 기체, 저장',
      practiceGoal: '광합성·호흡·산물의 길을 고른다.',
    ),
    ..._pair(
      id: 'B-ANIMAL-01',
      unit: 23,
      title: '동물과 에너지',
      theorySub: '소화·순환·호흡·배설이 한 강',
      theoryGoal: '네 계가 세포호흡으로 모인다. 효소는 대표만. 구성 단계는 중1.',
      practiceSub: '효소, 두 바퀴, 들숨, 통합',
      practiceGoal: '부수고 나르고 숨 쉬고 버리는 길을 고른다.',
    ),
    ..._pair(
      id: 'B-NERVE-01',
      unit: 24,
      title: '자극과 반응',
      theorySub: '감각에서 호르몬까지',
      theoryGoal: '경로와 반사, 인슐린·글루카곤. 항상성이 목적지.',
      practiceSub: '반사, 인슐린, 경로',
      practiceGoal: '자극의 길을 고른다.',
    ),
    ..._pair(
      id: 'B-GENE-01',
      unit: 25,
      title: '생식과 유전',
      theorySub: '염색체가 나뉘고 이어진다',
      theoryGoal: '체세포·생식세포, 멘델, 가계도. 단계 암기보다 의미.',
      practiceSub: '분열, 반수, 가계도',
      practiceGoal: '분열과 유전의 뜻을 고른다.',
    ),
  ];

  static final List<ScienceLevel> earth = [
    ..._pair(
      id: 'E-SUN-01',
      unit: 31,
      title: '태양계의 구성',
      theorySub: '왜 가르고, 태양이 지구에 하는 일',
      theoryGoal: '천체를 가르는 이유와 지구형·목성형의 재료, 흑점이 지구에 미치는 손을 남긴다.',
      practiceSub: '천체 가름, 행성 얼굴, 흑점',
      practiceGoal: '구성 천체와 행성 갈래를 장면으로 고른다.',
    ),
    ..._pair(
      id: 'E-SUN-02',
      unit: 31,
      title: '지구의 운동',
      theorySub: '자전은 하루, 공전은 철의 하늘',
      theoryGoal: '자전이 낮밤·일주를, 공전이 별자리의 철을 만드는 까닭을 남긴다.',
      practiceSub: '일주, 북극성, 계절 별자리',
      practiceGoal: '자전 장면과 공전 장면을 가른다.',
    ),
    ..._pair(
      id: 'E-SUN-03',
      unit: 31,
      title: '달의 운동',
      theorySub: '위상이 바뀌는 까닭, 식의 일직선',
      theoryGoal: '달이 빛을 반사하며 위치가 바뀌고, 삭에 일식·망에 월식이 가능한 이유를 남긴다.',
      practiceSub: '위상, 삭·망, 일식·월식',
      practiceGoal: '달의 모양과 식의 배치를 고른다.',
    ),
    ..._pair(
      id: 'E-GEO-01',
      unit: 32,
      title: '지권의 변화',
      theorySub: '암석이 돌고 판이 가른다',
      theoryGoal: '층상 구조, 암석 순환, 풍화, 지진대는 판의 경계야. 지진의 세기를 숫자로 재는 칸은 아니야.',
      practiceSub: '화성암, 판, 토양',
      practiceGoal: '암석과 판을 고른다.',
    ),
    ..._pair(
      id: 'E-STAR-01',
      unit: 33,
      title: '별과 우주',
      theorySub: '연주시차에서 팽창까지',
      theoryGoal: '거리·색·우리은하·풍선 모형. 허블 수식은 아직.',
      practiceSub: '시차, 색, 팽창',
      practiceGoal: '별의 성질을 고른다.',
    ),
    ..._pair(
      id: 'E-WEATHER-01',
      unit: 34,
      title: '날씨와 기후',
      theorySub: '습도, 전선, 복사 평형',
      theoryGoal: '대기권 4층이랑 일기도를 읽어. 등압선은 이미 그려진 걸 읽는 칸이야.',
      practiceSub: '습도, 온실, 고기압',
      practiceGoal: '날씨 장면을 고른다.',
    ),
    ..._pair(
      id: 'E-OCEAN-01',
      unit: 35,
      title: '수권과 해수',
      theorySub: '물 자원과 해류',
      theoryGoal: '수온·염분, 대기 대순환이랑 표층 순환을 봐. 밀물 썰물은 이 칸에서 안 열어.',
      practiceSub: '해류, 수온, 자원',
      practiceGoal: '해수의 일을 고른다.',
    ),
  ];

  static final List<ScienceLevel> society = [
    ..._pair(
      id: 'S-INQ-01',
      unit: 1,
      title: '과학적 탐구',
      theorySub: '왜 한 가지만 바꾸고 나머지를 붙드나',
      theoryGoal: '변인을 나누는 이유를 읽고, 에이크만 설계가 그 이유에서 나온 것임을 남긴다.',
      practiceSub: '변인 이유, 에이크만 설계',
      practiceGoal: '실험 표에서 독립·종속·통제를 고르고, 여러 가지를 바꾸면 왜 안 되는지 말한다.',
    ),
    ..._pair(
      id: 'S-LIFE-01',
      unit: 1,
      title: '과학과 문명',
      theorySub: '발견이 삶을 바꾸고, 지속가능하게',
      theoryGoal: '태양 중심설·비료·기관차·통신의 영향을 남기고, 에너지·환경을 실천으로 잇는다.',
      practiceSub: '문명 사례, 지속가능',
      practiceGoal: '과학이 바꾼 사례와 에너지를 줄이는 실천을 고른다.',
    ),
  ];
}
