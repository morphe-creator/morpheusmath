import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 가정법2 · 이미 지나간 일을 다르게 상상하다
/// 원고: Downloads/앱맵78__76_가정법2_내용정리_최종개선본_v3.docx
/// 맵 unitIndex 78 · IDs: E-GR-D-53-T/P
/// Word 헤더 앱 맵 76 · E-GR-B-59 는 쓰지 않음.

const grammarConditional2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-53-T',
    unitIndex: 78,
    kind: GrammarNodeKind.theory,
    titleKo: '78 가정법2',
    subtitleKo: '이미 지나간 일을 다르게 상상하다 · 과거 사실과 가정법 과거완료',
    goalKo:
        '이미 끝난 과거 사실과, 그 과거를 다르게 상상하는 가정을 구별합니다. '
        'if절의 had + p.p.가 단순한 과거완료와 달리 과거 사실에서 거리를 둘 수 있음을 이해합니다. '
        'would / could / might have + p.p.와, 조건과 결과가 서로 다른 시간에 놓이는 혼합 가정을 문장 관계로 판단합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-53-P',
    unitIndex: 78,
    kind: GrammarNodeKind.practice,
    titleKo: '78 연습문제',
    subtitleKo: '가정법 과거완료 · 혼합 가정 작문',
    goalKo: '이미 끝난 실제 과거와 다시 상상한 과거를 먼저 구별하고 문장을 세웁니다.',
  ),
];

const d53Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '가정법 과거완료',
    definition: '이미 지나간 과거 사실과 다른 상황을 상상할 때 if절에 had + p.p.를 사용하는 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '과거 사실',
    definition: '이미 일어나서 현재에는 바꿀 수 없는 과거의 사건이나 상태입니다.',
  ),
  GrammarGlossaryEntry(
    term: '조동사 완료형',
    definition:
        'would / could / might + have + p.p.처럼 조동사 뒤에 완료형을 이어, 가정한 과거의 결과를 나타내는 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '실제 상황 추론',
    definition:
        '가정문이 실제 과거와 다른 상황을 전제로 할 때, 문맥에서 자연스럽게 따라오는 실제 과거를 되짚는 것. 문장에 없는 세부 사실까지 단정하지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '혼합 가정',
    definition: 'if절의 조건과 주절의 결과가 서로 다른 시간에 놓이는 가정입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'had had',
    definition: '첫 had는 완료형을 만드는 조동사, 두 번째 had는 “가지다/시간이 있습니다”의 본동사. p.p.',
  ),
];

final d53Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '이미 끝난 과거 사실과, 그 과거를 다르게 상상하는 가정을 구별합니다.',
      'if절의 had + p.p.가 단순한 과거완료와 달리 과거 사실에서 거리를 두는 역할을 할 수 있음을 이해합니다.',
      'would / could / might have + p.p.가 가정한 과거의 결과·가능성·능력을 어떻게 나타내는지 읽습니다.',
      '조건과 결과가 서로 다른 시간에 놓이는 혼합 가정을 문장 관계로 판단합니다.',
      '한 줄 정리 : 가정법 과거완료의 출발점은 had p.p. 모양이 아니라, 이미 끝난 과거를 실제와 다르게 다시 상상하는 데 있습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['실제 과거', '다시 상상한 과거', '달라졌을 결과'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심 · 시간을 한 단계 뒤로',
    paragraphs: [
      '가정법1에서는 if의 모양만 보고 판단하지 않고, 화자가 상황을 현실적인 가능성으로 보는지 현실에서 거리를 둔 가정으로 보는지를 먼저 확인했습니다.',
      '<<If I had more time, I would read more books.>>  →  had는 과거 사건이 아니라 현재 현실과 거리를 둔 가정을 나타냅니다.',
      '이번 단원에서는 시간을 한 단계 더 뒤로 옮깁니다. 현재의 비현실에 과거형을 썼으니, 이미 끝난 과거의 비현실은 그보다 한 단계 더 먼 형태인 had + p.p.를 씁니다. 이미 지나간 일을 “그때 달랐더라면”이라고 다시 상상하는 것입니다. 이름을 ‘과거완료’라고 해서 단순한 선후 배열로만 읽지 않습니다.',
      '한 줄 정리 : “과거완료”라는 이름보다, 어느 사건이 실제 과거이고 어느 부분이 다시 상상한 과거인지 구별하는 것이 먼저입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 이미 지나간 과거는 바꿀 수 없지만, 다르게 상상할 수 있다',
    paragraphs: [
      '<<I left home late, so I missed the bus.>>  →  실제로 일어난 과거입니다.',
      '<<If I had left home earlier, I would have caught the bus.>>  →  실제 과거와 다른 상황을 다시 상상합니다.',
      '두 번째 문장은 과거를 바꾸는 것이 아닙니다. 이미 끝난 사실을 기준으로 “그때 조건이 달랐다면 결과도 달랐을 텐데”라고 상상하는 것입니다.',
      '한 줄 정리 : 가정법 과거완료는 이미 끝난 과거를 사실 그대로 보고한 뒤, 그 과거와 다른 가능성을 되돌아보는 구조입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53-a1',
        prompt: '이 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If I had left home earlier, I would have caught the bus.',
        options: [
          '이 문장은 현재의 낮은 가능성만 열어 둔다.',
          '이미 지나간 과거를 실제와 다르게 상상한다.',
          '이 문장은 미래의 계획을 이미 확정한다.',
          '이 문장은 과거 사실을 있는 그대로 전한다.',
        ],
        correctIndex: 1,
        explanation: '이미 끝난 과거를 실제와 다르게 상상합니다.',
      ),
      GrammarMcProblem(
        id: 'd53-a2',
        prompt: '자연스럽게 추론되는 실제 과거는?',
        sentence: 'If I had left home earlier, I would have caught the bus.',
        options: [
          '나는 집에서 일찍 나왔다.',
          '나는 버스를 탔다.',
          '나는 집에서 늦게 나왔고 버스를 놓쳤다.',
          '실제 과거는 전혀 추론할 수 없다.',
        ],
        correctIndex: 2,
        explanation: '더 일찍 나왔더라면 탔을 텐데라는 가정은 실제로 늦게 나와 놓친 과거를 전제로 합니다.',
      ),
      GrammarMcProblem(
        id: 'd53-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '가정법 과거완료는 이미 일어난 과거를 실제와 다르게 상상한다.',
        options: [
          'O',
          'X. 현재 사실만 상상한다.',
          'X. 미래 사실만 상상한다.',
          'X. 실제 과거를 그대로 말한다.',
        ],
        correctIndex: 0,
        explanation: '가정법 과거완료는 이미 지나간 과거를 실제와 다르게 되돌아봅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2–3. had + p.p.와 would have + p.p.',
    paragraphs: [
      '<<If Mina had studied harder, she would have passed the test.>>  →  had studied는 단순히 “더 이전의 과거”를 배열하기 위해 쓰인 것이 아닙니다. 실제로는 충분히 공부하지 않았던 과거와 거리를 두고, 다른 과거를 상상합니다.',
      'had + p.p.가 보인다고 모두 가정법은 아닙니다. 문장 전체가 실제 과거의 시간 순서를 설명하는지, 실제와 다른 과거를 가정하는지 먼저 확인해야 합니다.',
      '<<Mina had left before I arrived.>>  →  실제 과거 사건 두 개의 시간 순서를 설명합니다. 가정이 아닙니다.',
      '<<If Mina had left earlier, she would have caught the bus.>>  →  이미 끝난 실제 과거와 다른 상황을 상상합니다.',
      '<<If I had known about the meeting, I would have attended it.>>  →  실제로는 회의 사실을 몰랐고, 참석하지 않은 쪽의 의미가 자연스럽게 따라옵니다.',
      'would have attended는 실제로 참석했다는 뜻이 아닙니다. 가정한 과거 조건이 성립했을 때 생겼을 결과를 나타냅니다.',
      '<<If we had taken a taxi, we would have arrived on time.>>  →  택시를 탔더라면 제시간에 도착했을 텐데.',
      '한 줄 정리 : would have + p.p.는 “그 과거 조건이 달랐다면 이런 결과가 생겼을 텐데”라는 가정된 과거 결과를 나타냅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. could / might have + p.p.',
    paragraphs: [
      '<<If I had known her number, I could have called her.>>  →  could have called는 가능한 능력·기회를 나타냅니다.',
      '<<If we had left earlier, we might have avoided the traffic.>>  →  might have avoided는 가능성을 조심스럽게 나타냅니다.',
      'would have / could have / might have를 모두 같은 “~했을 텐데”로 처리하면 의미 차이를 놓치기 쉽습니다. 결과인지, 가능·능력인지, 가능성인지 문맥에서 구별합니다.',
      '한 줄 정리 : would have는 가정한 결과, could have는 가능·기회·능력, might have는 가능성을 나타내는 경우가 많습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '조동사 완료형의 역할',
        headers: ['형태', '하는 일', '예문'],
        rows: [
          [
            'would have + p.p.',
            '가정한 결과',
            'If I had known about the meeting, I would have attended it.',
          ],
          [
            'could have + p.p.',
            '가능·기회·능력',
            'If I had known her number, I could have called her.',
          ],
          [
            'might have + p.p.',
            '조심스러운 가능성',
            'If we had left earlier, we might have avoided the traffic.',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53-a4',
        prompt: 'could have called의 의미는?',
        sentence: 'If I had known her number, I could have called her.',
        options: [
          '이 말은 실제로 전화가 이루어졌다는 뜻이다.',
          '지금부터 반드시 전화해야 한다는 뜻이다.',
          '이 표현은 전화를 하지 말라는 명령이다.',
          '전화할 수 있는 가능·기회가 있었을 것이다.',
        ],
        correctIndex: 3,
        explanation: 'could have called는 가정한 과거에서 전화할 수 있었던 가능·기회를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd53-a5',
        prompt: 'might have avoided는?',
        sentence: 'If we had left earlier, we might have avoided the traffic.',
        options: ['실제로 피했다는 사실', '피했을 가능성', '현재의 능력', '미래의 의무'],
        correctIndex: 1,
        explanation: 'might have avoided는 피했을 가능성을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd53-a6',
        prompt: '가장 자연스러운 실제 과거 추론은?',
        sentence: 'If I had known about the meeting, I would have attended it.',
        options: [
          '회의를 몰랐고 참석하지 않은 쪽에 가깝다.',
          '회의를 알고 참석했다.',
          '회의는 미래에 열린다.',
          '회의와 참석 여부는 관계가 없다.',
        ],
        correctIndex: 0,
        explanation: '회의 사실을 몰랐고 참석하지 않은 쪽의 실제 과거가 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–6. 실제 과거를 두 줄로 복원하기 · 부정형',
    paragraphs: [
      '가정법 과거완료를 읽을 때는 가정문만 번역하지 말고, 실제 과거와 가정한 과거를 나란히 복원해 봅니다.',
      '이 추론은 문맥에 근거해야 합니다. 가정법 과거완료는 실제 과거와 다른 상황을 강하게 시사하는 경우가 많지만, 우리가 복원할 수 있는 것은 문장이 뒷받침하는 범위까지입니다. 문장에 없는 이유·감정·세부 사건까지 만들어 내지 않습니다.',
      '<<If Mina had studied harder, she would have passed.>> 에서는 “충분히 공부하지 못했고 합격하지 못한 쪽”을 자연스럽게 추론할 수 있지만, 왜 공부하지 못했는지까지는 알 수 없습니다.',
      '<<If I had not stayed up so late, I would not have been tired.>>  →  그렇게 늦게까지 깨어 있지 않았더라면 피곤하지 않았을 텐데.',
      '<<If Mina had not forgotten her key, she could have entered the house.>>  →  열쇠를 잊지 않았더라면 집에 들어갈 수 있었을 텐데.',
      'not의 위치를 따로 공식처럼 외우기보다 무엇을 부정하는지 봅니다. had not stayed는 가정한 과거 행동을 부정하고, would not have been은 가정된 결과를 부정합니다.',
      '한 줄 정리 : 가정문 → 가정한 과거 → 실제 과거 순서로 되짚습니다. 부정형에서도 어떤 과거 조건과 결과가 달라지는지를 먼저 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '가정한 과거와 실제 과거',
        afterParagraphIndex: 0,
        headers: ['가정문', '가정한 과거', '자연스럽게 추론되는 실제 과거'],
        rows: [
          [
            'If Mina had studied harder, she would have passed.',
            '더 열심히 공부함 → 합격함',
            '충분히 공부하지 못함 → 합격하지 못한 쪽',
          ],
          [
            'If we had taken a taxi, we would have arrived on time.',
            '택시를 탐 → 제시간에 도착함',
            '택시를 타지 않음 → 늦은 쪽',
          ],
          [
            'If I had known her number, I could have called her.',
            '번호를 앎 → 전화할 수 있음',
            '번호를 몰라 전화하지 못한 쪽',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 가정법 과거와 가정법 과거완료를 시간으로 구별하기',
    paragraphs: [
      '<<If I had more time, I would help you.>>  →  지금 시간이 더 있다면 도울 텐데. 현재·미래의 가정입니다.',
      '<<If I had had more time yesterday, I would have helped you.>>  →  어제 시간이 더 있었더라면 도왔을 텐데. 이미 지나간 과거의 가정입니다.',
      '<<If Mina were here, she could help us.>>  →  지금 여기 있다면 도울 수 있을 텐데.',
      '<<If Mina had been here, she could have helped us.>>  →  그때 여기 있었더라면 도울 수 있었을 텐데.',
      '특히 had had처럼 같은 단어가 두 번 보이면 당황하기 쉽습니다. 첫 번째 had는 완료형을 만드는 조동사이고, 두 번째 had는 “가지다/시간이 있다”라는 본동사의 p.p.입니다.',
      '한 줄 정리 : 현재·미래의 가정은 과거형, 이미 지나간 과거의 가정은 had + p.p.를 중심으로 읽되, 언제의 상황을 상상하는지 먼저 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '가정의 시간',
        afterParagraphIndex: 3,
        headers: ['문장', '가정의 시간', '핵심 의미'],
        rows: [
          [
            'If I had more time, I would help you.',
            '현재·미래',
            '지금 시간이 더 있다면 도울 텐데',
          ],
          [
            'If I had had more time yesterday, I would have helped you.',
            '과거',
            '어제 시간이 더 있었더라면 도왔을 텐데',
          ],
          [
            'If Mina were here, she could help us.',
            '현재',
            '지금 여기 있다면 도울 수 있을 텐데',
          ],
          [
            'If Mina had been here, she could have helped us.',
            '과거',
            '그때 여기 있었더라면 도울 수 있었을 텐데',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53-a7',
        prompt: '두 문장의 가장 중요한 차이는?',
        sentence:
            'If I had more time, I would help you. / If I had had more time yesterday, I would have helped you.',
        options: ['주어의 수', 'if의 뜻', '가정하는 시간', '목적어의 종류'],
        correctIndex: 2,
        explanation: '첫 문장은 현재·미래, 두 번째 문장은 이미 지나간 과거를 가정합니다.',
      ),
      GrammarMcProblem(
        id: 'd53-a8',
        prompt: '이 문장이 가리키는 시간은?',
        sentence: 'If Mina had been here, she could have helped us.',
        options: ['현재의 실제 사실', '확정된 미래', '반복되는 습관', '이미 지나간 과거'],
        correctIndex: 3,
        explanation: 'had been / could have helped는 지나간 과거를 되돌아봅니다.',
      ),
      GrammarMcProblem(
        id: 'd53-a9',
        prompt: 'had had에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'If I had had more time yesterday, I would have helped you.',
        options: [
          '같은 had를 실수로 두 번 쓴 것이다.',
          '앞은 완료 had, 뒤는 have의 p.p.이다.',
          '두 had가 모두 미래 조동사이다.',
          '지금 일을 가정한 표현이다.',
        ],
        correctIndex: 1,
        explanation: '첫 had는 완료형을 만들고 두 번째 had는 본동사 have의 p.p.입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 혼합 가정 · 시간은 항상 똑같이 맞춰지지 않는다',
    paragraphs: [
      '<<If I had gone to bed earlier, I would not be so tired now.>>  →  조건은 과거, 결과는 현재입니다.',
      '<<If Mina were more careful, she would not have made that mistake yesterday.>>  →  현재의 성향·상태가 과거 결과와 연결됩니다.',
      '가정법을 “if절과 주절의 시제를 무조건 같은 단계로 맞춘다”라고 외우면 혼합 가정을 설명하기 어렵습니다. 조건이 언제의 상태·사건인지, 결과가 언제 나타나는지를 각각 확인합니다.',
      '혼합 가정은 형태를 섞기 위한 문제가 아닙니다. 과거의 선택이 현재 결과로 이어지거나, 현재의 지속적인 성향이 과거 결과와 연결되는 등 시간 사이의 의미 관계가 분명할 때 사용합니다.',
      '한 줄 정리 : 조건과 결과의 시간이 다르면 형태도 달라질 수 있습니다. 시간 관계가 형태를 결정합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 최종 판단 순서',
    paragraphs: [
      '실제로 언제의 일을 말하는지 확인합니다. 이미 끝난 과거를 실제와 다르게 상상하는지 봅니다.',
      'if절의 had + p.p.가 단순한 시간 배열인지, 과거 사실에서 거리를 둔 가정인지 문장 전체에서 판단합니다.',
      '주절의 would / could / might have + p.p.가 결과·능력·가능성 중 무엇을 나타내는지 확인합니다. 가정한 과거와 자연스럽게 추론되는 실제 과거를 나란히 복원합니다.',
      '부정형이라면 무엇을 부정하는지 확인합니다. 조건과 결과의 시간이 다르면 혼합 가정으로 보고 각각의 시간을 따로 읽습니다.',
      '한 줄 정리 : 시간 → 실제 과거 → 가정한 과거 → 결과의 조동사 → 실제 사실 복원 순서로 읽으면 가정법 과거완료가 하나의 관계로 보입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['시간', '실제 과거', '가정한 과거', '조동사 완료형', '사실 복원'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53-b1',
        prompt: '이 문장의 핵심은?',
        sentence: 'If I had left earlier, I would have caught the train.',
        options: [
          '이 문장은 앞으로의 계획을 말한다',
          '과거 사실과 다른 상황을 상상함',
          '이 문장은 현재의 습관을 말한다',
          '이 문장은 과거 사실을 그대로 전한다',
        ],
        correctIndex: 1,
        explanation: '실제 과거와 다른 조건과 결과를 상상합니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b2',
        prompt: 'had studied는?',
        sentence: 'If Mina had studied harder, she would have passed.',
        options: [
          '단순한 미래 시제',
          '지금의 습관',
          '가정법 과거완료',
          '상대에 대한 명령',
        ],
        correctIndex: 2,
        explanation: 'had studied는 과거 사실과 거리를 둔 가정을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b3',
        prompt: 'could have called는?',
        sentence: 'If I had known her number, I could have called her.',
        options: ['가능·기회', '실제 통화 사실', '미래 의무', '현재 완료'],
        correctIndex: 0,
        explanation: 'could have called는 가능·기회를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b4',
        prompt: 'might have avoided는?',
        sentence: 'If we had left earlier, we might have avoided the traffic.',
        options: ['확정된 사실', '과거 명령', '현재 능력', '가정한 과거의 가능성'],
        correctIndex: 3,
        explanation: 'might have avoided는 가정한 과거의 가능성입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b5',
        prompt: '자연스럽게 추론되는 것은?',
        sentence: 'If I had known about the meeting, I would have attended it.',
        options: [
          '회의 사실을 몰랐고 참석하지 않은 쪽',
          '화자는 그 회의에 반드시 참석한 쪽이다',
          '이 문장의 회의는 앞으로 열릴 일이다',
          '이 문장만으로 회의가 취소되었다고 본다',
        ],
        correctIndex: 0,
        explanation: '회의를 몰랐고 참석하지 않은 쪽이 자연스럽게 전제됩니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b6',
        prompt: 'not의 역할은?',
        sentence: 'If I had not stayed up late, I would not have been tired.',
        options: ['주어 I만 부정', '가정과 결과를 각각 부정', '미래 표시로만 쓰임', '비교 표현으로 쓰인다'],
        correctIndex: 1,
        explanation: 'had not stayed와 would not have been이 각각 조건과 결과를 부정합니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b7',
        prompt: 'had had는?',
        sentence: 'If I had had more time yesterday, I would have helped you.',
        options: ['철자를 잘못 쓴 오타', '현재 사실을 가정한 말', 'had와 have의 p.p.', '미래완료를 만든 말'],
        correctIndex: 2,
        explanation: '완료형 had + 본동사 have의 p.p. 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b8',
        prompt: '시간 관계는?',
        sentence: 'If I had gone to bed earlier, I would not be tired now.',
        options: [
          '과거 조건 → 현재 결과',
          '현재 조건 → 과거 결과',
          '미래 조건 → 미래 결과',
          '과거 조건 → 과거 결과만',
        ],
        correctIndex: 0,
        explanation: '과거의 수면 조건이 현재의 피곤함과 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b9',
        prompt: '가정법 과거완료를 판단하는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '문장에 나온 had의 개수만 세어서 판단한다',
          'would가 들어 있는지만 보고 바로 가정으로 본다',
          '이미 끝난 과거를 실제와 다르게 상상하는지 확인한다',
          '의미는 묻지 않고 문장이 긴지만 먼저 본다',
        ],
        correctIndex: 2,
        explanation: '형태보다 이미 끝난 과거를 실제와 다르게 상상하는지를 먼저 봅니다.',
      ),
      GrammarMcProblem(
        id: 'd53-b10',
        prompt: 'had + p.p.에 대한 설명으로 가장 정확한 것은?',
        sentence: 'had + p.p.',
        options: [
          '보이면 전부 가정법으로 본다',
          '문맥에 따라 과거완료나 가정법',
          '언제나 미래 시제로 본다',
          'if절에는 절대 쓰지 못한다',
        ],
        correctIndex: 1,
        explanation: 'had + p.p.는 일반 과거완료에도 쓰이므로 문장 관계가 필요합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 과거의 조건과 결과를 판단하기',
    paragraphs: [
      'had p.p.나 would have p.p.를 먼저 찾지 말고, 실제로 언제의 일을 말하는지와 이미 끝난 과거를 다시 상상하는지 먼저 판단합니다.',
      'Mina had left before I arrived.처럼 실제 과거의 선후관계를 나타내는 일반 과거완료와, If Mina had left earlier처럼 지나간 사실과 다른 과거를 상상하는 가정법 과거완료를 문장 관계로 구별합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd53-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If I ___ earlier, I would have caught the bus.',
        options: ['leave', 'had left', 'would leave', 'have left'],
        correctIndex: 1,
        explanation: '과거의 가정 조건에는 had left가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If Mina had studied harder, she ___ the test.',
        options: ['will certainly pass', 'actually passed', 'would have passed', 'would surely pass'],
        correctIndex: 2,
        explanation: '가정된 과거 결과는 would have passed입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g3',
        prompt: '“전화할 수 있었을 텐데”에 알맞은 것은?',
        sentence: 'If I had known her number, I ___ her.',
        options: ['could have called', 'can probably call', 'will certainly call', 'actually called'],
        correctIndex: 0,
        explanation: '가능·기회는 could have called가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g4',
        prompt: '“피했을지도 모른다”에 알맞은 것은?',
        sentence: 'If we had left earlier, we ___ the traffic.',
        options: ['easily avoid', 'would surely avoid', 'can easily avoid', 'might have avoided'],
        correctIndex: 3,
        explanation: '조심스러운 가능성은 might have avoided입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g5',
        prompt: '이미 지나간 과거를 실제와 다르게 상상하는 문장은?',
        sentence: '과거를 다시 상상하기',
        options: [
          'If it rains this evening, we will stay home together.',
          'If I had a car right now, I would drive to school.',
          'If I had taken a taxi, I would have arrived on time.',
          'If Mina studies tonight, she will pass the exam.',
        ],
        correctIndex: 2,
        explanation: 'had taken / would have arrived가 지나간 과거를 다르게 상상합니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g6',
        prompt: '자연스러운 실제 과거는?',
        sentence: 'If I had known about the meeting, I would have attended it.',
        options: [
          '회의를 몰랐고 참석하지 않은 쪽',
          '회의를 알고 참석했다',
          '회의가 아직 열리지 않았다',
          '아무것도 추론할 수 없다',
        ],
        correctIndex: 0,
        explanation: '회의 사실을 몰라 참석하지 않은 쪽이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If I had not lost my key, I ___ outside.',
        options: [
          'will not really wait',
          'do not usually wait',
          'would not really wait',
          'would not have waited',
        ],
        correctIndex: 3,
        explanation: '과거 조건의 부정 결과는 would not have waited입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g8',
        prompt: 'had been은?',
        sentence: 'If Mina had been here, she could have helped us.',
        options: [
          '지금 Mina의 현재 상태',
          '과거 사실과 다른 가정',
          '바뀔 수 없는 확정 미래',
          'Mina에게 내리는 명령',
        ],
        correctIndex: 1,
        explanation: 'had been은 지나간 과거의 가정입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g9',
        prompt: '두 번째 had의 역할은?',
        sentence: 'If I had had more time yesterday, I would have finished the work.',
        options: [
          '본동사 have의 p.p.',
          '앞으로의 일을 만드는 조동사',
          '두 절을 연결하는 접속사',
          '정도를 견주는 비교 표현',
        ],
        correctIndex: 0,
        explanation: '두 번째 had는 본동사 have의 p.p.입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If I had gone to bed earlier, I ___ so tired now.',
        options: ['would not have been', 'will not be', 'would not be', 'was not'],
        correctIndex: 2,
        explanation: '과거 조건이 현재 결과로 이어지므로 would not be입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g11',
        prompt: '현재 가정과 과거 가정을 올바르게 짝지은 것은?',
        sentence: '시간의 짝',
        options: [
          'If I have more time today, I would help you. / If I had time today, I will help you.',
          'If I had more time now, I will help you. / If I had had time then, I help you.',
          '앞뒤 두 문장은 둘 다 같은 시간을 나타낸다.',
          'If I had more time, I would help. / If I had had more time, I would have helped.',
        ],
        correctIndex: 3,
        explanation: '현재 가정과 과거 가정의 시간 차이를 정확히 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g12',
        prompt: '시간 관계는?',
        sentence:
            'If Mina were more careful, she would not have made that mistake yesterday.',
        options: [
          '과거 조건 → 현재 결과',
          '현재 상태 → 과거 결과',
          '미래 조건 → 과거 결과',
          '과거 사실만 설명',
        ],
        correctIndex: 1,
        explanation: '현재의 성향이 과거 결과와 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g13',
        prompt: '다음 설명에 대한 판단은?',
        sentence: 'had + p.p.가 보이면 모두 가정법이다.',
        options: [
          '맞다. 보이면 모두 가정법이다.',
          '이 말은 if절에 나온 경우에만 맞다',
          '조동사가 없는 문장에서만 그 말이 맞다',
          '틀리다. 일반 과거완료일 수도 있다.',
        ],
        correctIndex: 3,
        explanation: 'had + p.p.는 일반 과거완료일 수도 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g14',
        prompt: '“길을 잃지 않았을 텐데”에 알맞은 것은?',
        sentence: 'If we had checked the map, we ___ lost.',
        options: [
          'would never really get',
          'would not have gotten',
          'will never really get',
          'did not actually get',
        ],
        correctIndex: 1,
        explanation: '과거에 길을 잃지 않았을 결과는 would not have gotten입니다.',
      ),
      GrammarMcProblem(
        id: 'd53-g15',
        prompt: 'might have avoided는?',
        sentence: 'If I had listened to your advice, I might have avoided the problem.',
        options: ['확정된 결과', '과거 습관', '가정한 과거의 가능성', '현재 능력'],
        correctIndex: 2,
        explanation: 'might have avoided는 가정한 과거의 가능성입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '가정법 과거완료를 had p.p. 공식으로 외우지 않습니다. 먼저 이미 끝난 실제 과거와 다시 상상한 과거를 구별합니다. 그다음 would / could / might have p.p.가 달라졌을 결과를 어떻게 나타내는지를 시간 관계 속에서 읽습니다.',
    ],
  ),
];
