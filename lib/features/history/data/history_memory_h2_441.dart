import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 441 암기.
class HistoryMemoryH2441 {
  HistoryMemoryH2441._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-441-01' => _t01,
    'HST2-441-02' => _t02,
    'HST2-441-03' => _t03,
    'HST2-441-04' => _t04,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1592 임진왜란, 도요토미 히데요시',
      '부산 → 충주 → 한성, 선조는 의주로 피란',
    ],
    examples: [
      '구실 = 명을 치는 길',
      '조선 = 사림 갈등 + 국방 약화',
    ],
    mustRemember: [
      '한성이 함락되자 선조는 의주까지 피란하며 명에 원군을 청합니다.',
      '일본은 명을 치러 가는 길을 구실로 조선을 침략했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-441-01-M-1',
        question: '1592년 일본군이 처음 상륙해 공격한 곳은?',
        choices: [
          '한성',
          '부산진',
          '평양',
          '의주',
        ],
        correctIndex: 1,
        whyPoints:
            '일본군 = 부산 상륙.\n'
            '북상 순서 = 한성 → 평양 → 의주.',
        why:
            '일본군은 1592년 4월 부산에 상륙해 부산진과 동래성을 차례로 함락시키고 20여 일 만에 한성까지 올라왔습니다. 한성·평양·의주는 전쟁이 북쪽으로 번지며 지나간 곳입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-01-M-2',
        question: '임진왜란 초기 신립이 배수진을 치고 싸웠으나 패한 곳은?',
        choices: [
          '진주성',
          '한산도',
          '충주 탄금대',
          '행주산성',
        ],
        correctIndex: 2,
        whyPoints:
            '탄금대 패배 → 선조 피란.',
        why:
            '이후 선조는 의주까지 피란하고 명에 원군을 요청했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-01-M-3',
        question: '임진왜란 직전 조선에서 일본 정세를 두고 의견이 갈린 까닭은?',
        choices: [
          '명이 조선에 군대를 보내지 않겠다고 했기 때문',
          '여진이 침입했기 때문',
          '명이 전쟁을 막았기 때문',
          '통신사들의 보고가 서로 달랐기 때문',
        ],
        correctIndex: 3,
        whyPoints:
            '통신사 황윤길·김성일 보고 엇갈림.',
        why:
            '붕당 간 입장 차이로 대비가 늦어졌습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '의병 = 향토 지리, 수군 = 이순신·제해권',
      '진주 = 김시민, 행주 = 권율',
      '평양성 = 조·명 연합군의 탈환',
    ],
    examples: [
      '한산도 대첩 1592. 7.',
      '행주 대첩 1593. 2.',
    ],
    mustRemember: [
      '김시민은 진주, 권율은 행주입니다.',
      '이순신의 수군은 보급로를 끊어 육지의 적도 어렵게 만들었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-441-02-M-1',
        question: '경남 의령에서 의병을 일으켜 홍의 장군이라 불린 인물은?',
        choices: [
          '고경명',
          '조헌',
          '정문부',
          '곽재우',
        ],
        correctIndex: 3,
        whyPoints:
            '곽재우 = 홍의 장군, 의령.\n'
            '정문부 = 함경도 의병.',
        why:
            '곽재우는 붉은 옷을 입고 경남 의령에서 의병을 일으켜 일본군을 괴롭혀 홍의 장군이라 불렸습니다. 고경명은 전라도, 조헌은 충청도, 정문부는 함경도에서 활약한 의병장입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-02-M-2',
        question: '1592년 이순신이 학익진으로 일본 수군을 크게 이긴 싸움은?',
        choices: [
          '노량 해전',
          '명량 해전',
          '한산도 대첩',
          '행주 대첩',
        ],
        correctIndex: 2,
        whyPoints:
            '한산도 대첩(1592) = 학익진.',
        why:
            '일본의 수륙 병진 작전을 막아 전라도 곡창 지대를 지켰습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-02-M-3',
        question: '김시민이 일본군을 크게 물리친 싸움은?',
        choices: [
          '탄금대 전투',
          '진주 대첩',
          '행주 대첩',
          '명량 해전',
        ],
        correctIndex: 1,
        whyPoints:
            '진주 대첩(1592) = 김시민.',
        why:
            '행주 대첩(1593)은 권율이 이끌었습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '훈련도감 = 휴전 중 중앙군',
      '명량 1597, 노량 1598 = 전쟁의 끝',
      '통신사 = 전후 일본 파견, 에도 막부 = 도쿠가와',
    ],
    examples: [
      '명은 약화, 후금이 성장',
      '도공·유학자 납치 → 일본 문화 발전',
    ],
    mustRemember: [
      '전쟁이 끝난 해전은 노량입니다. 명량은 정유재란 때의 승리입니다.',
      '통신사는 임진왜란 이후 일본으로 보낸 사절단입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-441-03-M-1',
        question: '임진왜란 뒤 1609년 조선이 일본과 맺은 무역 조약은?',
        choices: [
          '계해약조',
          '기유약조',
          '임신약조',
          '정미약조',
        ],
        correctIndex: 1,
        whyPoints:
            '기유약조(1609) = 왜란 뒤 국교 재개.\n'
            '왜관 = 부산에 둔 무역 장소.',
        why:
            '왜란 뒤 일본에서 에도 막부가 국교 재개를 요청하자 조선은 1609년 기유약조를 맺고 부산의 왜관에서 제한된 무역을 허락했습니다. 계해약조(1443)·임신약조(1512)·정미약조(1547)는 왜란 이전에 맺은 약속입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-03-M-2',
        question: '정유재란 때 이순신이 13척의 배로 일본 수군을 물리친 싸움은?',
        choices: [
          '명량 해전',
          '옥포 해전',
          '노량 해전',
          '한산도 대첩',
        ],
        correctIndex: 0,
        whyPoints:
            '명량 해전(1597) = 13척.',
        why:
            '노량 해전(1598)에서 이순신이 전사했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-03-M-3',
        question: '왜란 이후 나타난 변화로 알맞은 것은?',
        choices: [
          '일본이 조선과 영원히 교류를 끊고 전쟁 준비를 했다',
          '조선의 인구가 크게 늘었다',
          '명의 국력이 강해졌다',
          '토지 대장과 호적이 불타 국가 재정이 어려워졌다',
        ],
        correctIndex: 3,
        whyPoints:
            '왜란 결과 = 재정 악화·문화재 손실.',
        why:
            '명은 약해지고 여진이 성장했으며 일본에서는 에도 막부가 들어섰습니다.',
      ),
    ],
  );

  static const _t04 = ScienceMemoryPack(
    formulas: [
      '한산도 대첩 1592 = 학익진',
      '명량 1597 = 13척, 울돌목',
      '노량 1598 = 이순신 전사',
    ],
    examples: [
      '거북선 첫 출전 = 사천 해전',
      '의병장 = 곽재우·고경명·조헌·정문부',
    ],
    mustRemember: [
      '[조심하기] 한산도·명량·노량은 각각 다른 해(1592·1597·1598)의 싸움입니다.',
      '의병은 백성이 스스로 일으킨 군대이고, 승병은 승려가 이끈 군대입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-441-04-M-1',
        question: '거북선이 처음 전투에 쓰인 해전은?',
        choices: [
          '사천 해전',
          '명량 해전',
          '노량 해전',
          '칠천량 해전',
        ],
        correctIndex: 0,
        whyPoints:
            '거북선 첫 출전 = 사천 해전.',
        why:
            '거북선은 1592년 사천 해전에서 처음 쓰여 적선 사이로 돌격했습니다. 명량과 노량은 1597~1598년 정유재란 때의 싸움이고, 칠천량에서는 조선 수군이 크게 패했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-04-M-2',
        question: '이순신이 전사한 마지막 해전은?',
        choices: [
          '명량 해전',
          '노량 해전',
          '한산도 대첩',
          '사천 해전',
        ],
        correctIndex: 1,
        whyPoints:
            '노량 = 1598년, 이순신 전사.',
        why:
            '1598년 노량 해전에서 이순신은 철수하는 일본군을 추격하다 전사했습니다. 명량 해전은 1597년 13척의 승리이고, 한산도 대첩과 사천 해전은 1592년의 싸움입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-441-04-M-3',
        question: '휴정(서산 대사)과 유정(사명 대사)이 이끈 군대는?',
        choices: [
          '별무반',
          '삼별초',
          '승병',
          '장용영',
        ],
        correctIndex: 2,
        whyPoints:
            '승려가 이끈 군대 = 승병.',
        why:
            '승려들로 이루어진 군대가 승병이며, 휴정은 평양성을 되찾는 데 힘을 보태고 유정도 승병을 이끌었습니다. 별무반은 고려의 여진 정벌군, 삼별초는 고려의 대몽 항쟁군, 장용영은 조선 정조 때의 친위 부대입니다.',
      ),
    ],
  );
}
