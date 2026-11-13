import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 431 연습.
class HistoryPracticeH2431 {
  HistoryPracticeH2431._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-431-01' => t01,
        'HST2-431-02' => t02,
        'HST2-431-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-431-01-P-1',
      question: '세종 때 효자·충신·열녀 이야기를 글과 그림으로 담은 책은?',
      choices: [
        '국조오례의',
        '삼강행실도',
        '경국대전',
        '소학',
      ],
      correctIndex: 1,
      whyPoints:
          '삼강행실도 = 세종.\n'
          '국조오례의는 성종입니다.',
      why:
          '『삼강행실도』는 세종이 유교 윤리를 쉽게 퍼뜨리려고 그림과 함께 간행한 책입니다. 『국조오례의』는 성종이 국가 의례를 정리한 책입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-01-P-2',
      question: '성리학의 기본 윤리로 임금과 신하, 부모와 자식 등의 도리를 이르는 말은?',
      choices: [
        '삼강오륜',
        '위훈',
        '직전법',
        '사대',
      ],
      correctIndex: 0,
      whyPoints:
          '삼강오륜 = 기본 윤리.\n'
          '위훈은 공로 없는 훈작입니다.',
      why:
          '조선은 삼강오륜을 사회에 심으려 했습니다. 위훈은 조광조가 깎으려 한, 공로 없이 받은 훈작입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-01-P-3',
      question: '왕의 재위 기간에 있었던 일을 날짜별로 정리한 역사서는?',
      choices: [
        '경국대전',
        '악학궤범',
        '농사직설',
        '조선왕조실록',
      ],
      correctIndex: 3,
      whyPoints:
          '실록 = 통치 기록.\n'
          '경국대전은 법전입니다.',
      why:
          '『조선왕조실록』은 왕의 일을 연·월·일 순으로 남긴 역사서입니다. 『경국대전』은 통치의 기본 법전입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-01-P-4',
      question: '태종 때 만든 세계 지도는?',
      choices: [
        '팔도도',
        '대동여지도',
        '혼일강리역대국도지도',
        '천상열차분야지도',
      ],
      correctIndex: 2,
      whyPoints:
          '세계 지도 = 혼일강리역대국도지도.\n'
          '팔도도는 전국 지도입니다.',
      why:
          '「혼일강리역대국도지도」는 태종 때 만든 세계 지도입니다. 「팔도도」는 조선의 전국 지도이고, 「대동여지도」는 조선 후기 김정호의 지도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-01-P-5',
      question: '사림이 집안의 혼례·상례·제례를 정리하려고 보급한 책은?',
      choices: [
        '주자가례',
        '경국대전',
        '고려사',
        '악학궤범',
      ],
      correctIndex: 0,
      whyPoints:
          '주자가례 = 집안의 예절.\n'
          '경국대전은 나라의 법전입니다.',
      why:
          '『주자가례』는 가정에서 실천할 예절을 정리한 책입니다. 사림은 가묘를 두고 제사를 지내며 이 예절을 지켰습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-01-P-6',
      question: '지방의 연혁·인물·풍속을 정리한 지리서는?',
      choices: [
        '조선왕조실록',
        '삼강행실도',
        '동국여지승람',
        '용비어천가',
      ],
      correctIndex: 2,
      whyPoints:
          '동국여지승람 = 지방 지리.\n'
          '실록은 왕의 통치 기록입니다.',
      why:
          '『동국여지승람』은 각 고을의 내력과 인물, 풍속을 정리한 지리서입니다. 실록은 조정의 일을 날짜별로 남긴 책입니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-431-02-P-1',
      question: '세종이 백성이 우리말을 쉽게 적도록 반포한 글자는?',
      choices: [
        '이두',
        '훈민정음',
        '향찰',
        '구결',
      ],
      correctIndex: 1,
      whyPoints:
          '훈민정음 = 세종, 소리글자.\n'
          '이두·향찰은 한자를 빌려 쓴 표기입니다.',
      why:
          '훈민정음은 28자의 소리글자입니다. 이두와 향찰은 한자의 음을 빌려 우리말을 적던 이전의 방식입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-02-P-2',
      question: '한양을 기준으로 만든 역법서는?',
      choices: [
        '칠정산',
        '농사직설',
        '향약집성방',
        '악학궤범',
      ],
      correctIndex: 0,
      whyPoints:
          '칠정산 = 한양 기준 역법.\n'
          '농사직설은 농법입니다.',
      why:
          '『칠정산』은 중국과 아라비아의 역법을 참고해 한양을 기준으로 만든 책입니다. 『농사직설』은 우리 땅에 맞는 농사법을 정리한 책입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-02-P-3',
      question: '의학 지식을 모아 백과사전처럼 정리한 책은?',
      choices: [
        '향약집성방',
        '동의보감',
        '농사직설',
        '의방유취',
      ],
      correctIndex: 3,
      whyPoints:
          '의방유취 = 의학 백과.\n'
          '향약집성방은 국산 약재입니다.',
      why:
          '『의방유취』가 의학을 집대성한 책입니다. 『향약집성방』은 국내 약재와 치료법을 소개하고, 『동의보감』은 광해군 때 허준이 편찬합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-02-P-4',
      question: '세종이 훈민정음으로 왕실의 권위를 높인 서사시는?',
      choices: [
        '동문선',
        '금오신화',
        '관동별곡',
        '용비어천가',
      ],
      correctIndex: 3,
      whyPoints:
          '용비어천가 = 세종, 왕실.\n'
          '관동별곡은 정철의 가사입니다.',
      why:
          '『용비어천가』는 조선을 연 선조들을 기린 노래입니다. 『관동별곡』은 정철이 한글로 지은 가사 문학입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-02-P-5',
      question: '강우량을 재어 농사에 도움을 준 기구는?',
      choices: [
        '측우기',
        '자격루',
        '앙부일구',
        '혼천의',
      ],
      correctIndex: 0,
      whyPoints:
          '측우기 = 비의 양.\n'
          '자격루는 물시계입니다.',
      why:
          '측우기는 비의 양을 재는 기구입니다. 자격루는 물시계, 앙부일구는 해시계, 혼천의는 천체 관측 기구입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-02-P-6',
      question: '태종과 세종의 금속 활자 짝으로 알맞은 것은?',
      choices: [
        '갑인자 — 태종, 계미자 — 세종',
        '직지 — 세종, 팔만대장경 — 태종',
        '계미자 — 태종, 갑인자 — 세종',
        '갑인자 — 성종, 계미자 — 세조',
      ],
      correctIndex: 2,
      whyPoints:
          '계미자 = 태종, 갑인자 = 세종.',
      why:
          '태종이 계미자, 세종이 갑인자를 만들었습니다. 자리가 바뀌면 왕이 바뀝니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-431-03-P-1',
      question: '서거정이 삼국부터 조선 초까지의 시와 글을 모은 책은?',
      choices: [
        '금오신화',
        '동문선',
        '용비어천가',
        '관동별곡',
      ],
      correctIndex: 1,
      whyPoints:
          '동문선 = 서거정.\n'
          '금오신화는 김시습입니다.',
      why:
          '『동문선』은 서거정이 우리 시와 산문을 모아 편찬한 책입니다. 『금오신화』는 김시습의 한문 소설집입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-03-P-2',
      question: '안견이 현실과 이상 세계를 그린 그림은?',
      choices: [
        '고사관수도',
        '몽유도원도',
        '천상열차분야지도',
        '팔도도',
      ],
      correctIndex: 1,
      whyPoints:
          '몽유도원도 = 안견.\n'
          '고사관수도는 강희안입니다.',
      why:
          '「몽유도원도」는 안견의 그림입니다. 「고사관수도」는 강희안이 선비의 정취를 담은 그림입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-03-P-3',
      question: '16세기 이후 깨끗하고 담백한 느낌으로 선비가 즐긴 자기는?',
      choices: [
        '분청사기',
        '청자',
        '백자',
        '옹기',
      ],
      correctIndex: 2,
      whyPoints:
          '16세기 이후 = 백자.\n'
          '분청사기는 조선 초입니다.',
      why:
          '백자는 16세기부터 본격적으로 만들어져 선비의 취향과 맞았습니다. 분청사기는 조선 초에 궁중과 관청에서 쓰인 자기입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-03-P-4',
      question: '최초의 한문 소설집으로 김시습이 지은 작품은?',
      choices: [
        '금오신화',
        '홍길동전',
        '춘향전',
        '동문선',
      ],
      correctIndex: 0,
      whyPoints:
          '금오신화 = 김시습, 한문 소설.\n'
          '홍길동전은 허균, 후기입니다.',
      why:
          '『금오신화』는 김시습의 한문 소설집입니다. 『홍길동전』은 조선 후기 허균의 한글 소설입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-03-P-5',
      question: '매화·난초·국화·대나무를 그려 선비의 지조를 나타낸 그림은?',
      choices: [
        '산수화',
        '풍속화',
        '사군자화',
        '민화',
      ],
      correctIndex: 2,
      whyPoints:
          '사군자 = 매난국죽.\n'
          '풍속화·민화는 후기의 이야기입니다.',
      why:
          '사군자화는 매화·난초·국화·대나무를 소재로 선비의 지조를 그렸습니다. 풍속화와 민화가 활발해지는 것은 조선 후기입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-431-03-P-6',
      question: '사림이 정계에 진출한 뒤 향촌에서 활발해진 건축은?',
      choices: [
        '불국사',
        '황룡사',
        '미륵사',
        '서원',
      ],
      correctIndex: 3,
      whyPoints:
          '서원 = 사림 이후.\n'
          '불국사·황룡사는 신라입니다.',
      why:
          '사림이 조정에 나가면서 서원 건축이 향촌에서 활발해집니다. 불국사와 황룡사는 신라의 사찰입니다.',
    ),
  ];
}
