import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 가정법 총정리
/// 원고: Downloads/앱맵80__78_가정법_총정리_내용정리_최종개선본_v2.docx
/// 맵 unitIndex 80 · IDs: E-GR-D-53C-T/P
/// Word 헤더 앱 맵 78 · E-GR-B-61 는 쓰지 않음.

const grammarConditionalSummaryLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-53C-T',
    unitIndex: 80,
    kind: GrammarNodeKind.theory,
    titleKo: '80 가정법 총정리',
    subtitleKo: '시간과 현실의 거리를 함께 읽습니다 · 조건·가정·바람·숨은 조건을 하나의 판단 체계로 연결하기',
    goalKo:
        '현실적인 조건, 현재·미래의 원격 가정, 과거의 반대 사실 가정을 시간과 현실성으로 구별합니다. '
        'if절과 주절의 시간을 각각 확인하여 가정법 과거·과거완료·혼합 가정을 연결합니다. '
        'wish / I hope / It\'s time / would rather / as if / without / otherwise / should·were to / 도치에서도 같은 원리를 적용하고, '
        '형태를 고르기 전에 실제 상황과 가정한 상황의 관계를 복원합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-53C-P',
    unitIndex: 80,
    kind: GrammarNodeKind.practice,
    titleKo: '80 연습문제',
    subtitleKo: '시간 · 현실성 · 숨은 조건 작문',
    goalKo: '형태 목록보다 실제 시간과 현실의 거리를 먼저 보고 문장을 세웁니다.',
  ),
];

const d53cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '현실적인 조건',
    definition: '화자가 실제 가능성을 열어 둔 채 조건과 결과를 연결하는 관계입니다.',
  ),
  GrammarGlossaryEntry(
    term: '현실의 거리',
    definition: '화자가 어떤 상황을 사실로 단정하지 않고 현실에서 한 걸음 떨어뜨려 상상하는 정도입니다.',
  ),
  GrammarGlossaryEntry(
    term: '가정법 과거',
    definition: '현재·미래를 현실에서 떨어뜨려 가정할 때 과거형을 중심으로 나타내는 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '가정법 과거완료',
    definition: '이미 지나간 과거를 실제와 다르게 상상할 때 had + p.p.를 중심으로 나타내는 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '혼합 가정',
    definition: '조건과 결과가 서로 다른 시간에 놓이는 가정입니다.',
  ),
  GrammarGlossaryEntry(
    term: '의미상의 조건',
    definition: 'if가 직접 없어도 without / otherwise 등의 표현에서 if절로 바꾸어 확인할 수 있는 조건 관계입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'I hope · It\'s time · would rather',
    definition: 'I hope는 가능한 기대를 현재·미래형으로, It\'s time + 주어 + 과거형은 재촉·늦은 느낌을, would rather는 자신이나 상대의 행동에 대한 선호를 나타냅니다.',
  ),
];

final d53cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '현실적인 조건, 현재·미래의 원격 가정, 과거의 반대 사실 가정을 시간과 현실성으로 구별합니다.',
      'if절과 주절의 시간을 각각 확인하여 가정법 과거·과거완료·혼합 가정을 연결합니다.',
      'wish / if only / I hope / It\'s time / would rather / as if / without / but for / otherwise / should·were to / 도치에서도 같은 시간·현실성 원리를 적용합니다.',
      '문장의 형태를 고르기 전에 실제 상황과 가정한 상황의 관계를 복원하여 설명합니다.',
      '한 줄 정리 : 가정법 총정리의 출발점은 “무슨 공식인가?”가 아니라 ① 언제의 일인가 ② 현실적인 조건인가, 현실에서 거리를 둔 가정인가 ③ 조건과 결과가 어떤 시간에 놓이는가 ④ 화자가 미래 상황을 얼마나 조심스럽거나 원격적으로 제시하는가를 확인하는 것입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['실제 시간', '현실의 거리', '조건 시간', '결과 시간'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심 · 가정법1~가정법3을 한눈에 연결하기',
    paragraphs: [
      '가정법1~가정법3에서 배운 시간·현실성 원리를 한 체계로 잇습니다.',
      '<<If Mina studies hard, she will pass the test.>>  →  실제 가능성을 열어 둔 조건입니다.',
      '<<If Mina studied harder, she would get better results.>>  →  현재·미래를 현실에서 떨어뜨린 가정입니다.',
      '<<If Mina had studied harder, she would have passed the test.>>  →  지나간 과거를 실제와 다르게 상상합니다.',
      '<<I wish I had studied harder.>>  →  if가 없어도 지나간 현실과 다른 바람입니다.',
      '<<Without your help, I could not have finished it.>>  →  if가 없어도 과거 조건 관계를 복원할 수 있습니다.',
      '한 줄 정리 : 표현이 달라져도 “시간 → 현실성과 거리 → 조건과 결과 → 실제 상황”이라는 판단 순서는 유지됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 첫 판단은 형태가 아니라 실제 시간이다',
    paragraphs: [
      '<<If I had more time, I would help you.>>  →  had가 있지만 현재의 시간 부족을 가정합니다.',
      '<<If I had had more time yesterday, I would have helped you.>>  →  yesterday의 이미 끝난 과거를 다르게 상상합니다.',
      '<<I wish I knew the answer now.>>  →  knew가 있지만 현재의 바람입니다.',
      '과거형이나 had가 보인다고 시간을 자동으로 과거라고 정하지 않습니다. now, yesterday, tomorrow 같은 시간 표현과 문장 전체의 의미를 먼저 봅니다.',
      '한 줄 정리 : 시제 형태는 시간의 단서이지만, 가정법에서는 현실의 거리도 함께 나타낼 수 있으므로 실제 시간을 문맥에서 먼저 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53c-a1',
        prompt: '이 문장이 주로 가리키는 시간은?',
        sentence: 'If I had more time, I would read more.',
        options: ['현재·미래', '이미 끝난 과거', '과거완료의 실제 사실', '시간과 무관'],
        correctIndex: 0,
        explanation: 'had가 있어도 현재·미래의 원격 가정을 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-a2',
        prompt: '이 문장이 가리키는 것은?',
        sentence: 'If I had left earlier, I would have caught the bus.',
        options: ['현실적인 미래 조건', '현재 능력', '지나간 과거의 다른 가능성', '반복 습관'],
        correctIndex: 2,
        explanation: 'had left / would have caught는 지나간 과거를 실제와 다르게 상상합니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-a3',
        prompt: 'knew의 역할은?',
        sentence: 'I wish I knew the answer now.',
        options: ['과거 사실 확정', '실제 과거 보고', '미래 완료', '현재 현실과 다른 바람'],
        correctIndex: 3,
        explanation: 'now와 함께 knew는 현재 현실과 다른 바람을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현실적인 조건인가, 현실에서 거리를 둔 가정인가',
    paragraphs: [
      '<<If Mina comes tomorrow, we will start together.>>  →  올 가능성을 현실적인 조건으로 열어 둡니다.',
      '<<If Mina came tomorrow, we would start together.>>  →  같은 미래 상황을 현실에서 한 걸음 떨어뜨려 가정합니다.',
      '<<If Mina was at home yesterday, she probably heard the noise.>>  →  실제 과거의 조건일 수 있으므로 if + 과거형만 보고 가정법이라고 판단하지 않습니다.',
      '가정법의 “거리”는 객관적 확률을 숫자로 재는 규칙이 아닙니다. 화자가 상황을 실제 조건으로 다루는지, 조심스럽거나 상상적인 가정으로 제시하는지를 문맥에서 읽습니다.',
      '한 줄 정리 : if가 있는가, 과거형이 있는가보다 화자의 관점과 실제 시간을 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 조건의 시간과 결과의 시간을 따로 읽는다',
    paragraphs: [
      '조건과 결과가 같은 시간에 놓일 수도 있고 서로 다른 시간에 놓일 수도 있습니다. 혼합 가정에서는 “형태를 섞는다”가 아니라 원인과 결과의 실제 시간이 다르기 때문에 형태가 달라집니다.',
      '<<If I knew the answer, I would tell you.>>  →  조건과 결과가 모두 현재·미래입니다.',
      '<<If I had known the answer, I would have told you.>>  →  조건과 결과가 모두 과거입니다.',
      '<<If I had gone to bed earlier, I would not be so tired now.>>  →  조건은 과거, 결과는 현재입니다.',
      '<<If Mina were more careful, she would not have made that mistake yesterday.>>  →  현재의 성향이 과거 결과와 연결됩니다.',
      '한 줄 정리 : if절과 주절의 형태를 맞추기 전에 조건의 시간과 결과의 시간을 각각 표시합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '조건 시간과 결과 시간',
        afterParagraphIndex: 0,
        headers: ['조건의 시간', '대표 if절', '결과의 시간', '대표 주절'],
        rows: [
          ['현재·미래', 'If I knew the answer', '현재·미래', 'I would tell you.'],
          ['과거', 'If I had known the answer', '과거', 'I would have told you.'],
          ['과거', 'If I had slept earlier', '현재', 'I would not be tired now.'],
          [
            '현재의 성향',
            'If Mina were more careful',
            '과거',
            'she would not have made that mistake.',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53c-a4',
        prompt: '이 문장의 관계는?',
        sentence: 'If I had gone to bed earlier, I would not be so tired now.',
        options: [
          '현재 조건 → 미래 결과',
          '과거 조건 → 현재 결과',
          '과거 조건 → 과거 결과',
          '현실적인 조건',
        ],
        correctIndex: 1,
        explanation: '조건은 과거, 결과는 현재입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-a5',
        prompt: '이 문장의 관계는?',
        sentence:
            'If Mina were more careful, she would not have made that mistake yesterday.',
        options: [
          '현재의 성향 → 과거 결과',
          '과거 조건 → 현재 결과',
          '미래 조건 → 미래 결과',
          '실제 과거 보고',
        ],
        correctIndex: 0,
        explanation: '현재의 성향이 과거 결과와 연결되는 혼합 가정입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-a6',
        prompt: '혼합 가정을 판단할 때 가장 먼저 할 일은?',
        sentence: '혼합 가정',
        options: [
          '맨 먼저 would가 몇 번 나왔는지 센다',
          '시간을 보기 전에 if를 문장에서 지운다',
          '모든 동사 형태를 과거완료로 통일한다',
          'if절과 주절의 실제 시간을 각각 확인한다',
        ],
        correctIndex: 3,
        explanation: '조건과 결과의 실제 시간을 각각 확인하는 것이 먼저입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4–5. if가 없어도 같은 원리를 적용한다',
    paragraphs: [
      '<<I wish I knew the answer.>>  →  현재 현실과 다른 바람입니다.',
      '<<I wish I had studied harder.>>  →  지나간 과거에 대한 아쉬움입니다.',
      '<<Joon talks as if he knew everything.>>  →  현재의 말하기와 동시에 현실과 거리를 둔 비교입니다.',
      '<<Without your help, I could not have finished the work.>>  →  과거의 의미상 조건을 복원합니다.',
      '<<I took a taxi; otherwise, I would have been late.>>  →  “택시를 타지 않았더라면”이라는 조건 관계입니다.',
      '<<Had I known the truth, I would have told you.>>  →  If I had known the truth의 도치입니다.',
      'wish에서는 현재와 다른 상태는 과거형/could, 지나간 후회는 had + p.p., 앞으로 달라질 행동·상황은 would가 자연스러운 경우가 많습니다. wish + would를 단순한 미래 공식으로 만들지 않습니다.',
      '같은 거리의 원리는 I hope, It\'s time, would rather에도 이어집니다. <<I hope she will come.>>은 가능한 기대를 현재·미래형으로 말하고, <<It\'s time you started.>>는 “이미 시작할 때인데” 하는 재촉이며, <<I would rather you didn\'t wait.>>는 상대의 행동에 대한 선호입니다. 형태 목록을 늘리기보다, 그 과거형이 아쉬움인지 재촉인지 선호인지를 느낌으로 읽습니다.',
      'as if / as though는 현재형=사실, 과거형=거짓으로 단정하지 않습니다. Were / Had / Should 도치는 아무 if절에서나 if만 지우는 것이 아닙니다.',
      '<<If you should need help, call me.>> 는 조심스럽고 격식적인 미래 조건이 될 수 있고, <<If the plan were to fail, we would need another option.>> 은 미래 상황을 더 원격적으로 가정합니다. Should you need... / Were the plan to fail...처럼 도치될 수 있습니다.',
      '한 줄 정리 : if가 없는 표현도 시간과 현실성, 조건 관계를 복원하면 가정법1·2와 같은 체계 안에서 읽을 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 실제 상황은 어디까지 추론할 수 있을까?',
    paragraphs: [
      '<<If I had known about the meeting, I would have attended it.>>  →  회의 사실을 몰랐고 참석하지 않은 쪽을 자연스럽게 추론할 수 있습니다.',
      '<<If I had more money, I would buy the laptop.>>  →  현재 돈이 충분하지 않은 쪽을 자연스럽게 추론할 수 있습니다.',
      '<<If I won the lottery, I would travel around the world.>>  →  미래의 상상이라는 사실은 알 수 있지만, “당첨 확률이 정확히 얼마나 낮다”까지 문장만으로 정할 수는 없습니다.',
      '가정법은 실제와 다른 상황을 강하게 시사할 수 있지만, 문장에 없는 원인·감정·세부 사실까지 덧붙여서는 안 됩니다.',
      '한 줄 정리 : 실제 상황은 문장이 뒷받침하는 범위까지만 복원합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 최종 판단 순서 · 모든 가정 표현에 적용하기',
    paragraphs: [
      '실제 시간을 찾습니다. 현재·미래인지, 이미 끝난 과거인지 확인합니다. 현실적인 조건인지, 현실에서 거리를 둔 가정·바람인지 판단합니다.',
      'if절이 있다면 조건의 시간을, 주절에서는 결과의 시간을 각각 확인합니다. would / could / might와 would / could / might have + p.p.가 결과·가능·능력 중 무엇을 나타내는지 봅니다.',
      '조건과 결과의 시간이 다르면 혼합 가정인지 의미 관계를 확인합니다. wish / if only / as if / without / but for / otherwise / should·were to / 도치라면 같은 시간·현실성 원리로 다시 연결합니다.',
      '의미상의 조건이 있다면 완전한 if절로 바꾸어 관계를 확인합니다. 마지막에 문장이 뒷받침하는 범위 안에서 실제 상황을 추론하고 자연스럽게 해석합니다.',
      '한 줄 정리 : 시간 → 현실의 거리 → 조건 시간 → 결과 시간 → 미래 조건의 태도 → 특수 표현 복원 → 실제 상황 추론의 순서로 읽습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['시간', '현실의 거리', '조건·결과 시간', '특수 표현', '실제 상황'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53c-b1',
        prompt: '핵심은?',
        sentence: 'If it rains tomorrow, I will stay home.',
        options: ['과거 후회', '현실적인 미래 조건', '현재 반대 사실', 'wish'],
        correctIndex: 1,
        explanation: '실제 가능성을 열어 둔 미래 조건입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b2',
        prompt: 'knew의 핵심 역할은?',
        sentence: 'If I knew the answer, I would tell you.',
        options: ['명령', '실제 과거 보고', '미래 완료', '현재 현실과의 거리'],
        correctIndex: 3,
        explanation: 'knew는 현재 현실과의 거리를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b3',
        prompt: '시간은?',
        sentence: 'If I had known the answer, I would have told you.',
        options: ['현재', '미래', '지나간 과거', '반복 습관'],
        correctIndex: 2,
        explanation: 'had known / would have told는 지나간 과거입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b4',
        prompt: '이 문장은?',
        sentence: 'If I had slept earlier, I would not be tired now.',
        options: ['과거 조건 → 현재 결과', '현재 조건 → 과거 결과', '현실 조건', 'wish'],
        correctIndex: 0,
        explanation: '과거의 수면 조건이 현재의 피곤함과 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b5',
        prompt: '나타내는 것은?',
        sentence: 'I wish I had studied harder.',
        options: ['현실적인 조건', '현재 능력', '명령', '지나간 과거의 아쉬움'],
        correctIndex: 3,
        explanation: '이미 지나간 공부를 아쉬워합니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b6',
        prompt: '판단할 때 중요한 것은?',
        sentence: 'Joon talks as if he knew everything.',
        options: ['과거형이면 무조건 과거', '현실성의 거리와 사건 시간', 'if가 있는지', '주어의 수'],
        correctIndex: 1,
        explanation: '사실 여부를 공식으로 단정하지 않고 현실성과 시간을 함께 봅니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b7',
        prompt: '어떻게 읽는가?',
        sentence: 'Without your help, I could not have finished it.',
        options: [
          '현재의 실제 사실만 본다',
          '과거의 의미상 조건을 복원한다',
          '미래 명령이다',
          '비교 표현이다',
        ],
        correctIndex: 1,
        explanation: 'without의 숨은 과거 조건을 복원합니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b8',
        prompt: '원래 구조는?',
        sentence: 'Had I known the truth, I would have told you.',
        options: ['If I know', 'If I knew', 'If I had known', 'If I should know'],
        correctIndex: 2,
        explanation: 'Had I known = If I had known입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b9',
        prompt: '이 문장에 대한 설명은?',
        sentence: 'Should you need help, call me.',
        options: [
          '이 도치는 오직 과거 반대 사실만 나타낸다',
          'should가 과거완료를 만드는 말이다',
          '도움을 묻는 평범한 의문문이다',
          '격식적인 미래 조건으로도 쓰일 수 있다',
        ],
        correctIndex: 3,
        explanation: 'Should 도치는 격식적인 미래 조건으로도 쓰일 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-b10',
        prompt: '가정법 전체를 판단하는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '가정법에 붙인 공식 이름',
          '문장에 나온 과거형 개수',
          '실제 시간과 현실의 거리',
          '적힌 문장의 길이 자체',
        ],
        correctIndex: 2,
        explanation: '형태보다 실제 시간과 현실의 거리를 먼저 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 시간과 현실성으로 형태 고르기',
    paragraphs: [
      '가정법을 형태 목록으로 나누어 외우지 않습니다. 모든 문장에서 실제 시간과 현실의 거리를 먼저 확인한 뒤, 조건과 결과의 시간을 각각 읽습니다. should·were to의 미래 태도와 if가 없는 표현의 숨은 조건까지 찾습니다.',
      'if + 과거형만 보고 가정법 과거로 자동 분류하면 안 됩니다. <<If Mina was at home yesterday, she probably heard the noise.>> 는 실제 과거의 조건일 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53c-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If Mina ___ hard tomorrow, she will probably pass.',
        options: ['studies', 'studied', 'had studied', 'would study'],
        correctIndex: 0,
        explanation: '실제 가능한 미래 조건에서는 if절에 현재형 studies를 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If I ___ more time now, I would read more.',
        options: ['have', 'will have', 'had had', 'had'],
        correctIndex: 3,
        explanation: '현재의 원격 가정이므로 had가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If I had left earlier, I ___ the train.',
        options: ['catch', 'would catch', 'would have caught', 'will catch'],
        correctIndex: 2,
        explanation: '가정된 과거 결과는 would have caught입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If I had gone to bed earlier, I ___ so tired now.',
        options: ['would not be', 'would not have been', 'will not be', 'am not'],
        correctIndex: 0,
        explanation: '과거 조건이 현재 결과로 이어지므로 would not be입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence:
            'If Mina ___ more careful, she would not have made that mistake yesterday.',
        options: ['is', 'had been yesterday', 'will be', 'were'],
        correctIndex: 3,
        explanation: '현재의 성향이므로 were가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I wish I ___ the answer now.',
        options: ['know', 'knew', 'had known', 'will know'],
        correctIndex: 1,
        explanation: '현재와 다른 바람이므로 knew가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I wish I ___ harder last year.',
        options: ['study', 'studied', 'had studied', 'would study'],
        correctIndex: 2,
        explanation: 'last year의 지나간 일을 아쉬워하므로 had studied가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I wish it ___ raining.',
        options: ['were know', 'had stopped yesterday', 'knows', 'would stop'],
        correctIndex: 3,
        explanation: '앞으로 비가 그치기를 바라는 변화에는 would stop이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g9',
        prompt: '현실과 거리를 둔 태도에 알맞은 것은?',
        sentence: 'Joon talks as if he ___ everything.',
        options: ['knows', 'knew', 'had known tomorrow', 'will know'],
        correctIndex: 1,
        explanation: 'knew는 현재 현실과 거리를 둔 태도를 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Without your help, I ___ the work yesterday.',
        options: [
          'could not have finished',
          'cannot finish',
          'will not finish',
          'would not finish tomorrow',
        ],
        correctIndex: 0,
        explanation: '과거의 숨은 조건 결과이므로 could not have finished가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I took a taxi; otherwise, I ___ late.',
        options: ['am certainly', 'will certainly be', 'had already been', 'would have been'],
        correctIndex: 3,
        explanation: '실제로 택시를 탔고, 그렇지 않았더라면의 과거 결과입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ I known the truth, I would have told you.',
        options: ['Were', 'Had', 'Should', 'Did'],
        correctIndex: 1,
        explanation: 'Had I known = If I had known입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ the plan to fail, we would need another option.',
        options: ['Had', 'Were', 'Should', 'Did'],
        correctIndex: 1,
        explanation: 'Were the plan to fail = If the plan were to fail입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g14',
        prompt: '실제 과거의 조건일 수 있어 가정법 과거로 자동 분류하면 안 되는 것은?',
        sentence: '실제 과거의 조건',
        options: [
          'If I knew the answer to this hard question, I would tell you.',
          'If I had wings, I could fly anywhere I wanted to go.',
          'If I were you, I would wait before answering the question.',
          'If Mina was at home yesterday, she probably heard the noise.',
        ],
        correctIndex: 3,
        explanation: 'yesterday가 있으므로 실제 과거의 조건일 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g15',
        prompt: '“과거 조건 → 현재 결과”인 혼합 가정은?',
        sentence: '혼합 가정',
        options: [
          'If I had studied harder then, I would have passed the test.',
          'If I had studied harder, I might be more confident now.',
          'If I study every day, I will pass the exam.',
          'If I had more time these days, I would study harder.',
        ],
        correctIndex: 1,
        explanation: 'had studied는 과거 조건, might be now는 현재 결과입니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g16',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'It\'s time we ___ the meeting.',
        options: ['started', 'start', 'will start', 'had started tomorrow'],
        correctIndex: 0,
        explanation: 'It\'s time + 주어 + 과거형은 이미 시작할 때인데 아직이라는 재촉이므로 started가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g17',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I would rather you ___ anyone.',
        options: ['did not tell', 'do not tell', 'will not tell', 'are not telling'],
        correctIndex: 0,
        explanation: '상대의 행동에 대한 선호이므로 would rather 뒤에 주어 + 과거형 did not tell을 씁니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g18',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I hope Mina ___ the test tomorrow.',
        options: ['will pass', 'passed', 'had passed', 'would have passed'],
        correctIndex: 0,
        explanation: 'I hope는 가능한 기대를 현재·미래형으로 말하므로 will pass가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd53c-g19',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'But for the rain, we ___ the game.',
        options: ['would have won', 'will win', 'won yesterday', 'are winning'],
        correctIndex: 0,
        explanation: 'But for the rain은 과거의 숨은 조건이고, would have won이 그때 달라졌을 결과입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '가정법을 형태 목록으로 나누어 외우지 않습니다. 모든 문장에서 실제 시간과 현실의 거리를 먼저 확인한 뒤, 조건과 결과의 시간을 각각 읽습니다. should·were to의 미래 태도와 if가 없는 표현의 숨은 조건까지 찾습니다.',
    ],
  ),
];
