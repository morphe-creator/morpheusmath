import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 153 암기.
class HistoryMemoryH1153 {
  HistoryMemoryH1153._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-153-01' => _t01,
    'HST1-153-02' => _t02,
    'HST1-153-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '사대 = 명, 교린 = 여진·일본',
      '여진 회유 = 무역소, 일본 회유 = 3포',
      '4군 = 최윤덕, 6진 = 김종서',
    ],
    examples: [
      '조공 = 공무역, 책봉 = 형식적 인정',
      '3포 = 부산포·제포·염포',
    ],
    mustRemember: [
      '[조심하기] 일본 회유는 3포입니다. 무역소가 아닙니다.',
      '[조심하기] 사대는 예속이 아닙니다. 실리와 왕권을 위한 외교입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-153-01-M-1',
        question: '사대와 교린의 짝으로 옳은 것은?',
        choices: [
          '사대는 명, 교린은 여진·일본',
          '사대는 일본, 교린은 명',
          '둘 다 여진만의 정책이다',
          '둘 다 청과의 군신 관계이다',
        ],
        correctIndex: 0,
        whyPoints:
            '사대 = 명.\n'
            '교린 = 여진·일본.',
        why:
            '예속 관계가 아니라 독립을 인정한 자리의 외교입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1592 임진, 선조 의주 피란',
      '수군 = 이순신, 행주 = 권율, 진주 = 김시민',
      '훈련도감·속오법 = 휴전 중, 정유 = 1597',
    ],
    examples: [
      '비변사 = 3포 왜란·을묘왜변',
      '왜란 후 명 약화 → 후금',
    ],
    mustRemember: [
      '[조심하기] 임진왜란 때 피란한 왕은 선조입니다. 인조가 아닙니다.',
      '훈련도감은 휴전 중에 엽니다. 전쟁 전의 비변사와 다릅니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-153-02-M-1',
        question: '임진왜란 때 한성이 함락되자 의주까지 피란한 왕은?',
        choices: [
          '선조',
          '인조',
          '광해군',
          '세종',
        ],
        correctIndex: 0,
        whyPoints:
            '선조 = 의주.\n'
            '인조는 병자 때 남한산성입니다.',
        why:
            '세자 광해군을 남겨 분조를 두고 명에 원군을 청합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '광해군 = 중립 · 강홍립 · 동의보감',
      '정묘 = 강화도 · 형제, 병자 = 남한산성 · 군신',
      '인조반정 = 서인 · 친명 배금',
    ],
    examples: [
      '주전 = 김상헌, 주화 = 최명길',
      '정봉수·이립 = 정묘 의병',
    ],
    mustRemember: [
      '정묘는 형제 관계, 병자는 군신 관계입니다.',
      '병자 때 인조는 남한산성입니다. 의주는 선조의 임진 피란입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-153-03-M-1',
        question: '광해군 때 허준이 편찬한 의학서는?',
        choices: [
          '『동의보감』',
          '『동의수세보원』',
          '『목민심서』',
          '『북학의』',
        ],
        correctIndex: 0,
        whyPoints:
            '동의보감 = 허준, 광해군.\n'
            '목민심서는 정약용입니다.',
        why:
            '양전과 호적, 대동법과 함께 전후를 수습한 손입니다.',
      ),
    ],
  );
}
