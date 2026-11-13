import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 633 연습.
class HistoryPracticeH2633 {
  HistoryPracticeH2633._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-633-01' => t01,
        'HST2-633-02' => t02,
        'HST2-633-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-633-01-P-1',
      question: '1980년 광주에서 신군부 퇴진과 계엄 철폐를 요구한 운동은?',
      choices: [
        '5·18 민주화 운동',
        '4·19 혁명',
        '임술 농민 봉기',
        '3·1 운동',
      ],
      correctIndex: 0,
      whyPoints:
          '5·18 = 광주.',
      why:
          '계엄군의 진압에 시민군이 맞섰고 많은 희생이 따랐습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-01-P-2',
      question: '광주 시민이 계엄군에 맞서 조직한 것은?',
      choices: [
        '시민군',
        '훈련도감',
        '별기군',
        '속오군',
      ],
      correctIndex: 0,
      whyPoints:
          '시민군.',
      why:
          '총격 이후 학생과 시민이 도시를 지키려 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-01-P-3',
      question: '5·18 기록물의 가치로 알맞은 것은?',
      choices: [
        '유신 헌법의 부록으로 국회 도서관에만 남았다',
        '5·16 군사 정변의 공식 기록으로만 채택되었다',
        '4·19 혁명의 부록으로만 보관되어 공개되지 않았다',
        '유네스코 세계 기록 유산이 되어 인류가 함께 지킨다',
      ],
      correctIndex: 3,
      whyPoints:
          '사진·문서·영상.',
      why:
          '5·18 관련 기록물은 2011년 유네스코 세계 기록 유산이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-01-P-4',
      question: '5·18의 구호로 알맞은 것은?',
      choices: [
        '유신 헌법 수호와 긴급 조치 유지',
        '군정 연장과 계엄령 확대',
        '신군부 퇴진과 계엄령 철폐',
        '언론 통폐합과 삼청 교육대 실시',
      ],
      correctIndex: 2,
      whyPoints:
          '민주화 요구.',
      why:
          '광주만의 일이 아니라 나라 전체의 민주화를 요구한 운동이었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-01-P-5',
      question: '5·18이 남긴 의미로 알맞은 것은?',
      choices: [
        '유신 헌법이 강화되고 긴급 조치가 되살아났다',
        '신군부 통치가 정당화되어 민주화 요구가 끊겼다',
        '1980년대 민주화 운동의 밑거름이 되었다',
        '4·19처럼 정권이 바로 바뀌고 장면 정부가 들어섰다',
      ],
      correctIndex: 2,
      whyPoints:
          '5·18 → 1980년대 민주화 운동의 밑바탕.',
      why:
          '5·18 민주화 운동의 정신은 1980년대 민주화 운동으로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-01-P-6',
      question: '비상계엄을 확대한 세력은?',
      choices: [
        '독립 협회',
        '신군부',
        '신간회',
        '실학파',
      ],
      correctIndex: 1,
      whyPoints:
          '신군부의 계엄 확대.',
      why:
          '신군부는 민주화 요구를 군대의 힘으로 막으려 했습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-633-02-P-1',
      question: '전두환이 11대 대통령으로 선출된 기구는?',
      choices: [
        '통일 주체 국민회의',
        '제헌 국회',
        '집강소',
        '만민 공동회',
      ],
      correctIndex: 0,
      whyPoints:
          '유신 헌법의 회의.',
      why:
          '통일 주체 국민회의가 간접 선거로 전두환을 대통령으로 뽑았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-02-P-2',
      question: '전두환 정부의 유화 정책으로 알맞은 것은?',
      choices: [
        '야간 통행금지를 실시하고 교복을 강제했다',
        '야간 통행금지 해제와 교복 자율화',
        '삼청 교육대를 확대하고 계엄을 더 늘렸다',
        '5·18을 진압하고 신군부 퇴진을 요구했다',
      ],
      correctIndex: 1,
      whyPoints:
          '통행금지 해제 = 유화.\n'
          '실시로 읽으면 방향이 반대입니다.',
      why:
          '전두환 정부는 강압 정치와 함께 유화 정책도 폈다는 점을 함께 보아야 합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-02-P-3',
      question: '사회 정화를 명분으로 무고한 사람까지 가혹하게 다루던 시설은?',
      choices: [
        '집현전',
        '규장각',
        '성균관',
        '삼청 교육대',
      ],
      correctIndex: 3,
      whyPoints:
          '삼청 교육대 = 강압.',
      why:
          '신군부는 사회 정화를 내세워 많은 사람을 삼청 교육대에 강제로 보내 가혹하게 훈련시켰고, 이 과정에서 죄 없는 사람도 많이 희생되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-02-P-4',
      question: '전두환 정부의 강압 정책으로 알맞은 것은?',
      choices: [
        '야간 통행금지 해제와 교복 자율화',
        '직선제 개헌 수용과 6월 항쟁 합의',
        '민주화 운동 탄압과 언론 통폐합',
        '5·18 진상 규명과 책임자 처벌',
      ],
      correctIndex: 2,
      whyPoints:
          '강압 정치.',
      why:
          '유화 정책과 함께 삼청 교육대 같은 강압 정치도 기억해야 합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-02-P-5',
      question: '전두환 시기 개헌의 대통령 선출 방식으로 알맞은 것은?',
      choices: [
        '국민 직접 선거(직선제)',
        '선거인단 간선(7년 단임)',
        '국회의원 제비뽑기',
        '대통령이 직접 후계자를 임명',
      ],
      correctIndex: 1,
      whyPoints:
          '간선 유지.',
      why:
          '대통령 직선제를 요구하는 목소리가 6월 민주 항쟁으로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-02-P-6',
      question: '대중의 시선을 돌리려 창단한 스포츠로 알맞은 것은?',
      choices: [
        '격구',
        '격쟁',
        '프로 야구',
        '활쏘기',
      ],
      correctIndex: 2,
      whyPoints:
          '프로 야구단 창단 = 유화의 한 장면.',
      why:
          '1980년대 프로 스포츠의 출발이기도 합니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-633-03-P-1',
      question: '1987년 고문으로 목숨을 잃은 서울대생은?',
      choices: [
        '김주열',
        '전태일',
        '유관순',
        '박종철',
      ],
      correctIndex: 3,
      whyPoints:
          '박종철 고문치사.',
      why:
          '정부가 사건을 숨기려 한 사실이 알려지면서 6월 민주 항쟁으로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-03-P-2',
      question: '전두환 정부가 간선 헌법을 유지하겠다고 한 조치는?',
      choices: [
        '6·29 민주화 선언',
        '4·13 호헌 조치',
        '홍범 14조',
        '정읍 발언',
      ],
      correctIndex: 1,
      whyPoints:
          '호헌 = 헌법을 지키겠다는 거부.',
      why:
          '1987년 전두환 정부는 대통령 간선제 헌법을 그대로 지키겠다는 4·13 호헌 조치를 발표했습니다. 이에 반발해 6월 민주 항쟁이 일어났습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-03-P-3',
      question: '대통령 직선제 수용을 밝힌 선언은?',
      choices: [
        '4·13 호헌 조치',
        '대동단결 선언',
        '6·29 민주화 선언',
        '7·4 남북 공동 성명',
      ],
      correctIndex: 2,
      whyPoints:
          '6·29, 노태우 발표.',
      why:
          '시민들의 항쟁으로 정부가 대통령 직선제 개헌을 받아들였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-03-P-4',
      question: '지방 자치 전면 실시와 금융 실명제를 추진한 정부는?',
      choices: [
        '김영삼 정부',
        '노태우 정부',
        '이승만 정부',
        '대한 제국',
      ],
      correctIndex: 0,
      whyPoints:
          '김영삼 = 문민 정부.',
      why:
          '김영삼 정부는 지방 자치제를 전면 실시하고, 금융 거래를 실제 이름으로 하게 하는 금융 실명제를 실시했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-03-P-5',
      question: '1997년 대선의 의미로 알맞은 것은?',
      choices: [
        '유신 체제가 다시 시작되어 긴급 조치가 부활하였다',
        '군부가 다시 쿠데타로 정권을 빼앗아 5·16이 재연되었다',
        '여당이 그대로 집권하여 정권 교체는 일어나지 않았다',
        '처음으로 여야 간 평화적 정권 교체가 이루어졌다',
      ],
      correctIndex: 3,
      whyPoints:
          '김대중 당선.',
      why:
          '1997년 대통령 선거에서 야당 후보 김대중이 당선되어, 선거로 여당에서 야당으로 처음 평화롭게 정권이 바뀌었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-633-03-P-6',
      question: '6월 민주 항쟁의 핵심 요구는?',
      choices: [
        '대통령 직선제 개헌',
        '척화비 건립',
        '통신사 파견',
        '대동법 부활',
      ],
      correctIndex: 0,
      whyPoints:
          '직선제.',
      why:
          '박종철·이한열의 죽음을 계기로 시위가 범국민 운동으로 번졌습니다.',
    ),
  ];
}
