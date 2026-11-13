import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 142 암기.
class HistoryMemoryH1142 {
  HistoryMemoryH1142._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-142-01' => _t01,
    'HST1-142-02' => _t02,
    'HST1-142-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '연등회 = 등불, 팔관회 = 토착 신·사절',
      '승과·국사 왕사 = 광종',
      '흥왕사 = 화엄 교종, 국청사 = 천태종',
    ],
    examples: [
      '화쟁 = 원효, 교관겸수 = 의천',
      '사찰 토지·노비, 승려 면역',
    ],
    mustRemember: [
      '[조심하기] 해동 천태종을 연 절은 국청사입니다. 흥왕사가 아닙니다.',
      '[조심하기] 의천이 받든 화쟁은 원효입니다. 의상이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-142-01-M-1',
        question: '등불을 공양하는 행사와, 산·강·용신을 섬기는 행사의 짝은?',
        choices: [
          '연등회, 팔관회',
          '팔관회, 연등회',
          '초제, 승과',
          '백련결사, 수선사',
        ],
        correctIndex: 0,
        whyPoints:
            '연등회 = 등불.\n'
            '팔관회 = 토착 신앙, 사절.',
        why:
            '산신 제사는 팔관회의 자리입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '지눌 = 수선사·돈오점수·정혜쌍수·조계종',
      '요세 = 백련결사, 혜심 = 유·불 일치',
      '초조 = 현종·거란, 팔만 = 대몽·해인사',
    ],
    examples: [
      '라마교 = 원, 교장도감 = 의천',
      '백련 = 정토·염불, 하층민 호응',
    ],
    mustRemember: [
      '수선사 결사는 지눌입니다. 백련결사는 요세입니다.',
      '[조심하기] 교장은 교장도감에서 만듭니다. 대장도감이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-142-02-M-1',
        question: '송광사에서 수선사 결사를 조직한 승려는?',
        choices: [
          '지눌',
          '의천',
          '요세',
          '보우',
        ],
        correctIndex: 0,
        whyPoints:
            '지눌 = 수선사, 선 중심.\n'
            '의천 = 천태종, 교 중심.',
        why:
            '돈오점수와 정혜쌍수가 그 수행법입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '9재 = 최충 사학, 7재 = 예종 관학',
      '안향 소개, 만권당 = 이제현, 성균관 = 충선 개칭·공민 정비',
      '삼국사기 = 김부식 ≠ 삼국유사 = 일연',
      '초제 = 도교, 남경 승격 = 문종 · 궁궐 = 숙종',
    ],
    examples: [
      '성리학 ≠ 훈고학',
      '동명왕편 = 고구려, 제왕운기 = 단군',
    ],
    mustRemember: [
      '현존하는 가장 오래된 역사서는 삼국사기입니다.',
      '관학의 7재는 예종입니다. 최충의 9재와 숫자가 다릅니다.',
      '[조심하기] 초제는 도교의 제사입니다. 연등회가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-142-03-M-1',
        question: '해동공자라 불리며 9재 학당을 연 유학자는?',
        choices: [
          '최충',
          '최승로',
          '김부식',
          '안향',
        ],
        correctIndex: 0,
        whyPoints:
            '최충 = 9재, 사학 12도.\n'
            '최승로 = 시무 28조.',
        why:
            '사학이 커지자 국자감이 움츠러듭니다.',
      ),
    ],
  );
}
