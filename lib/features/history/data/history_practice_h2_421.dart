import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 421 연습.
class HistoryPracticeH2421 {
  HistoryPracticeH2421._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-421-01' => t01,
        'HST2-421-02' => t02,
        'HST2-421-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-421-01-P-1',
      question: '세조 즉위에 공을 세워 중앙 권력을 잡은 세력은?',
      choices: [
        '훈구',
        '사림',
        '신진 사대부',
        '권문세족',
      ],
      correctIndex: 0,
      whyPoints:
          '훈구 = 세조 공신.\n'
          '사림은 향촌에서 자랐습니다.',
      why:
          '훈구는 세조가 왕위에 오를 때 공을 세운 가문입니다. 사림은 향촌에서 성리학을 연구하다 성종 때 중앙으로 올라옵니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-01-P-2',
      question: '조선 건국에 협력하지 않은 온건파 사대부의 학문을 이은 세력은?',
      choices: [
        '훈구',
        '사림',
        '무신',
        '외척',
      ],
      correctIndex: 1,
      whyPoints:
          '사림 = 정몽주의 맥.\n'
          '훈구는 세조 공신입니다.',
      why:
          '사림은 정몽주처럼 조선 건국에 함께하지 않은 온건파의 제자입니다. 고향에서 성리학을 읽고 가르쳤습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-01-P-3',
      question: '훈구를 견제하려고 김종직 등 영남 사림을 등용한 왕은?',
      choices: [
        '세조',
        '연산군',
        '성종',
        '태종',
      ],
      correctIndex: 2,
      whyPoints:
          '사림 등용 = 성종.\n'
          '세조는 훈구의 뿌리입니다.',
      why:
          '[조심하기] 성종이 훈구를 견제하려고 영남 사림을 불렀습니다. 세조가 사림을 등용한 것이 아닙니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-01-P-4',
      question: '사림이 주로 배치된 자리는?',
      choices: [
        '의정부의 영의정',
        '병조의 무관',
        '향리의 실무직',
        '3사 등의 언론 기관',
      ],
      correctIndex: 3,
      whyPoints:
          '사림 = 3사.\n'
          '높은 실무 독점과는 거리가 있습니다.',
      why:
          '사림은 사헌부·사간원·홍문관처럼 말을 하는 자리에 많이 앉았습니다. 훈구의 권력 독점과 비리를 비판하는 역할이었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-01-P-5',
      question: '훈구와 사림의 대립에서 사림이 큰 피해를 본 사건을 무엇이라 하는가?',
      choices: [
        '반정',
        '환국',
        '사화',
        '예송',
      ],
      correctIndex: 2,
      whyPoints:
          '사화 = 사림의 화.\n'
          '반정·환국은 다른 이야기입니다.',
      why:
          '사화는 사림이 정치적으로 당한 일입니다. 반정은 왕을 갈아 세운 일, 환국은 붕당이 한꺼번에 갈리는 일입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-01-P-6',
      question: '사림의 경제적 기반으로 알맞은 것은?',
      choices: [
        '지방의 중소 지주',
        '세조에게 받은 대토지와 노비',
        '원의 세조 하사 토지',
        '왜관 무역의 이익',
      ],
      correctIndex: 0,
      whyPoints:
          '사림 = 중소 지주.\n'
          '대토지·노비는 훈구입니다.',
      why:
          '사림은 향촌의 중간 규모 지주 출신이 많습니다. 넓은 땅과 많은 노비를 나라에서 받은 쪽은 훈구입니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-421-02-P-1',
      question: '연산군 때 김종직의 『조의제문』을 빌미로 사림을 제거한 사건은?',
      choices: [
        '갑자사화',
        '무오사화',
        '기묘사화',
        '을사사화',
      ],
      correctIndex: 1,
      whyPoints:
          '무오 = 조의제문.\n'
          '갑자는 폐비 윤씨입니다.',
      why:
          '무오사화는 사초에 실린 『조의제문』을 문제 삼아 사림을 공격한 일입니다. 갑자사화는 폐비 윤씨의 죽음과 관련된 처벌입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-02-P-2',
      question: '조광조의 개혁으로 알맞은 것은?',
      choices: [
        '호패법 실시, 직전법 시행, 집현전 폐지',
        '현량과 실시, 소격서 폐지, 위훈 삭제',
        '경국대전 반포, 6조 직계, 의정부 서사',
        '대동법 실시, 균역법 시행, 신해통공',
      ],
      correctIndex: 1,
      whyPoints:
          '조광조 = 현량과·소격서·위훈.\n'
          '호패법·경국대전은 앞 단원입니다.',
      why:
          '조광조는 현량과를 실시하고 소격서를 없애며 공로 없이 받은 훈작을 깎으려 했습니다. 호패법은 태종, 경국대전은 성종의 일입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-02-P-3',
      question: '조광조를 처형하고 사림을 내쫓은 사건은?',
      choices: [
        '무오사화',
        '갑자사화',
        '을사사화',
        '기묘사화',
      ],
      correctIndex: 3,
      whyPoints:
          '기묘 = 조광조.\n'
          '을사는 명종 때 외척입니다.',
      why:
          '기묘사화는 조광조의 급진 개혁에 중종과 훈구가 반발한 일입니다. 을사사화는 명종 때 외척의 세력 다툼입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-02-P-4',
      question: '중종 때 주세붕이 처음 세운 서원의 이름은?',
      choices: [
        '옥산 서원',
        '도산 서원',
        '병산 서원',
        '백운동 서원',
      ],
      correctIndex: 3,
      whyPoints:
          '첫 서원 = 백운동.\n'
          '사액 뒤 이름이 소수 서원입니다.',
      why:
          '주세붕이 세운 첫 서원은 백운동 서원입니다. 명종이 현판을 내려 ‘소수 서원’이라 부르게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-02-P-5',
      question: '사액 서원에 대한 설명으로 알맞은 것은?',
      choices: [
        '소수 서원이 백운동 서원으로 이름이 바뀌었다',
        '세조가 집현전을 서원으로 고쳤다',
        '왕이 현판을 내리고 노비와 서적 등을 지급했다',
        '일본의 3포에 설치한 학당이다',
      ],
      correctIndex: 2,
      whyPoints:
          '사액 = 현판 + 노비·서적.\n'
          '백운동 → 소수입니다.',
      why:
          '[조심하기] 사액은 왕이 현판을 내리는 일입니다. 백운동 서원이 사액을 받아 소수 서원이 된 것이지, 반대가 아닙니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-02-P-6',
      question: '조광조가 번역해 보급하고, 이이·이황이 우리 실정에 맞게 고친 향촌 규약은?',
      choices: [
        '향약',
        '경국대전',
        '향리',
        '과전법',
      ],
      correctIndex: 0,
      whyPoints:
          '향약 = 향촌 자치 규약.\n'
          '경국대전은 법전입니다.',
      why:
          '향약은 마을에서 서로 돕고 잘못을 바로잡는 규약입니다. 조광조가 『여씨 향약』을 번역하고, 이이와 이황이 널리 퍼뜨렸습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-421-03-P-1',
      question: '선조 즉위 이후 중앙 정치의 주도권을 잡은 세력은?',
      choices: [
        '훈구',
        '무신',
        '사림',
        '권문세족',
      ],
      correctIndex: 2,
      whyPoints:
          '선조 이후 = 사림 집권.\n'
          '훈구는 소멸합니다.',
      why:
          '서원과 향약으로 자란 사림이 선조 이후 조정을 맡습니다. 훈구는 이 시점에 앞자리에서 사라집니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-03-P-2',
      question: '사림이 동인과 서인으로 갈라진 직접적인 계기는?',
      choices: [
        '『조의제문』을 실은 사초 문제',
        '이조 전랑 자리의 임명 문제',
        '중종반정 공신의 위훈 삭제 문제',
        '호패법 시행을 둘러싼 갈등',
      ],
      correctIndex: 1,
      whyPoints:
          '동인·서인 = 이조 전랑.\n'
          '조의제문은 무오사화입니다.',
      why:
          '인사권을 쥔 이조 전랑을 누구로 정할지를 두고 사림이 갈라집니다. 『조의제문』은 무오사화의 빌미입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-03-P-3',
      question: '동인에 대한 설명으로 알맞은 것은?',
      choices: [
        '이이·성혼의 제자가 많고 경기·충청이 중심이다',
        '이황·조식의 제자가 많고 주로 영남 사림이다',
        '세조 공신에서 출발했다',
        '인조반정을 주도했다',
      ],
      correctIndex: 1,
      whyPoints:
          '동인 = 이황·조식, 영남.\n'
          '이이·성혼은 서인입니다.',
      why:
          '동인은 이황과 조식의 학문을 따르는 영남 사림이 중심입니다. 이이와 성혼의 제자는 서인입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-03-P-4',
      question: '이조 전랑의 권한으로 알맞은 것은?',
      choices: [
        '군대를 직접 지휘하고 병조를 대신한다',
        '과거 문과를 폐지하고 음서만 남긴다',
        '대동법을 실시하고 공인을 임명한다',
        '3사 관리를 심사·추천하고 후임을 추천한다',
      ],
      correctIndex: 3,
      whyPoints:
          '전랑 = 3사 추천·후임 추천.\n'
          '군사·세제와는 다른 자리입니다.',
      why:
          '이조 전랑은 이조의 정랑과 좌랑입니다. 3사를 고르고 다음 전랑을 추천하는 인사권이 핵심입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-03-P-5',
      question: '광해군 때 조정을 주도한 붕당은?',
      choices: [
        '서인',
        '남인',
        '노론',
        '북인',
      ],
      correctIndex: 3,
      whyPoints:
          '광해군 = 북인.\n'
          '인조반정 이후가 서인입니다.',
      why:
          '동인에서 갈라진 북인이 광해군 때 조정을 이끕니다. 서인이 중심이 되는 것은 인조반정 이후입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-421-03-P-6',
      question: '선조 때 동인과 서인의 정치 운영으로 알맞은 것은?',
      choices: [
        '서로의 차이를 인정하고 비판과 견제로 정치를 이끌었다',
        '처음부터 환국으로 상대 붕당을 한꺼번에 몰아냈다',
        '훈구와 사림이 다시 대등하게 권력을 나누어 가졌다',
        '일본과의 3포 무역 문제만 논의했다',
      ],
      correctIndex: 0,
      whyPoints:
          '초기 붕당 = 상호 존중·견제.\n'
          '환국은 뒤 시대입니다.',
      why:
          '처음의 붕당 정치는 상대의 학문을 인정하고 서로 견제하는 정치였습니다. 환국으로 상대를 한꺼번에 내쫓는 일은 조선 후기의 이야기입니다.',
    ),
  ];
}
