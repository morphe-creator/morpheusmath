import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 시제-심화1 · 완료진행형
/// 원고: Downloads/앱맵85__83_시제-심화1_완료진행형_내용정리_검토개선본_v2.docx
/// 맵 unitIndex 85 · IDs: E-GR-D-57-T/P
/// Word 헤더 앱 맵 85 · E-GR-S-01 는 쓰지 않음.

const grammarPerfProgLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-57-T',
    unitIndex: 85,
    kind: GrammarNodeKind.theory,
    titleKo: '85 시제-심화1 · 완료진행형',
    subtitleKo: '완료와 진행을 함께 쓰면 무엇을 더 정확하게 표현할 수 있을까?',
    goalKo:
        '완료진행형을 have been V-ing라는 공식으로만 외우지 않습니다. “기준 시점까지 이어져 온 과정”으로 이해합니다. '
        '현재완료·과거완료·미래완료와 각각의 완료진행형을 결과와 과정의 초점 차이로 비교합니다. '
        '상태 의미의 동사, for / since / by, been 뒤의 형태처럼 시험에서 자주 생기는 오판을 구별합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-57-P',
    unitIndex: 85,
    kind: GrammarNodeKind.practice,
    titleKo: '85 연습문제',
    subtitleKo: '기준 시점 · 결과와 과정 작문',
    goalKo: '기준 시점을 찾고 결과인지 과정인지 먼저 보고 문장을 세웁니다.',
  ),
];

const d57Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '기준 시점',
    definition: '사건을 바라보는 기준이 되는 현재·과거·미래의 한 시점입니다.',
  ),
  GrammarGlossaryEntry(
    term: '완료',
    definition: '사건을 그 자체로만 보지 않고 어떤 기준 시점과 연결하여 바라보는 관점입니다.',
  ),
  GrammarGlossaryEntry(
    term: '진행',
    definition: '사건을 한 덩어리의 사실보다 진행되는 과정으로 바라보는 관점입니다.',
  ),
  GrammarGlossaryEntry(
    term: '완료진행',
    definition: '어떤 활동이 기준 시점 이전부터 이어져 온 과정임을 드러내는 표현입니다. have / had / will have been V-ing.',
  ),
  GrammarGlossaryEntry(
    term: '결과 / 과정',
    definition: '“얼마나 해 놓았는가”와 “얼마나 계속 해 오고 있는가”처럼 화자가 앞에 내세우는 초점의 차이입니다.',
  ),
  GrammarGlossaryEntry(
    term: '상태 의미',
    definition: 'know, own, belong처럼 동작의 진행보다 상태를 나타내는 의미. 같은 동사라도 의미가 달라지면 진행형 가능성도 달라질 수 있습니다.',
  ),
];

final d57Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '완료진행형을 단순한 have been V-ing 공식으로만 외우지 않습니다. “기준 시점까지 이어져 온 과정”으로 이해합니다.',
      '현재완료·과거완료·미래완료와 각각의 완료진행형을 결과와 과정의 초점 차이로 비교합니다.',
      '상태를 나타내는 동사, for / since / by, been 뒤의 형태처럼 시험에서 자주 생기는 오판을 구별합니다.',
      '이미 배운 관계사·접속사·비교·가정법과 완료진행형을 함께 사용하여 더 긴 문장을 설계합니다.',
      '한 줄 정리 : 완료진행형을 고르는 출발점은 형태가 아니라, “어느 기준 시점까지 어떤 활동의 과정이 이어져 왔는가?”를 확인하는 것입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기준 시점', '앞에서 시작', '결과인가 과정인가'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '진행형은 이어지는 과정을, 완료형은 기준 시점과의 연결을 보여 줍니다.',
      '<<Mina is studying now.>>  →  지금 진행되는 과정입니다.',
      '<<Mina has studied English for three years.>>  →  과거부터 지금까지 연결된 사실입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 왜 완료와 진행을 함께 쓸까',
    paragraphs: [
      '먼저 쉬운 예를 봅시다. 완료는 기준 시점과의 연결을, 진행은 이어지는 과정을 보여 줍니다. 이 둘을 한꺼번에 말하고 싶을 때는 어떤 형태가 필요할까요?',
      '<<I have written five pages.>>  →  지금까지 다섯 페이지를 써 놓았다는 결과가 중요합니다.',
      '<<I have been writing for two hours.>>  →  지금까지 두 시간 동안 이어져 온 글쓰기 과정이 중요합니다.',
      '완료진행형은 완료와 진행을 단순히 붙여 놓은 형태가 아닙니다. 기준 시점 이전부터 시작된 활동이, 그 시점까지 이어져 온 과정을 한꺼번에 보여 줍니다.',
      '한 줄 정리 : 완료진행형을 보면 먼저 have / had / will만 보지 말고, “기준 시점은 언제이며 그때까지 무엇이 이어졌는가?”를 묻습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 기준 시점이 바뀌면 형태도 함께 바뀐다',
    paragraphs: [
      '현재 기준: <<Mina has been studying for three hours.>>  →  지금까지 세 시간 동안 공부 과정이 이어져 왔습니다.',
      '과거 기준: <<Mina had been studying for three hours when Joon arrived.>>  →  준이 도착한 과거 시점까지 세 시간 동안 공부 과정이 이어져 왔습니다.',
      '미래 기준: <<By noon, Mina will have been studying for three hours.>>  →  정오라는 미래 시점까지 공부 과정이 세 시간 이어져 있게 됩니다.',
      '새로운 세 공식을 따로 외우지 않습니다. “기준 시점”만 현재 → 과거 → 미래로 옮겨 가면 됩니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '기준 시점만 이동한다',
        afterParagraphIndex: 2,
        headers: ['기준', '형태', '의미'],
        rows: [
          ['현재', 'has been studying', '지금까지 이어진 과정'],
          ['과거', 'had been studying', '그 과거 시점까지 이어진 과정'],
          ['미래', 'will have been studying', '그 미래 시점까지 이어질 과정'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-a1',
        prompt: '기준 시점은?',
        sentence: 'Mina had been waiting for an hour when the bus arrived.',
        options: [
          '기다리기 시작한 순간',
          '지금',
          '버스가 도착한 과거 시점',
          '미래의 어느 시점',
        ],
        correctIndex: 2,
        explanation: 'had been waiting의 기준은 버스가 도착한 과거입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-a2',
        prompt: '기준 시점은?',
        sentence: 'By next June, Joon will have been working here for ten years.',
        options: ['next June', 'ten years ago', 'now', 'Joon의 출생 시점'],
        correctIndex: 0,
        explanation: 'By next June이 미래 기준점입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3–4. 현재완료진행 · 결과인가 과정인가',
    paragraphs: [
      '<<Mina has been studying since seven o’clock.>>  →  공부는 과거에 시작되었고, 기준 시점은 지금이며, 지금까지 이어져 온 공부의 과정에 초점이 있습니다.',
      '지금도 반드시 그 행동을 하고 있어야 할까요? 항상 그런 것은 아닙니다. 현재완료진행은 활동이 지금까지 이어지고 있을 수도 있습니다. 아주 최근까지 이어져, 그 흔적이나 결과가 현재에 남아 있을 수도 있습니다.',
      '<<It has been raining. The ground is wet.>>  →  비가 지금도 내리고 있을 수 있고, 방금 그쳤더라도 젖은 땅이라는 현재의 흔적이 남아 있다면 자연스럽습니다.',
      '<<Mina is tired because she has been running.>>  →  달리기가 방금 끝났더라도 지금 피곤하다는 결과와 연결될 수 있습니다.',
      '반복되는 활동도 가능합니다. <<I have been calling you all morning.>>  →  아침 내내 여러 차례 전화를 걸어 왔다는 뜻으로도 자연스럽습니다.',
      '<<I have written five pages.>>  →  지금까지 만들어진 결과·완료량에 초점입니다.',
      '<<I have been writing for two hours.>>  →  지금까지 이어진 활동·지속시간에 초점입니다.',
      '<<I have read the book.>> 는 책을 읽었다는 완료·경험이 자연스럽고, <<I have been reading the book.>> 은 읽는 활동이 이어져 왔다는 과정에 초점이 있습니다. 문맥에 따라 아직 다 읽지 않았을 수도 있습니다.',
      '한 줄 정리 : 완료형과 완료진행형의 차이는 “무조건 끝남 / 무조건 안 끝남”으로 나누지 않습니다. 결과·완료량과 과정·지속 가운데 무엇을 더 앞에 내세우는지 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-a3',
        prompt: '가장 중요한 관계는?',
        sentence: 'It has been snowing, and the streets are white.',
        options: [
          '미래의 계획',
          '최근까지 이어진 눈과 현재의 흔적',
          '과거에 완전히 끝난 경험',
          '반복되지 않는 순간 행동',
        ],
        correctIndex: 1,
        explanation: '최근까지 이어진 눈과 현재의 흔적이 연결됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–7. 둘 다 가능한 문장 · for / since · 상태 의미',
    paragraphs: [
      '<<I have lived here for ten years.>>  <<I have been living here for ten years.>>  두 문장 모두 자연스러울 수 있습니다. 첫 문장은 지금까지의 거주 사실·기간을 하나의 연결된 사실로 바라보기 쉽고, 두 번째 문장은 그동안 이어져 온 생활의 과정을 더 두드러지게 합니다.',
      '따라서 완료형과 완료진행형은 항상 “하나만 정답”인 관계가 아닙니다. 둘 다 자연스러운 문맥인데, 형태만 보고 하나를 틀렸다고 보지 않습니다.',
      'for는 기간을, since는 시작점을 알려 주는 중요한 시간 단서입니다. 하지만 이 표현들이 특정 시제를 자동으로 정하지는 않습니다.',
      '<<I have known Mina for ten years.>>  →  for가 있지만 have known이 자연스럽습니다.',
      '<<Mina has been studying for three hours.>>  →  계속된 공부 과정이므로 현재완료진행이 자연스럽습니다.',
      'know, believe, own, belong처럼 행동을 진행하는 과정보다 상태를 나타내는 뜻에서는, 보통 진행형을 쓰지 않습니다. <<I have known her for five years.>> 는 자연스럽습니다. <<I have been knowing her for five years.>> 는 일반적인 know의 상태 뜻에서는 자연스럽지 않습니다.',
      '“동사 이름 자체가 진행형 불가”라고 외우지는 않습니다. 같은 동사라도 활동·일시적 상황을 나타내는 의미로 쓰이면 진행형이 가능할 수 있습니다.',
      '한 줄 정리 : 시간 표현은 단서이지, 자동 공식이 아닙니다. 판단의 출발점은 동사가 그 문장에서 어떤 뜻으로 쓰였는가입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-a4',
        prompt: '가장 자연스러운 문장은?',
        sentence: 'know + 기간',
        options: [
          'I have been knowing Joon for five years.',
          'I have known Joon for five years.',
          'I am knowing Joon since 2021.',
          'I had knowing Joon for five years.',
        ],
        correctIndex: 1,
        explanation: '상태 의미의 know는 현재완료가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-a5',
        prompt: '다음 설명 중 옳은 것은?',
        sentence: '완료와 완료진행',
        options: [
          'for가 있으면 반드시 완료진행형이다.',
          '상태 의미의 동사도 항상 완료진행형을 쓴다.',
          '완료형과 완료진행형이 둘 다 가능한 문맥도 있다.',
          'since가 있으면 과거완료진행만 가능하다.',
        ],
        correctIndex: 2,
        explanation: '지속 가능한 동사에서는 문맥에 따라 둘 다 가능할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8–9. 과거완료진행 · 과거의 어느 시점까지',
    paragraphs: [
      '<<Mina had been studying for three hours when Joon arrived.>>  →  기준 시점은 Joon이 도착한 과거이고, 그보다 앞에서 공부가 시작되어 그 과거 시점까지 이어져 온 과정에 초점이 있습니다.',
      '<<Joon was tired because he had been running.>>  →  피곤했던 과거 시점보다 앞에서 달리기 과정이 이어졌고, 그 결과가 과거의 피곤함과 연결됩니다.',
      '그 과거 순간까지 반드시 계속되고 있었을까요? 과거완료진행 역시 기준 시점 바로 전까지 계속되었을 수도 있습니다. 그보다 조금 앞서 멈췄더라도, 과정의 흔적이 그 과거 시점에 남아 있을 수도 있습니다.',
      '<<When I arrived, Mina was studying.>>  →  내가 도착한 그 과거 순간에 공부가 진행 중이었습니다.',
      '<<When I arrived, Mina had been studying for two hours.>>  →  내가 도착하기 전부터 공부가 시작되어 그 과거 기준점까지 두 시간의 지속이 쌓여 있었습니다.',
      '<<Mina had finished the report before the meeting began.>>  →  회의 전에 보고서가 완성되었다는 결과입니다.',
      '<<Mina had been working on the report for three hours before the meeting began.>>  →  회의 전까지 세 시간 동안 작업이 이어졌다는 과정입니다.',
      '한 줄 정리 : 진행형은 “그 시점에 진행 중인가?”를 봅니다. 완료진행형은 “그 기준 시점보다 앞에서 시작되어, 얼마나 이어져 왔는가?”까지 함께 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-a6',
        prompt: '기다리기의 시작 시점과 기준 시점의 관계는?',
        sentence: 'When I arrived, Joon had been waiting for an hour.',
        options: [
          '도착한 이후의 어느 때에 기다리기가 새로 시작됨',
          '도착과 정확히 같은 순간에 기다리기가 함께 시작됨',
          '도착보다 앞서 시작해 그 과거 시점까지 이어짐',
          '아직 오지 않은 미래의 어느 때에 기다리기가 시작됨',
        ],
        correctIndex: 2,
        explanation: '도착보다 앞에서 시작해 그 과거 시점까지 이어졌습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '10–12. 미래완료진행 · by · been의 여러 쓰임',
    paragraphs: [
      '<<By next June, Mina will have been studying English for five years.>>  →  기준 시점은 next June이고, 그때까지 영어 공부 과정이 5년 동안 이어져 있게 됩니다.',
      '<<By noon, I will have written ten pages.>>  →  정오까지 열 페이지라는 결과량입니다.',
      '<<By noon, I will have been writing for four hours.>>  →  정오까지 네 시간 동안 이어진 과정입니다.',
      'by는 “그 시점까지”라는 기준점을 잡는 데 유용합니다. 하지만 완료진행형을 자동으로 정하지는 않습니다. <<By noon, I will have finished the report.>> 는 정오까지 완료될 결과이고, <<By noon, I will have been working on the report for four hours.>> 는 정오까지 이어질 작업 과정입니다.',
      '완료진행형의 핵심 모양은 have / has / had + been + V-ing입니다. been이라는 단어만 보고 판단하면 안 됩니다.',
      '<<Mina has been studying English.>>  →  has + been + studying: 현재완료진행.',
      '<<The road has been repaired.>>  →  has + been + repaired: 현재완료 수동태.',
      '<<Mina has been to Japan twice.>>  →  “일본에 다녀온 적이 있다”는 경험의 완료 표현입니다.',
      '한 줄 정리 : been 다음에 무엇이 오는지를 봅니다. 그리고 주어가 그 행동을 하는지, 그 행동을 받는지까지 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: 'been 뒤의 형태',
        afterParagraphIndex: 4,
        headers: ['문장', 'been 뒤', '관계'],
        rows: [
          ['Mina has been studying.', 'V-ing', '현재완료진행'],
          ['The road has been repaired.', 'p.p.', '현재완료 수동'],
          ['Mina has been to Japan twice.', 'to + 장소', '경험'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-a7',
        prompt: '가장 적절한 관점은?',
        sentence: '내년 6월이면 나는 이곳에서 10년째 일하고 있게 된다.',
        options: [
          '미래 기준점까지 이어질 과정',
          '과거의 단순 경험',
          '현재의 순간 행동',
          '미래 기준점과 무관한 사실',
        ],
        correctIndex: 0,
        explanation: '미래 기준점까지 이어질 근무 과정입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '13–14. 부정·의문 · 최종 판단 순서',
    paragraphs: [
      '<<Mina has not been sleeping well lately.>>  →  최근까지 이어진 “잠을 잘 못 자는 과정”을 현재와 연결합니다.',
      '<<How long have you been waiting?>>  →  지금까지 기다림이 얼마나 이어져 왔는지 묻습니다.',
      'How long이 있다고 무조건 완료진행형인 것은 아닙니다. 상태 의미라면 <<How long have you known her?>> 처럼 완료형이 자연스럽습니다.',
      '기준 시점을 찾습니다. 지금인가, 과거의 어느 순간인가, 미래의 어느 순간인가? 사건이 그 기준 시점보다 앞에서 시작했는지 확인합니다.',
      '결과·완료량을 말하는지, 이어진 과정·지속을 말하는지 판단합니다. 동사가 그 문장에서 진행되는 활동으로 자연스럽게 바라볼 수 있는지 확인합니다.',
      'for / since / by는 시간관계의 단서로 사용하되 특정 시제를 자동으로 결정하지 않습니다. been 뒤가 V-ing인지 p.p.인지, 또는 been to와 같은 경험 표현인지 확인합니다.',
      '한 줄 정리 : “형태를 보고 이름 붙이기”보다, “기준점 → 시간관계 → 결과/과정 → 동사의 의미” 순서로 판단합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['기준 시점', '앞에서 시작', '결과 / 과정', '동사의 의미', 'been 뒤'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-b1',
        prompt: '기준 시점은?',
        sentence: 'Mina has been studying for three hours.',
        options: ['공부 시작 전', '미래의 어느 시점', '현재', '준이 도착한 과거'],
        correctIndex: 2,
        explanation: 'has been studying은 현재를 기준으로 그 이전부터 이어진 과정을 봅니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b2',
        prompt: '가장 중요한 차이는?',
        sentence: 'I have written five pages. / I have been writing for two hours.',
        options: [
          '두 문장은 둘 다 반드시 이미 끝나 버린 완료 행동이다',
          '앞 문장은 결과량, 뒤 문장은 과정·지속에 초점이 있다',
          '앞의 have written만 현재와 관련이 있는 문장이다',
          '뒤의 have been writing만 과거시제 문장이다',
        ],
        correctIndex: 1,
        explanation: '완료와 완료진행의 핵심 비교는 결과·완료량과 과정·지속의 초점 차이입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b3',
        prompt: 'I have known Mina for ten years.가 자연스러운 이유는?',
        sentence: 'I have known Mina for ten years.',
        options: [
          'for가 있으면 동사의 뜻과 상관없이 항상 현재완료형만 요구해서',
          '목적어 Mina가 복수 명사이기 때문에 이 형태가 자연스러워서',
          '이 문장의 know가 아직 오지 않은 미래의 한 행동 의미라서',
          '이 문장의 know가 상태 의미라 진행형과 잘 어울리지 않아서',
        ],
        correctIndex: 3,
        explanation: '상태 의미의 know는 보통 진행형으로 표현하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b4',
        prompt: '옳은 설명은?',
        sentence: 'It has been raining. The ground is wet.',
        options: [
          '비가 방금 그쳤더라도 현재의 흔적이 남아 있으면 자연스러울 수 있다',
          '이 표현이 맞으려면 반드시 지금 이 순간에도 비가 오고 있어야 한다',
          '이 두 문장은 아직 오지 않은 미래에 비가 올 것이라는 예측일 뿐이다',
          '이 문장의 has been은 과거의 단 한 번뿐인 비 경험을 말한다',
        ],
        correctIndex: 0,
        explanation: '현재완료진행은 최근까지의 과정과 현재의 결과를 연결할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b5',
        prompt: '기준 시점은?',
        sentence: 'Mina had been studying when Joon arrived.',
        options: ['현재', 'Mina가 태어난 때', 'Joon이 도착한 과거 시점', '미래의 시험일'],
        correctIndex: 2,
        explanation: 'had been V-ing은 과거 기준점 이전부터 이어진 과정입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b6',
        prompt: '강조되는 것은?',
        sentence: 'By next June, Joon will have been working here for ten years.',
        options: [
          '지금 이 시점까지 이미 다 끝난 근무의 결과량',
          'next June까지 이어질 근무 과정과 기간',
          'next June 이전의 과거 한 번의 근무 경험',
          '지금 이 순간에만 보이는 그의 현재 근무 상태',
        ],
        correctIndex: 1,
        explanation: '미래완료진행은 미래 기준점까지 이어질 과정과 지속기간을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b7',
        prompt: '문법 관계는?',
        sentence: 'The road has been repaired.',
        options: ['현재진행', '현재완료진행', '과거완료', '현재완료 수동태'],
        correctIndex: 3,
        explanation: 'been 뒤에 repaired라는 p.p.가 와서 수동 관계를 만듭니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b8',
        prompt: '설명으로 가장 적절한 것은?',
        sentence:
            'I have lived here for ten years. / I have been living here for ten years.',
        options: [
          '문맥에 따라 둘 다 자연스러울 수 있다',
          '첫 문장은 항상 틀리다',
          '둘째 문장은 반드시 이미 이사를 갔다는 뜻이다',
          'for 때문에 둘째만 가능하다',
        ],
        correctIndex: 0,
        explanation: '지속 가능한 동사에서는 사실·기간과 과정의 초점에 따라 둘 다 가능할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b9',
        prompt: 'for / since / by에 대한 설명으로 옳은 것은?',
        sentence: '시간 표현',
        options: [
          'for가 있으면 동사의 의미와 상관없이 반드시 늘 현재완료진행형이다',
          'since가 있으면 기준 시점과 상관없이 과거완료진행형만 가능하다',
          '시간관계를 보여 주는 단서이지만 시제를 자동으로 결정하지는 않는다',
          'by가 있으면 과정이든 결과든 상관없이 항상 미래완료진행형만 가능하다',
        ],
        correctIndex: 2,
        explanation: '시간 표현은 판단 단서이지 자동 공식이 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'd57-b10',
        prompt: '묻는 핵심은?',
        sentence: 'How long have you been waiting?',
        options: [
          '기다림이 이어진 장소를 묻는 표현',
          '현재까지 이어져 온 기다림의 기간',
          '앞으로 만나게 될 미래의 약속 시각',
          '함께 기다린 사람이 몇 명인지 그 수',
        ],
        correctIndex: 1,
        explanation: 'How long은 여기서 현재까지 이어진 과정의 지속기간을 묻습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 기준점과 결과·과정을 판단하기',
    paragraphs: [
      '기준 시점을 먼저 찾고, 그 시점까지 이어진 활동의 과정인지 결과인지 판단한 뒤 완료형·완료진행형과 다른 구조를 선택합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina ___ since seven o’clock.',
        options: ['studies', 'studied', 'has been studying', 'had studied'],
        correctIndex: 2,
        explanation: '과거에 시작해 지금까지 이어진 공부 과정입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ Joon for ten years.',
        options: [
          'have known',
          'have been knowing',
          'am knowing',
          'had knowing',
        ],
        correctIndex: 0,
        explanation: 'know의 상태 의미이므로 현재완료가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'When the bus came, I ___ for an hour.',
        options: ['waited', 'have waited', 'was waited', 'had been waiting'],
        correctIndex: 3,
        explanation: '버스가 온 과거 시점 이전부터 기다림이 이어졌습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'By next month, Mina ___ here for five years.',
        options: [
          'works',
          'will have been working',
          'has been working',
          'had worked',
        ],
        correctIndex: 1,
        explanation: '미래 기준점까지 이어질 근무 과정입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g5',
        prompt: '밑줄 구조의 설명으로 알맞은 것은?',
        sentence: 'The bridge has been repaired.',
        options: ['현재완료진행', '현재진행 수동', '현재완료 수동', '과거완료진행'],
        correctIndex: 2,
        explanation: 'has been + p.p.는 현재완료 수동입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g6',
        prompt: '결과량을 강조하는 가장 자연스러운 형태는?',
        sentence: 'I ___ five emails so far.',
        options: [
          'have been writing',
          'have written',
          'had been writing',
          'will write',
        ],
        correctIndex: 1,
        explanation: 'five emails라는 완료량이 중심입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'My hands are covered in paint because I ___.',
        options: [
          'painted',
          'had been painting',
          'have painted',
          'have been painting',
        ],
        correctIndex: 3,
        explanation: '최근까지 이어진 페인트칠 과정과 현재 흔적이 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g8',
        prompt: '완료된 결과량을 강조한다.',
        sentence: 'By noon, she ___ five reports.',
        options: [
          'will have finished',
          'will be finishing',
          'has finished',
          'will have been writing',
        ],
        correctIndex: 0,
        explanation: '미래 기준점까지 완료될 결과량이므로 미래완료가 적절합니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g9',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ this book all morning, but I have not finished it yet.',
        options: ['already read through', 'have already read', 'have been reading', 'had previously read'],
        correctIndex: 2,
        explanation: '아침 내내 이어진 읽기 과정이 중심입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'When we left the house, it ___ for hours.',
        options: [
          'has been raining',
          'had been raining',
          'was raining',
          'will have been raining',
        ],
        correctIndex: 1,
        explanation: '집을 나선 과거 시점 이전부터 비가 이어졌습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g11',
        prompt: '두 문장에 대한 설명으로 알맞은 것은?',
        sentence: 'I have lived here for years. / I have been living here for years.',
        options: [
          '첫 문장만 가능',
          '둘째만 가능',
          '둘 다 항상 같은 뉘앙스',
          '문맥과 초점에 따라 둘 다 가능',
        ],
        correctIndex: 3,
        explanation: '지속 가능한 동사에서는 두 형태가 모두 자연스러울 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'He ___ this car since 2020.',
        options: [
          'has owned',
          'has been owning',
          'is owning since',
          'had owning',
        ],
        correctIndex: 0,
        explanation: 'own의 소유 상태 의미는 보통 진행형으로 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g13',
        prompt: '3월에 영어를 배우기 시작했고 지금도 수업을 듣고 있어요. 시작한 때부터 지금까지의 기간 전체를 묻는 질문은?',
        sentence: 'You started learning English in March, and you’re still taking classes.',
        options: [
          'How long did you study English before March?',
          'How long have you been learning English?',
          'How long will you study English next year?',
          'How long had you studied English before March?',
        ],
        correctIndex: 1,
        explanation: '시작한 때부터 지금까지 이어지는 기간을 묻으므로 have you been learning을 씁니다. 다른 보기 중 두 개는 3월 이전, 하나는 내년의 기간을 묻습니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g14',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The road ___ since Monday because of the accident.',
        options: [
          'has been closing',
          'has been closed',
          'has been being close',
          'had closing',
        ],
        correctIndex: 1,
        explanation: '도로가 닫힌 상태가 현재까지 이어진 현재완료 수동 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'd57-g15',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'By next year, Mr. Kim ___ at this school for twenty years.',
        options: [
          'has already fully taught',
          'had already taught once',
          'teaches every single day',
          'will have been teaching',
        ],
        correctIndex: 3,
        explanation: '내년이라는 미래 기준점까지 교직 과정이 20년 이어집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '기준 시점을 먼저 찾습니다. 그 시점까지 이어진 활동이 과정인지 결과인지 판단한 뒤, 완료형·완료진행형과 다른 구조 가운데 알맞은 것을 고릅니다.',
      '다음 단원 예고 · 85-1 화법: 기준 시점이 바뀌면 형태가 함께 바뀌듯이, 다른 사람의 말을 전할 때도 원래 말한 시점과 지금 전하는 시점을 맞춰 인칭·시제·시간 표현을 읽습니다.',
    ],
  ),
];
