import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 134 연습.
class HistoryPracticeH1134 {
  HistoryPracticeH1134._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-134-01' => t01,
        'HST1-134-02' => t02,
        'HST1-134-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-134-01-P-1',
      question: '고려가 원의 사위 나라가 된 관계를 무엇이라 하는가?',
      choices: [
        '해동천하',
        '나당 동맹',
        '부마국',
        '금 사대'
      ],
      correctIndex: 2,
      whyPoints:
          '부마국 = 태자가 원 공주와 혼인.',
      why:
          '왕자는 원에서 자란 뒤 돌아와 왕이 됩니다.',
      wrongReasons: [
        '해동천하는 고려 왕을 천자로 여긴 고려의 자주적 세계관입니다.',
        '나당 동맹은 신라와 당 사이의 군사 동맹입니다.',
        null,
        '금 사대는 고려가 금을 상국으로 받든 외교 관계를 가리킵니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-01-P-2',
      question: '원 간섭기 왕실 용어 격하로 알맞은 것은?',
      choices: [
        '세자를 태자로 올렸다',
        '전하를 폐하로 올렸다',
        '충선왕을 황제라 불렀다',
        '폐하를 전하, 태자를 세자로 낮추었다'
      ],
      correctIndex: 3,
      whyPoints:
          '격하 = 폐하→전하, 태자→세자.',
      why:
          '조·종 대신 충○왕이라 부릅니다.',
      wrongReasons: [
        '원 간섭기에는 세자를 태자로 높인 것이 아니라 태자를 세자로 낮추었습니다.',
        '폐하는 황제에게, 전하는 국왕에게 사용하는 호칭이므로 전하를 폐하로 올린 것이 아닙니다.',
        '충선왕은 원 간섭기의 고려 왕으로, 황제라고 불린 인물이 아닙니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-01-P-3',
      question: '2성 6부와 중추원이 원 간섭기에 바뀐 이름은?',
      choices: [
        '첨의부·4사, 밀직사',
        '정당성·선조성, 중방',
        '의정부·6조, 승정원',
        '교정도감, 정방'
      ],
      correctIndex: 0,
      whyPoints:
          '2성 6부 → 첨의부·4사.\n'
          '중추원 → 밀직사.',
      why:
          '도평의사사는 도병마사가 커진 회의로, 충렬왕 때 이름이 바뀝니다.',
      wrongReasons: [
        null,
        '정당성·선조성은 발해의 중앙 관서이고, 중방은 무신 정변 이후의 회의 기구입니다.',
        '의정부·6조·승정원은 조선의 중앙 관제입니다.',
        '교정도감과 정방은 무신 정권의 권력 기구입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-01-P-4',
      question: '일본 원정 실패 뒤에도 남겨 고려 내정을 간섭한 기구는?',
      choices: [
        '삼별초',
        '정동행성',
        '전민변정도감',
        '만권당'
      ],
      correctIndex: 1,
      whyPoints:
          '정동행성 = 일본 원정 → 내정 간섭.',
      why:
          '정동행성은 원의 일본 원정 준비를 위해 설치되었지만, 원정 실패 뒤에도 고려의 내정을 간섭하는 기구로 남았습니다.',
      wrongReasons: [
        '삼별초는 개경 환도에 반대해 진도와 제주에서 항전한 군사 집단입니다.',
        null,
        '전민변정도감은 신돈이 토지와 노비 문제를 바로잡기 위해 설치한 기구입니다.',
        '만권당은 충선왕이 원의 연경에 세운 학문 교류 공간입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-01-P-5',
      question: '원이 철령 이북을 직접 지배하려고 둔 기구는?',
      choices: [
        '탐라총관부',
        '동녕부',
        '쌍성총관부',
        '정방'
      ],
      correctIndex: 2,
      whyPoints:
          '쌍성 = 철령 이북.\n'
          '동녕 = 서경, 탐라 = 제주.',
      why:
          '공민왕은 반원 자주 정책을 추진하며 원이 차지했던 영토를 되찾았습니다.',
      wrongReasons: [
        '탐라총관부는 제주 지역에 설치된 원의 지배 기구입니다.',
        '동녕부는 서경 지역에 설치된 원의 지배 기구입니다.',
        null,
        '정방은 최우가 설치한 인사 행정 기구입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-01-P-6',
      question: '원에 바칠 매를 기른 관청은?',
      choices: [
        '흑창',
        '정방',
        '서방',
        '응방'
      ],
      correctIndex: 3,
      whyPoints:
          '응방 = 해동청(매).\n'
          '정방 = 최우의 인사.',
      why:
          '다루가치는 감찰관입니다.',
      wrongReasons: [
        '흑창은 고려 태조 때 빈민 구제를 위해 설치한 기관입니다.',
        '정방은 최우가 인사권을 행사하기 위해 설치한 기구입니다.',
        '서방은 최우가 문신을 등용해 자문을 받은 기구입니다.',
        null,
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-134-02-P-1',
      question: '원 간섭기에 원을 배경으로 등장한 지배 세력은?',
      choices: [
        '권문세족',
        '신진 사대부',
        '사림',
        '6두품'
      ],
      correctIndex: 0,
      whyPoints:
          '권문세족 = 음서·대농장.\n'
          '신진 사대부 = 과거·공민왕 개혁.',
      why:
          '통역·환관·응방에 문벌·무신 가문이 더해집니다.',
      wrongReasons: [
        null,
        '신진 사대부는 성리학과 과거를 바탕으로 성장해 권문세족과 대립한 세력입니다.',
        '사림은 조선 시대에 성장한 성리학자 집단입니다.',
        '6두품은 신라의 골품제 신분입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-02-P-2',
      question: '공민왕이 숙청한 친원 세력의 대표는?',
      choices: [
        '신돈',
        '기철',
        '이제현',
        '정몽주'
      ],
      correctIndex: 1,
      whyPoints:
          '기철 = 기황후 오라비, 친원.\n'
          '신돈 = 전민변정도감.',
      why:
          '공민왕은 원의 세력이 약해지자 기철을 비롯한 친원 세력을 제거하며 반원 개혁을 시작했습니다.',
      wrongReasons: [
        '신돈은 전민변정도감을 맡아 토지와 노비 문제를 개혁한 승려입니다.',
        null,
        '이제현은 고려의 유학자이자 정치가로, 기철과 같은 친원 세력의 대표가 아닙니다.',
        '정몽주는 고려 왕조를 유지하려 한 온건 개혁파 신진 사대부입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-02-P-3',
      question: '공민왕이 공격하여 철령 이북을 되찾은 원의 지배 기구는?',
      choices: [
        '탐라총관부',
        '동녕부',
        '쌍성총관부',
        '정동행성'
      ],
      correctIndex: 2,
      whyPoints:
          '쌍성 = 철령 이북, 공민왕.\n'
          '동녕·탐라 = 충렬왕 때 반환.',
      why:
          '유인우가 화주 일대를 수복합니다.',
      wrongReasons: [
        '탐라총관부는 제주 지역에 설치된 원의 지배 기구입니다.',
        '동녕부는 서경 지역에 설치된 원의 지배 기구로, 철령 이북은 쌍성총관부 관할이었습니다.',
        null,
        '정동행성은 원의 일본 원정과 고려 내정 간섭에 관련된 기구입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-02-P-4',
      question: '신돈을 등용해 빼앗긴 토지와 노비를 되돌리려 둔 기구는?',
      choices: [
        '교정도감',
        '정방',
        '응방',
        '전민변정도감'
      ],
      correctIndex: 3,
      whyPoints:
          '전민변정도감 = 신돈, 토지·노비 환원.',
      why:
          '정방 폐지로 인사권을 왕에게 되돌린 일과 짝입니다.',
      wrongReasons: [
        '교정도감은 최충헌이 설치한 무신 정권의 최고 권력 기구입니다.',
        '정방은 최우가 설치한 인사권 행사 기구로, 토지와 노비를 바로잡는 기관이 아닙니다.',
        '응방은 원에 바칠 매를 기르던 기관입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-02-P-5',
      question: '공민왕이 내정 간섭의 실무 기구로 폐지한 것은?',
      choices: [
        '정동행성이문소',
        '중서문하성',
        '성균관',
        '만권당'
      ],
      correctIndex: 0,
      whyPoints:
          '이문소 = 내정 간섭 실무.\n'
          '정동행성 자체는 일본 원정용으로 설치.',
      why:
          '공민왕은 정동행성 자체와 구별되는 내정 간섭 기관인 이문소를 폐지했습니다.',
      wrongReasons: [
        null,
        '중서문하성은 고려의 중앙 행정 기구로, 공민왕이 내정 간섭을 없애기 위해 폐지한 기관이 아닙니다.',
        '성균관은 유교 교육 기관으로, 내정 간섭의 실무 기구가 아닙니다.',
        '만권당은 충선왕이 원의 연경에 세운 학문 교류 공간입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-02-P-6',
      question: '성균관과 과거를 정비해 키운 세력은?',
      choices: [
        '권문세족',
        '신진 사대부',
        '삼별초',
        '향리'
      ],
      correctIndex: 1,
      whyPoints:
          '신진 사대부 = 과거·성리학.\n'
          '권문세족 = 음서.',
      why:
          '신진 사대부는 성균관에서 성리학을 공부하고 과거를 통해 관직에 진출하며 성장했습니다.',
      wrongReasons: [
        '권문세족은 음서와 대농장을 기반으로 성장한 원 간섭기의 지배 세력입니다.',
        null,
        '삼별초는 몽골에 항전한 군사 집단입니다.',
        '향리는 지방 행정 실무를 담당한 계층으로, 성균관과 과거를 통해 성장한 세력이 아닙니다.',
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-134-03-P-1',
      question: '홍건적 2차 침입 때 공민왕이 피란한 곳은?',
      choices: [
        '강화도',
        '나주',
        '안동',
        '진도'
      ],
      correctIndex: 2,
      whyPoints:
          '홍건적 2차 = 개경 함락, 안동.\n'
          '나주 = 현종, 거란 2차.',
      why:
          '원의 토벌을 피해 넘어온 한족 반란군입니다.',
      wrongReasons: [
        '강화도는 몽골 침입 때 고려가 천도한 곳입니다.',
        '나주는 거란 2차 침입 때 현종이 피란한 곳입니다.',
        null,
        '진도는 개경 환도 이후 삼별초가 이동해 항전한 곳입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-03-P-2',
      question: '화포로 왜구의 배를 태운 전투와 인물의 짝은?',
      choices: [
        '황산, 최영',
        '관음포, 최무선',
        '홍산, 박위',
        '진포 전투, 최무선'
      ],
      correctIndex: 3,
      whyPoints:
          '진포 = 최무선, 화포.\n'
          '홍산 = 최영, 황산 = 이성계.',
      why:
          '박위는 대마도를 칩니다.',
      wrongReasons: [
        '황산 전투는 이성계가 왜구를 물리친 전투이고, 최영과 직접 연결되는 대표 전투가 아닙니다.',
        '관음포 전투는 고려 말 왜구와의 전투이지만, 화포로 진포의 왜구 선단을 불태운 인물은 최무선입니다.',
        '홍산 전투는 최영이 왜구를 물리친 전투입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-03-P-3',
      question: '신진 사대부 가운데 왕조를 바꾸자고 한 쪽은?',
      choices: [
        '급진파(소수, 정도전·남은)',
        '온건파(다수)',
        '권문세족',
        '삼별초'
      ],
      correctIndex: 0,
      whyPoints:
          '급진파 = 소수.\n'
          '온건파 = 다수, 고려 유지.',
      why:
          '과거와 성리학을 바탕으로 성장한 새로운 정치 세력입니다.',
      wrongReasons: [
        null,
        '온건파는 고려 왕조를 유지하면서 개혁하려 한 다수 세력입니다.',
        '권문세족은 원 간섭기에 성장한 기존 지배 세력입니다.',
        '삼별초는 몽골에 항전한 군사 집단입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-03-P-4',
      question: '이성계가 요동 정벌을 멈추고 군대를 돌린 곳은?',
      choices: [
        '황산',
        '위화도',
        '진포',
        '쌍성'
      ],
      correctIndex: 1,
      whyPoints:
          '위화도 회군 = 최영 제거, 우왕·창왕 폐위.',
      why:
          '4불가론을 내세워 압록강에서 돌아옵니다.',
      wrongReasons: [
        '황산은 이성계가 왜구를 크게 물리친 전투가 있었던 곳입니다.',
        null,
        '진포는 최무선이 화포를 사용해 왜구를 물리친 전투가 있었던 곳입니다.',
        '쌍성은 원이 철령 이북에 설치한 지배 기구의 이름으로, 위화도 회군과 관련된 장소가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-03-P-5',
      question: '권문세족의 토지 기반을 약화한 전제 개혁은?',
      choices: [
        '녹읍',
        '전시과',
        '과전법',
        '정전'
      ],
      correctIndex: 2,
      whyPoints:
          '과전법 = 이성계·급진파.\n'
          '전시과 = 고려 전기 수조권.',
      why:
          '과전법은 권문세족의 대규모 토지를 정리하고 관리에게 수조권을 지급해 새 왕조의 경제 기반을 마련했습니다.',
      wrongReasons: [
        '녹읍은 통일 신라와 고려 초에 관리에게 조세와 노동력을 거둘 권리를 준 제도입니다.',
        '전시과는 고려 시대 관리에게 토지의 수조권을 지급한 제도입니다.',
        null,
        '정전은 신라 성덕왕 때 백성에게 토지를 지급한 제도로 알려져 있습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-134-03-P-6',
      question: '이성계가 왕에 올라 조선을 연 해는?',
      choices: [
        '918년',
        '1170년',
        '1232년',
        '1392년'
      ],
      correctIndex: 3,
      whyPoints:
          '1392 = 조선 건국.\n'
          '918 = 고려 건국.',
      why:
          '급진파가 이성계를 추대해 고려를 끝냅니다.',
      wrongReasons: [
        '918년은 왕건이 고려를 세운 해입니다.',
        '1170년은 무신 정변이 일어난 해입니다.',
        '1232년은 몽골 침입에 대응해 고려가 강화도로 천도한 해입니다.',
        null,
      ],
    ),
  ];
}




