import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 분사구문1 · 부사절을 줄여 상황을 덧붙이다
/// 원고: Downloads/앱맵69__67_분사구문1_내용정리_개선본_v3.docx
/// 맵 unitIndex 69 · IDs: E-GR-D-52R-T/P
/// Word 헤더 앱 맵 67 · E-GR-B-50 는 쓰지 않음.

const grammarParticipleClause1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52R-T',
    unitIndex: 69,
    kind: GrammarNodeKind.theory,
    titleKo: '69 분사구문1',
    subtitleKo: '부사절을 줄여 상황을 덧붙이다 · 주어와 시제를 왜 반복하지 않을까?',
    goalKo:
        '분사구문이 부사절의 시간·이유·동시 상황 정보를 더 간결하게 덧붙이는 구조임을 이해합니다. '
        '분사의 의미상 주어가 보통 중심 문장의 주어와 같아 공통 주어를 반복하지 않을 수 있음을 이해합니다. '
        'V-ing·p.p.는 독립된 시제를 표시하지 않으며, 주어가 다르거나 시간 관계가 분명하지 않으면 함부로 줄이지 않습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52R-P',
    unitIndex: 69,
    kind: GrammarNodeKind.practice,
    titleKo: '69 연습문제',
    subtitleKo: '공통 주어를 확인하고 분사구문으로 줄이기',
    goalKo: '중심 문장의 주어와 분사의 주체가 같은지 본 뒤 문장을 세웁니다.',
  ),
];

const d52rGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '분사구문',
    definition: '부사절이 하던 시간·이유·동시 상황 정보를, 공통 주어를 반복하지 않고 준동사로 짧게 덧붙인 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '의미상 주어',
    definition: '준동사에 주어가 적혀 있지 않아도 그 동작·상태를 실제로 담당하는 대상. 일반 분사구문에서는 중심 문장의 주어입니다.',
  ),
  GrammarGlossaryEntry(
    term: '중심 문장',
    definition: '문장에서 가장 중요한 사건이나 판단을 말하는 부분. 분사구문은 여기에 상황을 덧붙입니다.',
  ),
  GrammarGlossaryEntry(
    term: '준동사',
    definition: '동사의 뜻은 남아 있지만 문장의 시제를 직접 담당하는 핵심 동사는 아닌 형태입니다. to-V, V-ing, p.p.',
  ),
  GrammarGlossaryEntry(
    term: '절',
    definition: '주어와 동사가 들어 있어 하나의 관계를 이루는 문장 속 덩어리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '완전한 절',
    definition: '주어와 동사뿐 아니라 그 동사가 요구하는 자리까지 갖춘 절이에요. I walked home. 이 내용에 when을 붙인 when I walked home은 절 안에 빈자리가 없지만, 보통 주절과 함께 써요.',
  ),
  GrammarGlossaryEntry(
    term: '부사절',
    definition: '시간·이유·조건·양보처럼 중심 문장에 상황 정보를 더하는 절입니다. When I walked home, it started to rain.',
  ),
];

final d52rTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '분사구문이 부사절의 시간·이유·동시 상황 정보를 더 간결하게 덧붙이는 구조임을 이해합니다.',
      '분사의 의미상 주어가 보통 중심 문장의 주어와 같기 때문에 공통 주어를 반복하지 않을 수 있음을 이해합니다.',
      '분사구문의 V-ing·p.p.는 독립된 시제를 표시하지 않으며, 시간은 중심 문장의 시제와 문맥에서 읽습니다.',
      '중심 문장의 주어가 V-ing의 동작·상태의 주체인지, p.p.의 동작을 받거나 결과 상태에 놓이는지를 기준으로 해석합니다.',
      '한 줄 정리 : 일반적인 분사구문은 중심 문장과 주어를 공유할 수 있을 때 반복되는 주어를 줄이고, 분사 자체에는 독립된 시제를 두지 않은 채 시간 관계를 중심 문장과 문맥에서 읽는 구조입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '관계절을 지나 · 부사절을 분사로 짧게 쓰다',
    paragraphs: [
      '직전 단원 68에서는 관계절로 명사를 설명하는 길을 정리했습니다. 이제부터는 이미 알고 있는 분사를 써서, 56에서 배운 부사절을 더 짧은 구조로 바꾸는 길을 읽습니다.',
      '부사절 접속사는 접속사 + 주어 + 동사가 갖춰진 절을 중심 문장에 연결하여 시간·이유·조건·양보·목적·결과 같은 관계를 나타냅니다.',
      '<<When I walked home, I met my teacher.>>  →  When I walked home은 완전한 시간 부사절이고, I met my teacher가 중심 문장입니다. 이번 단원에서는 이런 부사절을 분사구문으로 줄여 봅니다.',
      '분사는 앞에서 이미 배운 준동사입니다. V-ing와 p.p. 자체가 문장의 시제를 담당하는 핵심 동사는 아닙니다. 관계절 쪽에서 명사를 설명하는 쓰임(<<The boy swimming in the pool waved at me.>>)도 있지만, 이번 단원의 초점은 부사절을 줄여 중심 문장에 시간·이유 같은 관계를 붙이는 분사구문입니다.',
      '한 줄 정리 : 관계절을 정리한 다음, 이미 아는 분사로 부사절을 짧게 쓰는 길이 분사구문입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '이 단원에서 자주 쓰는 말',
        headers: ['말', '하는 일', '예'],
        rows: [
          ['완전한 절', '주어·동사와 필요한 자리까지 갖춤', 'I walked home.'],
          ['부사절', '중심 문장에 시간·이유 등을 더함', 'When I walked home, ...'],
          ['준동사', '시제를 직접 담당하지 않음', 'to-V / V-ing / p.p.'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '1. 출발점 · 부사절의 정보를 더 짧게 덧붙이기',
    paragraphs: [
      '부사절이 중심 문장과 같은 주어를 반복하고 시간·이유·동시 상황처럼 부수적인 정보를 덧붙일 때, 관계가 충분히 분명하면 반복되는 정보를 줄여 같은 상황을 더 간결하게 표현할 수 있습니다.',
      '분사구문을 “접속사를 지운 문장”이라고만 외우면 관계를 놓치기 쉽습니다. 먼저 완전한 부사절과 중심 문장을 비교하고, 어떤 정보가 반복되기 때문에 줄어들었는지를 봅니다.',
      '<<Because she knew the answer, she raised her hand.>>  →  ① 중심 문장 she raised her hand  ② 주어 she = she  ③ 반복되는 접속사와 주어를 줄임  ④ know → Knowing.',
      '<<Knowing the answer, she raised her hand.>>  →  이 순서는 무조건 적용하는 삭제 공식이 아닙니다. 두 절의 주어와 의미 관계가 자연스럽게 이어질 때 사용하는 압축입니다.',
      '한 줄 정리 : 먼저 관계를 확인하고, 그다음 반복되는 정보를 줄입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '부사절이 덧붙이는 관계 → 분사구문',
        afterParagraphIndex: 0,
        headers: ['관계', '완전한 부사절', '분사구문'],
        rows: [
          [
            '시간',
            'When I walked home, I met my teacher.',
            'Walking home, I met my teacher.',
          ],
          [
            '이유',
            'Because she felt tired, she went to bed early.',
            'Feeling tired, she went to bed early.',
          ],
          [
            '동시 상황',
            'While he listened to music, he cleaned his room.',
            'Listening to music, he cleaned his room.',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 왜 주어를 줄일 수 있을까?',
    paragraphs: [
      '<<When I walked home, I met my teacher.>>  →  I walked home의 주어 = I, I met my teacher의 주어 = I. 같은 사람을 두 번 적지 않아도 walking의 주체가 I라는 관계가 분명합니다.',
      '<<Walking home, I met my teacher.>>  →  분사구문의 주어가 사라진 것이 아니라, 중심 문장의 주어 I가 walking의 의미상 주어까지 함께 맡습니다.',
      '<<Knowing the answer, she raised her hand.>>  →  knowing하는 사람도 she이고, raised하는 사람도 she입니다.',
      '이 원리는 병렬구조에서 공통 주어를 반복하지 않았던 것과도 닮아 있습니다. 의미 관계가 분명한 공통 정보를 한 번만 표현하는 것입니다.',
      '한 줄 정리 : 일반적인 분사구문에서는 분사의 의미상 주어와 중심 문장의 주어가 같습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52r-a1',
        prompt: 'walking하는 사람은 누구인가?',
        sentence: 'Walking to school, Mina met her friend.',
        options: ['Mina', 'her friend', 'school', '문장에 나타나지 않아 알 수 없다'],
        correctIndex: 0,
        explanation: '분사의 의미상 주어는 중심 문장의 주어 Mina입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-a2',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Knowing the answer, Joon raised his hand.',
        options: [
          'the answer가 raised의 주어이다',
          'Knowing은 현재시제를 직접 표시한다',
          'Joon이 know와 raise 두 관계의 주체이다',
          'Knowing은 Joon을 꾸미는 현재분사이다',
        ],
        correctIndex: 2,
        explanation: 'Joon이 know와 raise 두 관계의 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-a3',
        prompt: '분사구문으로 줄이기 쉬운 가장 중요한 이유는?',
        sentence: 'Because I was hungry, I made a sandwich.',
        options: [
          'because가 항상 생략되기 때문이다',
          '두 절의 주어가 모두 I이기 때문이다',
          '과거시제 문장이기 때문이다',
          'sandwich가 목적어이기 때문이다',
        ],
        correctIndex: 1,
        explanation: '두 절의 주어가 모두 I이기 때문에 공통 주어를 반복하지 않을 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 주어가 다르면 왜 함부로 줄일 수 없을까?',
    paragraphs: [
      '분사구문에서는 보이지 않는 주어를 보통 중심 문장의 주어로 연결합니다. 원래 두 절의 주어가 다른데 부사절의 주어를 없애 버리면, 분사의 동작·상태를 담당하는 대상이 엉뚱하게 연결될 수 있습니다.',
      '<<While Tom was cooking dinner, Jane was studying in her room.>>  →  cooking의 주체 = Tom, studying의 주체 = Jane.',
      '<<Cooking dinner, Jane was studying in her room.>>  →  cooking의 주체가 Jane으로 연결되어 “Tom이 요리했다”는 뜻이 사라집니다.',
      '<<Because the road was icy, I drove slowly.>>  →  icy한 대상 = the road / drove한 사람 = I.',
      '<<Being icy, I drove slowly.>>  →  being icy가 I에 연결되어 원래 의미와 달라집니다.',
      '이럴 때는 완전한 부사절을 그대로 두는 것이 가장 분명합니다. 주어가 다른 분사구문을 만드는 별도의 구조는 뒤 단원에서 다룹니다.',
      '한 줄 정리 : 주어를 줄인 뒤에도 “누가 이 분사의 동작·상태를 담당하는가?”가 원래 의미와 같아야 합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 분사형 자체는 시제를 나타내지 않는다',
    paragraphs: [
      '독립된 절의 핵심 동사는 현재·과거 같은 시제를 직접 표시합니다. 그러나 분사구문의 V-ing나 p.p.는 중심 문장의 핵심 동사가 아니라 상황을 덧붙이는 준동사입니다.',
      '따라서 V-ing 자체를 현재시제, p.p. 자체를 과거시제로 읽지 않습니다. ‘현재분사’의 ‘현재’와 ‘과거분사’의 ‘과거’라는 이름도 이 자리에서 문장의 시제를 뜻하지 않습니다.',
      '<<Walking home, I met my teacher.>>  →  Walking은 현재시제가 아닙니다. 중심 동사 met이 과거 시점을 잡고, walking home은 그때의 상황으로 읽습니다.',
      '<<Feeling tired, she went to bed early.>>  →  Feeling은 현재시제가 아닙니다. went가 과거 시점을 잡고, Feeling tired는 그 시점의 상태입니다. tired는 형용사이므로 이 구조를 수동태로 해석하지 않습니다.',
      '한 줄 정리 : 분사구문의 시간은 V-ing 모양만 보고 정하지 않고 중심 문장의 시제와 사건의 관계를 함께 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52r-a4',
        prompt: 'Walking에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Walking home yesterday, I met my teacher.',
        options: [
          'Walking 자체가 지금을 가리키는 현재시제를 나타낸다',
          'met이 잡아 주는 과거 시점의 상황을 나타낸다',
          'Walking 자체가 앞으로를 가리키는 미래시제를 나타낸다',
          '문장 앞의 Walking이 주어 I를 꾸미는 형용사이다',
        ],
        correctIndex: 1,
        explanation: 'Walking은 현재시제가 아니라 met이 잡아 주는 과거 시점의 상황입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-a5',
        prompt: 'feeling의 주체와 시간 관계로 알맞은 것은?',
        sentence: 'Feeling tired, she went to bed early.',
        options: [
          '주체는 bed이고, feeling은 지금을 가리키는 현재시제이다',
          '주체는 tired이고, feeling은 앞날을 가리키는 미래시제이다',
          'feeling의 주체를 알 수 없고, 시간 관계도 문장에 없다',
          '주체는 she이고, went가 보여 주는 과거 상황과 연결된다',
        ],
        correctIndex: 3,
        explanation: '주체는 she이고, went가 보여 주는 과거 상황과 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-a6',
        prompt: '분사구문이 독립된 시제를 표시하지 않는 이유는?',
        sentence: '시제',
        options: [
          '중심 동사가 아니라 덧붙는 준동사이기 때문이다',
          '영어에는 분사 시제가 없기 때문이다',
          '과거형을 사용할 수 없기 때문이다',
          '접속사가 항상 있기 때문이다',
        ],
        correctIndex: 0,
        explanation: '분사는 중심 동사가 아니라 상황을 덧붙이는 준동사이기 때문입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 해석의 핵심 · 주체인가, 받는가?',
    paragraphs: [
      '먼저 중심 문장의 주어를 찾습니다. 그다음 그 주어가 V-ing가 나타내는 동작·상태의 주체인지, p.p.가 나타내는 동작을 받거나 그 결과 상태에 놓이는지를 확인합니다.',
      '<<Seeing the dog, Mina stopped.>>  →  Mina → see the dog. 중심 주어가 see의 행동을 합니다.',
      '<<Surprised by the news, Mina said nothing.>>  →  Mina ← surprised. 중심 주어가 놀라게 되는 쪽입니다. p.p. 분사구문의 자세한 능동·수동 관계는 다음 단원에서 확장합니다.',
      'V-ing를 무조건 “~하면서”, p.p.를 무조건 “~되어서”로 번역하지 않습니다. 먼저 관계를 잡고, 그다음 시간·이유·동시 상황에 맞게 자연스럽게 해석합니다.',
      '문맥에 따라서는 조건이나 양보로 읽히는 경우도 있습니다. 새로운 공식을 하나 더 외우기보다, 중심 문장과의 관계를 문맥에서 판단하는 갈래로 이해하면 됩니다.',
      '<<Turning left, you will see the station.>>  →  왼쪽으로 돌면 역이 보일 것입니다. 조건을 제시하는 느낌입니다.',
      '<<Worn by anyone, the coat looks nice.>>  →  누가 입어도 그 코트가 좋아 보입니다. 양보에 가깝게 읽힙니다.',
      '한 줄 정리 : 해석은 “중심 문장의 주어가 V-ing의 동작·상태의 주체인가, p.p.의 동작을 받거나 결과 상태에 있는가?”에서 시작한 뒤, 시간·이유·조건·양보를 문맥에서 읽습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '형태보다 관계 질문',
        afterParagraphIndex: 0,
        headers: ['형태', '관계 질문', '대표 해석', '예문'],
        rows: [
          [
            'V-ing',
            '중심 주어가 V하는가?',
            '~하면서 / ~해서 / ~할 때',
            'Seeing the dog, Mina stopped.',
          ],
          [
            'p.p.',
            '중심 주어가 V되는가, V된 상태인가?',
            '~되어 / ~된 채 / ~을 받고',
            'Surprised by the news, Mina said nothing.',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6–7. 접속사를 남기는 이유 · 선후 관계',
    paragraphs: [
      '분사구문에서는 부사절 접속사가 없어도 문맥으로 시간·이유·동시 상황 관계가 충분히 드러나는 경우가 많습니다. 관계를 더 분명하게 보여 주고 싶을 때는 일부 접속사를 남길 수 있습니다.',
      '<<While walking home, I listened to music.>>  →  while을 남겨 두 행동이 동시에 진행되는 시간 관계를 분명히 합니다.',
      '<<When leaving the room, you should turn off the lights.>>  →  when을 남겨 “언제”를 더 분명하게 표시합니다.',
      '<<Knowing the answer, I raised my hand.>>  →  because가 없어도 문맥에서 이유 관계가 자연스럽게 읽힙니다.',
      '모든 접속사가 어떤 분사 앞에나 자유롭게 남는 것은 아닙니다. 이번 단원에서는 when / while처럼 시간 관계를 분명히 하는 대표적인 경우를 중심으로 익힙니다.',
      '앞 사건이 먼저 끝났다는 사실을 분명히 보여 주어야 할 때는 단순 V-ing만으로는 관계가 충분히 드러나지 않을 수 있습니다.',
      '<<After finishing her homework, she went outside.>>  →  after를 남기면 선후 관계가 분명합니다. Finishing her homework, she went outside.는 문맥상 앞선 행동으로 이해될 수 있지만 after가 있을 때보다 덜 명시적입니다.',
      'Having finished her homework, she went outside.처럼 앞선 완료를 분사 형태로 더 분명히 나타내는 방법은 다음 단원에서 다룹니다.',
      '참고 : Walking home, I met my teacher.처럼 앞에서 상황을 덧붙일 때는 보통 쉼표 뒤에 중심 문장을 이어 줍니다. I walked home, listening to music.처럼 뒤에도 올 수 있습니다.',
      '한 줄 정리 : 접속사는 무조건 지우는 표지가 아니며, 선후 관계가 중요하면 접속사를 남기거나 완전한 부사절을 유지할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 같은 -ing, 다른 역할',
    paragraphs: [
      '<<Swimming is good exercise.>>  →  Swimming 전체가 문장의 주어이므로 동명사입니다.',
      '<<The boy swimming in the pool waved at me.>>  →  swimming in the pool이 the boy를 설명하므로 현재분사구입니다.',
      '<<Swimming across the river, the boy looked tired.>>  →  중심 문장에 상황을 덧붙이므로 분사구문입니다. 동작 주체는 the boy입니다.',
      '<<Walking to school, I saw a boy running across the street.>>  →  Walking to school = 중심 주어 I에 연결되는 분사구문. running across the street = 지각동사 saw의 목적어 a boy의 행동을 설명하는 목적격보어.',
      '한 줄 정리 : -ing의 이름을 먼저 붙이지 말고, 명사 자리인지 · 명사를 설명하는지 · 중심 문장에 상황을 덧붙이는지 · 목적어의 행동을 설명하는지 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52r-a7',
        prompt: 'Swimming의 역할은?',
        sentence: 'Swimming is good exercise.',
        options: [
          '현재분사로 exercise를 꾸민다',
          '분사구문이다',
          '동명사로 문장의 주어이다',
          '지각동사의 목적격보어이다',
        ],
        correctIndex: 2,
        explanation: 'Swimming 전체가 문장의 주어이므로 동명사입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-a8',
        prompt: 'Swimming across the river의 역할은?',
        sentence: 'Swimming across the river, the boy looked tired.',
        options: [
          '동명사로 문장의 주어이다',
          '분사구문으로 중심 문장에 상황을 덧붙인다',
          'boy를 앞에서 꾸미는 현재분사이다',
          '핵심 동사이다',
        ],
        correctIndex: 1,
        explanation: '중심 문장에 상황을 덧붙이는 분사구문입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-a9',
        prompt: '두 -ing의 설명으로 알맞은 것은?',
        sentence: 'Walking to school, I saw a boy running across the street.',
        options: [
          'Walking to school과 길을 건너는 running은 둘 다 주어 자리의 동명사이다',
          'Walking과 running은 둘 다 바로 이 중심 문장에 상황을 덧붙이는 분사구문이다',
          'Walking은 a boy를 꾸미는 현재분사이고 running은 문장의 주어로 쓰인 동명사이다',
          'Walking은 분사구문이고 running은 a boy의 행동을 설명하는 목적격보어이다',
        ],
        correctIndex: 3,
        explanation: 'Walking은 분사구문이고 running은 목적격보어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '9. 최종 판단 순서',
    paragraphs: [
      '중심 문장의 주어와 핵심 동사를 찾고, 분사가 더하는 시간·이유·동시 상황 정보를 봅니다.',
      '“누가 이 분사의 동작·상태를 담당하는가?”를 묻고, 의미상 주어가 중심 문장의 주어와 같은지 확인합니다.',
      'V-ing이면 중심 주어가 그 동작·상태의 주체인지, p.p.이면 그 동작을 받거나 결과 상태에 놓이는지 확인합니다.',
      '주어가 다르거나 선후 관계를 반드시 분명히 해야 한다면 무리하게 일반적인 분사구문으로 줄이지 않습니다.',
      '한 줄 정리 : 중심 문장 → 분사가 더하는 정보 → 분사의 주체 → 능동·수동·상태 관계 → 시간 관계 순서로 읽습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        afterParagraphIndex: 0,
        steps: [
          '중심 주어',
          '분사가 더하는 정보',
          '의미상 주어',
          'V-ing / p.p.',
          '시간 관계',
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52r-b1',
        prompt: 'walking의 의미상 주어는?',
        sentence: 'Walking home, I met my teacher.',
        options: ['my teacher', 'I', 'home', '알 수 없다'],
        correctIndex: 1,
        explanation: '분사의 의미상 주어는 중심 문장의 주어 I입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b2',
        prompt: '주어를 줄일 수 있는 대표적인 이유는?',
        sentence: '분사구문',
        options: [
          '주어가 중요하지 않기 때문이다',
          '모든 영어 문장에서 주어를 생략할 수 있기 때문이다',
          '분사의 동작·상태의 주체와 중심 문장의 주어가 같기 때문이다',
          '접속사가 있기 때문이다',
        ],
        correctIndex: 2,
        explanation: '분사의 동작·상태의 주체와 중심 문장의 주어가 같기 때문입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b3',
        prompt: 'Cooking dinner, Jane was studying.으로 바꾸면 생기는 문제는?',
        sentence: 'While Tom was cooking dinner, Jane was studying.',
        options: [
          'cooking의 주체가 Jane으로 바뀐다',
          '시제가 미래로 바뀐다',
          'Jane이 목적어가 된다',
          'dinner가 문장 주어가 된다',
        ],
        correctIndex: 0,
        explanation: '주어가 다른데 줄이면 cooking의 주체가 Jane으로 잘못 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b4',
        prompt: 'Feeling에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Feeling tired, she went to bed early.',
        options: [
          '현재시제의 핵심 동사이다',
          'bed를 꾸미는 현재분사이다',
          'she와는 관계가 없다',
          '과거와 연결되고 she가 주체이다',
        ],
        correctIndex: 3,
        explanation: 'went가 잡아 주는 과거 상황과 연결되며 she가 feeling의 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b5',
        prompt: 'Mina와 surprised의 관계는?',
        sentence: 'Surprised by the news, Mina said nothing.',
        options: [
          'Mina가 news를 놀라게 한다',
          'Mina가 놀라게 되는 쪽이다',
          'Mina가 surprise의 목적어와 무관하다',
          'surprised가 현재시제이다',
        ],
        correctIndex: 1,
        explanation: 'Mina는 놀라게 되는 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b6',
        prompt: '분사구문의 해석 방법으로 가장 알맞은 것은?',
        sentence: '해석',
        options: [
          'V-ing는 시간이나 이유와 상관없이 언제나 “~하면서”로만 해석한다',
          'p.p.는 이름만 보고 언제나 문장의 과거시제로 해석한다',
          '주어와 분사의 관계를 본 뒤 시간·이유·상황으로 해석한다',
          '빠진 접속사를 문맥과 상관없이 하나씩 무조건 다시 복원한다',
        ],
        correctIndex: 2,
        explanation: '관계를 먼저 확인한 뒤 문맥에 맞게 해석합니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b7',
        prompt: 'while을 남긴 이유는?',
        sentence: 'While walking home, I listened to music.',
        options: [
          '두 행동의 동시 시간 관계를 더 분명하게 보여 주기 위해서이다',
          'walking home을 문장의 주어인 동명사로 만들기 위해서이다',
          'while을 남긴 것은 중심 문장의 주어 I를 생략하기 위해서이다',
          'while로 listened의 과거시제를 만들어 주기 위해서이다',
        ],
        correctIndex: 0,
        explanation: '동시 시간 관계를 더 분명하게 보여 주기 위해서입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b8',
        prompt: '선후 관계가 중요할 때의 판단으로 가장 알맞은 것은?',
        sentence: 'After she finished her homework, she went outside.',
        options: [
          '그 문장을 항상 Finishing으로만 바꾸면 숙제를 마친 선후가 원래 부사절과 완전히 같다',
          'after만 지우고 she finished 절은 그대로 두면 선후가 분명한 분사구문이 된다',
          '주절에 남은 went outside의 과거시제를 꼭 없애야 숙제와의 선후 관계가 분명해진다',
          '단순 V-ing로 무조건 바꾸지 않고 완전한 부사절을 유지하거나 시간 관계를 따로 표시한다',
        ],
        correctIndex: 3,
        explanation: '선후가 중요하면 완전한 부사절을 유지하거나 시간 관계를 따로 표시합니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b9',
        prompt: 'running의 역할은?',
        sentence: 'Walking to school, I saw a boy running across the street.',
        options: [
          '중심 주어 I에 붙는 문두 분사구문이다',
          'a boy의 행동을 설명하는 목적격보어',
          'a boy가 아닌 문장 전체의 동명사 주어',
          '중심 주어 I를 문장 앞에서 꾸미는 현재분사',
        ],
        correctIndex: 1,
        explanation: 'running은 a boy의 행동을 설명하는 목적격보어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-b10',
        prompt: '분사구문에 대한 설명으로 가장 알맞은 것은?',
        sentence: '분사구문',
        options: [
          '접속사와 주어를 무조건 지우는 공식이다',
          'V-ing가 나오면 모두 분사구문이다',
          '주어가 같아 줄일 수 있고, 시간은 문맥에서 읽는다',
          '항상 두 사건이 동시에 일어난다는 뜻이다',
        ],
        correctIndex: 2,
        explanation: '공통 주어를 줄일 수 있고, 시간 관계는 중심 문장과 문맥에서 읽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합',
    paragraphs: [
      '주어가 같은지, 분사의 주체가 누구인지, -ing의 자리가 어디인지를 문장 전체에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52r-g1',
        prompt: '일반적인 분사구문으로 그대로 줄이는 것에 대한 설명은?',
        sentence: 'When I entered the room, everyone looked at me.',
        options: [
          'Entering the room, everyone looked at me.로 바꾸면 의미가 같다',
          '두 절의 주어가 I와 everyone으로 다르므로 그대로 줄이기 어렵다',
          'Entered the room, everyone looked at me.로 바꾸면 된다',
          '접속사 when만 지우면 된다',
        ],
        correctIndex: 1,
        explanation: '주어가 I / everyone으로 달라 그대로 줄이면 entering의 주체가 everyone으로 잘못 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g2',
        prompt: '가장 가까운 분사구문은?',
        sentence: 'Because she knew the answer, she raised her hand.',
        options: [
          'Known the answer, she raised her hand.',
          'Knowing the answer, the hand was raised by her.',
          'She knowing the answer, raised her hand.',
          'Knowing the answer, she raised her hand.',
        ],
        correctIndex: 3,
        explanation: 'she가 know와 raise의 공통 주어이므로 Knowing the answer로 줄일 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g3',
        prompt: '일반적인 분사구문으로 줄일 때 주어 관계가 자연스러운 문장은?',
        sentence: '주어 일치',
        options: [
          'Because I was tired, I went home early.',
          'Because the weather was cold, I wore a coat.',
          'While Tom was cooking, Jane studied.',
          'Because the road was wet, I drove slowly.',
        ],
        correctIndex: 0,
        explanation: 'I가 두 절의 공통 주어이므로 일반적인 분사구문으로 연결할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g4',
        prompt: 'running의 주체는?',
        sentence: 'Running to catch the bus, Jisoo dropped her phone.',
        options: ['the bus', 'her phone', 'Jisoo', '알 수 없다'],
        correctIndex: 2,
        explanation: 'running의 의미상 주어는 중심 문장의 주어 Jisoo입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g5',
        prompt: 'Feeling의 시간 관계를 가장 잘 설명한 것은?',
        sentence: 'Feeling nervous, he spoke slowly.',
        options: [
          'Feeling 형태 자체가 가리키는 현재시제이다',
          'spoke가 나타내는 과거 상황에서의 상태이다',
          'Feeling 형태 자체가 가리키는 미래시제이다',
          'Feeling은 시제와 주변 문맥 모두와 관계없다',
        ],
        correctIndex: 1,
        explanation: 'Feeling은 현재시제가 아니라 spoke가 나타내는 과거 상황의 상태입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g6',
        prompt: 'the students와 surprised의 관계는?',
        sentence: 'Surprised by the result, the students became quiet.',
        options: [
          'the students가 result를 놀라게 했다',
          'surprised가 중심 동사이다',
          'the students가 surprised의 목적어가 아니다',
          'the students가 놀라게 된 쪽이다',
        ],
        correctIndex: 3,
        explanation: 'students는 놀라게 된 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g7',
        prompt: 'while의 역할은?',
        sentence: 'While walking through the park, I talked with my friend.',
        options: [
          '동시 시간 관계를 분명하게 보여 준다',
          'walking을 명사로 만든다',
          'my friend를 꾸민다',
          '과거시제를 만든다',
        ],
        correctIndex: 0,
        explanation: 'while은 두 행동의 동시 시간 관계를 분명히 합니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g8',
        prompt: '단순 분사구문으로 바꾸기 가장 어려운 문장은?',
        sentence: '주어가 다른 경우',
        options: [
          'Because Mina was very tired, Mina rested quietly.',
          'When I saw him near the school gate, I smiled warmly.',
          'While Mina was reading, her brother was cooking.',
          'While I walked home slowly, I listened to quiet music.',
        ],
        correctIndex: 2,
        explanation: 'Mina / her brother로 주어가 달라 단순 분사구문으로 줄이면 의미가 달라질 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 같은 -ing의 역할',
    paragraphs: [
      '동명사 주어, 현재분사 수식, 분사구문, 목적격보어를 문장 전체에서 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52r-g9',
        prompt: 'Reading의 역할은?',
        sentence: 'Reading books is useful.',
        options: ['분사구문', '동명사 주어', '현재분사 수식', '목적격보어'],
        correctIndex: 1,
        explanation: 'Reading books 전체가 주어 자리이므로 동명사입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g10',
        prompt: 'reading의 역할은?',
        sentence: 'The girl reading by the window is my sister.',
        options: ['동명사 주어', '분사구문', '지각동사 목적격보어', 'girl을 설명하는 현재분사'],
        correctIndex: 3,
        explanation: 'reading by the window는 the girl을 설명하는 현재분사구입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g11',
        prompt: 'Reading by the window의 역할은?',
        sentence: 'Reading by the window, my sister drank coffee.',
        options: [
          '분사구문',
          '동명사 주어',
          'sister를 앞에서 꾸미는 현재분사',
          '핵심 동사',
        ],
        correctIndex: 0,
        explanation: '중심 문장에 상황을 덧붙이는 분사구문입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g12',
        prompt: 'reading의 역할은?',
        sentence: 'I saw my sister reading by the window.',
        options: [
          '문두의 분사구문',
          '동명사 목적어',
          'sister의 목적격보어',
          '문장의 핵심 동사',
        ],
        correctIndex: 2,
        explanation: 'reading은 목적어 my sister의 행동을 설명하는 목적격보어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g13',
        prompt: '앞선 완료를 분명히 유지하려는 판단으로 가장 알맞은 것은?',
        sentence: 'After he finished the report, he sent it to his manager.',
        options: [
          'Finishing으로 바꾸면 언제나 정확히 같다',
          '완전한 after절을 유지하거나 완료형 분사구문을 사용한다',
          'after만 지우고 he finished를 그대로 둔다',
          'sent를 생략한다',
        ],
        correctIndex: 1,
        explanation: '앞선 완료를 분명히 하려면 after절을 유지하거나 완료형 분사구문을 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g14',
        prompt: '이 설명이 맞으면 알맞은 선택은?',
        sentence: '분사구문의 V-ing는 현재시제를 뜻한다.',
        options: [
          'O. 분사구문의 -ing는 항상 지금 현재시제를 뜻한다',
          'O. 분사구문의 V-ing는 현재진행형과 같은 구조이다',
          'X. 분사구문의 V-ing는 항상 미래시제만을 뜻한다',
          'X. 중심 문장의 시제와 문맥에서 시간을 읽는다',
        ],
        correctIndex: 3,
        explanation: 'V-ing 자체는 현재시제를 뜻하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52r-g15',
        prompt: '이 설명이 맞을까요?',
        sentence:
            '분사구문을 해석할 때는 중심 문장의 주어가 V-ing의 동작·상태의 주체인지, p.p.의 동작을 받는지 먼저 확인하면 도움이 된다.',
        options: ['O', 'X', 'V-ing에서만 O', 'p.p.에서만 O'],
        correctIndex: 0,
        explanation: '중심 문장의 주어와 분사의 동작·상태 관계를 먼저 확인하는 것이 해석의 출발점입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '분사구문을 접속사·주어를 지우는 공식으로 외우지 않습니다. 중심 문장의 주어가 V-ing의 동작·상태의 주체인지, 또는 p.p.의 동작을 받는지 먼저 봅니다. 주어를 공유할 수 있는지와 시간 관계가 문맥에서 자연스러운지도 확인합니다.',
    ],
  ),
];
