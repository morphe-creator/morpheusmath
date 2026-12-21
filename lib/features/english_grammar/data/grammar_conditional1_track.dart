import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 가정법1 · 현실적인 조건과 현실에서 거리를 둔 가정
/// 원고: Downloads/앱맵77__75_가정법1_내용정리_최종개선본_v5.docx
/// 맵 unitIndex 77 · IDs: E-GR-D-52Z-T/P
/// Word 헤더 앱 맵 75 · E-GR-B-58 는 쓰지 않음.

const grammarConditional1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52Z-T',
    unitIndex: 77,
    kind: GrammarNodeKind.theory,
    titleKo: '77 가정법1',
    subtitleKo: '현실적인 조건과 현실에서 거리를 둔 가정 · if가 있다고 모두 가정법은 아니다',
    goalKo:
        'if가 있는 문장이라고 모두 가정법은 아니라는 점을 이해합니다. '
        '실제 가능성을 열어 둔 조건과 현실에서 거리를 둔 현재·미래의 가정을 구별합니다. '
        '가정법에서 과거형이 실제 과거만을 뜻하지 않고, would / could / might가 가정한 결과·능력·가능성을 나타낸다는 점을 문장 전체에서 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52Z-P',
    unitIndex: 77,
    kind: GrammarNodeKind.practice,
    titleKo: '77 연습문제',
    subtitleKo: '현실 조건 · 가정법 과거 작문',
    goalKo: '화자가 상황을 얼마나 현실적으로 보는지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52zGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '조건',
    definition: '어떤 상황이 성립할 경우 그 결과가 어떻게 되는지를 나타내는 관계입니다.',
  ),
  GrammarGlossaryEntry(
    term: '가정',
    definition: '실제 사실이라고 단정하지 않고 어떤 상황을 상상해 보는 것입니다.',
  ),
  GrammarGlossaryEntry(
    term: '현실성과 현실의 거리',
    definition:
        '말하는 사람이 어떤 상황을 실제 가능성으로 열어 두는지, 아니면 현실에서 한 걸음 떨어진 가정으로 제시하는지. 객관적 확률만으로 결정되지 않고 화자의 관점과 문맥에 따라 달라질 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'if절 · 주절',
    definition: 'if절은 조건이나 가정의 내용을 제시하고, 주절은 그 조건·가정에 따른 결과를 말하는 중심 문장입니다.',
  ),
  GrammarGlossaryEntry(
    term: '가정법 과거',
    definition:
        '현재·미래에 대해 현실과 거리를 둔 가정을 나타낼 때 과거형을 사용하는 구조. 이름에 ‘과거’가 있어도 반드시 과거 시간을 뜻하지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'would / could / might',
    definition:
        '가정한 상황의 결과를 다르게 말하는 조동사. would는 결과·의지, could는 가능·능력, might는 더 조심스러운 가능성입니다.',
  ),
];

final d52zTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'if가 있는 문장이라고 모두 가정법은 아니라는 점을 이해합니다.',
      '실제 가능성을 열어 둔 조건과 현실에서 거리를 둔 현재·미래의 가정을 구별합니다.',
      '가정법에서 과거형이 실제 과거만을 뜻하지 않고 현실과의 거리를 나타낼 수 있음을 이해합니다.',
      'would / could / might가 가정한 상황의 결과·가능성·능력을 어떻게 나타내는지 문장 전체에서 읽습니다.',
      '한 줄 정리 : 가정법의 출발점은 if나 과거형의 모양이 아니라, 말하는 사람이 그 상황을 현실적인 가능성으로 보는지 현실에서 거리를 둔 상상으로 보는지 판단하는 것입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['현실성', '과거형의 역할', '주절 조동사'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '비교를 마치며 · 왜 가정법이 필요할까',
    paragraphs: [
      '비교 표현을 정리했으니, 이제부터는 조건과 가정으로 시선을 옮깁니다. 56에서 본 <<If it rains tomorrow, I will stay home.>>처럼 현실적인 조건만으로는, 화자가 “지금은 그렇지 않다”고 보는 상황을 말하기 어렵습니다.',
      '영어는 이미 있는 과거형을 조금 다른 용도로 빌려 씁니다. 과거형은 원래 시간적으로 지금에서 떨어진 일을 나타내지만, 가정법에서는 현실에서도 한 걸음 떨어진 상황을 나타내는 표지가 됩니다.',
      '<<If it rains tomorrow, I will stay home.>>  →  이 문장은 내일 비의 가능성을 열어 둔 현실적인 조건입니다. if가 있다고 해서 바로 가정법이라고 부를 필요는 없습니다.',
      '바로 이런 현실적인 조건과, 현실에서 거리를 둔 상상을 구별하려고 가정법이 필요합니다.',
      '한 줄 정리 : 가정법이 필요한 이유는 if가 있어서가 아니라, 화자가 실제 가능성으로 보지 않는 상황을 현실과의 거리로 말하기 위해서입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. if가 있다고 모두 가정법은 아니다',
    paragraphs: [
      '<<If it rains tomorrow, I will stay home.>>  →  실제로 내일 비가 올 가능성을 열어 둡니다. 아직 일어나지 않았지만 현실적인 조건입니다.',
      '<<If I were a bird, I would fly around the world.>>  →  실제로 나는 새가 아닙니다. 현실과 거리를 둔 상상입니다.',
      '두 문장 모두 if가 있지만 기능은 다릅니다. 첫 문장은 실제 가능성을 조건으로 두고, 두 번째 문장은 현실과 다른 상황을 상상합니다.',
      '<<If it rains tomorrow, I’ll stay home.>> / <<If it rained tomorrow, I’d stay home.>>  →  둘 다 언제의 이야기일까요? 둘 다 내일이에요. 첫 문장은 비가 올 가능성을 열어 두고, 두 번째는 말하는 사람이 그 가능성을 좀 더 멀게 보고 가정해요. rained를 보고 어제라고 판단하지 말고 tomorrow도 같이 확인해요.',
      '한 줄 정리 : if의 모양보다 “이 상황을 실제 가능성으로 보는가, 현실에서 거리를 둔 상상으로 보는가?”를 먼저 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 if, 다른 현실성',
        afterParagraphIndex: 1,
        headers: ['문장', '화자의 관점', '핵심 관계'],
        rows: [
          [
            'If it rains tomorrow, I will stay home.',
            '내일 비의 가능성을 열어 둠',
            '현실적인 조건',
          ],
          [
            'If I were a bird, I would fly around the world.',
            '실제로 새가 아님',
            '현실과 거리를 둔 가정',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52z-a1',
        prompt: '이 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If it rains tomorrow, I will stay home.',
        options: [
          '이 문장은 오직 현재 사실과 반대되는 가정이다.',
          '내일 비가 올 실제 가능성을 열어 둔 조건이다.',
          '화자는 이미 지나간 비 오는 날을 후회한다.',
          'if가 들어간 문장은 반드시 가정법이라고 본다.',
        ],
        correctIndex: 1,
        explanation: '실제로 비가 올 가능성을 열어 둔 조건입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-a2',
        prompt: '화자의 태도로 가장 알맞은 것은?',
        sentence: 'If I were a bird, I would fly around the world.',
        options: [
          '자신이 실제로 새일 가능성이 높다고 본다.',
          '이미 새였던 과거를 회상한다.',
          '현실과 다른 상황을 상상한다.',
          '미래에 반드시 새가 될 것이라고 예측한다.',
        ],
        correctIndex: 2,
        explanation: '실제로 나는 새가 아닙니다. 새가 된 상황을 현실과 거리를 두고 상상합니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'if가 있는 문장은 모두 가정법이다.',
        options: [
          'X. if는 현실적인 조건에도 쓰일 수 있다.',
          'O',
          'O. 미래를 말할 때만 그렇다.',
          'X. if는 가정법에서는 쓰이지 않는다.',
        ],
        correctIndex: 0,
        explanation: 'if는 현실적인 조건에도 사용되므로 모두 가정법은 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현실적인 조건 · 실제 가능성을 열어 두기',
    paragraphs: [
      '<<If Mina studies hard, she will pass the test.>>  →  Mina가 실제로 공부할 가능성과 합격할 가능성을 열어 둡니다.',
      '<<If the bus comes soon, we will arrive on time.>>  →  버스가 올 가능성을 현실적인 조건으로 둡니다.',
      '미래의 결과를 말하더라도 if절에서는 현재형을 사용하는 경우가 일반적입니다. 중요한 것은 “미래니까 will을 써야 한다”는 모양이 아니라, if절이 조건을 제시하고 주절이 그 조건의 결과를 말한다는 관계입니다.',
      '여기서 will은 대표적인 결과 표현입니다. 현실적인 조건의 주절에는 문맥에 따라 can, may, 명령문, 현재형 등이 올 수도 있습니다. 따라서 “if + 현재형, will + 동사원형”을 유일한 공식으로 외우지 않습니다.',
      '한 줄 정리 : 현실적인 조건문은 실제로 일어날 가능성을 열어 둔 채 “그 조건이 성립하면 어떤 결과가 생기는가”를 말합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3–4. 과거형의 두 번째 역할 · 현실 조건과 가정법 과거',
    paragraphs: [
      '<<If I knew the answer, I would tell you.>>  →  여기서 knew는 “과거에 알았다”는 뜻이 아닙니다. 현재는 답을 모르는 상황에서, 답을 알고 있는 상황을 상상합니다.',
      '<<If Mina had more time, she would read more books.>>  →  had가 실제 과거를 말하는 것이 아니라 현재 현실과 거리를 둔 가정을 나타냅니다.',
      '영어의 과거형은 시간상 과거를 나타낼 수 있지만, 가정법에서는 현실에서 한 걸음 떨어진 상황을 나타내는 데에도 사용될 수 있습니다. 시간적으로 ‘지금이 아님’을 표시하던 형태가, ‘현실이 아님’을 표시하는 데에도 쓰이는 것입니다. 따라서 과거형이 보인다는 이유만으로 무조건 과거 시간으로 해석하면 안 됩니다.',
      '<<If I know the answer, I will tell you.>> 는 답을 알게 될 가능성을 열어 둔 현실적인 조건이고, <<If I knew the answer, I would tell you.>> 는 현재는 답을 모르는 쪽에 가까운 가정입니다.',
      '같은 미래 상황도 화자가 어떻게 바라보느냐에 따라 표현이 달라질 수 있습니다. <<If Mina comes tomorrow, we will start together.>> 는 가능성을 현실적인 조건으로 열어 두고, <<If Mina came tomorrow, we would start together.>> 는 그 상황을 현실에서 한 걸음 떨어뜨려 가정합니다.',
      '현실적인 조건과 가정법 과거의 차이를 “가능성 50% 이상/이하”처럼 숫자로 나누지 않습니다. 같은 상황도 말하는 사람이 계획 가능한 조건으로 제시하는지, 조심스럽거나 상상적인 가정으로 제시하는지에 따라 표현이 달라질 수 있습니다.',
      '<<If Mina was at home yesterday, she probably heard the noise.>>  →  여기서 was는 “어제”라는 실제 과거 시간을 나타낼 수 있습니다. 화자는 Mina가 집에 있었는지 확정하지 않은 채 과거의 조건을 말합니다. 따라서 if 뒤에 과거형이 있다는 이유만으로 가정법 과거라고 판단하지 않습니다.',
      '한 줄 정리 : 가정법 과거의 과거형은 “과거 시간”보다 “현재·미래 현실에서의 거리”를 나타내는 경우가 핵심입니다. if + 과거형을 보았을 때도 먼저 실제 과거의 조건인지 구별합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '현실 조건과 가정법 과거',
        afterParagraphIndex: 3,
        headers: ['문장', '화자의 관점', '핵심 관계'],
        rows: [
          [
            'If I know the answer, I will tell you.',
            '답을 알게 될 가능성을 열어 둠',
            '현실적인 조건',
          ],
          [
            'If I knew the answer, I would tell you.',
            '현재는 답을 모르는 쪽에 가까움',
            '현실과 거리를 둔 가정',
          ],
          [
            'If Mina has enough money, she will buy the bag.',
            '돈이 충분할 가능성을 열어 둠',
            '현실적인 조건',
          ],
          [
            'If Mina had enough money, she would buy the bag.',
            '현재 돈이 충분하지 않은 상황을 상상',
            '현재 사실과 거리',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52z-a4',
        prompt: 'knew에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If I knew the answer, I would tell you.',
        options: [
          '반드시 과거에 답을 알았다는 뜻이다.',
          '현재 사실을 그대로 설명한다.',
          '미래 완료를 나타낸다.',
          '현재 현실과 거리를 둔 가정을 나타낸다.',
        ],
        correctIndex: 3,
        explanation: 'knew는 여기서 현재 현실과 거리를 둔 가정을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-a5',
        prompt: '가장 자연스럽게 추론할 수 있는 것은?',
        sentence: 'If Mina had more time, she would exercise every day.',
        options: [
          'Mina에게 현재 시간이 충분하지 않은 쪽에 가깝다.',
          'Mina는 과거에 매일 운동했다.',
          'Mina는 반드시 내일부터 운동한다.',
          'Mina는 시간과 관계없이 운동하지 않는다.',
        ],
        correctIndex: 0,
        explanation: '현재 시간이 충분하지 않은 상황이 자연스럽게 전제됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-a6',
        prompt: '다음 중 현실적인 조건에 더 가까운 문장은?',
        sentence: '현실적인 조건',
        options: [
          'If I were you, I would wait.',
          'If Mina had wings, she could fly.',
          'If the train arrives on time, we will catch the bus.',
          'If I knew everything, I would never make mistakes.',
        ],
        correctIndex: 2,
        explanation: '기차 도착을 실제 가능한 조건으로 두고 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–6. would / could / might · If I were you',
    paragraphs: [
      '<<If I had more time, I would read more books.>>  →  would는 가정한 상황에서의 결과나 의지를 나타냅니다.',
      '<<If I had more time, I could exercise every day.>>  →  could는 가정한 상황에서 가능한 능력·가능성을 나타냅니다.',
      '<<If I had more time, I might travel more often.>>  →  might는 가정한 상황에서의 가능성을 더 조심스럽게 나타냅니다.',
      'would / could / might를 모두 같은 “~할 텐데”로만 외우면 의미 차이를 놓치기 쉽습니다. 주절에서 어떤 결과·능력·가능성을 말하는지 확인합니다.',
      '이 단원에서 배우는 기본 가정 구조에서는 미래성을 나타내기 위해 if절에 would를 넣지 않습니다. If I had more time, I would help you.처럼 if절은 가정의 상황을 제시하고, would / could / might는 주절에서 그 상황의 결과를 나타냅니다.',
      '<<If I were you, I would apologize.>>  →  실제로 I와 you는 같은 사람이 될 수 없으므로 현실과 거리가 큰 가정입니다. 현실과 거리를 둔 가정에서는 be동사에 were를 사용하는 전통적인 형태가 널리 쓰입니다.',
      '일상적인 영어에서는 I/he/she와 함께 was가 들리기도 하지만, 가정법의 의미를 분명하게 나타내는 기본 형태로는 were를 익혀 두는 것이 좋습니다.',
      '한 줄 정리 : would는 가정한 결과, could는 가능·능력, might는 가능성을 나타내는 경우가 많습니다. If I were you는 “내가 너라면”이라고 조언할 때 자주 쓰는 표현입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '주절 조동사의 역할',
        afterParagraphIndex: 2,
        headers: ['조동사', '하는 일', '예문'],
        rows: [
          ['would', '가정한 결과·의지', 'If I had more time, I would read more books.'],
          ['could', '가능·능력', 'If I had more time, I could exercise every day.'],
          ['might', '조심스러운 가능성', 'If I had more time, I might travel more often.'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 현재 사실과 반대되거나 현실에서 거리를 둔 상황',
    paragraphs: [
      '<<If Mina were taller, she could reach the shelf.>>  →  현재 Mina의 키가 충분하지 않은 상황을 떠올릴 수 있습니다.',
      '<<If I had a car, I would drive to work.>>  →  현재 차가 없는 쪽의 의미가 자연스럽게 따라옵니다.',
      '<<If I won the lottery, I would travel around the world.>>  →  미래의 일이지만 화자가 단순한 예측보다 현실에서 한 발 떨어진 상상으로 말하고 있습니다.',
      '<<If I did not have to work tomorrow, I would go with you.>>  →  did not have는 과거에 일을 하지 않았다는 뜻이 아니라, 내일의 상황을 현실에서 거리를 두어 부정으로 가정합니다.',
      '가정의 내용이 부정이어도 원리는 같습니다. 과거형의 모양보다 실제 시간과 화자의 현실성 판단을 함께 봅니다.',
      '가정법 과거는 항상 “현재 사실의 정확한 반대”만을 뜻하지 않습니다. 현재 사실과 반대되는 경우도 많고, 미래라도 화자가 현실에서 한 발 떨어진 가정으로 제시할 수 있습니다.',
      '한 줄 정리 : 가정법 과거는 현재 사실과 반대되는 상황뿐 아니라, 현재·미래를 현실에서 한 발 떨어져 상상할 때도 사용할 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52z-a7',
        prompt: 'could가 나타내는 의미로 가장 알맞은 것은?',
        sentence: 'If I had more time, I could help you.',
        options: [
          '과거의 습관',
          '도울 수 있는 가능·능력',
          '반드시 돕겠다는 약속',
          '이미 도움을 준 사실',
        ],
        correctIndex: 1,
        explanation: 'could는 가정한 상황에서 가능한 능력·가능성을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-a8',
        prompt: '이 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If I were you, I would apologize.',
        options: [
          '과거에 실제로 상대방이 되었다는 뜻이다.',
          '미래에 반드시 상대방이 된다는 뜻이다.',
          'were는 항상 복수 주어에만 쓴다.',
          '현재 현실과 다른 상황을 상상하여 조언한다.',
        ],
        correctIndex: 3,
        explanation: 'If I were you는 현실과 다른 상황을 상상해 조언합니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-a9',
        prompt: '이 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If I won the lottery, I would travel around the world.',
        options: [
          '미래의 일을 현실에서 한 발 떨어져 가정할 수 있다.',
          'won이 있으므로 반드시 과거의 복권 당첨을 말한다.',
          '현재 사실을 그대로 설명한다.',
          'if절에는 과거형을 쓸 수 없다.',
        ],
        correctIndex: 0,
        explanation: '미래의 일이지만 현실에서 한 발 떨어져 가정하므로 과거형을 사용할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 최종 판단 순서',
    paragraphs: [
      'if절과 주절을 찾습니다.',
      'if절의 상황을 화자가 실제 가능성으로 열어 두는지, 현실과 거리를 둔 상상으로 보는지 확인합니다.',
      '현실적인 조건이라면 현재형 조건과 실제 가능한 결과 관계를 봅니다. 현실과 거리를 둔 가정이라면 과거형이 실제 과거인지, 현실성의 거리를 나타내는지 구별합니다.',
      '주절의 would / could / might가 결과·능력·가능성 중 무엇을 나타내는지 봅니다. 현재 사실과 반대되는 가정이라면 실제 상황이 무엇인지 문맥에서 추론하되, 모든 가정을 사실의 정확한 반대나 낮은 확률이라고 단정하지 않습니다.',
      '미래의 일이라도 화자가 현실에서 거리를 두어 가정하면 가정법 과거가 쓰일 수 있음을 확인합니다.',
      '한 줄 정리 : if → 현실성 → 과거형의 역할 → 주절의 조동사 → 실제 상황 추론 순서로 읽으면 가정법 과거의 의미가 자연스럽게 보입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['if절·주절', '현실성', '과거형의 역할', 'would / could / might', '실제 상황'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52z-b1',
        prompt: '가장 중요한 판단은?',
        sentence: 'If it rains tomorrow, I will stay home.',
        options: [
          '가장 먼저 과거 사실과 반대인지 보는가',
          '비가 올 실제 가능성을 조건으로 두는가',
          '이 문장도 복권 당첨 가능성이 낮은가',
          '화자가 현재 사실을 후회하는지를 보는가',
        ],
        correctIndex: 1,
        explanation: '실제 비가 올 가능성을 조건으로 둡니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b2',
        prompt: 'knew가 과거형인 핵심 이유는?',
        sentence: 'If I knew the answer, I would tell you.',
        options: [
          '항상 어제의 일을 말하기 위해',
          '미래 완료를 만들기 위해',
          '현재 현실과 거리를 둔 가정을 나타내기 위해',
          '주절의 시제를 과거로 맞추기 위해',
        ],
        correctIndex: 2,
        explanation: '과거형이 현재 현실과의 거리를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b3',
        prompt: 'could의 의미는?',
        sentence: 'If I had a car, I could drive to work.',
        options: [
          '운전할 수 있는 가능·능력',
          '과거에 운전했다',
          '반드시 운전하겠다',
          '운전하지 말라는 명령',
        ],
        correctIndex: 0,
        explanation: 'could는 가정한 상황에서의 가능·능력입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b4',
        prompt: 'were에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If I were you, I would wait.',
        options: [
          '이 were는 주어가 복수라서만 쓰였다',
          '이 were는 과거 진행형을 만드는 말이다',
          'were가 미래를 나타내는 조동사로 쓰였다',
          '현실과 거리를 둔 가정의 대표 형태이다',
        ],
        correctIndex: 3,
        explanation: 'were는 현실과 거리를 둔 가정의 대표 형태입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b5',
        prompt: '가장 가까운 설명은?',
        sentence: 'If Mina studies hard, she will pass the test.',
        options: [
          '실제 가능성을 열어 둔 조건',
          '현재 사실과 반대되는 가정',
          '과거에 대한 후회',
          '불가능한 신분 변화',
        ],
        correctIndex: 0,
        explanation: '공부할 실제 가능성을 열어 둔 조건입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b6',
        prompt: '자연스럽게 추론되는 현재 상황은?',
        sentence: 'If Mina were taller, she could reach the shelf.',
        options: [
          'Mina는 이미 도움 없이 선반에 손이 닿는다',
          'Mina는 현재 충분히 크지 않은 쪽에 가깝다',
          'Mina는 과거에 선반에 닿을 만큼 키가 컸다',
          'Mina는 앞으로 반드시 키가 더 크게 자란다',
        ],
        correctIndex: 1,
        explanation: '현재 키가 충분하지 않은 쪽의 의미가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b7',
        prompt: 'won에 대한 설명으로 알맞은 것은?',
        sentence: 'If I won the lottery, I would travel around the world.',
        options: [
          '이 won은 반드시 이미 당첨된 과거 사실만 뜻한다',
          '이 문장의 won은 현재완료를 만드는 형태이다',
          '미래의 일을 현실에서 거리를 두어 가정할 수 있다',
          '이런 won은 조건문 안에서는 아예 쓸 수 없다',
        ],
        correctIndex: 2,
        explanation: '미래의 일을 현실에서 거리를 두어 가정할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b8',
        prompt: '가정법 과거에 대한 설명으로 가장 정확한 것은?',
        sentence: '가정법 과거',
        options: [
          '과거의 사실만 말한다',
          'if가 없는 문장에는 절대 나타나지 않는다',
          '주절에는 항상 will만 쓴다',
          '현재·미래의 현실과 거리를 둔 가정을 나타낼 수 있다',
        ],
        correctIndex: 3,
        explanation: '가정법 과거는 현재·미래의 현실과 거리를 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b9',
        prompt: 'might는?',
        sentence: 'If I had more time, I might travel more often.',
        options: [
          '가정한 상황의 가능성을 조심스럽게 나타낸다',
          '과거의 의무를 나타낸다',
          '이미 여행했다는 사실을 나타낸다',
          'if절의 주어를 생략한다',
        ],
        correctIndex: 0,
        explanation: 'might는 가정한 상황의 가능성을 조심스럽게 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-b10',
        prompt: '조건문과 가정법을 구별하는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '과거형이 있는지 먼저 센다',
          'if절의 길이를 본다',
          '화자가 상황을 얼마나 현실적으로 보는지 확인한다',
          'would가 있으면 모두 가정법이라고 본다',
        ],
        correctIndex: 2,
        explanation: '형태보다 화자가 보는 현실성을 먼저 판단합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 현실적인 조건과 가정법 과거를 판단하기',
    paragraphs: [
      'if나 과거형을 먼저 찾지 말고, 화자가 그 상황을 실제 가능성으로 보는지 현실과 거리를 둔 상상으로 보는지 먼저 판단합니다.',
      'if + 과거형이 모두 가정법 과거는 아닙니다. 실제 과거의 조건인지, 현재·미래 현실과의 거리인지 시간 표현과 문장 관계로 구별합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52z-g1',
        prompt: '실제 가능한 조건에 알맞은 것은?',
        sentence: 'If the weather ___ nice tomorrow, we will go for a walk.',
        options: ['is', 'were', 'would be', 'had been'],
        correctIndex: 0,
        explanation: '실제 가능한 미래 조건에서는 if절에 현재형 is를 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g2',
        prompt: '현실과 거리를 둔 현재 가정에 알맞은 것은?',
        sentence: 'If I ___ more confident, I would speak in front of the class.',
        options: ['am', 'will be', 'were', 'have been'],
        correctIndex: 2,
        explanation: '현실과 거리를 둔 가정이므로 were가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g3',
        prompt: '“가입할 수 있을 텐데”에 알맞은 것은?',
        sentence: 'If Mina had more free time, she ___ join the club.',
        options: ['will', 'could', 'can', 'has'],
        correctIndex: 1,
        explanation: '“가입할 수 있을 텐데”는 could가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g4',
        prompt: '조언의 결과에 가장 자연스러운 것은?',
        sentence: 'If I were you, I ___ talk to the teacher first.',
        options: ['will', 'am', 'did', 'would'],
        correctIndex: 3,
        explanation: '조언의 가정 결과는 would가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g5',
        prompt: '현실적인 조건에 가장 가까운 문장은?',
        sentence: '현실적인 조건',
        options: [
          'If I were a bird, I would fly.',
          'If the train arrives soon, we will be on time.',
          'If I knew everything, I would never worry.',
          'If Mina had wings, she could fly.',
        ],
        correctIndex: 1,
        explanation: '기차 도착을 실제 가능한 조건으로 둡니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g6',
        prompt: '현재 사실과 거리를 둔 가정에 가장 가까운 문장은?',
        sentence: '현재 사실과 거리',
        options: [
          'If it rains, we will stay home.',
          'If the store is open, I will buy milk.',
          'If I had a car, I would drive to work.',
          'If the bus comes, we will leave.',
        ],
        correctIndex: 2,
        explanation: '현재 차가 없는 쪽에 가까운 가정입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g7',
        prompt: '가장 자연스러운 실제 상황 추론은?',
        sentence: 'If I knew his number, I would call him.',
        options: [
          '나는 현재 그의 번호를 모르는 쪽에 가깝다.',
          '나는 어제 그의 번호를 알았다.',
          '나는 반드시 곧 그에게 전화한다.',
          '나는 전화기를 가지고 있지 않다.',
        ],
        correctIndex: 0,
        explanation: '현재 번호를 모르는 상황이 자연스럽게 전제됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g8',
        prompt: 'could는?',
        sentence: 'If Mina were here, she could help us.',
        options: [
          '이미 일어난 과거의 사실이다',
          '앞으로 반드시 지켜야 할 의무',
          'could의 현재완료라는 뜻',
          '가정한 상황에서의 가능·능력',
        ],
        correctIndex: 3,
        explanation: 'could는 가정한 상황의 가능·능력을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g9',
        prompt: '다음 설명은 맞을까요?',
        sentence: '가정법 과거의 과거형은 언제나 과거 시간을 뜻한다.',
        options: [
          'O',
          'X. 현재·미래의 현실과 거리를 나타낼 수도 있다.',
          'O. if절에서만 그렇다.',
          'X. 과거형은 가정법에서 쓰이지 않는다.',
        ],
        correctIndex: 1,
        explanation: '가정법 과거의 과거형은 현실성의 거리를 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g10',
        prompt: 'won이 과거형인 이유로 가장 알맞은 것은?',
        sentence: 'If I won the lottery next year, I would travel abroad.',
        options: [
          'next year가 과거의 시간을 가리키기 때문이다.',
          '주절의 would에 시제를 맞추려고 하기 때문이다.',
          '미래 상황을 현실에서 거리를 두어 가정하기 때문이다.',
          '복권에 이미 당첨된 과거를 말하기 때문이다.',
        ],
        correctIndex: 2,
        explanation: 'next year의 미래라도 화자가 현실에서 거리를 두어 가정하면 won을 사용할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g11',
        prompt: '이 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If Mina studies tonight, she will finish the report.',
        options: [
          '현재 사실과 반대되는 가정',
          '실제 가능한 조건과 결과',
          '과거 후회',
          '불가능한 상상',
        ],
        correctIndex: 1,
        explanation: '공부할 실제 가능성과 결과를 말하는 조건문입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g12',
        prompt: '이 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If Mina studied more, she would improve faster.',
        options: [
          '현재·미래 현실과 거리를 둔 가정',
          '공부한 일이 이미 끝난 과거 사실',
          '반드시 그대로 이루어질 미래 결과',
          'Mina에게 공부를 더 하라는 명령문',
        ],
        correctIndex: 0,
        explanation: '현재·미래 현실에서 거리를 둔 가정입니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g13',
        prompt: '“살 텐데”에 가장 자연스러운 것은?',
        sentence: 'If I had more money, I ___ buy that laptop.',
        options: ['will', 'am', 'have', 'would'],
        correctIndex: 3,
        explanation: '“살 텐데”라는 가정 결과에는 would가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g14',
        prompt: '“살 수 있을 텐데”에 가장 자연스러운 것은?',
        sentence: 'If I had more money, I ___ buy that laptop.',
        options: ['could', 'will', 'must', 'did'],
        correctIndex: 0,
        explanation: '“살 수 있을 텐데”라는 가능에는 could가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd52z-g15',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'if가 있다고 모두 가정법은 아니다.',
        options: ['X', '현재형일 때만 X', 'O', '과거형일 때만 O'],
        correctIndex: 2,
        explanation: 'if는 현실적인 조건에도 사용됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '가정법을 if + 과거형 공식으로 외우지 않습니다. 먼저 말하는 사람이 그 상황을 얼마나 현실적으로 보는지를 판단합니다. 그다음 과거형과 would / could / might가 그 거리와 결과를 어떻게 나타내는지를 문장 전체에서 읽습니다.',
    ],
  ),
];
