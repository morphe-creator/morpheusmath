import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 442 연습.
class HistoryPracticeH2442 {
  HistoryPracticeH2442._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-442-01' => t01,
        'HST2-442-02' => t02,
        'HST2-442-03' => t03,
        'HST2-442-04' => t04,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-442-01-P-1',
      question: '광해군이 질병으로 고통받는 백성을 도우려고 간행한 의학서는?',
      choices: [
        '동의보감',
        '향약집성방',
        '의방유취',
        '동의수세보원',
      ],
      correctIndex: 0,
      whyPoints:
          '동의보감 = 허준, 광해군.\n'
          '향약집성방·의방유취는 전기입니다.',
      why:
          '허준의 『동의보감』입니다. 『향약집성방』과 『의방유취』는 세종 대 전후의 의학서입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-01-P-2',
      question: '광해군이 명과 후금 사이에서 취한 외교는?',
      choices: [
        '친명배금',
        '사대만 고수',
        '중립 외교',
        '쇄국',
      ],
      correctIndex: 2,
      whyPoints:
          '광해군 = 중립.\n'
          '친명배금은 인조·서인입니다.',
      why:
          '광해군은 명에 원군을 보내되 후금과 정면 충돌은 피하려 했습니다. 친명배금은 인조반정 이후 서인의 노선입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-01-P-3',
      question: '명이 요청한 원군을 이끌고 갔다가 후금에 항복한 장수는?',
      choices: [
        '강홍립',
        '이순신',
        '권율',
        '임경업',
      ],
      correctIndex: 0,
      whyPoints:
          '강홍립 = 후금 항복.\n'
          '이순신·권율은 왜란입니다.',
      why:
          '광해군은 강홍립에게 전황에 따라 움직이라 했고, 강홍립은 후금에 항복합니다. 이순신과 권율은 임진왜란의 인물입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-01-P-4',
      question: '광해군의 전후 복구로 알맞은 것은?',
      choices: [
        '경국대전을 처음 반포하고 법전을 새로 편찬했다',
        '훈민정음을 창제하고 언문으로 경전을 번역했다',
        '4군 6진을 개척하고 압록강 이북을 차지했다',
        '토지 대장과 호적을 정리하고 성곽·무기를 고쳤다',
      ],
      correctIndex: 3,
      whyPoints:
          '복구 = 양전·호적, 성곽.\n'
          '경국대전·훈민정음은 전기입니다.',
      why:
          '왜란으로 타 버린 장부를 다시 만들고 성벽을 고친 일이 광해군의 복구입니다. 경국대전과 훈민정음, 4군 6진은 조선 전기의 일입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-01-P-5',
      question: '광해군 재위 기간 후금과의 관계로 알맞은 것은?',
      choices: [
        '삼전도에서 후금에 무릎 꿇고 항복했다',
        '직접적인 큰 충돌을 피할 수 있었다',
        '청과 군신 관계를 맺고 조공을 바쳤다',
        '북벌을 단행해 청을 공격했다',
      ],
      correctIndex: 1,
      whyPoints:
          '광해군 = 충돌 회피.\n'
          '삼전도·군신은 병자호란입니다.',
      why:
          '중립 외교 덕분에 광해군 때에는 후금과 정면으로 크게 붙지 않았습니다. 삼전도와 군신 관계는 인조 때 병자호란의 결과입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-01-P-6',
      question: '후금을 세운 인물은?',
      choices: [
        '도요토미 히데요시',
        '도쿠가와 이에야스',
        '누르하치',
        '쿠빌라이',
      ],
      correctIndex: 2,
      whyPoints:
          '후금 = 누르하치.\n'
          '히데요시·이에야스는 일본입니다.',
      why:
          '누르하치가 여진을 모아 후금을 세웁니다. 히데요시는 임진왜란, 이에야스는 에도 막부의 인물입니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-442-02-P-1',
      question: '서인이 광해군을 폐위하고 왕으로 세운 인물은?',
      choices: [
        '인조',
        '효종',
        '선조',
        '중종',
      ],
      correctIndex: 0,
      whyPoints:
          '인조반정 = 인조.\n'
          '중종반정은 연산군 때입니다.',
      why:
          '1623년 서인이 광해군을 몰아내고 인조를 세웁니다. 중종반정은 연산군을 몰아낸 앞 시대의 일입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-02-P-2',
      question: '인조와 서인이 내세운 외교 노선은?',
      choices: [
        '중립 외교',
        '북학',
        '교린',
        '친명배금',
      ],
      correctIndex: 3,
      whyPoints:
          '인조 = 친명배금.\n'
          '중립은 광해군입니다.',
      why:
          '인조와 서인은 명을 가까이하고 후금을 배척했습니다. 광해군의 중립 외교와 방향이 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-02-P-3',
      question: '정묘호란 때 인조가 피란한 곳은?',
      choices: [
        '의주',
        '남한산성',
        '강화도',
        '진주',
      ],
      correctIndex: 2,
      whyPoints:
          '정묘 = 강화도.\n'
          '남한산성은 병자호란입니다.',
      why:
          '정묘호란 때 인조는 강화도로 피합니다. 병자호란 때에는 남한산성으로 들어갑니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-02-P-4',
      question: '정묘호란 이후 후금과 조선이 맺은 관계는?',
      choices: [
        '군신 관계',
        '사대 관계',
        '통신사 관계',
        '형제 관계',
      ],
      correctIndex: 3,
      whyPoints:
          '정묘 = 형제.\n'
          '병자 = 군신입니다.',
      why:
          '정묘호란은 형제 관계로 일단 끝납니다. 청과 군신 관계를 맺는 것은 병자호란입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-02-P-5',
      question: '후금이 정묘호란을 일으키며 내세운 구실은?',
      choices: [
        '광해군의 원수를 갚는다는 것',
        '영창 대군의 원수를 갚는다는 것',
        '명을 치러 가는 길을 빌려 달라는 것',
        '3포를 더 열라는 것',
      ],
      correctIndex: 0,
      whyPoints:
          '구실 = 광해군 보복.\n'
          '영창 대군의 원수와는 다른 이야기입니다.',
      why:
          '후금은 광해군을 보복한다는 명분을 내세웠습니다. 영창 대군의 원수를 갚는다는 말은 사실과 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-02-P-6',
      question: '인조반정에 공을 세우고도 2등 공신에 불만을 품고 난을 일으킨 인물은?',
      choices: [
        '강홍립',
        '이괄',
        '송시열',
        '이완',
      ],
      correctIndex: 1,
      whyPoints:
          '이괄의 난 = 반정 공신의 반란.\n'
          '송시열·이완은 북벌입니다.',
      why:
          '이괄이 난을 일으킨 뒤 일부 무리가 후금으로 가 반정의 부당함을 알립니다. 송시열과 이완은 효종 때 북벌을 주장한 사람들입니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-442-03-P-1',
      question: '청 태종의 침입에 인조가 항복한 곳은?',
      choices: [
        '강화도',
        '의주',
        '행주',
        '삼전도',
      ],
      correctIndex: 3,
      whyPoints:
          '병자 항복 = 삼전도.\n'
          '강화도는 정묘 피란입니다.',
      why:
          '인조는 남한산성에서 버티다 삼전도에서 청에 항복합니다. 강화도는 정묘호란 때의 피란지입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-03-P-2',
      question: '효종 때 청의 수치를 씻고 원수를 갚자고 일어난 운동은?',
      choices: [
        '북학 운동',
        '위정척사',
        '북벌 운동',
        '개화 운동',
      ],
      correctIndex: 2,
      whyPoints:
          '북벌 = 효종, 청을 치자.\n'
          '북학은 청을 배우자입니다.',
      why:
          '효종이 군대를 키우며 북벌을 밀어붙입니다. 북학은 18세기에 청 문물을 받아들이자는 주장입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-03-P-3',
      question: '후금이 청으로 국호를 바꾼 뒤 조선에 요구한 것은?',
      choices: [
        '형제 관계',
        '군신 관계',
        '통신사 파견',
        '국경 무역 중단',
      ],
      correctIndex: 1,
      whyPoints:
          '청의 요구 = 군신.\n'
          '형제는 정묘의 결과입니다.',
      why:
          '청은 황제를 칭하며 조선에 신하가 되라고 요구합니다. 형제 관계는 정묘호란 때 맺은 약속입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-03-P-4',
      question: '병자호란 이후 청에 인질로 끌려간 인물로 알맞은 것은?',
      choices: [
        '영창 대군과 인목 대비',
        '이순신과 권율',
        '소현 세자와 봉림 대군',
        '김종직과 조광조',
      ],
      correctIndex: 2,
      whyPoints:
          '인질 = 소현 세자·봉림 대군.\n'
          '영창 대군은 광해군 때의 일입니다.',
      why:
          '세자와 봉림 대군, 척화 신하와 많은 백성이 청으로 끌려갑니다. 봉림 대군이 뒤에 효종이 됩니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-03-P-5',
      question: '청 문물을 적극 수용해 부국강병을 이루자는 주장은?',
      choices: [
        '북학 운동',
        '북벌 운동',
        '친명배금',
        '위훈 삭제',
      ],
      correctIndex: 0,
      whyPoints:
          '북학 = 청을 배우자.\n'
          '북벌 = 청을 치자입니다.',
      why:
          '18세기 일부 학자가 청의 선진 문물을 배우자고 주장합니다. 북벌은 효종 때 청을 치자는 운동입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-03-P-6',
      question: '병자호란 때 인조가 피란한 곳은?',
      choices: [
        '강화도',
        '남한산성',
        '의주',
        '백운동',
      ],
      correctIndex: 1,
      whyPoints:
          '병자 피란 = 남한산성.\n'
          '정묘는 강화도, 임진은 의주입니다.',
      why:
          '병자호란 때 인조는 남한산성으로 들어갑니다. 정묘호란은 강화도, 임진왜란 때 선조는 의주입니다.',
    ),
  ];

  static const t04 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-442-04-P-1',
      question: '병자호란 때 청과 화의를 맺어 전쟁을 피하자고 주장한 인물은?',
      choices: [
        '김상헌',
        '홍익한',
        '최명길',
        '윤집',
      ],
      correctIndex: 2,
      whyPoints:
          '최명길 = 주화론, 나라와 백성의 보존.',
      why:
          '최명길은 싸우다 나라가 무너지면 명분도 소용없다며 화의를 주장한 주화론의 대표 인물입니다. 김상헌·홍익한·윤집은 청과 끝까지 싸워야 한다고 한 척화론을 주장한 인물입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-04-P-2',
      question: '척화론의 주장으로 알맞은 것은?',
      choices: [
        '청과 화의하여 전쟁을 피해야 한다',
        '청에 먼저 사신을 보내 군신 관계를 맺어야 한다',
        '명과 관계를 끊고 청의 문물을 배워야 한다',
        '명에 대한 의리를 지켜 청과 끝까지 싸워야 한다',
      ],
      correctIndex: 3,
      whyPoints:
          '척화 = 화의를 물리치고 끝까지 싸움.',
      why:
          '척화는 화의를 물리친다는 뜻입니다. 이들은 명에 대한 의리를 중히 여기고 오랑캐에게 굴복할 수 없다고 하여 끝까지 싸우자고 했습니다. 화의하자는 주장이나 군신 관계를 먼저 맺자는 주장은 주화론에 가깝고, 청의 문물을 배우자는 생각은 훗날 북학론에서 나왔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-04-P-3',
      question: '인조가 청에 항복하는 예를 올린 곳은?',
      choices: [
        '삼전도',
        '남한산성',
        '강화도',
        '압록강',
      ],
      correctIndex: 0,
      whyPoints:
          '인조의 항복 = 1637년 삼전도.',
      why:
          '인조는 남한산성에서 버티다 1637년 1월 삼전도에서 청 황제에게 세 번 절하고 아홉 번 머리를 조아렸습니다. 남한산성은 인조가 피신해 싸우던 성이고, 강화도는 청군에게 함락된 곳이며, 압록강은 청군이 건너온 강입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-04-P-4',
      question: '남한산성의 인조가 항복을 결정하게 된 사정으로 알맞은 것은?',
      choices: [
        '명이 대군을 보내 성 밖의 청군을 크게 물리쳤다',
        '식량이 떨어지고 구원군이 오지 못했으며 강화도가 함락되었다',
        '조선군이 성 밖으로 나가 청군을 모두 몰아냈다',
        '청이 먼저 군대를 거두고 화의를 제안해 왔다',
      ],
      correctIndex: 1,
      whyPoints:
          '항복 = 식량 부족, 구원군 실패, 강화도 함락.',
      why:
          '성 안에서는 추위와 식량 부족에 시달렸고, 구원군은 길이 막혀 오지 못했으며 강화도마저 함락되었습니다. 더 버티기 어렵다고 판단한 인조는 항복했습니다. 명의 대군이 와서 이겼거나 조선군이 청군을 몰아냈다면 항복할 까닭이 없고, 청이 먼저 물러나 화의를 제안한 일도 없었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-04-P-5',
      question: '병자호란이 끝난 뒤 인질로 심양에 끌려간 사람들은?',
      choices: [
        '임해군과 순화군',
        '영창대군과 인목 대비',
        '소현세자와 봉림대군',
        '이괄과 한명련',
      ],
      correctIndex: 2,
      whyPoints:
          '인질 = 소현세자·봉림대군(뒷날 효종).',
      why:
          '청은 항복한 조선의 소현세자와 봉림대군(뒷날의 효종)을 인질로 심양에 데려갔습니다. 임해군과 순화군은 임진왜란 때 일본군에 붙잡혔던 왕자이고, 영창대군과 인목 대비는 광해군 때 쫓겨나거나 죽임을 당한 사람이며, 이괄과 한명련은 인조 때 반란을 일으킨 인물입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-442-04-P-6',
      question: '청에 끌려가 끝까지 뜻을 굽히지 않고 처형된 척화론자들을 가리키는 말은?',
      choices: [
        '삼사',
        '삼정',
        '삼강',
        '삼학사',
      ],
      correctIndex: 3,
      whyPoints:
          '삼학사 = 홍익한·윤집·오달제.',
      why:
          '삼학사는 홍익한·윤집·오달제를 말하며, 청에서 처형될 때까지 뜻을 굽히지 않았습니다. 삼사는 사헌부·사간원·홍문관이라는 세 관청이고, 삼정은 전정·군정·환곡이라는 세금 제도이며, 삼강은 유교의 세 가지 기본 도리입니다.',
    ),
  ];
}
