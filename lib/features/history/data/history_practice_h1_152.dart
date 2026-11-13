import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 152 연습.
class HistoryPracticeH1152 {
  HistoryPracticeH1152._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-152-01' => t01,
        'HST1-152-02' => t02,
        'HST1-152-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-152-01-P-1',
      question: '세조 즉위에 공을 세우고 대지주로 중앙을 장악한 세력은?',
      choices: [
        '신진 사대부',
        '사림',
        '훈구',
        '권문세족'
      ],
      correctIndex: 2,
      whyPoints:
          '훈구 = 세조 공신.\n'
          '사림은 향촌의 중소 지주입니다.',
      why:
          '문물 제도를 짠 공은 있으나, 독주가 사림의 비판을 불렀습니다.',
      wrongReasons: [
        '신진 사대부는 고려 말에 성장한 개혁 세력으로, 세조 즉위 공신 집단이 아닙니다.',
        '사림은 성종 때부터 중앙에 등용된 향촌의 성리학자 집단입니다.',
        null,
        '권문세족은 원 간섭기의 지배 세력입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-01-P-2',
      question: '정몽주와 길재의 학통을 이은 향촌의 선비는?',
      choices: [
        '외척',
        '훈구',
        '무신',
        '사림'
      ],
      correctIndex: 3,
      whyPoints:
          '사림 = 온건파의 제자.\n'
          '훈구는 세조 공신입니다.',
      why:
          '영남과 기호에서 성리학을 키운 중소 지주입니다.',
      wrongReasons: [
        '외척은 왕실과 혼인 관계를 맺은 정치 세력을 뜻합니다.',
        '훈구는 세조 즉위에 공을 세워 성장한 공신 세력입니다.',
        '무신은 무관 신분 또는 무신 정권의 집권 세력을 가리킵니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-01-P-3',
      question: '훈구를 견제하려고 김종직 등 사림을 등용한 왕은?',
      choices: [
        '성종',
        '세조',
        '연산군',
        '선조'
      ],
      correctIndex: 0,
      whyPoints:
          '사림 등용 = 성종.\n'
          '세조는 훈구의 뿌리입니다.',
      why:
          '사림은 3사와 전랑에 많이 앉았습니다.',
      wrongReasons: [
        null,
        '세조는 훈구 공신을 중심으로 정치를 운영한 왕입니다.',
        '연산군은 사림을 탄압한 왕으로, 사림을 등용한 왕이 아닙니다.',
        '선조 때에는 사림이 정권의 주도권을 잡았지만, 처음 등용한 왕은 성종입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-01-P-4',
      question: '사림이 주로 맡은 자리로 알맞은 것은?',
      choices: [
        '의금부와 승정원',
        '3사의 언관과 이조 전랑',
        '5위의 장수',
        '향리의 6방'
      ],
      correctIndex: 1,
      whyPoints:
          '사림 = 3사·전랑.\n'
          '승정원은 왕명 출납을, 의금부는 특별 사법을 담당해 왕권을 뒷받침했습니다.',
      why:
          '사림은 훈구 세력의 비리를 비판하며 언론 활동을 강화했습니다.',
      wrongReasons: [
        '의금부와 승정원은 왕권을 뒷받침한 사법·비서 기구로, 사림의 대표 활동 공간이 아닙니다.',
        null,
        '5위는 조선의 중앙군 편제입니다.',
        '6방은 지방 행정 실무를 담당한 향리의 조직입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-01-P-5',
      question: '사림의 지향으로 옳은 것은?',
      choices: [
        '성리학 밖의 사상을 널리 받아들임',
        '부국강병과 중앙 집권',
        '향촌 자치와 왕도 정치',
        '세조 공신으로 땅을 넓힘'
      ],
      correctIndex: 2,
      whyPoints:
          '사림 = 왕도 · 향촌 자치.\n'
          '부국강병 = 훈구.',
      why:
          '성리학 밖의 사상에는 문을 닫는 편이었습니다.',
      wrongReasons: [
        '사림은 성리학을 정치와 사회 운영의 기준으로 삼았습니다.',
        '부국강병과 중앙 집권은 훈구 세력의 정치 지향과 더 가깝습니다.',
        null,
        '세조 공신으로 토지를 넓힌 세력은 훈구입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-01-P-6',
      question: '훈구와 사림의 대립에서 사림이 큰 피해를 본 사건을 무엇이라 하는가?',
      choices: [
        '예송',
        '반정',
        '환국',
        '사화'
      ],
      correctIndex: 3,
      whyPoints:
          '사화 = 사림의 화.\n'
          '반정·환국은 다른 이야기입니다.',
      why:
          '훈구가 당한 일을 사화라고 부르지 않습니다.',
      wrongReasons: [
        '예송은 조선 후기 왕실 상례를 둘러싼 서인과 남인의 논쟁입니다.',
        '반정은 왕을 몰아내고 다른 왕을 세운 정치적 사건을 뜻합니다.',
        '환국은 숙종 때 정권이 급격하게 교체된 정치 현상입니다.',
        null,
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-152-02-P-1',
      question: '연산군 때 김종직의 『조의제문』을 빌미로 사림을 제거한 사건은?',
      choices: [
        '무오사화',
        '갑자사화',
        '기묘사화',
        '을사사화'
      ],
      correctIndex: 0,
      whyPoints:
          '무오 = 조의제문.\n'
          '갑자는 폐비 윤씨입니다.',
      why:
          '훈구는 의제를 단종, 항우를 세조로 읽어 사림을 공격합니다.',
      wrongReasons: [
        null,
        '갑자사화는 폐비 윤씨 사건과 관련해 연산군 때 일어났습니다.',
        '기묘사화는 조광조의 개혁이 좌절된 사건입니다.',
        '을사사화는 명종 때 외척 간 권력 다툼으로 일어난 사화입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-02-P-2',
      question: '조광조의 개혁으로 알맞은 것은?',
      choices: [
        '호패법 실시',
        '현량과 실시, 소격서 폐지, 위훈 삭제',
        '경국대전 반포',
        '6조 직계제'
      ],
      correctIndex: 1,
      whyPoints:
          '조광조 = 현량과·소격서·위훈.\n'
          '호패법·경국대전은 앞 단원입니다.',
      why:
          '『소학』을 퍼뜨리고 공납도 손보려 했습니다.',
      wrongReasons: [
        '호패법은 조선 초 신분과 거주지를 확인하기 위한 제도입니다.',
        null,
        '경국대전은 세조 때 편찬을 시작해 성종 때 완성한 법전입니다.',
        '6조 직계제는 태종과 세조 때 시행된 국정 운영 방식입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-02-P-3',
      question: '조광조를 처형하고 사림을 내쫓은 사건은?',
      choices: [
        '갑자사화',
        '무오사화',
        '기묘사화',
        '을사사화'
      ],
      correctIndex: 2,
      whyPoints:
          '기묘 = 조광조.\n'
          '을사는 명종 때 외척입니다.',
      why:
          '급진 개혁에 중종과 훈구가 반발한 일입니다.',
      wrongReasons: [
        '갑자사화는 연산군이 폐비 윤씨 사건을 문제 삼아 일으킨 사화입니다.',
        '무오사화는 김종직의 조의제문을 빌미로 일어난 사화입니다.',
        null,
        '을사사화는 명종 때 외척 간 권력 다툼으로 일어난 사화입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-02-P-4',
      question: '중종 때 주세붕이 처음 세운 서원의 이름은?',
      choices: [
        '병산 서원',
        '옥산 서원',
        '도산 서원',
        '백운동 서원'
      ],
      correctIndex: 3,
      whyPoints:
          '첫 서원 = 백운동.\n'
          '사액 뒤 이름이 소수 서원입니다.',
      why:
          '안향을 제사하는 자리로 열었습니다.',
      wrongReasons: [
        '병산 서원은 류성룡을 배향한 서원으로, 우리나라 최초의 서원이 아닙니다.',
        '옥산 서원은 경주에 세워져 이언적을 배향한 서원으로, 주세붕이 처음 세운 서원이 아닙니다.',
        '도산 서원은 이황을 배향한 서원입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-02-P-5',
      question: '명종 때 외척의 왕위 다툼으로 윤임 쪽 사림이 다친 사건은?',
      choices: [
        '을사사화',
        '기묘사화',
        '무오사화',
        '갑자사화'
      ],
      correctIndex: 0,
      whyPoints:
          '을사 = 인종·명종, 외척.\n'
          '기묘는 조광조입니다.',
      why:
          '사림만의 싸움이 아니라 외척의 칼이 사림을 스친 일입니다.',
      wrongReasons: [
        null,
        '기묘사화는 조광조의 개혁이 중종과 훈구의 반발로 좌절된 사건입니다.',
        '무오사화는 연산군 때 조의제문을 빌미로 일어났습니다.',
        '갑자사화는 폐비 윤씨 사건을 계기로 일어났습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-02-P-6',
      question: '조광조가 번역하고 이이·이황이 우리 실정에 맞게 고친 향촌 규약은?',
      choices: [
        '경국대전',
        '향약',
        '향리',
        '과전법'
      ],
      correctIndex: 1,
      whyPoints:
          '향약 = 향촌 자치 규약.\n'
          '경국대전은 법전입니다.',
      why:
          '덕업상권·과실상규·예속상교·환난상휼이 네 덕목입니다.',
      wrongReasons: [
        '경국대전은 조선의 국가 법전입니다.',
        null,
        '향리는 지방 행정 실무를 맡은 계층입니다.',
        '과전법은 고려 말과 조선 초 관리에게 수조권을 지급한 토지 제도입니다.',
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-152-03-P-1',
      question: '서원과 향약을 바탕으로 사림이 조정의 주도권을 잡은 왕은?',
      choices: [
        '연산군',
        '성종',
        '선조',
        '세조'
      ],
      correctIndex: 2,
      whyPoints:
          '선조 = 사림 집권.\n'
          '성종은 사림을 처음 부른 왕입니다.',
      why:
          '훈구는 앞자리에서 물러나고, 싸움은 사림 안으로 들어갑니다.',
      wrongReasons: [
        '연산군은 사림을 탄압한 왕으로, 사림이 정권을 잡은 시기의 왕이 아닙니다.',
        '성종은 사림을 처음 중앙에 등용한 왕입니다.',
        null,
        '세조는 훈구 공신을 중심으로 정치를 운영한 왕입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-03-P-2',
      question: '3사를 고르고 후임까지 추천한 자리의 다툼으로 붕당이 갈라진 것은?',
      choices: [
        '호조 판서',
        '영의정',
        '관찰사',
        '이조 전랑'
      ],
      correctIndex: 3,
      whyPoints:
          '이조 전랑 = 정랑·좌랑, 인사권.\n'
          '김효원 vs 심의겸.',
      why:
          '척신 청산에 적극이냐 소극이냐도 이 갈림과 겹칩니다.',
      wrongReasons: [
        '호조 판서는 재정 업무를 담당한 관직입니다.',
        '영의정은 의정부의 최고 관직이지만 붕당 분열의 직접적인 기준은 아닙니다.',
        '관찰사는 도 단위 지방 행정을 담당한 관원입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-03-P-3',
      question: '신진 사림이 중심이 되고 이황·조식의 학문이 모인 붕당은?',
      choices: [
        '동인',
        '서인',
        '북인',
        '남인'
      ],
      correctIndex: 0,
      whyPoints:
          '동인 = 신진 · 이황·조식·서경덕.\n'
          '서인 = 기성 · 이이·성혼.',
      why:
          '김효원의 집이 동쪽에 있어 동인이라 불렀습니다.',
      wrongReasons: [
        null,
        '서인은 심의겸과 이이·성혼을 중심으로 한 기성 사림 세력입니다.',
        '북인은 동인에서 갈라져 나온 강경파입니다.',
        '남인은 동인에서 갈라져 나온 온건파입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-03-P-4',
      question: '이이와 성혼의 제자가 많고 기성 사림이 중심인 붕당은?',
      choices: [
        '동인',
        '서인',
        '남인',
        '북인'
      ],
      correctIndex: 1,
      whyPoints:
          '서인 = 심의겸 · 이이·성혼.\n'
          '동인과 바꾸지 않습니다.',
      why:
          '명종 때부터 정치에 참여해 온 기성 사림 세력이었습니다.',
      wrongReasons: [
        '동인은 신진 사림과 이황·조식 계열 학자를 중심으로 형성되었습니다.',
        null,
        '남인은 동인에서 갈라져 나온 붕당입니다.',
        '북인은 동인에서 갈라져 나온 붕당입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-03-P-5',
      question: '정여립 모반 이후 동인에서 갈라진 짝으로 옳은 것은?',
      choices: [
        '훈구와 사림',
        '서인과 남인',
        '북인(강경)과 남인(온건)',
        '노론과 소론'
      ],
      correctIndex: 2,
      whyPoints:
          '동인 → 북인·남인.\n'
          '노론·소론은 더 뒤의 서인 이야기입니다.',
      why:
          '동인은 정여립 모반 사건 이후 강경한 북인과 온건한 남인으로 갈라졌습니다.',
      wrongReasons: [
        '훈구와 사림은 사화 이전의 정치 세력 구분입니다.',
        '서인은 동인에서 갈라진 것이 아니라 먼저 형성된 기성 사림 중심의 붕당입니다.',
        null,
        '노론과 소론은 숙종 때 서인이 다시 갈라진 뒤의 붕당입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-152-03-P-6',
      question: '선조 때 열린 붕당 정치의 성격으로 알맞은 것은?',
      choices: [
        '과거를 폐지하고 음서만 썼다',
        '한쪽만 남기고 나머지를 모두 죽였다',
        '훈구가 사림을 다시 몰아냈다',
        '서로의 학문을 인정하고 비판과 견제로 운영했다'
      ],
      correctIndex: 3,
      whyPoints:
          '처음 붕당 = 상호 인정.\n'
          '환국은 정권이 급격히 교체되면서 정치적 보복과 붕당 대립이 심해진 현상입니다.',
      why:
          '정파와 학파의 성격을 함께 가집니다.',
      wrongReasons: [
        '붕당 정치가 시작된 뒤에도 과거 제도는 유지되었고 음서만 사용한 것은 아닙니다.',
        '선조 때의 붕당 정치는 처음부터 한쪽을 모두 제거한 정치가 아니었습니다.',
        '훈구는 사림이 정권을 잡기 전에 이미 정치적 주도권을 잃었습니다.',
        null,
      ],
    ),
  ];
}




