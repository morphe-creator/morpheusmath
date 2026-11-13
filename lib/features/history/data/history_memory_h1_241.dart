import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 241 암기.
class HistoryMemoryH1241 {
  HistoryMemoryH1241._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-241-01' => _t01,
    'HST1-241-02' => _t02,
    'HST1-241-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '러일 전쟁(1904) → 포츠머스(1905. 9)',
      '가쓰라·태프트=미·일(필리핀↔한국)',
      '제2차 영일 동맹=영이 한국 지배 인정',
    ],
    examples: [
      '기습=제물포·뤼순',
      '가쓰라·태프트 ≠ 영국',
    ],
    mustRemember: [
      '[조심하기] 가쓰라·태프트 밀약은 미국입니다. 영국이 아닙니다.',
      '[조심하기] 포츠머스는 러·일의 강화입니다. 을사늑약이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-241-01-M-1',
        question: '러일 전쟁의 배경으로 알맞은 것은?',
        choices: [
          '삼국 간섭 이후 러시아와 일본의 한반도 대립',
          '거문도 사건',
          '갑신정변',
          '병인양요',
        ],
        correctIndex: 0,
        whyPoints:
            '삼국 간섭 후 대립.\n'
            '중립 선언.',
        why:
            '삼국 간섭 이후 러시아와 일본의 한반도·만주 지배 경쟁이 심해지면서 러일전쟁으로 이어졌습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '한일 의정서(1904. 2)=군사 기지',
      '1차 협약=메가타(재정)·스티븐스(외교)',
      '을사늑약(1905. 11)=외교권+통감부 ≠ 총독부',
    ],
    examples: [
      '을사 5적, 위임·비준 없음 → 무효',
      '초대 통감=이토 히로부미',
    ],
    mustRemember: [
      '[조심하기] 을사늑약 뒤의 기구는 통감부입니다. 조선 총독부가 아닙니다.',
      '메가타는 재정, 스티븐스는 외교입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-241-02-M-1',
        question: '한일 의정서(1904)의 내용으로 옳은 것은?',
        choices: [
          '일본이 대한 제국 안의 군사 기지를 임의로 쓰게 하였다',
          '외교권을 박탈하였다',
          '조선 총독부를 설치하였다',
          '군대를 해산하였다',
        ],
        correctIndex: 0,
        whyPoints:
            '의정서=군사 기지.\n'
            '외교권=을사.',
        why:
            '전쟁 수행을 핑계로 땅을 기지로 쓰겠다는 글입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '시일야방성대곡=장지연, 자결=민영환',
      '헤이그(1907)→고종 퇴위→정미 7조약·군대 해산',
      '병합(1910)=조선 총독부 ≠ 통감부',
    ],
    examples: [
      '헤이그=이준·이상설·이위종',
      '해산 군인→정미의병',
    ],
    mustRemember: [
      '[조심하기] 시일야방성대곡은 장지연입니다. 민영환이 아닙니다.',
      '[조심하기] 병합 뒤의 기구는 조선 총독부입니다. 통감부가 아닙니다.',
      '[조심하기] 군대 해산 후 합류는 정미의병입니다. 을미의병이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-241-03-M-1',
        question: '『황성신문』에 「시일야방성대곡」을 쓴 사람은?',
        choices: [
          '장지연',
          '민영환',
          '이준',
          '이완용',
        ],
        correctIndex: 0,
        whyPoints:
            '장지연=논설.\n'
            '민영환=자결.',
        why:
            '통곡의 글은 장지연입니다. 민영환은 목숨을 던졌습니다.',
      ),
    ],
  );
}
