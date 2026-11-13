import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 명사절접속사1 · that
/// 원고: Downloads/55_명사절접속사1_that_내용정리_개정최종본.docx
/// 맵 unitIndex 134 · IDs: E-GR-D-52F-T/P
/// Word 헤더 앱 맵 55 · E-GR-B-38 는 쓰지 않음.

const grammarNounClause1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52F-T',
    unitIndex: 57,
    kind: GrammarNodeKind.theory,
    titleKo: '57 명사절접속사1',
    subtitleKo: 'that · 문장 하나를 ‘하나의 내용’으로 넣다',
    goalKo:
        '명사절이 주어와 동사를 가진 하나의 내용을 통째로 명사 자리에서 사용함을 이해합니다. '
        '동사가 필요로 하는 목적어 자리를 that절 전체가 채울 수 있고, '
        '바깥 역할과 안쪽 주어·동사를 나누어 읽습니다. '
        '같은 that이라도 지시대명사·관계대명사·동격의 that과 자리가 다름을 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52F-P',
    unitIndex: 57,
    kind: GrammarNodeKind.practice,
    titleKo: '57 연습문제',
    subtitleKo: 'that절 목적어·주어·보어 작문',
    goalKo: '내용 전체가 목적어·주어·보어 자리를 채우는지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52fGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '명사절',
    definition: '주어와 동사를 가진 하나의 내용을 통째로 명사 자리에서 사용하는 절입니다.',
  ),
  GrammarGlossaryEntry(
    term: '명사절 접속사 that',
    definition: '뒤 절을 하나의 내용으로 묶어 앞 문장의 명사 자리에 연결합니다. I know that he is honest.',
  ),
  GrammarGlossaryEntry(
    term: '바깥에서 하는 일 / 안쪽 구조',
    definition: '바깥에서는 that절 전체가 목적어·주어·보어. 안쪽에서는 주어·동사가 있는 절입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적어 that 생략',
    definition: 'think / know 뒤 목적어 명사절의 that은 자주 생략됩니다. 주어 that절은 보통 남긴다.',
  ),
  GrammarGlossaryEntry(
    term: '여러 that',
    definition:
        '지시대명사 That is my bag. / 명사절 I know that he is honest. / 관계대명사 the book that I bought / 동격입니다. the fact that he was late.',
  ),
];

final d52fTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '명사절은 주어와 동사를 가진 하나의 내용을 통째로 명사 자리에서 사용하는 절입니다.',
      '동사가 필요로 하는 목적어 자리를 명사 한 단어가 아니라 that절 전체가 채울 수 있습니다.',
      'that절의 바깥 역할과 안쪽 주어·동사 관계를 나누어 읽습니다.',
      'that절이 목적어뿐 아니라 주어와 보어 자리에도 올 수 있음을 확인합니다.',
      '명사절 접속사 that과 지시대명사 that, 관계대명사 that, 동격의 that이 같은 모양이지만 역할이 다릅니다.',
      '한 줄 정리 : 명사절은 ‘문장 같은 내용 전체’를 하나의 명사처럼 사용하는 구조입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<I know the answer.>>  →  know 뒤의 목적어 자리를 the answer라는 명사가 채웁니다.',
      '내가 아는 것이 사물이 아니라 ‘그가 정직하다’라는 내용 전체라면?',
      '<<I know that he is honest.>>  →  that he is honest 전체가 know의 목적어 자리입니다.',
      '바깥: I → know → [that he is honest]  안쪽: he → is → honest',
      '한 줄 정리 : 명사절은 바깥에서는 명사 자리, 안쪽에서는 주어와 동사를 가진 절입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 왜 명사절이 필요할까?',
    paragraphs: [
      '동사는 때로 사물 하나가 아니라 ‘사실·생각·정보·판단’ 같은 내용 전체를 목적어로 필요로 합니다.',
      '<<I know the answer.>>  →  목적어 = the answer',
      '<<I know that he is here.>>  →  목적어 = that he is here라는 내용 전체',
      '<<She thinks that the test is difficult.>>  →  think가 필요로 하는 ‘생각의 내용’을 that절이 채웁니다.',
      '명사절은 문장형식의 원리를 깨는 것이 아닙니다. 동사가 필요로 하는 명사 자리를 더 긴 내용 덩어리가 채우는 방식입니다.',
      '한 줄 정리 : 명사절은 동사가 요구하는 명사 자리에 하나의 내용 전체를 넣는 방법입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 목적어 자리의 that절',
    paragraphs: [
      '명사절 that을 처음 이해할 때는 목적어 자리가 가장 쉽습니다.',
      '<<I know that he is honest.>>  →  무엇을 아는가? that he is honest',
      '<<I believe that she can do it.>>  →  무엇을 믿는가? that she can do it',
      '<<We heard that the store was closed.>>  →  무엇을 들었는가? that the store was closed',
      '<<She said that she was tired.>>  →  무엇이라고 말했는가? that she was tired',
      'that절 전체를 하나의 목적어 덩어리로 묶어 읽으면 문장 구조가 훨씬 잘 보입니다.',
      '한 줄 정리 : 목적어 that절은 ‘무엇을 알고·믿고·듣고·말하는가?’에 대한 내용 전체입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52f-a1',
        prompt: 'know의 목적어는?',
        sentence: 'I know that he is honest.',
        options: ['he', 'honest', 'that절 전체', 'that만'],
        correctIndex: 2,
        explanation: 'that절 전체가 know의 ‘무엇을?’ 자리를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-a2',
        prompt: '바깥 구조로 가장 알맞은 것은?',
        sentence: 'She believes that he can do it.',
        options: [
          'She → believes → [that he can do it]',
          'he → believes → it, not the that-clause',
          'She → can do → it, skipping believes',
          'that → believes → he, not She herself',
        ],
        correctIndex: 0,
        explanation: 'that절 전체가 believes의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-a3',
        prompt: '명사절 that의 가장 중요한 기본 역할은?',
        sentence: 'I know that he is honest.',
        options: [
          '앞에 나온 명사를 관계절처럼 꾸며 주는 역할이다',
          '뒤 절을 하나의 내용으로 명사 자리에 연결하기',
          '그 일이 일어난 장소를 나타내는 부사 역할이다',
          '뒤에 있는 동사를 과거 시제로 바꾸게 하는 역할이다',
        ],
        correctIndex: 1,
        explanation: '뒤 절 전체를 하나의 내용 덩어리로 연결합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. that의 역할 · 내용을 하나의 덩어리로 연결하다',
    paragraphs: [
      '명사절 접속사 that은 뒤의 절을 앞 동사에 하나의 내용으로 연결해 줍니다. that 자체를 꼭 하나의 한국어 단어로 옮길 필요는 없습니다.',
      '<<I think that she is right.>>  →  that she is right = think의 내용',
      '<<They know that we are ready.>>  →  that we are ready = know의 내용',
      'that 뒤에는 주어와 동사가 있는 절이 이어지고, 그 절 전체가 문장 속 명사 자리를 차지합니다.',
      '한 줄 정리 : that은 뒤의 절을 ‘하나의 내용’으로 묶어 앞 문장에 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 바깥에서 하는 일과 안쪽 구조를 함께 읽기',
    paragraphs: [
      '<<I believe that she is honest.>>  →  바깥: I → believe → [that she is honest] / 안쪽: she → is → honest',
      '<<We know that he finished the work.>>  →  바깥: We → know → [that he finished the work] / 안쪽: he → finished → the work',
      '명사절 안에 동사가 있다고 해서 바깥 문장과 섞어 읽으면 안 됩니다. 먼저 that절 전체가 바깥 문장에서 하는 일을 찾고, 그다음 안쪽 절의 주어·동사를 따로 읽습니다.',
      '한 줄 정리 : 명사절은 바깥에서는 한 자리, 안쪽에서는 하나의 완전한 절입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52f-b1',
        prompt: 'that절 안쪽의 주어는?',
        sentence: 'I think that she is right.',
        options: ['I', 'think', 'she', 'right'],
        correctIndex: 2,
        explanation: 'that절 안쪽의 주어는 she입니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-b2',
        prompt: '안쪽 핵심 동사는?',
        sentence: 'We know that he finished the work.',
        options: ['know', 'finished', 'work', 'that'],
        correctIndex: 1,
        explanation: 'that절 안쪽에서는 he → finished → the work입니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-b3',
        prompt: '명사절을 읽는 가장 좋은 방법은?',
        sentence: 'I know that he is honest.',
        options: [
          '모든 동사를 한 줄로 연결하기',
          '바깥에서 하는 일과 안쪽 절 구조를 나누어 보기',
          'that만 번역하기',
          '절 안의 주어를 지우기',
        ],
        correctIndex: 1,
        explanation: '바깥 역할과 안쪽 문장 구조를 구분해야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 목적어뿐 아니라 주어와 보어 자리에도 올 수 있다',
    paragraphs: [
      '명사 역할을 하기 때문에 that절은 목적어 외의 명사 자리에도 올 수 있습니다. 학습의 중심은 가장 자주 쓰이는 목적어 that절입니다.',
      '<<That he passed the test surprised me.>>  →  that he passed the test 전체가 문장의 주어입니다.',
      '<<The problem is that we have no time.>>  →  that we have no time이 보어 자리에서 The problem의 내용을 설명합니다.',
      '긴 that절을 주어로 둘 때는 it을 앞에 두는 표현도 자주 사용됩니다.',
      '<<It surprised me that he passed the test.>>  →  it을 앞에 두고 실제 내용 that절을 뒤에 놓은 표현입니다.',
      '한 줄 정리 : that절은 명사 역할을 하므로 목적어·주어·보어 자리에 올 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52f-c1',
        prompt: 'that절의 역할은?',
        sentence: 'That he passed the test surprised me.',
        options: ['목적어', '주어', '부사', '형용사'],
        correctIndex: 1,
        explanation: 'that절 전체가 surprised의 앞에서 문장 주어 역할을 합니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-c2',
        prompt: 'that절의 역할은?',
        sentence: 'The problem is that we have no time.',
        options: ['보어', '목적어', '주어', '전치사구'],
        correctIndex: 0,
        explanation: 'The problem의 내용을 설명하는 보어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 목적어 that은 자주 생략될 수 있다',
    paragraphs: [
      '<<I think that she is right.>>  /  <<I think she is right.>>  →  목적어 명사절을 이끄는 that은 일상적인 문장에서 자주 생략됩니다.',
      '‘that은 항상 생략할 수 있다’고 외우면 안 됩니다. 문장의 주어 역할을 하는 that절처럼 that이 구조의 시작을 분명히 보여 주는 경우에는 보통 생략하지 않습니다.',
      '<<That he lied surprised me.>>  →  주어 that절에서는 that을 유지하는 것이 기본입니다.',
      '한 줄 정리 : 목적어 명사절의 that은 자주 생략되지만, 모든 that을 기계적으로 지울 수 있는 것은 아닙니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52f-c3',
        prompt: '목적어 명사절의 that이 자연스럽게 생략된 문장은?',
        sentence: 'think / that',
        options: [
          'I think she is right.',
          'He lied surprised me.',
          'The fact he was late surprised me.',
          'That is my bag.',
        ],
        correctIndex: 0,
        explanation: 'think 뒤 목적어 명사절의 that은 자주 생략됩니다. 동격 that을 뺀 The fact he was late surprised me.는 기본형이 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. that이라고 모두 같은 역할은 아니다',
    paragraphs: [
      'that은 영어에서 여러 역할로 쓰입니다. 모양이 같다고 모두 명사절 접속사라고 판단하면 안 됩니다.',
      '지시대명사: <<That is my bag.>>  →  대상을 직접 가리킴',
      '명사절 접속사: <<I know that he is honest.>>  →  뒤 절을 know의 목적어 내용으로 연결',
      '관계대명사: <<The book that I bought is interesting.>>  →  앞의 book을 뒤 절에서 설명합니다. 관계대명사 that은 뒤 단원에서 이어서 읽습니다.',
      '동격의 that: <<The fact that he was late surprised me.>>  →  fact / news / idea처럼 내용을 가리키는 명사 바로 뒤에 와서, 그 명사가 무엇을 뜻하는지를 절 전체가 풀어 줍니다.',
      '목적어 that절(<<I know that he was late.>>)은 앞 명사 없이 동사가 필요로 하는 ‘무엇을?’ 자리를 채웁니다. 반면 동격 that절은 앞 명사 fact를 빼면, 그 명사가 가리키던 내용을 풀어 주는 역할이 사라지거나 문장의 자리가 달라집니다. <<That he was late surprised me.>>가 되면 주어 that절이지, 더 이상 fact의 동격이 아닙니다.',
      '이 자리의 that은 목적어 that과 달리 자주 빼지 않는 것이 기본입니다. <<The fact he was late surprised me.>>처럼 that을 뺀 형태를 동격의 기본형으로 두지는 않습니다.',
      '<<I know that he is honest.>>  →  that절 전체를 빼면 know의 ‘무엇을?’ 자리가 비어 있습니다. → 목적어 명사절',
      '한 줄 정리 : 같은 that이라도 문장에서 무엇을 연결하는지에 따라 역할이 달라지며, 동격 that은 앞 명사의 내용을 풀어 주고 기본적으로 생략하지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52f-d1',
        prompt: 'That은?',
        sentence: 'That is my bag.',
        options: ['명사절 접속사', '지시대명사', '관계대명사', '동격의 that'],
        correctIndex: 1,
        explanation: '대상을 직접 가리키는 지시대명사입니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-d2',
        prompt: 'that은?',
        sentence: 'The book that I bought is interesting.',
        options: ['명사절 접속사', '지시대명사', '관계대명사', '부사절 접속사'],
        correctIndex: 2,
        explanation: '앞의 book을 뒤 절에서 설명하는 관계대명사입니다.',
      ),
      GrammarMcProblem(
        id: 'd52f-d3',
        prompt: 'that은?',
        sentence: 'The fact that he was late surprised me.',
        options: ['동격의 that', '조건접속사', '지시대명사', '전치사'],
        correctIndex: 0,
        explanation: '뒤 절이 fact의 구체적인 내용을 풀어 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '명사절 접속사 that은 주어와 동사를 가진 하나의 내용을 통째로 명사처럼 사용합니다.',
      '특히 동사가 필요로 하는 목적어 자리를 that절 전체가 채우는 경우가 매우 중요합니다.',
      '같은 that이라도 지시대명사·관계대명사·동격의 that과 역할이 다르므로, 문장에서 하는 일을 보고 판단합니다.',
      '다음 단원 명사절접속사2에서는 whether / if가 ‘~인지’를 명사 자리에 넣는 구조를 읽습니다.',
    ],
  ),
];
