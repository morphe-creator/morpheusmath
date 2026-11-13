import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계대명사3 · 주격과 목적격
/// 원고: Downloads/61_관계대명사3_주격과목적격_내용정리_보완개정최종본.docx
/// 맵 unitIndex 140 · IDs: E-GR-D-52L-T/P
/// Word 헤더 앱 맵 61 · E-GR-B-43 는 쓰지 않음. (60과 헤더가 겹침)
/// 관계대명사1·2와 B-24는 유지.

const grammarRelative3Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52L-T',
    unitIndex: 63,
    kind: GrammarNodeKind.theory,
    titleKo: '63 관계대명사3',
    subtitleKo: '주격과 목적격 · 선행사는 관계절 안에서 무엇을 하고 있었을까?',
    goalKo:
        '관계대명사의 격은 선행사가 관계절 안에서 주체인지 대상인지로 판단합니다. '
        '목적격은 생략되는 경우가 많고, 주격은 단독 생략하지 않습니다. '
        '주격 + be의 축약은 단순 삭제가 아니라 후위수식 구조로 줄어드는 것입니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52L-P',
    unitIndex: 63,
    kind: GrammarNodeKind.practice,
    titleKo: '63 연습문제',
    subtitleKo: '주격·목적격·생략·축약 작문',
    goalKo: '선행사를 관계절 안에 복원해 격을 보고, 생략·축약이 자연스러운지 확인합니다.',
  ),
];

const d52lGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '주격 관계대명사',
    definition: '선행사가 관계절 안에서 ‘누가/무엇이?’의 주어 자리입니다. The boy who helped me.',
  ),
  GrammarGlossaryEntry(
    term: '목적격 관계대명사',
    definition: '선행사가 관계절 안에서 ‘누구를/무엇을?’의 목적어 자리입니다. The book that I bought.',
  ),
  GrammarGlossaryEntry(
    term: '목적격 생략',
    definition: '관계절 안에 별도 주어가 있으면 목적격 관계대명사를 빼도 되는 경우가 많습니다. the book I bought.',
  ),
  GrammarGlossaryEntry(
    term: '주격 + be 축약',
    definition: '단순 삭제가 아니라, 남는 분사구·형용사구·전치사구가 선행사를 뒤에서 설명할 때 관계절이 짧아집니다.',
  ),
  GrammarGlossaryEntry(
    term: 'whom',
    definition: '사람 목적격의 격식 있는 형태. 일상에서는 who나 생략도 흔합니다.',
  ),
];

final d52lTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '관계대명사의 격은 앞의 선행사가 관계절 안에서 원래 어떤 역할을 했는지를 보고 판단합니다.',
      '선행사가 관계절 안에서 행동의 주체이면 주격, 행동의 대상이면 목적격입니다. who / which / that의 모양만 보고 격을 판단하지 않습니다.',
      '목적격 관계대명사는 관계절 안에 별도의 주어가 있어 생략할 수 있는 경우가 많고, 주격은 관계절의 주어이므로 기본적으로 단독 생략하지 않습니다.',
      '주격 관계대명사 + be가 줄어드는 경우는 단순 삭제가 아니라, 뒤에 남는 표현이 선행사를 직접 설명하는 후위수식 구조로 축약되는 것입니다.',
      '목적격 관계대명사가 보이지 않는 문장에서도, 명사 뒤에 끼어든 새로운 주어+동사와 뒤의 중심 동사를 보고 생략된 관계절을 예측합니다.',
      '한 줄 정리 : 주격·목적격은 관계대명사의 모양이 아니라, 선행사가 관계절 안에서 ‘누가?’인지 ‘누구를/무엇을?’인지로 결정합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<The boy who helped me was kind.>>  →  관계절: ___ helped me → 누가 도왔나? the boy → 주격',
      '<<The boy who I helped was kind.>>  →  관계절: I helped ___ → 누구를 도왔나? the boy → 목적격',
      '두 문장은 who라는 같은 형태를 쓰지만, 관계절 안에서 하는 역할이 다릅니다. 따라서 who=주격, that=목적격처럼 단어 모양으로 외우면 안 됩니다.',
      '한 줄 정리 : 선행사를 관계절 안에 다시 넣어 보면 주격과 목적격이 보입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 주격과 목적격 · 선행사를 관계절 안에 복원하기',
    paragraphs: [
      '주격: <<The girl who sings well is my sister.>>  →  ___ sings well → the girl이 sings의 주어',
      '주격: <<The dog that runs fast is mine.>>  /  <<The computer which works well is expensive.>>',
      '목적격: <<The book that I bought was expensive.>>  →  I bought ___ → 무엇을 샀나? the book',
      '목적격: <<The girl who I met was kind.>>  /  <<The movie which we watched was interesting.>>',
      '판단 질문: 선행사를 관계절 안에 다시 넣는다면 어느 자리에 들어갈까? The student helped me.면 주격, I helped the student.면 목적격입니다.',
      '한 줄 정리 : 선행사를 관계절 안에 복원했을 때 들어가는 자리가 곧 격을 결정합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52l-a1',
        prompt: 'who의 역할은?',
        sentence: 'The boy who helped me was kind.',
        options: ['주격', '목적격', '보어', '전치사'],
        correctIndex: 0,
        explanation: '___ helped me에서 who가 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-a2',
        prompt: 'who의 역할은?',
        sentence: 'The boy who I helped was kind.',
        options: ['주격', '목적격', '장소', '보어'],
        correctIndex: 1,
        explanation: 'I helped ___에서 who가 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-a3',
        prompt: '주격/목적격을 판단하는 가장 좋은 기준은?',
        sentence: 'The student who helped me / The student who I helped',
        options: [
          'who인지 that인지 보이는 형태만으로 정한다',
          '선행사를 관계절 안에 넣었을 때의 자리',
          '선행사의 글자 길이만 보고 주격과 목적격을 정한다',
          '문장의 현재·과거 시제만 보고 격을 정한다',
        ],
        correctIndex: 1,
        explanation: '선행사가 관계절 안에서 주어인지 목적어인지가 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 모양만 보고 격을 판단할 수 없다',
    paragraphs: [
      '<<The boy who called me is Tom.>>  →  who = called의 주어 → 주격',
      '<<The boy who I called is Tom.>>  →  who = called의 목적어 → 목적격',
      '<<The dog that bit me ran away.>>  →  that = bit의 주어 → 주격  /  <<The dog that I saw ran away.>>  →  that = saw의 목적어 → 목적격',
      '빠른 단서: 관계대명사 + 동사면 주격 가능성이 크고, 관계대명사 + 주어 + 동사면 목적격 가능성이 큽니다. 최종 판단은 반드시 선행사를 관계절 안에 복원해 확인합니다.',
      '한 줄 정리 : who·which·that의 모양보다, 관계절 안에서 하는 역할을 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 목적격은 생략, 주격은 단독 생략하지 않는다',
    paragraphs: [
      '<<The book that I bought was expensive.>>  →  <<The book I bought was expensive.>>  목적격 that이 빠져도 I + bought는 남습니다.',
      '<<The movie which we watched was interesting.>>  →  which 생략 가능.  <<The man whom I met was kind.>>  →  whom 생략 가능.',
      '<<The boy who lives next door is my friend.>>에서 who만 빼면 관계절의 주어 자리가 사라지고 두 절의 경계도 무너집니다.',
      '주격 관계대명사는 관계절 안의 실제 주어이므로 기본적으로 관계대명사만 단독으로 지울 수 없습니다.',
      '한 줄 정리 : 목적격은 관계절 안에 별도 주어가 있어 생략 가능한 경우가 많고, 주격은 관계절의 주어이므로 단독 생략하지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52l-b1',
        prompt: 'that을 생략할 수 있는 이유는?',
        sentence: 'The book that I bought was expensive.',
        options: [
          'that이 전치사라서 생략된다',
          '목적격이고 절에 주어가 있어서',
          'book이 사물이라서 생략된다',
          '과거형이라서 생략된다',
        ],
        correctIndex: 1,
        explanation: '목적격 관계대명사는 생략 가능한 경우가 많습니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-b2',
        prompt: 'who만 단독으로 생략하기 어려운 이유는?',
        sentence: 'The boy who lives next door is my friend.',
        options: [
          '사람이라서',
          'who가 관계절의 주어라서',
          '현재형이라서',
          'next door가 있어서',
        ],
        correctIndex: 1,
        explanation: 'who를 빼면 관계절의 주어가 사라집니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-b3',
        prompt: '목적격 관계대명사가 생략된 자연스러운 형태는?',
        sentence: 'the book / I bought',
        options: [
          'The book I bought was expensive.',
          'The boy lives next door is my friend.',
          'The dog runs fast is mine.',
          'The girl sings well is my sister.',
        ],
        correctIndex: 0,
        explanation: 'I bought ___의 목적어가 선행사와 연결됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 주격 + be는 단순 생략이 아니라 관계절 축약',
    paragraphs: [
      '학교 문법에서는 “주격 관계대명사 + be동사는 생략할 수 있다”라고 자주 정리합니다. 더 정확하게는, 남는 표현이 선행사를 직접 뒤에서 설명할 수 있을 때 더 짧은 후위수식 구조로 축약되는 것입니다.',
      '<<The girl who is wearing a red dress is Mina.>>  →  wearing a red dress : 현재분사구가 girl을 뒤에서 설명',
      '<<The book that was written by Orwell is famous.>>  →  written by Orwell : 과거분사구가 book을 뒤에서 설명',
      '<<Students who are interested in science can join.>>  →  Students interested in science.  <<The books that are on the desk are mine.>>  →  The books on the desk.',
      '현재분사·과거분사뿐 아니라 형용사구나 전치사구가 명사를 자연스럽게 후위수식할 수 있다면 관계절이 짧아질 수 있습니다.',
      '한 줄 정리 : 주격 관계대명사 + be의 축약은 남은 표현이 선행사를 직접 수식할 수 있을 때 자연스럽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52l-c1',
        prompt: 'The girl who is wearing a hat → The girl wearing a hat에서 일어난 변화는?',
        sentence: 'who is wearing → wearing',
        options: [
          '목적격 관계대명사 생략',
          '관계절이 분사구 후위수식으로 축약',
          '명사절 축약',
          '전치사 생략',
        ],
        correctIndex: 1,
        explanation: 'wearing a hat가 girl을 직접 설명하는 분사구로 남습니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-c2',
        prompt: 'The books that are on the desk → The books on the desk가 자연스러운 이유는?',
        sentence: 'on the desk',
        options: [
          '전치사구라 books를 뒤에서 꾸며서',
          'desk가 문장의 주어라서',
          'that이 목적격 관계사라서',
          'are가 과거형 동사라서',
        ],
        correctIndex: 0,
        explanation: '전치사구가 후위수식어로 자연스럽게 남습니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-c3',
        prompt: 'The boy who is happy → The boy happy를 일반 규칙으로 만들면 안 되는 이유는?',
        sentence: 'who is happy',
        options: [
          'happy가 동사라서 뒤에 못 와서',
          '형용사 하나로는 뒤에 잘 안 붙어서',
          'boy가 사람이라 who가 남아서',
          'who가 목적격이라 be를 남겨서',
        ],
        correctIndex: 1,
        explanation: '남는 표현이 자연스러운 후위수식어인지 확인해야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 기계적으로 지우면 안 되는 경우',
    paragraphs: [
      '<<The boy who is happy is my brother.>>에서 who is를 기계적으로 없애 The boy happy is my brother.라고 하는 것은 일반적으로 자연스럽지 않습니다. happy처럼 보통 명사 앞에서 쓰이는 단일 형용사는 명사 뒤에 놓기 어렵습니다.',
      '<<The man who is a doctor lives next door.>>에서 who is를 지워 The man a doctor ...로 만들 수 없습니다. a doctor는 그대로 the man 뒤에 붙는 일반 후위수식어가 아닙니다.',
      '<<Mr. Kim, a doctor, lives next door.>>의 a doctor는 동격 명사구로, 관계절 축약과 다른 구조입니다.',
      '목적격 생략(the book that I bought → the book I bought)과 주격+be 축약(the girl who is running → the girl running)은 겉으로 단어가 줄어도 문법적으로 같은 현상이 아닙니다.',
      '한 줄 정리 : 형용사·명사 보어라고 기계적으로 지우지 말고, 목적격 생략과 주격+be 축약을 구분해 이해합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52l-d1',
        prompt: 'who is를 지워 The man a doctor ...로 만들 수 없는 이유는?',
        sentence: 'The man who is a doctor lives next door.',
        options: [
          'a doctor가 일반적인 후위수식어가 아니어서',
          'doctor가 복수라서 who is 축약이 불가능해서',
          'who는 목적격이라서 주격 관계절처럼 지울 수 없어서',
          'lives가 현재형이라서 이런 관계절은 축약할 수 없어서',
        ],
        correctIndex: 0,
        explanation: '명사 보어는 그대로 명사 뒤에 붙는 일반 후위수식어가 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-d2',
        prompt: 'a doctor는?',
        sentence: 'Mr. Kim, a doctor, lives next door.',
        options: ['관계대명사 생략 결과', '동격 명사구', '목적격 관계대명사', '부사절'],
        correctIndex: 1,
        explanation: '관계절 축약과 다른 동격 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-d3',
        prompt: '목적격 생략과 주격+be 축약의 차이로 알맞은 것은?',
        sentence: 'the book I bought / the girl running',
        options: [
          '둘은 완전히 같은 생략이다',
          '목적격은 관계사 생략, 주격+be는 후위수식',
          '주격만 빠지고 목적격은 그대로다',
          '목적격은 시제가 빠지고 주격은 남는다',
        ],
        correctIndex: 1,
        explanation: '목적격은 관계대명사만 빠지고, 주격+be는 후위수식으로 축약됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. whom · 중심절과 관계절의 동사',
    paragraphs: [
      '<<The man whom I met was kind.>>  →  whom은 사람 선행사의 목적격입니다. 일상에서는 who나 생략도 흔합니다. 전치사 + whom은 뒤의 심화 단원에서 다룹니다.',
      '<<The students who study hard get good grades.>>  →  중심 주어 The students, 중심 동사 get, 관계절 동사 study. 한 문장 안에 동사가 여러 개 있어도 같은 층이 아닙니다.',
      '<<The book that I bought yesterday was expensive.>>  →  중심: The book was expensive. / 관계절: that I bought yesterday',
      '한 줄 정리 : 관계절의 동사와 중심절의 동사는 서로 다른 층에 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52l-e1',
        prompt: '중심 동사는?',
        sentence: 'The students who study hard get good grades.',
        options: ['study', 'get', 'who', 'grades'],
        correctIndex: 1,
        explanation: 'who study hard는 관계절이고 중심 동사는 get입니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-e2',
        prompt: '관계절 동사는?',
        sentence: 'The book that I bought yesterday was expensive.',
        options: ['was', 'bought', 'book', 'expensive'],
        correctIndex: 1,
        explanation: 'that I bought yesterday 안의 동사는 bought입니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-e3',
        prompt: '긴 관계사 문장을 읽는 좋은 순서는?',
        sentence: 'The students who study hard get good grades.',
        options: [
          '관계대명사의 형태와 이름부터 먼저 암기하고 바로 끝낸다',
          '중심절 → 선행사 → 관계절 → 관계절 안의 자리',
          '문장에 동사가 몇 개인지 숫자만 세고 층은 나누지 않는다',
          '한국어 해석을 먼저 통째로 외우고 구조 분석은 생략한다',
        ],
        correctIndex: 1,
        explanation: '문장 층을 나누어 읽는 것이 가장 안정적입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 목적격 관계대명사가 보이지 않아도 구조로 찾기',
    paragraphs: [
      '<<The book I bought yesterday was expensive.>>  →  The book 뒤에 I + bought가 끼어들고, 뒤에서 중심 동사 was가 다시 나옵니다. The book [I bought yesterday] was expensive.',
      '<<The boy I met lives next door.>>  →  중심 동사는 lives이고, I met는 boy를 설명하는 관계절입니다.',
      '명사만 중심 주어라고 생각한 상태에서 바로 또 다른 주어+동사가 나오면 어색합니다. 뒤에 중심 서술이 이어지면 중간의 주어+동사를 앞 명사의 설명으로 묶는 것이 자연스럽습니다.',
      '관계절 안을 복원하면 I bought ___ yesterday가 되고, 빈 목적어 자리가 the book과 연결됩니다. “완성된 문장 뒤에 다시 주어+동사가 나오면 무조건 관계절”은 아닙니다.',
      '한 줄 정리 : 관계대명사가 보이지 않아도, 명사 뒤에 끼어든 주어+동사와 뒤의 중심 동사를 보면 목적격 관계대명사가 생략된 관계절을 예측할 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52l-f1',
        prompt: 'I bought yesterday의 역할은?',
        sentence: 'The book I bought yesterday was expensive.',
        options: [
          '문장의 핵심을 말하는 중심절이다',
          'book을 설명하는 관계절',
          '산 이유를 설명하는 부사절이다',
          'book을 대신하는 명사절이다',
        ],
        correctIndex: 1,
        explanation: 'I bought yesterday는 앞의 book을 설명하며, I bought ___의 빈 목적어가 book과 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-f2',
        prompt: '중심 동사는?',
        sentence: 'The boy I met lives next door.',
        options: ['met', 'lives', 'boy', 'I'],
        correctIndex: 1,
        explanation: 'The boy의 중심 서술은 lives next door이고, I met는 관계절입니다.',
      ),
      GrammarMcProblem(
        id: 'd52l-f3',
        prompt: '목적격 관계대명사가 생략된 관계절을 예측하는 단서로 가장 알맞은 것은?',
        sentence: 'The book I bought was expensive.',
        options: [
          '명사 뒤에 주어+동사가 끼고, 중심 동사는 뒤에 있다',
          '문장의 동사는 bought 하나뿐이고 was는 없는 것으로 본다',
          '명사 뒤에는 절이 아니라 형용사 하나만 붙어 수식한다고 본다',
          '목적격 관계대명사가 눈에 다 보여 생략된 자리는 없다고 본다',
        ],
        correctIndex: 0,
        explanation: '명사 뒤에 별도 주어+동사가 끼어들고 뒤에서 원래 중심 동사가 이어지면 생략된 목적격 관계절을 의심할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '관계대명사의 주격과 목적격은 관계대명사의 모양이 아니라, 앞의 선행사가 관계절 안에서 ‘누가/무엇이?’의 자리였는지 ‘누구를/무엇을?’의 자리였는지를 보고 결정합니다.',
      '목적격 관계대명사는 생략될 수 있는 경우가 많지만, 주격 관계대명사는 관계절의 주어이므로 기본적으로 단독 생략하지 않습니다.',
      '주격 관계대명사 + be가 줄어드는 경우에는 뒤에 남는 분사구·형용사구·전치사구 등이 선행사를 자연스럽게 후위수식할 수 있는지까지 확인해야 합니다.',
      '다음 단원 관계대명사4에서는 선행사의 + 명사 관계를 whose로 연결합니다.',
    ],
  ),
];
