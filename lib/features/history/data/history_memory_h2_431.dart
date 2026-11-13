import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 431 암기.
class HistoryMemoryH2431 {
  HistoryMemoryH2431._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-431-01' => _t01,
    'HST2-431-02' => _t02,
    'HST2-431-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '삼강행실도 = 세종, 국조오례의 = 성종',
      '경국대전 = 법전, 조선왕조실록 = 왕의 통치 기록',
      '혼일강리역대국도지도 = 태종, 세계 지도',
    ],
    examples: [
      '사림: 소학, 주자가례, 가묘, 족보, 향약',
      '동국여지승람 = 지방 지리서',
    ],
    mustRemember: [
      '왕의 일을 날짜별로 남긴 책은 조선왕조실록입니다. 경국대전은 법전입니다.',
      '삼강행실도는 세종, 세계 지도는 태종의 일입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-431-01-M-1',
        question: '조선 건국 직후 정도전이 나라 운영의 기본 방향을 정리한 책은?',
        choices: [
          '『경국대전』',
          '『조선경국전』',
          '『속대전』',
          '『대전회통』',
        ],
        correctIndex: 1,
        whyPoints:
            '정도전 = 『조선경국전』.\n'
            '『경국대전』 = 성종 때 완성.',
        why:
            '정도전은 조선 건국 직후 『조선경국전』을 써서 재상 중심의 통치 질서와 나라 운영의 기본 방향을 밝혔습니다. 『경국대전』은 성종 때 완성된 법전이고, 『속대전』과 『대전회통』은 후대에 보완된 법전입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-431-01-M-2',
        question: '세종 때 우리 풍토에 맞는 농사법을 정리한 책은?',
        choices: [
          '『농사직설』',
          '『향약집성방』',
          '『동의보감』',
          '『칠정산』',
        ],
        correctIndex: 0,
        whyPoints:
            '『농사직설』 = 우리 농법.',
        why:
            '농부들의 경험을 모아 정리했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-431-01-M-3',
        question: '성종 때 완성된 조선의 기본 법전은?',
        choices: [
          '『대전회통』',
          '『조선경국전』',
          '『경국대전』',
          '『속대전』',
        ],
        correctIndex: 2,
        whyPoints:
            '『경국대전』 = 성종 완성.',
        why:
            '세조 때 편찬을 시작해 성종 때 반포했습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '훈민정음 1446, 용비어천가 = 왕실의 권위',
      '칠정산 = 한양 기준 역법, 측우기 = 강우량',
      '향약집성방 = 국산 약재, 의방유취 = 의학 백과',
    ],
    examples: [
      '간의·혼천의, 앙부일구·자격루',
      '계미자(태종), 갑인자(세종)',
    ],
    mustRemember: [
      '의학을 집대성한 백과사전은 『의방유취』입니다. 『향약집성방』은 국산 약재를 모은 책입니다.',
      '『칠정산』은 한양을 기준으로 만든 역법서입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-431-02-M-1',
        question: '훈민정음이라는 이름의 뜻으로 알맞은 것은?',
        choices: [
          '왕실의 덕을 기리는 노래',
          '나라를 지키는 병법',
          '농사를 돕는 책',
          '백성을 가르치는 바른 소리',
        ],
        correctIndex: 3,
        whyPoints:
            '훈민정음 = 백성을 가르치는 바른 소리.\n'
            '까닭 = 한자를 모르는 백성을 위해서.',
        why:
            '세종은 어려운 한자를 모르는 백성이 자기 뜻을 글로 적지 못하는 것을 안타깝게 여겨 훈민정음을 만들었습니다. 훈민정음은 백성을 가르치는 바른 소리라는 뜻입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-431-02-M-2',
        question: '세종 때 장영실 등이 만든 비의 양을 재는 기구는?',
        choices: [
          '혼천의',
          '측우기',
          '자격루',
          '앙부일구',
        ],
        correctIndex: 1,
        whyPoints:
            '측우기 = 강우량 측정.',
        why:
            '자격루는 물시계, 앙부일구는 해시계입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-431-02-M-3',
        question: '세종 때 한양을 기준으로 만든 역법서는?',
        choices: [
          '『농사직설』',
          '『칠정산』',
          '『삼강행실도』',
          '『의방유취』',
        ],
        correctIndex: 1,
        whyPoints:
            '『칠정산』 = 우리 역법.',
        why:
            '중국과 아라비아의 역법을 참고해 한양 기준으로 계산했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '동문선 = 서거정, 금오신화 = 김시습, 관동별곡 = 정철',
      '분청사기 = 조선 초, 백자 = 16세기 이후',
      '몽유도원도 = 안견',
    ],
    examples: [
      '사군자 = 매난국죽',
      '소쇄원, 청암정',
    ],
    mustRemember: [
      '16세기 이후 선비가 즐긴 자기는 백자입니다. 분청사기는 조선 초에 유행했습니다.',
      '『금오신화』는 김시습의 한문 소설집이고, 「몽유도원도」는 안견의 그림입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-431-03-M-1',
        question: '성종 때 성현 등이 궁중 음악을 정리해 펴낸 책은?',
        choices: [
          '『동국통감』',
          '『농사직설』',
          '『악학궤범』',
          '『향약집성방』',
        ],
        correctIndex: 2,
        whyPoints:
            '『악학궤범』 = 성종 때 음악서.\n'
            '『동국통감』 = 역사서.',
        why:
            '성종 때 성현 등이 궁중 음악의 이론과 악기, 악보를 모아 『악학궤범』을 펴냈습니다. 『동국통감』은 역사서, 『농사직설』은 농서, 『향약집성방』은 의학서입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-431-03-M-2',
        question: '조선 전기 15세기에 유행한 도자기는?',
        choices: [
          '순수 청자',
          '분청사기',
          '청화 백자',
          '상감 청자',
        ],
        correctIndex: 1,
        whyPoints:
            '15세기 = 분청사기, 16세기 = 순백자.',
        why:
            '소박하고 자유로운 무늬가 특징입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-431-03-M-3',
        question: '안견이 안평 대군의 꿈 이야기를 듣고 그린 그림은?',
        choices: [
          '「몽유도원도」',
          '「씨름」',
          '「세한도」',
          '「인왕제색도」',
        ],
        correctIndex: 0,
        whyPoints:
            '「몽유도원도」 = 안견.',
        why:
            '「인왕제색도」는 조선 후기 정선의 진경산수화입니다.',
      ),
    ],
  );
}
