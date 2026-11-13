import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 131 암기.
class HistoryMemoryH1131 {
  HistoryMemoryH1131._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-131-01' => _t01,
    'HST1-131-02' => _t02,
    'HST1-131-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '견훤 = 후백제 900, 궁예 = 후고구려 901',
      '918 고려·천수·송악, 신라 우호·후백제 대립',
      '공산 패 · 고창 승, 935 경순 · 936 통일',
    ],
    examples: [
      '호족 = 성주·장군, 6두품 = 골품 비판',
      '발해 유민 = 대광현, 거란 926',
    ],
    mustRemember: [
      '[조심하기] 미륵을 자처한 사람은 궁예입니다. 왕건이 아닙니다.',
      '[조심하기] 견훤을 내쫓은 아들은 신검입니다. 금강이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-131-01-M-1',
        question: '900년 완산주에 후백제를 세운 인물은?',
        choices: [
          '견훤',
          '궁예',
          '왕건',
          '신검',
        ],
        correctIndex: 0,
        whyPoints:
            '견훤 = 후백제, 완산주(전주).\n'
            '궁예 = 후고구려.',
        why:
            '견훤은 전라도를 바탕으로 후백제를 엽니다. 궁예는 송악에서 후고구려를 엽니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '포섭 = 혼인·사성·역분전, 견제 = 사심관·기인',
      '노비안검·과거·공복 = 광종, 쌍기 = 과거',
      '시무 28조 = 최승로, 12목 = 성종',
    ],
    examples: [
      '훈요 10조 = 거란 배척, 서경, 연등·팔관',
      '광덕·준풍, 황도',
    ],
    mustRemember: [
      '시무 28조는 최승로입니다. 쌍기는 과거제를 건의했습니다.',
      '성종은 연등회·팔관회를 키운 것이 아니라 줄입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-131-02-M-1',
        question: '태조가 호족을 견제하려고 둔 두 제도는?',
        choices: [
          '사심관과 기인',
          '노비안검과 공복',
          '12목과 과거제',
          '2군과 6위',
        ],
        correctIndex: 0,
        whyPoints:
            '사심관 = 출신 지역 감독.\n'
            '기인 = 자제를 개경에 둠.',
        why:
            '안는 손은 혼인·사성이고, 묶는 손은 사심관·기인입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '2성 6부, 중추원 = 왕명·기밀, 삼사 = 회계',
      '5도 안찰사 · 양계 병마사, 주현군 = 5도 · 주진군 = 양계',
      '음서 = 5품 이상, 국자감 = 개경',
    ],
    examples: [
      '대간 = 낭사 + 어사대',
      '도병마사 = 대외, 식목도감 = 대내',
    ],
    mustRemember: [
      '고려의 뼈대는 2성 6부입니다. 당의 3성 6부를 그대로 쓰지 않습니다.',
      '고려의 삼사는 회계입니다. 조선의 삼사(언론)와 일이 다릅니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-131-03-M-1',
        question: '고려 중앙 관제의 뼈대와 최고 관청의 장관으로 알맞은 것은?',
        choices: [
          '2성 6부, 문하시중',
          '3성 6부, 상대등',
          '집사부, 시중',
          '정당성, 대내상',
        ],
        correctIndex: 0,
        whyPoints:
            '2성 6부 = 중서문하성 + 상서성.\n'
            '문하시중 = 중서문하성 장관.',
        why:
            '당·발해의 3성 6부와 이름이 비슷해도, 고려의 실제 뼈대는 둘입니다.',
      ),
    ],
  );
}
