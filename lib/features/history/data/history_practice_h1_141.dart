import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 141 연습.
class HistoryPracticeH1141 {
  HistoryPracticeH1141._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-141-01' => t01,
        'HST1-141-02' => t02,
        'HST1-141-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-141-01-P-1',
      question: '고려 신분을 지배층과 피지배층으로 나눈 네 층은?',
      choices: [
        '귀족·중류층, 양민·천민',
        '성골·진골, 6두품·노비',
        '훈구·사림, 양인·천인',
        '권문세족·신진'
      ],
      correctIndex: 0,
      whyPoints:
          '지배 = 귀족·중류층.\n'
          '피지배 = 양민·천민.',
      why:
          '고려 사회는 귀족과 중류층을 지배층으로, 양민과 천민을 피지배층으로 구분했습니다.',
      wrongReasons: [
        null,
        '성골·진골·6두품은 신라의 골품제 신분 구분입니다.',
        '훈구와 사림은 조선의 정치 세력이고, 양인과 천인은 조선의 신분 구분입니다.',
        '권문세족과 신진 사대부는 고려 후기의 정치 세력으로, 고려 신분 네 층 전체를 나타내지 않습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-01-P-2',
      question: '고려 전기 문벌이 권력을 이은 길로 알맞은 것은?',
      choices: [
        '무과',
        '혼인·과거·음서와 공음전',
        '삼별초 지휘',
        '골품 성골'
      ],
      correctIndex: 1,
      whyPoints:
          '문벌 = 혼인·음서·공음전·과전.',
      why:
          '개경에 살며 왕실과 혼인해 높은 자리를 독점합니다.',
      wrongReasons: [
        '무과는 무관을 선발하는 시험으로, 문벌 귀족이 권력을 세습한 핵심 방식이 아닙니다.',
        null,
        '삼별초는 몽골에 항전한 군사 집단입니다.',
        '골품제의 성골은 신라의 왕족 신분으로, 고려 전기 문벌의 권력 기반이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-01-P-3',
      question: '원 간섭기에 대농장과 노비를 모은 새 귀족층은?',
      choices: [
        '향리',
        '무신',
        '권문세족',
        '백정'
      ],
      correctIndex: 2,
      whyPoints:
          '권문세족 = 원 간섭기.\n'
          '무신 = 무신 정권기.',
      why:
          '무신의 기구는 중방·교정도감·정방입니다.',
      wrongReasons: [
        '향리는 지방 행정 실무를 담당한 중류층입니다.',
        '무신은 1170년 정변 뒤 정권을 장악한 세력으로, 원 간섭기의 새 귀족층과는 구별됩니다.',
        null,
        '백정은 고려에서 일반 농민을 가리키던 양민층입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-01-P-4',
      question: '지방 행정의 실무를 맡고 호장층을 둔 중류층은?',
      choices: [
        '권문세족',
        '서리',
        '남반',
        '향리'
      ],
      correctIndex: 3,
      whyPoints:
          '향리 = 지방 실무, 호장.\n'
          '서리 = 중앙 관청.',
      why:
          '상층 향리는 과거로 중앙에 오르기도 합니다.',
      wrongReasons: [
        '권문세족은 원 간섭기에 성장한 지배 세력입니다.',
        '서리는 중앙 관청의 실무를 담당한 중류층입니다.',
        '남반은 궁중의 실무를 담당한 중류층입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-01-P-5',
      question: '중류층의 구성으로 알맞은 묶음은?',
      choices: [
        '향리·서리·남반·군반·역리',
        '문벌·권문세족',
        '향·부곡·소',
        '입역 노비·외거 노비'
      ],
      correctIndex: 0,
      whyPoints:
          '중류층 = 말단 실무.',
      why:
          '중류층은 각자의 직역을 세습하며 국가 행정과 군사, 교통 업무를 담당했습니다.',
      wrongReasons: [
        null,
        '문벌과 권문세족은 고려의 지배층으로, 중류층의 구성원이 아닙니다.',
        '향·부곡·소는 특수 행정 구역이지 중류층의 신분 구성입니다.',
        '입역 노비와 외거 노비는 노비의 구분입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-01-P-6',
      question: '수령 없이 주현에 속해 향리가 실질적으로 이끈 고을은?',
      choices: [
        '주현',
        '속현',
        '5소경',
        '한성부'
      ],
      correctIndex: 1,
      whyPoints:
          '속현 = 수령 없음, 향리.\n'
          '주현 = 수령 파견.',
      why:
          '속현에는 중앙에서 수령을 직접 파견하지 않아 향리가 지방 행정을 실질적으로 담당했습니다.',
      wrongReasons: [
        '주현은 중앙에서 수령을 파견한 고을입니다.',
        null,
        '5소경은 통일 신라의 지방 행정 거점입니다.',
        '한성부는 조선 시대 수도 한양의 행정 기관입니다.',
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-141-02-P-1',
      question: '고려 시대 백정에 대한 설명으로 알맞은 것은?',
      choices: [
        '노비의 다른 이름이다',
        '도살업 천민만을 가리켰다',
        '일반 양민, 주로 농민을 가리켰다',
        '중류층의 호장이다'
      ],
      correctIndex: 2,
      whyPoints:
          '고려 백정 = 농민.\n'
          '조선 백정 = 천민.',
      why:
          '잡과에 응시할 수 있는 양민입니다.',
      wrongReasons: [
        '고려의 백정은 노비가 아니라 일반 양민을 가리켰습니다.',
        '도살업에 종사하는 천민을 가리키는 백정은 조선 시대의 의미입니다.',
        null,
        '호장은 지방 행정 실무를 담당한 향리의 우두머리입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-02-P-2',
      question: '향·부곡과 소의 생업으로 알맞은 짝은?',
      choices: [
        '둘 다 문벌의 음서',
        '수공업, 농업',
        '둘 다 천민 잡역',
        '농업, 광공업·수공업'
      ],
      correctIndex: 3,
      whyPoints:
          '향·부곡 = 농업.\n'
          '소 = 수공업.',
      why:
          '신분상 양인이나 백정 농민보다 세금이 무겁습니다.',
      wrongReasons: [
        '향·부곡·소는 문벌 귀족의 음서와 관련된 구역이 아닙니다.',
        '향과 부곡은 주로 농업에 종사했고, 소는 수공업이나 광업 생산을 담당했습니다.',
        '향·부곡·소의 주민은 양인 신분이었지만 일반 양민보다 부담이 무거웠습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-02-P-3',
      question: '역·진 거주민의 신분으로 알맞은 것은?',
      choices: [
        '양민',
        '천민',
        '문벌 귀족',
        '권문세족'
      ],
      correctIndex: 0,
      whyPoints:
          '역·진 = 교통, 양민.',
      why:
          '육로와 수로를 잇는 특수 구역의 삶입니다.',
      wrongReasons: [
        null,
        '역과 진의 주민은 교통 업무를 맡은 양민으로, 천민이 아니었습니다.',
        '문벌 귀족은 중앙의 지배층으로 역·진 거주민과 다릅니다.',
        '권문세족은 원 간섭기에 성장한 지배 세력입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-02-P-4',
      question: '주인과 따로 살며 신공을 내는 사노비는?',
      choices: [
        '솔거 노비',
        '외거 노비',
        '입역 노비',
        '납공 노비'
      ],
      correctIndex: 1,
      whyPoints:
          '외거 = 따로 삶, 신공.\n'
          '솔거 = 주인집.',
      why:
          '입역·납공은 공노비의 갈래입니다.',
      wrongReasons: [
        '솔거 노비는 주인집에 함께 살며 노동을 제공한 사노비입니다.',
        null,
        '입역 노비는 관청에 직접 노동력을 제공한 공노비입니다.',
        '납공 노비는 신공을 납부한 공노비입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-02-P-5',
      question: '부모 한쪽이 노비이면 자녀도 노비가 되는 법은?',
      choices: [
        '골품제',
        '균분 상속',
        '일천즉천',
        '호패법'
      ],
      correctIndex: 2,
      whyPoints:
          '일천즉천 = 노비 세습.',
      why:
          '이 법으로 노비의 수가 늘어갑니다.',
      wrongReasons: [
        '골품제는 신라의 혈통 중심 신분 제도입니다.',
        '균분 상속은 재산을 자녀에게 고르게 나누는 상속 방식입니다.',
        null,
        '호패법은 조선 시대에 신분과 거주지를 확인하기 위해 시행한 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-02-P-6',
      question: '군인·역리처럼 나라에 정해진 직역을 진 양민의 호는?',
      choices: [
        '권문세족',
        '백정',
        '외거 노비',
        '정호'
      ],
      correctIndex: 3,
      whyPoints:
          '정호 = 직역 있는 양민.\n'
          '백정 = 직역 없는 농민.',
      why:
          '양민을 정호와 백정으로 나누어 읽습니다.',
      wrongReasons: [
        '권문세족은 고려 후기의 지배 세력입니다.',
        '고려의 백정은 특별한 직역이 없는 일반 농민을 가리켰습니다.',
        '외거 노비는 주인과 따로 살며 신공을 내는 사노비입니다.',
        null,
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-141-03-P-1',
      question: '고려의 혼인에서 사위가 처가에서 사는 형태는?',
      choices: [
        '솔서혼',
        '일부다처제',
        '골품 혼인',
        '조혼'
      ],
      correctIndex: 0,
      whyPoints:
          '솔서혼 = 데릴사위.\n'
          '자식은 외가에서 자람.',
      why:
          '외가의 은혜가 무거워 처부모 상에 휴가가 길었습니다.',
      wrongReasons: [
        null,
        '일부다처제는 한 남자가 여러 아내를 두는 혼인 형태입니다.',
        '골품 혼인은 신라의 신분 제도와 관련된 표현입니다.',
        '조혼은 어린 나이에 하는 혼인을 뜻하며, 사위가 처가에 사는 형태와는 다릅니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-03-P-2',
      question: '고려 재산 상속과 여성의 재가로 알맞은 것은?',
      choices: [
        '장남 독점, 재가 금지',
        '균분 상속, 재가 가능',
        '외가 부정, 호적 제외',
        '음서 전면 금지'
      ],
      correctIndex: 1,
      whyPoints:
          '균분 상속, 재가 가능, 출생 순 호적.',
      why:
          '여성이 호주가 되고 제사를 맡는 집도 있습니다.',
      wrongReasons: [
        '고려에서는 장남만 재산을 독점하거나 여성의 재가를 일률적으로 금지하지 않았습니다.',
        null,
        '고려의 여성은 호적과 재산 상속에서 배제되지 않았습니다.',
        '음서 제도는 고위 관료의 자손을 관직에 등용한 제도로 상속·재혼의 설명이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-03-P-3',
      question: '흉년에 곡식을 풀어 빈민을 구제한 제도는?',
      choices: [
        '정방',
        '상평창',
        '의창',
        '응방'
      ],
      correctIndex: 2,
      whyPoints:
          '의창 = 흉년 구제.\n'
          '상평창 = 물가.',
      why:
          '평소에 곡식을 마련해 두었다가 흉년에 풉니다.',
      wrongReasons: [
        '정방은 최우가 인사권을 행사하기 위해 설치한 기구입니다.',
        '상평창은 곡식 가격을 조절한 기관입니다.',
        null,
        '응방은 원에 바칠 매를 기르던 기관입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-03-P-4',
      question: '개경·서경·12목에 두어 물가를 조절한 창고는?',
      choices: [
        '제위보',
        '의창',
        '흑창',
        '상평창'
      ],
      correctIndex: 3,
      whyPoints:
          '상평창 = 물가, 12목.\n'
          '의창 = 흉년.',
      why:
          '값이 오르면 곡식을 풀어 시장을 맞춥니다.',
      wrongReasons: [
        '제위보는 고려에서 이자를 거두어 빈민을 구제한 기관입니다.',
        '의창은 흉년에 곡식을 빌려주거나 풀어 빈민을 구제한 기관입니다.',
        '흑창은 고려 태조 때 빈민 구제를 위해 설치한 기관입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-03-P-5',
      question: '불교 신앙에서 시작해 마을의 상장례와 제사를 맡은 조직은?',
      choices: [
        '향도',
        '화랑',
        '별무반',
        '향청'
      ],
      correctIndex: 0,
      whyPoints:
          '향도 = 매향·불사 → 촌 단위 농민 조직.',
      why:
          '전기의 큰 불사에서 후기의 마을 일로 옮아갑니다.',
      wrongReasons: [
        null,
        '화랑은 신라의 청소년 조직입니다.',
        '별무반은 윤관이 여진 정벌을 위해 편성한 군사 조직입니다.',
        '향청은 조선 시대 지방 사족의 자치 기구입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-141-03-P-6',
      question: '고려에서 중죄로 다스린 죄의 짝은?',
      choices: [
        '잡과 응시와 균분 상속',
        '반역죄와 불효죄',
        '솔서혼과 재가',
        '향도와 매향'
      ],
      correctIndex: 1,
      whyPoints:
          '반역·불효 = 중죄.\n'
          '사형은 3심.',
      why:
          '일상의 송사는 관습법과 지방관이 맡습니다.',
      wrongReasons: [
        '잡과 응시와 균분 상속은 고려 사회의 제도와 생활 모습으로 중죄가 아닙니다.',
        null,
        '솔서혼과 재가는 고려 가족 제도의 특징입니다.',
        '향도와 매향은 불교 신앙과 마을 공동체의 활동입니다.',
      ],
    ),
  ];
}




