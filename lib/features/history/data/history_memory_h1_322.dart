import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 322 암기.
class HistoryMemoryH1322 {
  HistoryMemoryH1322._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-322-01' => _t01,
    'HST1-322-02' => _t02,
    'HST1-322-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '배경=무단 + 민족 자결 + 2·8 + 고종 국장',
      '문화 통치=결과 ≠ 원인',
      '33인=손병희·이승훈·한용운, 비폭력',
    ],
    examples: [
      '고종 ≠ 순종',
      '5·4 운동=결과',
    ],
    mustRemember: [
      '[조심하기] 3·1의 배경은 무단 통치입니다. 문화 통치가 아닙니다.',
      '[조심하기] 만세의 계기는 고종의 국장입니다. 순종이 아닙니다.',
      '33인의 방침은 비폭력입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-322-01-M-1',
        question: '3·1 운동의 배경으로 알맞은 것은?',
        choices: [
          '무단 통치와 민족 자결주의, 2·8 독립 선언',
          '문화 통치의 실시',
          '중국의 5·4 운동',
          '치안 유지법 제정',
        ],
        correctIndex: 0,
        whyPoints:
            '무단·자결·2·8.\n'
            '문화 통치·5·4=결과.',
        why:
            '무단 통치와 민족 자결주의, 2·8 독립 선언 등이 3·1 운동의 배경이 되었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '태화관=33인 선언 / 탑골=학생·시민 만세',
      '도시 → 농촌, 비폭력 → 진압 후 무력화',
      '제암리 학살(1919. 4. 15)',
    ],
    examples: [
      '철시·파업',
      '국외 만세=만주·연해주·미주·일본',
    ],
    mustRemember: [
      '[조심하기] 민족 대표의 선언은 태화관입니다. 탑골이 아닙니다.',
      '만세는 도시에서 농촌으로 퍼집니다.',
      '처음은 비폭력입니다. 진압 뒤에 무력화됩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-322-02-M-1',
        question: '민족 대표 33인이 독립 선언서를 낭독한 곳은?',
        choices: [
          '태화관',
          '탑골 공원',
          '환구단',
          '독립문',
        ],
        correctIndex: 0,
        whyPoints:
            '태화관=민족 대표의 선언식.\n'
            '탑골=학생·시민의 만세 시위.',
        why:
            '선언은 방에서 읽힙니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '최대 규모·전 계층 참여',
      '무단 → 문화 통치 / 임정 수립 / 5·4에 영향',
      '5·4·문화 통치=결과 ≠ 배경',
    ],
    examples: [
      '임정 세부는 다음 장',
      '치안 유지법=1925 ≠ 3·1 검거',
    ],
    mustRemember: [
      '[조심하기] 3·1 이후 무단에서 문화 통치로 바뀝니다. 반대가 아닙니다.',
      '[조심하기] 5·4 운동은 3·1의 영향입니다. 원인이 아닙니다.',
      '대한민국 임시 정부 수립의 계기가 됩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-322-03-M-1',
        question: '3·1 운동의 의의로 알맞은 것은?',
        choices: [
          '신분·직업·종교를 넘어 전 계층이 참여한 최대 규모 민족 운동이다',
          '유생만의 의병 운동이다',
          '애국 계몽만의 실력 양성이다',
          '신간회 결성이다',
        ],
        correctIndex: 0,
        whyPoints:
            '전 계층.\n'
            '주체 확대.',
        why:
            '학생과 농민과 노동자가 한 함성으로 모입니다.',
      ),
    ],
  );
}
