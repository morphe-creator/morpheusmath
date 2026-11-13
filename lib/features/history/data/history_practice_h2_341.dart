import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-4-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2341 {
  HistoryPracticeH2341._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-341-01' => dailyLife,
    'HST2-341-02' => religionLearning,
    'HST2-341-03' => arts,
    _ => const [],
  };

  static const dailyLife = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-341-01-P-1',
      question: '흉년에 백성에게 곡식을 빌려 주고 추수 뒤에 갚게 한 창고는?',
      choices: ['상평창', '동서 대비원', '의창', '흑창'],
      correctIndex: 2,
      whyPoints:
          '의창 = 흉년 구제, 빌려 주고 추수 후 상환.\n'
          '상평창 = 물가, 동서 대비원 = 의료.',
      why:
          '의창입니다. 상평창은 물가, 동서 대비원은 의료입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-01-P-2',
      question: '고려 신분제를 법적으로 나눈 두 층은?',
      choices: ['성골과 진골', '양인과 천인', '권문세족과 신진 사대부', '6두품과 향리'],
      correctIndex: 1,
      whyPoints:
          '법적 신분 = 양인·천인.\n'
          '성골·진골은 신라.',
      why:
          '고려의 신분은 법적으로 자유민인 양인과 노비 같은 천인으로 나뉘었습니다. 성골·진골은 신라의 골품제에 따른 신분입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-01-P-3',
      question: '고려 시대 백정에 대한 설명으로 알맞은 것은?',
      choices: [
        '가축을 잡는 천민만을 가리켰다',
        '노비와 같은 말이었다',
        '진골의 다른 이름이었다',
        '일반 양민, 주로 농민을 가리켰다',
      ],
      correctIndex: 3,
      whyPoints:
          '고려 백정 = 양민, 주로 농민.\n'
          '조선 백정 = 천민.',
      why:
          '고려의 백정은 양민입니다. 조선의 백정은 천민입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-01-P-4',
      question: '고려 여성의 지위로 알맞은 것은?',
      choices: [
        '다른 전근대 사회보다 지위가 비교적 높았고 재혼이 가능했다',
        '호적에 오를 수 없고 혼인도 집안 어른이 마음대로 정했다',
        '재산을 물려받을 수 없고 제사도 지낼 수 없어 지위가 매우 낮았다',
        '친가만 가족으로 인정하고 외가와의 상속은 곧바로 끊었다',
      ],
      correctIndex: 0,
      whyPoints:
          '재혼 가능, 균분 상속.\n'
          '호적 = 출생 순서.',
      why:
          '재혼과 균분 상속이 가능해 다른 전근대 사회보다 여성의 지위가 비교적 높았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-01-P-5',
      question: '고려의 재산 상속에 가까운 것은?',
      choices: [
        '맏아들에게만 몰아주었다',
        '외가 혈연은 인정하지 않았다',
        '자녀에게 고르게 나누었다',
        '노비만 아들에게 주었다',
      ],
      correctIndex: 2,
      whyPoints:
          '균분 상속 = 자녀에게 고르게.\n'
          '친가와 외가를 모두 중시.',
      why:
          '균분 상속입니다. 친가와 외가를 모두 중시합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-01-P-6',
      question: '물가 안정과 의료를 맡은 기구의 짝은?',
      choices: ['의창과 정방', '응방과 삼사', '흑창과 정동행성', '상평창과 동서 대비원'],
      correctIndex: 3,
      whyPoints:
          '상평창 = 물가.\n'
          '동서 대비원 = 의료.',
      why:
          '상평창은 곡식 값이 쌀 때 사들이고 비쌀 때 팔아 물가를 안정시켰습니다. 동서 대비원은 가난한 환자를 치료하던 기구입니다.',
    ),
  ];

  static const religionLearning = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-341-02-P-1',
      question: '천태종을 열고 교종을 중심으로 선종을 통합하려 한 승려는?',
      choices: ['지눌', '원효', '의천', '의상'],
      correctIndex: 2,
      whyPoints:
          '의천 = 천태종, 교종 중심.\n'
          '지눌 = 수선사, 선종 중심.',
      why:
          '의천입니다. 지눌은 선종을 중심으로 교종을 포용합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-02-P-2',
      question: '개경에 두고 지방 주요 지역에 둔 유학 교육 기관의 짝은?',
      choices: ['향교와 국자감', '국자감과 향교', '주자감과 국학', '성균관과 만권당'],
      correctIndex: 1,
      whyPoints:
          '국자감 = 개경.\n'
          '향교 = 지방.',
      why:
          '국자감=개경, 향교=지방입니다. 성리학은 신진 사대부의 사상으로 불교 폐단을 비판합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-02-P-3',
      question: '땅의 형세가 운명에 영향을 준다고 보아 도읍과 사찰을 정하는 데 쓴 생각은?',
      choices: ['풍수지리설', '성리학', '훈고학', '화엄 사상'],
      correctIndex: 0,
      whyPoints:
          '풍수지리설 = 땅의 형세 → 운명.\n'
          '도참과 결합, 서경 천도.',
      why:
          '풍수지리설입니다. 도참과 결합해 서경 천도·남경 승격에 영향을 줍니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-02-P-4',
      question: '현존하는 세계에서 가장 오래된 금속 활자본은?',
      choices: ['직지심체요절', '상정고금예문', '초조대장경', '구텐베르크 성경'],
      correctIndex: 0,
      whyPoints:
          '직지 = 현존하는 가장 오래된 금속 활자본.\n'
          '상정고금예문 = 최초로 알려짐(소실).',
      why:
          '직지심체요절입니다. 상정고금예문은 세계 최초이나 지금은 전하지 않습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-02-P-5',
      question: '우리나라에 전하는 가장 오래된 역사서로 알맞은 것은?',
      choices: ['일연의 삼국유사', '김부식의 삼국사기', '이규보의 동명왕편', '이승휴의 제왕운기'],
      correctIndex: 1,
      whyPoints:
          '삼국사기 = 김부식, 가장 오래된 역사서.\n'
          '삼국유사 = 일연, 신화·전설.',
      why:
          '삼국사기입니다. 삼국유사→삼국사기가 함정입니다. 삼국유사는 일연의 신화·전설서입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-02-P-6',
      question: '왕실에서 하늘과 별에 제사 지내 나라의 평안을 빈 신앙은?',
      choices: ['불교', '성리학', '화엄종', '도교'],
      correctIndex: 3,
      whyPoints:
          '하늘·별 제사 = 도교.\n'
          '불교가 아님.',
      why:
          '도교입니다. 불교가 유행해 하늘과 별에 제사 지냈다는 말은 함정입니다.',
    ),
  ];

  static const arts = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-341-03-P-1',
      question: '현존하는 대표적 고려 목조 건축물은?',
      choices: [
        '개성 경천사지 10층 석탑',
        '평창 월정사 8각 9층 석탑',
        '논산 관촉사 석조 미륵보살 입상',
        '안동 봉정사 극락전',
      ],
      correctIndex: 3,
      whyPoints:
          '봉정사 극락전 = 대표 고려 목조.\n'
          '경천사·월정사는 석탑.',
      why:
          '안동 봉정사 극락전은 지금 남아 있는 가장 오래된 목조 건물로 꼽히는 고려의 건축물입니다. 나머지는 석탑과 석불입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-03-P-2',
      question: '고려 중기부터 다양하고 화려한 무늬로 만들어진 자기는?',
      choices: ['순청자', '상감 청자', '분청사기', '백자'],
      correctIndex: 1,
      whyPoints:
          '상감 청자 = 12세기 중엽.\n'
          '상감 = 파고 다른 색 흙을 넣음.',
      why:
          '12세기 중엽 상감 청자입니다. 상감은 표면을 파고 다른 색 흙을 넣는 기법입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-03-P-3',
      question: '개성 경천사지 10층 석탑에 대한 설명으로 알맞은 것은?',
      choices: [
        '원의 영향을 받은 고려 후기 석탑이다',
        '송의 영향을 받아 만들어졌다',
        '신라 양식의 3층 석탑이다',
        '발해의 벽돌탑이다',
      ],
      correctIndex: 0,
      whyPoints:
          '경천사 = 원, 대리석.\n'
          '월정사 = 송, 8각 9층.',
      why:
          '원입니다. 송→원이 함정입니다. 송의 영향은 월정사 8각 9층 석탑입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-03-P-4',
      question: '지방에서 많이 만든 대형 석조 불상의 예로 알맞은 것은?',
      choices: [
        '논산 관촉사 석조 미륵보살 입상',
        '안동 봉정사 극락전 같은 목조 건물',
        '『직지심체요절』 같은 금속 활자본',
        '『상정고금예문』 같은 의례서',
      ],
      correctIndex: 0,
      whyPoints:
          '관촉사 = 대형 석불.\n'
          '봉정사 = 목조 법당.',
      why:
          '고려 때는 지방에서 크고 개성 있는 석조 불상을 많이 만들었습니다. 논산 관촉사 석조 미륵보살 입상이 대표적입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-03-P-5',
      question: '고려 후기 불화의 특징으로 가까운 것은?',
      choices: [
        '민가의 농기구와 논밭 일을 사실적으로만 그려 백성 삶을 남겼다',
        '원의 공주 초상만 그리고 불교 주제는 피해 궁중 초상만 그렸다',
        '목판 대장경 경판만 새기고 그림은 남기지 않아 불화가 없다',
        '지배층의 평안과 극락왕생을 기원하며 금·은가루로 화려하게 그렸다',
      ],
      correctIndex: 3,
      whyPoints:
          '불화 = 금·은가루, 극락왕생.\n'
          '나전칠기 = 자개.',
      why:
          '고려 후기 불화는 지배층이 평안과 극락왕생을 빌며 만들게 했기 때문에 금·은가루를 써서 화려하게 그렸습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-341-03-P-6',
      question: '11세기 맑고 투명한 비취색으로 발달한 자기는?',
      choices: ['상감 청자', '분청사기', '순청자', '백자'],
      correctIndex: 2,
      whyPoints:
          '순청자 = 11세기 비취색.\n'
          '상감 청자 = 12세기 중엽.',
      why:
          '순청자입니다. 상감 청자는 12세기 중엽입니다.',
    ),
  ];
}
