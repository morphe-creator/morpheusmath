import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 155 암기.
class HistoryMemoryH1155 {
  HistoryMemoryH1155._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-155-01' => _t01,
    'HST1-155-02' => _t02,
    'HST1-155-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '비변사 = 삼포왜란 설치 · 을묘 상설 · 왜란 후 국정',
      '훈련도감 = 삼수병 · 삼수미, 5군영 = 중앙',
      '속오군 = 지방 · 양반 제외',
    ],
    examples: [
      '의정부·6조 약화, 왕권 축소',
      '금위영 = 숙종, 궁궐',
    ],
    mustRemember: [
      '비변사는 삼포왜란을 계기로 둡니다. 을묘왜변은 상설화입니다.',
      '5군영은 중앙군입니다. 모든 신분 편성은 속오군입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-155-01-M-1',
        question: '비변사를 처음 둔 계기로 알맞은 것은?',
        choices: [
          '삼포왜란',
          '을묘왜변',
          '임진왜란',
          '병자호란',
        ],
        correctIndex: 0,
        whyPoints:
            '설치 = 삼포왜란.\n'
            '상설화 = 을묘왜변.',
        why:
            '임시 국방 회의가 양란을 지나 국정 전반을 맡습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '영정 = 인조 · 전세 4~6두',
      '대동 = 광해군 경기 → 숙종 전국 · 12두',
      '균역 = 영조 · 군포 1필 · 결작 2두',
    ],
    examples: [
      '방납 → 대동, 공인',
      '백골징포·황구첨정 → 균역',
    ],
    mustRemember: [
      '영정법은 전세입니다. 대동법은 공납입니다.',
      '대동법은 광해군 때 경기도에서 시작합니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-155-02-M-1',
        question: '풍흉과 관계없이 전세를 1결당 쌀 4~6두로 고정한 법은?',
        choices: [
          '영정법',
          '대동법',
          '균역법',
          '호포제',
        ],
        correctIndex: 0,
        whyPoints:
            '영정 = 전세, 인조.\n'
            '대동 = 공납.',
        why:
            '수수료와 운송비가 붙으면 짐이 다시 무거워지기도 합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '기해 예송 = 서인 1년, 갑인 = 남인 1년',
      '환국 = 경신·기사·갑술 → 일당 전제',
      '영조 = 산림 부정·균역, 정조 = 규장각·장용영·화성',
    ],
    examples: [
      '세도 = 안동 김씨·풍양 조씨',
      '삼정 = 전정·군정·환곡',
    ],
    mustRemember: [
      '[조심하기] 환국은 붕당 정치를 변질시킵니다. 안정시킨 것이 아닙니다.',
      '[조심하기] 정조의 인재 양성은 초계문신제입니다. 독서삼품과가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-155-03-M-1',
        question: '효종 사망 때 자의대비 복제로 서인의 1년이 채택된 논쟁은?',
        choices: [
          '기해 예송',
          '갑인 예송',
          '경신환국',
          '기사환국',
        ],
        correctIndex: 0,
        whyPoints:
            '기해 = 효종, 서인 1년.\n'
            '갑인 = 효종비, 남인.',
        why:
            '효종의 정통을 예로 물은 자리입니다.',
      ),
    ],
  );
}
