import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 341 암기.
class HistoryMemoryH1341 {
  HistoryMemoryH1341._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-341-01' => _t01,
    'HST1-341-02' => _t02,
    'HST1-341-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      'X자 철도=군사·수탈 ≠ 민생',
      '역·항구 도시=반출의 문',
      '근대화론 ≠ 우리 발전',
    ],
    examples: [
      '대전·신의주=기차역',
      '군산·목포=항만',
    ],
    mustRemember: [
      'X자형 철도는 침략과 수탈의 길입니다.',
      '[조심하기] 식민지 근대화는 우리 발전이 아닙니다.',
      '[조심하기] 회사령 실시가 일본 대기업 진출의 문이 아닙니다. 폐지 뒤입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-341-01-M-1',
        question: '일제가 한반도에 놓은 간선 철도망의 모습으로 알맞은 것은?',
        choices: [
          'X자형',
          '원형',
          '남북 한 줄',
          '해안 순환',
        ],
        correctIndex: 0,
        whyPoints:
            'X자=군사·수탈.\n'
            '민생의 관광길이 아님.',
        why:
            '경성·항구·북부 지역을 연결한 간선 철도망입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '남촌=일본인·도심 / 북촌=한국인·종로',
      '토막민=도시 외곽 빈민 ≠ 문화 주택',
      '1920년대=경공업 / 한국인=단순 노무·저임금',
    ],
    examples: [
      '남촌 상가가 북촌으로 확대',
      '함흥·청진=1930년대 공업 도시',
    ],
    mustRemember: [
      '[조심하기] 남촌은 일본인입니다. 북촌이 아닙니다.',
      '[조심하기] 토막민은 도시 빈민입니다. 남촌의 문화 주택이 아닙니다.',
      '[조심하기] 1920년대 공장은 경공업입니다. 군수 중화학이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-341-02-M-1',
        question: '경성에서 일본인이 모여 산 지역은?',
        choices: [
          '남촌',
          '북촌',
          '신한촌',
          '삼원보',
        ],
        correctIndex: 0,
        whyPoints:
            '남촌=청계천 이남.\n'
            '북촌=종로 한국인.',
        why:
            '관공서와 백화점 등 주요 시설이 남촌에 집중되었습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '소작농↑ ← 토지 조사·산미',
      '농촌 진흥(1932)=총독부 ≠ 브나로드',
      '농지령(1934)=지주 유지 / 국민복·몸뻬=전시',
    ],
    examples: [
      '흰옷 강요 X',
      '잡곡밥 vs 커피·빵',
    ],
    mustRemember: [
      '[조심하기] 농촌 진흥 운동은 총독부의 관제입니다. 브나로드가 아닙니다.',
      '조선 농지령은 지주제를 유지한 개량입니다.',
      '[조심하기] 국민복·몸뻬는 전시 강요입니다. 흰옷 강요가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-341-03-M-1',
        question: '1932년 조선 총독부가 실시한 관제 농촌 운동은?',
        choices: [
          '농촌 진흥 운동',
          '브나로드 운동',
          '물산 장려 운동',
          '국채 보상 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '관제 1932.\n'
            '브나로드=동아일보 1931.',
        why:
            '소작 쟁의를 무마하고 사회주의를 막으려 한 운동입니다.',
      ),
    ],
  );
}
