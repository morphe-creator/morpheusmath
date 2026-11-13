import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 154 암기.
class HistoryMemoryH1154 {
  HistoryMemoryH1154._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-154-01' => _t01,
    'HST1-154-02' => _t02,
    'HST1-154-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '북벌 = 효종 · 서인 · 정벌',
      '북학 = 18세기 · 실학자 · 청 문물',
      '화이론 동요 = 명 쇠퇴 · 청 성장',
    ],
    examples: [
      '연행사 = 청 연경의 길',
      '송시열 · 송준길 · 이완 = 북벌',
    ],
    mustRemember: [
      '[조심하기] 북벌이 가장 활발한 왕은 효종입니다. 숙종이 아닙니다.',
      '[조심하기] 북학은 청을 배우는 길입니다. 청을 치는 북벌이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-154-01-M-1',
        question: '북벌 운동이 가장 활발했던 왕은?',
        choices: [
          '효종',
          '숙종',
          '인조',
          '정조',
        ],
        correctIndex: 0,
        whyPoints:
            '북벌 = 효종.\n'
            '숙종이 아닙니다.',
        why:
            '송시열·송준길·이완 등 서인을 가까이 두고 군대와 성곽을 고칩니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '절대화 = 서인 · 송시열 · 주자',
      '사문난적 = 윤휴(남인) · 박세당(소론)',
      '호론 = 다르다, 낙론 = 같다 → 북학',
      '정제두 = 강화학파 · 양명학',
    ],
    examples: [
      '지행합일 · 치양지 · 심즉리',
      '양명학 ≠ 인내천',
    ],
    mustRemember: [
      '호론은 본성이 다르다, 낙론은 같습니다. 낙론이 북학의 흙이 됩니다.',
      '양명학을 체계화한 이는 정제두입니다. 인내천은 동학의 말입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-154-02-M-1',
        question: '주자 중심의 성리학을 절대화한 서인의 대표 인물은?',
        choices: [
          '송시열',
          '정제두',
          '윤휴',
          '박지원',
        ],
        correctIndex: 0,
        whyPoints:
            '송시열 = 주자 절대화.\n'
            '정제두 = 양명학.',
        why:
            '인조반정 뒤 서인이 의리 명분을 세운 자리입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '균전 = 유형원, 한전 = 이익, 여전 = 정약용',
      '박지원 = 열하일기 ≠ 박제가 = 북학의',
      '유득공 = 발해고 · 남북국',
      '정상기 = 동국지도 · 100리, 김정호 = 대동여지도',
    ],
    examples: [
      '홍대용 = 지전설, 유수원 = 직업적 평등',
      '지봉유설 = 민간 ≠ 동국문헌비고 = 국가',
    ],
    mustRemember: [
      '『열하일기』는 박지원입니다. 『북학의』는 박제가입니다.',
      '[조심하기] 100리 척은 정상기의 「동국지도」입니다. 「대동여지도」가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-154-03-M-1',
        question: '『반계수록』을 쓰고 균전론을 주장한 학자는?',
        choices: [
          '유형원',
          '이익',
          '정약용',
          '박제가',
        ],
        correctIndex: 0,
        whyPoints:
            '유형원 = 균전, 신분별 차등.\n'
            '이익 = 한전, 영업전.',
        why:
            '농업 중심 개혁론의 선구입니다.',
      ),
    ],
  );
}
