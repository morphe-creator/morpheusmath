import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계대명사2 · who / which / that
/// 원고: Downloads/60_관계대명사2_who_which_that_내용정리_개정최종본.docx
/// 맵 unitIndex 139 · IDs: E-GR-D-52K-T/P
/// Word 헤더 앱 맵 60 · E-GR-B-43 는 쓰지 않음.
/// 순환1 B-24 관계절(맵 49)과 관계대명사1(D-52J)은 유지.

const grammarRelative2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52K-T',
    unitIndex: 62,
    kind: GrammarNodeKind.theory,
    titleKo: '62 관계대명사2',
    subtitleKo: 'who / which / that · 선행사를 보고 연결어를 고르다',
    goalKo:
        '관계대명사를 고르기 전에 먼저 관계절의 설명을 받는 선행사를 찾습니다. '
        '사람이면 who, 사물·대상이면 which가 대표형이고, '
        '기본 관계절에서 that은 사람과 사물 모두에 널리 쓰일 수 있습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52K-P',
    unitIndex: 62,
    kind: GrammarNodeKind.practice,
    titleKo: '62 연습문제',
    subtitleKo: 'who / which / that 작문',
    goalKo: '선행사가 사람인지 사물인지 먼저 보고 관계대명사를 고릅니다.',
  ),
];

const d52kGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'who',
    definition: '사람 선행사를 설명하는 대표 관계대명사입니다. The girl who sings well.',
  ),
  GrammarGlossaryEntry(
    term: 'which',
    definition: '사물·대상 선행사를 설명하는 대표 관계대명사입니다. The book which is on the desk.',
  ),
  GrammarGlossaryEntry(
    term: 'that (관계)',
    definition: '기본 관계절에서 사람과 사물 선행사 모두에 널리 쓰입니다. the boy that is running / the book that I bought.',
  ),
  GrammarGlossaryEntry(
    term: '선행사 먼저',
    definition: 'who / which / that을 고르기 전에 관계절이 어느 명사를 설명하는지 찾습니다.',
  ),
  GrammarGlossaryEntry(
    term: '명사절 that vs 관계 that',
    definition: 'I know that he is honest.는 목적어 명사절. The boy that I know는 앞 명사 설명합니다.',
  ),
];

final d52kTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '관계대명사를 고르기 전에 먼저 관계절의 설명을 받는 선행사를 찾습니다.',
      '선행사가 사람인지, 사물·동물·대상인지에 따라 who / which의 기본 선택을 이해합니다.',
      'that이 사람과 사물 모두를 선행사로 받을 수 있는 기본적인 관계절에서 널리 쓰인다는 점을 이해합니다.',
      '관계대명사의 선택은 선행사만 보는 것으로 끝나지 않고, 뒤 관계절 안에서 실제로 어떤 자리를 맡는지도 함께 확인합니다.',
      'who / which / that을 한국어 뜻으로 외우기보다 ‘앞의 무엇을 설명하는가?’라는 질문으로 판단합니다.',
      '한 줄 정리 : 관계대명사를 고를 때는 먼저 선행사를 찾고, 그 선행사의 성격과 관계절 안의 연결 자리를 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '관계대명사가 앞의 명사를 뒤 절과 연결한다는 원리를 바탕으로, 그 앞 명사가 무엇인지에 따라 연결어를 선택합니다.',
      '<<The boy who is running is my brother.>>  →  선행사 the boy는 사람 → who가 자연스럽습니다.',
      '<<The book which is on the desk is mine.>>  →  선행사 the book은 사물 → which가 자연스럽습니다.',
      '<<The boy that is running is my brother.>>  /  <<The book that is on the desk is mine.>>  →  기본 관계절에서 that은 사람·사물 모두에 쓸 수 있습니다.',
      '한 줄 정리 : who / which / that을 고르기 전에 먼저 “어느 명사를 설명하고 있지?”를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 첫 번째 판단 · 선행사를 먼저 찾는다',
    paragraphs: [
      '<<The student who helped me was kind.>>  →  who helped me가 설명하는 명사는 the student입니다.',
      '<<The computer which stopped working is old.>>  →  which stopped working이 설명하는 명사는 the computer입니다.',
      '관계대명사를 보자마자 who / which / that을 고르려 하지 말고, 먼저 관계절이 어느 명사를 설명하는지 찾습니다. 그 명사가 선행사입니다.',
      '순서: 관계절은 어디까지인가? → 설명하는 앞 명사는? → 사람인가 사물·대상인가? → 뒤 절에서 어떤 자리와 연결되는가?',
      '한 줄 정리 : 선행사를 못 찾으면 관계대명사 선택도 정확하게 할 수 없습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52k-a1',
        prompt: '기본적으로 가장 자연스러운 것은?',
        sentence: 'The student ___ helped me was kind.',
        options: ['who', 'which', 'because', 'whether'],
        correctIndex: 0,
        explanation: 'student는 사람 선행사이므로 who가 대표적입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-a2',
        prompt: '기본적으로 가장 자연스러운 것은?',
        sentence: 'The book ___ is on the desk is mine.',
        options: ['which', 'who', 'because', 'if'],
        correctIndex: 0,
        explanation: 'book은 사물 선행사이므로 which가 대표적입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-a3',
        prompt: '알맞은 설명은?',
        sentence: 'The boy that is running is my brother.',
        options: [
          'that은 사람 선행사와는 어떤 경우에도 절대 쓸 수 없다',
          '기본 관계절에서 that은 사람 선행사와도 쓸 수 있다',
          'that은 완전한 명사절에서만 쓰고 관계절에는 쓸 수 없다',
          'that은 뒤 명사를 받는 전치사라서 관계대명사가 아니다',
        ],
        correctIndex: 1,
        explanation: 'that은 기본 관계절에서 사람 선행사와도 널리 쓰입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 사람을 설명할 때 · who',
    paragraphs: [
      '<<The girl who sings well is my sister.>>  →  선행사 the girl은 사람입니다.',
      '<<I know a teacher who speaks French.>>  →  who speaks French가 a teacher를 설명합니다.',
      'who는 사람을 나타내는 선행사와 연결할 때 가장 대표적으로 쓰이는 관계대명사입니다.',
      '중요한 것은 “who = 누구”라고 번역하는 것이 아니라, 앞의 사람 명사를 뒤 관계절에서 다시 연결해 주는 역할이라는 점입니다.',
      '한 줄 정리 : 사람 선행사를 설명하는 기본 관계대명사는 who입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 사물·대상을 설명할 때 · which',
    paragraphs: [
      '<<The book which is on the desk is mine.>>  →  선행사 the book은 사물입니다.',
      '<<I bought a phone which has a large screen.>>  →  which has a large screen이 a phone을 설명합니다.',
      'which는 사물이나 대상을 나타내는 선행사와 연결할 때 가장 대표적으로 쓰이는 관계대명사입니다.',
      '동물은 문맥에 따라 사람처럼 다루기도 하지만, 기본적인 학습 단계에서는 사물·동물·대상을 which 쪽으로 먼저 이해하면 됩니다.',
      '한 줄 정리 : 사물·대상 선행사를 설명하는 기본 관계대명사는 which입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 사람과 사물 모두에 널리 쓰이는 that',
    paragraphs: [
      '<<The boy that is running is my brother.>>  →  사람 선행사 the boy와 that이 연결됩니다.',
      '<<The book that is on the desk is mine.>>  →  사물 선행사 the book과 that이 연결됩니다.',
      '기본적인 제한적 관계절에서는 that이 사람과 사물 모두에 널리 쓰입니다.',
      '사람: who / that  ·  사물·대상: which / that. that이 언제나 모든 관계절에서 자유롭게 쓰이는 것은 아닙니다. 콤마로 덧붙이는 설명이나 전치사를 앞으로 옮긴 자리에서는 보통 that을 쓰지 않습니다. 이 제약은 뒤에서 제한·비제한 용법과 함께 읽습니다.',
      '한 줄 정리 : that은 기본 관계절에서 사람과 사물 선행사 모두에 널리 쓰일 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52k-c1',
        prompt: '사람 선행사의 대표 관계대명사는?',
        sentence: 'the boy ___ is running',
        options: ['who', 'which', 'because', 'during'],
        correctIndex: 0,
        explanation: 'who가 사람 선행사의 대표형입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-c2',
        prompt: '사물 선행사의 대표 관계대명사는?',
        sentence: 'the book ___ is on the desk',
        options: ['which', 'who', 'although', 'whether'],
        correctIndex: 0,
        explanation: 'which가 사물 선행사의 대표형입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-c3',
        prompt: 'that에 대한 설명으로 가장 정확한 것은?',
        sentence: 'the boy that is running / the book that I bought',
        options: [
          '사람 선행사에만 쓴다',
          '사물 선행사에만 쓴다',
          '관계절에서는 사람·사물 모두',
          '명사절 that으로만 쓴다',
        ],
        correctIndex: 2,
        explanation: '기본 관계절에서는 사람·사물 선행사 모두와 연결될 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 뜻보다 “무엇을 설명하는가” · 중심과 관계절',
    paragraphs: [
      '<<The doctor who treated me was kind.>>  →  doctor라는 사람 선행사를 설명합니다.',
      '<<The medicine which helped me was expensive.>>  →  medicine이라는 사물 선행사를 설명합니다. 한국어에서는 둘 다 “~한”처럼 번역될 수 있습니다.',
      '<<The teacher who teaches science is very popular.>>  →  중심: The teacher is very popular. / 설명: who teaches science',
      '<<The car which is parked outside belongs to my father.>>  →  중심: The car belongs to my father. / 설명: which is parked outside',
      '관계절은 선행사를 설명하지만, 문장의 중심 동사는 관계절 밖에 따로 있을 수 있습니다.',
      '한 줄 정리 : 관계대명사는 한국어 번역이 아니라 선행사의 성격을 보고 고르고, 관계절을 괄호처럼 묶어 중심 주어·동사를 따로 찾습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52k-b1',
        prompt: '중심 뼈대는?',
        sentence: 'The teacher who teaches science is popular.',
        options: [
          'The teacher is popular.',
          'who teaches science',
          'science is popular',
          'teacher teaches',
        ],
        correctIndex: 0,
        explanation: '관계절을 제외하면 중심 문장은 The teacher is popular.입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-b2',
        prompt: '관계절은?',
        sentence: 'The car which is parked outside belongs to my father.',
        options: [
          'The car',
          'which is parked outside',
          'belongs to my father',
          'my father',
        ],
        correctIndex: 1,
        explanation: 'which is parked outside가 car를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-b3',
        prompt: '관계대명사를 선택할 때 가장 먼저 해야 할 일은?',
        sentence: 'The student who helped me was kind.',
        options: ['번역부터 하기', '선행사를 찾기', '시제를 바꾸기', '쉼표 세기'],
        correctIndex: 1,
        explanation: '관계절이 어느 명사를 설명하는지 먼저 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 사람=who만, 사물=which만은 아니다',
    paragraphs: [
      '<<The student who helped me was kind.>>  /  <<The student that helped me was kind.>>  →  기본 관계절에서 사람 선행사에 that도 가능합니다.',
      '<<The movie which we watched was exciting.>>  /  <<The movie that we watched was exciting.>>  →  사물 선행사에도 that이 가능합니다.',
      '학교 문법에서 “사람 = who, 사물 = which”라고 먼저 배우지만, who / which는 대표형이고 that도 많은 기본 관계절에서 가능합니다.',
      '관계대명사는 뒤 절 안에서 선행사가 원래 맡았던 자리와도 연결됩니다. <<The girl who sings well>>의 who는 주체, <<The book which I bought>>의 which는 대상 자리입니다.',
      '한 줄 정리 : who는 사람의 대표형, which는 사물의 대표형이고, that도 기본 관계절에서 둘 다와 연결될 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 설명을 한정하는가, 덧붙이는가 · 제한과 비제한',
    paragraphs: [
      '기본 관계절은 선행사가 어느 대상인지를 한정합니다. 이런 쓰임을 제한적 용법이라고 합니다.',
      '<<The students who arrived late waited outside.>>  →  늦게 온 학생들만 밖에서 기다렸습니다. who arrived late가 없으면 ‘어떤 학생들인지’가 정해지지 않습니다. 해석은 앞에서부터 꾸며 ‘늦게 온 학생들’로 이어 읽습니다.',
      '<<He has two sons who are doctors.>>  →  의사인 아들이 둘 있습니다. 관계절이 ‘어떤 아들인지’를 가리므로, 의사가 아닌 다른 아들이 더 있을 수 있습니다.',
      '이와 달리, 이미 누구인지 분명한 선행사에 정보를 덧붙이기만 하는 관계절도 있습니다. 보통 쉼표로 경계를 표시하며, 비제한(계속적) 용법이라고 합니다.',
      '<<The students, who arrived late, waited outside.>>  →  그 학생들은 모두 늦게 왔고, 밖에서 기다렸습니다. 관계절은 대상을 가리지 않고 설명을 보탭니다. 선행사에서 한번 끊고, ‘그런데/그리고 그 학생들은 늦게 왔다’는 순서로 읽습니다.',
      '<<He has two sons, who are doctors.>>  →  아들은 둘이고, 둘 다 의사입니다. 아들 수는 이미 둘로 정해져 있고, who절은 그 둘에 대한 설명을 덧붙입니다.',
      '<<Mina\'s father, who lives in Busan, is a teacher.>>  →  미나의 아버지는 한 사람으로 이미 정해져 있습니다. who lives in Busan은 신원을 한정하는 것이 아니라, 부산에 산다는 정보를 덧붙입니다.',
      '이렇게 읽기의 순서가 달라집니다. 제한적 관계절은 앞에서 꾸며 ‘~한 N’으로 이어 읽고, 비제한 관계절은 선행사에서 한번 끊은 뒤 ‘그런데/그리고 그 N은 ~’으로 덧붙여 읽습니다.',
      '비제한 관계절에서는 보통 who / which를 쓰고, that은 쓰지 않는 것이 기본입니다. that은 선행사를 한정·식별하는 표지에 가깝습니다. ‘어떤 N인지’를 가려 주는 느낌이라, 잠깐 멈추고 이미 정해진 대상에 정보를 보태는 자리와는 잘 맞지 않습니다. 콤마 뒤에 that을 두는 형태는 기본적으로 쓰지 않습니다.',
      '전치사를 관계대명사 앞으로 끌어올린 자리에서도 that은 쓰지 않습니다. that은 완전한 대명사라기보다 연결·한정의 표지에 가깝기 때문에, in which / to whom처럼 전치사 바로 뒤에 오는 자리에는 두지 않습니다. <<the house in which I live>> / <<the person to whom I spoke>>는 자연스럽지만, *in that I live / *to that I spoke는 기본적으로 쓰지 않습니다.',
      '비제한 which는 앞의 명사뿐 아니라, 앞 절 전체의 내용을 받아서 ‘그런데 그 일은 ~’으로 이어 주기도 합니다. <<He arrived late, which surprised everyone.>>  →  그가 늦게 도착했습니다. 그런데 그 일이 모두를 놀라게 했습니다.',
      '한 줄 정리 : 제한은 앞에서 꾸며 ‘~한 N’으로 읽고, 비제한은 끊은 뒤 ‘그런데 그 N은 ~’으로 덧붙여 읽습니다. that은 한정의 표지라 쉼표 뒤와 전치사 바로 뒤에서는 쓰지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52k-e1',
        prompt: '두 문장의 의미 차이로 가장 알맞은 것은?',
        sentence:
            'The students who arrived late waited outside. / The students, who arrived late, waited outside.',
        options: [
          '두 문장 모두 ‘늦게 온 학생들만’을 가리킨다',
          '앞은 늦은 학생만, 뒤는 그 학생들 전부가 늦었다는 부가 설명이다',
          '앞은 전부, 뒤는 늦은 학생만 가린다',
          '쉼표만 다를 뿐 가리키는 대상은 완전히 같다',
        ],
        correctIndex: 1,
        explanation: '제한적 관계절은 대상을 가리고, 콤마가 있는 비제한 관계절은 이미 정해진 대상에 설명을 덧붙입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-e2',
        prompt: '비제한 관계절에서 기본적으로 쓰지 않는 것은?',
        sentence: 'Mina\'s father, ___ lives in Busan, is a teacher.',
        options: [
          'who',
          'that',
          'who 또는 which만 피한다',
          '관계대명사 자체를 쓰지 않는다',
        ],
        correctIndex: 1,
        explanation: '콤마로 덧붙이는 비제한 관계절에서는 보통 who / which를 쓰고 that은 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-e3',
        prompt: '전치사를 앞으로 옮긴 자리에서 자연스러운 것은?',
        sentence: 'the person ___ I spoke',
        options: [
          'to that I spoke',
          'to whom I spoke',
          'in that I spoke',
          'to that whom I spoke',
        ],
        correctIndex: 1,
        explanation: '전치사 바로 뒤에서는 that을 쓰지 않습니다. 사람 목적어에는 to whom이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-e4',
        prompt: '두 문장의 의미 차이로 가장 알맞은 것은?',
        sentence:
            'He has two sons who are doctors. / He has two sons, who are doctors.',
        options: [
          '두 문장 모두 아들이 둘뿐이고 둘 다 의사이다',
          '앞은 의사인 아들이 둘(다른 아들도 있을 수 있음), 뒤는 아들이 둘이고 둘 다 의사이다',
          '앞은 아들이 둘뿐, 뒤는 의사가 아닌 아들도 있다',
          '쉼표만 다를 뿐 아들 수와 직업의 범위는 같다',
        ],
        correctIndex: 1,
        explanation: '제한적 who절은 ‘의사인 아들’을 가리므로 다른 아들이 더 있을 수 있습니다. 쉼표가 있는 비제한 관계절은 아들이 둘이고 둘 다 의사라는 설명을 덧붙입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-e5',
        prompt: '비제한 관계절에서 that을 기본적으로 쓰지 않는 이유로 가장 알맞은 것은?',
        sentence: 'Mina\'s father, ___ lives in Busan, is a teacher.',
        options: [
          'that은 사람 선행사에는 전혀 쓸 수 없다',
          'that은 선행사를 한정하는 표지에 가까워, 이미 정해진 대상에 설명을 덧붙이는 느낌과 잘 맞지 않는다',
          'that은 전치사 뒤에서만 쓰기 때문이다',
          '비제한 관계절에는 관계대명사 자체를 쓰지 않기 때문이다',
        ],
        correctIndex: 1,
        explanation: 'that은 한정의 표지에 가깝습니다. 이미 정해진 대상 뒤에 쉼표로 설명을 보태는 자리에는 who / which가 그 덧붙임의 느낌에 맞습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 명사절 that과 다시 구분하기',
    paragraphs: [
      '<<I know that he is honest.>>  →  that he is honest 전체가 know의 목적어입니다. 앞에 설명받는 명사가 없어도 됩니다.',
      '<<The boy that I know is honest.>>  →  that I know가 앞의 boy를 설명합니다. I know ___처럼 선행사와 연결된 자리가 있습니다.',
      'that의 모양만 보고 판단하지 말고, 그 뒤 절 전체가 문장에서 무엇을 하고 있는지 봅니다.',
      '관계대명사 바로 앞 단어만 보고 선행사를 기계적으로 정하지 않습니다. 관계절이 실제로 무엇을 설명하는지 의미와 구조를 함께 봅니다.',
      '한 줄 정리 : that의 종류는 절 전체의 역할과 선행사 연결 여부로 구분합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52k-d1',
        prompt: 'that은?',
        sentence: 'I know that he is honest.',
        options: ['명사절 접속사', '관계대명사', '전치사', '등위접속사'],
        correctIndex: 0,
        explanation: 'that절 전체가 know의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-d2',
        prompt: 'that은?',
        sentence: 'The boy that I know is honest.',
        options: ['명사절 접속사', '관계대명사', '부사절 접속사', '전치사'],
        correctIndex: 1,
        explanation: 'that I know가 boy를 설명하고 I know ___의 대상 자리와 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52k-d3',
        prompt: 'which가 뒤 절에서 연결하는 자리는?',
        sentence: 'The book which I bought was expensive.',
        options: ['bought의 목적어', 'I의 주어', 'was의 보어', 'expensive의 주어'],
        correctIndex: 0,
        explanation: 'I bought ___에서 book이 대상이 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      'who / which / that을 고를 때 가장 먼저 볼 것은 관계대명사 자체가 아니라 그 관계절이 설명하는 선행사입니다.',
      '사람 선행사에는 who가, 사물·대상 선행사에는 which가 대표적으로 쓰이며, 기본적인 제한적 관계절에서는 that이 사람과 사물 모두에 널리 쓰일 수 있습니다.',
      '다만 콤마로 덧붙이는 비제한 관계절과 전치사 바로 뒤에서는 보통 that을 쓰지 않습니다. 관계절이 대상을 가리는지, 설명을 보태는지를 함께 봅니다.',
      '다음 단원 관계대명사3에서는 선행사가 관계절 안에서 주체인지 대상인지를 보고 주격·목적격을 가릅니다.',
    ],
  ),
];
