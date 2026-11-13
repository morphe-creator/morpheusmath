import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 321 연습.
class HistoryPracticeH1321 {
  HistoryPracticeH1321._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-321-01' => t01,
        'HST1-321-02' => t02,
        'HST1-321-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-321-01-P-1',
      question: '1910년대 국내에서 의병을 이어 간 의병장은?',
      choices: [
        '이인영',
        '신돌석',
        '채응언',
        '최익현'
      ],
      correctIndex: 2,
      wrongReasons: [
        '이인영은 13도 창의군 총대장으로 정미의병과 관련됩니다.',
        '신돌석은 을사의병을 이끈 평민 출신 의병장입니다.',
        null,
        '최익현은 을사의병을 이끈 유생 의병장입니다.',
      ],
      whyPoints:
          '채응언=무단기 국내.\n'
          '신돌석=을사 평민.',
      why:
          '채응언은 1910년대까지 국내에서 활동한 의병장입니다. 신돌석의 을사 의병 활동과 구분해야 합니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-01-P-2',
      question: '고종의 밀지를 받아 유생을 모은 비밀 결사는?',
      choices: [
        '대한 광복회',
        '신간회',
        '신민회',
        '독립 의군부'
      ],
      correctIndex: 3,
      wrongReasons: [
        '대한 광복회는 1915년 공화정 수립을 목표로 조직된 비밀 결사입니다.',
        '신간회는 1927년에 결성된 좌우 합작 민족 운동 단체입니다.',
        '신민회는 1907년에 결성된 애국 계몽 비밀 결사입니다.',
        null,
      ],
      whyPoints:
          '임병찬 1912.\n'
          '복벽.',
      why:
          '임금을 다시 세우자는 유생의 단입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-01-P-3',
      question: '독립 의군부가 내건 이념은?',
      choices: [
        '복벽주의',
        '사회주의',
        '공화정',
        '자치론'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '사회주의는 대한 광복회의 핵심 이념이 아닙니다.',
        '공화정은 대한 광복회가 지향했지만 독립 의군부의 이념은 복벽주의였습니다.',
        '자치론은 독립 의군부의 복벽주의와 다릅니다.',
      ],
      whyPoints:
          '복벽=대한 제국 회복.\n'
          '공화=대한 광복회.',
      why:
          '황제 복위를 통해 국권을 회복하려 한 복벽주의 노선입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-01-P-4',
      question: '조선 총독부와 일본 정부에 국권 반환 요구서를 내려 하려 한 단체는?',
      choices: [
        '대한 광복회',
        '독립 의군부',
        '대한인 국민회',
        '권업회'
      ],
      correctIndex: 1,
      wrongReasons: [
        '국권 반환 요구서를 계획한 단체는 독립 의군부입니다.',
        null,
        '대한인 국민회는 미주 한인의 독립운동 단체입니다.',
        '권업회는 연해주 한인의 자치·계몽 단체입니다.',
      ],
      whyPoints:
          '요구서=의군부.\n'
          '광복회=친일파 처단·무관 학교.',
      why:
          '봉기의 앞자리에 둔 글입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-01-P-5',
      question: '1915년 대구에서 공화정 수립을 목표로 조직된 결사는?',
      choices: [
        '보안회',
        '독립 의군부',
        '대한 광복회',
        '자신회'
      ],
      correctIndex: 2,
      wrongReasons: [
        '보안회는 황무지 개간권 반대 운동을 전개한 단체입니다.',
        '독립 의군부는 고종 복위를 목표로 한 복벽주의 단체입니다.',
        null,
        '자신회는 을사 5적 처단을 목표로 조직된 단체입니다.',
      ],
      whyPoints:
          '박상진 총사령.\n'
          '군대식 조직.',
      why:
          '의병 계열과 계몽 운동 계열의 인사가 참여한 공화주의 비밀 결사입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-01-P-6',
      question: '대한 광복회의 활동으로 알맞은 것은?',
      choices: [
        '고종 복위를 위한 비밀 결사 활동만 전개하였다',
        '신간회를 결성한 활동이었다',
        '국권 반환 요구서를 제출한 활동이었다',
        '군자금 모금과 친일파 처단'
      ],
      correctIndex: 3,
      wrongReasons: [
        '고종 복위를 위한 활동은 독립 의군부의 성격입니다.',
        '신간회는 1927년 결성된 민족 협동 전선 단체입니다.',
        '국권 반환 요구서는 독립 의군부가 계획한 활동입니다.',
        null,
      ],
      whyPoints:
          '공화·무관 학교·친일 처단.\n'
          '요구서=의군부.',
      why:
          '부호의 의연금과 일본의 세금으로 무장을 준비하려 한 강령이 남습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-321-02-P-1',
      question: '서전서숙과 명동 학교가 선 지역은?',
      choices: [
        '북간도',
        '하와이',
        '서간도',
        '멕시코'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '하와이는 미주 지역으로 서전서숙과 명동 학교의 활동 지역이 아닙니다.',
        '서간도에는 삼원보와 신흥 강습소가 자리했습니다.',
        '멕시코는 북간도 한인촌과 관련된 지역이 아닙니다.',
      ],
      whyPoints:
          '북간도=용정·명동.\n'
          '서간도=삼원보·신흥.',
      why:
          '서전서숙은 이상설, 명동 학교는 김약연입니다. 둘 다 두만강 너머입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-02-P-2',
      question: '중광단을 조직한 종교는?',
      choices: [
        '천도교',
        '대종교',
        '개신교',
        '천주교'
      ],
      correctIndex: 1,
      wrongReasons: [
        '천도교는 3·1 운동을 지원했지만 중광단을 조직한 종교는 아닙니다.',
        null,
        '개신교는 여러 민족 학교와 독립운동을 지원했지만 중광단의 종교적 배경은 대종교입니다.',
        '천주교는 중광단을 조직한 종교가 아닙니다.',
      ],
      whyPoints:
          '대종교=단군.\n'
          '천도교=손병희.',
      why:
          '나철의 신앙이 무장의 단이 됩니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-02-P-3',
      question: '신민회가 신한민촌과 신흥 강습소를 세운 곳은?',
      choices: [
        '연해주 신한촌',
        '북간도 용정촌',
        '서간도 삼원보',
        '하와이'
      ],
      correctIndex: 2,
      wrongReasons: [
        '연해주의 신한촌은 권업회와 관련된 한인 거주지입니다.',
        '북간도 용정촌은 서전서숙과 명동 학교의 활동 지역입니다.',
        null,
        '하와이는 미주 한인 사회의 중심지입니다.',
      ],
      whyPoints:
          '삼원보=서간도.\n'
          '신흥 강습소=만주.',
      why:
          '신민회가 서간도에 독립운동 기지를 건설한 활동과 관련됩니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-02-P-4',
      question: '서간도 한인 자치·교육의 단체로 알맞은 것은?',
      choices: [
        '권업회',
        '독립 의군부',
        '대한인 국민회',
        '경학사'
      ],
      correctIndex: 3,
      wrongReasons: [
        '권업회는 연해주 한인의 자치·계몽 단체입니다.',
        '독립 의군부는 국내에서 조직된 복벽주의 비밀 결사입니다.',
        '대한인 국민회는 미주 한인 사회의 독립운동 단체입니다.',
        null,
      ],
      whyPoints:
          '경학사=서간도.\n'
          '권업회=연해주.',
      why:
          '부민단과 한족회로 이어지는 씨앗입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-02-P-5',
      question: '북간도의 한인 집단촌으로 알맞은 것은?',
      choices: [
        '용정·명동촌',
        '삼원보(서간도)',
        '신한촌(연해주)',
        '경운궁(서울)'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '삼원보는 서간도에 세워진 독립운동 기지입니다.',
        '신한촌은 연해주 블라디보스토크에 세워진 한인 집단 거주지입니다.',
        '경운궁은 서울에 있는 대한 제국의 궁궐입니다.',
      ],
      whyPoints:
          '용정·명동=북간도.\n'
          '신한촌=연해주.',
      why:
          '용정촌과 명동촌은 두만강 너머 북간도에 형성된 한인 집단촌입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-02-P-6',
      question: '신흥 강습소의 위치로 알맞은 것은?',
      choices: [
        '국내 평양 지역',
        '만주 서간도',
        '멕시코 한인 지역',
        '일본 도쿄 지역'
      ],
      correctIndex: 1,
      wrongReasons: [
        '국내 평양 지역의 민족 학교는 대성학교와 관련됩니다.',
        null,
        '멕시코 한인 지역에는 숭무 학교가 세워졌습니다.',
        '일본 도쿄는 신흥 강습소의 위치가 아닙니다.',
      ],
      whyPoints:
          '신흥=서간도.\n'
          '국내가 아님.',
      why:
          '신흥 강습소는 국내가 아니라 서간도에서 독립군을 양성한 학교입니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-321-03-P-1',
      question: '블라디보스토크에 선 한인 집단 거주지는?',
      choices: [
        '명동촌',
        '용정촌',
        '신한촌',
        '삼원보'
      ],
      correctIndex: 2,
      wrongReasons: [
        '명동촌은 북간도의 한인 집단촌입니다.',
        '용정촌은 북간도에 자리한 한인 집단촌입니다.',
        null,
        '삼원보는 서간도의 독립운동 기지입니다.',
      ],
      whyPoints:
          '신한촌=연해주 1911.\n'
          '용정·명동=북간도.',
      why:
          '권업회가 동포 사회를 이끈 촌입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-03-P-2',
      question: '이상설·이동휘를 정·부통령으로 한 정부는?',
      choices: [
        '대한인 국민회',
        '독립 의군부',
        '대한민국 임시 정부',
        '대한 광복군 정부'
      ],
      correctIndex: 3,
      wrongReasons: [
        '대한인 국민회는 미주 한인 사회를 대표한 단체입니다.',
        '독립 의군부는 국내에서 조직된 복벽주의 단체입니다.',
        '대한민국 임시 정부는 1919년에 수립된 정부로 이 문항의 1914년 정부와 다릅니다.',
        null,
      ],
      whyPoints:
          '광복군 정부=연해주 1914.\n'
          '국민회=미주.',
      why:
          '대한 국민 의회는 연해주에서 조직되었고, 상하이 임시 정부와 통합해 대한민국 임시 정부가 출범했습니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-03-P-3',
      question: '미주 한인이 자금을 모아 만주·연해주를 도운 단체는?',
      choices: [
        '대한인 국민회',
        '중광단',
        '대한 광복군 정부',
        '경학사'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '중광단은 대종교 계열의 북간도 독립운동 단체입니다.',
        '대한 광복군 정부는 연해주에서 조직된 정부입니다.',
        '경학사는 서간도 한인 자치·교육 단체입니다.',
      ],
      whyPoints:
          '국민회=미주 『신한민보』.\n'
          '광복군 정부=연해주.',
      why:
          '스티븐스 의거 이후 미주 한인이 대한인 국민회로 통합되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-03-P-4',
      question: '1919년 도쿄 유학생이 발표한 선언은?',
      choices: [
        '기미 독립 선언(1919년 국내)',
        '2·8 독립 선언',
        '기유 독립 선언(1919년 국내)',
        '대동단결 선언(국외 독립운동)'
      ],
      correctIndex: 1,
      wrongReasons: [
        '2·8 독립 선언은 도쿄 유학생들이 발표한 선언입니다.',
        null,
        '기유 독립 선언이라는 명칭과 내용은 이 문항의 도쿄 유학생 선언이 아닙니다.',
        '대동단결 선언은 국외 독립운동 세력이 발표한 선언입니다.',
      ],
      whyPoints:
          '2·8=도쿄 YMCA.\n'
          '3·1 운동의 배경.',
      why:
          '민족 자결을 한국인에게도 적용하라는 외침입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-03-P-5',
      question: '신한청년당이 파리 강화 회의에 보낸 사람은?',
      choices: [
        '박상진',
        '김구',
        '김규식',
        '임병찬'
      ],
      correctIndex: 2,
      wrongReasons: [
        '박상진은 대한 광복회의 총사령으로 활동한 인물입니다.',
        '김구는 대한민국 임시 정부와 한인애국단에서 활동한 인물입니다.',
        null,
        '임병찬은 독립 의군부를 이끈 인물입니다.',
      ],
      whyPoints:
          '김규식=파리.\n'
          '김구≠이 파견.',
      why:
          '신한청년당의 파견을 받아 파리 강화 회의에 참석한 대표입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-321-03-P-6',
      question: '하와이에서 무장 준비를 한 단체로 알맞은 것은?',
      choices: [
        '숭무 학교를 세운 단체',
        '독립 의군부가 운영한 단체',
        '권업회가 운영한 단체',
        '대조선 국민군단'
      ],
      correctIndex: 3,
      wrongReasons: [
        '숭무 학교는 멕시코 한인 사회에서 설립된 군사 교육 기관입니다.',
        '독립 의군부는 국내의 복벽주의 비밀 결사입니다.',
        '권업회는 연해주 한인의 자치·계몽 단체입니다.',
        null,
      ],
      whyPoints:
          '국민군단=하와이 박용만.\n'
          '숭무 학교=멕시코.',
      why:
          '하와이에서 박용만이 조직한 무장 독립운동 단체입니다.',
    ),
  ];
}

