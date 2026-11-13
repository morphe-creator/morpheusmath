import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 421 암기.
class HistoryMemoryH1421 {
  HistoryMemoryH1421._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-421-01' => _t01,
    'HST1-421-02' => _t02,
    'HST1-421-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '5·10=이남·UN 감시·국회의원',
      '21세, 직접·평등·비밀·보통 ≠ 18세 / ≠ 대통령 직선',
      '제주 2 선거구 무산 → 보궐로 200',
    ],
    examples: [
      '김구·김규식 불참',
      '모스크바 결정 ≠ 5·10',
      '4·3=앞 장',
    ],
    mustRemember: [
      '[조심하기] 5·10은 제헌 국회의원을 뽑는 보통 선거입니다. 대통령 직선이 아닙니다.',
      '[조심하기] 투표 나이는 21세입니다. 18세가 아닙니다.',
      '김구와 김규식은 이 선거에 불참했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-421-01-M-1',
        question: '1948년 5월 10일 이남에서 실시된 선거의 대상으로 알맞은 것은?',
        choices: [
          '제헌 국회의원',
          '대통령 직선',
          '황제',
          '조선 총독',
        ],
        correctIndex: 0,
        whyPoints:
            '5·10=국회.\n'
            '대통령은 국회가 간선.',
        why:
            '투표함이 만든 것은 제헌 국회입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '5·10 선거 → 7·17 헌법 → 8·15 선포 → 12월 유엔 승인',
      '간선제=국회 선출 ≠ 직선제',
      '대통령 이승만 / 부통령 이시영',
    ],
    examples: [
      '임정 법통·민주 공화',
      '최고 인민 회의 ≠ 제헌 국회',
      '반민법=다음 장',
    ],
    mustRemember: [
      '제헌 헌법은 1948년 7월 17일입니다.',
      '[조심하기] 대통령은 국회가 뽑았습니다. 직선제가 아닙니다.',
      '대한민국 정부 수립 선포는 1948년 8월 15일입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-421-02-M-1',
        question: '제헌 헌법이 공포된 날은?',
        choices: [
          '1948년 7월 17일',
          '1948년 5월 10일',
          '1945년 8월 15일',
          '1948년 9월 9일',
        ],
        correctIndex: 0,
        whyPoints:
            '7·17=제헌절.\n'
            '5·10=선거. 8·15=선포.',
        why:
            '국호 대한민국과 민주 공화가 이 날에 앉습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '조만식=평남 건준 → 소련이 우익 축출',
      '임시 인민 위원회 1946. 2. / 무상 몰수·무상 분배',
      '8·15 대한민국 / 9·9 조선 민주주의 인민 공화국',
    ],
    examples: [
      '무상 ≠ 남 유상(다음 장)',
      '여운형 ≠ 조만식',
      '최고 인민 회의 ≠ 제헌 국회',
    ],
    mustRemember: [
      '이북 토지 개혁은 무상 몰수·무상 분배입니다.',
      '조선 민주주의 인민 공화국은 1948년 9월 9일입니다.',
      '이북 건준의 중심은 조만식입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-421-03-M-1',
        question: '광복 직후 평안남도 건국 준비 위원회를 이끈 사람은?',
        choices: [
          '조만식',
          '여운형',
          '이승만',
          '김구',
        ],
        correctIndex: 0,
        whyPoints:
            '조만식=이북.\n'
            '여운형=서울 건준.',
        why:
            '소련군의 지원으로 북쪽에서 우익 세력의 영향력이 약화되었습니다.',
      ),
    ],
  );
}
