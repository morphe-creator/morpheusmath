import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 접속사 총정리
/// 원고: Downloads/58_접속사_총정리_내용정리_개정최종본.docx
/// 맵 unitIndex 137 · IDs: E-GR-D-52I-T/P
/// Word 헤더 앱 맵 58 · E-GR-B-41 는 쓰지 않음.

const grammarConjSummaryLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52I-T',
    unitIndex: 60,
    kind: GrammarNodeKind.theory,
    titleKo: '60 접속사총정리',
    subtitleKo: '같은 급을 연결할까, 절을 설명하게 할까, 내용을 명사 자리로 넣을까?',
    goalKo:
        '등위접속사는 같은 급을 연결하고, 부사절은 중심 내용에 시간·조건·이유 등을 덧붙이며, '
        '명사절은 절 전체를 명사 자리에 넣음을 통합해서 판단합니다. '
        '접속사의 뜻보다 ‘무엇을 연결하고, 그 덩어리가 무슨 역할인가?’를 먼저 봅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52I-P',
    unitIndex: 60,
    kind: GrammarNodeKind.practice,
    titleKo: '60 연습문제',
    subtitleKo: '등위·부사절·명사절·전치사 구분 작문',
    goalKo: '연결 범위와 절의 역할을 먼저 보고 문장을 세웁니다.',
  ),
];

const d52iGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '등위접속사',
    definition: '같은 수준의 단어·구·절을 연결합니다. and / but / or / so.',
  ),
  GrammarGlossaryEntry(
    term: '부사절 접속사',
    definition: '완성된 중심 문장에 시간·조건·이유·양보·목적·결과를 덧붙입니다. when / if / because / although.',
  ),
  GrammarGlossaryEntry(
    term: '명사절 접속사',
    definition: '절 전체를 주어·목적어·보어 같은 명사 자리에 넣는다. that / whether / if / 의문사입니다.',
  ),
  GrammarGlossaryEntry(
    term: '같은 if',
    definition: '조건 부사절이면 ‘~라면’과 현재형, 목적어 명사절이면 ‘~인지’와 will도 가능합니다.',
  ),
  GrammarGlossaryEntry(
    term: '접속사 vs 전치사',
    definition: '접속사 뒤에는 절, 전치사 뒤에는 명사 역할의 덩어리입니다. because it rained / because of the rain.',
  ),
];

final d52iTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '등위접속사와 종속접속사의 가장 큰 차이를 ‘같은 급의 요소를 연결하는가 / 한 절이 다른 절에 역할을 더하는가’로 구분합니다.',
      '부사절 접속사는 중심 내용에 시간·조건·이유·양보·목적·결과를 덧붙입니다.',
      '명사절 접속사는 절 전체를 주어·목적어·보어 같은 명사 자리에 넣습니다.',
      'if가 조건 부사절에서는 ‘~라면’, 명사절에서는 ‘~인지’가 되는 이유를 문장 속 역할로 설명합니다.',
      'because / because of, although / despite처럼 접속사와 전치사는 뒤 구조로 가릅니다.',
      '한 줄 정리 : 접속사를 볼 때는 뜻보다 먼저 ‘무엇을 연결하고, 연결된 덩어리가 문장에서 어떤 역할을 하는가?’를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 접속사 전체의 큰 지도',
    paragraphs: [
      '등위접속사: 같은 수준의 요소를 연결합니다. <<I was tired, but I studied.>>',
      '부사절 접속사: 중심 내용에 시간·조건·이유 등을 추가합니다. <<I stayed home because I was sick.>>',
      '명사절 접속사: 절 전체를 명사 자리에 넣습니다. <<I know that he is honest.>>',
      '같은 ‘접속사’라는 이름을 쓰지만 연결 방식은 다릅니다. 단어의 한국어 뜻만 외우면 실제 문장 구조를 놓치기 쉽습니다.',
      '한 줄 정리 : 등위는 같은 급, 부사절은 설명, 명사절은 문장 속 명사 자리입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 등위접속사 · 같은 수준을 연결한다',
    paragraphs: [
      '<<She is kind and patient.>>  →  kind / patient가 같은 보어 자리에서 병렬됩니다.',
      '<<He opened the door and walked outside.>>  →  두 동사구가 같은 주어 He를 공유합니다.',
      '<<I was tired, but I finished my homework.>>  →  두 절을 대등하게 대비합니다.',
      'and는 추가, but은 대비, or는 선택, so는 앞 내용에서 결과입니다. 병렬 범위와 공통으로 생략된 주어·조동사·동사도 함께 확인합니다.',
      '한 줄 정리 : 등위접속사는 같은 역할의 단어·구·절을 같은 수준에서 연결합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52i-a1',
        prompt: '같은 보어 두 개를 추가 관계로 연결하는 것은?',
        sentence: 'She is kind ___ patient.',
        options: ['and', 'because', 'if', 'whether'],
        correctIndex: 0,
        explanation: 'kind와 patient는 같은 보어 자리에서 병렬됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-a2',
        prompt: '대비 관계는?',
        sentence: 'I was tired, ___ I finished my homework.',
        options: ['but', 'so', 'because', 'when'],
        correctIndex: 0,
        explanation: '두 절을 대등하게 대비합니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-a3',
        prompt: '앞 내용에서 결과가 이어지는 것은?',
        sentence: 'It was raining, ___ I stayed home.',
        options: ['so', 'if', 'whether', 'although'],
        correctIndex: 0,
        explanation: 'so는 등위적으로 결과를 이어 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 부사절 접속사 · 중심 내용에 관계를 덧붙인다',
    paragraphs: [
      '시간: when / before / after / while / until  →  언제? 어떤 순서로?',
      '조건: if  →  어떤 조건에서?  /  이유: because / since / as  →  왜?',
      '양보: although / though / even though  →  그런 상황인데도?',
      '목적: so that  →  무엇을 위해?  /  결과: so ... that / such ... that',
      '<<If it rains tomorrow, I will stay home.>>  →  if절은 조건을 덧붙이는 부사절입니다. 미래 의미라도 현재형 rains를 씁니다.',
      '한 줄 정리 : 부사절은 중심 문장을 완성한 뒤 ‘언제·조건·이유·양보·목적·결과’를 덧붙입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52i-b1',
        prompt: '이유 부사절 접속사는?',
        sentence: 'I stayed home ___ I was sick.',
        options: ['because', 'but', 'or', 'that'],
        correctIndex: 0,
        explanation: 'because절이 왜 집에 있었는지를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-b2',
        prompt: '양보 관계는?',
        sentence: '___ I was tired, I studied.',
        options: ['Although', 'Because', 'If', 'Whether'],
        correctIndex: 0,
        explanation: '예상과 어긋나는 배경을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If it ___ tomorrow, I will stay home.',
        options: ['rains', 'will rain', 'raining', 'rain will'],
        correctIndex: 0,
        explanation: '미래 조건 부사절에서는 기본적으로 현재형을 씁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 명사절 접속사 · 절 전체를 한 자리로 넣는다',
    paragraphs: [
      '<<I know that he is honest.>>  →  that he is honest 전체가 know의 목적어입니다. 하나의 사실·내용입니다.',
      '<<I don\'t know whether he will come.>>  →  whether절이 ‘올지’라는 여부를 목적어로 둡니다.',
      '<<I know where he lives.>>  →  where he lives 전체가 know의 목적어인 간접의문문입니다.',
      '부사절은 중심 문장에 관계를 더하고, 명사절은 동사가 필요로 하는 명사 자리를 직접 채웁니다. 절을 빼면 목적어가 비는지 먼저 봅니다.',
      '한 줄 정리 : 명사절은 절 전체를 동사가 필요로 하는 내용 자리나 다른 명사 자리에 넣습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 같은 if · 역할이 달라지면 의미도 달라진다',
    paragraphs: [
      '<<If it rains, I will stay home.>>  →  어떤 조건에서? → 조건 부사절 → ‘~라면’ → 보통 현재형',
      '<<I don\'t know if it will rain.>>  →  무엇을 모르나? → 목적어 명사절 → ‘~인지’ → 미래 내용에 will 가능',
      '따라서 ‘if 뒤에는 will을 쓰지 않는다’가 아니라, 먼저 if절이 조건 부사절인지 명사절인지 판단해야 합니다.',
      '한 줄 정리 : if는 뜻이 두 개인 것이 아니라, 절의 역할이 달라지면서 의미와 형태가 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 접속사와 전치사 · 뒤 구조를 본다',
    paragraphs: [
      '접속사 + 절: because it rained  /  although it was raining  /  while he was studying  /  after school ended',
      '전치사(표현) + 명사: because of the rain  /  despite the rain  /  during the class  /  after school',
      'before / after처럼 같은 단어가 접속사와 전치사 두 역할을 할 수도 있습니다. 단어 이름을 고정해서 외우지 말고 뒤에 절이 오는지, 명사 역할의 덩어리가 오는지 확인합니다.',
      '한 줄 정리 : 접속사와 전치사는 뜻보다 뒤 구조로 구분합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52i-c1',
        prompt: '알맞은 것은?',
        sentence: 'I stayed home ___ the rain.',
        options: ['because of', 'because', 'although', 'while'],
        correctIndex: 0,
        explanation: '뒤에 the rain이라는 명사구가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-c2',
        prompt: '알맞은 것은?',
        sentence: '___ the rain, we went out.',
        options: ['Despite', 'Although', 'Because', 'While'],
        correctIndex: 0,
        explanation: 'despite 뒤에는 명사 역할의 덩어리가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-c3',
        prompt: 'after school에서 after의 역할은?',
        sentence: 'after school',
        options: ['전치사', '접속사', '명사절 접속사', '등위접속사'],
        correctIndex: 0,
        explanation: '뒤에 school이라는 명사가 옵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 명사절과 부사절을 어떻게 구분할까?',
    paragraphs: [
      '<<I stayed home because I was sick.>>  →  because절은 중심 문장 전체에 이유를 덧붙입니다. 절을 빼도 I stayed home은 완성됩니다.',
      '<<I know that he was sick.>>  →  that절은 know의 목적어입니다. 절을 빼면 ‘무엇을?’ 자리가 빕니다.',
      '부사절은 시간·조건·이유 등을 설명하고, 명사절은 무엇을 알고·믿고·모르는지의 내용 자리를 채웁니다.',
      '한 줄 정리 : 부사절은 중심 내용에 관계를 더하고, 명사절은 문장의 한 자리를 직접 채웁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 간접의문문과 판단 순서',
    paragraphs: [
      '<<Where does she live?>>는 직접의문문, <<I know where she lives.>>는 질문의 내용이 목적어인 간접의문문입니다.',
      '<<Do you know where she lives?>>는 안쪽이 간접의문문이어도 전체 문장이 질문이므로 물음표를 씁니다.',
      '연결어를 찾고 → 단어·구·절 중 무엇을 잇는지 보고 → 같은 급이면 등위, 시간·조건·이유면 부사절, 명사 자리면 명사절입니다.',
      '뒤가 명사 덩어리이면 전치사인지 확인하고, if / before / after는 자리와 뒤 구조로 결정합니다.',
      '한 줄 정리 : 연결어의 이름을 먼저 외우지 말고, 연결 범위 → 문장 속 역할 → 의미 관계 순서로 판단합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52i-d1',
        prompt: '하나의 사실·내용을 목적어로 넣는 것은?',
        sentence: 'I know ___ he is honest.',
        options: ['that', 'if', 'when', 'because'],
        correctIndex: 0,
        explanation: 'that절이 know의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-d2',
        prompt: 'if절의 역할은?',
        sentence: 'I don\'t know if it will rain.',
        options: ['조건 부사절', '목적어 명사절', '형용사절', '전치사구'],
        correctIndex: 1,
        explanation: '‘무엇을 모르는가?’의 내용을 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'd52i-d3',
        prompt: 'Where does she live?를 I know 뒤에 넣은 자연스러운 형태는?',
        sentence: 'I know ___',
        options: [
          'I know where does she live.',
          'I know where she lives.',
          'I know where she live does.',
          'I know does she live where.',
        ],
        correctIndex: 1,
        explanation: '간접의문문에서는 기본 주어-동사 순서가 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '접속사는 단순히 문장을 이어 붙이는 말이 아닙니다. 같은 수준의 요소를 연결하기도 하고, 한 절을 중심 내용의 시간·조건·이유로 붙이기도 하며, 절 전체를 동사의 목적어 같은 명사 자리로 넣기도 합니다.',
      '접속사를 만났을 때는 먼저 무엇을 연결하고 그 덩어리가 문장에서 어떤 역할을 하는지 확인합니다.',
      '다음 단원 관계대명사1에서는 명사를 뒤의 절로 설명하는 구조를 읽습니다.',
    ],
  ),
];
