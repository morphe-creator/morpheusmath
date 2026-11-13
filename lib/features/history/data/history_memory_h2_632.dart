import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 632 암기.
class HistoryMemoryH2632 {
  HistoryMemoryH2632._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-632-01' => _t01,
    'HST2-632-02' => _t02,
    'HST2-632-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1961 5·16, 1963 민정',
      '1965 한일 협정·베트남 파병',
      '3선 개헌 → 유신',
    ],
    examples: [
      '국가 재건 최고 회의',
      '대통령 중심제 (내각제 아님)',
    ],
    mustRemember: [
      '5·16 이후 헌법의 방향은 대통령 중심제입니다.',
      '한일 협정은 사죄·배상이 미흡하다는 비판을 받습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-632-01-M-1',
        question: '5·16 군사 정변을 주도한 군인은?',
        choices: [
          '전두환',
          '노태우',
          '박정희',
          '윤보선',
        ],
        correctIndex: 2,
        whyPoints:
            '5·16(1961) = 박정희 중심.\n'
            '12·12(1979) = 전두환·노태우.',
        why:
            '1961년 5월 16일 박정희 등 군인들이 장면 정부를 무너뜨리고 군사 정변을 일으켜 정권을 잡았습니다. 전두환과 노태우는 1979년 12·12 사태를 일으킨 신군부의 인물이고, 윤보선은 당시 대통령이었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-632-01-M-2',
        question: '1965년 한일 기본 조약에 대한 설명으로 알맞은 것은?',
        choices: [
          '일본이 독도를 한국 땅으로 분명히 인정하고 사과했다',
          '식민 지배 배상 문제를 분명히 정리하지 못했다',
          '반대 시위가 전혀 없이 조용히 체결되었다',
          '한국과 북한, 일본이 함께 맺은 3국 조약이다',
        ],
        correctIndex: 1,
        whyPoints:
            '1965 한일 기본 조약 = 국교 정상화, 과제 남음.',
        why:
            '경제 개발 자금을 얻었지만 사과·배상 문제가 해결되지 않아 6·3 시위가 일어났습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-632-01-M-3',
        question: '1969년 대통령의 세 번째 연임을 허용한 개헌은?',
        choices: [
          '3선 개헌',
          '발췌 개헌',
          '유신 헌법',
          '사사오입 개헌',
        ],
        correctIndex: 0,
        whyPoints:
            '1969 3선 개헌.',
        why:
            '여당 의원만 국회 별관에 모여 새벽에 통과시켰습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1972 유신 헌법',
      '통일 주체 국민회의 간선, 긴급 조치',
      '1979 부마 → 10·26',
    ],
    examples: [
      '임기 6년·중임 무제한',
      '의원 1/3 추천',
    ],
    mustRemember: [
      '유신 아래 대통령은 간선입니다.',
      '부마 항쟁이 유신 붕괴의 결정적 계기입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-632-02-M-1',
        question: '유신 헌법에서 대통령의 임기는?',
        choices: [
          '4년',
          '5년',
          '6년',
          '7년',
        ],
        correctIndex: 2,
        whyPoints:
            '유신 헌법 = 임기 6년, 횟수 제한 없음.\n'
            '결과 = 장기 집권 가능.',
        why:
            '유신 헌법은 대통령 임기를 6년으로 하되 연임 횟수 제한을 없애 박정희의 장기 집권이 가능하도록 했습니다. 4년은 이전 헌법의 임기, 5년은 1987년 헌법의 단임 임기, 7년은 전두환 시기 단임 임기입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-632-02-M-2',
        question: '유신 헌법에서 대통령을 뽑은 기구는?',
        choices: [
          '국가 재건 최고 회의',
          '국민의 직접 선거',
          '대통령 선거인단',
          '통일 주체 국민회의',
        ],
        correctIndex: 3,
        whyPoints:
            '유신 = 통일 주체 국민회의 간선, 임기 6년.',
        why:
            '국민 직선이 아니라 사실상 단독 후보가 찬성표를 받는 방식이었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-632-02-M-3',
        question: '1979년 부산과 마산에서 일어난 유신 반대 시위는?',
        choices: [
          '6월 민주 항쟁',
          '부마 민주 항쟁',
          '6·3 시위',
          '4·19 혁명',
        ],
        correctIndex: 1,
        whyPoints:
            '1979. 10 부마 민주 항쟁 → 10·26.',
        why:
            '김영삼 제명에 항의하며 일어났고 곧 10·26 사태로 유신이 무너졌습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '10·26 박정희 피살',
      '12·12 신군부 쿠데타',
      '전두환·노태우',
    ],
    examples: [
      '비상계엄 지속',
      '서울의 봄',
    ],
    mustRemember: [
      '신군부가 실권을 잡은 사건은 12·12입니다.',
      '10·26은 박정희가 피살된 사건입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-632-03-M-1',
        question: '서울의 봄 때 학생과 시민이 요구한 것으로 알맞은 것은?',
        choices: [
          '유신 헌법 유지',
          '대통령 간선제 확대',
          '언론 통제 강화',
          '계엄 해제와 민주 정부 수립',
        ],
        correctIndex: 3,
        whyPoints:
            '서울의 봄 = 민주화 요구가 높던 시기.\n'
            '신군부 = 비상계엄 확대로 억누름.',
        why:
            '박정희가 피살된 뒤 학생과 시민은 유신 체제를 끝내고 계엄을 풀며 민주 정부를 세우라고 요구했습니다. 신군부는 이를 막으려고 1980년 5월 17일 비상계엄을 전국으로 확대했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-632-03-M-2',
        question: '1979년 12월 12일 신군부가 일으킨 일은?',
        choices: [
          '대통령을 직선제로 뽑았다',
          '유신 헌법을 공포했다',
          '계엄 사령관을 체포하고 군권을 장악했다',
          '5·18 민주화 운동을 시작해 계엄 해제를 요구했다',
        ],
        correctIndex: 2,
        whyPoints:
            '12·12 사태 = 신군부의 군권 장악.',
        why:
            '1997년 대법원은 이를 군사 반란으로 판결했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-632-03-M-3',
        question: '1980년 봄 민주화 요구가 높았던 시기를 부르는 말은?',
        choices: [
          '6월의 봄',
          '서울의 봄',
          '유신의 봄',
          '프라하의 봄',
        ],
        correctIndex: 1,
        whyPoints:
            '서울의 봄 = 1980년 봄.',
        why:
            '5월 17일 비상계엄 전국 확대로 끝났습니다.',
      ),
    ],
  );
}
