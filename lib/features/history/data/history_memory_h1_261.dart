import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 261 암기.
class HistoryMemoryH1261 {
  HistoryMemoryH1261._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-261-01' => _t01,
    'HST1-261-02' => _t02,
    'HST1-261-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '전차=서대문~청량리(1899)',
      '첫 철도=경인선 ≠ 경부선',
      '전화=경운궁 / 전등=경복궁 / 광혜원(1885)→제중원',
    ],
    examples: [
      '우정총국=우편',
      '박문국=신문, 전환국=화폐',
    ],
    mustRemember: [
      '[조심하기] 우리나라 첫 철도는 경인선입니다. 경부선이 아닙니다.',
      '전화는 경운궁, 전등은 경복궁에 처음 놓입니다.',
      '첫 서양식 병원은 광혜원입니다. 제중원으로 이름이 바뀝니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-261-01-M-1',
        question: '우리나라 최초의 철도는?',
        choices: [
          '경인선',
          '경부선',
          '경의선',
          '경원선',
        ],
        correctIndex: 0,
        whyPoints:
            '경인선=서울·인천.\n'
            '경부가 먼저가 아님.',
        why:
            '부설권을 미국에서 가져온 그 길이 먼저 열립니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '원산 학사(1883)=주민 최초 ≠ 육영 공원(1886)',
      '동문학=정부 외국어 ≠ 육영 공원',
      '한성순보=박문국 첫 신문 / 독립신문=민간 한글·영문',
    ],
    examples: [
      '교육입국 조서=2차 갑오 ≠ 을미',
      '시일야=황성신문',
    ],
    mustRemember: [
      '원산 학사는 주민이 세운 첫 근대식 교육 기관입니다.',
      '[조심하기] 육영 공원은 동문학이 아닙니다.',
      '한성순보는 박문국의 첫 신문입니다. 독립신문은 민간입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-261-02-M-1',
        question: '함경도 원산 주민이 세운 최초의 근대식 교육 기관은?',
        choices: [
          '원산 학사',
          '육영 공원',
          '동문학',
          '배재 학당',
        ],
        correctIndex: 0,
        whyPoints:
            '원산 학사=1883 주민.\n'
            '육영 공원=1886 미국인 교사.',
        why:
            '원산 학사는 원산 주민이 세운 교육 기관이고 육영 공원은 정부가 설립한 교육 기관입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '갑오=신분제 폐지 / 여권통문(1898)',
      '신채호 『독사신론』 / 이인직 신소설 ≠ 최남선 신체시',
      '박은식=유교 구신론 ≠ 한용운=불교 유신론 / 대종교=나철·오기호',
    ],
    examples: [
      '원각사=첫 서양식 극장',
      '주시경 『국어문법』',
    ],
    mustRemember: [
      '[조심하기] 『독사신론』은 신채호입니다. 박은식이 아닙니다.',
      '[조심하기] 『해에게서 소년에게』는 신체시입니다. 신소설이 아닙니다.',
      '[조심하기] 유교 구신론은 박은식입니다. 한용운이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-261-03-M-1',
        question: '신분제를 법으로 폐지한 개혁은?',
        choices: [
          '갑오개혁',
          '을미개혁',
          '광무개혁',
          '을사늑약',
        ],
        correctIndex: 0,
        whyPoints:
            '갑오=신분제·조혼·연좌 금지.\n'
            '을미=단발·태양력.',
        why:
            '동학이 태운 노비 문서의 요구가 갑오의 법이 됩니다.',
      ),
    ],
  );
}
