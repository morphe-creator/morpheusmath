import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 준동사-심화1 · to부정사인가 V-ing인가
/// 원고: Downloads/앱맵88__86_준동사-심화1_to부정사인가V-ing인가_내용정리_개정초안.docx
/// 맵 unitIndex 88 · IDs: E-GR-D-59-T/P
/// Word 헤더 앱 맵 88 · E-GR-S-04 는 쓰지 않음.

const grammarToVGerundLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-59-T',
    unitIndex: 88,
    kind: GrammarNodeKind.theory,
    titleKo: '88 준동사-심화1 · to V인가 V-ing인가',
    subtitleKo: '같은 행동을 말해도 왜 형태가 달라질까?',
    goalKo:
        'to부정사와 V-ing를 번역이나 단순 암기표가 아니라 앞 동사의 결합 방식과 문장 관계를 보고 선택합니다. '
        'to V와 V-ing가 모두 가능한 동사에서 의미가 같거나 달라지는 경우를 구별합니다. '
        'to가 부정사 표지인지 전치사인지 판단하고, 목적어가 들어오면서 구조가 달라지는 경우를 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-59-P',
    unitIndex: 88,
    kind: GrammarNodeKind.practice,
    titleKo: '88 연습문제',
    subtitleKo: '결합 방식 · 의미 차이 · 전치사 to 작문',
    goalKo: '앞 동사가 어떤 구조와 결합하는지, 그 행동을 어떤 관계로 바라보는지 먼저 보고 문장을 세웁니다.',
  ),
];

const d59Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '준동사',
    definition:
        '동사에서 출발하지만 문장 안에서 명사·형용사·부사 같은 자리로 들어가는 형태. to부정사, V-ing, p.p. 등입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'to부정사',
    definition: '보통 to + 동사원형의 형태로 쓰이며 문장 안에서 명사·형용사·부사 역할을 할 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: '동명사',
    definition: 'V-ing 형태가 문장 안에서 명사처럼 쓰이는 경우입니다.',
  ),
  GrammarGlossaryEntry(
    term: '전치사 to',
    definition: '부정사 표지가 아니라 전치사이므로 뒤에 명사나 명사 역할을 하는 V-ing가 옵니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적',
    definition: '“무엇을 하기 위해”처럼 중심 행동의 이유·목표를 덧붙이는 관계입니다.',
  ),
  GrammarGlossaryEntry(
    term: '결합 방식',
    definition: '어떤 동사나 표현이 뒤에 특정한 형태를 요구하는 문장 구조상의 특징입니다.',
  ),
];

final d59Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'to부정사와 V-ing를 번역이나 단순 암기표가 아니라 앞 동사의 결합 방식과 문장 관계를 보고 선택합니다.',
      'to V와 V-ing가 모두 가능한 동사에서 의미가 같거나 달라지는 경우를 구별합니다.',
      'to가 부정사 표지인지 전치사인지 판단하고, 목적어가 들어오면서 구조가 달라지는 경우를 읽습니다.',
      '실전 문장에서는 문법 이름이 제시되지 않아도 의미에 맞는 준동사 구조를 스스로 선택하여 영작합니다.',
      '한 줄 정리 : to V와 V-ing의 선택은 겉모양이 아니라 “앞 동사가 어떤 구조와 결합하는가, 그 행동을 어떤 관계로 바라보는가?”를 함께 보고 결정합니다.',
    ],
    steps: [
      GrammarTheorySteps(steps: ['앞 동사의 결합', 'to의 정체', '의미 관계']),
    ],
  ),
  GrammarTheoryPage(
    title: '도입 · 이미 to부정사와 동명사를 배웠는데 왜 다시 볼까',
    paragraphs: [
      '<<I want to read the book.>>  →  나는 그 책을 읽고 싶다.',
      '<<I enjoy reading books.>>  →  나는 책 읽는 것을 즐긴다.',
      '두 문장 모두 앞 동사 뒤에 하나의 행동이 이어집니다. 그런데 왜 하나는 to read이고 다른 하나는 reading일까요?',
      '<<I stopped smoking.>>  <<I stopped to smoke.>>  두 문장은 모두 문법적으로 가능하지만 의미와 문장 관계는 서로 다릅니다.',
      '앞선 단원에서 to V와 V-ing의 기본 쓰임을 배웠습니다. 이번에는 같은 동사 뒤에서 형태가 달라지거나, to가 전치사로 쓰이는 경우를 더 자세히 봅니다.',
      '한 줄 정리 : 형태를 먼저 고르지 않습니다. “이 표현이 목적어인가, 목적을 덧붙이는 말인가, 앞의 to가 전치사인가?”부터 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 어떤 동사는 뒤에 이어지는 형태를 선택한다',
    paragraphs: [
      '<<I want to leave early.>>  →  want는 뒤의 행동을 to부정사로 연결합니다.',
      '<<I decided to leave early.>>  →  decide 역시 to부정사와 자연스럽게 결합합니다.',
      '<<I enjoy reading books.>>  →  enjoy는 뒤의 행동을 V-ing 형태의 명사 덩어리로 연결합니다.',
      '<<I avoided talking about the problem.>>  →  avoid 뒤에도 V-ing가 옵니다.',
      '동사의 뜻만 아는 것으로 충분하지 않습니다. 그 동사가 뒤의 행동과 어떤 구조로 결합하는지도 함께 익혀야 합니다.',
      '자주 쓰는 대표 묶음: to V — want, hope, decide, plan, promise, refuse, agree, expect. V-ing — enjoy, avoid, finish, mind, consider, suggest, practice, admit.',
      '긴 목록을 한 번에 외우기보다 실제 문장에서 반복해서 확인하는 것이 중요합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd59-a1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I decided ___ early.',
        options: ['leaving', 'to leave', 'left', 'leave'],
        correctIndex: 1,
        explanation: 'decide는 to부정사와 결합합니다.',
      ),
      GrammarMcProblem(
        id: 'd59-a2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina avoided ___ about the problem.',
        options: ['talk', 'to talk', 'talking', 'talked'],
        correctIndex: 2,
        explanation: 'avoid 뒤에는 V-ing가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd59-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '동사의 뜻만 알면 뒤에 to V와 V-ing 중 무엇이 오는지 항상 알 수 있다.',
        options: ['맞다', '아니다'],
        correctIndex: 1,
        explanation: '뜻만으로는 결합 방식을 항상 알 수 없습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 둘 다 가능하지만 의미 차이가 크지 않은 경우',
    paragraphs: [
      '<<It started raining.>>  <<It started to rain.>>  →  둘 다 “비가 내리기 시작했다”라는 의미로 자연스럽게 쓰일 수 있습니다.',
      '<<Mina continued working after lunch.>>  <<Mina continued to work after lunch.>>  →  둘 다 점심 뒤에도 일을 계속했다는 뜻으로 쓸 수 있습니다.',
      'begin, start, continue처럼 두 형태가 모두 가능한 동사도 있습니다. like, love, hate, prefer 등도 두 형태가 나타날 수 있지만 문맥과 화자의 관점에 따라 자연스러움이나 초점이 조금 달라질 수 있습니다.',
      '한 줄 정리 : “둘 다 가능”이라고 해서 모든 문맥에서 완전히 같은 뜻·뉘앙스라고 단정하지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3–4. 사건의 앞뒤로 의미 차이 설명하기',
    paragraphs: [
      'remember / forget 뒤의 형태는 앞 단원에서 다루었습니다. 이제는 “기억하는 때보다 행동이 앞인가, 뒤인가”를 쉬운 말로 확인해 봅시다.',
      '<<I remember meeting Mina.>>는 만남이 먼저이고, 기억이 나중입니다. <<Remember to meet Mina at three.>>는 기억이 먼저이고, 실행할 만남이 나중입니다.',
      'forget도 같은 시간 순서로 판단할 수 있습니다. 이미 한 일을 잊으면 V-ing, 앞으로 해야 할 일을 놓치면 to V가 중심이 됩니다.',
      'regret V-ing는 이미 한 행동을 돌아봅니다. regret to inform은 지금 해야 하는 통보를 유감스럽게 꺼내는 격식 표현입니다.',
      '한 줄 정리 : 형태를 외우기 전에, 기준이 되는 동사와 뒤 행동의 시간 순서를 먼저 표시합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5–7. 같은 동사에서 관계가 바뀌는 지점 찾기',
    paragraphs: [
      'stop / try / mean / go on은 형태표를 다시 외우기보다, 뒤 행동이 앞 동사의 대상·목적·방법·다음 단계 중 무엇인지 판단합니다.',
      '<<Mina stopped talking.>>에서 talking은 멈춘 대상입니다. <<Mina stopped to talk to Joon.>>에서 to talk는 멈춘 목적입니다.',
      '<<I tried to open the window.>>는 성공 여부와 별개로, 해내려는 노력에 초점이 있습니다. <<I tried opening the window.>>는 해결 방법으로 실제 시험해 본 행동에 초점이 있습니다.',
      'mean V-ing는 어떤 사실이 함께 가져오는 결과이고, mean to V는 의도입니다. go on V-ing는 같은 행동의 계속이고, go on to V는 다음 단계로 넘어가는 전환입니다.',
      '한 줄 정리 : 뒤 형태만 보지 말고, 그 행동이 앞 동사와 맺는 의미 관계를 한 단어로 붙여 봅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 동사, 다른 관계',
        afterParagraphIndex: 4,
        headers: ['문장', '뒤 형태', '관계'],
        rows: [
          ['Mina stopped talking.', 'V-ing', '멈춘 대상'],
          ['Mina stopped to talk to Joon.', 'to V', '멈춘 목적'],
          ['I tried to open the window.', 'to V', '해내려고 노력'],
          ['I tried opening the window.', 'V-ing', '방법으로 시험'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd59-a4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I stopped ___ coffee because I wanted to sleep better.',
        options: ['drink', 'to drink', 'drinking', 'drank'],
        correctIndex: 2,
        explanation: '커피 마시는 행동 자체를 멈췄으므로 drinking입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-a5',
        prompt: '“물을 사기 위해 잠시 멈췄다”에 알맞은 것은?',
        sentence: 'I stopped ___ some water on the way home.',
        options: ['buying', 'to buy', 'bought', 'buy'],
        correctIndex: 1,
        explanation: '멈춘 목적이므로 to buy입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-a6',
        prompt: '“방법으로 한번 시험해 보았다”에 가까운 것은?',
        sentence: 'try',
        options: [
          'I tried restarting the computer.',
          'I tried to restart the computer, but the button was broken.',
        ],
        correctIndex: 0,
        explanation: 'try V-ing는 방법으로 시험해 보는 쪽에 가깝습니다.',
      ),
      GrammarMcProblem(
        id: 'd59-a7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I meant ___ you, but I forgot.',
        options: ['calling', 'to call', 'called', 'call'],
        correctIndex: 1,
        explanation: 'mean to V는 ~할 의도이다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8–9. to가 보인다고 모두 to부정사는 아니다',
    paragraphs: [
      '<<I want to meet you.>>  →  to + 동사원형. 여기서 to는 to부정사의 표지입니다.',
      '<<I look forward to meeting you.>>  →  to 뒤에 meeting이 옵니다. 여기서 to는 전치사이고, 뒤에는 명사 역할을 하는 V-ing가 옵니다.',
      '<<I am used to getting up early.>>  →  be used to + V-ing = ~하는 것에 익숙하다.',
      '<<I used to get up early.>>  →  used to + 동사원형 = 예전에 ~하곤 했다. 두 구조는 겉모양이 비슷하지만 완전히 다릅니다.',
      '전치사 to와 자주 만나는 표현: look forward to V-ing, be used to V-ing, object to V-ing, be committed to V-ing, devote oneself to V-ing.',
      '<<After finishing the report, Mina went home.>>  <<Joon left without saying goodbye.>>  <<You can improve by practicing every day.>>',
      '전치사 뒤에 동사 의미를 넣고 싶다면 일반적으로 V-ing 형태가 필요합니다. 이것은 “V-ing를 좋아하는 동사 목록”과 다른 원리입니다.',
      '한 줄 정리 : to 뒤를 보기 전에 “이 to가 부정사 표지인가, 전치사인가?”를 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10–12. 목적어가 들어오면 · need V-ing · 빈출 구조',
    paragraphs: [
      '<<The doctor advised resting for a few days.>>  →  advise 뒤에 행동 자체를 V-ing로 연결할 수 있습니다.',
      '<<The doctor advised me to rest for a few days.>>  →  행동의 주체 me를 목적어로 밝히면 advise + 목적어 + to V 구조가 됩니다.',
      '<<The school does not allow using phones in class.>>  <<The school does not allow students to use phones in class.>>',
      '모든 동사에 이 구조를 그대로 적용할 수 있는 것은 아닙니다. suggest는 보통 suggest V-ing 또는 suggest that + 절을 쓰며, suggest someone to V를 일반 구조처럼 만들지 않습니다.',
      '<<The car needs washing.>>  =  <<The car needs to be washed.>>  →  자동차가 씻는 것이 아니라 씻김을 받을 필요가 있다는 뜻입니다. 형태가 V-ing라고 해서 언제나 의미가 능동인 것은 아닙니다.',
      '<<I have difficulty understanding this passage.>>  <<Mina spent two hours preparing the presentation.>>  <<Joon is busy preparing for the exam.>>  <<I cannot help laughing at the joke.>>  <<I feel like taking a walk.>>',
      '한 줄 정리 : 이런 표현은 앞 동사 하나만 보고 고르는 문제가 아니라 “전체 구조가 어떤 형태를 요구하는가?”를 묻는 시험 문제로 자주 출제됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '13. 최종 판단 순서',
    paragraphs: [
      '앞 동사나 표현이 특정한 형태를 요구하는지 확인합니다. to가 있다면 부정사 표지인지 전치사인지 확인합니다.',
      'to V와 V-ing가 모두 가능한 동사인지 확인합니다. 둘 다 가능하다면 의미가 달라지는지, 단지 초점만 조금 달라지는지 확인합니다.',
      '목적어가 들어오면서 “목적어 + to V” 구조로 바뀌는지 확인합니다. V-ing가 실제로 능동인지, need V-ing처럼 수동 의미를 나타내는 특별한 구조인지 확인합니다.',
      '문장 전체의 시간·목적·경험·시도·의도 관계를 읽고 가장 자연스러운 형태를 선택합니다.',
      '한 줄 정리 : 형태를 고른 뒤 해석하지 말고, 먼저 “무슨 행동을 기억하는가 / 무엇을 멈췄는가 / 왜 멈췄는가 / 무엇을 시도하는가”를 읽으면 형태 선택이 쉬워집니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['앞 표현의 결합', 'to의 정체', '의미 차이', '목적어 구조', '능동/수동'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd59-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I enjoy ___ new recipes on weekends.',
        options: ['cook', 'to cook', 'cooking', 'cooked'],
        correctIndex: 2,
        explanation: 'enjoy 뒤에는 V-ing가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Remember ___ the door before you leave.',
        options: ['locking', 'to lock', 'locked', 'lock'],
        correctIndex: 1,
        explanation: '해야 할 행동을 기억하므로 to lock입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I remember ___ the door before I left.',
        options: ['lock', 'to lock', 'locked', 'locking'],
        correctIndex: 3,
        explanation: '이미 한 일을 기억하므로 locking입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina stopped ___ because the teacher entered the room.',
        options: ['talking', 'to talk', 'talk', 'talked'],
        correctIndex: 0,
        explanation: '말하는 행동 자체를 멈췄으므로 talking입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b5',
        prompt: '“준에게 말하기 위해 멈췄다”에 알맞은 것은?',
        sentence: 'Mina stopped ___ to Joon on her way home.',
        options: ['talking', 'talked', 'to talk', 'talk'],
        correctIndex: 2,
        explanation: '멈춘 목적이므로 to talk입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b6',
        prompt: '“컴퓨터를 다시 시작하는 방법을 시험해 보았다”는?',
        sentence: 'try',
        options: [
          'I tried to restart the computer.',
          'I tried restarting the computer.',
          'I stopped restarting the computer.',
          'I remembered to restart the computer.',
        ],
        correctIndex: 1,
        explanation: '방법으로 시험해 보는 쪽은 try V-ing입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b7',
        prompt: '표준적인 문장은?',
        sentence: 'look forward to',
        options: [
          'I look forward to meet you.',
          'I look forward meeting you.',
          'I look forward to meeting you.',
          'I look forward to met you.',
        ],
        correctIndex: 2,
        explanation: 'look forward to는 전치사 to + V-ing입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b8',
        prompt: '구조를 올바르게 짝지은 것은?',
        sentence: 'used to',
        options: [
          'I used to getting up early. / I am used to get up early.',
          'I used to get up early. / I am used to getting up early.',
          'I used getting up early. / I am used to get up early.',
          'I used to got up early. / I am used getting up early.',
        ],
        correctIndex: 1,
        explanation: 'used to V와 be used to V-ing를 구별합니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b9',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The doctor advised me ___ for a few days.',
        options: ['resting', 'rest', 'rested', 'to rest'],
        correctIndex: 3,
        explanation: 'advise + 목적어 + to V입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-b10',
        prompt: 'The room needs cleaning.과 의미가 가장 가까운 것은?',
        sentence: 'need V-ing',
        options: [
          'The room needs to clean.',
          'The room needs to be cleaned.',
          'The room is cleaning.',
          'The room has cleaned.',
        ],
        correctIndex: 1,
        explanation: 'need V-ing는 수동의 필요를 나타낼 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 결합 방식과 의미 관계로 형태를 고르기',
    paragraphs: [
      '문법 이름을 먼저 맞히지 않습니다. 문맥 속에서 행동의 관계와 앞 표현의 결합 방식을 읽어, to V 또는 V-ing를 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd59-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon decided ___ abroad next year.',
        options: ['studying', 'to study', 'studied', 'study'],
        correctIndex: 1,
        explanation: 'decide는 to부정사와 결합합니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina finished ___ the report before lunch.',
        options: ['writing', 'to write', 'write', 'wrote'],
        correctIndex: 0,
        explanation: 'finish 뒤에는 V-ing가 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I remember ___ this song when I was a child.',
        options: ['hear', 'to hear', 'hearing', 'heard'],
        correctIndex: 2,
        explanation: '이미 한 일의 기억이므로 hearing입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Please remember ___ me when you arrive.',
        options: ['calling', 'called', 'call', 'to call'],
        correctIndex: 3,
        explanation: '해야 할 행동이므로 to call입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon stopped ___ because he wanted to improve his health.',
        options: ['smoke', 'to smoke', 'smoked', 'smoking'],
        correctIndex: 3,
        explanation: '행동 자체를 멈췄으므로 smoking입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g6',
        prompt: '“쉬기 위해 멈췄다”에 알맞은 것은?',
        sentence: 'We stopped ___ because everyone was tired.',
        options: ['rested', 'resting', 'to rest', 'rest'],
        correctIndex: 2,
        explanation: '멈춘 목적이므로 to rest입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If the door will not open, try ___ the key slowly.',
        options: ['turning', 'to turn', 'turned', 'turn'],
        correctIndex: 0,
        explanation: '방법으로 시험해 보는 쪽은 try V-ing입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I tried ___ the heavy box, but I could not move it.',
        options: ['lifting', 'lifted', 'to lift', 'lift'],
        correctIndex: 2,
        explanation: '해내려고 노력했지만 실패했으므로 to lift입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g9',
        prompt: '빈칸에 알맞은 것은?',
        sentence:
            'Being responsible for the project means ___ difficult decisions.',
        options: ['making', 'to make', 'made', 'make'],
        correctIndex: 0,
        explanation: 'mean V-ing는 ~을 의미하다입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I meant ___ you earlier, but I was busy.',
        options: ['calling', 'called', 'call', 'to call'],
        correctIndex: 3,
        explanation: 'mean to V는 ~할 의도이다.',
      ),
      GrammarMcProblem(
        id: 'd59-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence:
            'After explaining the problem, Mina went on ___ the solution.',
        options: ['describing', 'to describe', 'described', 'describe'],
        correctIndex: 1,
        explanation: 'go on to V는 다음 행동으로의 전환입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I am used to ___ up early now.',
        options: ['getting', 'get', 'to get', 'got'],
        correctIndex: 0,
        explanation: 'be used to + V-ing입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The teacher advised us ___ the instructions carefully.',
        options: ['reading', 'read', 'to read', 'reads'],
        correctIndex: 2,
        explanation: 'advise + 목적어 + to V입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g14',
        prompt: '표준적인 문장은?',
        sentence: 'need',
        options: [
          'The machine needs to repairing.',
          'The machine needs repaired.',
          'The machine needs repair it.',
          'The machine needs repairing.',
        ],
        correctIndex: 3,
        explanation: 'need V-ing가 표준적입니다.',
      ),
      GrammarMcProblem(
        id: 'd59-g15',
        prompt: '전치사 뒤 V-ing를 올바르게 쓴 문장은?',
        sentence: 'without',
        options: [
          'Joon left without say goodbye.',
          'Joon left without saying goodbye.',
          'Joon left without to say goodbye.',
          'Joon left without said goodbye.',
        ],
        correctIndex: 1,
        explanation: '전치사 without 뒤에는 V-ing가 옵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '문법 이름을 먼저 맞히지 않습니다. 문맥 속에서 행동의 관계와 앞 표현의 결합 방식을 읽어, to V 또는 V-ing를 고릅니다.',
    ],
  ),
];
