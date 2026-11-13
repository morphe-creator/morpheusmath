import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 233 암기.
class HistoryMemoryH1233 {
  HistoryMemoryH1233._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-233-01' => _t01,
    'HST1-233-02' => _t02,
    'HST1-233-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '아관파천 후 서재필 → 독립신문(1896) → 독립 협회',
      '독립문=영은문 자리 근처, 모화관→독립관',
      '독립신문 ≠ 한성순보',
    ],
    examples: [
      '한글판+영문판',
      '지식인·학생·농민·노동자',
    ],
    mustRemember: [
      '[조심하기] 독립신문은 민간 신문입니다. 한성순보가 아닙니다.',
      '독립문은 청의 사신을 맞던 자리의 자주입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-233-01-M-1',
        question: '독립 협회가 창립된 배경으로 알맞은 것은?',
        choices: [
          '아관파천 이후 러시아의 영향과 열강의 이권 침탈이 커져서',
          '병인양요 직후라서',
          '강화도 조약 이전이어서',
          '임오군란 직후라서',
        ],
        correctIndex: 0,
        whyPoints:
            '아관파천 후.\n'
            '러시아 영향.',
        why:
            '아관파천 이후 러시아의 군사·재정 고문과 이권 요구가 늘어나 독립협회가 비판에 나섰습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '만민 공동회 = 러시아 이권 규탄 (자주 국권)',
      '관민 공동회 = 헌의 6조 (자강 개혁)',
      '절영도 철회 · 한·러 은행 폐쇄 · 고문 철수',
    ],
    examples: [
      '자유 민권 = 신체·재산·언론·집회·참정',
      '한·러 은행은 폐쇄이지 설립이 아님',
    ],
    mustRemember: [
      '[조심하기] 헌의 6조는 관민 공동회입니다. 만민 공동회가 아닙니다.',
      '만민 공동회는 러시아를 규탄한 자주 국권 집회입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-233-02-M-1',
        question: '만민 공동회의 성격으로 옳은 것은?',
        choices: [
          '러시아의 간섭과 이권 요구를 규탄한 민중 집회이다',
          '헌의 6조를 결의한 관민 회의이다',
          '황국 협회가 연 집회이다',
          '청의 사신을 맞이한 모임이다',
        ],
        correctIndex: 0,
        whyPoints:
            '만민=자주 국권.\n'
            '헌의 6조=관민.',
        why:
            '만민 공동회는 민중 집회로 러시아의 내정 간섭과 이권 요구를 비판했습니다. 헌의 6조는 관민 공동회의 결의입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '관민 공동회 → 헌의 6조 → 중추원 25+25',
      '지향=입헌 군주 ≠ 공화정(모함)',
      '해산=황국 협회(보부상), 한계=대러만 배척',
    ],
    examples: [
      '헌의 6조=이권 날인·재정 공개·인권·과반 임명',
      '미·영·일에 우호 = 한계',
    ],
    mustRemember: [
      '[조심하기] 지향은 입헌 군주제입니다. 공화정이 아닙니다.',
      '[조심하기] 한계는 러시아만 겨눈 배척입니다. 러시아에 우호적인 것이 아닙니다.',
      '중추원은 황제 임명 25인과 협회 선출 25인입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-233-03-M-1',
        question: '헌의 6조가 결의된 자리는?',
        choices: [
          '관민 공동회',
          '만민 공동회',
          '우정총국 축하연',
          '종묘의 홍범 14조',
        ],
        correctIndex: 0,
        whyPoints:
            '관민=대신+민.\n'
            '만민=러시아 규탄.',
        why:
            '관민 공동회에는 정부 대신과 독립협회 회원이 함께 참여하여 헌의 6조를 결의했습니다.',
      ),
    ],
  );
}
