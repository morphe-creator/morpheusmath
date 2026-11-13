import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 323 암기.
class HistoryMemoryH1323 {
  HistoryMemoryH1323._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-323-01' => _t01,
    'HST1-323-02' => _t02,
    'HST1-323-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '한성 법통 + 상하이에서 통합(1919. 9)',
      '자리=상하이(외교) ≠ 연해주(무장)',
      '민주 공화제: 의정원·국무원·법원',
    ],
    examples: [
      '이승만 임시 대통령, 이동휘 국무총리',
      '입헌 군주 ≠ 임정',
    ],
    mustRemember: [
      '통합 임정은 한성 정부의 법통을 잇습니다.',
      '[조심하기] 임정의 자리는 상하이입니다. 연해주가 아닙니다.',
      '[조심하기] 임정은 민주 공화제입니다. 입헌 군주제가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-323-01-M-1',
        question: '통합 대한민국 임시 정부가 이은 법통은?',
        choices: [
          '한성 정부',
          '대한 국민 의회',
          '조선 총독부',
          '대한 광복군 정부',
        ],
        correctIndex: 0,
        whyPoints:
            '한성 법통.\n'
            '상하이에서 통합.',
        why:
            '한성 정부의 법통을 계승하고 상하이에서 통합.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '연통제=비밀 행정 / 교통국=통신',
      '독립 공채·의연금',
      '김규식 파리, 구미위원부 / 임정 독립신문 ≠ 1896 독립신문',
    ],
    examples: [
      '군무부 ≠ 교통국',
      '위임 통치 청원=이승만 개인',
    ],
    mustRemember: [
      '연통제는 비밀 행정입니다. 교통국은 통신입니다.',
      '독립 공채는 임정의 자금입니다.',
      '[조심하기] 임정의 독립신문은 서재필의 독립신문이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-323-02-M-1',
        question: '국내 도·군·면에서 명령과 군자금을 나른 비밀 행정 조직은?',
        choices: [
          '연통제',
          '교통국',
          '군무부',
          '구미위원부',
        ],
        correctIndex: 0,
        whyPoints:
            '연통제=행정.\n'
            '교통국=통신.',
        why:
            '비밀 행정 조직입니다. 교통국은 통신·정보 기관입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '국민대표 회의(1923)=창조파 vs 개조파 → 결렬',
      '이승만 탄핵(1925) → 박은식 대통령',
      '개헌=국무령 내각 책임제 ≠ 대통령제 강화',
    ],
    examples: [
      '창조=해체, 개조=고치기, 김구=유지',
      '위임 통치 청원=이승만',
    ],
    mustRemember: [
      '[조심하기] 탄핵 뒤의 대통령은 박은식입니다. 김구가 아닙니다.',
      '[조심하기] 1925년 개헌은 내각 책임제입니다. 대통령제 강화가 아닙니다.',
      '[조심하기] 위임 통치 청원은 이승만입니다. 임정 전체의 첫 방침이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-323-03-M-1',
        question: '국제 연맹의 위임 통치를 청원한 사람은?',
        choices: [
          '이승만',
          '김규식',
          '김구',
          '박은식',
        ],
        correctIndex: 0,
        whyPoints:
            '이승만 위임 청원.\n'
            '김규식=파리 독립 청원.',
        why:
            '당분간 연맹 아래 두자는 글입니다.',
      ),
    ],
  );
}
