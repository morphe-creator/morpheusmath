import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 442 암기.
class HistoryMemoryH1442 {
  HistoryMemoryH1442._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-442-01' => _t01,
    'HST1-442-02' => _t02,
    'HST1-442-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1961 5·16 / 국가 재건 최고 회의',
      '중앙정보부·민주 공화당 비밀 창당 / 정치 활동 정화법',
      '1963 제5대=대통령 중심제·단원제',
    ],
    examples: [
      '5·16 ≠ 4·19',
      '단원제·대통령제 ≠ 장면 양원제·내각제',
      '공화당=비밀 창당 ≠ 공개 창당',
    ],
    mustRemember: [
      '5·16은 군부가 장면 내각을 무너뜨린 쿠데타입니다.',
      '군정의 중심 기구는 국가 재건 최고 회의입니다.',
      '제3공화국 헌법은 대통령 중심제와 단원제입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-442-01-M-1',
        question: '1961년 장면 내각을 무너뜨린 일은?',
        choices: [
          '5·16 군사 정변',
          '4·19 혁명',
          '12·12 사태',
          '6월 민주 항쟁',
        ],
        correctIndex: 0,
        whyPoints:
            '5·16=군부 쿠데타.\n'
            '4·19=시민 혁명.',
        why:
            '탱크가 닫은 봄입니다. 4·19와 주인공이 다릅니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1964 6·3 시위 / 1965 한일 협정',
      '청구권=일본 무상 3억·유상 2억',
      '1964~73 파병 / 1966 브라운 각서',
    ],
    examples: [
      '한일 자금=일본 ≠ 미국',
      '6·3 ≠ 부마·4·19',
      '브라운 각서 ≠ 한일 협정',
    ],
    mustRemember: [
      '한일 협정의 개발 자금은 일본에서 왔습니다.',
      '6·3 시위는 한일 회담에 대한 반대입니다.',
      '브라운 각서는 베트남 파병에 대한 미국의 약속입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-442-02-M-1',
        question: '1965년 한일 국교를 정상화한 협정은?',
        choices: [
          '한일 협정',
          '강화도 조약',
          '을사늑약',
          '카이로 선언',
        ],
        correctIndex: 0,
        whyPoints:
            '한일 협정 1965.\n'
            '강화도·을사=근대.',
        why:
            '기본 조약으로 외교 관계가 다시 열립니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '3선 개헌 → 1971 제7대',
      '1972 유신=6년·중임 무제한·통일 주체 간선',
      '긴급 조치 / 부마 → 1979 10·26',
    ],
    examples: [
      '3선 ≠ 유신 헌법',
      '통일 주체 간선 ≠ 국민 직선',
      '10·26 ≠ 12·12',
    ],
    mustRemember: [
      '유신 아래 대통령은 통일 주체 국민 회의가 간선합니다.',
      '긴급 조치권은 기본권을 멈출 수 있는 권한입니다.',
      '[조심하기] 10·26은 박정희 피살입니다. 12·12가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-442-03-M-1',
        question: '대통령 3회 연임을 허용한 개헌은?',
        choices: [
          '3선 개헌',
          '유신 헌법',
          '발췌 개헌',
          '사사오입 개헌',
        ],
        correctIndex: 0,
        whyPoints:
            '3선=한 번 더.\n'
            '유신=1972 간선.',
        why:
            '1971년 제7대 당선의 토대가 된 개헌입니다.',
      ),
    ],
  );
}
