import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 분사구문3 · 주어가 다를 때와 굳어진 표현
/// 원고: Downloads/앱맵71__69_분사구문3_내용정리_개선본_v2.docx
/// 맵 unitIndex 71 · IDs: E-GR-D-52T-T/P
/// Word 헤더 앱 맵 69 · E-GR-B-52 는 쓰지 않음.

const grammarParticipleClause3Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52T-T',
    unitIndex: 71,
    kind: GrammarNodeKind.theory,
    titleKo: '71 분사구문3',
    subtitleKo: '주어가 다를 때와 굳어진 표현 · 독립분사구문과 with + O + 분사',
    goalKo:
        '주어가 다르면 그 주어를 남겨야 관계가 유지됨을 이해합니다. '
        '독립분사구문과 with + O + 분사에서 분사 쪽 주어를 읽고, '
        'generally speaking처럼 굳어진 표현은 중심 주어와 억지로 연결하지 않습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52T-P',
    unitIndex: 71,
    kind: GrammarNodeKind.practice,
    titleKo: '71 연습문제',
    subtitleKo: '독립분사구문 · with구 · 관용 표현 작문',
    goalKo: '자체 주어를 남길지, with로 동반 상황을 붙일지, 관용 표현인지를 보고 문장을 세웁니다.',
  ),
];

const d52tGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '독립분사구문',
    definition: '분사구문 안에 중심 문장과 다른 자체 주어를 명시한 구조입니다. The weather being fine, we went out.',
  ),
  GrammarGlossaryEntry(
    term: 'with + O + 분사',
    definition: 'with 뒤의 O와 분사가 작은 주어-서술 관계를 만들고 중심 문장에 동반 상황을 덧붙입니다.',
  ),
  GrammarGlossaryEntry(
    term: '관용적 분사 표현',
    definition: '중심 주어와 억지로 일치시키지 않는 굳어진 표현입니다. generally speaking, judging from, considering, speaking of.',
  ),
];

final d52tTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '일반적인 분사구문에서 주어를 줄일 수 있는 이유를 다시 확인하고, 주어가 다르면 왜 그 주어를 남겨야 하는지 이해합니다.',
      '독립분사구문에서 분사 앞의 명사가 그 분사의 의미상 주어가 되는 원리를 이해합니다.',
      'with + O + V-ing / p.p.에서 O와 분사의 관계를 읽고, 중심 문장에 동반 상황을 덧붙이는 방법을 익힙니다.',
      'generally speaking, judging from, considering처럼 굳어진 분사 표현은 일반적인 주어 일치 규칙과 구별하여 문맥에 맞게 해석합니다.',
      '한 줄 정리 : 같은 주어는 줄일 수 있지만, 다른 주어는 줄이면 관계가 바뀝니다. 그래서 주어가 다르면 그 주어를 남기고, 굳어진 표현은 하나의 관용적 연결 표현으로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '분사구문1에서는 일반적인 분사구문의 의미상 주어가 중심 문장의 주어와 같다는 원리와, 분사 자체에는 독립된 시제가 없어 시간 관계를 중심 문장과 문맥에서 읽는다는 점을 배웠습니다.',
      '분사구문2에서는 같은 주어와 분사의 관계 방향, 그리고 사건의 선후 관계를 형태로 더 정확하게 나타내는 방법을 배웠습니다.',
      '<<Seeing the dog, Mina stopped.>>  →  Mina가 see의 동작 주체이므로 V-ing 관계입니다.',
      '<<Surprised by the news, Mina said nothing.>>  →  Mina가 surprise의 동작을 받거나 그 결과 상태에 있으므로 p.p. 관계입니다.',
      '<<Having finished her homework, Mina went outside.>>  →  완료형 분사구문(Having + p.p.)이 숙제를 끝낸 일이 중심 사건보다 먼저임을 나타냅니다.',
      '<<Having been invited to the party, Mina bought a gift.>>  →  먼저 일어난 사건이 수동이면 완료형 수동 분사구문(Having been + p.p.)으로 나타낼 수 있습니다.',
      '<<Not knowing the answer, I stayed quiet.>>  →  부정할 때는 Not을 분사 앞에 둡니다. 지금까지의 일반적인 분사구문에서는 이 모든 분사의 의미상 주어가 중심 문장의 주어와 같았습니다.',
      '한 줄 정리 : 일반적인 분사구문은 중심 문장과 주어를 공유하지만, 독립분사구문과 with + O + 분사에서는 분사 쪽의 주어를 따로 밝혀 관계를 보존합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '분사구문 1·2에서 가져온 관계',
        headers: ['형태', '관계', '예문'],
        rows: [
          ['V-ing', '중심 주어가 한다', 'Seeing the dog, Mina stopped.'],
          ['p.p.', '중심 주어가 받는다 / 상태', 'Surprised by the news, Mina said nothing.'],
          ['완료형 분사구문', '사건이 먼저', 'Having finished her homework, Mina went outside.'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '1. 다른 주어는 줄이면 관계가 바뀐다',
    paragraphs: [
      '<<Feeling tired, Mina went to bed early.>>  →  두 절의 주어가 Mina로 같으므로 반복을 줄일 수 있습니다.',
      '<<Because the weather was cold, Mina wore a coat.>>  →  cold의 대상은 the weather, wore의 주어는 Mina.',
      '<<Being cold, Mina wore a coat.>>  →  being cold의 주체가 Mina로 연결되어 다른 의미가 됩니다.',
      '<<The weather being cold, Mina wore a coat.>>  →  the weather를 남겨 분사구문 안의 주어를 따로 밝혔습니다.',
      '한 줄 정리 : 생략은 반복되는 정보에만 적용합니다. 분사의 주어가 중심 문장의 주어와 다르면 그 주어를 남겨야 원래 관계가 유지됩니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 주어 / 다른 주어',
        headers: ['원래 관계', '줄인 형태', '의미'],
        rows: [
          [
            'Mina felt tired → Mina went to bed',
            'Feeling tired, Mina went to bed early.',
            '같은 주어라서 줄여도 됨',
          ],
          [
            'the weather was cold → Mina wore a coat',
            'The weather being cold, Mina wore a coat.',
            '다른 주어는 남겨야 함',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 독립분사구문 · 분사 앞의 명사가 자체 주어',
    paragraphs: [
      '“독립”은 문장 전체와 완전히 떨어져 있다는 뜻이 아닙니다. 분사구문 안에 중심 문장과 다른 자체 주어를 명시한다는 뜻입니다.',
      '<<The weather being fine, we went for a walk.>>  →  the weather = being fine의 의미상 주어, we = went의 주어.',
      '<<The meeting being over, everyone left the room.>>  →  the meeting은 being over의 주어입니다.',
      '<<The work completed, we went home.>>  →  the work ← completed. 일이 완료된 쪽입니다.',
      '해석 기준 : 먼저 분사 바로 앞의 명사를 찾고, 그 명사가 V-ing의 주체인지 p.p.의 받는 쪽인지를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52t-a1',
        prompt: 'being warm의 주체는?',
        sentence: 'The weather being warm, we opened the windows.',
        options: ['we', 'the windows', 'the weather', '알 수 없다'],
        correctIndex: 2,
        explanation: 'the weather가 being warm의 자체 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-a2',
        prompt: 'the work와 completed의 관계는?',
        sentence: 'The work completed, the team went home.',
        options: [
          'the work가 complete의 행동을 한다',
          'the work가 완료된 상태에 있다',
          'the team이 completed의 주어이다',
          'completed가 과거시제를 나타낸다',
        ],
        correctIndex: 1,
        explanation: 'the work가 완료된 상태에 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-a3',
        prompt: '자체 주어를 남긴 독립분사구문은?',
        sentence: '독립분사구문',
        options: [
          'Feeling tired, Mina went home.',
          'Knowing the answer, Joon raised his hand.',
          'The weather being cold, we stayed inside.',
          'Walking home, I called my friend.',
        ],
        correctIndex: 2,
        explanation: 'the weather가 분사 앞의 자체 주어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. there / it도 자체 주어로 남을 수 있다',
    paragraphs: [
      '<<There being no bus, we walked to the station.>>  →  there는 being no bus 구조 안에 남아 있고, 중심 문장의 주어는 we입니다.',
      '<<It being Sunday, most stores were closed.>>  →  it은 being Sunday의 주어 역할을 유지합니다.',
      'there being / it being 형태는 일상 대화보다 글이나 격식 있는 표현에서 더 자주 보일 수 있습니다. 뜻을 이해할 때는 원래의 완전한 부사절을 복원해 보면 쉽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. with + O + 분사 · 동반 상황',
    paragraphs: [
      'with 뒤의 O는 분사와 작은 주어-서술 관계를 만들고, 그 전체가 중심 문장에 함께 일어난 상황이나 상태를 덧붙입니다.',
      '<<With the baby sleeping, we spoke quietly.>>  →  the baby → sleeping. O가 sleep의 주체이므로 V-ing.',
      '<<With the door locked, we waited outside.>>  →  the door ← locked. O가 lock되는 쪽이므로 p.p.',
      '<<Mina sat by the window with her eyes closed.>>  →  her eyes ← closed. with 구는 문장 뒤에도 올 수 있습니다.',
      '한 줄 정리 : with + O + V-ing에서는 O가 분사의 동작·상태 주체이고, with + O + p.p.에서는 O가 그 동작을 받거나 결과 상태에 놓입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: 'with 뒤 O와 분사의 관계',
        afterParagraphIndex: 0,
        headers: ['형태', '관계', '예문'],
        rows: [
          ['with + O + V-ing', 'O가 V한다', 'With the children playing outside, I finished my work.'],
          ['with + O + p.p.', 'O가 V된다 / V된 상태', 'With the windows closed, the room became warm.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52t-a4',
        prompt: 'playing의 주체는?',
        sentence: 'With the children playing outside, I finished my work.',
        options: ['I', 'my work', 'outside', 'the children'],
        correctIndex: 3,
        explanation: 'the children이 playing의 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-a5',
        prompt: 'the windows와 closed의 관계는?',
        sentence: 'With the windows closed, the room became warm.',
        options: [
          'the windows가 close의 행동을 한다',
          'the windows가 닫힌 상태에 있다',
          'the room이 closed의 주어이다',
          'closed가 과거시제를 나타낸다',
        ],
        correctIndex: 1,
        explanation: 'the windows가 닫힌 상태에 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-a6',
        prompt: 'with + O + 분사의 관계를 올바르게 설명한 것은?',
        sentence: 'with + O + 분사',
        options: [
          'with 뒤의 O는 언제나 중심 문장의 목적어이다',
          'V-ing와 p.p.는 모두 현재시제를 나타낸다',
          'with 뒤의 O와 분사가 작은 주어-서술 관계를 만든다',
          'with가 있으면 분사의 주체를 확인할 필요가 없다',
        ],
        correctIndex: 2,
        explanation: 'O와 분사가 작은 주어-서술 관계를 만듭니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 독립분사구문과 with 구문은 어떻게 다를까?',
    paragraphs: [
      '두 구조 모두 중심 문장과 다른 주어를 분사 쪽에 남길 수 있습니다. 하지만 with는 “그 상태를 함께 지닌 채 / 그런 상황과 함께”라는 동반 상황을 더 직접적으로 연결합니다.',
      '<<The sun shining brightly, we ate lunch outside.>>  →  독립분사구문.',
      '<<With the sun shining brightly, we ate lunch outside.>>  →  with가 동반 정보로 연결합니다.',
      '독립분사구문은 비교적 글말·격식체 느낌이 날 수 있고, with 구문은 동반 상태를 보여 줄 때 매우 자연스럽게 쓰입니다. 언제나 서로 바꿀 수 있다고 생각하지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6–7. 굳어진 분사 표현',
    paragraphs: [
      '일부 분사 표현은 화자의 판단·관점·화제 전환을 나타내는 표현으로 굳어졌습니다. 중심 문장의 주어가 실제로 그 행동을 한다고 억지로 연결하지 않습니다.',
      '<<Generally speaking, exercise is good for health.>>  →  exercise가 speak하는 것이 아닙니다.',
      '<<Judging from the dark clouds, it may rain soon.>>  →  it이 judge하는 것이 아니라 화자가 근거를 보고 판단합니다.',
      '<<Considering his age, he did very well.>>  →  “~을 고려하면”.',
      '<<Speaking of movies, have you seen this one?>>  →  화제를 꺼내거나 바꾸는 표현.',
      '<<Weather permitting, we will have a picnic tomorrow.>>  →  weather → permitting.',
      '한 줄 정리 : 관용적 분사 표현은 중심 문장의 주어와 억지로 주어 일치를 시키지 말고, 전체 표현의 기능을 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52t-a7',
        prompt: 'Generally speaking에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Generally speaking, children learn languages quickly.',
        options: [
          'children이 generally speaking의 의미상 주어로 직접 연결된다',
          'generally speaking은 화자의 일반적 관점을 나타내는 굳어진 표현이다',
          'generally speaking의 speaking은 아이들이 지금 하는 현재진행형이다',
          'languages가 generally speaking이 받는 직접 목적어라고 본다',
        ],
        correctIndex: 1,
        explanation: '화자의 일반적 관점을 나타내는 굳어진 표현입니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-a8',
        prompt: 'Judging from의 기능으로 가장 알맞은 것은?',
        sentence: 'Judging from the footprints, someone was here.',
        options: [
          'someone이 judge하는 행동을 나타낸다',
          'footprints를 꾸미는 현재분사이다',
          '근거를 바탕으로 화자가 판단한다는 뜻을 나타낸다',
          '과거시제를 나타낸다',
        ],
        correctIndex: 2,
        explanation: '근거를 바탕으로 화자가 판단한다는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-a9',
        prompt: 'Speaking of music의 뜻으로 가장 자연스러운 것은?',
        sentence: 'Speaking of music, do you know this song?',
        options: [
          '음악을 말하고 있는 동안 이 노래를 아니?',
          '음악 이야기가 나와서 말인데, 이 노래를 아니?',
          '음악이 이 노래를 말한다',
          '이 노래가 음악에 대해 말한다',
        ],
        correctIndex: 1,
        explanation: '화제를 꺼내는 굳어진 표현입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념유형 B · 구별하기',
    paragraphs: [
      '일반적인 분사구문 · 독립분사구문 · with 구문 · 관용적 표현을 문장 전체에서 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52t-b1',
        prompt: '독립분사구문은?',
        sentence: '구별',
        options: [
          'Walking home, I met my teacher.',
          'The weather being fine, we went for a walk.',
          'Generally speaking, exercise is good.',
          'With the door locked, we waited.',
        ],
        correctIndex: 1,
        explanation: 'the weather가 분사 앞의 자체 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-b2',
        prompt: 'with + O + 분사는?',
        sentence: '동반 상황',
        options: [
          'Feeling tired, I sat down.',
          'There being no bus, we walked.',
          'With the baby sleeping, we spoke quietly.',
          'Judging from the clouds, it may rain.',
        ],
        correctIndex: 2,
        explanation: 'the baby와 sleeping이 작은 주어-서술 관계를 만듭니다.',
      ),
      GrammarMcProblem(
        id: 'd52t-b3',
        prompt: '관용적 분사 표현은?',
        sentence: '굳어진 표현',
        options: [
          'Knowing the answer to the question, she raised her hand quietly.',
          'The meeting being over at last, everyone left the room quietly.',
          'Generally speaking, regular exercise is good for your health.',
          'With her eyes closed for a moment, Mina sat still in the classroom.',
        ],
        correctIndex: 2,
        explanation: 'generally speaking은 화자의 관점 표현입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '같은 주어는 줄일 수 있지만 다른 주어는 줄이면 관계가 바뀝니다. 독립분사구문과 with + O + 분사는 분사 쪽 주어를 남겨 관계를 보존하고, 굳어진 표현은 중심 주어와 억지로 연결하지 않습니다.',
    ],
  ),
];
