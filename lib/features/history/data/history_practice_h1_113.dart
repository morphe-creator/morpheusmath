import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 113 연습.
class HistoryPracticeH1113 {
  HistoryPracticeH1113._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-113-01' => t01,
        'HST1-113-02' => t02,
        'HST1-113-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-113-01-P-1',
      question: '수 양제의 별동대를 살수에서 무찌른 인물은?',
      choices: [
        '을지문덕',
        '양만춘',
        '계백',
        '김유신'
      ],
      correctIndex: 0,
      whyPoints:
          '살수 = 을지문덕.',
      why:
          '평양을 노린 30만 별동이 유도 작전에 말려 살수에서 무너집니다.',
      wrongReasons: [
        null,
        '양만춘은 안시성 전투에서 당 태종의 공격을 막아 낸 인물입니다.',
        '계백은 백제 말기 황산벌 전투를 지휘한 장군입니다.',
        '김유신은 신라의 장군으로 삼국 통일 전쟁에 참여했습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-01-P-2',
      question: '당 태종의 공격을 막아 낸 성은?',
      choices: [
        '대야성',
        '안시성',
        '사비성',
        '주류성'
      ],
      correctIndex: 1,
      whyPoints:
          '안시성 = 함락되지 않음.',
      why:
          '요동의 다른 성은 떨어졌으나 안시성은 남았습니다.',
      wrongReasons: [
        '대야성은 신라의 성으로, 당 태종의 고구려 원정과는 관련이 없습니다.',
        null,
        '사비성은 백제의 왕도로, 나당 연합군의 공격으로 함락되었습니다.',
        '주류성은 백제 부흥 운동의 거점으로, 당 태종의 공격보다 뒤 시기의 사건입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-01-P-3',
      question: '영류왕을 죽이고 대막리지가 된 인물은?',
      choices: [
        '대조영',
        '을지문덕',
        '연개소문',
        '김춘추'
      ],
      correctIndex: 2,
      whyPoints:
          '연개소문 = 642 정변·대막리지.',
      why:
          '연개소문은 642년 정변으로 영류왕을 제거하고 대막리지가 되었습니다. 당에 대한 강경책을 주장하며 권력을 장악했습니다.',
      wrongReasons: [
        '대조영은 고구려 멸망 뒤 발해를 세운 인물입니다.',
        '을지문덕은 살수 대첩에서 수나라의 공격을 물리친 장군입니다.',
        null,
        '김춘추는 신라의 왕으로, 나당 동맹을 추진한 인물입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-01-P-4',
      question: '김춘추가 당에 들어가 나당 동맹을 맺은 해는?',
      choices: [
        '668년 평양 함락 때',
        '642년 대야성 직후',
        '612년 살수 직후',
        '648년(안시성 패전 뒤)'
      ],
      correctIndex: 3,
      whyPoints:
          '나당 동맹 = 648, 진덕여왕 2년.',
      why:
          '643년 당이 동맹을 거절한 뒤, 645년 안시성 실패를 겪고 나서야 648년 김춘추의 입당으로 동맹이 성사됩니다.',
      wrongReasons: [
        '668년은 고구려가 멸망한 해로, 나당 동맹이 맺어진 뒤입니다.',
        '642년은 대야성 함락과 김춘추의 외교 활동이 시작된 시기이지만, 동맹 체결 연도는 아닙니다.',
        '612년은 살수 대첩이 일어난 해로, 수나라와 고구려의 전쟁에 해당합니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-01-P-5',
      question: '대야성 함락이 김춘추에게 준 영향으로 알맞은 것은?',
      choices: [
        '사위 내외가 죽자 백제에 대한 적개심으로 원군을 청했다',
        '즉시 발해를 세웠다',
        '녹읍을 폐지했다',
        '화랑도를 해산했다'
      ],
      correctIndex: 0,
      whyPoints:
          '대야성 = 김품석 부부.',
      why:
          '고구려에 동맹을 청했다가 거절당하자 당으로 갑니다.',
      wrongReasons: [
        null,
        '발해 건국은 대조영이 고구려 멸망 뒤인 7세기 말에 추진한 일입니다.',
        '녹읍 폐지는 신문왕 때 왕권을 강화하기 위해 시행한 정책입니다.',
        '화랑도 해산은 대야성 함락의 직접적인 결과가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-01-P-6',
      question: '수 문제가 고구려를 친 직접 계기는?',
      choices: [
        '나당 동맹',
        '영양왕의 요서 선제 공격',
        '금관가야 병합',
        '위화도 회군'
      ],
      correctIndex: 1,
      whyPoints:
          '요서 선제 공격.',
      why:
          '수 통일 이후 압박이 커지자 고구려가 먼저 요서를 칩니다.',
      wrongReasons: [
        '나당 동맹은 7세기 신라와 당 사이에 맺어진 관계로, 수 문제의 침입보다 뒤의 일입니다.',
        null,
        '금관가야 병합은 법흥왕 때 신라가 가야 지역을 병합한 사건입니다.',
        '위화도 회군은 14세기 고려 말에 일어난 사건입니다.',
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-113-02-P-1',
      question: '계백이 신라군을 막다 패한 전투는?',
      choices: [
        '안시성',
        '살수 대첩',
        '황산벌',
        '매소성'
      ],
      correctIndex: 2,
      whyPoints:
          '황산벌 = 계백.',
      why:
          '이 패배 뒤 사비가 떨어지고 백제가 멸망합니다.',
      wrongReasons: [
        '안시성 전투는 고구려가 당 태종의 공격을 막아 낸 전투입니다.',
        '살수 대첩은 을지문덕이 수나라 군대를 물리친 전투입니다.',
        null,
        '매소성 전투는 나당 전쟁 때 신라가 당군을 물리친 전투입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-02-P-2',
      question: '복신·도침이 부여풍을 왕으로 추대한 성은?',
      choices: [
        '대야성',
        '임존성',
        '안시성',
        '주류성'
      ],
      correctIndex: 3,
      whyPoints:
          '주류성 = 복신·도침.\n'
          '임존성 = 흑치상지.',
      why:
          '3년여 항전 뒤 내분으로 무너집니다.',
      wrongReasons: [
        '대야성은 신라의 성으로, 백제 부흥 운동의 중심지는 아닙니다.',
        '임존성은 흑치상지가 군사를 일으킨 곳입니다.',
        '안시성은 고구려가 당 태종의 공격을 막아 낸 성입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-02-P-3',
      question: '흑치상지가 군사를 일으킨 성은?',
      choices: [
        '임존성',
        '주류성',
        '사비성',
        '평양성'
      ],
      correctIndex: 0,
      whyPoints:
          '임존성 = 흑치상지.',
      why:
          '주류성과 연계하다 내분에 실망해 당에 투항합니다.',
      wrongReasons: [
        null,
        '주류성은 복신과 도침이 부여풍을 왕으로 추대한 백제 부흥 운동의 거점입니다.',
        '사비성은 백제의 왕도로, 나당 연합군에게 함락되었습니다.',
        '평양성은 고구려의 왕도로, 흑치상지의 활동 지역과 다릅니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-02-P-4',
      question: '나당 전쟁에서 신라가 당을 물리친 전투의 짝은?',
      choices: [
        '살수와 안시성',
        '매소성과 기벌포',
        '황산벌과 백강',
        '관산성과 대야성'
      ],
      correctIndex: 1,
      whyPoints:
          '매소성·기벌포 = 나당 전쟁.',
      why:
          '676년 대동강 이남을 확보합니다.',
      wrongReasons: [
        '살수와 안시성은 각각 수나라와 당나라의 고구려 침입을 막아 낸 전투입니다.',
        null,
        '황산벌은 백제 멸망 과정의 전투이고, 백강 전투는 백제 부흥 운동과 관련된 전투입니다.',
        '관산성은 6세기 신라와 백제의 전투이고, 대야성은 신라의 성입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-02-P-5',
      question: '삼국 통일을 완성한 왕은?',
      choices: [
        '신문왕',
        '태종 무열왕',
        '문무왕',
        '진흥왕'
      ],
      correctIndex: 2,
      whyPoints:
          '통일 = 문무왕.\n'
          '무열왕은 진골 왕통의 시작.',
      why:
          '무열왕이 백제와 고구려 정복의 기반을 마련했고, 문무왕이 나당 전쟁에서 당군을 몰아내 통일을 완성했습니다.',
      wrongReasons: [
        '신문왕은 통일 뒤 왕권 강화와 제도 정비를 추진한 왕입니다.',
        '태종 무열왕은 백제 정복을 이끌었지만, 당군을 몰아낸 통일의 완성은 문무왕 때 이루어졌습니다.',
        null,
        '진흥왕은 신라의 영토를 크게 넓혔지만 삼국 통일을 완성한 왕은 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-02-P-6',
      question: '당이 고구려 옛 땅에 둔 지배 기구는?',
      choices: [
        '통감부',
        '웅진 도독부',
        '정동행성',
        '안동 도호부'
      ],
      correctIndex: 3,
      whyPoints:
          '안동 도호부 = 고구려 고지.\n'
          '웅진 도독부는 백제 고지.',
      why:
          '신라가 이 기구들을 밀어 내는 전쟁이 나당 전쟁입니다.',
      wrongReasons: [
        '통감부는 1905년 일본이 대한 제국에 설치한 식민 통치 기구입니다.',
        '웅진 도독부는 당이 백제 옛 땅에 설치한 지배 기구입니다.',
        '정동행성은 원이 고려의 내정과 일본 원정을 위해 설치한 기구입니다.',
        null,
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-113-03-P-1',
      question: '김흠돌의 난을 진압하고 녹읍을 폐지한 왕은?',
      choices: [
        '신문왕',
        '문무왕',
        '무열왕',
        '선왕'
      ],
      correctIndex: 0,
      whyPoints:
          '신문왕 = 진골 숙청·관료전.',
      why:
          '국학을 두고 왕에게 충성할 인재를 기릅니다.',
      wrongReasons: [
        null,
        '문무왕은 삼국 통일 과정의 왕으로, 김흠돌의 난 진압과 녹읍 폐지는 신문왕 때의 일입니다.',
        '무열왕은 신라 최초의 진골 출신 왕으로, 신문왕보다 앞선 시기의 왕입니다.',
        '선왕은 발해의 왕으로, 신라의 녹읍 폐지와 관련이 없습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-03-P-2',
      question: '녹읍을 폐지한 뒤 관리에게 준 토지는?',
      choices: [
        '식읍',
        '관료전',
        '과전',
        '직전'
      ],
      correctIndex: 1,
      whyPoints:
          '관료전 = 조세만.\n'
          '녹읍은 노동력까지.',
      why:
          '귀족의 경제적 기반을 줄여 왕권을 세우는 토지입니다.',
      wrongReasons: [
        '식읍은 국가가 공신이나 왕족에게 지급한 토지와 그 지역의 조세 수취권입니다.',
        null,
        '과전은 고려 말과 조선 초에 관리에게 지급한 토지입니다.',
        '직전은 조선 세조 때 현직 관리에게만 지급한 토지입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-03-P-3',
      question: '통일 신라가 지방 세력 자제를 왕경에 살게 한 제도는?',
      choices: [
        '사심관',
        '기인',
        '상수리',
        '담로'
      ],
      correctIndex: 2,
      whyPoints:
          '상수리 = 통일 신라, 왕경에 거주.',
      why:
          '지방 세력의 자제를 왕경에 머물게 해 지방 세력을 통제했습니다. 기인은 고려의 제도입니다.',
      wrongReasons: [
        '사심관은 고려 태조 때 지방 호족을 통제하기 위해 시행한 제도입니다.',
        '기인은 고려 시대에 지방 세력의 자제를 개경에 머물게 한 제도입니다.',
        null,
        '담로는 백제가 지방에 왕족을 파견해 통치한 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-03-P-4',
      question: '발해를 세운 인물은?',
      choices: [
        '대광현',
        '문왕',
        '장문휴',
        '대조영'
      ],
      correctIndex: 3,
      whyPoints:
          '대조영 698 동모산(처음 국호는 진).',
      why:
          '대조영은 고구려 유민과 말갈 세력을 이끌고 698년 동모산에서 나라를 세웠습니다. 국호는 처음에 진이었고, 713년 발해로 바뀌었습니다.',
      wrongReasons: [
        '대광현은 발해의 마지막 왕 대인선의 세자로, 고려에 귀순한 인물입니다.',
        '문왕은 대조영의 뒤를 이은 발해의 왕으로 수도를 옮기고 체제를 정비했습니다.',
        '장문휴는 발해 무왕 때 당의 등주를 공격한 장군입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-03-P-5',
      question: '당과 친선하며 중앙 통치 체제를 정비한 발해 왕은?',
      choices: [
        '문왕',
        '무왕',
        '선왕',
        '고왕'
      ],
      correctIndex: 0,
      whyPoints:
          '문왕 = 친선·신라도.\n'
          '무왕은 등주 공격.',
      why:
          '문왕은 당과 친선 관계를 맺고 당의 문물을 받아들이며 발해의 중앙 통치 체제를 정비했습니다.',
      wrongReasons: [
        null,
        '무왕은 당과 대립하며 장문휴에게 등주를 공격하게 한 왕입니다.',
        '선왕은 발해의 전성기를 이끈 왕으로, 영토를 크게 넓혔습니다.',
        '고왕은 발해를 세운 대조영을 가리키며, 문왕보다 앞선 왕입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-113-03-P-6',
      question: '발해에서 왕명을 집행하고 대내상이 국정을 총괄한 기구는?',
      choices: [
        '중대성',
        '정당성',
        '중정대',
        '주자감'
      ],
      correctIndex: 1,
      whyPoints:
          '정당성 = 집행·대내상.\n'
          '중정대는 감찰입니다.',
      why:
          '발해는 당의 3성 6부를 참고해 중앙 관제를 마련했습니다. 정당성의 대내상이 국정을 총괄했고, 중정대는 감찰을 담당했습니다.',
      wrongReasons: [
        '중대성은 발해의 중앙 관서 가운데 하나이지만 대내상이 국정을 총괄한 기구는 아닙니다.',
        null,
        '중정대는 관리와 사회를 감찰하는 기구입니다.',
        '주자감은 발해의 교육 기관으로, 중앙 행정을 총괄하지 않았습니다.',
      ],
    ),
  ];
}




