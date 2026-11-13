import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 211 암기.
class HistoryMemoryH1211 {
  HistoryMemoryH1211._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-211-01' => _t01,
    'HST1-211-02' => _t02,
    'HST1-211-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '비변사 폐지 → 의정부(정치)·삼군부(군사)',
      '대전회통·육전조례 ≠ 대전통편(정조)',
      '경복궁 = 원납전·당백전·통행세',
    ],
    examples: [
      '세도 타파 = 안동 김씨 축출, 능력 등용',
      '당백전 액면 100배, 실제 5~6배, 물가 폭등',
    ],
    mustRemember: [
      '[조심하기] 대원군의 법전은 대전회통입니다. 대전통편이 아닙니다.',
      '비변사를 거두고 의정부와 삼군부를 살립니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-211-01-M-1',
        question: '흥선 대원군이 세도 정치를 걷어 내며 한 일로 옳은 것은?',
        choices: [
          '안동 김씨를 축출하고 당파·신분을 넘어 인재를 등용하였다',
          '비변사의 권한을 더 키웠다',
          '안동 김씨에게 국정을 맡겼다',
          '과거제를 폐지하였다',
        ],
        correctIndex: 0,
        whyPoints:
            '세도 타파=안동 김씨 축출.\n'
            '능력 등용.\n'
            '왕권 강화.',
        why:
            '외척의 손을 빼고, 당파와 신분에 매이지 않은 사람을 자리에 올립니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '전정=양전, 군정=호포제, 환곡=사창제',
      '호포제 = 양반에게도 군포',
      '서원 600여 → 47, 백성 환영 · 유생 반발',
    ],
    examples: [
      '양전 = 누락 토지 색출',
      '사창 = 마을이 곡식을 모아 대여',
    ],
    mustRemember: [
      '호포제는 양반에게도 군포를 물립니다.',
      '사창제는 관이 아니라 마을이 곡식을 돌리는 법입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-211-02-M-1',
        question: '흥선 대원군이 전정의 문란을 손본 일로 옳은 것은?',
        choices: [
          '양전으로 누락된 토지를 찾아 세입을 늘렸다',
          '호포제로 양반에게 군포를 물렸다',
          '사창제로 환곡을 대신하였다',
          '당백전을 발행하였다',
        ],
        correctIndex: 0,
        whyPoints:
            '전정=양전.\n'
            '군정=호포제.\n'
            '환곡=사창제.',
        why:
            '땅을 다시 재는 일이 양전입니다. 호포와 사창은 군정과 환곡의 손입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '병인박해·셔먼호·병인양요=1866, 오페르트=1868, 신미=1871',
      '병인양요=프랑스(한성근 문수·양헌수 정족·외규장각)',
      '신미양요=미국(어재연 광성보) → 척화비',
    ],
    examples: [
      '셔먼호=평양 박규수, 신미의 구실',
      '외규장각 약탈=병인양요이지 신미가 아님',
    ],
    mustRemember: [
      '병인양요는 프랑스, 신미양요는 미국입니다.',
      '한성근은 문수산성, 양헌수는 정족산성입니다.',
      '외규장각 의궤는 병인양요 때 프랑스가 가져갔습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-211-03-M-1',
        question: '병인박해(1866)에 대한 설명으로 옳은 것은?',
        choices: [
          '천주교를 탄압한 일이고, 병인양요의 구실이 되었다',
          '미국 상선을 평양에서 불태운 일이다',
          '척화비를 세운 일이다',
          '경복궁을 중건한 일이다',
        ],
        correctIndex: 0,
        whyPoints:
            '박해=천주교 탄압.\n'
            '구실→프랑스 출병.\n'
            '양요와는 별개.',
        why:
            '나라 안의 탄압이 병인박해이고, 그 구실로 프랑스가 온 일이 병인양요입니다.',
      ),
    ],
  );
}
