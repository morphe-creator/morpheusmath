import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 632 연습.
class HistoryPracticeH2632 {
  HistoryPracticeH2632._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-632-01' => t01,
        'HST2-632-02' => t02,
        'HST2-632-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-632-01-P-1',
      question: '1961년 장면 정부를 무너뜨린 일은?',
      choices: [
        '4·19 혁명',
        '6월 민주 항쟁',
        '5·16 군사 정변',
        '갑신정변',
      ],
      correctIndex: 2,
      whyPoints:
          '5·16 = 군부 쿠데타.',
      why:
          '국가 재건 최고 회의가 입법·사법·행정권을 모두 쥐었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-01-P-2',
      question: '박정희 정부가 일본과 국교를 정상화한 협정은?',
      choices: [
        '한일 협정',
        '강화도 조약',
        '을사늑약',
        '제물포 조약',
      ],
      correctIndex: 0,
      whyPoints:
          '한일 협정 1965.',
      why:
          '자금은 들어왔으나 사죄와 배상이 미흡하다는 반대 시위가 일었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-01-P-3',
      question: '5·16 이후 헌법 개정 방향으로 알맞은 것은?',
      choices: [
        '내각 중심제',
        '막부',
        '신탁 통치',
        '대통령 중심제',
      ],
      correctIndex: 3,
      whyPoints:
          '대통령제 개헌 후 1963 당선.',
      why:
          '5·16 군사 정변 뒤 헌법을 고쳐 4·19 혁명 뒤 택한 의원 내각제를 대통령 중심제로 되돌렸습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-01-P-4',
      question: '베트남 파병의 대가로 미국이 제시한 지원을 담은 문서는?',
      choices: [
        '홍범 14조',
        '헌의 6조',
        '브라운 각서',
        '척화비',
      ],
      correctIndex: 2,
      whyPoints:
          '브라운 각서 1966.',
      why:
          '국군 현대화와 경제 원조를 미국에서 약속받았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-01-P-5',
      question: '박정희의 장기 집권 토대가 된 개헌은?',
      choices: [
        '발췌 개헌',
        '3선 개헌',
        '사사오입 개헌',
        '제헌 헌법',
      ],
      correctIndex: 1,
      whyPoints:
          '3선 허용.',
      why:
          '안보와 경제 성장을 구실로 대통령을 세 번까지 할 수 있게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-01-P-6',
      question: '한일 협정에 대한 당시 비판으로 알맞은 것은?',
      choices: [
        '한글을 창제했다는 내용이다',
        '대동법을 폐지했다는 내용이다',
        '통신사를 부활시켰다는 내용이다',
        '식민 지배에 대한 사죄와 배상이 미흡하다',
      ],
      correctIndex: 3,
      whyPoints:
          '굴욕 외교 비판.',
      why:
          '한일 협정이 굴욕적이라고 본 학생과 시민이 6·3 시위를 벌였습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-632-02-P-1',
      question: '1972년 박정희의 장기 독재를 가능하게 한 헌법은?',
      choices: [
        '제헌 헌법',
        '발췌 개헌',
        '유신 헌법',
        '홍범 14조',
      ],
      correctIndex: 2,
      whyPoints:
          '유신 헌법 1972.',
      why:
          '대통령 중임 제한을 없애고 대통령에게 긴급 조치권을 주었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-02-P-2',
      question: '유신 아래 대통령을 간선으로 뽑던 기구는?',
      choices: [
        '1948년의 제헌 국회',
        '통일 주체 국민회의',
        '동학 농민군의 집강소',
        '일제 강점기의 신간회',
      ],
      correctIndex: 1,
      whyPoints:
          '통일 주체 국민회의, 대통령이 의장.',
      why:
          '유신 헌법에서는 국민이 대통령을 직접 뽑지 않고, 통일 주체 국민회의가 대통령을 뽑았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-02-P-3',
      question: '유신 헌법이 대통령에게 준 권한으로 알맞은 것은?',
      choices: [
        '긴급 조치권과 국회 해산권',
        '국회 의결 없이 헌법을 고치는 권한만',
        '법관을 선거로 뽑을 수 있는 권한',
        '국회가 정한 예산을 거부할 수 없는 권한',
      ],
      correctIndex: 0,
      whyPoints:
          '대통령에게 권력 집중.',
      why:
          '국회의원 1/3 추천권도 여기에 들어 있습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-02-P-4',
      question: '유신 체제를 무너뜨리는 계기가 된 부산·마산의 운동은?',
      choices: [
        '3·1 운동',
        '임오군란',
        '갑신정변',
        '부마 민주 항쟁',
      ],
      correctIndex: 3,
      whyPoints:
          '부마 항쟁 1979. 10.',
      why:
          '시위 진압을 둘러싼 정권 내부의 갈등이 10·26 사태로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-02-P-5',
      question: '박정희가 피살된 사건은?',
      choices: [
        '5·16',
        '10·26 사태',
        '12·12 사태',
        '4·19',
      ],
      correctIndex: 1,
      whyPoints:
          '10·26 = 박정희 피살.\n'
          '12·12 = 신군부 쿠데타.',
      why:
          '10·26은 박정희 피살, 12·12는 신군부의 군사 반란입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-02-P-6',
      question: '긴급 조치권의 실제 쓰임으로 알맞은 것은?',
      choices: [
        '민주화 운동을 탄압하는 도구가 되었다',
        '한글을 보급한 도구가 되었다',
        '대동법을 실시한 도구가 되었다',
        '통신사를 보낸 도구가 되었다',
      ],
      correctIndex: 0,
      whyPoints:
          '기본권 정지 가능.',
      why:
          '유신 체제에 반대하는 목소리를 억누르려고 내린 조치였습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-632-03-P-1',
      question: '전두환 등 신군부가 군사 실권을 장악한 사건은?',
      choices: [
        '10·26 사태',
        '4·19 혁명',
        '12·12 사태',
        '5·16 군사 정변',
      ],
      correctIndex: 2,
      whyPoints:
          '12·12 = 신군부.\n'
          '10·26 = 박정희 피살.',
      why:
          '10·26은 박정희 피살, 12·12는 신군부 쿠데타입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-03-P-2',
      question: '1979년 10월 26일의 일로 알맞은 것은?',
      choices: [
        '전두환이 올림픽을 개최했다',
        '을사늑약이 체결되었다',
        '훈민정음이 반포되었다',
        '박정희가 피살되었다',
      ],
      correctIndex: 3,
      whyPoints:
          '10·26.',
      why:
          '박정희 대통령이 피살되면서 유신 체제가 무너졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-03-P-3',
      question: '유신 붕괴 직후 높아진 민주화 기대를 가리키는 말은?',
      choices: [
        '한강의 기적',
        '남면북양',
        '위정척사',
        '서울의 봄',
      ],
      correctIndex: 3,
      whyPoints:
          '서울의 봄 1980 초.',
      why:
          '신군부가 비상계엄을 전국으로 확대하면서 민주화의 기대가 꺾였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-03-P-4',
      question: '신군부의 중심 인물로 알맞은 것은?',
      choices: [
        '전두환과 노태우',
        '김옥균과 박영효',
        '홍경래와 전봉준',
        '세종과 정조',
      ],
      correctIndex: 0,
      whyPoints:
          '신군부 = 전두환 중심.',
      why:
          '전두환과 노태우 등 신군부는 1979년 12·12 사태로 군의 실권을 잡았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-03-P-5',
      question: '10·26과 12·12를 비교한 것으로 알맞은 것은?',
      choices: [
        '둘 다 4·19처럼 시민이 독재를 무너뜨린 혁명이다',
        '10·26은 박정희 피살, 12·12는 신군부 쿠데타이다',
        '12·12가 먼저이고 10·26은 그 뒤에 일어난 일이다',
        '둘 다 농민 봉기이며 신군부와는 관계가 없다',
      ],
      correctIndex: 1,
      whyPoints:
          '1979년 10·26 사태와 12·12 사태.',
      why:
          '10·26 사태는 박정희 대통령이 피살된 사건이고, 12·12 사태는 그 뒤 전두환 등 신군부가 군사 반란을 일으켜 군을 장악한 사건입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-632-03-P-6',
      question: '12·12 이후 전두환이 장악한 것으로 알맞은 것은?',
      choices: [
        '통신사 파견권만',
        '군사 실권과 정치적 실권',
        '대동법',
        '집현전',
      ],
      correctIndex: 1,
      whyPoints:
          '군과 정치의 실세.',
      why:
          '12·12 사태로 군을 장악한 전두환은 이후 정치의 실권까지 쥐었습니다. 이것이 5·18 민주화 운동의 배경이 되었습니다.',
    ),
  ];
}
