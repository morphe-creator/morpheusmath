import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 112 연습.
class HistoryPracticeH1112 {
  HistoryPracticeH1112._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-112-01' => t01,
        'HST1-112-02' => t02,
        'HST1-112-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-112-01-P-1',
      question: '연맹 왕국 단계에 머문 채 멸망한 나라의 짝은?',
      choices: [
        '신라와 발해',
        '고구려와 백제',
        '부여와 가야',
        '옥저와 동예'
      ],
      correctIndex: 2,
      whyPoints:
          '부여·가야 = 연맹에 잔류.',
      why:
          '고구려·백제·신라는 율령과 불교로 고대 국가가 됩니다.',
      wrongReasons: [
        '신라는 연맹 왕국 단계를 넘어 중앙 집권 국가로 발전했습니다. 발해는 고구려 계승 국가로 성립했습니다.',
        '고구려와 백제는 율령과 불교를 바탕으로 고대 국가 체제를 갖추었습니다.',
        null,
        '옥저와 동예는 왕국으로 발전하기보다 읍군·삼로가 다스리는 정치 형태에 머물렀습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-01-P-2',
      question: '삼한과 후신 국가의 짝으로 알맞은 것은?',
      choices: [
        '마한-가야, 진한-신라, 변한-백제',
        '마한-백제, 변한-신라, 진한-가야',
        '마한-신라, 진한-백제, 변한-가야',
        '마한-백제, 진한-신라, 변한-가야'
      ],
      correctIndex: 3,
      whyPoints:
          '마한→백제, 진한→신라, 변한→가야.',
      why:
          '마한은 백제, 진한은 신라, 변한은 가야의 토대입니다.',
      wrongReasons: [
        '마한은 백제의 토대이지만, 진한은 신라이고 변한은 가야로 이어졌습니다.',
        '변한은 신라가 아니라 가야로, 진한은 가야가 아니라 신라로 이어졌습니다.',
        '마한은 신라가 아니라 백제, 진한은 백제가 아니라 신라의 토대였습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-01-P-3',
      question: '소수림왕이 불교를 받아들인 나라는?',
      choices: [
        '전진',
        '동진',
        '당',
        '왜'
      ],
      correctIndex: 0,
      whyPoints:
          '전진 = 북쪽의 나라.',
      why:
          '4세기, 북쪽 전진에서 불교가 들어옵니다.',
      wrongReasons: [
        null,
        '동진은 백제가 마라난타를 통해 불교를 받아들인 나라입니다.',
        '당은 7세기에 등장한 나라이므로 소수림왕 때의 전래 경로가 아닙니다.',
        '왜는 소수림왕에게 불교를 전한 나라가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-01-P-4',
      question: '근초고왕의 백제군과 싸워 전사한 고구려 왕은?',
      choices: [
        '고국천왕',
        '고국원왕',
        '소수림왕',
        '미천왕'
      ],
      correctIndex: 1,
      whyPoints:
          '고국원왕 전사.\n'
          '고국천왕은 진대법·부자 상속입니다.',
      why:
          '4세기 중엽 전연과 백제의 협공 속에 고국원왕이 전사하고, 소수림왕이 그 위기를 수습합니다.',
      wrongReasons: [
        '고국천왕은 2세기 인물로, 진대법을 시행했습니다.',
        null,
        '소수림왕은 고국원왕의 뒤를 이은 왕으로 국가 체제를 정비했습니다.',
        '미천왕은 낙랑군을 축출한 왕으로, 근초고왕과의 전투에서 전사하지 않았습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-01-P-5',
      question: '신라 내물왕의 요청으로 왜를 물리친 왕은?',
      choices: [
        '소수림왕',
        '장수왕',
        '광개토대왕',
        '고국원왕'
      ],
      correctIndex: 2,
      whyPoints:
          '광개토대왕 = 신라 구원.',
      why:
          '장수왕은 그 뒤를 이어 한강으로 내려갑니다.',
      wrongReasons: [
        '소수림왕은 불교 공인과 율령 반포로 국가 체제를 정비한 왕입니다.',
        '장수왕은 광개토대왕의 뒤를 이어 즉위한 왕입니다.',
        null,
        '고국원왕은 백제와의 전투에서 전사한 왕으로, 신라를 구원하지 않았습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-01-P-6',
      question: '삼국의 귀족 회의가 한 일로 알맞은 것은?',
      choices: [
        '골품제를 없애고 신분을 평등하게 했다',
        '왕권을 일방적으로 강화하고 귀족을 없앴다',
        '율령을 폐지하고 옛 관습만 따랐다',
        '왕권을 견제하며 귀족 정치를 유지했다'
      ],
      correctIndex: 3,
      whyPoints:
          '제가·정사암·화백 = 견제.',
      why:
          '옛 족장이 귀족이 되어 회의로 남을 지킨 정치입니다.',
      wrongReasons: [
        '귀족 회의는 골품제를 폐지한 제도가 아니라 귀족의 정치 참여와 관련된 제도입니다.',
        '귀족 회의는 왕권을 일방적으로 강화하기보다 귀족 세력이 왕권을 견제하는 기능을 했습니다.',
        '귀족 회의는 율령을 폐지한 기구가 아닙니다.',
        null,
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-112-02-P-1',
      question: '백제를 한강 위례에 세운 인물은?',
      choices: [
        '온조',
        '주몽',
        '박혁거세',
        '대조영'
      ],
      correctIndex: 0,
      whyPoints:
          '온조 = 위례.',
      why:
          '부여-고구려 계통이 한강 토착 세력과 만나 세운 나라입니다.',
      wrongReasons: [
        null,
        '주몽은 고구려를 세운 인물로, 백제를 세운 왕이 아닙니다.',
        '박혁거세는 신라를 세운 인물입니다.',
        '대조영은 고구려 유민과 말갈 세력을 이끌고 발해를 세운 인물입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-02-P-2',
      question: '나제 동맹을 맺은 왕의 짝은?',
      choices: [
        '근초고왕과 내물왕',
        '비유왕과 눌지왕',
        '성왕과 진흥왕',
        '의자왕과 문무왕'
      ],
      correctIndex: 1,
      whyPoints:
          '비유왕(백제)·눌지왕(신라).',
      why:
          '고구려의 팽창에 맞선 동맹입니다.',
      wrongReasons: [
        '근초고왕과 내물왕은 각각 4세기 백제와 신라의 왕으로, 나제 동맹을 맺은 왕의 짝이 아닙니다.',
        null,
        '성왕과 진흥왕은 한강 유역을 둘러싸고 대립한 왕들입니다.',
        '의자왕과 문무왕은 백제 멸망과 삼국 통일 과정의 왕들로, 나제 동맹의 당사자가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-02-P-3',
      question: '무령왕이 지방 통제를 위해 왕족을 보낸 거점은?',
      choices: [
        '9주',
        '5소경',
        '22담로',
        '사출도'
      ],
      correctIndex: 2,
      whyPoints:
          '22담로 = 무령왕.',
      why:
          '웅진 시기 왕권을 지방까지 내린 제도입니다.',
      wrongReasons: [
        '9주는 통일 신라의 지방 행정 구역입니다.',
        '5소경은 통일 신라가 지방의 거점으로 설치한 행정 도시입니다.',
        null,
        '사출도는 부여의 지방 행정 구역으로, 백제 무령왕의 지방 통치 제도가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-02-P-4',
      question: '성왕이 사비로 옮기며 정한 국호는?',
      choices: [
        '고려',
        '태봉',
        '후백제',
        '남부여'
      ],
      correctIndex: 3,
      whyPoints:
          '538 사비, 남부여.',
      why:
          '부여의 이름을 내세워 정통을 드러내려 한 천도입니다.',
      wrongReasons: [
        '고려는 왕건이 세운 국가로, 성왕 때 백제가 정한 국호가 아닙니다.',
        '태봉은 궁예가 사용한 국호입니다.',
        '후백제는 견훤이 세운 국가로, 성왕의 사비 천도와 관련이 없습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-02-P-5',
      question: '475년 한성을 함락한 쪽은?',
      choices: [
        '장수왕',
        '광개토대왕',
        '수 양제',
        '당 태종'
      ],
      correctIndex: 0,
      whyPoints:
          '장수왕 475, 개로왕 전사.',
      why:
          '광개토대왕의 정복 뒤에 이어진 남진입니다.',
      wrongReasons: [
        null,
        '광개토대왕은 고구려의 영토를 크게 넓혔지만 475년 한성 함락 당시의 왕은 아닙니다.',
        '수 양제는 7세기 고구려를 침입한 중국의 황제입니다.',
        '당 태종은 7세기 고구려를 침입한 당의 황제입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-02-P-6',
      question: '백제 건국 세력과 고구려의 연결을 보여 주는 무덤 양식은?',
      choices: [
        '고인돌',
        '돌무지무덤',
        '벽돌무덤',
        '굴식 돌방무덤'
      ],
      correctIndex: 1,
      whyPoints:
          '석촌동 돌무지무덤 ≈ 장군총.',
      why:
          '한강 유역에 남은 북쪽의 무덤입니다.',
      wrongReasons: [
        '고인돌은 청동기 시대의 대표적인 무덤 양식입니다.',
        null,
        '벽돌무덤은 무령왕릉처럼 중국 남조의 영향을 받은 백제 무덤 양식입니다.',
        '굴식 돌방무덤은 삼국 시대 여러 나라에서 사용된 무덤 양식으로, 백제 건국 세력과 고구려의 연결을 대표적으로 보여 주는 양식은 아닙니다.',
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-112-03-P-1',
      question: '신라가 출발한 진한의 소국은?',
      choices: [
        '구야국',
        '목지국',
        '사로국',
        '졸본'
      ],
      correctIndex: 2,
      whyPoints:
          '사로국 = 신라.',
      why:
          '목지국은 마한, 구야국은 가야의 이름입니다.',
      wrongReasons: [
        '구야국은 변한의 대표적인 소국으로, 금관가야로 발전했습니다.',
        '목지국은 마한의 대표적인 소국입니다.',
        null,
        '졸본은 고구려의 초기 도읍으로, 진한의 소국이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-03-P-2',
      question: '신라 왕호의 순서로 알맞은 것은?',
      choices: [
        '차차웅 → 왕 → 이사금 → 마립간 → 거서간',
        '왕 → 마립간 → 이사금 → 차차웅 → 거서간',
        '마립간 → 거서간 → 왕 → 차차웅 → 이사금',
        '거서간 → 차차웅 → 이사금 → 마립간 → 왕'
      ],
      correctIndex: 3,
      whyPoints:
          '제사장 성격에서 군장, 왕으로.',
      why:
          '왕호의 변화는 왕권 강화 과정과 연결됩니다.',
      wrongReasons: [
        '차차웅 다음에 이사금이 등장하므로 제시된 순서는 맞지 않습니다.',
        '신라 왕호는 왕에서 마립간으로 바로 바뀐 뒤 이사금으로 돌아가는 순서가 아닙니다.',
        '마립간은 이사금과 거서간 뒤에 등장한 왕호입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-03-P-3',
      question: '율령을 반포하고 불교를 공인한 신라 왕은?',
      choices: [
        '법흥왕',
        '지증왕',
        '진흥왕',
        '내물왕'
      ],
      correctIndex: 0,
      whyPoints:
          '법흥 = 율령·이차돈.',
      why:
          '지증왕은 국호와 왕호, 진흥왕은 화랑과 한강입니다.',
      wrongReasons: [
        null,
        '지증왕은 국호를 신라로 정하고 왕호를 사용한 왕입니다.',
        '진흥왕은 화랑도 정비와 한강 유역 확대를 추진한 왕입니다.',
        '내물왕은 김씨 왕위 세습을 확립하고 마립간 왕호를 사용한 왕입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-03-P-4',
      question: '화랑도를 국가 조직으로 정비한 왕은?',
      choices: [
        '법흥왕',
        '진흥왕',
        '지증왕',
        '무열왕'
      ],
      correctIndex: 1,
      whyPoints:
          '진흥왕 = 화랑도.',
      why:
          '진골 화랑과 6두품 이하 낭도가 함께하는 조직입니다.',
      wrongReasons: [
        '법흥왕은 율령 반포와 불교 공인을 추진한 왕입니다.',
        null,
        '지증왕은 국호를 신라로 정하고 왕호를 사용한 왕입니다.',
        '무열왕은 백제 정복과 나당 동맹을 추진한 왕으로, 화랑도 정비의 대표 왕이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-03-P-5',
      question: '금관가야가 성장한 바탕으로 알맞은 것은?',
      choices: [
        '통일 신라의 녹읍 폐지',
        '장수왕의 평양 천도',
        '김해 평야의 농경과 철',
        '조선의 통신사 파견'
      ],
      correctIndex: 2,
      whyPoints:
          '금관가야 = 김해, 철.',
      why:
          '낙동강 하류 변한의 전기 맹주입니다.',
      wrongReasons: [
        '녹읍 폐지는 통일 신라 신문왕 때의 왕권 강화 정책입니다.',
        '평양 천도는 고구려 장수왕의 정책입니다.',
        null,
        '통신사는 조선 시대 일본에 파견한 외교 사절단입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-112-03-P-6',
      question: '가야가 고대 국가로 성장하지 못한 까닭으로 알맞은 것은?',
      choices: [
        '발해에 병합되어 고대 국가로 자라지 못했다',
        '철이 전혀 없어 주변과 무역을 하지 못했다',
        '신라보다 먼저 율령을 반포해 왕권이 세졌다',
        '소국이 무역 이익을 나누어 왕권이 묶이지 않았다'
      ],
      correctIndex: 3,
      whyPoints:
          '연맹에 잔류.',
      why:
          '덩이쇠 교역은 활발했으나 하나의 율령 국가로는 모이지 못했습니다.',
      wrongReasons: [
        '발해는 고구려 유민과 말갈 세력이 세운 국가로, 가야가 병합된 나라가 아닙니다.',
        '가야는 철 생산과 교역이 활발했으므로 철이 전혀 없었던 것이 아닙니다.',
        '가야는 신라보다 먼저 율령을 반포한 국가가 아닙니다.',
        null,
      ],
    ),
  ];
}




