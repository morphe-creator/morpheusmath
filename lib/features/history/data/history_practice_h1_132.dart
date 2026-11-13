import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 132 연습.
class HistoryPracticeH1132 {
  HistoryPracticeH1132._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-132-01' => t01,
        'HST1-132-02' => t02,
        'HST1-132-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-132-01-P-1',
      question: '고려 지배층이 자기 왕을 천자로 여긴 관념은?',
      choices: [
        '나당 동맹',
        '사대',
        '해동천하',
        '골품'
      ],
      correctIndex: 2,
      whyPoints:
          '해동천하 = 고려 왕 = 천자.\n'
          '중국 중심의 세계와 구분.',
      why:
          '고려는 내부적으로 황제 국가의 형식과 자주적인 의식을 사용하면서도, 외교에서는 현실적인 관계를 선택했습니다.',
      wrongReasons: [
        '나당 동맹은 7세기 신라와 당이 맺은 군사 동맹입니다.',
        '사대는 강한 나라를 섬기는 외교 관계를 뜻하며, 고려 왕을 천자로 여긴 관념과는 다릅니다.',
        null,
        '골품은 신라의 혈통 중심 신분 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-01-P-2',
      question: '1차 침입 때 소손녕과 담판하여 강동 6주를 얻은 인물은?',
      choices: [
        '윤관',
        '양규',
        '강감찬',
        '서희'
      ],
      correctIndex: 3,
      whyPoints:
          '1차 = 서희, 강동 6주.\n'
          '동북 9성 = 윤관.',
      why:
          '고구려를 잇는 나라니 압록강 땅이 우리의 옛땅이라고 말합니다.',
      wrongReasons: [
        '윤관은 숙종과 예종 때 별무반을 이끌고 여진을 정벌한 장수입니다.',
        '양규는 거란 2차 침입 때 퇴각하는 거란군을 공격하고 포로를 구한 장수입니다.',
        '강감찬은 거란 3차 침입 때 귀주 대첩을 이끈 장수입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-01-P-3',
      question: '거란 2차 침입의 구실이 된 일은?',
      choices: [
        '강조의 정변',
        '서희의 담판',
        '윤관의 여진 정벌',
        '이자겸의 금 사대'
      ],
      correctIndex: 0,
      whyPoints:
          '2차 = 강조가 목종을 폐하고 현종을 세움.',
      why:
          '거란이 신하가 임금을 해친 일을 내세워 다시 내려옵니다.',
      wrongReasons: [
        null,
        '서희의 담판은 거란 1차 침입 때 강동 6주를 확보한 사건입니다.',
        '윤관의 여진 정벌은 거란 2차 침입의 구실이 아니라 12세기 여진과의 전쟁입니다.',
        '이자겸이 금의 사대 요구를 받아들인 일은 거란 2차 침입보다 뒤의 사건입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-01-P-4',
      question: '2차 때 개경이 떨어진 뒤 현종이 피란한 곳은?',
      choices: [
        '안동',
        '나주',
        '서경',
        '철원'
      ],
      correctIndex: 1,
      whyPoints:
          '현종 피란 = 나주.',
      why:
          '거란군이 개경을 점령하자 현종은 남쪽으로 피란해 나주에 머물렀습니다.',
      wrongReasons: [
        '안동은 현종의 대표적인 피란지가 아닙니다.',
        null,
        '서경은 고려의 서쪽 수도로, 현종이 2차 침입 때 피란한 최종 장소가 아닙니다.',
        '철원은 고려 태조가 수도를 송악으로 옮기기 전 궁예가 사용한 도읍입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-01-P-5',
      question: '2차 때 물러가는 거란군을 치고 포로를 구한 장수는?',
      choices: [
        '서희',
        '강조',
        '양규',
        '소배압'
      ],
      correctIndex: 2,
      whyPoints:
          '양규 = 퇴로·포로.\n'
          '강조 = 침입 구실.',
      why:
          '현종의 친조 약속이 철수의 계기가 되고, 양규가 그 길을 칩니다.',
      wrongReasons: [
        '서희는 거란 1차 침입 때 소손녕과 담판해 강동 6주를 얻은 인물입니다.',
        '강조는 거란 2차 침입의 구실이 된 정변을 일으킨 인물입니다.',
        null,
        '소배압은 거란 3차 침입을 이끈 장수로, 양규가 활약한 2차 침입의 장수가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-01-P-6',
      question: '예성강 하구의 국제 무역항은?',
      choices: [
        '울산항',
        '청해진',
        '당항성',
        '벽란도'
      ],
      correctIndex: 3,
      whyPoints:
          '벽란도 = 예성강, 개경 근처.',
      why:
          '송·일본·아라비아 상인이 오고, 코리아라는 이름이 서방까지 갑니다.',
      wrongReasons: [
        '울산항은 신라 시대 국제 무역항으로, 고려 예성강 하구의 항구가 아닙니다.',
        '청해진은 장보고가 설치한 신라의 해상 무역 기지입니다.',
        '당항성은 신라가 중국과 교류할 때 이용한 항구입니다.',
        null,
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-132-02-P-1',
      question: '거란 3차 침입 때 귀주에서 크게 이긴 인물은?',
      choices: [
        '강감찬',
        '서희',
        '양규',
        '윤관'
      ],
      correctIndex: 0,
      whyPoints:
          '3차 = 강감찬, 귀주 1019.\n'
          '1차 서희, 2차 양규.',
      why:
          '소배압의 10만 대군을 귀주에서 꺾습니다.',
      wrongReasons: [
        null,
        '서희는 거란 1차 침입 때 외교 담판으로 강동 6주를 얻은 인물입니다.',
        '양규는 거란 2차 침입 때 퇴각하는 거란군을 공격했습니다.',
        '윤관은 숙종과 예종 때 여진을 정벌한 장수입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-02-P-2',
      question: '3차 침입의 거란 장수는?',
      choices: [
        '소손녕',
        '소배압',
        '아골타',
        '척준경'
      ],
      correctIndex: 1,
      whyPoints:
          '3차 = 소배압.\n'
          '1차 = 소손녕.',
      why:
          '소손녕은 서희와 담판한 1차의 장수입니다.',
      wrongReasons: [
        '소손녕은 거란 1차 침입 때 서희와 담판한 장수입니다.',
        null,
        '아골타는 여진족이 세운 금의 건국자입니다.',
        '척준경은 고려의 무장으로, 거란 3차 침입을 이끈 장수가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-02-P-3',
      question: '개경을 두른 외성과 국경에 이은 긴 성의 짝은?',
      choices: [
        '강동 6주, 동북 9성',
        '천리장성, 나성',
        '나성, 천리장성',
        '광군, 별무반'
      ],
      correctIndex: 2,
      whyPoints:
          '나성 = 개경.\n'
          '천리장성 = 압록강~도련포.',
      why:
          '나성은 개경을 둘러싼 성이고, 천리장성은 북쪽 국경 방어를 위해 쌓은 긴 성입니다.',
      wrongReasons: [
        '강동 6주는 서희의 외교 담판으로 확보한 지역이고, 동북 9성은 윤관이 여진을 정벌한 뒤 쌓은 성입니다.',
        '천리장성은 국경의 성이고, 나성은 개경을 둘러싼 성입니다.',
        null,
        '광군과 별무반은 군사 조직으로, 성곽의 짝이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-02-P-4',
      question: '고려 천리장성을 쌓은 때로 알맞은 것은?',
      choices: [
        '원 간섭기',
        '여진 정벌 이후에만',
        '태조 즉위 직후만',
        '거란 침입 이후'
      ],
      correctIndex: 3,
      whyPoints:
          '천리장성 = 거란 전쟁 뒤 국방.\n'
          '여진 뒤가 아님.',
      why:
          '고구려 영류왕의 천리장성과도 다른 성입니다.',
      wrongReasons: [
        '원 간섭기는 고려가 몽골의 지배를 받은 시기로, 천리장성 축조 시기와 다릅니다.',
        '여진 정벌 이후에는 동북 9성이 축조되었고, 천리장성은 거란 침입 이후의 국방 정비와 관련됩니다.',
        '태조 즉위 직후에는 천리장성이 완성되지 않았습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-02-P-5',
      question: '거란과 물건을 나누려고 국경에 둔 시장은?',
      choices: [
        '각장',
        '개시',
        '후시',
        '벽란도'
      ],
      correctIndex: 0,
      whyPoints:
          '각장 = 국경 시장.\n'
          '개시·후시 = 조선.',
      why:
          '벽란도는 예성강의 국제항입니다. 각장은 북쪽 국경의 장입니다.',
      wrongReasons: [
        null,
        '개시는 조선 시대에 국경에서 공식적으로 연 무역 시장입니다.',
        '후시는 조선 시대에 사신 왕래를 계기로 열린 비공식 무역 시장입니다.',
        '벽란도는 예성강 하구의 국제 무역항으로, 거란과의 국경 시장이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-02-P-6',
      question: '거란 침입 뒤 부처의 힘으로 북쪽을 막겠다는 마음으로 새긴 것은?',
      choices: [
        '팔만대장경',
        '초조대장경',
        '직지심체요절',
        '훈요 10조'
      ],
      correctIndex: 1,
      whyPoints:
          '초조대장경 = 거란 뒤 첫 대장경.',
      why:
          '팔만대장경은 몽골 침입을 이겨 내고자 조성한 고려의 불교 경판입니다.',
      wrongReasons: [
        '팔만대장경은 몽골 침입 때 조성된 대장경으로, 거란 침입 뒤 처음 만든 대장경이 아닙니다.',
        null,
        '직지심체요절은 고려 말에 간행된 금속 활자본입니다.',
        '훈요 10조는 고려 태조가 후대 왕에게 남긴 정치적 유훈입니다.',
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-132-03-P-1',
      question: '숙종 때 윤관이 여진의 기병에 맞서자고 편성한 부대는?',
      choices: [
        '삼별초',
        '광군',
        '별무반',
        '2군 6위'
      ],
      correctIndex: 2,
      whyPoints:
          '별무반 = 윤관, 여진.\n'
          '광군 = 거란 대비.',
      why:
          '신기군·신보군·항마군입니다.',
      wrongReasons: [
        '삼별초는 무신 정권 때 조직된 군사 집단으로, 윤관이 여진에 맞서 편성한 부대가 아닙니다.',
        '광군은 거란의 침입에 대비해 정종 때 편성한 군사 조직입니다.',
        null,
        '2군과 6위는 고려의 중앙군으로, 별무반과 구성과 목적이 다릅니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-03-P-2',
      question: '별무반을 이끌고 여진을 정벌한 때의 왕으로 알맞은 것은?',
      choices: [
        '인종',
        '숙종',
        '광종',
        '예종'
      ],
      correctIndex: 3,
      whyPoints:
          '건의·편성 = 숙종.\n'
          '정벌 = 예종.',
      why:
          '숙종이 군대를 짜고, 예종이 국경을 넘어 칩니다.',
      wrongReasons: [
        '인종은 윤관이 여진을 정벌한 시기보다 뒤의 왕입니다.',
        '숙종은 별무반 편성을 명령했지만, 실제 여진 정벌은 예종 때 이루어졌습니다.',
        '광종은 과거제와 노비안검법을 실시한 왕으로, 별무반 정벌과 관련이 없습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-03-P-3',
      question: '윤관이 여진을 몰아내고 쌓았다가 돌려준 성은?',
      choices: [
        '동북 9성',
        '강동 6주',
        '나성',
        '천리장성'
      ],
      correctIndex: 0,
      whyPoints:
          '동북 9성 = 윤관, 곧 반환.\n'
          '강동 6주 = 서희, 외교.',
      why:
          '수비가 어렵고 여진이 조공을 약속하자 약 1년 만에 내줍니다.',
      wrongReasons: [
        null,
        '강동 6주는 서희가 거란과의 외교 담판으로 확보한 지역입니다.',
        '나성은 개경을 둘러싼 성으로, 윤관이 여진을 정벌하고 반환한 성이 아닙니다.',
        '천리장성은 거란 침입 이후 북쪽 국경에 쌓은 방어 시설입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-03-P-4',
      question: '금이 커질 때 고려가 확보한 압록강 유역의 요지는?',
      choices: [
        '강동 6주',
        '보주',
        '벽란도',
        '완산주'
      ],
      correctIndex: 1,
      whyPoints:
          '보주 = 압록강 요지, 금의 확장 틈.',
      why:
          '요가 흔들릴 때 실리를 취한 땅입니다.',
      wrongReasons: [
        '강동 6주는 서희의 담판으로 확보한 땅으로, 보주와 구별됩니다.',
        null,
        '벽란도는 예성강 하구의 국제 무역항입니다.',
        '완산주는 견훤이 후백제를 세운 지역으로, 압록강 유역의 요지가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-03-P-5',
      question: '인종 때 금의 사대 요구를 수용한 인물은?',
      choices: [
        '윤관',
        '김부식',
        '이자겸',
        '묘청'
      ],
      correctIndex: 2,
      whyPoints:
          '사대 = 이자겸, 정권 유지.\n'
          '김부식 = 묘청의 난 진압.',
      why:
          '예종 때 형제 관계는 거부하고, 인종 때 군신 관계를 받습니다.',
      wrongReasons: [
        '윤관은 여진 정벌과 동북 9성 축조에 참여한 장수로, 금의 사대 요구를 수용한 인물이 아닙니다.',
        '김부식은 묘청의 난을 진압한 인물로, 금에 대한 사대 외교를 주도한 인물로 보기는 어렵습니다.',
        null,
        '묘청은 금 정벌과 서경 천도를 주장하며 금에 대한 사대에 반대한 인물입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-132-03-P-6',
      question: '별무반의 구성으로 알맞은 것은?',
      choices: [
        '9서당과 10정',
        '2군과 6위',
        '주현군과 주진군',
        '신기군·신보군·항마군'
      ],
      correctIndex: 3,
      whyPoints:
          '신기 = 기병, 신보 = 보병, 항마 = 승병.',
      why:
          '여진의 기병에 맞설 세 갈래입니다.',
      wrongReasons: [
        '9서당과 10정은 통일 신라의 중앙군과 지방군 편제입니다.',
        '2군과 6위는 고려의 중앙군으로, 별무반의 세 부대와 다릅니다.',
        '주현군과 주진군은 고려의 지방군으로, 별무반의 구성 요소가 아닙니다.',
        null,
      ],
    ),
  ];
}




