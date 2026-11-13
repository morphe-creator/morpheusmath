import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 121 암기.
class HistoryMemoryH1121 {
  HistoryMemoryH1121._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-121-01' => _t01,
    'HST1-121-02' => _t02,
    'HST1-121-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '태학 = 고구려, 국학 = 신라, 주자감 = 발해',
      '독서삼품과 = 원성왕, 이두 = 설총',
      '최치원 = 빈공과·시무책·난랑비서',
    ],
    examples: [
      '오경박사 = 백제',
      '경당 = 한학+무예',
    ],
    mustRemember: [
      '발해의 유학 기관은 주자감입니다. 국학은 신라입니다.',
      '[조심하기] 독서삼품과는 원성왕 때입니다. 골품을 없앤 과거가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-121-01-M-1',
        question: '소수림왕이 귀족 자제를 가르치려고 둔 학교는?',
        choices: [
          '태학',
          '국학',
          '주자감',
          '성균관',
        ],
        correctIndex: 0,
        whyPoints:
            '태학 = 고구려 소수림왕.\n'
            '국학은 신라, 주자감은 발해입니다.',
        why:
            '고구려는 태학을 나라의 학교로 둡니다. 신라는 국학, 발해는 주자감입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '고구려 = 전진 순도, 백제 = 동진 마라난타',
      '신라 공인 = 법흥·이차돈',
      '원효 = 화쟁·일심, 의상 = 화엄·부석사, 혜초 = 왕오천축국전',
    ],
    examples: [
      '미륵 신앙 ↔ 화랑',
      '선종 ↔ 호족',
    ],
    mustRemember: [
      '[조심하기] 소수림왕의 불교는 전진에서 들어옵니다. 동진이 아닙니다.',
      '원효는 화쟁과 일심으로 대중화하고, 의상은 화엄으로 부석사를 엽니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-121-02-M-1',
        question: '소수림왕이 불교를 받아들인 나라는?',
        choices: [
          '동진',
          '전진',
          '당',
          '왜',
        ],
        correctIndex: 1,
        whyPoints:
            '전진 = 북쪽.\n'
            '동진은 백제의 길입니다.',
        why:
            '고구려는 전진의 순도, 백제는 동진의 마라난타입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '사신도 = 고구려, 금동 대향로 = 백제',
      '풍류 = 난랑비서, 유·불·선',
      '도선 = 풍수지리, 신라 말 호족',
    ],
    examples: [
      '산수무늬 벽돌 = 신선',
      '명당 = 호족의 근거지',
    ],
    mustRemember: [
      '금동 대향로에는 도교와 불교, 음양오행이 함께 나타납니다.',
      '풍수지리설을 신라에 전한 승려는 도선입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-121-03-M-1',
        question: '고구려 고분 벽화에 동서남북의 신을 그린 그림은?',
        choices: [
          '사신도',
          '산수무늬 벽돌',
          '몽유도원도',
          '고사관수도',
        ],
        correctIndex: 0,
        whyPoints:
            '사신도 = 고구려.',
        why:
            '청룡·백호·주작·현무가 사방을 지킵니다. 산수무늬 벽돌은 백제의 신선입니다.',
      ),
    ],
  );
}
