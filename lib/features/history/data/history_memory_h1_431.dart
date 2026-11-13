import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 431 암기.
class HistoryMemoryH1431 {
  HistoryMemoryH1431._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-431-01' => _t01,
    'HST1-431-02' => _t02,
    'HST1-431-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '애치슨 1950. 1. =한국·타이완 제외',
      '소련=승인·무기 / 중국=미 개입 시 참전',
      '남침 주체=북한',
    ],
    examples: [
      '미·소 철수 ≠ 지원 중단',
      '병력 증가 아님',
      '트루먼 독트린 ≠ 애치슨',
    ],
    mustRemember: [
      '애치슨 선언은 한국을 방위선에서 뺐습니다.',
      '남침 계획을 승인한 쪽은 소련입니다.',
      '기습 남침의 주체는 북한입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-431-01-M-1',
        question: '한국과 타이완을 극동 방위선에서 제외한 발표는?',
        choices: [
          '애치슨 선언',
          '트루먼 독트린',
          '카이로 선언',
          '정읍 발언',
        ],
        correctIndex: 0,
        whyPoints:
            '애치슨 1950. 1.\n'
            '한국·타이완 제외.',
        why:
            '북쪽의 계산이 빨라지는 배경의 하나입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '6. 25 남침 → 서울·낙동강 → UN → 인천 9. 15. → 압록강',
      '중공군 10월 → 흥남 → 1·4 후퇴 → 38 부근 교착',
      '정전 1953. 7. 27. → 한미 방위 10월',
    ],
    examples: [
      '중국군 ≠ 소련군',
      '인천 ≠ 1·4 후퇴',
      '정전 ≠ 평화 조약 / ≠ 한미 방위',
    ],
    mustRemember: [
      '인천 상륙은 1950년 9월 15일입니다.',
      '서울을 다시 빼앗긴 개입은 중국군입니다.',
      '[조심하기] 정전 협정은 1953년 7월 27일입니다. 평화 조약이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-431-02-M-1',
        question: '국군과 유엔군이 전선을 뒤집은 작전은?',
        choices: [
          '인천 상륙 작전',
          '봉오동 전투',
          '1·4 후퇴',
          '여순 10·19',
        ],
        correctIndex: 0,
        whyPoints:
            '인천 1950. 9. 15.\n'
            '서울 수복 9. 28.',
        why:
            '낙동강까지 밀렸던 전선이 인천 상륙 작전으로 역전되었습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '사상·이산·고아 / 산업 파괴',
      '분단 고착·독재 강화 / 한미 방위 1953. 10.',
      '일본 특수 ≠ 중국 / 정전 ≠ 평화 조약',
    ],
    examples: [
      '농지 개혁 중단=앞 장 한계',
      '삼백·발췌=다음 장',
      '남북 협상=전쟁 전',
    ],
    mustRemember: [
      '전쟁은 분단을 고착시켰습니다.',
      '전쟁 특수로 경기를 회복한 쪽은 일본입니다.',
      '[조심하기] 정전 협정은 완전한 종전이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-431-03-M-1',
        question: '6·25 전쟁의 인적 피해로 알맞은 것은?',
        choices: [
          '수많은 사상자와 이산가족이 발생하였다',
          '사상자가 전혀 없었다',
          '인구가 두 배로 늘었다',
          '통신사만 피해를 입었다',
        ],
        correctIndex: 0,
        whyPoints:
            '수백만 사상·이산.\n'
            '군인만의 전쟁이 아님.',
        why:
            '전쟁으로 가족과 생활 터전이 파괴되고 이산가족이 발생했습니다.',
      ),
    ],
  );
}
