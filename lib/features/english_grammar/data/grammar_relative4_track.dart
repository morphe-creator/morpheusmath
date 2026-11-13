import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계대명사4 · whose
/// 원고: Downloads/62_관계대명사4_whose_소유관계_내용정리_개정최종본.docx
/// 맵 unitIndex 141 · IDs: E-GR-D-52M-T/P
/// Word 헤더 앱 맵 62 · E-GR-B-44 는 쓰지 않음.
/// 관계대명사1–3과 B-24는 유지.

const grammarRelative4Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52M-T',
    unitIndex: 64,
    kind: GrammarNodeKind.theory,
    titleKo: '64 관계대명사4',
    subtitleKo: 'whose · 선행사와 뒤 명사의 소유·관련 관계를 연결하다',
    goalKo:
        'whose는 선행사 자체를 관계절의 주어·목적어로 넣는 것이 아니라, '
        '선행사와 관계절 안의 명사를 “선행사의 + 명사” 관계로 연결합니다. '
        'whose + 명사를 한 덩어리로 읽고, 그 전체가 관계절에서 주어인지 목적어인지 확인합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52M-P',
    unitIndex: 64,
    kind: GrammarNodeKind.practice,
    titleKo: '64 연습문제',
    subtitleKo: 'whose 소유·관련 관계 작문',
    goalKo: '선행사 자체가 필요한지, 선행사의 + 명사가 필요한지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52mGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'whose',
    definition: '선행사와 관계절 안의 명사를 “선행사의 + 명사” 관계로 연결합니다. the girl whose father .',
  ),
  GrammarGlossaryEntry(
    term: 'whose + 명사',
    definition: '한 덩어리로 읽습니다. 관계절 안에서 주어가 될 수도, 목적어가 될 수도 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'whose vs who\'s',
    definition: 'whose는 소유·관련 관계. who\'s는 who is / who has의 축약입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'whose 생략',
    definition: '목적격 관계대명사와 달리 whose는 소유 관계 자체를 표시하므로 일반적으로 생략하지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '관계절 수일치',
    definition: '관계절 동사는 whose의 선행사가 아니라 whose 뒤의 실제 주어 명사의 수를 따릅니다.',
  ),
];

final d52mTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'whose가 선행사 자체를 관계절의 주어·목적어로 넣는 것이 아니라, 선행사와 관계절 안의 명사 사이의 소유·관련 관계를 연결한다는 원리를 이해합니다.',
      'whose를 혼자 떼어 보기보다 whose + 명사를 하나의 덩어리로 읽습니다. 그 전체가 관계절 안에서 주어가 될 수도 있고 목적어가 될 수도 있습니다.',
      '주격·목적격 관계대명사와 소유격 whose를 선행사를 관계절 안에 복원하는 방식으로 비교합니다.',
      'whose의 소유 관계는 물건의 소유뿐 아니라 가족·이름·부분·제품처럼 넓은 관련 관계까지 포함하고, 사람뿐 아니라 사물·단체 선행사에도 쓸 수 있습니다.',
      'whose와 who\'s를 구분하고, whose 뒤에 또 다른 소유격이나 관사를 겹쳐 쓰지 않습니다. 관계절 동사의 수일치는 선행사가 아니라 관계절 안의 실제 주어를 기준으로 합니다.',
      '한 줄 정리 : whose는 선행사와 관계절 안의 명사를 “선행사의 + 명사” 관계로 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<The girl whose father is a doctor is my friend.>>  →  중심: The girl is my friend. / 설명: whose father is a doctor',
      '관계절 안의 주어는 girl이 아니라 father입니다. 하지만 father는 앞의 the girl과 관련되어 있습니다. 원래 관계는 her father, 즉 the girl\'s father입니다.',
      '<<The student whose name I forgot called me.>>  →  whose name = the student\'s name. 관계절 안에서는 I forgot ___의 목적어입니다.',
      '한 줄 정리 : 선행사 자체가 아니라 “선행사의 + 명사”가 관계절 안에 필요할 때 whose를 생각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 주격·목적격에서 소유격으로 확장하기',
    paragraphs: [
      '주격: the girl sings → the girl who sings.  목적격: I met the girl → the girl who I met.',
      '소유격: the girl\'s father is a doctor → the girl whose father is a doctor.',
      '61에서는 선행사 자체를 관계절 안에 넣어 주어인지 목적어인지 확인했습니다. 이번에는 “선행사의 + 명사”라는 관계가 필요한지 확인합니다.',
      'whose는 반드시 뒤의 명사와 함께 읽습니다. [whose father] / [whose name] / [whose roof]처럼 한 덩어리로 묶습니다.',
      '한 줄 정리 : 선행사 자체가 아니라 선행사와 연결된 명사가 필요하면 whose입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52m-a1',
        prompt: 'whose가 연결하는 관계는?',
        sentence: 'The girl whose father is a doctor is my friend.',
        options: [
          'girl과 father의 소유·가족 관계',
          'girl이 father의 목적어',
          'father가 girl을 수식하지 않음',
          '시간 관계',
        ],
        correctIndex: 0,
        explanation: 'whose father = the girl\'s father입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-a2',
        prompt: '선행사는?',
        sentence: 'The house whose roof is red is mine.',
        options: ['roof', 'red', 'the house', 'whose'],
        correctIndex: 2,
        explanation: 'roof의 “무엇의 지붕?”이 the house와 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-a3',
        prompt: 'whose의 소유 관계에 대한 설명으로 알맞은 것은?',
        sentence: 'whose father / whose name / whose roof',
        options: [
          '돈으로 살 수 있는 실제 물건의 소유만 가능하다',
          '가족·이름·부분·소속 같은 관련 관계도 포함',
          '사람 선행사에만 가능하고 사물 선행사는 쓸 수 없다',
          'whose는 항상 목적어만 잇고 주어는 안 된다',
        ],
        correctIndex: 1,
        explanation: '넓은 “~의” 관계를 나타낼 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. whose + 명사는 주어일 수도 목적어일 수도 있다',
    paragraphs: [
      '주어: <<The boy whose bicycle was stolen called the police.>>  →  관계절 주어 = whose bicycle / 동사 = was stolen',
      '주어: <<The girl whose parents live in Busan studies hard.>>  →  whose parents가 live의 주어. 수일치는 parents를 따릅니다.',
      '목적어: <<The student whose name I forgot called me.>>  →  I → forgot → whose name',
      '목적어: <<I met a writer whose books many students read.>>  →  many students → read → whose books',
      '“whose + 명사는 항상 관계절의 주어”라고 외우면 안 됩니다. 소유 관계를 표시하는 것은 whose이고, whose + 명사 전체가 관계절 안에서 실제 필요한 자리를 맡습니다.',
      '한 줄 정리 : whose는 소유 관계를 표시하고, whose + 명사의 문장 성분은 관계절 구조를 보고 판단합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52m-c1',
        prompt: 'whose father는?',
        sentence: 'The girl whose father is a doctor is my friend.',
        options: ['관계절의 주어', '관계절의 목적어', '중심절의 동사', '부사'],
        correctIndex: 0,
        explanation: 'father가 is a doctor의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-c2',
        prompt: 'whose name은?',
        sentence: 'The student whose name I forgot called me.',
        options: ['forgot의 주어', 'forgot의 목적어', '중심절 주어', '시간 표현'],
        correctIndex: 1,
        explanation: 'I forgot the student\'s name의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-c3',
        prompt: 'whose + 명사는 항상 관계절의 주어이다.',
        sentence: 'whose father is / whose name I forgot',
        options: ['맞다', '아니다', '사람만 그렇다', '사물만 그렇다'],
        correctIndex: 1,
        explanation: '관계절 안에서 목적어 역할도 할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 소유는 넓고, whose는 사람만이 아니다',
    paragraphs: [
      '가족: <<The girl whose father is a doctor is my friend.>>  /  이름: <<The student whose name I forgot called me.>>',
      '회사와 제품: <<The company whose products are popular is growing quickly.>>  /  전체와 부분: <<The house whose roof is red is mine.>>',
      'whose의 “소유”는 돈을 주고 가진 물건만 뜻하지 않습니다. 앞의 대상과 뒤 명사가 자연스럽게 “~의” 관계로 연결되는지를 봅니다.',
      '사물에서는 of which 같은 구조도 가능하지만, whose 역시 자연스럽고 널리 사용됩니다. “whose = 사람만”이라는 잘못된 규칙을 만들지 않습니다.',
      '한 줄 정리 : whose는 소유뿐 아니라 가족·이름·부분·소속처럼 넓은 관련 관계를 연결하고, 선행사는 사람·사물·단체 모두 가능할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. whose와 who\'s · 겹치지 않기 · 생략하지 않기',
    paragraphs: [
      '<<The girl whose father is a doctor is my friend.>>  →  whose = 소유·관련 관계.  <<Who\'s there?>>  →  who\'s = who is.  <<Who\'s finished the work?>>  →  who has의 축약일 수도 있습니다.',
      'whose에는 apostrophe가 없습니다. who\'s는 who is 또는 who has가 줄어든 별도의 형태입니다.',
      'whose father는 맞고, whose her father / whose the father는 일반적인 관계절에서 쓰지 않습니다. whose 자체가 뒤 명사를 한정하므로 다른 소유격·관사를 겹치지 않습니다.',
      '목적격 that은 생략 가능한 경우가 많지만, whose를 지우면 girl과 father의 “~의” 관계가 사라집니다. The girl father is a doctor ...처럼 만들 수 없습니다.',
      '한 줄 정리 : whose = 소유 관계, who\'s = who is / who has. whose는 소유 관계를 표시하므로 일반적으로 생략하지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52m-e1',
        prompt: '소유격 관계대명사로 알맞은 철자는?',
        sentence: 'The girl ___ father is a doctor',
        options: ['who\'s', 'whose', 'whos\'', 'whom'],
        correctIndex: 1,
        explanation: 'whose가 소유 관계, who\'s는 who is / who has입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-e2',
        prompt: '다음 중 틀린 구조는?',
        sentence: 'whose + 명사',
        options: ['whose father', 'whose name', 'whose her father', 'whose products'],
        correctIndex: 2,
        explanation: 'whose 자체가 소유 한정 역할을 하므로 her를 겹치지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-e3',
        prompt: 'whose를 목적격 관계대명사처럼 일반적으로 생략하기 어려운 이유는?',
        sentence: 'The girl whose father is a doctor ...',
        options: [
          '과거형 관계대명사라서',
          '소유 관계를 나타내서',
          '사람 선행사 뒤라서',
          '뒤 절에 동사가 없어서',
        ],
        correctIndex: 1,
        explanation: 'whose를 빼면 선행사와 뒤 명사의 관계가 사라집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 수일치와 문장의 층',
    paragraphs: [
      '<<The girl whose father is a doctor is my friend.>>  →  관계절 주어 father가 단수 → is',
      '<<The girl whose parents are doctors is my friend.>>  →  관계절 주어 parents가 복수 → are. 중심 주어 girl은 단수라 중심 동사는 is입니다.',
      '<<The company whose products are popular is growing.>>  →  관계절 주어 products가 복수 → are / 중심 주어 company가 단수 → is',
      '<<The student whose parents live in Busan studies hard.>>  →  중심: The student studies hard. / 관계절: whose parents live in Busan. 동사가 여러 개여도 같은 층이 아닙니다.',
      '한 줄 정리 : 관계절 동사의 수일치는 whose의 선행사가 아니라 관계절 안의 실제 주어를 따릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52m-d1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The girl whose father ___ a doctor is my friend.',
        options: ['is', 'are', 'am', 'be'],
        correctIndex: 0,
        explanation: '관계절 주어 father가 단수입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-d2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The girl whose parents ___ doctors is my friend.',
        options: ['is', 'are', 'was만', 'be'],
        correctIndex: 1,
        explanation: '관계절 주어 parents가 복수입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-d3',
        prompt: '다음 중 자연스러운 것은?',
        sentence: 'the house / roof / red',
        options: [
          'The house whose roof is red is mine.',
          'The house who roof is red is mine.',
          'The house whose the roof is red is mine.',
          'The house who\'s roof is red is mine.',
        ],
        correctIndex: 0,
        explanation: 'whose는 사물 선행사에도 가능하고 뒤 명사와 바로 연결됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 주격·목적격·소유격을 한 번에 비교하기',
    paragraphs: [
      '<<The student who helped me is kind.>>  →  the student helped me → 주격. 선행사 자체가 주어.',
      '<<The student who I helped is kind.>>  →  I helped the student → 목적격. 선행사 자체가 목적어.',
      '<<The student whose brother helped me is kind.>>  →  the student\'s brother helped me → 소유격. 선행사의 + 명사가 필요.',
      '선행사를 관계절 안에 복원할 때 선행사 자체가 들어가는지, 아니면 선행사의 + 명사가 들어가는지가 핵심입니다.',
      '한 줄 정리 : 선행사 자체면 주격/목적격, 선행사의 + 명사면 whose를 생각합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52m-b1',
        prompt: 'The boy ___ called me에서 알맞은 관계는?',
        sentence: 'The boy ___ called me is Tom.',
        options: ['who - 주격', 'whose - 소유격', 'whom - 소유격', 'whose - 목적격'],
        correctIndex: 0,
        explanation: '선행사 boy 자체가 called의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-b2',
        prompt: 'The boy ___ I called에서 선행사의 역할은?',
        sentence: 'The boy who I called is Tom.',
        options: ['주어', '목적어', '소유 관계', '보어'],
        correctIndex: 1,
        explanation: 'I called the boy의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52m-b3',
        prompt: 'The boy ___ mother called me에 가장 알맞은 것은?',
        sentence: 'The boy ___ mother called me is kind.',
        options: ['who', 'whom', 'whose', 'which'],
        correctIndex: 2,
        explanation: 'the boy\'s mother라는 관계가 필요합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '소유격 관계대명사 whose는 선행사 자체를 관계절의 주어나 목적어로 넣는 것이 아니라, 선행사와 관계절 안의 명사 사이에 “선행사의 + 명사”라는 소유·관련 관계를 연결합니다.',
      '따라서 whose는 뒤의 명사와 함께 읽고, whose + 명사가 관계절 안에서 실제로 주어인지 목적어인지까지 확인합니다.',
    ],
  ),
];
