import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 321 암기.
class HistoryMemoryH1321 {
  HistoryMemoryH1321._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-321-01' => _t01,
    'HST1-321-02' => _t02,
    'HST1-321-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '채응언=1910년대 국내 의병 ≠ 신돌석',
      '독립 의군부(1912)=임병찬, 복벽, 국권 반환 요구서',
      '대한 광복회(1915)=박상진·대구, 공화정, 친일파 처단',
    ],
    examples: [
      '복벽 ≠ 공화',
      '신민회 해체=105인 사건',
    ],
    mustRemember: [
      '[조심하기] 독립 의군부는 복벽주의입니다. 공화정이 아닙니다.',
      '[조심하기] 국권 반환 요구서는 독립 의군부입니다. 대한 광복회가 아닙니다.',
      '대한 광복회는 대구의 공화정 결사입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-321-01-M-1',
        question: '1910년대 국내에서 의병을 이어 간 의병장은?',
        choices: [
          '채응언',
          '신돌석',
          '이인영',
          '최익현',
        ],
        correctIndex: 0,
        whyPoints:
            '채응언=무단기 국내.\n'
            '신돌석=을사 평민.',
        why:
            '채응언은 1910년대까지 국내에서 활동한 의병장입니다. 신돌석의 을사 의병 활동과 구분해야 합니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '북간도=용정·명동, 서전서숙, 중광단(대종교)',
      '서간도=삼원보 신한민촌, 경학사, 신흥 강습소',
      '신한촌=연해주 ≠ 북간도',
    ],
    examples: [
      '중광단 ≠ 천도교',
      '신흥 강습소 ≠ 국내',
    ],
    mustRemember: [
      '서전서숙은 이상설, 명동 학교는 김약연입니다. 둘 다 북간도입니다.',
      '신흥 강습소는 서간도 삼원보입니다.',
      '[조심하기] 중광단은 대종교입니다. 천도교가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-321-02-M-1',
        question: '서전서숙과 명동 학교가 선 지역은?',
        choices: [
          '북간도',
          '서간도',
          '하와이',
          '멕시코',
        ],
        correctIndex: 0,
        whyPoints:
            '북간도=용정·명동.\n'
            '서간도=삼원보·신흥.',
        why:
            '서전서숙은 이상설, 명동 학교는 김약연입니다. 둘 다 두만강 너머입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '신한촌·권업회·대한 광복군 정부=연해주',
      '대한인 국민회=미주 ≠ 광복군 정부',
      '2·8 선언(도쿄) → 3·1, 파리 대표=김규식',
    ],
    examples: [
      '숭무 학교=멕시코, 국민군단=하와이',
      '민족 자결≠승전국 식민지 즉시 적용',
    ],
    mustRemember: [
      '[조심하기] 신한촌은 연해주입니다. 북간도가 아닙니다.',
      '[조심하기] 대한인 국민회는 미주입니다. 대한 광복군 정부가 아닙니다.',
      '[조심하기] 파리 강화 회의 대표는 김규식입니다. 김구가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-321-03-M-1',
        question: '블라디보스토크에 선 한인 집단 거주지는?',
        choices: [
          '신한촌',
          '용정촌',
          '명동촌',
          '삼원보',
        ],
        correctIndex: 0,
        whyPoints:
            '신한촌=연해주 1911.\n'
            '용정·명동=북간도.',
        why:
            '권업회가 동포 사회를 이끈 촌입니다.',
      ),
    ],
  );
}
