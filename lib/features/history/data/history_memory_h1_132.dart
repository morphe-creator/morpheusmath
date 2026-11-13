import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 132 암기.
class HistoryMemoryH1132 {
  HistoryMemoryH1132._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-132-01' => _t01,
    'HST1-132-02' => _t02,
    'HST1-132-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '해동천하 = 왕을 천자로, 견제 = 거란, 우호 = 송',
      '1차 서희·소손녕·강동 6주',
      '2차 강조(구실)·현종 나주·양규(퇴로)',
    ],
    examples: [
      '발해 멸망 = 거란 926',
      '벽란도 = 예성강, 코리아',
    ],
    mustRemember: [
      '[조심하기] 서희가 외교로 얻은 땅은 강동 6주입니다. 동북 9성이 아닙니다.',
      '2차 때 현종은 나주로 피란합니다. 강조는 구실, 양규는 퇴로입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-132-01-M-1',
        question: '고려 지배층이 자기 왕을 천자로 여긴 관념은?',
        choices: [
          '해동천하',
          '사대',
          '나당 동맹',
          '골품',
        ],
        correctIndex: 0,
        whyPoints:
            '해동천하 = 고려 왕 = 천자.\n'
            '중국 중심의 세계와 구분.',
        why:
            '안에서는 황제의 옷과 말을 쓰고, 밖에서는 실리를 챙깁니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '3차 = 소배압 · 강감찬 · 귀주 1019',
      '나성 = 개경, 천리장성 = 압록강~도련포',
      '각장 = 국경 시장, 초조대장경',
    ],
    examples: [
      '1차 서희, 2차 양규, 3차 강감찬',
      '고구려 천리장성 ≠ 고려 천리장성',
    ],
    mustRemember: [
      '나성은 개경의 외성입니다. 국경에 쌓은 것은 천리장성입니다.',
      '귀주 대첩은 강감찬, 1019년입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-132-02-M-1',
        question: '거란 3차 침입 때 귀주에서 크게 이긴 인물은?',
        choices: [
          '강감찬',
          '서희',
          '양규',
          '윤관',
        ],
        correctIndex: 0,
        whyPoints:
            '3차 = 강감찬, 귀주 1019.\n'
            '1차 서희, 2차 양규.',
        why:
            '소배압의 10만 대군을 귀주에서 꺾습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '별무반 = 윤관, 숙종 건의 · 예종 정벌',
      '동북 9성 = 쌓았다가 반환, 강동 6주 ≠ 동북 9성',
      '금 사대 = 인종 · 이자겸 1126',
    ],
    examples: [
      '신기·신보·항마, 보주 = 압록강 요지',
      '형제(예종 거부) → 군신(인종 수용)',
    ],
    mustRemember: [
      '별무반을 이끌고 여진을 친 왕은 예종입니다. 숙종은 편성을 허락한 왕입니다.',
      '[조심하기] 금의 사대를 수용한 사람은 이자겸입니다. 김부식이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-132-03-M-1',
        question: '숙종 때 윤관이 여진의 기병에 맞서자고 편성한 부대는?',
        choices: [
          '별무반',
          '광군',
          '삼별초',
          '2군 6위',
        ],
        correctIndex: 0,
        whyPoints:
            '별무반 = 윤관, 여진.\n'
            '광군 = 거란 대비.',
        why:
            '신기군·신보군·항마군입니다.',
      ),
    ],
  );
}
