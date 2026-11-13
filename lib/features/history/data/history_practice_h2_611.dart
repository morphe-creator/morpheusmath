import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 611 연습.
class HistoryPracticeH2611 {
  HistoryPracticeH2611._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-611-01' => t01,
        'HST2-611-02' => t02,
        'HST2-611-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-611-01-P-1',
      question: '1863년 고종이 즉위한 뒤 실권을 잡고 왕권 강화에 나선 인물은?',
      choices: [
        '흥선 대원군',
        '김옥균',
        '최익현',
        '명성 황후',
      ],
      correctIndex: 0,
      whyPoints:
          '1863~1873 흥선 대원군 집권.',
      why:
          '고종이 열두 살에 즉위해 아버지인 흥선 대원군이 나라 일을 맡았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-01-P-2',
      question: '흥선 대원군이 양반에게도 군포를 내게 한 제도는?',
      choices: [
        '대동법',
        '영정법',
        '균역법',
        '호포제',
      ],
      correctIndex: 3,
      whyPoints:
          '호포제 = 집마다 군포.',
      why:
          '그동안 상민만 내던 군포를 양반도 내게 해 백성의 부담을 줄이려 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-01-P-3',
      question: '흥선 대원군의 서원 정리에 대한 설명으로 알맞은 것은?',
      choices: [
        '향교를 모두 없앴다',
        '대부분 정리해 특권을 줄였다',
        '서원에 세금 면제를 늘렸다',
        '모든 서원을 새로 지었다',
      ],
      correctIndex: 1,
      whyPoints:
          '서원 대부분 정리(1871).',
      why:
          '세금을 내지 않으면서 붕당의 근거지가 된 서원을 정리해 양반의 특권을 줄였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-01-P-4',
      question: '경복궁 중건 비용을 마련하려고 발행해 물가를 크게 올린 화폐는?',
      choices: [
        '상평통보',
        '건원중보',
        '백동화',
        '당백전',
      ],
      correctIndex: 3,
      whyPoints:
          '당백전 → 물가 상승.',
      why:
          '상평통보 100배 가치로 찍어 낸 돈이라 화폐 가치가 떨어지고 물가가 뛰었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-01-P-5',
      question: '흥선 대원군이 세도 가문의 권력 기반을 줄이려고 기능을 축소한 기구는?',
      choices: [
        '삼군부',
        '비변사',
        '규장각',
        '의정부',
      ],
      correctIndex: 1,
      whyPoints:
          '비변사 축소 → 의정부·삼군부 회복.',
      why:
          '세도 가문이 장악한 비변사의 힘을 줄이고 정치는 의정부, 군사는 삼군부가 맡게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-01-P-6',
      question: '흥선 대원군 개혁의 한계로 가장 알맞은 것은?',
      choices: [
        '양반의 특권을 늘렸다',
        '서양 제도를 그대로 들여왔다',
        '옛 질서 회복에 머물렀다',
        '세도 정치를 더 강화했다',
      ],
      correctIndex: 2,
      whyPoints:
          '목표 = 왕권 강화, 전통 체제 안의 개혁.',
      why:
          '세도 정치를 끝냈지만 새로운 제도를 받아들이는 개혁은 아니었습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-611-02-P-1',
      question: '병인양요를 일으킨 나라와 그 구실로 알맞은 것은?',
      choices: [
        '영국, 거문도 문제',
        '미국, 상선이 불탄 일',
        '프랑스, 선교사 처형',
        '일본, 운요호 사건',
      ],
      correctIndex: 2,
      whyPoints:
          '병인양요 = 프랑스, 구실 = 병인박해.',
      why:
          '1866년 프랑스는 선교사 처형을 구실로 강화도를 침략했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-02-P-2',
      question: '신미양요 때 광성보에서 끝까지 싸운 조선 장수는?',
      choices: [
        '한성근',
        '어재연',
        '박규수',
        '양헌수',
      ],
      correctIndex: 1,
      whyPoints:
          '광성보 = 어재연(1871).',
      why:
          '어재연 부대는 미군과 싸우다 대부분 전사했고, 미군은 통상을 얻지 못하고 물러났습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-02-P-3',
      question: '제너럴셔먼호 사건에 대한 설명으로 알맞은 것은?',
      choices: [
        '독일 상인이 남연군 묘를 파헤치려 했다',
        '프랑스 함대가 강화도를 점령했다',
        '일본 군함이 영종도를 공격했다',
        '평양 관민이 미국 상선을 불태웠다',
      ],
      correctIndex: 3,
      whyPoints:
          '1866 제너럴셔먼호 = 미국 상선, 평양.',
      why:
          '이 사건이 1871년 신미양요의 구실이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-02-P-4',
      question: '병인양요 때 프랑스군이 강화도에서 약탈해 간 것은?',
      choices: [
        '팔만대장경판',
        '『조선왕조실록』 전부',
        '『동의보감』 원본',
        '외규장각 의궤',
      ],
      correctIndex: 3,
      whyPoints:
          '외규장각 의궤 → 2011년 대여 방식으로 돌아옴.',
      why:
          '프랑스군은 물러나면서 외규장각의 책과 보물을 가져갔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-02-P-5',
      question: '다음 사건을 일어난 순서대로 바르게 나열한 것은?',
      choices: [
        '신미양요 → 병인양요 → 오페르트 도굴 사건',
        '병인양요 → 오페르트 도굴 사건 → 신미양요',
        '병인양요 → 신미양요 → 오페르트 도굴 사건',
        '오페르트 도굴 사건 → 신미양요 → 병인양요',
      ],
      correctIndex: 1,
      whyPoints:
          '1866 병인 → 1868 오페르트 → 1871 신미.',
      why:
          '두 양요 사이에 일어난 도굴 사건이 서양을 향한 반감을 키웠습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-02-P-6',
      question: '척화비를 세운 목적으로 알맞은 것은?',
      choices: [
        '통상 수교 거부를 알리려고',
        '천주교 전파를 허락하려고',
        '일본과의 우호를 다지려고',
        '개항을 기념하려고',
      ],
      correctIndex: 0,
      whyPoints:
          '척화비 = 1871년, 화친 반대.',
      why:
          '신미양요 뒤 서양과 화친하지 않겠다는 뜻을 전국에 새겼습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-611-03-P-1',
      question: '강화도 조약을 맺게 된 직접적인 계기는?',
      choices: [
        '임오군란',
        '운요호 사건',
        '거문도 사건',
        '제너럴셔먼호 사건',
      ],
      correctIndex: 1,
      whyPoints:
          '1875 운요호 → 1876 강화도 조약.',
      why:
          '일본은 군함을 앞세운 무력 충돌을 구실로 조약 체결을 강요했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-03-P-2',
      question: '강화도 조약에 “조선은 자주국”이라고 적은 일본의 의도는?',
      choices: [
        '서양과의 교류를 막기 위해',
        '조선의 독립을 진심으로 돕기 위해',
        '조선의 관세 자주권을 보장하려고',
        '청의 간섭을 막고 진출하려고',
      ],
      correctIndex: 3,
      whyPoints:
          '자주국 조항 = 청을 떼어 내려는 계산.',
      why:
          '청이 조선 일에 끼어들지 못하게 해야 일본이 쉽게 들어올 수 있었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-03-P-3',
      question: '강화도 조약에서 조선의 주권을 침해한 조항으로 알맞은 것은?',
      choices: [
        '해안 측량권과 치외 법권',
        '군대 해산과 차관 임명',
        '외교권 박탈과 통감 설치',
        '최혜국 대우와 거중 조정',
      ],
      correctIndex: 0,
      whyPoints:
          '해안 측량권·치외 법권 = 불평등.',
      why:
          '일본이 해안을 마음대로 재고, 개항장의 일본인 범죄를 일본 영사가 재판하게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-03-P-4',
      question: '강화도 조약 뒤 맺은 조일 무역 규칙의 내용은?',
      choices: [
        '조선 상품에 높은 관세를 매겼다',
        '청 상인의 내륙 진출을 허용했다',
        '양곡의 무제한 유출을 허용했다',
        '일본 화폐 사용을 금지했다',
      ],
      correctIndex: 2,
      whyPoints:
          '조일 무역 규칙 = 무관세, 양곡 유출.',
      why:
          '쌀이 일본으로 대량으로 빠져나가 곡물 값이 오르고 백성 살림이 어려워졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-03-P-5',
      question: '조선이 서양 나라와 맺은 첫 조약은?',
      choices: [
        '조미 수호 통상 조약',
        '조러 수호 통상 조약',
        '조영 수호 통상 조약',
        '조일 수호 조규',
      ],
      correctIndex: 0,
      whyPoints:
          '1882 미국 = 서양과 첫 조약.',
      why:
          '『조선책략』을 계기로 미국과 수교하자는 의견이 커졌고, 청의 주선으로 맺었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-611-03-P-6',
      question: '개항 무렵 문호를 열자고 주장한 통상 개화론자로 알맞은 사람은?',
      choices: [
        '이만손',
        '어재연',
        '박규수',
        '최익현',
      ],
      correctIndex: 2,
      whyPoints:
          '박규수·오경석·유홍기 = 통상 개화론.',
      why:
          '청을 오가며 세계 변화를 본 사람들이 서양 기술을 배워야 한다고 보았습니다.',
    ),
  ];
}
