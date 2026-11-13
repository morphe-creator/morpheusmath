import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 362 암기.
class HistoryMemoryH1362 {
  HistoryMemoryH1362._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-362-01' => _t01,
    'HST1-362-02' => _t02,
    'HST1-362-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '민족 혁명당 1935 → 전선 연맹(좌) / 광복진선(우)',
      '조선 의용대 1938 김원봉=관내 최초',
      '화북=조선 의용군 ≠ 충칭 광복군',
    ],
    examples: [
      '한국 독립당(임정 1930) ≠ 만주 한국 독립당',
      '의용대 ≠ 광복군 1940',
      '신간회=앞 장 국내',
    ],
    mustRemember: [
      '[조심하기] 조선 의용대는 관내 최초 한인 무장 부대입니다. 광복군이 아닙니다.',
      '광복진선은 김구의 민족주의 연합입니다.',
      '화북의 조선 의용군과 충칭의 광복군은 갈래가 다릅니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-362-01-M-1',
        question: '1935년 의열단을 중심으로 선 관내 통일 전선 정당은?',
        choices: [
          '민족 혁명당',
          '신간회',
          '한국 국민당',
          '진단학회',
        ],
        correctIndex: 0,
        whyPoints:
            '민족 혁명당 1935.\n'
            '신간회=1927 국내.',
        why:
            '좌우 세력이 통합과 분열을 반복했습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '임정 정착=충칭 ≠ 광저우',
      '한국광복군 1940 지청천 ≠ 한국 독립군',
      '의용대 본부 합류 / 선전 포고 1941 / OSS 진공 미실행',
    ],
    examples: [
      '보천보 ≠ 광복군',
      '화북 의용군 ≠ 합류 전부',
      '윤봉길=중국 관내 독립운동의 전환점(앞 장)',
    ],
    mustRemember: [
      '[조심하기] 임정의 마지막 근거지는 충칭입니다. 광저우가 아닙니다.',
      '[조심하기] 한국광복군은 1940년 임정 산하입니다. 만주 한국 독립군이 아닙니다.',
      '국내 진공은 준비되었으나 항복으로 실행되지 않았습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-362-02-M-1',
        question: '대한민국 임시 정부가 마지막으로 정착한 곳은?',
        choices: [
          '충칭',
          '광저우',
          '상하이',
          '연해주',
        ],
        correctIndex: 0,
        whyPoints:
            '충칭=정착.\n'
            '광저우=이동 경로.',
        why:
            '창사와 광저우를 지나 머문 전시의 수도입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '건국 강령 1941=조소앙 삼균주의',
      '독립 동맹=화북 / 건국 동맹=국내 여운형',
      '카이로 1943=최초 ≠ 얄타(미·영·소)',
    ],
    examples: [
      '건국 동맹 ≠ 건준(다음 장)',
      '얄타 ≠ 프랑스',
      '포츠담=카이로 재확인',
    ],
    mustRemember: [
      '건국 강령의 기본 사상은 조소앙의 삼균주의입니다.',
      '[조심하기] 조선 건국 동맹은 국내 여운형입니다. 화북이 아닙니다.',
      '[조심하기] 한국 독립을 처음 논의한 회담은 카이로입니다. 얄타가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-362-03-M-1',
        question: '1941년 임시 정부 건국 강령의 기본 사상이 된 것은?',
        choices: [
          '조소앙의 삼균주의',
          '대한국 국제의 전제',
          '일선동조론',
          '정체성론',
        ],
        correctIndex: 0,
        whyPoints:
            '삼균=정치·경제·교육.\n'
            '전제=대한 제국.',
        why:
            '균등의 세 기둥이 새 나라의 설계입니다.',
      ),
    ],
  );
}
