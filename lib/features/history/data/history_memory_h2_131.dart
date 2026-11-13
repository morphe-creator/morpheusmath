import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2131 {
  HistoryMemoryH2131._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-131-01' => _bd,
    'HST2-131-02' => _lt,
    'HST2-131-03' => _ex,
    _ => null,
  };

  static const _bd = ScienceMemoryPack(
    formulas: ['왕은 곧 부처다 → 왕권·사상 통합', '도교 영향 = 신선·산천. 산수무늬 벽돌·사신도'],
    examples: ['분황사 모전 석탑 = 신라, 가장 오래된 현존 신라 탑', '황룡사 9층 목탑 = 신라(소실), 백제가 아님'],
    mustRemember: ['황룡사 목탑은 신라이지 백제가 아니다', '금동 대향로에는 도교·불교·음양오행 사상이 함께 나타난다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-131-01-M-1',
        question: '서산 용현리 마애 여래 삼존상의 나라는?',
        choices: ['백제', '신라', '고구려', '가야'],
        correctIndex: 0,
        whyPoints:
            '서산 마애불 = 백제.\n'
            '연가 7년 = 고구려.\n'
            '배동 = 신라.',
        why:
            '서산 용현리 마애 여래 삼존상은 백제입니다. 연가 7년명 여래 입상은 고구려, 배동 삼존은 신라입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-131-01-M-2',
        question: '도교의 영향을 받아 신선 세계를 표현한 백제의 대표 유물은?',
        choices: [
          '무령왕릉 석수',
          '백제 금동 대향로',
          '황룡사 9층 목탑',
          '첨성대',
        ],
        correctIndex: 1,
        whyPoints:
            '금동 대향로 = 백제, 도교·불교 함께.',
        why:
            '봉황과 신선, 산과 동물을 새겨 도교의 이상 세계를 보여 줍니다.',
      ),
      SciencePredictItem(
        id: 'HST2-131-01-M-3',
        question: '삼국에서 불교를 받아들인 순서로 알맞은 것은?',
        choices: [
          '고구려 → 신라 → 백제',
          '백제 → 고구려 → 신라',
          '신라 → 백제 → 고구려',
          '고구려 → 백제 → 신라',
        ],
        correctIndex: 3,
        whyPoints:
            '불교 수용 = 고구려(372) → 백제(384) → 신라(527 공인).',
        why:
            '신라는 귀족 반발로 늦었고 이차돈의 순교 뒤 법흥왕 때 공인했습니다.',
      ),
    ],
  );

  static const _lt = ScienceMemoryPack(
    formulas: ['태학(수도)·경당(지방), 오경박사, 임신서기석', '신집 / 서기 / 국사'],
    examples: ['신라 돌무지덧널무덤 → 도굴 어려움, 금관', '골품: 성골·진골 + 6~1두품'],
    mustRemember: ['태학은 수도, 경당은 지방이다', '벽돌무덤은 백제 남조 영향이지 신라가 아니다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-131-02-M-1',
        question: '신라 첨성대와 짝이 되는 고구려 유물은?',
        choices: ['금관', '모전 석탑', '스에키', '천문도'],
        correctIndex: 3,
        whyPoints:
            '첨성대 = 신라.\n'
            '천문도 = 고구려.',
        why:
            '둘 다 하늘의 움직임을 왕의 권위·농사와 잇습니다. 첨성대는 신라, 천문도는 고구려입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-131-02-M-2',
        question: '고구려 고분 벽화가 주로 그려진 무덤 양식은?',
        choices: [
          '움무덤',
          '굴식 돌방무덤',
          '고인돌',
          '돌무지덧널무덤',
        ],
        correctIndex: 1,
        whyPoints:
            '굴식 돌방무덤 = 벽화 있음.',
        why:
            '돌로 방을 만들고 통로를 낸 구조라 벽에 그림을 그릴 수 있었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-131-02-M-3',
        question: '신라 천마총이 속한 무덤 양식과 특징으로 알맞은 것은?',
        choices: [
          '벽돌무덤, 중국 남조 영향',
          '고인돌, 청동기 시대 무덤',
          '돌무지덧널무덤, 도굴이 어려움',
          '굴식 돌방무덤, 벽화가 많음',
        ],
        correctIndex: 2,
        whyPoints:
            '신라 = 돌무지덧널무덤 → 껴묻거리 많이 남음.',
        why:
            '통로가 없고 돌을 쌓아 덮어 도굴이 어려워 금관 등 유물이 많이 남았습니다.',
      ),
    ],
  );

  static const _ex = ScienceMemoryPack(
    formulas: ['가장 큰 영향 = 중국. 일본 = 아스카', '혜자 = 스승, 담징 = 종이·먹'],
    examples: ['각저총·아프라시아브 = 서역', '스에키의 바탕 = 가야 토기'],
    mustRemember: ['스에키는 가야이지 백제가 아니다', '혜자와 담징의 일을 바꾸지 않는다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-131-03-M-1',
        question: '신라가 처음에 중국 문물을 받은 길은?',
        choices: ['고구려를 거쳐', '담로를 거쳐', '스에키를 거쳐', '골품을 거쳐'],
        correctIndex: 0,
        whyPoints:
            '신라 초기 중국 문물 = 고구려를 거쳐.\n'
            '백제는 동진·남조.',
        why:
            '신라는 동남쪽이라 초기에 고구려를 통해 중국 문물을 받아들입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-131-03-M-2',
        question: '백제 무령왕릉의 벽돌무덤 양식은 어느 나라의 영향을 받았는가?',
        choices: [
          '일본',
          '서역',
          '중국 남조(양)',
          '중국 북조',
        ],
        correctIndex: 2,
        whyPoints:
            '무령왕릉 = 벽돌무덤 = 남조 영향.',
        why:
            '백제가 바닷길로 중국 남조와 활발히 교류했음을 보여 줍니다.',
      ),
      SciencePredictItem(
        id: 'HST2-131-03-M-3',
        question: '일본에 『천자문』과 『논어』를 전한 백제 학자는?',
        choices: [
          '노리사',
          '담징',
          '혜자',
          '왕인',
        ],
        correctIndex: 3,
        whyPoints:
            '왕인 = 『천자문』·『논어』.',
        why:
            '담징은 고구려 승려로 종이·먹 만드는 법을 전했습니다.',
      ),
    ],
  );
}
