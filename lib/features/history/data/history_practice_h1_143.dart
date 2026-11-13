import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 143 연습.
class HistoryPracticeH1143 {
  HistoryPracticeH1143._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-143-01' => t01,
        'HST1-143-02' => t02,
        'HST1-143-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-143-01-P-1',
      question: '현존하는 대표적 고려 목조 건축은?',
      choices: [
        '평창 월정사 8각 9층 석탑',
        '개성 경천사지 10층 석탑',
        '안동 봉정사 극락전',
        '논산 관촉사 석조 미륵'
      ],
      correctIndex: 2,
      whyPoints:
          '봉정사 = 목조 법당.\n'
          '경천사·월정사 = 석탑.',
      why:
          '부석사 무량수전과 수덕사 대웅전도 고려 시대의 대표적인 목조 건축물입니다.',
      wrongReasons: [
        '월정사 8각 9층 석탑은 석조 건축물입니다.',
        '경천사지 10층 석탑은 대리석으로 만든 석탑입니다.',
        null,
        '관촉사 석조 미륵은 석조 불상으로, 목조 건축물이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-01-P-2',
      question: '공포를 기둥 바로 위에 올린 목조 양식은?',
      choices: [
        '상감',
        '다포',
        '석등',
        '주심포'
      ],
      correctIndex: 3,
      whyPoints:
          '주심포 = 기둥 위 공포.\n'
          '배흘림 = 불룩한 기둥.',
      why:
          '법당이 무너지지 않도록 구조를 안정시키는 건축 방식입니다.',
      wrongReasons: [
        '상감은 표면에 다른 재료를 넣어 무늬를 만드는 공예 기법입니다.',
        '다포는 공포를 기둥 위뿐 아니라 기둥 사이에도 배치하는 목조 양식입니다.',
        '석등은 불을 밝히는 석조 구조물입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-01-P-3',
      question: '송의 영향을 받은 팔각 아홉 층 석탑은?',
      choices: [
        '월정사 8각 9층 석탑',
        '경천사지 10층 석탑',
        '불국사 석가탑',
        '황룡사 9층 목탑'
      ],
      correctIndex: 0,
      whyPoints:
          '월정사 = 송.\n'
          '경천사 = 원, 대리석.',
      why:
          '월정사 8각 9층 석탑은 송의 영향을 받은 고려의 대표적인 다각 다층 석탑입니다.',
      wrongReasons: [
        null,
        '경천사지 10층 석탑은 원의 영향을 받은 대리석 석탑입니다.',
        '불국사 석가탑은 통일 신라의 대표적인 석탑입니다.',
        '황룡사 9층 목탑은 신라의 목탑으로, 고려의 팔각 9층 석탑이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-01-P-4',
      question: '원의 영향을 받은 대리석 10층 탑은?',
      choices: [
        '월정사 8각 9층 석탑',
        '경천사지 10층 석탑',
        '봉정사 극락전',
        '관촉사 미륵'
      ],
      correctIndex: 1,
      whyPoints:
          '경천사 = 원.\n'
          '월정사 = 송.',
      why:
          '경천사지 10층 석탑은 원의 영향을 받은 대리석 석탑으로, 고려 말에 세워졌습니다.',
      wrongReasons: [
        '월정사 8각 9층 석탑은 송의 영향을 받은 석탑입니다.',
        null,
        '봉정사 극락전은 고려 시대의 대표적인 목조 건축물입니다.',
        '관촉사 미륵은 고려 시대의 대형 석조 불상입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-01-P-5',
      question: '가운데가 배처럼 불룩한 기둥은?',
      choices: [
        '석종',
        '주심포',
        '배흘림기둥',
        '이음기둥'
      ],
      correctIndex: 2,
      whyPoints:
          '배흘림 = 불룩한 기둥.\n'
          '주심포 = 공포의 자리.',
      why:
          '배흘림기둥은 기둥 가운데를 약간 볼록하게 다듬어 시각적 안정감을 주는 양식입니다.',
      wrongReasons: [
        '석종은 석재로 만든 종 모양의 불교 조형물입니다.',
        '주심포는 공포를 기둥 위에 배치한 건축 양식입니다.',
        null,
        '이음기둥은 배흘림기둥을 가리키는 건축 용어가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-01-P-6',
      question: '개경 왕궁 터의 특징으로 알맞은 것은?',
      choices: [
        '왜관 안에 세웠다',
        '평지에 단층만 지었다',
        '한양 경복궁과 같은 자리이다',
        '경사지에 층단으로 건물을 올렸다'
      ],
      correctIndex: 3,
      whyPoints:
          '만월대 = 층단 궁터.',
      why:
          '개경의 만월대는 경사지에 여러 단의 축대를 만들고 건물을 배치한 궁궐 터입니다.',
      wrongReasons: [
        '개경의 만월대는 왜관 안에 세운 시설이 아닙니다.',
        '만월대는 경사지의 층단을 활용했으며 평지의 단층 궁궐이 아니었습니다.',
        '만월대는 고려의 개경 궁궐 터로, 조선 한양의 경복궁과 같은 장소가 아닙니다.',
        null,
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-143-02-P-1',
      question: '논산의 대형 석조 미륵보살 입상이 있는 절은?',
      choices: [
        '관촉사',
        '봉정사',
        '월정사',
        '경천사'
      ],
      correctIndex: 0,
      whyPoints:
          '관촉사 = 석불.\n'
          '봉정사 = 목조 법당.',
      why:
          '관촉사에는 고려 시대에 조성한 대형 석조 미륵보살 입상이 있습니다.',
      wrongReasons: [
        null,
        '봉정사는 안동에 있는 고려 목조 건축물로, 대형 석조 미륵보살과 관련이 없습니다.',
        '월정사는 평창의 8각 9층 석탑으로 유명합니다.',
        '경천사는 원의 영향을 받은 대리석 10층 석탑으로 유명합니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-02-P-2',
      question: '옻칠 위에 자개를 붙여 무늬를 낸 공예는?',
      choices: [
        '상감 청자',
        '나전칠기',
        '은입사',
        '분청사기'
      ],
      correctIndex: 1,
      whyPoints:
          '나전 = 자개.\n'
          '상감 청자 = 흙, 은입사 = 은실.',
      why:
          '나전칠기는 옻칠한 바탕에 자개를 붙여 무늬를 내는 고려의 대표 공예입니다.',
      wrongReasons: [
        '상감 청자는 도자기 표면을 파고 다른 색 흙을 넣어 무늬를 냅니다.',
        null,
        '은입사는 금속 표면에 은실을 넣어 무늬를 만드는 공예입니다.',
        '분청사기는 조선 전기에 발달한 도자기입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-02-P-3',
      question: '청동에 은실로 버들과 물새를 넣은 그릇은?',
      choices: [
        '나전 경함',
        '상감 매병',
        '포류 수금문 정병',
        '순청자 대접'
      ],
      correctIndex: 2,
      whyPoints:
          '은입사 정병.\n'
          '청자 상감과 재료가 다릅니다.',
      why:
          '향로와 함께 고려 금속 공예의 높은 수준을 보여 주는 유물입니다.',
      wrongReasons: [
        '나전 경함은 옻칠한 나무에 자개를 붙인 공예품입니다.',
        '상감 매병은 도자기 표면에 다른 색 흙을 넣은 청자입니다.',
        null,
        '순청자 대접은 별도의 무늬를 넣지 않은 청자 그릇입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-02-P-4',
      question: '금·은가루로 극락을 그린 그림은?',
      choices: [
        '민화',
        '진경산수',
        '풍속화',
        '불화'
      ],
      correctIndex: 3,
      whyPoints:
          '불화 = 금·은, 불교.\n'
          '진경·풍속은 조선 후기입니다.',
      why:
          '불화는 불교의 교리와 신앙 대상을 금·은색 등으로 표현한 종교화입니다.',
      wrongReasons: [
        '민화는 조선 후기 서민층에서 유행한 생활 그림입니다.',
        '진경산수는 조선 후기 우리 산천을 실제 모습에 가깝게 그린 산수화입니다.',
        '풍속화는 사람들의 생활 모습을 그린 그림입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-02-P-5',
      question: '통일 신라 불상 양식을 잇는 소조 여래가 있는 곳은?',
      choices: [
        '부석사',
        '관촉사',
        '하사창동',
        '만월대'
      ],
      correctIndex: 0,
      whyPoints:
          '부석사 소조 = 신라 양식 계승.\n'
          '관촉사 = 대형 석불.',
      why:
          '부석사 소조 여래 좌상은 통일 신라 불상 양식을 계승한 고려의 불상입니다.',
      wrongReasons: [
        null,
        '관촉사에는 대형 석조 미륵보살 입상이 있습니다.',
        '하사창동에는 대형 철조 석가여래 좌상이 있습니다.',
        '만월대는 고려의 궁궐 터로, 소조 여래가 있는 장소가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-02-P-6',
      question: '하남의 대형 철조 여래로 알맞은 것은?',
      choices: [
        '관촉사 석조 미륵',
        '하사창동 철조 석가여래 좌상',
        '봉정사 극락전',
        '월정사 석탑'
      ],
      correctIndex: 1,
      whyPoints:
          '하사창동 = 철불.\n'
          '관촉사 = 석불.',
      why:
          '하사창동 철조 석가여래 좌상은 하남 지역에서 발견된 고려의 대형 철조 불상입니다.',
      wrongReasons: [
        '관촉사 석조 미륵은 논산의 대형 석조 불상입니다.',
        null,
        '봉정사 극락전은 안동의 고려 목조 건축물입니다.',
        '월정사 석탑은 평창의 8각 9층 석탑입니다.',
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-143-03-P-1',
      question: '맑은 비취색으로 11세기를 대표하는 자기는?',
      choices: [
        '분청사기',
        '상감 청자',
        '순청자',
        '백자'
      ],
      correctIndex: 2,
      whyPoints:
          '순청자 = 11세기 비색.\n'
          '상감 = 12세기 중엽.',
      why:
          '순청자는 별도의 상감 무늬보다 맑은 비취색과 단정한 형태가 특징인 고려 전기의 청자입니다.',
      wrongReasons: [
        '분청사기는 조선 전기에 발달한 도자기입니다.',
        '상감 청자는 표면에 무늬를 파고 다른 색 흙을 넣은 고려의 청자입니다.',
        null,
        '백자는 흰색을 기본으로 한 도자기로, 고려의 비취색 순청자와 다릅니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-03-P-2',
      question: '표면을 파고 다른 색 흙을 넣어 무늬를 낸 청자는?',
      choices: [
        '은입사 정병',
        '순청자',
        '나전칠기',
        '상감 청자'
      ],
      correctIndex: 3,
      whyPoints:
          '상감 = 12세기 중엽, 흙.\n'
          '나전 = 자개, 은입사 = 은실.',
      why:
          '상감 청자는 청자 표면을 파고 백토나 자토를 넣어 무늬를 표현한 고려의 대표 기법입니다.',
      wrongReasons: [
        '은입사 정병은 청동 표면에 은실을 넣은 금속 공예품입니다.',
        '순청자는 별도의 상감 무늬를 넣지 않은 청자입니다.',
        '나전칠기는 옻칠한 바탕에 자개를 붙이는 공예입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-03-P-3',
      question: '현존하는 세계에서 가장 오래된 금속 활자본은?',
      choices: [
        '직지심체요절',
        '상정고금예문',
        '초조대장경',
        '팔만대장경'
      ],
      correctIndex: 0,
      whyPoints:
          '직지 = 현존 최고 금속 활자본.\n'
          '상정고금예문 = 최초로 알려졌으나 소실.',
      why:
          '1377년 청주 흥덕사에서 찍었습니다.',
      wrongReasons: [
        null,
        '『상정고금예문』은 금속 활자로 인쇄되었다고 알려졌지만 현재 전하지 않습니다.',
        '초조대장경은 목판으로 조성된 대장경입니다.',
        '팔만대장경은 목판 대장경으로, 금속 활자본이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-03-P-4',
      question: '세계 최초 금속 활자본으로 알려졌으나 지금 전하지 않는 책은?',
      choices: [
        '직지심체요절',
        '상정고금예문',
        '삼국사기',
        '훈민정음'
      ],
      correctIndex: 1,
      whyPoints:
          '상정고금예문 = 최우, 소실.\n'
          '직지 = 현존.',
      why:
          '강화도의 최우 정권에서 찍었다는 기록이 남습니다.',
      wrongReasons: [
        '『직지심체요절』은 1377년 청주 흥덕사에서 인쇄된 현존 최고 금속 활자본입니다.',
        null,
        '『삼국사기』는 김부식이 편찬한 역사서입니다.',
        '『훈민정음』은 조선 세종 때 창제·반포된 문자와 해설서입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-03-P-5',
      question: '상감 기법의 설명으로 옳은 것은?',
      choices: [
        '은실을 청동에 박는다',
        '자개를 옻칠 위에 붙인다',
        '표면을 파고 다른 색 흙을 넣는다',
        '나무에 경전을 판다'
      ],
      correctIndex: 2,
      whyPoints:
          '상감 = 흙을 파고 메움.\n'
          '나전·은입사·목판과 다릅니다.',
      why:
          '상감은 도자기 표면을 파낸 뒤 다른 색 흙을 메우고 구워 무늬를 나타내는 기법입니다.',
      wrongReasons: [
        '은입사는 청동이나 금속 표면에 은실을 넣는 기법입니다.',
        '나전은 옻칠한 바탕에 자개를 붙이는 기법입니다.',
        null,
        '목판 인쇄는 나무판에 글자나 그림을 새기는 방식입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-143-03-P-6',
      question: '직지와 팔만대장경의 인쇄 방식으로 알맞은 짝은?',
      choices: [
        '둘 다 석판',
        '목판, 금속 활자',
        '둘 다 필사',
        '금속 활자, 목판'
      ],
      correctIndex: 3,
      whyPoints:
          '직지 = 금속 활자.\n'
          '팔만 = 목판 대장경.',
      why:
          '『직지』는 금속 활자로 인쇄했고, 팔만대장경은 목판으로 조성했습니다.',
      wrongReasons: [
        '두 자료 모두 석판으로 만든 것이 아닙니다.',
        '팔만대장경은 금속 활자가 아니라 목판 인쇄입니다.',
        '『직지』와 팔만대장경은 모두 필사본이 아닙니다.',
        null,
      ],
    ),
  ];
}




