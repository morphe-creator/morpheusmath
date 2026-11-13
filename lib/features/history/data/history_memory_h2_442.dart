import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 442 암기.
class HistoryMemoryH2442 {
  HistoryMemoryH2442._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-442-01' => _t01,
    'HST2-442-02' => _t02,
    'HST2-442-03' => _t03,
    'HST2-442-04' => _t04,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '광해군 = 양전·호적 정리 + 동의보감',
      '중립 외교 = 명에 원군, 후금과 직접 충돌 회피',
      '강홍립 = 후금에 항복',
    ],
    examples: [
      '허준 『동의보감』',
      '후금 = 누르하치, 여진',
    ],
    mustRemember: [
      '광해군의 중립 외교로 재위 동안 후금과 직접 크게 부딪치지 않았습니다.',
      '『동의보감』은 허준이 광해군 때 편찬한 의학서입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-442-01-M-1',
        question: '『동의보감』을 완성한 인물은?',
        choices: [
          '이제마',
          '정약용',
          '허준',
          '이수광',
        ],
        correctIndex: 2,
        whyPoints:
            '허준 = 『동의보감』.\n'
            '이제마 = 사상 의학.',
        why:
            '허준은 선조의 명으로 편찬을 시작해 광해군 때 『동의보감』을 완성했습니다. 이제마는 『동의수세보원』으로 사상 의학을 세웠고, 정약용은 『마과회통』을, 이수광은 『지봉유설』을 썼습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-01-M-2',
        question: '광해군이 명과 후금 사이에서 펼친 외교는?',
        choices: [
          '친명배금',
          '중립 외교',
          '사대교린',
          '북벌',
        ],
        correctIndex: 1,
        whyPoints:
            '광해군 = 중립 외교.',
        why:
            '강홍립에게 형세를 보아 행동하라고 해 후금과의 충돌을 피했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-01-M-3',
        question: '광해군 때 경기도부터 실시한, 공납을 쌀로 내게 한 제도는?',
        choices: [
          '균역법',
          '영정법',
          '과전법',
          '대동법',
        ],
        correctIndex: 3,
        whyPoints:
            '대동법 = 1608 경기도부터.',
        why:
            '특산물 대신 토지 결수에 따라 쌀 등으로 내게 했습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1623 인조반정 = 서인, 친명배금',
      '1627 정묘호란 = 강화도 피란, 형제 관계',
      '구실 = 광해군 보복 (영창 대군이 아님)',
    ],
    examples: [
      '이괄의 난 → 후금에 구실',
      '인조 피란지 = 강화도',
    ],
    mustRemember: [
      '[조심하기] 정묘호란의 구실은 광해군의 원수를 갚는다는 것이었습니다. 영창 대군이 아닙니다.',
      '정묘호란의 결과는 형제 관계입니다. 군신 관계는 병자호란입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-442-02-M-1',
        question: '서인이 광해군을 몰아낸 인조반정이 일어난 해는?',
        choices: [
          '1623년',
          '1592년',
          '1627년',
          '1636년',
        ],
        correctIndex: 0,
        whyPoints:
            '인조반정 = 1623.\n'
            '정묘호란 1627, 병자호란 1636.',
        why:
            '서인은 광해군의 중립 외교와 인목 대비 폐위에 반발해 1623년 인조반정을 일으켰습니다. 1592년은 임진왜란, 1627년은 정묘호란, 1636년은 병자호란이 일어난 해입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-02-M-2',
        question: '인조반정 뒤 서인 정권이 펼친 외교 정책은?',
        choices: [
          '중립 외교',
          '북학',
          '친명배금',
          '교린',
        ],
        correctIndex: 2,
        whyPoints:
            '인조 = 친명배금.',
        why:
            '후금을 멀리하자 1627년 정묘호란이 일어났습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-02-M-3',
        question: '정묘호란이 일어난 까닭으로 알맞은 것은?',
        choices: [
          '조선이 후금과 손잡고 명을 먼저 공격하려 했기 때문',
          '일본이 다시 침입했기 때문',
          '광해군이 중립 외교를 했기 때문',
          '인조 정권이 후금을 멀리하는 정책을 폈기 때문',
        ],
        correctIndex: 3,
        whyPoints:
            '친명배금 → 정묘호란(1627).',
        why:
            '후금은 조선을 침입해 형제 관계를 맺게 했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '1636 병자호란, 남한산성 → 삼전도 군신',
      '정묘 = 형제, 병자 = 군신',
      '북벌 = 효종, 북학 = 18세기 청 문물 수용',
    ],
    examples: [
      '소현 세자·봉림 대군 인질',
      '송시열·이완 = 북벌',
    ],
    mustRemember: [
      '청이 요구한 것은 군신 관계입니다. 형제 관계는 정묘호란의 결과입니다.',
      '북벌은 청을 치자는 길, 북학은 청을 배우자는 길입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-442-03-M-1',
        question: '병자호란 때 인조가 청군을 피해 들어가 항전한 곳은?',
        choices: [
          '강화도',
          '남한산성',
          '의주',
          '행주산성',
        ],
        correctIndex: 1,
        whyPoints:
            '병자호란의 피란·항전 = 남한산성.\n'
            '정묘호란의 피란 = 강화도.',
        why:
            '병자호란 때 인조는 강화도로 가려 했지만 길이 막혀 남한산성으로 들어가 항전했습니다. 강화도는 정묘호란 때의 피란지이고, 의주는 임진왜란 때 선조가 피란한 곳이며, 행주산성은 권율이 일본군을 물리친 곳입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-03-M-2',
        question: '효종 때 청을 치자며 추진한 정책은?',
        choices: [
          '북벌',
          '북학',
          '사대',
          '중립 외교',
        ],
        correctIndex: 0,
        whyPoints:
            '효종 = 북벌(송시열 등).',
        why:
            '군대를 정비했지만 효종이 죽어 실행되지 못했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-03-M-3',
        question: '조선 후기 청의 앞선 문물을 배우자고 한 주장은?',
        choices: [
          '북벌론',
          '위정척사론',
          '중립론',
          '북학론',
        ],
        correctIndex: 3,
        whyPoints:
            '북학 = 박지원·박제가.',
        why:
            '청을 오랑캐라 무시하지 말고 배워야 한다고 주장했습니다.',
      ),
    ],
  );

  static const _t04 = ScienceMemoryPack(
    formulas: [
      '주화론 = 최명길, 화의로 나라 보존',
      '척화론 = 김상헌·삼학사, 의리와 항전',
      '1637 삼전도 항복',
    ],
    examples: [
      '소현세자·봉림대군 = 인질',
      '정묘호란 = 형제 관계, 병자호란 = 군신 관계',
    ],
    mustRemember: [
      '[조심하기] 주화는 화의, 척화는 화의를 물리침. 이름이 비슷하니 뜻으로 구분합니다.',
      '두 주장 모두 나라를 위한 것이었고, 지키려던 가치가 달랐습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-442-04-M-1',
        question: '청이 황제를 칭하고 조선에 군신 관계를 요구하며 병자호란을 일으킨 해는?',
        choices: [
          '1592년',
          '1627년',
          '1637년',
          '1636년',
        ],
        correctIndex: 3,
        whyPoints:
            '병자호란 = 1636년.',
        why:
            '청이 나라 이름을 고치고 황제를 칭한 것이 1636년이고, 곧 병자호란이 일어났습니다. 1592년은 임진왜란, 1627년은 정묘호란, 1637년은 인조가 삼전도에서 항복한 해입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-04-M-2',
        question: '병자호란 때 청과 화의해 나라와 백성을 보전하자고 주장한 인물은?',
        choices: [
          '최명길',
          '김상헌',
          '홍익한',
          '윤집',
        ],
        correctIndex: 0,
        whyPoints:
            '최명길 = 주화론, 나라와 백성의 보전.\n'
            '김상헌·홍익한·윤집 = 척화론.',
        why:
            '최명길은 청의 군사력이 강한 상황에서 화의를 맺어 나라와 백성을 지켜야 한다는 주화론을 주장했습니다. 김상헌·홍익한·윤집은 명에 대한 의리를 지키며 끝까지 싸워야 한다는 척화론을 주장했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-442-04-M-3',
        question: '병자호란에서 항복한 조선이 청과 맺게 된 관계는?',
        choices: [
          '형제 관계',
          '군신 관계',
          '대등한 동맹 관계',
          '중립 관계',
        ],
        correctIndex: 1,
        whyPoints:
            '정묘호란 = 형제, 병자호란 = 군신.',
        why:
            '병자호란에서 항복한 조선은 청과 임금과 신하의 관계를 맺었습니다. 정묘호란 때는 형제 관계였습니다. 대등한 동맹이나 중립은 항복한 나라가 받을 수 있는 관계가 아닙니다.',
      ),
    ],
  );
}
