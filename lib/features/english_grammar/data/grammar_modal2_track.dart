import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-15B 조동사2 (맵 31-1) · 조동사1 다음, 분사1 앞.
/// 표시 번호는 titleKo의 31-1. unitIndex는 기존 32 이후를 밀지 않도록 31을 유지합니다.
/// 원고: docs/english_grammar/modal_track/B16_조동사2_내용.docx 를 현재 교육 흐름에 맞게 확장.
const grammarModal2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-15B-T',
    unitIndex: 31,
    kind: GrammarNodeKind.theory,
    titleKo: '31-1 조동사2',
    subtitleKo: '확장 의미 · had to · had better · 조동사 완료',
    goalKo:
        '조동사1에서 익힌 “바로 뒤 첫 동사는 원형”이라는 자리를 유지한 채, '
        'could / would / might의 확장 의미, had to, had better, used to와 would의 과거 습관, '
        'must / should / cannot / may have + p.p.의 추측과 후회를 이해합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-15B-P',
    unitIndex: 31,
    kind: GrammarNodeKind.practice,
    titleKo: '31-1 연습문제',
    subtitleKo: '확장 의미 · had to · 조동사 완료 작문',
    goalKo:
        'could / had to / had better / used to / 조동사 + have + p.p.로 짧은 문장을 세웁니다.',
  ),
];

const b15bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '확장 의미',
    definition:
        'could / would / might가 과거만이 아니라 정중함, 약한 가능성, 가정에도 쓰이는 쓰임입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'had to',
    definition: 'must의 과거 의무. musted는 쓰지 않고 had to + 원형을 씁니다.',
  ),
  GrammarGlossaryEntry(
    term: 'had better',
    definition: '지금 하는 편이 낫다는 강한 권고·주의. 바로 뒤에 동사원형. had better to는 쓰지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'used to',
    definition: '예전에 반복하거나 그런 상태였지만 지금은 그렇지 않다는 과거 습관·상태. used to + 원형입니다.',
  ),
  GrammarGlossaryEntry(
    term: '조동사 완료',
    definition:
        '조동사 + have + p.p. 기준 시점보다 앞선 일에 대한 지금(또는 그때)의 판단. 추측·후회·가능성입니다.',
  ),
];

const b15bPractice = <GrammarMcProblem>[];

const b15bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '조동사1에서는 can / may / must / should / will이 같은 사건 위에 태도를 더하고, 바로 뒤의 첫 동사는 원형으로 온다는 자리를 익혔습니다. 이 단원은 그 자리를 유지한 채, 의미가 넓어지는 장면을 읽습니다.',
      'could / would / might는 과거형처럼 보이지만, 정중함이나 약한 가능성에도 쓰입니다. must는 can → could처럼 한 칸으로 바뀌지 않으므로, 과거의 의무는 had to + 원형으로 말합니다.',
      'had better는 “지금 하는 편이 낫다”는 강한 권고이고, used to와 would는 16 시제 · 과거에서 본 과거 습관을 조동사로 더 분명히 말하는 방법입니다.',
      '조동사 + have + p.p.는 기준 시점보다 앞선 일에 대한 판단입니다. must have는 강한 추측, should have는 후회, may / might / could have는 약한 가능성, cannot have는 “그랬을 리가 없다”는 강한 부정 추측입니다.',
      '조동사 + be + p.p.의 수동 층은 수동태4에서 이미 다루었습니다. 여기서는 그 be 역시 “바로 뒤의 원형”이라는 점만 다시 확인하고, 태도와 시간 이미지를 넓히는 데 집중합니다.',
      '한 줄 정리 : 자리 규칙은 같고, 태도와 시간 이미지가 넓어집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '조동사 바로 뒤의 첫 동사는 여전히 원형입니다. could swam이 아니라 could swim이고, must have finished의 have도 원형 have입니다.',
      '<<When I was young, I could swim fast.>>  →  어릴 때 빨리 수영할 수 있었다. (과거의 능력)',
      '<<Could you help me?>>  →  도와주시겠어요? (정중한 요청)',
      '두 문장 모두 could 뒤에 원형이 옵니다. 형태는 같아도, 문장이 가리키는 태도가 다릅니다. 과거인지, 정중함인지, 약한 가능성인지는 문맥으로 읽습니다.',
      '한 줄 정리 : 먼저 원형 자리를 확인하고, 그다음 문맥이 가리키는 태도를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. could / would / might는 과거만이 아닙니다',
    paragraphs: [
      'can → could, will → would, may → might처럼 과거 칸으로 옮겨 읽는 경우가 많습니다. 그러나 이 형태들은 과거만을 위한 옷이 아닙니다.',
      '<<When I was five, I could ride a bike.>>  →  다섯 살 때 자전거를 탈 수 있었다. (과거 능력)',
      '<<Could you open the window?>>  →  창문을 열어 주시겠어요? (정중한 요청. 지금 이 자리의 부탁)',
      '<<It might rain later.>>  →  나중에 비가 올지도 모른다. (약한 가능성)',
      '<<I would go if I had time.>>  →  시간이 있다면 가겠다. (가정. 자세한 가정법은 뒤에서 따로 봅니다)',
      '그래서 could / might / would가 보이면 “과거형이다”라고 바로 단정하지 않습니다. 시간 신호와 장면이 과거 능력인지, 지금 자리의 정중함·가능성인지를 먼저 봅니다.',
      '한 줄 정리 : 형태는 같아도, 문맥이 과거·정중함·약한 가능성 중 무엇을 가리키는지 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 과거의 의무는 must가 아니라 had to입니다',
    paragraphs: [
      'must는 can → could처럼 한 칸을 바꾸어 과거를 만들지 않습니다. I musted finish…는 쓰지 않습니다.',
      '과거의 “해야 했다”는 had to + 원형으로 말합니다. had는 have의 과거이고, 그 뒤에 오는 to + 원형이 “그때 해야 했던 일”을 이어 줍니다.',
      '<<I must finish the report.>>  →  나는 그 보고서를 끝내야 한다. (지금·일반의 강한 의무)',
      '<<I had to finish the report yesterday.>>  →  나는 어제 그 보고서를 끝내야 했다. (과거의 의무)',
      '현재의 의무를 과거 장면으로 옮길 때 must를 그대로 과거형처럼 바꾸지 않는 이유가 여기에 있습니다. must는 그 칸이 없고, had to가 그 자리를 맡습니다.',
      '한 줄 정리 : 과거의 의무는 musted가 아니라 had to + 원형입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. had better — 지금 하는 편이 낫다는 강한 권고',
    paragraphs: [
      'should가 “하는 편이 좋다”는 권고라면, had better는 “지금 그렇게 하는 편이 낫다 / 그렇지 않으면 곤란하다”에 가까운 강한 권고나 주의입니다.',
      '<<You should go now.>>  →  너는 지금 가는 게 좋다.',
      '<<You had better go now.>>  →  너는 지금 가는 편이 낫다. (지체하면 문제가 생길 수 있다는 느낌)',
      'had better 바로 뒤에는 동사원형이 옵니다. had better to go처럼 to를 넣지 않습니다. 형태 속의 had가 과거처럼 보여도, 이 표현의 기본 쓰임은 지금 자리에 대한 권고입니다.',
      '한 줄 정리 : had better + 원형 = 지금 하는 편이 낫다는 강한 권고입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. used to와 would — 과거의 습관을 조동사로 말하기',
    paragraphs: [
      '16 시제 · 과거에서는 <<When I was young, I walked to school every day.>>처럼 단순 과거형으로 그때의 반복을 읽었습니다. 같은 장면을 조동사로 더 분명히 말할 수도 있습니다.',
      '<<I used to walk to school.>>  →  예전에 걸어서 학교에 가곤 했다. (지금은 그렇지 않다는 느낌이 강합니다)',
      '<<When I was a child, I would walk to school.>>  →  어릴 때면 걸어서 학교에 가곤 했다. (과거 구간 속의 반복)',
      'used to는 과거의 습관뿐 아니라 과거의 상태에도 자연스럽습니다. <<I used to live in Busan.>>  →  예전에 부산에 살았다.',
      'would는 반복되는 과거 행동에는 쓰이지만, 상태에는 잘 쓰지 않습니다. I would live in Busan.은 습관의 느낌이 자연스럽지 않습니다.',
      'used to 뒤는 동사원형입니다. 나중에 배울 be used to + V-ing(‘~하는 것에 익숙하다’)와 겉모습이 비슷하므로, 이 단원에서는 “예전에 ~하곤 했다”는 used to + 원형만 먼저 잡습니다.',
      '한 줄 정리 : used to는 과거 습관·상태에, would는 과거 구간의 반복 행동에 가깝습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 조동사 + have + p.p. — 왜 이 형태인가',
    paragraphs: [
      '조동사1에서 “바로 뒤의 첫 동사는 원형”이라고 한 이유가 여기에서도 이어집니다. must have finished에서 must 바로 뒤의 첫 동사는 원형 have입니다.',
      'have + p.p.는 완료에서 배운 것처럼, 어떤 기준 시점보다 앞선 일을 그 시점에 연결합니다. 그 앞에 must / should / may / might / could / cannot이 오면, 그 앞선 일에 대한 판단이 더해집니다.',
      '<<Mina has finished the work.>>  →  미나가 그 일을 끝내 놓은 상태입니다. (현재완료)',
      '<<Mina must have finished the work.>>  →  미나가 그 일을 끝났음에 틀림없다. (앞선 일에 대한 강한 추측)',
      '형태를 “완료의 공식”으로만 외우지 말고, “이미 일어난 일로 보고, 그에 대해 지금 어떻게 판단하는가?”를 읽습니다.',
      '한 줄 정리 : 조동사 + have + p.p. = 앞선 일에 대한 지금의 판단입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. must have / cannot have — 지난 일에 대한 강한 추측',
    paragraphs: [
      'must have + p.p.는 “그때 그렇게 했음에 틀림없다”는 강한 추측입니다. 조동사1의 must가 의무뿐 아니라 확신에 가까운 추측에도 쓰이듯, 그 추측을 지난 일에 올려 놓은 모습입니다.',
      '<<The light is off. He must have left.>>  →  불이 꺼져 있다. 그는 떠났음에 틀림없다.',
      'cannot have + p.p.는 반대로 “그랬을 리가 없다”는 강한 부정 추측입니다. can have보다 cannot have / can’t have로 자주 만납니다.',
      '<<He cannot have taken the book. It is still here.>>  →  그가 그 책을 가져갔을 리가 없다. 책이 아직 여기 있다.',
      '해석은 “했어야 한다”가 아닙니다. must have는 의무의 과거(had to)가 아니라, 이미 일어난 일에 대한 확신에 가까운 판단입니다.',
      '한 줄 정리 : must have는 ‘틀림없다’, cannot have는 ‘그럴 리가 없다’입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. should have — 했어야 했는데 하지 않았다는 후회',
    paragraphs: [
      'should have + p.p.는 “그때 하는 편이 좋았는데, 실제로는 그렇게 하지 않았다”는 후회나 아쉬움에 가깝습니다. should의 권고가 이미 지나간 일에 놓인 모습입니다.',
      '<<I should have studied harder.>>  →  나는 더 열심히 공부했어야 했다. (실제로는 그렇지 않았다는 느낌)',
      '<<You should not have said that.>>  →  너는 그 말을 하지 말았어야 했다.',
      'must have(추측)와 should have(후회)는 형태가 비슷해도 태도가 다릅니다. 문맥이 “틀림없이 그랬겠다”인지, “그랬어야 했는데”인지를 가릅니다.',
      '한 줄 정리 : should have는 지난 일에 대한 후회·아쉬움입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. may / might / could have — 약한 가능성',
    paragraphs: [
      'may have / might have / could have + p.p.는 “그때 그랬을 수도 있다”는 약한 가능성입니다. must have보다 확신이 낮습니다.',
      '<<She may have missed the bus.>>  →  그녀는 버스를 놓쳤을지도 모른다.',
      '<<He might have forgotten the meeting.>>  →  그는 그 회의를 잊었을지도 모른다.',
      '<<They could have taken the other road.>>  →  그들은 다른 길로 갔을 수도 있다.',
      'could have는 문맥에 따라 “할 수도 있었는데 하지 않았다”는 아쉬움으로 읽히기도 합니다. 가능성인지 아쉬움인지는 앞뒤 장면으로 판단합니다.',
      '한 줄 정리 : may / might / could have는 지난 일에 대한 약한 가능성입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 읽고 고르는 순서',
    paragraphs: [
      '① 조동사 바로 뒤의 첫 동사가 원형인지 확인합니다. could swam, musted, had better to는 제외합니다.',
      '② 시간 신호가 과거 장면인지, 지금 자리의 정중함·가능성인지를 봅니다.',
      '③ 과거의 의무이면 had to, 지금 자리의 강한 권고이면 had better를 검토합니다.',
      '④ 과거 습관·상태이면 used to, 과거 구간의 반복 행동이면 would도 함께 검토합니다.',
      '⑤ have + p.p.가 보이면, 앞선 일에 대한 판단인지 보고 must / should / cannot / may 중 어느 태도인지 가릅니다.',
      '한 줄 정리 : 원형 자리 → 시간·장면 → 태도(의무·권고·습관·추측·후회) 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 확장 의미와 had to',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b15b-a1',
        prompt: '이 문장에서 could의 역할로 가장 알맞은 것은?',
        sentence: 'Could you help me with this bag?',
        options: [
          '다섯 살 때의 과거 능력',
          '지금 자리의 정중한 요청',
          '어제 해야 했던 의무',
          '이미 한 일에 대한 후회',
        ],
        correctIndex: 1,
        explanation: 'Could you…?는 지금 자리의 정중한 요청으로 읽는 것이 자연스럽습니다. 과거 능력의 신호가 없습니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-a2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'When I was five, I _____ ride a bike.',
        options: ['could', 'can', 'musted', 'will is'],
        correctIndex: 0,
        explanation: 'when I was five는 과거 구간이므로 과거의 능력 could + 원형 ride가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-a3',
        prompt: '“어제 그 보고서를 끝내야 했다”에 가장 자연스러운 것은?',
        sentence: '_____ the report yesterday.',
        options: [
          'I musted finish',
          'I will is finish',
          'I am finish',
          'I had to finish',
        ],
        correctIndex: 3,
        explanation: 'must는 과거형을 musted로 만들지 않습니다. 과거의 의무는 had to + 원형입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b15b-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'could / might / would는 언제나 과거만을 나타낸다.',
        correctIsO: false,
        explanation: '과거 능력에도 쓰이지만, 정중함이나 약한 가능성에도 쓰입니다. 문맥을 먼저 봅니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-a5',
        prompt: '빈칸에 자연스러운 것은?',
        sentence: 'You _____ go now. The last train is leaving.',
        options: [
          'had better',
          'had better to',
          'musted',
          'used to to',
        ],
        correctIndex: 0,
        explanation: 'had better 뒤에는 원형 go가 옵니다. had better to는 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-a6',
        prompt: 'It might rain later.에서 might의 느낌으로 알맞은 것은?',
        sentence: 'It might rain later.',
        options: [
          '지금 자리의 약한 가능성',
          '어제 비가 온 것이 틀림없다',
          '비를 맞으면 안 된다는 강한 의무',
          '예전에 비가 오곤 했다는 습관',
        ],
        correctIndex: 0,
        explanation: 'later는 앞으로의 시점을 가리키므로, might는 약한 가능성으로 읽는 것이 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · used to와 조동사 완료',
    paragraphs: ['뒤 형태와 태도를 함께 가려 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b15b-b1',
        prompt: '과거의 상태에 더 자연스러운 것은?',
        sentence: '예전에 부산에 살았다.',
        options: [
          'I used to live in Busan.',
          'I would live in Busan.',
          'I must have live in Busan.',
          'I had better lived in Busan.',
        ],
        correctIndex: 0,
        explanation: 'used to는 과거의 상태에도 자연스럽습니다. would는 반복 행동에는 쓰이지만 상태에는 잘 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-b2',
        prompt: '이 문장의 태도로 가장 알맞은 것은?',
        sentence: 'The light is off. He must have left.',
        options: [
          '그는 떠나야 했다(과거의 의무)',
          '그는 떠났어야 했다(후회)',
          '그는 예전에 떠나곤 했다(습관)',
          '그는 떠났음에 틀림없다(강한 추측)',
        ],
        correctIndex: 3,
        explanation: 'must have + p.p.는 이미 일어난 일에 대한 강한 추측입니다. 과거의 의무는 had to입니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-b3',
        prompt: 'I should have studied harder.의 느낌으로 알맞은 것은?',
        sentence: 'I should have studied harder.',
        options: [
          '더 열심히 공부했음에 틀림없다',
          '지금은 더 열심히 공부하는 편이 낫다',
          '예전에 공부하곤 했다',
          '더 열심히 공부했어야 했다(실제로는 그렇지 않음)',
        ],
        correctIndex: 3,
        explanation: 'should have + p.p.는 했어야 했는데 하지 않았다는 후회·아쉬움입니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-b4',
        prompt: '“그럴 리가 없다”는 강한 부정 추측에 가까운 것은?',
        sentence: 'He _____ have taken the book. It is still here.',
        options: ['must', 'should', 'cannot', 'used to'],
        correctIndex: 2,
        explanation: 'cannot have + p.p.는 그랬을 리가 없다는 강한 부정 추측입니다. 책이 아직 있다는 증거가 판단의 근거입니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-b5',
        prompt: '약한 가능성으로 가장 자연스러운 것은?',
        sentence: 'She _____ have missed the bus.',
        options: ['musted', 'may', 'had better', 'used to'],
        correctIndex: 1,
        explanation: 'may have + p.p.는 그때 그랬을지도 모른다는 약한 가능성입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b15b-b6',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'must have finished는 앞선 일에 대한 강한 추측이지, 과거의 의무(had to)가 아니다.',
        correctIsO: true,
        explanation: 'must have + p.p.는 앞선 일에 대한 강한 추측입니다. 과거의 의무는 had to입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 자리를 검산하기',
    paragraphs: ['틀린 형태와 알맞은 태도를 가려 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b15b-c1',
        prompt: '형태가 어색한 것은?',
        sentence: '고르세요.',
        options: [
          'could swim',
          'could swam',
          'might rain',
          'would help',
        ],
        correctIndex: 1,
        explanation: '조동사 바로 뒤에는 원형이 옵니다. could swam이 아니라 could swim입니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-c2',
        prompt: 'had better 뒤에 자연스러운 것은?',
        sentence: 'You had better _____ now.',
        options: ['to leave', 'leaving', 'leave', 'left'],
        correctIndex: 2,
        explanation: 'had better 뒤에는 동사원형 leave가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-c3',
        prompt: 'used to의 쓰임으로 알맞은 것은?',
        sentence: 'I used to get up early.',
        options: [
          '예전에 일찍 일어나곤 했다',
          '지금 일찍 일어나는 것에 익숙하다',
          '일찍 일어났음에 틀림없다',
          '지금 일찍 일어나는 편이 낫다',
        ],
        correctIndex: 0,
        explanation: 'used to + 원형은 예전에 ~하곤 했다는 과거 습관입니다. be used to + V-ing와 혼동하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-c4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'She must _____ the key. The door is locked from inside.',
        options: ['have taken', 'had to took', 'better to take', 'used take'],
        correctIndex: 0,
        explanation: '문이 안에서 잠겨 있다는 장면이므로, 열쇠를 가져갔음에 틀림없다는 강한 추측 must have taken이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-c5',
        prompt: '다음 중 설명으로 옳지 않은 것은?',
        sentence: '조동사2 총정리',
        options: [
          '조동사 바로 뒤의 첫 동사는 원형이다',
          '과거의 의무는 had to로 말한다',
          'must have는 기본적으로 과거의 의무이다',
          'should have는 후회·아쉬움에 가깝다',
        ],
        correctIndex: 2,
        explanation: 'must have + p.p.는 강한 추측입니다. 과거의 의무는 had to입니다.',
      ),
      GrammarMcProblem(
        id: 'b15b-c6',
        prompt: 'When I was a child, I would walk to school.의 읽기로 알맞은 것은?',
        sentence: 'When I was a child, I would walk to school.',
        options: [
          '지금 걸어서 가는 편이 낫다',
          '걸어서 갔음에 틀림없다',
          '걸어서 갔을 리가 없다',
          '어릴 때 걸어서 가곤 했다',
        ],
        correctIndex: 3,
        explanation: 'when I was a child 구간 속의 반복 행동이므로 would는 과거 습관으로 읽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '조동사2는 조동사1의 자리 규칙(바로 뒤 첫 동사는 원형)을 유지한 채, 태도와 시간 이미지를 넓힙니다. could / would / might는 과거만이 아니고, 과거의 의무는 had to, 지금의 강한 권고는 had better, 과거 습관은 used to / would로 읽습니다.',
      '조동사 + have + p.p.는 앞선 일에 대한 판단입니다. must have는 강한 추측, cannot have는 강한 부정 추측, should have는 후회, may / might / could have는 약한 가능성입니다.',
      '판단 질문 : “원형 자리가 맞는가?” → “어느 시간의 장면인가?” → “의무·권고·습관·추측·후회 중 어떤 태도인가?”',
      '다음 단원 · 분사1: 지금까지는 조동사 뒤에서 원형과 have + p.p.를 자리로 읽었습니다. 이제 동사 형태가 명사 옆에 붙어, 그 명사가 하는 일이나 받은 결과를 설명하는 분사를 봅니다.',
    ],
  ),
];
