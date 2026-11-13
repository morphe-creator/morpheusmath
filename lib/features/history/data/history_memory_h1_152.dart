import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 152 암기.
class HistoryMemoryH1152 {
  HistoryMemoryH1152._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-152-01' => _t01,
    'HST1-152-02' => _t02,
    'HST1-152-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '훈구 = 세조 공신 · 대지주 · 부국강병',
      '사림 = 정몽주·길재 · 중소 지주 · 왕도',
      '사림 등용 = 성종 · 김종직 · 3사',
    ],
    examples: [
      '사림 ≠ 부국강병',
      '사화 = 사림이 당한 화',
    ],
    mustRemember: [
      '[조심하기] 사림을 중앙으로 부른 왕은 성종입니다. 세조가 아닙니다.',
      '사림은 왕도 정치를 내세웁니다. 부국강병은 훈구의 말입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-152-01-M-1',
        question: '세조 즉위에 공을 세우고 대지주로 중앙을 장악한 세력은?',
        choices: [
          '훈구',
          '사림',
          '신진 사대부',
          '권문세족',
        ],
        correctIndex: 0,
        whyPoints:
            '훈구 = 세조 공신.\n'
            '사림은 향촌의 중소 지주입니다.',
        why:
            '문물 제도를 짠 공은 있으나, 독주가 사림의 비판을 불렀습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '무오 = 조의제문, 갑자 = 폐비 윤씨',
      '기묘 = 조광조, 을사 = 외척 · 윤임',
      '백운동 → 사액 → 소수 서원',
    ],
    examples: [
      '조광조: 현량과, 소격서 폐지, 위훈 삭제',
      '향약: 조광조 도입, 이이·이황이 보급',
    ],
    mustRemember: [
      '[조심하기] 백운동 서원이 사액을 받아 소수 서원이 됩니다. 이름이 반대로 바뀐 것이 아닙니다.',
      '[조심하기] 기묘사화는 조광조입니다. 무오사화가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-152-02-M-1',
        question: '연산군 때 김종직의 『조의제문』을 빌미로 사림을 제거한 사건은?',
        choices: [
          '무오사화',
          '갑자사화',
          '기묘사화',
          '을사사화',
        ],
        correctIndex: 0,
        whyPoints:
            '무오 = 조의제문.\n'
            '갑자는 폐비 윤씨입니다.',
        why:
            '훈구는 의제를 단종, 항우를 세조로 읽어 사림을 공격합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '동인 = 김효원 · 이황·조식, 서인 = 심의겸 · 이이·성혼',
      '이조 전랑 = 3사 선발 · 후임 추천',
      '동인 → 북인(강경) · 남인(온건)',
    ],
    examples: [
      '선조 = 사림 집권',
      '처음 붕당 = 상호 인정 · 견제',
    ],
    mustRemember: [
      '동인은 이황·조식의 신진입니다. 이이·성혼은 서인입니다.',
      '[조심하기] 북인과 남인은 동인에서 갈라집니다. 동인·서인보다 먼저가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-152-03-M-1',
        question: '서원과 향약을 바탕으로 사림이 조정의 주도권을 잡은 왕은?',
        choices: [
          '선조',
          '성종',
          '연산군',
          '세조',
        ],
        correctIndex: 0,
        whyPoints:
            '선조 = 사림 집권.\n'
            '성종은 사림을 처음 부른 왕입니다.',
        why:
            '훈구는 앞자리에서 물러나고, 싸움은 사림 안으로 들어갑니다.',
      ),
    ],
  );
}
