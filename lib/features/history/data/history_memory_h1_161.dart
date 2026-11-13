import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 161 암기.
class HistoryMemoryH1161 {
  HistoryMemoryH1161._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-161-01' => _t01,
    'HST1-161-02' => _t02,
    'HST1-161-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '양천제 = 양인·천인, 반상제 = 양반·상민',
      '실제 네 층 = 양반·중인·상민·천민',
      '조선 초 노비 해방 → 양인 확대',
    ],
    examples: [
      '고려 중류층 ≠ 조선 중인',
      '신분 이동 = 고려보다 확대',
    ],
    mustRemember: [
      '[조심하기] 양천제는 양인과 천인입니다. 양반과 상민이 아닙니다.',
      '[조심하기] 조선의 신분 이동은 고려보다 넓습니다. 줄어든 것이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-161-01-M-1',
        question: '조선이 법으로 모든 사람을 나눈 두 층은?',
        choices: [
          '양인과 천인',
          '양반과 상민',
          '귀족과 중류층',
          '성골과 진골',
        ],
        correctIndex: 0,
        whyPoints:
            '양천제 = 양인·천인.\n'
            '반상제 = 양반·상민.',
        why:
            '천인 아닌 자를 양인으로 묶어 국역을 지게 한 그림입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '양반 = 관료·지주 · 국역 면제',
      '서얼 = 문과 금지 · 무과·잡과 가능',
      '조선 백정 = 천민 ≠ 고려 백정',
    ],
    examples: [
      '중인 = 서리·향리·역관·의관',
      '신량역천 = 칠반천역',
    ],
    mustRemember: [
      '서얼은 문과에 나갈 수 없습니다.',
      '상민 가운데 농민이 상인보다 높은 대우를 받습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-161-02-M-1',
        question: '문·무 관료에서 시작해 가문까지 포함한 지배 신분은?',
        choices: [
          '양반',
          '중인',
          '상민',
          '신량역천',
        ],
        correctIndex: 0,
        whyPoints:
            '양반 = 관료·지주, 국역 면제.',
        why:
            '과거·음서·천거로 자리를 잇습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '백운동 = 주세붕 · 안향 → 사액 소수',
      '향약 = 조광조 『여씨향약』, 이황·이이 보급',
      '사액 = 현판 · 토지·노비',
    ],
    examples: [
      '이황 = 영남 도덕, 이이 = 기호 상부상조',
      '서원 = 붕당의 근거지 · 면세 면역',
    ],
    mustRemember: [
      '[조심하기] 최초의 서원은 주세붕의 백운동입니다. 이황이 세운 것이 아닙니다.',
      '향약을 처음 들여온 손은 조광조입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-161-03-M-1',
        question: '중종 때 안향을 제사하며 처음 세운 서원은?',
        choices: [
          '주세붕의 백운동 서원',
          '이황이 세운 백운동 서원',
          '향교',
          '성균관',
        ],
        correctIndex: 0,
        whyPoints:
            '창건 = 주세붕.\n'
            '사액 = 이황, 소수 서원.',
        why:
            '영주 풍기에 있습니다.',
      ),
    ],
  );
}
