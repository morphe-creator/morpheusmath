import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계부사1 · 원리
/// 원고: Downloads/64_관계부사1_개정최종본.docx
/// 맵 unitIndex 66 · IDs: E-GR-D-52O-T/P
/// Word 헤더 앱 맵 64 · E-GR-B-47 는 쓰지 않음.

const grammarRelAdv1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52O-T',
    unitIndex: 66,
    kind: GrammarNodeKind.theory,
    titleKo: '66 관계부사1',
    subtitleKo: '관계부사의 원리 · 선행사가 장소·시간·이유의 관계 속에 있었다면?',
    goalKo:
        '관계대명사는 선행사를 관계절 안의 명사 자리와 연결하고, '
        '관계부사는 선행사가 포함되어 있던 장소·시간·이유 같은 부사적 관계와 연결함을 이해합니다. '
        '선행사를 관계절 안에 다시 넣어 원래 역할을 확인한 뒤 where / when / why를 고릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52O-P',
    unitIndex: 66,
    kind: GrammarNodeKind.practice,
    titleKo: '66 연습문제',
    subtitleKo: '명사 자리인가, 장소·시간·이유 관계인가',
    goalKo: '선행사를 관계절 안에 복원한 뒤 관계대명사와 관계부사를 가려 문장을 세웁니다.',
  ),
];

const d52oGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '관계부사',
    definition: '선행사가 포함되어 있던 장소·시간·이유 같은 부사적 관계를 관계절과 연결합니다. where / when / why.',
  ),
  GrammarGlossaryEntry(
    term: 'where',
    definition: '선행사가 들어 있던 장소 관계를 연결합니다. in/at/to the house → where.',
  ),
  GrammarGlossaryEntry(
    term: 'when',
    definition: '선행사가 들어 있던 시간 관계를 연결합니다. on that day → when.',
  ),
  GrammarGlossaryEntry(
    term: 'why',
    definition: '선행사 reason이 들어 있던 이유 관계를 연결합니다. for that reason → why.',
  ),
  GrammarGlossaryEntry(
    term: '전치사 + 관계대명사',
    definition: 'in which / on which / for which처럼 전치사와 관계대명사를 함께 둔 형태. 관계부사의 출발점입니다.',
  ),
];

final d52oTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '관계대명사는 선행사를 관계절 안의 명사 자리와 연결하고, 관계부사는 선행사가 포함되어 있던 장소·시간·이유 등의 부사적 관계와 연결한다는 차이를 이해합니다.',
      '선행사의 뜻만 보고 고르지 않고, 선행사를 관계절 안에 다시 넣어 원래 어떤 역할을 했는지 확인합니다.',
      'the house which I live in, the house in which I live, the house where I live가 같은 기본 관계에서 만들어지는 표현임을 이해합니다.',
      '영어에서는 전치사를 관계절 뒤에 남길 수도 있고 관계대명사 앞으로 함께 가져올 수도 있음을 이해합니다.',
      'where / when / why를 단순한 뜻 암기가 아니라 원래의 전치사 관계에서 이해합니다.',
      '같은 place, day, reason이라도 관계절 안의 역할에 따라 관계대명사와 관계부사가 달라질 수 있고, 모든 전치사 + 관계대명사가 관계부사 하나로 바뀌는 것은 아님을 이해합니다.',
      '한 줄 정리 : 관계대명사는 선행사를 관계절 안의 명사 자리와 연결하고, 관계부사는 선행사가 포함되어 있던 장소·시간·이유 같은 부사적 관계와 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<I bought the house.>>  →  I → bought → the house. the house는 bought의 목적어입니다.',
      '<<I live in the house.>>  →  I → live → in the house. in the house 전체가 장소 정보를 만듭니다.',
      '두 문장 모두 the house가 있지만 관계절 안에서 맡는 역할은 다릅니다.',
      '<<The house that I bought is old.>>  →  관계절: I bought ___ → 선행사 자체가 목적어 자리와 연결.',
      '<<The house where I live is old.>>  →  원래 관계: I live in the house → where가 장소 관계를 연결.',
      '한 줄 정리 : 관계부사를 이해하려면 선행사의 뜻보다, 선행사가 관계절 안에서 원래 어떤 관계에 있었는지를 먼저 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 전치사 뒤의 명사도 연결할 수 있다',
    paragraphs: [
      '<<I live in the house.>>  →  the house는 live의 직접 목적어가 아니라 전치사 in 뒤의 명사입니다.',
      '<<The house which I live in is old.>>  →  관계절: I live in ___ → which가 전치사 in의 목적어 자리와 연결됩니다.',
      'I bought the house. → which I bought ___    ·    I live in the house. → which I live in ___',
      '영어에서는 전치사를 관계절 뒤에 남겨 두고 관계대명사와 연결할 수 있습니다. <<The person who I talked to was kind.>> 는 틀린 문장이 아닙니다.',
      '같은 관계를 전치사와 함께 앞으로 둘 수도 있습니다. the house which I live in ↔ the house in which I live. 사람 선행사에서 전치사를 앞으로 둘 때에는 목적격 whom이 쓰이는 것이 기본입니다. to whom I talked.',
      '한 줄 정리 : 관계대명사는 동사의 목적어뿐 아니라 전치사 뒤에 있던 명사 자리와도 연결될 수 있고, 전치사는 뒤에 남을 수도 앞으로 올 수도 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 장소 관계를 하나의 관계어로 나타내면 where',
    paragraphs: [
      '<<The house in which I live is old.>>  →  in which가 in the house라는 장소 관계를 이어받습니다.',
      '<<The house where I live is old.>>  →  where가 같은 장소 관계를 하나의 관계어로 연결합니다.',
      'in the house → in which → where. where는 단순히 which의 다른 모양이 아닙니다. which는 명사 자리와 연결되고, where는 선행사가 포함되어 있던 장소 관계를 연결합니다.',
      '<<The house that I bought is old.>>  →  I bought the house. 선행사 자체가 목적어.',
      '<<The house where I live is old.>>  →  I live in the house. 전치사 + 선행사가 장소 관계.',
      '같은 house라도 관계절 안에서의 원래 역할이 다르면 관계대명사와 관계부사가 달라집니다.',
      '한 줄 정리 : where는 선행사가 포함되어 있던 장소 관계를 관계절과 연결합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52o-a1',
        prompt: 'The house where I live is old.의 원래 관계로 가장 알맞은 것은?',
        sentence: 'The house where I live is old.',
        options: [
          'I live the house.',
          'I live in the house.',
          'The house lives me.',
          'I bought the house.',
        ],
        correctIndex: 1,
        explanation: 'in the house가 장소 관계를 만들고, 이 관계가 where로 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-a2',
        prompt: 'the place의 원래 역할은?',
        sentence: 'The place which I visited was beautiful.',
        options: [
          'visited의 목적어',
          '장소를 나타내는 전치사구 전체',
          'visited의 주어',
          '시간 표현',
        ],
        correctIndex: 0,
        explanation: 'I visited the place에서 the place가 visited의 직접 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-a3',
        prompt: 'the day when I met her의 기본 관계로 가장 알맞은 것은?',
        sentence: 'the day when I met her',
        options: [
          'The day met her.',
          'I met the day.',
          'I met her on that day.',
          'She met the day.',
        ],
        correctIndex: 2,
        explanation: 'on that day가 시간 관계를 나타내므로 when으로 연결할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 장소 명사라고 항상 where는 아니다',
    paragraphs: [
      '학교 문법에서는 관계대명사 뒤는 불완전하고 관계부사 뒤는 완전하다고 자주 정리합니다. 하지만 이것은 원리의 결과입니다.',
      'the book that I bought → I bought ___ . 목적어 자리가 선행사와 연결되어 있습니다.',
      'the house where I live → I live라는 주어·동사 구조가 성립하고 where가 장소 관계를 덧붙입니다.',
      '“완전한 문장이면 무조건 관계부사”라고 판단하기보다 선행사를 원래 문장에 복원하여 어떤 관계였는지를 확인해야 합니다.',
      '<<This is the place which I visited.>>  →  I visited the place. 목적어 → 관계대명사.',
      '<<This is the place where I stayed.>>  →  I stayed at the place. 장소 관계 → 관계부사.',
      '한 줄 정리 : 선행사의 뜻이 장소라고 where를 고르는 것이 아니라, 관계절 안에서 장소 관계를 만들고 있었는지를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52o-b1',
        prompt: 'This is the place ___ I visited.에 가장 알맞은 것은?',
        sentence: 'This is the place ___ I visited.',
        options: ['where', 'which', 'when', 'why'],
        correctIndex: 1,
        explanation: 'I visited the place에서 선행사 place가 visited의 목적어이므로 which가 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-b2',
        prompt: 'This is the place ___ I stayed.에 가장 알맞은 것은?',
        sentence: 'This is the place ___ I stayed.',
        options: ['where', 'which만 가능', 'when', 'why'],
        correctIndex: 0,
        explanation: 'I stayed at the place처럼 선행사가 장소 관계 안에 있으므로 where가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-b3',
        prompt: 'the place which I visited / the place where I stayed의 차이는?',
        sentence: 'which I visited / where I stayed',
        options: [
          'place는 첫 표현에서만 장소를 뜻하고 둘째에서는 전혀 다른 대상을 가리킨다',
          'visited와 stayed는 서로 시제가 달라서 두 표현의 뜻도 달라진다',
          '첫 표현에서는 place가 목적어이고, 둘째 표현에서는 장소 관계 속에 있다',
          'which와 where는 절 안 역할이 달라도 언제나 서로 바꾸어 쓸 수 있다',
        ],
        correctIndex: 2,
        explanation: '선행사의 뜻이 아니라 관계절 안의 원래 역할이 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 시간 when · 이유 why · 세 표현의 연결',
    paragraphs: [
      '<<I met her on that day.>>  →  on that day가 시간 관계입니다.',
      'That was the day on which I met her. ↔ That was the day when I met her.  on that day → on which → when.',
      '<<I remember the day that changed my life.>>  →  The day changed my life. 주어 → 관계대명사.',
      '<<I remember the day when I met her.>>  →  I met her on that day. 시간 관계 → 관계부사.',
      '<<He left for that reason.>>  →  for that reason이 이유 관계입니다. I know the reason for which he left. ↔ I know the reason why he left.',
      'the house which I live in / the house in which I live / the house where I live는 모두 I live in the house에서 출발합니다.',
      '한 줄 정리 : when은 시간 관계, why는 이유 관계를 연결하고, which I live in · in which I live · where I live는 같은 기본 관계입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52o-c1',
        prompt: '같은 기본 관계에서 나온 표현끼리 묶인 것은?',
        sentence: 'I live in the house.',
        options: [
          'the house which I live in / the house in which I live / the house where I live',
          'the house which I bought / the house where I bought / the house when I bought',
          'the day that changed my life / the day where I changed my life',
          'the reason which called me / the reason when I called',
        ],
        correctIndex: 0,
        explanation: '세 표현은 모두 I live in the house에서 출발합니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-c2',
        prompt: 'the house in which I live에서 in which의 출발 관계는?',
        sentence: 'the house in which I live',
        options: ['in the house', 'I live the house', 'the house lives', 'which lives in'],
        correctIndex: 0,
        explanation: 'in which는 원래 in the house의 관계에서 만들어집니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-c3',
        prompt: 'the day when I met her에서 when이 연결하는 것은?',
        sentence: 'the day when I met her',
        options: ['사람 관계', '시간 관계', '목적어 자리', '소유 관계'],
        correctIndex: 1,
        explanation: 'when은 on that day와 같은 시간 관계를 연결합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 모든 전치사 + 관계대명사가 관계부사는 아니다',
    paragraphs: [
      'the book that I bought에서 관계절 안에는 bought의 목적어 자리가 필요합니다.',
      'the house where I live에서 I live는 주어와 동사의 기본 구조가 성립하고 where가 장소 관계를 연결합니다. 완전·불완전은 보조 단서이고, 선행사의 원래 역할이 더 중요한 기준입니다.',
      '<<He opened the box with the tool.>>  →  with the tool은 도구·수단 관계입니다.',
      'the tool with which he opened the box는 가능하지만, 이 with which를 대신하는 일반적인 관계부사 하나가 있는 것은 아닙니다.',
      'where를 무조건 in which라고 외우면 안 됩니다. 장소 관계의 전치사는 in, at, to처럼 문맥에 따라 달라질 수 있습니다.',
      '한 줄 정리 : 전치사 + 관계대명사 가운데 대응하는 관계부사가 있는 경우에 where·when·why로 나타낼 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52o-d1',
        prompt: 'the book that I bought에서 관계절 안에 필요한 명사 자리는?',
        sentence: 'the book that I bought',
        options: ['bought의 목적어', 'bought의 주어', '시간 표현', '이유 표현'],
        correctIndex: 0,
        explanation: 'I bought ___에서 bought의 목적어 자리가 선행사와 연결됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-d2',
        prompt: 'the house where I live에서 I live에 대한 설명으로 알맞은 것은?',
        sentence: 'the house where I live',
        options: [
          'I live는 그 자체로는 아직 불완전해서 직접 목적어가 반드시 필요하다',
          '주어와 동사의 기본 구조가 성립하고 where가 장소 관계를 연결한다',
          'house가 live의 직접 목적어가 되어 관계절 안으로 들어간다',
          'where는 live의 주어이고 I는 그 주어를 반복한 말이다',
        ],
        correctIndex: 1,
        explanation: 'I live는 주어·동사가 성립하고 where가 장소 관계를 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52o-d3',
        prompt: '다음 설명으로 가장 정확한 것은?',
        sentence: '관계대명사 / 관계부사',
        options: [
          '관계사 뒤의 절이 완전하기만 하면 원래 역할은 묻지 않고 무조건 관계부사이다',
          '관계대명사 뒤에는 항상 동사가 없고 명사 자리만 남는다',
          '완전·불완전은 보조 단서이고, 선행사의 원래 역할이 더 중요한 기준이다',
          'place가 앞에 있으면 절의 역할과 상관없이 항상 where가 온다',
        ],
        correctIndex: 2,
        explanation: '최종 기준은 선행사를 관계절 안에 복원했을 때의 원래 역할입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 큰 그림과 판단 순서',
    paragraphs: [
      'The place that became famous → The place became famous. 주어 → 관계대명사.',
      'The place which I visited → I visited the place. 목적어 → 관계대명사.',
      'The place which I stayed at / The place at which I stayed / The place where I stayed → I stayed at the place. 장소 관계.',
      '출발 질문은 같습니다. “선행사를 관계절 안에 다시 넣으면 어디에 들어갈까?”',
      '① 선행사를 찾는다 ② 관계절 안에 다시 넣는다 ③ 주어·목적어면 관계대명사 ④ 전치사 뒤 명사였다면 전치사를 확인한다 ⑤ 장소·시간·이유 관계인지 본다 ⑥ where / when / why 가능성을 생각한다 ⑦ 전치사 + 관계대명사와 비교한다 ⑧ place·day·reason이라는 이유만으로 고르지 않는다 ⑨ “뒤가 완전하다”는 결과만 보지 않는다.',
      '한 줄 정리 : 선행사 → 관계절 안에 복원 → 명사 자리인지 전치사를 포함한 부사적 관계인지 확인 → 관계대명사 또는 관계부사.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'd52o-e1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '장소를 뜻하는 선행사 뒤에는 항상 where를 사용한다.',
        correctIsO: false,
        explanation: '목적어나 주어이면 관계대명사를 쓸 수 있습니다. the place which I visited.',
      ),
      GrammarMcProblem.ox(
        id: 'd52o-e2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '관계절의 맨 뒤에 전치사가 남아 있으면 틀린 문장이다.',
        correctIsO: false,
        explanation: '전치사를 관계절 뒤에 남기는 구조는 자연스럽습니다. the person who I talked to.',
      ),
      GrammarMcProblem.ox(
        id: 'd52o-e3',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'the person who I talked to는 자연스러운 영어 표현이 될 수 있다.',
        correctIsO: true,
        explanation: 'I talked to the person에서 만들어진 자연스러운 관계절입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52o-e4',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '모든 전치사 + which는 관계부사 한 단어로 바꿀 수 있다.',
        correctIsO: false,
        explanation: 'the tool with which he opened the box처럼 일반적인 관계부사 하나가 없는 관계도 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52o-e5',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '관계대명사와 관계부사를 구분할 때 가장 중요한 것은 선행사의 뜻보다 관계절 안의 원래 역할이다.',
        correctIsO: true,
        explanation: '선행사를 관계절 안에 복원했을 때의 원래 역할이 기준입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '관계대명사는 선행사를 관계절 안의 명사 자리와 연결합니다. 선행사가 원래 전치사와 함께 장소·시간·이유 같은 부사적 관계를 만들고 있었다면 전치사 + 관계대명사로 연결할 수 있고, 영어에 대응하는 관계부사가 있는 경우에는 where·when·why 같은 관계부사로 그 관계를 나타낼 수 있습니다.',
      '따라서 관계대명사와 관계부사를 구분할 때는 선행사의 뜻을 먼저 외우지 말고, 선행사를 관계절 안에 다시 넣어 원래 어떤 역할을 하고 있었는지 확인합니다.',
    ],
  ),
];
