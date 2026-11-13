import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 155 연습.
class HistoryPracticeH1155 {
  HistoryPracticeH1155._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-155-01' => t01,
        'HST1-155-02' => t02,
        'HST1-155-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-155-01-P-1',
      question: '비변사를 처음 둔 계기로 알맞은 것은?',
      choices: [
        '삼포왜란',
        '을묘왜변',
        '임진왜란',
        '병자호란'
      ],
      correctIndex: 0,
      whyPoints:
          '설치 = 삼포왜란.\n'
          '상설화 = 을묘왜변.',
      why:
          '임시 국방 회의가 양란을 지나 국정 전반을 맡습니다.',
      wrongReasons: [
        null,
        '을묘왜변은 비변사가 상설 기구로 확대되는 계기가 되었습니다.',
        '임진왜란은 비변사의 권한이 크게 강화된 계기입니다.',
        '병자호란은 비변사가 이미 국정 전반에 영향력을 행사한 뒤의 사건입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-01-P-2',
      question: '비변사로 권력이 모인 결과로 옳은 것은?',
      choices: [
        '의정부와 6조가 더 세졌다',
        '의정부와 6조가 약해지고 왕권도 줄어들었다',
        '왕권이 크게 강화되었다',
        '이조 전랑이 비변사를 구성했다'
      ],
      correctIndex: 1,
      whyPoints:
          '비변사 강화 → 의정부·6조·왕권 약화.',
      why:
          '비변사에 권력이 집중되면서 의정부와 6조의 기능이 약해지고 왕권도 상대적으로 약화되었습니다.',
      wrongReasons: [
        '비변사가 강화되면서 의정부와 6조의 기능이 오히려 약해졌습니다.',
        null,
        '비변사 강화는 왕권을 크게 강화한 결과가 아니라 왕권 약화와 연결됩니다.',
        '이조 전랑은 인사권과 3사 추천에 영향력을 행사한 관직으로, 비변사의 구성원이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-01-P-3',
      question: '포수·살수·사수로 짜인 직업 중앙군은?',
      choices: [
        '5위',
        '속오군',
        '훈련도감',
        '향군'
      ],
      correctIndex: 2,
      whyPoints:
          '훈련도감 = 삼수병, 삼수미.\n'
          '속오군 = 지방.',
      why:
          '급료를 주는 군인입니다.',
      wrongReasons: [
        '5위는 조선 전기의 중앙군 편제입니다.',
        '속오군은 양반부터 노비까지 편성한 지방군입니다.',
        null,
        '향군은 지방의 군사력을 가리키는 표현으로, 포수·살수·사수의 직업 중앙군이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-01-P-4',
      question: '숙종 때 궁궐 수비로 더해져 5군영을 완성한 것은?',
      choices: [
        '별무반',
        '훈련도감',
        '속오군',
        '금위영'
      ],
      correctIndex: 3,
      whyPoints:
          '금위영 = 숙종, 궁궐.\n'
          '어영청·총융청·수어청은 인조.',
      why:
          '훈련도감과 넷을 묶어 다섯입니다.',
      wrongReasons: [
        '별무반은 고려 숙종 때 윤관이 여진 정벌을 위해 편성한 부대입니다.',
        '훈련도감은 임진왜란 중 설치된 삼수병 중심의 중앙군입니다.',
        '속오군은 지방군으로 5군영의 하나가 아닙니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-01-P-5',
      question: '양반부터 노비까지 편성하고 농한기에 훈련한 지방군은?',
      choices: [
        '속오군',
        '5군영',
        '훈련도감',
        '2군 6위'
      ],
      correctIndex: 0,
      whyPoints:
          '속오군 = 지방, 모든 신분 → 양반 제외.',
      why:
          '속오군은 양반부터 노비까지 편성한 지방군으로, 농한기에 훈련했습니다.',
      wrongReasons: [
        null,
        '5군영은 조선 후기의 중앙군 체계입니다.',
        '훈련도감은 삼수병으로 구성된 직업 중앙군입니다.',
        '2군 6위는 고려의 중앙군 편제입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-01-P-6',
      question: '16세기 수령이 본진을 떠나 지정 방어지로 가던 전법은?',
      choices: [
        '진관 체제',
        '제승방략',
        '속오군',
        '대립제'
      ],
      correctIndex: 1,
      whyPoints:
          '제승방략 = 16세기.\n'
          '진관 = 세조, 요충 방어.',
      why:
          '왜란 뒤에 진관을 되돌리고 속오군을 짭니다.',
      wrongReasons: [
        '진관 체제는 세조 때 정비된 지역 방어 체계입니다.',
        null,
        '속오군은 임진왜란 이후 정비된 지방군입니다.',
        '대립제는 군역을 대신해 다른 사람을 고용하는 제도입니다.',
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-155-02-P-1',
      question: '풍흉과 관계없이 전세를 1결당 쌀 4~6두로 고정한 법은?',
      choices: [
        '균역법',
        '대동법',
        '영정법',
        '호포제'
      ],
      correctIndex: 2,
      whyPoints:
          '영정 = 전세, 인조.\n'
          '대동 = 공납.',
      why:
          '수수료와 운송비가 붙으면 짐이 다시 무거워지기도 합니다.',
      wrongReasons: [
        '균역법은 영조 때 군포 부담을 1필로 줄인 법입니다.',
        '대동법은 공납을 토지 결수에 따라 쌀·포·동전으로 납부하게 한 법입니다.',
        null,
        '호포제는 호 단위로 군포를 부과하자는 제도로 영정법과 다릅니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-02-P-2',
      question: '광해군 때 경기도에서 시작해 공납을 손본 법은?',
      choices: [
        '직전법',
        '영정법',
        '균역법',
        '대동법'
      ],
      correctIndex: 3,
      whyPoints:
          '대동 = 광해군 경기, 숙종 전국.\n'
          '1결 12두.',
      why:
          '공인이 등장하고 화폐가 돕니다.',
      wrongReasons: [
        '직전법은 세조 때 현직 관리에게 수조권을 지급한 토지 제도입니다.',
        '영정법은 전세를 일정하게 고정한 법입니다.',
        '균역법은 군포 부담을 줄인 법입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-02-P-3',
      question: '영조가 군포를 1필로 줄인 법은?',
      choices: [
        '균역법',
        '대동법',
        '영정법',
        '대립제'
      ],
      correctIndex: 0,
      whyPoints:
          '균역 = 군역, 영조.\n'
          '결작 1결 2두.',
      why:
          '공물을 바꾼 대동법과 이름을 바꾸지 않습니다.',
      wrongReasons: [
        null,
        '대동법은 공납을 개혁한 법으로, 군포를 1필로 줄인 정책이 아닙니다.',
        '영정법은 전세를 고정한 법입니다.',
        '대립제는 군역을 대신할 사람을 고용하는 방식입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-02-P-4',
      question: '대동법 시행의 결과로 알맞은 것은?',
      choices: [
        '군포가 2필로 늘었다',
        '공인이 등장하고 상품 화폐 경제가 살아났다',
        '전세가 풍흉에 따라 달라졌다',
        '5위가 부활했다'
      ],
      correctIndex: 1,
      whyPoints:
          '대동 → 공인, 금납화.',
      why:
          '진상과 별공, 소작 전가는 그늘로 남습니다.',
      wrongReasons: [
        '군포를 줄인 법은 균역법이고, 대동법 시행으로 공인이 사라진 것은 아닙니다.',
        '대동법은 농민의 공납 부담을 조정했지만 모든 부담이 함께 줄어든 것은 아닙니다.',
        '전세가 풍흉에 따라 달라지는 문제는 영정법과 관련됩니다.',
        '5위는 조선의 중앙군으로, 대동법 시행 결과와 관련이 없습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-02-P-5',
      question: '균역법의 한계로 가까운 것은?',
      choices: [
        '공인이 사라졌다',
        '국가 재정이 늘고 농민 부담이 함께 줄었다',
        '결작이 소작농에게 넘어가 부담이 다시 커졌다',
        '전세가 폐지되었다'
      ],
      correctIndex: 2,
      whyPoints:
          '일시 경감, 결작 전가.',
      why:
          '균역법은 군포 부담을 줄였지만 부족한 재정을 결작 등으로 보충해 부담이 다른 계층으로 전가되기도 했습니다.',
      wrongReasons: [
        '공인은 대동법 시행과 함께 등장한 상인으로 균역법 때문에 사라지지 않았습니다.',
        '균역법은 군포 부담을 줄였지만 국가 재정이 늘고 모든 농민 부담이 함께 줄어든 것은 아닙니다.',
        null,
        '전세를 폐지한 것이 아니라 군역 부담을 줄인 법입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-02-P-6',
      question: '전세·공납·군역을 손본 법의 짝으로 옳은 것은?',
      choices: [
        '과전 · 직전 · 공음',
        '대동 · 영정 · 균역',
        '균역 · 대동 · 영정',
        '영정 · 대동 · 균역'
      ],
      correctIndex: 3,
      whyPoints:
          '전세=영정, 공납=대동, 군역=균역.',
      why:
          '전세는 영정법, 공납은 대동법, 군역은 균역법으로 개혁했습니다.',
      wrongReasons: [
        '과전·직전·공음은 토지와 관료 특권에 관련된 제도입니다.',
        '대동은 공납, 영정은 전세, 균역은 군역에 해당합니다.',
        '균역은 군역, 대동은 공납, 영정은 전세의 순서가 아닙니다.',
        null,
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-155-03-P-1',
      question: '효종 사망 때 자의대비 복제로 서인의 1년이 채택된 논쟁은?',
      choices: [
        '기해 예송',
        '갑인 예송',
        '경신환국',
        '기사환국'
      ],
      correctIndex: 0,
      whyPoints:
          '기해 = 효종, 서인 1년.\n'
          '갑인 = 효종비, 남인.',
      why:
          '효종의 왕통을 둘러싸고 상복 기간을 논한 예법 논쟁입니다.',
      wrongReasons: [
        null,
        '갑인 예송은 효종비의 상복 기간을 둘러싸고 남인이 우세해진 논쟁입니다.',
        '경신환국은 숙종 때 서인이 남인을 몰아내고 정권을 잡은 사건입니다.',
        '기사환국은 숙종 때 남인이 다시 정권을 잡은 사건입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-03-P-2',
      question: '숙종이 집권 붕당을 한꺼번에 바꾼 정치 국면은?',
      choices: [
        '예송',
        '환국',
        '탕평',
        '반정'
      ],
      correctIndex: 1,
      whyPoints:
          '환국 = 경신·기사·갑술.\n'
          '일당 전제화.',
      why:
          '정국이 안정되었다는 말은 변질의 결말을 뒤집습니다.',
      wrongReasons: [
        '기해 예송은 효종 사망 때 상복 기간을 둘러싼 서인과 남인의 논쟁입니다.',
        null,
        '탕평은 붕당 간 대립을 완화하려 한 영조·정조의 정치 방식입니다.',
        '반정은 왕을 몰아내고 다른 왕을 세운 정치 사건입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-03-P-3',
      question: '영조의 탕평으로 알맞은 것은?',
      choices: [
        '장용영을 두었다',
        '붕당과 산림을 모두 인정했다',
        '산림을 인정하지 않고 서원을 정리했다',
        '규장각을 육성했다'
      ],
      correctIndex: 2,
      whyPoints:
          '영조 = 산림 부정, 이조 전랑 약화, 신문고.\n'
          '장용영·규장각 = 정조.',
      why:
          '균역법은 영조가 군역 부담을 줄이기 위해 시행한 정책입니다.',
      wrongReasons: [
        '장용영은 정조가 설치한 친위 부대입니다.',
        '영조는 산림을 인정하지 않고 서원을 정리하는 등 탕평 정치를 추진했습니다.',
        null,
        '규장각은 정조가 육성한 학문·정책 연구 기관입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-03-P-4',
      question: '정조가 젊은 문신을 재교육한 제도는?',
      choices: [
        '현량과',
        '독서삼품과',
        '승과',
        '초계문신제'
      ],
      correctIndex: 3,
      whyPoints:
          '초계문신제 = 정조.\n'
          '독서삼품과 = 신라.',
      why:
          '규장각과 함께 인재를 키웁니다.',
      wrongReasons: [
        '현량과는 조광조가 인재를 추천받아 선발하기 위해 시행한 제도입니다.',
        '독서삼품과는 신라 원성왕 때의 관리 선발 제도입니다.',
        '승과는 승려를 대상으로 한 불교 관련 시험입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-03-P-5',
      question: '정조가 육의전을 빼고 시전의 금난전권을 없앤 조치는?',
      choices: [
        '신해통공',
        '대동법',
        '균역법',
        '호포제'
      ],
      correctIndex: 0,
      whyPoints:
          '신해통공 = 금난전권 폐지, 상공업.',
      why:
          '장용영과 수원 화성은 정조의 왕권 강화와 개혁 구상을 보여 줍니다.',
      wrongReasons: [
        null,
        '대동법은 공납을 개혁한 조선의 재정 제도입니다.',
        '균역법은 영조 때 군포 부담을 줄인 법입니다.',
        '호포제는 군포를 호 단위로 부과하려 한 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-155-03-P-6',
      question: '세도 정치와 삼정에 대한 설명으로 옳은 것은?',
      choices: [
        '정조 탕평의 성공으로 나왔다',
        '외척 가문이 비변사·5군영을 잡고 전정·군정·환곡이 문란해졌다',
        '환곡이 농민에게 가장 편했다',
        '금위영만 장악했다'
      ],
      correctIndex: 1,
      whyPoints:
          '세도 = 순조 이후, 안동 김씨.\n'
          '삼정 문란.',
      why:
          '환곡은 구휼에서 고리대로 기울어 농민을 짓누릅니다.',
      wrongReasons: [
        '세도 정치는 정조 탕평이 성공해서가 아니라 정조 사후 외척 가문이 권력을 독점하면서 나타났습니다.',
        null,
        '환곡은 본래 구휼 제도였지만 운영이 문란해져 농민 부담을 키웠습니다.',
        '세도 가문은 금위영만이 아니라 비변사와 여러 군영·관직을 장악했습니다.',
      ],
    ),
  ];
}




