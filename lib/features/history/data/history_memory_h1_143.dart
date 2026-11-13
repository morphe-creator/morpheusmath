import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 143 암기.
class HistoryMemoryH1143 {
  HistoryMemoryH1143._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-143-01' => _t01,
    'HST1-143-02' => _t02,
    'HST1-143-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '봉정사 극락전 = 대표 목조',
      '주심포 = 기둥 위 공포, 배흘림 = 불룩한 기둥',
      '월정사 = 송, 경천사 = 원',
    ],
    examples: [
      '부석사 무량수전, 수덕사 대웅전',
      '만월대 = 층단 궁터',
    ],
    mustRemember: [
      '[조심하기] 경천사지 10층 석탑은 원이지 송이 아닙니다.',
      '대표 목조 법당은 봉정사 극락전입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-143-01-M-1',
        question: '현존하는 대표적 고려 목조 건축은?',
        choices: [
          '안동 봉정사 극락전',
          '개성 경천사지 10층 석탑',
          '평창 월정사 8각 9층 석탑',
          '논산 관촉사 석조 미륵',
        ],
        correctIndex: 0,
        whyPoints:
            '봉정사 = 목조 법당.\n'
            '경천사·월정사 = 석탑.',
        why:
            '부석사 무량수전, 수덕사 대웅전도 같은 줄의 법당입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '관촉사 = 대형 석불, 하사창동 = 철불',
      '나전 = 자개, 은입사 = 은실',
      '불화 = 금·은가루',
    ],
    examples: [
      '부석사 소조 = 신라 양식 계승',
      '포류 수금문 정병',
    ],
    mustRemember: [
      '[조심하기] 나전칠기는 자개 공예입니다. 청자가 아닙니다.',
      '[조심하기] 관촉사 미륵은 석불입니다. 목조 법당이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-143-02-M-1',
        question: '논산의 대형 석조 미륵보살 입상이 있는 절은?',
        choices: [
          '관촉사',
          '봉정사',
          '월정사',
          '경천사',
        ],
        correctIndex: 0,
        whyPoints:
            '관촉사 = 석불.\n'
            '봉정사 = 목조 법당.',
        why:
            '키가 큰 지방의 미륵입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '순청자 = 11세기, 상감 = 12세기 중엽',
      '상정고금예문 = 최초(소실), 직지 = 현존 최고',
      '상감 = 파고 다른 흙을 넣음',
    ],
    examples: [
      '직지 = 1377 청주 흥덕사',
      '분청 = 고려 말~조선 초',
    ],
    mustRemember: [
      '[조심하기] 현존하는 가장 오래된 금속 활자본은 직지입니다. 상정고금예문이 아닙니다.',
      '[조심하기] 상감 청자는 12세기 중엽입니다. 11세기 순청자가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-143-03-M-1',
        question: '맑은 비취색으로 11세기를 대표하는 자기는?',
        choices: [
          '순청자',
          '상감 청자',
          '분청사기',
          '백자',
        ],
        correctIndex: 0,
        whyPoints:
            '순청자 = 11세기 비색.\n'
            '상감 = 12세기 중엽.',
        why:
            '무늬보다 빛깔과 선이 먼저인 그릇입니다.',
      ),
    ],
  );
}
