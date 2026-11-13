import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 452 암기.
class HistoryMemoryH1452 {
  HistoryMemoryH1452._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-452-01' => _t01,
    'HST1-452-02' => _t02,
    'HST1-452-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '도시화=빈민촌·주택난 / 농촌=일손 부족',
      '1971 광주 대단지=경기 광주(성남)',
      '1970 새마을=근면·자조·협동',
    ],
    examples: [
      '대단지 ≠ 5·18',
      '새마을 ≠ 7·4 원칙',
      '새마을 ≠ 브나로드',
    ],
    mustRemember: [
      '광주 대단지는 경기도 광주(성남)의 철거민 항의입니다.',
      '새마을 운동의 구호는 근면·자조·협동입니다.',
      '[조심하기] 새마을은 농산물 값을 높여 준 정책이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-452-01-M-1',
        question: '산업화 과정에서 주택 부족과 빈민촌이 나타난 곳은?',
        choices: [
          '도시',
          '농촌',
          '고조선',
          '발해',
        ],
        correctIndex: 0,
        whyPoints:
            '도시=주택·공해.\n'
            '농촌=일손·고령.',
        why:
            '일자리를 찾아 모인 자리에서 집과 공기가 병이 됩니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1970 전태일 평화 시장 / 근로 기준법',
      'YH=여성 노동+유신 저항',
      '함평 고구마 1976 / 이중 곡가제 중지=악화',
    ],
    examples: [
      '전태일 ≠ YH',
      '함평 ≠ 새마을',
      '곡가제 중지 ≠ 농가 호전',
    ],
    mustRemember: [
      '전태일은 1970년 평화 시장 재단사입니다.',
      '이중 곡가제 중지와 수매가 동결은 농촌 경제를 악화시켰습니다.',
      'YH 무역 사건은 여성 노동자의 생존권 투쟁입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-452-02-M-1',
        question: '1970년 근로 기준법 준수를 외치며 분신한 평화 시장 재단사는?',
        choices: [
          '전태일',
          '김주열',
          '박종철',
          '이한열',
        ],
        correctIndex: 0,
        whyPoints:
            '전태일 1970. 11.\n'
            '박종철·이한열=6월 항쟁, 뒤 장.',
        why:
            '한 사람의 죽음이 노동을 나라의 문제로 끌어올린 외침입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '1970 청년 문화=청바지·통기타 / 검열',
      '1980 프로 야구 / 6월 항쟁 이후 통제 완화',
      '1968 교육 헌장 / 1974 백지 광고',
    ],
    examples: [
      '청년 문화 ≠ 프로 야구',
      '언론 자유=6월 항쟁 ≠ 5·18',
      '교육 헌장=박정희 ≠ 과외 금지=전두환',
    ],
    mustRemember: [
      '청년 문화는 1970년대 청바지와 통기타입니다.',
      '언론 자유가 확대된 것은 6월 민주 항쟁 이후입니다.',
      '동아일보 백지 광고 사태는 박정희 정부의 언론 탄압입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-452-03-M-1',
        question: '1970년대 청바지와 통기타로 대표된 문화는?',
        choices: [
          '청년 문화',
          '실학',
          '위정척사',
          '한류',
        ],
        correctIndex: 0,
        whyPoints:
            '청년 문화=1970, 검열 아래.\n'
            '한류=1990년대 이후.',
        why:
            '장발 단속과 금지곡이 같은 십 년의 거리입니다.',
      ),
    ],
  );
}
