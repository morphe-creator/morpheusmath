import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 114 암기.
class HistoryMemoryH1114 {
  HistoryMemoryH1114._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-114-01' => _t01,
    'HST1-114-02' => _t02,
    'HST1-114-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '호민 → 귀족, 하호 → 평민',
      '성골 ~진덕, 진골 무열 이후',
      '6두품 아찬, 5두품 대나마, 4두품 대사',
    ],
    examples: [
      '고구려 고추가, 백제 8성',
      '골품이 가옥·복색·혼인 규제',
    ],
    mustRemember: [
      '고대의 지위는 능력보다 혈통입니다.',
      '3~1두품은 점차 평민으로 통합됩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-114-01-M-1',
        question: '부여와 초기 고구려에서 가·대가가 읍락을 지배할 때 통한 계층은?',
        choices: [
          '호민',
          '진골',
          '6두품',
          '상대등',
        ],
        correctIndex: 0,
        whyPoints:
            '호민 = 읍락 지배층.',
        why:
            '하호는 농민 평민, 노비는 천민입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '진대법 = 고국천왕',
      '고구려 혼인 = 간소한 예물',
      '화랑+낭도 = 진흥왕',
    ],
    examples: [
      '백제 뇌물 3배·종신 금고',
      '화백이 진지왕 폐위, 김춘추 추대',
    ],
    mustRemember: [
      '고구려 혼인의 예물은 돼지와 술처럼 간소합니다.',
      '화랑도는 진흥왕 때 국가 조직이 됩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-114-02-M-1',
        question: '고구려가 농민 몰락을 막으려고 실시한 제도는?',
        choices: [
          '녹읍',
          '진대법',
          '과전법',
          '대동법',
        ],
        correctIndex: 1,
        whyPoints:
            '진대법 = 고국천왕, 봄 대여.',
        why:
            '국가 재정과 국방을 지키며 귀족이 농민을 삼키는 일을 막으려 했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '역 = 15세 이상',
      '녹읍·식읍 = 조세+노동력',
      '벽골제 = 백제, 휴한 농법, 고리대',
    ],
    examples: [
      '지증왕 동시·동시전',
      '왕토 사상 + 토지 사유',
    ],
    mustRemember: [
      '역에 동원된 나이는 15세 이상입니다.',
      '신라의 대중 직접 교류는 진흥왕이 한강을 차지한 뒤입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-114-03-M-1',
        question: '삼국에서 성·저수지 축조에 동원한 나이는?',
        choices: [
          '16세 이상 남자',
          '15세 이상 남자',
          '20세 이상 진골',
          '6두품',
        ],
        correctIndex: 1,
        whyPoints:
            '역 = 15세 이상.',
        why:
            '열다섯이 되면 성과 저수지를 쌓으러 갑니다.',
      ),
    ],
  );
}
