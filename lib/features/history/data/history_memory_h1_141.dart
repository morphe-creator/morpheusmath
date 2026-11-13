import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 141 암기.
class HistoryMemoryH1141 {
  HistoryMemoryH1141._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-141-01' => _t01,
    'HST1-141-02' => _t02,
    'HST1-141-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '지배 = 귀족·중류층, 피지배 = 양민·천민',
      '문벌 = 혼인·음서·공음전, 권문세족 = 원 간섭기 대농장',
      '중류층 = 향리·서리·남반·군반·역리',
      '주현 = 수령, 속현 = 향리의 고을',
    ],
    examples: [
      '호장층 = 과거로 문벌 가능',
      '무신 = 중방·교정도감·정방',
    ],
    mustRemember: [
      '[조심하기] 원 간섭기의 대농장 귀족은 권문세족입니다. 무신이 아닙니다.',
      '속현에는 수령이 없고 향리가 고을을 이끕니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-141-01-M-1',
        question: '고려 신분을 지배층과 피지배층으로 나눈 네 층은?',
        choices: [
          '귀족·중류층, 양민·천민',
          '성골·진골, 6두품·노비',
          '훈구·사림, 양인·천인',
          '권문세족·신진',
        ],
        correctIndex: 0,
        whyPoints:
            '지배 = 귀족·중류층.\n'
            '피지배 = 양민·천민.',
        why:
            '중류층이 중간에 서서, 골품보다 층이 늘어난 그림입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '정호 = 직역 있는 양민, 백정 = 일반 농민 ≠ 조선 천민',
      '향·부곡 = 농, 소 = 수공업, 역·진 = 교통·양민',
      '공노비 = 입역·납공, 사노비 = 솔거·외거',
    ],
    examples: [
      '일천즉천 → 노비 증가',
      '외거 노비 = 신공',
    ],
    mustRemember: [
      '[조심하기] 고려의 백정은 농민입니다. 조선의 천민이 아닙니다.',
      '[조심하기] 역·진의 거주민은 양민입니다. 천민이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-141-02-M-1',
        question: '고려 시대 백정에 대한 설명으로 알맞은 것은?',
        choices: [
          '일반 양민, 주로 농민을 가리켰다',
          '도살업 천민만을 가리켰다',
          '노비의 다른 이름이다',
          '중류층의 호장이다',
        ],
        correctIndex: 0,
        whyPoints:
            '고려 백정 = 농민.\n'
            '조선 백정 = 천민.',
        why:
            '잡과에 응시할 수 있는 양민입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '솔서혼, 균분 상속, 재가 가능',
      '의창 = 흉년, 상평창 = 물가',
      '향도 = 불교 공동체 → 마을 조직',
    ],
    examples: [
      '동서 대비원·혜민국·제위보',
      '반역·불효 = 중죄, 사형 3심',
    ],
    mustRemember: [
      '고려 여성의 재가는 가능합니다.',
      '[조심하기] 물가를 조절한 창고는 상평창입니다. 의창이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-141-03-M-1',
        question: '고려의 혼인에서 사위가 처가에서 사는 형태는?',
        choices: [
          '솔서혼',
          '일부다처제',
          '골품 혼인',
          '조혼',
        ],
        correctIndex: 0,
        whyPoints:
            '솔서혼 = 데릴사위.\n'
            '자식은 외가에서 자람.',
        why:
            '외가의 은혜가 무거워 처부모 상에 휴가가 길었습니다.',
      ),
    ],
  );
}
