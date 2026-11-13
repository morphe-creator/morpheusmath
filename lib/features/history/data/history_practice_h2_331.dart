import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-3-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2331 {
  HistoryPracticeH2331._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-331-01' => yuanInterference,
        'HST2-331-02' => gwonmun,
        'HST2-331-03' => gongmin,
        _ => const [],
      };

  static const yuanInterference = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-331-01-P-1',
      question: '일본 원정 실패 뒤에도 남겨 고려 내정을 간섭한 기구는?',
      choices: ['중서문하성', '교정도감', '전민변정도감', '정동행성'],
      correctIndex: 3,
      whyPoints:
          '정동행성 = 일본 원정 → 내정 간섭.\n'
          '정동행성이문소 = 공민왕이 폐지.',
      why:
          '정동행성입니다. 일본 원정을 위해 설치했다가 간섭 기구로 남습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-01-P-2',
      question: '고려에서 유행한 몽골 문화와, 원 황실에 퍼진 고려 풍습의 이름은?',
      choices: ['몽골풍과 고려양', '고려양과 몽골풍', '변발과 골품', '조혼과 음서'],
      correctIndex: 0,
      whyPoints:
          '몽골풍 = 고려에서 유행.\n'
          '고려양 = 원에서 유행.',
      why:
          '몽골풍은 고려에 퍼진 몽골의 풍습(변발, 족두리 등)이고, 고려양은 원의 황실과 귀족 사이에 퍼진 고려의 풍습입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-01-P-3',
      question: '원이 고려 영토 일부를 직접 지배하려고 둔 기구로 알맞은 묶음은?',
      choices: [
        '최씨 정권의 정방, 서방, 도방',
        '동녕부, 탐라총관부, 쌍성총관부',
        '교육 기관인 국자감, 향교, 성균관',
        '군사 조직인 광군, 별무반, 삼별초',
      ],
      correctIndex: 1,
      whyPoints:
          '동녕부=서경, 탐라=제주, 쌍성=철령 이북.\n'
          '공민왕이 친 것은 쌍성총관부.',
      why:
          '원은 서경에 동녕부, 제주에 탐라총관부, 철령 이북에 쌍성총관부를 두어 고려 땅 일부를 직접 다스렸습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-01-P-4',
      question: '원 간섭기 왕실 용어 격하로 알맞은 것은?',
      choices: [
        '전하를 폐하, 세자를 태자로 올려 불렀다',
        '충선왕을 황제로 불렀다',
        '폐하를 전하, 태자를 세자로 낮추어 불렀다',
        '문하시중을 대막리지라 불렀다',
      ],
      correctIndex: 2,
      whyPoints:
          '격하 = 폐하→전하, 태자→세자.\n'
          '전하를 폐하로 올린 것이 아님.',
      why:
          '원은 고려를 부마국으로 낮추어 왕실 용어도 바꾸게 했습니다. 황제에게 쓰는 폐하는 전하로, 태자는 세자로 낮추어 불렀습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-01-P-5',
      question: '원이 고려에서 거두어 간 것으로 알맞은 것은?',
      choices: [
        '팔만대장경 경판과 대장경 원판',
        '금·인삼·매 등 특산물과 환관·공녀',
        '강동 6주와 동북 9성의 땅',
        '국자감 학생과 과거 급제자',
      ],
      correctIndex: 1,
      whyPoints:
          '공물 = 금·인삼·매.\n'
          '사람 = 환관·공녀. 조혼과 이어짐.',
      why:
          '원은 금·은·인삼·매 같은 특산물을 거두어 갔고, 환관과 공녀로 사람까지 데려갔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-01-P-6',
      question: '공녀로 끌려가지 않으려 일찍 혼인하는 풍습은?',
      choices: ['음서', '사성', '조혼', '기인'],
      correctIndex: 2,
      whyPoints:
          '조혼 = 공녀 회피.\n'
          '음서 = 과거 없는 등용.',
      why:
          '원이 공녀를 요구하자 딸을 보내지 않으려고 어린 나이에 혼인시키는 조혼 풍습이 생겼습니다.',
    ),
  ];

  static const gwonmun = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-331-02-P-1',
      question: '원 간섭기에 원을 배경으로 등장한 지배 세력은?',
      choices: ['신진 사대부', '6두품', '향리', '권문세족'],
      correctIndex: 3,
      whyPoints:
          '권문세족 = 원 간섭기 지배 세력.\n'
          '신진 사대부 = 공민왕 개혁 때 성장.',
      why:
          '권문세족입니다. 신진 사대부는 공민왕의 개혁 때 크게 성장했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-02-P-2',
      question: '원에 바칠 매를 사육·관리하던 기구는?',
      choices: ['응방', '정방', '삼사', '흑창'],
      correctIndex: 0,
      whyPoints:
          '응방 = 매 사육, 해동청.\n'
          '정방 = 최우의 인사 기구.',
      why:
          '응방은 원에 바칠 매(해동청)를 기르고 관리하던 기구입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-02-P-3',
      question: '권문세족이 권력을 세습한 길로 알맞은 것은?',
      choices: ['음서를 이용했다', '과거를 이용했다', '무과만 보았다', '빈공과를 보았다'],
      correctIndex: 0,
      whyPoints:
          '권문세족 = 음서.\n'
          '신진 사대부 = 과거.',
      why:
          '권문세족은 과거를 치르지 않고 관리가 되는 음서로 높은 지위를 대대로 이어 갔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-02-P-4',
      question: '권문세족의 농장 경영에 대한 설명으로 알맞은 것은?',
      choices: [
        '전시과를 모든 백성에게 고르게 나눠 주어 자영농을 크게 늘렸다',
        '백성의 땅을 빼앗아 대농장을 운영하고 농민이 노비로 전락했다',
        '향교를 세워 농민 자녀를 가르치고 과거 길을 열어 주었다',
        '정전을 지급해 모든 농민의 토지 소유를 법으로 보장하였다',
      ],
      correctIndex: 1,
      whyPoints:
          '대농장 → 재정 악화, 농민 노비화.\n'
          '전시과를 나눈 것이 아님.',
      why:
          '권문세족은 백성의 땅을 빼앗아 큰 농장을 만들었고, 땅을 잃은 농민 가운데에는 노비가 된 사람도 많았습니다. 그래서 나라의 세금 수입도 줄었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-02-P-5',
      question: '충선왕 개혁이 실패한 까닭으로 알맞은 것은?',
      choices: [
        '개혁에 반대한 신진 사대부의 반발',
        '개혁 중에 일어난 삼별초의 봉기',
        '거란이 쳐들어온 3차 침입 때문',
        '원의 간섭과 권문세족의 반발',
      ],
      correctIndex: 3,
      whyPoints:
          '실패 까닭 = 원 + 권문세족.\n'
          '신진 사대부가 막은 것이 아님.',
      why:
          '권문세족입니다. 신진 사대부→권문세족이 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-02-P-6',
      question: '충선왕이 원 대도에 둔, 고려와 원 학자의 서재는?',
      choices: ['성균관', '국자감', '만권당', '향교'],
      correctIndex: 2,
      whyPoints:
          '만권당 = 원 대도의 서재.\n'
          '성균관 = 공민왕 때 정비.',
      why:
          '만권당입니다. 성균관은 공민왕 때 개편입니다.',
    ),
  ];

  static const gongmin = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-331-03-P-1',
      question: '공민왕이 공격하여 철령 이북을 되찾은 원의 지배 기구는?',
      choices: ['동녕부', '탐라총관부', '정동행성', '쌍성총관부'],
      correctIndex: 3,
      whyPoints:
          '쌍성총관부 = 철령 이북 화주.\n'
          '동녕부=서경, 탐라=제주.',
      why:
          '쌍성총관부입니다. 철령 이북 화주 일대입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-03-P-2',
      question: '신돈을 등용해 빼앗긴 토지와 노비를 되돌리려 설치한 기구는?',
      choices: ['정방', '전민변정도감', '응방', '교정도감'],
      correctIndex: 1,
      whyPoints:
          '전민변정도감 = 신돈, 토지·노비 환원.\n'
          '정방 = 인사 기구.',
      why:
          '전민변정도감입니다. 토지는 주인에게, 노비는 양인으로.',
    ),
    SciencePredictItem(
      id: 'HST2-331-03-P-3',
      question: '공민왕이 내정 간섭의 핵심 기구로 폐지한 것은?',
      choices: ['중서문하성', '성균관', '정동행성이문소', '만권당'],
      correctIndex: 2,
      whyPoints:
          '폐지 = 정동행성이문소.\n'
          '정동행성 = 일본 원정용 설치.',
      why:
          '정동행성이문소입니다. 일본 원정용 정동행성 설치와 이름을 바꾸면 틀립니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-03-P-4',
      question: '공민왕이 신진 세력을 키우려고 정비한 교육 기관은?',
      choices: ['향교', '주자감', '국학', '성균관'],
      correctIndex: 3,
      whyPoints:
          '성균관 = 공민왕, 유학 교육.\n'
          '국학=신라, 주자감=발해.',
      why:
          '공민왕은 권문세족을 견제할 신진 사대부를 기르려고 성균관을 정비해 유학 교육을 강화했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-03-P-5',
      question: '공민왕 개혁의 의의로 알맞은 것은?',
      choices: [
        '권문세족이 성장하는 기반을 마련하고 원을 더 따랐다',
        '원을 멸망시키고 요동을 바로 고려 땅으로 삼았다',
        '자주성을 되찾고 신진 사대부가 성장하는 기반을 마련했다',
        '골품제를 부활시켜 진골만 관직에 오르게 했다',
      ],
      correctIndex: 2,
      whyPoints:
          '의의 = 자주 + 신진 사대부.\n'
          '권문세족 성장이 아님.',
      why:
          '신진 사대부입니다. 권문세족→신진 사대부가 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-331-03-P-6',
      question: '공민왕이 왕의 인사권을 되찾으려고 폐지한 것은?',
      choices: ['정방', '중방', '서방', '삼별초'],
      correctIndex: 0,
      whyPoints:
          '정방 폐지 = 인사권 회복.\n'
          '정방 = 최우의 인사 기구.',
      why:
          '정방입니다. 앞 단원 최우의 인사 기구입니다.',
    ),
  ];
}
