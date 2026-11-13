import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 342 암기.
class HistoryMemoryH1342 {
  HistoryMemoryH1342._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-342-01' => _t01,
    'HST1-342-02' => _t02,
    'HST1-342-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '암태도(1923~24)=7~8할 → 4할, 문재철',
      '1920년대=생존권 / 1930년대=항일 투쟁화',
      '소작 쟁의 ≠ 농촌 진흥(관제)',
    ],
    examples: [
      '암태도 ≠ 원산',
      '실패 X, 4할 관철',
    ],
    mustRemember: [
      '[조심하기] 암태도는 소작료를 4할로 낮춘 싸움입니다. 실패한 싸움이 아닙니다.',
      '1920년대 소작 쟁의는 생존권 투쟁입니다.',
      '1930년대 농민 운동은 항일 투쟁으로 발전합니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-342-01-M-1',
        question: '1923~1924년 소작료를 4할로 낮춘 쟁의가 일어난 곳은?',
        choices: [
          '암태도',
          '원산',
          '봉오동',
          '제암리',
        ],
        correctIndex: 0,
        whyPoints:
            '암태도=소작.\n'
            '원산=노동 파업.',
        why:
            '전남 신안 암태도에서 1년여를 싸워 4할을 끌어냅니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '공제회(1920) → 노농 총동맹(1924) → 노동 총동맹(1927)',
      '원산 총파업(1929)=최대 노동 쟁의, 일본인 감독의 폭행이 계기',
      '생존권 = 항일',
    ],
    examples: [
      '원산 ≠ 암태도',
      '1910년대 노동자층 미형성',
    ],
    mustRemember: [
      '원산 총파업은 일제 강점기 최대 노동 쟁의입니다.',
      '노동 계급은 1920년대 이후에 형성됩니다.',
      '밥과 임금의 요구는 항일의 성격을 띱니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-342-02-M-1',
        question: '일제 강점기 최대 규모의 노동 쟁의는?',
        choices: [
          '원산 총파업',
          '암태도 소작 쟁의',
          '봉오동 전투',
          '6·10 만세 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '원산 1929.\n'
            '암태도=소작.',
        why:
            '구타 한 건이 항구 전체의 일을 멈추게 합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '형평사(1923, 진주)=백정 평등',
      '근우회(1927)=여성, 신간회 연계',
      '방정환·천도교 소년회(1921) ≠ 대종교',
    ],
    examples: [
      '어린이날·잡지 『어린이』',
      '6·10·광주는 앞 장',
    ],
    mustRemember: [
      '형평 운동의 주체는 백정입니다.',
      '[조심하기] 방정환의 소년회는 천도교입니다. 대종교가 아닙니다.',
      '[조심하기] 근우회는 여성 통합 단체입니다. 형평사가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-342-03-M-1',
        question: '1923년 진주에서 백정의 평등 대우를 요구하며 조직된 단체는?',
        choices: [
          '조선 형평사',
          '근우회',
          '신간회',
          '천도교 소년회',
        ],
        correctIndex: 0,
        whyPoints:
            '형평사=진주 백정.\n'
            '근우회=여성.',
        why:
            '저울처럼 공평한 사회를 꿈꾸는 이름입니다.',
      ),
    ],
  );
}
