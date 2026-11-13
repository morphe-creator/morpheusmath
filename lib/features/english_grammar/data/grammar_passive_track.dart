import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-13 수동태1 · 같은 사건을 대상 쪽에서 바라보기
/// B-14 수동태2 · be + p.p. 뒤 전치사 표현
/// 원고: Downloads/25_수동태1_내용정리_감정동사추가_개정최종본.docx
///      Downloads/26_수동태2_내용정리_최종본.docx
/// 시제별 수동·부정·의문·조동사+수동은 뒤에서 잇는다.

const b13Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '능동태',
    definition: '행동하는 쪽에서 시작해 같은 사건을 말하는 문장입니다. Mina opened the door.',
  ),
  GrammarGlossaryEntry(
    term: '수동태',
    definition: '동사의 대상을 주어로 삼아, 그 대상 쪽에서 같은 사건을 바라보는 문장입니다. The door was opened.',
  ),
  GrammarGlossaryEntry(
    term: 'be + 과거분사',
    definition: '수동태의 기본 동사 덩어리. is opened, was opened. 과거분사 하나만 보고 시제를 판단하지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: '행위자',
    definition: '그 일을 한 사람. 필요할 때 by + 명사로 붙이고, 모르거나 중요하지 않으면 생략할 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: '감정동사',
    definition:
        '감정을 일으키는 관계입니다. interest/surprise/excite/bore/disappoint. '
        '느끼는 사람을 주어로 말할 때 be + p.p. (interested in, surprised at)',
  ),
];

const b14Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '전치사의 관계',
    definition: 'by는 행위자, with는 채움·도구, at은 향한 대상, in은 분야, for는 이유, as는 역할, to는 상대, of/from은 재료, about은 주제입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'known for / as / to',
    definition: 'for=특징·이유, as=이름·역할, to=알려진 상대입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'made of / made from',
    definition: 'of는 재료 모습이 비교적 남는 경우, from은 원료가 크게 변하는 경우가 많음. 절대 공식은 아닙니다.',
  ),
];

// ── B-13 수동태1 ──────────────────────────────────────────

const b13Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '능동문과 수동문이 같은 핵심 사건을 서로 다른 출발점에서 말하는 방법임을 이해합니다.',
      '능동문의 목적어가 수동문의 주어가 되는 자리 관계를 이해합니다.',
      '수동태를 사용해도 사건 자체가 완전히 달라지는 것이 아니라, 무엇을 주어로 삼고 어떤 정보를 먼저 보여 주는지가 달라진다는 점을 이해합니다.',
      '행위자를 모르거나 중요하지 않을 때, 이미 분명할 때, 또는 대상에 생긴 일을 중심으로 이어 말하고 싶을 때 수동태를 쓰는 이유를 이해합니다.',
      '수동태의 기본 구조 be + 과거분사(p.p.)를 익힙니다. 자세한 시제 변화는 뒤에서 잇습니다.',
      'interest, surprise, excite, bore, disappoint 같은 감정동사가 능동에서는 감정을 일으키는 관계를 만들고, 감정을 느끼는 사람을 주어로 말할 때 be + p.p. 형태가 자주 쓰임을 이해합니다.',
      '행위자를 밝힐 필요가 있을 때 by + 행위자 정보를 더할 수 있음을 이해합니다.',
      '목적어가 없거나 동사의 쓰임상 자연스럽지 않은 문장은 기계적으로 수동태로 바꾸지 않음을 이해합니다.',
      '한 줄 정리 : 수동태는 같은 사건에서 동사의 대상을 주어로 삼아, 그 대상 쪽에서 사건을 바라보는 표현입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '수동태는 새로운 사건을 만드는 문법이 아닙니다. 같은 사건을 두고 “누가 했는가”에서 시작할 수도 있고, “무엇에 그런 일이 생겼는가”에서 시작할 수도 있습니다.',
      '<<Mina opened the door.>>  →  미나가 문을 열었다.\n'
          '→ Mina에서 시작해 행동과 대상을 말합니다.',
      '<<The door was opened by Mina.>>  →  그 문은 미나에 의해 열렸다.\n'
          '→ the door에서 시작해 그 대상에 일어난 일을 말합니다.',
      '두 문장의 핵심 사건은 같습니다. Mina가 문을 열었다는 사실은 바뀌지 않습니다. 다만 문장의 출발점과 앞에 내세우는 정보가 달라집니다.',
      '한 줄 정리 : 사건은 같고, 바라보는 출발점과 전달하는 정보의 중심이 달라집니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 같은 사건인데 시작하는 곳이 다릅니다',
    paragraphs: [
      '능동문은 행동하는 쪽에서 시작합니다. 수동문은 행동의 대상 쪽에서 시작합니다.',
      '<<Mina opened the door.>>  →  미나가 문을 열었다.  Mina를 먼저 이야기합니다.',
      '<<The door was opened by Mina.>>  →  그 문은 미나에 의해 열렸다.  the door를 먼저 이야기합니다.',
      '수동문에서 대상을 주어로 두었다고 해서 그 대상이 언제나 특별히 강하게 강조된다는 뜻은 아닙니다. 이야기의 주제를 이어 가거나, 행위자보다 대상의 정보가 더 자연스러운 경우에도 수동태를 씁니다.',
      '한 줄 정리 : 능동은 행동하는 쪽에서, 수동은 행동의 대상 쪽에서 같은 사건을 바라봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 목적어였던 대상이 주어가 됩니다',
    paragraphs: [
      '3형식에서 목적어는 동사가 필요로 하는 대상이나 내용을 채우는 자리였습니다. 수동태에서는 그 대상을 문장의 출발점인 주어로 옮길 수 있습니다.',
      '<<Mina opened the door.>>  →  Mina(S) + opened(V) + the door(O)',
      '<<The door was opened by Mina.>>  →  The door가 새로운 주어가 되고, was opened를 동사 덩어리로 읽습니다.',
      'the door는 이미 주어가 되었으므로 opened 뒤에 같은 목적어를 다시 쓰지 않습니다. by Mina는 목적어가 아니라, 누가 그 일을 했는지를 알려 주는 전치사구입니다.',
      '또한 능동문이 3형식이었다고 해서 수동문에도 “3형식”이라는 이름을 그대로 붙여 읽지 않습니다. 수동문에서는 새 주어와 동사 덩어리를 기준으로 핵심 자리를 다시 봅니다.',
      '한 줄 정리 : 능동문의 목적어가 수동문의 주어가 되고, 수동문은 새 주어를 기준으로 다시 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 사건은 같지만 전달되는 느낌은 완전히 같지 않습니다',
    paragraphs: [
      '<<Someone stole my bag.>>  →  누군가 내 가방을 훔쳤다.\n'
          '→ 누군가의 행동에서 시작합니다.',
      '<<My bag was stolen.>>  →  내 가방을 도둑맞았다.\n'
          '→ 누가 했는지보다 내 가방에 무슨 일이 생겼는지에서 시작합니다.',
      '두 문장은 같은 도난 사건을 가리킬 수 있습니다. 하지만 첫 문장은 행위자를 앞에 두고, 둘째 문장은 피해를 입은 대상을 앞에 둡니다. 따라서 “능동과 수동은 뜻이 완전히 같다”라고 외우는 것도 정확하지 않습니다.',
      '더 정확한 설명은 이렇습니다. 핵심 사건의 사실관계는 대체로 유지되지만, 무엇을 주어로 삼는지와 어떤 정보를 생략하거나 드러내는지에 따라 문장의 초점과 정보 구조가 달라집니다.',
      '한 줄 정리 : 같은 사건을 말해도, 무엇을 먼저 보여 주는지에 따라 전달되는 느낌은 달라질 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 왜 굳이 수동태를 사용할까요?',
    paragraphs: [
      '수동태는 단순히 시험에서 능동문을 뒤집기 위해 존재하는 형태가 아닙니다. 실제로는 다음과 같은 상황에서 자연스럽게 사용됩니다.',
      '① 누가 했는지 모를 때\n'
          '<<My bike was stolen.>>  →  내 자전거를 도둑맞았다.\n'
          '→ 누가 훔쳤는지 몰라도 자전거에 생긴 일을 말할 수 있습니다.',
      '② 누가 했는지가 중요하지 않을 때\n'
          '<<This room is cleaned every day.>>  →  이 방은 매일 청소됩니다.\n'
          '→ 청소하는 사람보다 이 방이 매일 관리된다는 사실이 중요합니다.',
      '③ 누가 했는지가 이미 분명할 때\n'
          '<<He was arrested.>>  →  그는 체포되었다.\n'
          '→ 문맥상 행위자를 굳이 밝혀야 하지 않는 상황이라면 대상에 생긴 일만 말할 수 있습니다.',
      '④ 지금 이야기하는 대상을 계속 이어 말하고 싶을 때\n'
          '<<This bridge is very old. It was built in 1920.>>  →  이 다리는 매우 오래되었습니다. 1920년에 지어졌습니다.\n'
          '→ 첫 문장부터 bridge를 이야기하고 있으므로 다음 문장도 같은 대상을 주어로 이어 갈 수 있습니다.',
      '한 줄 정리 : 행위자를 모름 · 중요하지 않음 · 이미 분명함 · 대상을 계속 주제로 이어 감 — 이런 상황에서 수동태가 자연스럽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 기본 모양은 be + 과거분사(p.p.)입니다',
    paragraphs: [
      '수동태의 가장 기본적인 표시는 be + 과거분사(p.p.)입니다. 이 단원에서는 먼저 이 덩어리를 알아보는 데 집중합니다. be의 구체적인 시제 변화와 더 긴 형태는 뒤에서 자세히 다룹니다.',
      '<<The door is opened every morning.>>  →  그 문은 매일 아침 열립니다.\n'
          '→ is + opened',
      '<<The door was opened yesterday.>>  →  그 문은 어제 열렸습니다.\n'
          '→ was + opened',
      'opened는 두 문장에서 모두 과거분사입니다. 과거분사라는 이름에 “과거”가 들어가지만, 과거분사 하나만 보고 문장의 시제를 판단하지 않습니다. 앞의 be 형태와 문장 전체의 시간 정보를 함께 봅니다.',
      '한 줄 정리 : 수동태의 기본 표시는 be + p.p.이며, 과거분사 하나만으로 문장의 시제를 판단하지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 주의 · 감정동사는 왜 be + p.p.로 자주 표현할까요?',
    paragraphs: [
      'interest, surprise, excite, bore, disappoint처럼 누군가에게 감정을 일으키는 동사는, 능동문에서 감정을 일으키는 쪽이 주어가 되고 그 감정을 느끼는 사람이 목적어가 됩니다.',
      '<<The movie interested me.>>  →  그 영화는 나에게 흥미를 일으켰다. The movie가 일으키는 쪽, me가 느끼는 쪽.',
      '감정을 느끼는 사람을 주어로 말하고 싶다면 관계의 방향이 바뀝니다. 이때 be + p.p.가 매우 자주 쓰입니다. <<I am interested in the movie.>>  →  나는 그 영화에 관심이 있다.',
      '<<The news surprised me.>> / <<I was surprised at the news.>>  한국어는 “나는 놀랐다”처럼 느껴져 I surprise, I interest로 쓰기 쉽습니다. 영어 감정동사는 “무엇이 누구에게 감정을 일으킨다”가 기본입니다.',
      '감정동사의 be + p.p.는 수동 관계에서 출발했지만, 실제 문장에서는 감정 상태를 나타내는 표현으로 굳어져 형용사처럼 쓰이는 경우도 많습니다. 사건을 말하는지 상태를 말하는지도 함께 봅니다.',
      '일으키는 쪽: <<The movie is interesting.>> / <<The game is exciting.>> / <<The lesson is boring.>>  느끼는 쪽: <<I am interested in the movie.>> / <<The children are excited about the game.>> / <<I am bored with the lesson.>>',
      '한 줄 정리 : 감정을 일으키는 쪽은 능동 관계를 만들고, 감정을 느끼는 사람을 주어로 말할 때는 be + p.p. 형태가 자주 사용됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. by + 행위자는 필요할 때만 붙입니다',
    paragraphs: [
      '<<The window was broken.>>  →  창문이 깨졌다.\n'
          '→ 누가 깼는지 말하지 않아도 문장은 성립합니다.',
      '<<The window was broken by Tom.>>  →  그 창문은 Tom에 의해 깨졌다.\n'
          '→ Tom이라는 행위자 정보가 필요할 때 by Tom을 더합니다.',
      '수동태라고 해서 by + 행위자를 반드시 써야 하는 것은 아닙니다. 오히려 행위자가 중요하지 않거나 알 수 없는 상황에서는 by구를 쓰지 않는 것이 자연스럽습니다.',
      '<<He helped me.>>  →  그가 나를 도왔다.\n'
          '<<I was helped by him.>>  →  나는 그의 도움을 받았다.\n'
          '→ me는 주어 자리에서 I가 되고, he는 by 뒤에서 him이 됩니다.',
      'by는 행위자를 나타내는 기본적인 전치사입니다. 다만 be + p.p. 뒤의 전치사가 언제나 행위자를 뜻하는 것은 아닙니다. 감정 p.p.처럼 특정 전치사와 자주 결합해 하나의 표현처럼 쓰이는 경우도 있습니다.',
      '한 줄 정리 : by구는 행위자 정보입니다. 필요할 때 더하고, 필요하지 않으면 생략할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 감정 p.p.와 자주 함께 쓰이는 전치사 표현',
    paragraphs: [
      '감정 p.p.는 특정 전치사와 자주 함께 쓰입니다. 이 전치사들은 by를 다른 전치사로 바꾸는 규칙이 아니라, 감정의 대상·원인·관련 범위를 연결하는 결합입니다.',
      '표현 전체를 하나의 덩어리로 익히되, 전치사 하나를 모든 감정동사에 똑같이 적용하지 않습니다. 같은 감정 p.p.도 문맥에 따라 둘 이상의 전치사와 결합할 수 있습니다.',
      '<<I am interested in science.>>  →  ~에 관심이 있다.  <<I was surprised at the news.>>  →  ~에 놀라다. (surprised by도 가능)',
      '<<She is excited about the trip.>>  →  ~에 신나다.  <<He is bored with the game.>>  →  ~에 지루해하다.',
      '<<I am pleased with the result.>> / <<She is satisfied with her work.>>  →  ~에 만족하다.  <<He was disappointed with the result.>>  →  ~에 실망하다.',
      '<<The child was frightened by the noise.>>  →  ~에 겁먹다. frightened of도 자주 씁니다.',
      '한 줄 정리 : 감정 p.p. 뒤의 전치사는 감정의 대상·원인·관련 범위를 연결하며, 표현마다 자주 쓰이는 결합이 다릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 모든 문장을 기계적으로 수동태로 바꾸지는 않습니다',
    paragraphs: [
      '먼저 주어로 옮길 대상이 있는지 확인합니다.',
      '<<The baby slept.>>  →  아기가 잤다.\n'
          '→ slept는 이 문장에서 목적어를 가지지 않습니다.',
      '<<The baby was slept.>>  →  위의 The baby slept.를 단순히 뒤집어 만든 문장으로는 사용할 수 없습니다. 의미와 동사 쓰임이 달라집니다.',
      '목적어가 보인다고 언제나 자연스러운 수동문이 되는 것도 아닙니다.',
      '<<I have a bike.>>  →  나는 자전거를 가지고 있다.',
      '<<A bike is had by me.>>  →  일반적인 “나는 자전거를 가지고 있다”라는 뜻으로는 매우 부자연스럽습니다.',
      '따라서 “목적어가 있으면 무조건 수동태로 바꾼다”가 아니라, ① 동사가 대상을 가지는지 ② 그 대상을 주어로 말하는 것이 실제 의미에서 자연스러운지를 함께 확인합니다.',
      '한 줄 정리 : 수동태는 변환 공식이 아니라 실제 문장의 의미와 동사의 쓰임을 보고 선택합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 능동 → 수동 변환은 원리를 이해한 뒤 사용합니다',
    paragraphs: [
      '<<Mina opened the door.>>  →  미나가 문을 열었다.',
      '① 목적어를 찾습니다. → the door',
      '② 그 대상을 주어 자리로 옮깁니다. → The door',
      '③ 수동태의 기본 동사 덩어리를 만듭니다. → was opened',
      '④ 행위자 정보가 필요하면 by + 행위자를 붙입니다. → by Mina',
      '<<The door was opened by Mina.>>  →  그 문은 미나에 의해 열렸다.',
      '이 순서는 문장을 이해하기 위한 도구입니다. 실제 영어에서는 항상 능동문을 먼저 만든 뒤 수동문으로 “변환”하는 것이 아니라, 처음부터 말하고 싶은 대상을 주어로 삼아 수동문을 만들 수도 있습니다.',
      '읽고 고르는 순서: ① 어떤 사건인가? ② 행동의 대상은 무엇인가? ③ 그 대상을 주어로 이야기하고 싶은가? ④ be + p.p. 덩어리는 무엇인가? ⑤ 행위자 정보가 필요하면 by구를 붙였는가?',
      '한 줄 정리 : 변환은 원리를 확인하는 연습입니다. 실제 사용에서는 무엇을 주어로 말할지 먼저 정할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 같은 사건과 관점',
    paragraphs: [
      '짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b13-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'Mina opened the door.와 The door was opened by Mina.는 서로 다른 사건을 말한다.',
        correctIsO: false,
        explanation: '두 문장은 같은 문 열기 사건을 다른 출발점에서 말합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b13-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '능동문과 수동문은 핵심 사건은 같을 수 있지만, 무엇을 주어로 삼는지는 달라질 수 있다.',
        correctIsO: true,
        explanation: '핵심 사건은 유지되지만 주어와 정보의 중심은 달라질 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b13-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'My bag was stolen.은 누가 훔쳤는지 반드시 밝혀야 완전한 문장이 된다.',
        correctIsO: false,
        explanation: '행위자를 모르거나 중요하지 않으면 by구 없이도 수동문이 성립합니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b13-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '수동태에서 대상을 주어로 삼는다고 언제나 그 대상을 강하게 강조한다는 뜻은 아니다.',
        correctIsO: true,
        explanation: '주어 선택은 이야기의 흐름과 정보 구조 때문일 수도 있으며, 언제나 강한 강조를 뜻하지는 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 왜 수동태를 쓰는지',
    paragraphs: [
      '행위자를 모름 · 중요하지 않음 · 대상을 이어 감.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b13-b1',
        prompt: '자전거가 사라졌지만 누가 훔쳤는지 모릅니다. 가장 자연스러운 문장은?',
        sentence: '행위자를 모름',
        options: [
          'Someone stole my bike yesterday, and I know who.',
          'My bike was stolen.',
          'My bike stole someone.',
          'My bike was stealing.',
        ],
        correctIndex: 1,
        explanation: '행위자를 몰라도 자전거에 생긴 일을 중심으로 말할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b13-b2',
        prompt: '다리에 관한 소개 글을 계속 이어 쓰고 있습니다. 가장 자연스러운 두 번째 문장은?',
        sentence: 'This bridge is very old. ________',
        options: [
          'Someone built it in 1920.',
          'It was built in 1920.',
          'It built in 1920.',
          'It was build in 1920.',
        ],
        correctIndex: 1,
        explanation: 'bridge에 관한 이야기를 계속 같은 주어 흐름으로 이어 갑니다.',
      ),
      GrammarMcProblem(
        id: 'b13-b3',
        prompt: 'This room is cleaned every day.에서 수동태가 자연스러운 가장 큰 이유는?',
        sentence: 'This room is cleaned every day.',
        options: [
          '청소하는 사람의 이름이 반드시 중요해서',
          '방의 관리 상태와 반복되는 일이 중심이어서',
          'room이 사람이어서',
          'every day가 있으면 항상 수동태여서',
        ],
        correctIndex: 1,
        explanation: '청소하는 사람보다 방에 반복적으로 이루어지는 관리가 중심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 자리 관계',
    paragraphs: [
      '목적어가 새 주어가 되고, by구는 전치사구입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b13-c1',
        prompt: 'The chef made the soup.에서 수동문의 주어로 옮길 대상은?',
        sentence: 'The chef made the soup.',
        options: ['The chef', 'made', 'the soup', '없음'],
        correctIndex: 2,
        explanation: '능동문의 목적어가 수동문의 주어가 될 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b13-c2',
        prompt: 'The soup was made by the chef.에서 by the chef의 역할은?',
        sentence: 'The soup was made by the chef.',
        options: ['수동문의 주어', 'made의 목적어', '행위자를 알려 주는 전치사구', '시제 표시'],
        correctIndex: 2,
        explanation: 'by the chef는 누가 만들었는지 알려 주는 행위자 전치사구입니다.',
      ),
      GrammarMcProblem(
        id: 'b13-c3',
        prompt: 'He helped me. → I was helped by him.에서 형태 변화가 바르게 설명된 것은?',
        sentence: 'He helped me.',
        options: [
          'me → I, he → him',
          'me → my, he → his',
          'me → mine, he → he',
          '형태 변화가 없다',
        ],
        correctIndex: 0,
        explanation: '목적어 me는 주어 자리에서 I, 주어 he는 by 뒤에서 him이 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 기계적인 변환을 막습니다',
    paragraphs: [
      '목적어가 있으면 무조건 바꾸지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b13-d1',
        prompt: 'The baby slept.를 같은 의미의 수동문으로 바로 바꾸기 어려운 이유는?',
        sentence: 'The baby slept.',
        options: [
          'slept가 아직 오지 않은 미래 시제의 동사 형태이기 때문',
          '이 문장에서 slept가 주어로 옮길 목적어를 가지지 않아서',
          'baby가 단수 명사라서 수동문의 주어로 옮길 수 없어서',
          '수동태 문장에는 사람인 주어를 결코 쓸 수 없어서',
        ],
        correctIndex: 1,
        explanation: 'slept는 이 문장에서 목적어를 취하지 않으므로 주어로 옮길 대상이 없습니다.',
      ),
      GrammarMcProblem(
        id: 'b13-d2',
        prompt: 'I have a bike. → A bike is had by me.를 일반적인 소유 표현으로 권하지 않는 이유는?',
        sentence: 'I have a bike.',
        options: [
          'have라는 동사에는 주어 자리로 옮길 목적어가 하나도 없기 때문',
          '목적어가 있어도 동사의 쓰임상 수동태가 자연스럽지 않을 수 있어서',
          'bike라는 명사는 수동문에서 주어 자리에 결코 올 수 없기 때문',
          'by를 문장에 붙이는 방식 자체가 언제나 틀린 표현이기 때문',
        ],
        correctIndex: 1,
        explanation: '목적어가 있어도 모든 동사 쓰임이 자연스럽게 수동태가 되는 것은 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'b13-d3',
        prompt: '수동태를 고를 때 가장 먼저 생각해야 할 것은?',
        sentence: '판단 기준',
        options: [
          '목적어가 보이면 무조건 그 목적어를 주어 자리로 옮긴다',
          '같은 사건에서 대상을 주어로 말하는 것이 자연스러운지 본다',
          '수동태를 고르면 by 행위자 구를 반드시 함께 넣어야 한다',
          '과거분사만 보이면 그 문장을 모두 수동태로 바꾸어 버린다',
        ],
        correctIndex: 1,
        explanation: '변환 공식보다 먼저, 대상을 주어로 말하는 것이 실제 의미에서 자연스러운지를 판단합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 E · 감정동사의 관계',
    paragraphs: [
      '일으키는 쪽과 느끼는 쪽을 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b13-e1',
        prompt: '“나는 과학에 관심이 있다.”를 가장 자연스럽게 나타낸 문장은?',
        sentence: '나는 과학에 관심이 있다.',
        options: [
          'I interest in science.',
          'I am interested in science.',
          'I am interesting in science.',
          'Science is interested in me.',
        ],
        correctIndex: 1,
        explanation:
            'interest는 능동에서 “흥미를 일으키다” 관계를 만들기 때문에, 관심을 느끼는 I를 주어로 말할 때는 be interested in을 씁니다.',
      ),
      GrammarMcProblem(
        id: 'b13-e2',
        prompt: '두 문장의 관계로 알맞은 것은?',
        sentence: 'The news surprised me. / I was surprised at the news.',
        options: [
          '두 문장은 서로 관련 없는 뜻이다',
          '앞은 감정이 생기는 쪽, 뒤는 감정을 느끼는 쪽',
          'surprised는 항상 과거시제만 뜻한다',
          '둘째 문장에서 I가 news를 놀라게 한다',
        ],
        correctIndex: 1,
        explanation:
            '첫 문장은 news → surprise → me, 둘째 문장은 감정을 느끼는 I를 주어로 바꾸어 I was surprised at the news.라고 표현합니다.',
      ),
      GrammarMcProblem(
        id: 'b13-e3',
        prompt: '감정을 느끼는 사람을 주어로 한 표현은?',
        sentence: '',
        options: [
          'The long movie is very exciting.',
          'The long lesson is very boring.',
          'She is excited about the trip.',
          'The latest news is surprising.',
        ],
        correctIndex: 2,
        explanation: 'She가 신난 감정을 느끼는 쪽이므로 be excited about을 사용했습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b13-e4',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'be + 감정 p.p.는 언제나 한 번의 수동 사건만 나타내며, 감정 상태를 나타낼 수는 없다.',
        correctIsO: false,
        explanation: '감정 p.p.는 수동 관계에서 출발했지만 실제로는 감정 상태를 나타내는 표현으로 매우 자주 쓰입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '수동태는 같은 사건에서 동사의 대상을 주어로 삼고, 그 대상에 일어난 일을 be + p.p.로 말하는 표현입니다. 감정 p.p.처럼 be + p.p.가 감정 상태를 나타내는 표현으로 굳어진 경우도 있습니다.',
      '판단 질문 : “누가 했는가?”보다 “이 대상에 무슨 일이 생겼는가?”를 먼저 말하고 싶은가?',
      '다음 단원 예고 · 수동태2: be covered with, be known for처럼 전치사와 함께 굳어진 표현을 이미지로 읽습니다.',
    ],
  ),
];

const b13Practice = <GrammarMcProblem>[];

final b13PracticeBank = <GrammarPracticeItem>[
  gCompose('b13-c1', '이 방은 매일 청소됩니다.', ['This', 'room', 'is', 'cleaned', 'every', 'day'], '청소하는 사람보다 방의 관리가 중심입니다. by는 없어도 됩니다.', distractors: ['was', 'clean', 'are']),
  gCompose('b13-c2', '그 문은 어제 열렸습니다.', ['The', 'door', 'was', 'opened', 'yesterday'], 'was + opened. 행위자를 밝히지 않아도 됩니다.', distractors: ['is', 'opens', 'open']),
  gCompose('b13-c3', '그 편지는 Tom이 썼습니다.', ['The', 'letter', 'was', 'written', 'by', 'Tom'], '행위자가 필요하면 by Tom. wrote가 아니라 written입니다.', distractors: ['wrote', 'writes', 'him']),
  gCompose('b13-c4', '내 가방을 도둑맞았습니다.', ['My', 'bag', 'was', 'stolen'], '누가 훔쳤는지 몰라도 가방에 생긴 일을 말합니다.', distractors: ['stole', 'steal', 'is']),
  gCompose('b13-c5', '그 케이크는 Mina가 만들었습니다.', ['The', 'cake', 'was', 'made', 'by', 'Mina'], '케이크를 주어로, 행위자는 by Mina.', distractors: ['makes', 'make', 'cook']),
  gCompose('b13-c6', '그 창문은 어제 깨졌습니다.', ['The', 'window', 'was', 'broken', 'yesterday'], 'was + broken. by는 없어도 됩니다.', distractors: ['broke', 'breaks', 'is']),
  gCompose('b13-c7', '이 책은 많은 학생들이 읽습니다. (이 책을 주어로)', ['This', 'book', 'is', 'read', 'by', 'many', 'students'], '대상을 주어로 이어 말합니다.', distractors: ['reads', 'reading', 'them']),
  gCompose('b13-c8', '나는 그의 도움을 받았다.', ['I', 'was', 'helped', 'by', 'him'], 'me→I, he→him.', distractors: ['me', 'he', 'help']),
  gCompose('b13-c9', '그 집은 1990년에 지어졌습니다.', ['The', 'house', 'was', 'built', 'in', '1990'], '집을 주어로 이어 갑니다.', distractors: ['build', 'builds', 'is']),
  gCompose('b13-c10', '그 문제는 쉽게 해결됩니다.', ['The', 'problem', 'is', 'solved', 'easily'], '문제에 생긴 일을 중심으로.', distractors: ['solves', 'solve', 'was']),
  gCompose('b13-c11', '그 문은 미나에 의해 열렸다.', ['The', 'door', 'was', 'opened', 'by', 'Mina'], '같은 사건, 문에서 시작. 변환은 원리를 확인하는 연습입니다.', distractors: ['opens', 'open', 'someone']),
  gCompose('b13-c12', '수프가 요리사에 의해 만들어졌다.', ['The', 'soup', 'was', 'made', 'by', 'the', 'chef'], 'the soup가 새 주어, by the chef는 전치사구입니다.', distractors: ['makes', 'make', 'cook']),
  gCompose('b13-c13', '내 자전거를 도둑맞았다.', ['My', 'bike', 'was', 'stolen'], '행위자를 모름.', distractors: ['stole', 'steal', 'is']),
  gCompose('b13-c14', '그는 체포되었다.', ['He', 'was', 'arrested'], '누가 했는지는 이미 분명하거나 밝힐 필요가 없습니다.', distractors: ['is', 'arrest', 'were']),
  gCompose('b13-c15', '그 다리는 1920년에 지어졌습니다.', ['This', 'bridge', 'was', 'built', 'in', '1920'], '다리 이야기를 같은 주어로 이어 갑니다.', distractors: ['build', 'builds', 'is']),
  gCompose('b13-c16', '창문이 깨졌다.', ['The', 'window', 'was', 'broken'], '누가 깼는지 말하지 않아도 성립합니다.', distractors: ['broke', 'breaks', 'is']),
  gCompose('b13-c17', '그 창문은 Tom에 의해 깨졌다.', ['The', 'window', 'was', 'broken', 'by', 'Tom'], '행위자 정보가 필요할 때만 by.', distractors: ['broke', 'breaks', 'him']),
  gCompose('b13-c18', '그 문은 매일 아침 열립니다.', ['The', 'door', 'is', 'opened', 'every', 'morning'], 'is + opened. opened만 보고 과거라고 하지 않습니다.', distractors: ['was', 'open', 'opens']),
  gCompose('b13-c19', '숙제가 끝났다. (수동)', ['The', 'homework', 'was', 'finished'], '대상에 생긴 일.', distractors: ['finishes', 'finish', 'did']),
  gCompose('b13-c20', '그 노래가 불렸다.', ['The', 'song', 'was', 'sung'], 'was sang가 아니라 was sung.', distractors: ['sang', 'sings', 'sing']),
  gCompose('b13-c21', '문이 닫혔다.', ['The', 'door', 'was', 'closed'], '문을 주어로.', distractors: ['closes', 'close', 'is']),
  gCompose('b13-c22', '메시지가 전달되었다.', ['The', 'message', 'was', 'delivered'], '행위자 생략이 자연스럽습니다.', distractors: ['delivers', 'deliver', 'did']),
  gCompose('b13-c23', '나는 과학에 관심이 있다.', ['I', 'am', 'interested', 'in', 'science'], '관심을 느끼는 I가 주어입니다. I interest in이 아닙니다. interesting은 일으키는 쪽입니다.', distractors: ['interesting', 'interest', 'interests']),
  gCompose('b13-c24', '나는 그 소식에 놀랐다.', ['I', 'was', 'surprised', 'at', 'the', 'news'], '느끼는 쪽 I가 주어입니다. The news surprised me와 방향이 다릅니다. surprising이 아닙니다.', distractors: ['surprising', 'surprise', 'surprises']),
  gCompose('b13-c25', '그녀는 여행 생각에 신이 나 있다.', ['She', 'is', 'excited', 'about', 'the', 'trip'], 'She가 감정을 느끼는 쪽입니다. exciting은 일으키는 쪽입니다.', distractors: ['exciting', 'excite', 'excites']),
  gCompose('b13-c26', '그는 그 게임이 지루하다.', ['He', 'is', 'bored', 'with', 'the', 'game'], '느끼는 쪽 He가 주어입니다. boring은 수업·게임이 일으키는 쪽입니다.', distractors: ['boring', 'bore', 'bores']),
  gCompose('b13-c27', '나는 그 결과에 만족한다.', ['I', 'am', 'pleased', 'with', 'the', 'result'], '감정 p.p. + with입니다. pleasing이 아닙니다.', distractors: ['pleasing', 'please', 'pleases']),
  gCompose('b13-c28', '그 영화는 나에게 흥미를 일으켰다.', ['The', 'movie', 'interested', 'me'], '능동입니다. The movie가 일으키는 쪽, me가 느끼는 쪽입니다. I am interested와 방향을 가릅니다.', distractors: ['interesting', 'interests', 'am']),
  gCompose('b13-c29', '그는 그 결과에 실망했다.', ['He', 'was', 'disappointed', 'with', 'the', 'result'], '느끼는 쪽이 주어입니다. disappointing은 일으키는 쪽입니다.', distractors: ['disappointing', 'disappoint', 'disappoints']),
  gCompose('b13-c30', '그 아이는 그 소리에 겁을 먹었다.', ['The', 'child', 'was', 'frightened', 'by', 'the', 'noise'], '느끼는 쪽이 주어입니다. frightening은 일으키는 쪽입니다.', distractors: ['frightening', 'frighten', 'frightens']),
];

// ── B-14 수동태2 ──────────────────────────────────────────

const b14Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '수동태1에서 배운 be + 과거분사 뒤에 전치사가 붙을 때, 전치사가 어떤 관계와 이미지를 더하는지 이해합니다.',
      'be surprised at, be interested in, be covered with처럼 자주 쓰이는 표현을 한국어 뜻만 외우지 않고 전치사의 기본 이미지와 연결해 읽습니다.',
      'by는 행위자를 나타내는 기본 전치사이지만, with / at / in / for / as / to / of / from / about 등은 서로 다른 관계를 만든다는 점을 이해합니다.',
      '같은 과거분사라도 뒤의 전치사가 달라지면 의미가 달라질 수 있음을 확인합니다. known for / known as / known to처럼 대비해서 읽습니다.',
      'be made of / be made from처럼 한국어로 비슷하게 번역되어도 재료가 보존되는지, 원료가 변하는지에 따라 이미지가 달라질 수 있음을 이해합니다.',
      '일부 표현은 원래 수동태 구조에서 출발했지만 실제 문장에서는 상태나 감정을 나타내는 굳어진 표현처럼 자주 쓰인다는 점을 가볍게 이해합니다.',
      '한 줄 정리 : 수동태2에서는 be + p.p. 뒤의 전치사를 외우는 것이 아니라, 전치사가 어떤 관계를 이어 주는지 이미지로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '수동태1에서는 The door was opened by Mina.처럼 by가 “누가 했는가”를 알려 준다는 것을 배웠습니다. 하지만 영어의 be + 과거분사 표현은 by만 쓰는 것이 아닙니다.',
      '<<The room was filled with smoke.>>  →  그 방은 연기로 가득 찼다.\n'
          '→ with smoke는 행위자가 아니라 방을 채우고 있는 내용물을 보여 줍니다.',
      '<<She was surprised at the news.>>  →  그녀는 그 소식에 놀랐다.\n'
          '→ at the news는 놀람이 향한 대상·지점을 보여 줍니다.',
      '<<He is interested in science.>>  →  그는 과학에 관심이 있다.\n'
          '→ in science는 관심이 들어가 있는 분야를 보여 줍니다.',
      '모양은 모두 be + p.p. + 전치사처럼 보이지만, 전치사가 만드는 관계는 서로 다릅니다. 그래서 “수동태 뒤에는 by”라고 외우면 안 됩니다.',
      '한 줄 정리 : 같은 be + p.p. 모양이어도 뒤의 전치사는 행위자·내용물·대상·분야·이유·역할 등 서로 다른 관계를 만듭니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 먼저 by와 다른 전치사를 가릅니다',
    paragraphs: [
      '<<The bread was cut by Mina with a knife.>>  →  그 빵은 미나가 칼로 잘랐다.\n'
          '→ by Mina = 일을 한 사람 / with a knife = 사용한 도구',
      'by는 수동태에서 행위자를 나타낼 때 가장 대표적으로 쓰입니다. 그러나 with, at, in 같은 전치사는 행위자가 아니라 다른 관계를 연결합니다.',
      'by — 행위자 · 누가 했는가 — written by Tom',
      'with — 함께 있음 · 채움 · 도구 — filled with water',
      'at — 대상·지점으로 향함 — surprised at the news',
      'in — 범위·분야 안에 들어감 — interested in science',
      'for — 이유·근거·특징 — known for its food',
      'as — 역할·자격·이름 — known as a singer',
      'to — 관계가 닿는 상대 — known to everyone',
      'of / from — 재료·출처 관계 — made of wood / made from milk',
      'about — 생각·감정의 주제 — worried about the test',
      '한 줄 정리 : 전치사를 고를 때 “한국어로 무엇이라고 번역하지?”보다 “뒤의 명사와 어떤 관계인가?”를 먼저 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. with — 함께 붙어 있거나 채워진 이미지',
    paragraphs: [
      'with의 기본 이미지는 “함께 있음”입니다. 덮이거나, 채워지거나, 가득한 상태를 나타내는 표현에서 매우 자주 만납니다.',
      '<<The ground was covered with snow.>>  →  땅은 눈으로 덮여 있었다.',
      '<<The bottle was filled with water.>>  →  그 병은 물로 가득 차 있었다.',
      '<<The street was crowded with people.>>  →  그 거리는 사람들로 붐볐다.',
      '<<I am satisfied with the result.>>  →  나는 그 결과에 만족한다.',
      '<<She was pleased with the gift.>>  →  그녀는 그 선물에 기뻐했다.',
      '앞의 세 표현은 “대상과 무엇이 함께 붙어 있거나 가득한 이미지”가 비교적 잘 보입니다. satisfied with, pleased with처럼 뜻이 굳어진 표현은 예문과 함께 한 덩어리로 익힙니다.',
      '한 줄 정리 : covered with · filled with · crowded with · satisfied with · pleased with',
    ],
  ),
  GrammarTheoryPage(
    title: '3. at — 감정이나 반응이 한 대상에 닿는 이미지',
    paragraphs: [
      'at은 한 지점이나 대상을 콕 집어 향하는 이미지가 있습니다. 놀람·충격처럼 어떤 대상에 대한 즉각적인 반응을 나타내는 표현에서 자주 만납니다.',
      '<<She was surprised at the news.>>  →  그녀는 그 소식에 놀랐다.',
      '<<We were amazed at the view.>>  →  우리는 그 경치에 감탄했다.',
      '<<He was shocked at the result.>>  →  그는 그 결과에 충격을 받았다.',
      '실제 영어에서는 surprised by, shocked by처럼 원인·유발한 것을 by로 표현하는 경우도 있습니다. 이 단원에서는 시험과 기본 학습에서 자주 만나는 대표 결합을 중심으로 익히되, 하나의 전치사만 절대적으로 가능하다고 외우지는 않습니다.',
      '한 줄 정리 : at은 감정·반응이 향하는 대상이나 지점을 보여 주는 경우가 많습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. in — 어떤 분야·상황 안에 들어가 있는 이미지',
    paragraphs: [
      'in은 “안에 있음”이라는 이미지에서 출발합니다. 관심·몰입·참여처럼 마음이나 활동이 어떤 분야 안에 들어가 있는 표현과 잘 어울립니다.',
      '<<He is interested in science.>>  →  그는 과학에 관심이 있다.',
      '<<She was absorbed in the book.>>  →  그녀는 그 책에 푹 빠져 있었다.',
      '<<Many students are involved in the project.>>  →  많은 학생들이 그 프로젝트에 참여하고 있다.',
      'interested, absorbed 같은 말은 실제 문장에서 상태를 나타내는 형용사처럼 매우 자주 쓰입니다. 여기서는 “수동태인가 형용사인가”를 매번 판정하기보다, be + 표현 + 전치사를 하나의 의미 덩어리로 자연스럽게 읽는 데 집중합니다.',
      '한 줄 정리 : interested in · absorbed in · involved in',
    ],
  ),
  GrammarTheoryPage(
    title: '5. for / as / to — known 하나도 전치사에 따라 달라집니다',
    paragraphs: [
      '같은 known 뒤에서도 전치사가 바뀌면 무엇을 알려 주는지가 달라집니다.',
      '<<Jeju is known for its beautiful beaches.>>  →  제주는 아름다운 해변으로 유명하다.\n'
          '→ be known for = 이유·특징 때문에 알려짐',
      '<<He is known as a great scientist.>>  →  그는 위대한 과학자로 알려져 있다.\n'
          '→ be known as = 어떤 이름·역할로 알려짐',
      '<<The story is known to many people.>>  →  그 이야기는 많은 사람들에게 알려져 있다.\n'
          '→ be known to = 누구에게 알려져 있음',
      '한 줄 정리 : known for = 특징·이유 / known as = 이름·역할 / known to = 알려진 상대.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. of / from — 재료를 말할 때 이미지가 달라집니다',
    paragraphs: [
      'be made of와 be made from은 둘 다 “~로 만들어지다”라고 번역되지만 이미지가 조금 다릅니다.',
      '<<The desk is made of wood.>>  →  그 책상은 나무로 만들어졌다.\n'
          '→ 완성된 책상을 보아도 나무라는 재료의 성질·모습을 비교적 알아볼 수 있습니다.',
      '<<Cheese is made from milk.>>  →  치즈는 우유로 만들어진다.\n'
          '→ 만드는 과정에서 원료의 모습이 크게 변해 완성품에서 원래 모습을 그대로 보기 어렵습니다.',
      '학생용 기본 구분은 “재료의 모습이 비교적 남아 있으면 of, 원료가 변하면 from”으로 사용할 수 있습니다. 다만 실제 영어의 선택은 표현 관습과 문맥의 영향도 받으므로 절대 공식으로 외우지는 않습니다.',
      '<<The team is composed of five members.>>  →  그 팀은 다섯 명의 구성원으로 이루어져 있다.',
      '한 줄 정리 : made of · made from · composed of',
    ],
  ),
  GrammarTheoryPage(
    title: '7. to / about — 관계가 닿는 상대와 생각의 주제',
    paragraphs: [
      'to는 관계가 어떤 상대에게 닿는 이미지, about은 생각이나 감정이 어떤 주제를 둘러싸는 이미지로 이해할 수 있습니다.',
      '<<She is married to a doctor.>>  →  그녀는 의사와 결혼한 상태이다.',
      '<<This problem is related to climate change.>>  →  이 문제는 기후 변화와 관련되어 있다.',
      '<<I am worried about the test.>>  →  나는 그 시험이 걱정된다.',
      '<<He is excited about the trip.>>  →  그는 그 여행에 들떠 있다.',
      'married to, related to, worried about, excited about처럼 뜻이 많이 굳어진 표현은 전치사 하나만 따로 떼어 외우기보다 전체를 한 덩어리로 익히는 편이 좋습니다.',
      '한 줄 정리 : married to · related to · worried about · excited about',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 모두 “진짜 수동 행동”으로만 읽지는 않습니다',
    paragraphs: [
      'be surprised, be interested, be satisfied처럼 과거분사 모양을 가진 말은 수동태에서 출발했거나 수동의 의미와 연결되지만, 실제 문장에서는 사람의 상태·감정을 설명하는 형용사처럼 굳어져 자주 쓰입니다.',
      '<<I am interested in music.>>  →  나는 음악에 관심이 있다.\n'
          '→ 누군가가 지금 나를 “관심 있게 만드는 행동”을 하는 사건이라기보다 현재의 관심 상태를 말합니다.',
      '<<The ground was covered with snow.>>  →  땅은 눈으로 덮여 있었다.\n'
          '→ 덮이는 사건을 떠올릴 수도 있고, 눈에 덮인 상태를 설명하는 문장으로도 읽을 수 있습니다.',
      '따라서 이 단원에서는 모든 표현을 억지로 능동문으로 되돌리는 연습을 하지 않습니다. 중요한 것은 “be + p.p.처럼 보이는 표현 + 전치사”가 실제로 어떤 의미를 만드는지 자연스럽게 읽는 것입니다.',
      '한 줄 정리 : 모양만 보고 기계적으로 수동태 변환을 하지 않습니다. 실제 문장에서 굳어진 의미와 상태도 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 읽고 고르는 순서',
    paragraphs: [
      '한 번에 모든 표현을 외울 필요는 없습니다. 필수부터 반복합니다. interested in, surprised at, covered with, filled with, made of / from, known for / as.',
      '1. be + p.p.처럼 보이는 표현 전체의 뜻을 먼저 읽습니다.',
      '2. 뒤에 붙은 전치사가 어떤 관계를 만드는지 봅니다. 행위자 / 내용물 / 대상 / 분야 / 이유 / 역할 / 상대 / 재료 / 주제 중 무엇인가?',
      '3. 한국어 뜻만 보고 전치사를 바꾸지 않고, 영어에서 굳어진 결합인지 확인합니다.',
      '4. 비슷한 표현이 있다면 이미지를 비교합니다. known for / as / to, made of / from처럼 차이를 봅니다.',
      '5. 완성한 문장을 읽고 전체 의미가 자연스러운지 확인합니다.',
      '판단 순서 : 표현 전체 읽기 → 전치사의 관계 이미지 → 굳어진 결합 확인 → 비슷한 표현과 비교 → 의미 확인',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 전치사의 관계를 읽습니다',
    paragraphs: [
      '뒤 명사와 어떤 관계인지 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14-a1',
        prompt: 'The room was filled with smoke.에서 with smoke가 나타내는 것은?',
        sentence: 'The room was filled with smoke.',
        options: ['방을 채운 내용물', '방을 만든 사람', '미래 시간', '장소'],
        correctIndex: 0,
        explanation: 'with smoke는 방을 채운 내용물입니다. 행위자를 나타내는 by와 역할이 다릅니다.',
      ),
      GrammarMcProblem(
        id: 'b14-a2',
        prompt: 'She was surprised at the news.에서 at the news의 역할은?',
        sentence: 'She was surprised at the news.',
        options: ['놀람의 대상', '쓰는 도구', '재료의 표시', '행위자 자리'],
        correctIndex: 0,
        explanation: 'at the news는 놀람이 향한 대상·지점을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'b14-a3',
        prompt: 'He is interested in science.에서 in이 만드는 이미지로 가장 알맞은 것은?',
        sentence: 'He is interested in science.',
        options: [
          '과학이라는 분야 안에 관심이 들어가 있음',
          '과학을 재료로 삼아 무언가가 만들어지는 모습',
          '과학에 의해 어떤 행동을 당하는 관계로 읽힘',
          '과학이라는 분야에서 관심이 밖으로 떨어져 나옴',
        ],
        correctIndex: 0,
        explanation: 'in은 “안에 있음”의 이미지에서 관심이 과학이라는 분야 안에 들어가 있는 관계로 읽을 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b14-a4',
        prompt: 'The bread was cut by Mina with a knife.의 설명으로 알맞은 것은?',
        sentence: 'The bread was cut by Mina with a knife.',
        options: [
          'by Mina=도구, with a knife=행위자',
          'by Mina=행위자, with a knife=도구',
          '둘 다 행위자',
          '둘 다 시간 정보',
        ],
        correctIndex: 1,
        explanation: 'by Mina는 일을 한 사람, with a knife는 사용한 도구입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 같은 표현, 다른 전치사',
    paragraphs: [
      'known과 made 뒤를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Jeju is known _____ its beautiful beaches.',
        options: ['as', 'for', 'to', 'with'],
        correctIndex: 1,
        explanation: 'known for는 어떤 특징·이유로 알려져 있는지를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'He is known _____ a great scientist.',
        options: ['as', 'for', 'from', 'about'],
        correctIndex: 0,
        explanation: 'known as는 어떤 이름·역할로 알려져 있는지를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The story is known _____ many people.',
        options: ['for', 'as', 'to', 'of'],
        correctIndex: 2,
        explanation: 'known to는 누구에게 알려져 있는지를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The desk is made _____ wood.',
        options: ['from', 'of', 'at', 'to'],
        correctIndex: 1,
        explanation: '책상은 완성된 뒤에도 나무라는 재료를 비교적 알아볼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b14-b5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Cheese is made _____ milk.',
        options: ['from', 'of', 'as', 'about'],
        correctIndex: 0,
        explanation: '우유가 가공되어 치즈가 되면서 원료의 모습이 크게 변합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 중요 표현',
    paragraphs: [
      '한 덩어리로 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14-c1',
        prompt: '나는 과학에 관심이 있다.',
        sentence: '알맞은 문장은?',
        options: [
          'I am interested at science.',
          'I am interested in science.',
          'I am interested with science.',
          'I am interested for science.',
        ],
        correctIndex: 1,
        explanation: 'interested in을 한 덩어리로 익힙니다.',
      ),
      GrammarMcProblem(
        id: 'b14-c2',
        prompt: '땅은 눈으로 덮여 있었다.',
        sentence: '알맞은 문장은?',
        options: [
          'The ground was covered with snow.',
          'The ground was covered at snow.',
          'The ground was covered for snow.',
          'The ground was covered as snow.',
        ],
        correctIndex: 0,
        explanation: 'covered with는 “~으로 덮여 있다”의 대표 표현입니다.',
      ),
      GrammarMcProblem(
        id: 'b14-c3',
        prompt: '나는 그 결과에 만족한다.',
        sentence: '알맞은 문장은?',
        options: [
          'I am satisfied in the result.',
          'I am satisfied with the result.',
          'I am satisfied at the result.',
          'I am satisfied as the result.',
        ],
        correctIndex: 1,
        explanation: 'satisfied with는 “~에 만족하다”입니다.',
      ),
      GrammarMcProblem(
        id: 'b14-c4',
        prompt: '나는 시험이 걱정된다.',
        sentence: '알맞은 문장은?',
        options: [
          'I am worried about the test.',
          'I am worried with the test.',
          'I am worried of the test.',
          'I am worried as the test.',
        ],
        correctIndex: 0,
        explanation: 'worried about은 걱정의 주제를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'b14-c5',
        prompt: '그 문제는 기후 변화와 관련되어 있다.',
        sentence: '알맞은 문장은?',
        options: [
          'The problem is related to climate change.',
          'The problem is related at climate change.',
          'The problem is related for climate change.',
          'The problem is related as climate change.',
        ],
        correctIndex: 0,
        explanation: 'related to는 “~와 관련되다”입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 암기보다 의미',
    paragraphs: [
      '전치사를 뜻 하나로 외우지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b14-d1',
        prompt: 'be surprised at, be interested in 같은 표현을 배울 때 가장 좋은 판단은?',
        sentence: '학습 방법',
        options: [
          '모든 p.p. 뒤에는 예외 없이 by만 쓴다고 외운다',
          '한국어 조사 하나만 보고 전치사를 바로 고른다',
          '표현 전체와 전치사의 관계 이미지를 함께 익힌다',
          '전치사는 어떤 것을 넣어도 뜻이 같다고 본다',
        ],
        correctIndex: 2,
        explanation: '한국어 조사만 맞추는 것이 아니라 표현 전체와 전치사의 관계를 함께 익혀야 합니다.',
      ),
      GrammarMcProblem(
        id: 'b14-d2',
        prompt: 'be made of / be made from의 기본 차이를 가장 잘 설명한 것은?',
        sentence: '재료 이미지',
        options: [
          'of는 사람을, from은 장소를 나타낸다',
          'of는 흔히 모습이 남고, from은 크게 변한다',
          '둘 중 하나는 틀린 표현이다',
          '둘 다 행위자를 나타낸다',
        ],
        correctIndex: 1,
        explanation: '기본 학습에서는 재료 모습이 비교적 남으면 of, 원료가 크게 변하면 from으로 이해할 수 있습니다. 다만 절대 공식은 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'b14-d3',
        prompt: 'I am interested in music.을 설명한 것으로 가장 알맞은 것은?',
        sentence: 'I am interested in music.',
        options: [
          '반드시 누군가가 지금 나에게 행동을 하고 있다는 수동 사건만 뜻한다',
          '실제 문장에서는 관심 상태를 나타내는 굳어진 표현처럼 자연스럽게 쓰인다',
          '미래 수동이다',
          'in은 행위자이다',
        ],
        correctIndex: 1,
        explanation: 'interested는 실제 문장에서 관심 상태를 설명하는 굳어진 형용사적 표현처럼 매우 자주 쓰입니다.',
      ),
      GrammarMcProblem(
        id: 'b14-d4',
        prompt: 'known for / known as / known to를 구분하는 기준은?',
        sentence: '같은 known',
        options: ['known이라는 낱말의 철자만 보는 기준', '전치사가 뒤 명사와 만드는 관계', '문장 주어가 단수인지 복수인지만 보는 기준', '전체 문장이 얼마나 긴지만 보는 기준'],
        correctIndex: 1,
        explanation: 'for / as / to가 뒤 명사와 어떤 관계를 만드는지가 뜻을 가릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '수동태2는 be + p.p. 뒤의 전치사를 뜻 하나로 외우지 않고, 뒤의 명사와 어떤 관계를 만드는지 이미지로 연결해서 읽는 단원입니다.',
      '판단 질문 : “이 전치사 뒤의 말은 행위자인가, 내용물인가, 대상인가, 분야인가, 이유·특징인가, 역할인가, 상대인가, 재료인가, 주제인가?”',
      '다음 단원 예고 · 수동태3: be + p.p. 앞에 시간·조동사·진행·완료 층이 더해지면 동사 덩어리가 길어집니다.',
    ],
  ),
];

const b14Practice = <GrammarMcProblem>[];

final b14PracticeBank = <GrammarPracticeItem>[
  gCompose('b14-w1', '나는 과학에 관심이 있다.', ['I', 'am', 'interested', 'in', 'science'], 'interested in을 한 덩어리로.', distractors: ['at', 'with', 'for']),
  gCompose('b14-w2', '그녀는 그 소식에 놀랐다.', ['She', 'was', 'surprised', 'at', 'the', 'news'], 'at은 놀람이 향한 대상.', distractors: ['with', 'in', 'for']),
  gCompose('b14-w3', '땅은 눈으로 덮여 있었다.', ['The', 'ground', 'was', 'covered', 'with', 'snow'], 'covered with.', distractors: ['at', 'for', 'as']),
  gCompose('b14-w4', '그 병은 물로 가득 차 있었다.', ['The', 'bottle', 'was', 'filled', 'with', 'water'], 'filled with = 내용물.', distractors: ['by', 'at', 'in']),
  gCompose('b14-w5', '제주는 아름다운 해변으로 유명하다.', ['Jeju', 'is', 'known', 'for', 'its', 'beautiful', 'beaches'], 'known for = 특징·이유.', distractors: ['as', 'to', 'with']),
  gCompose('b14-w6', '그는 위대한 과학자로 알려져 있다.', ['He', 'is', 'known', 'as', 'a', 'great', 'scientist'], 'known as = 이름·역할.', distractors: ['for', 'to', 'from']),
  gCompose('b14-w7', '그 책상은 나무로 만들어졌다.', ['The', 'desk', 'is', 'made', 'of', 'wood'], '재료 모습이 비교적 남으면 of.', distractors: ['from', 'at', 'to']),
  gCompose('b14-w8', '치즈는 우유로 만들어진다.', ['Cheese', 'is', 'made', 'from', 'milk'], '원료가 크게 변하면 from.', distractors: ['of', 'as', 'about']),
  gCompose('b14-w9', '나는 그 결과에 만족한다.', ['I', 'am', 'satisfied', 'with', 'the', 'result'], 'satisfied with.', distractors: ['in', 'at', 'as']),
  gCompose('b14-w10', '나는 시험이 걱정된다.', ['I', 'am', 'worried', 'about', 'the', 'test'], 'worried about = 주제.', distractors: ['with', 'of', 'as']),
  gCompose('b14-w11', '그 거리는 사람들로 붐볐다.', ['The', 'street', 'was', 'crowded', 'with', 'people'], 'crowded with.', distractors: ['at', 'in', 'by']),
  gCompose('b14-w12', '그녀는 그 선물에 기뻐했다.', ['She', 'was', 'pleased', 'with', 'the', 'gift'], 'pleased with.', distractors: ['at', 'in', 'for']),
  gCompose('b14-w13', '우리는 그 경치에 감탄했다.', ['We', 'were', 'amazed', 'at', 'the', 'view'], 'amazed at.', distractors: ['with', 'in', 'for']),
  gCompose('b14-w14', '그는 그 결과에 충격을 받았다.', ['He', 'was', 'shocked', 'at', 'the', 'result'], '기본 결합은 shocked at. shocked by도 실제 영어에 있습니다.', distractors: ['with', 'in', 'for']),
  gCompose('b14-w15', '그녀는 그 책에 푹 빠져 있었다.', ['She', 'was', 'absorbed', 'in', 'the', 'book'], 'absorbed in.', distractors: ['at', 'with', 'for']),
  gCompose('b14-w16', '많은 학생들이 그 프로젝트에 참여하고 있다.', ['Many', 'students', 'are', 'involved', 'in', 'the', 'project'], 'involved in.', distractors: ['at', 'with', 'for']),
  gCompose('b14-w17', '그 이야기는 많은 사람들에게 알려져 있다.', ['The', 'story', 'is', 'known', 'to', 'many', 'people'], 'known to = 알려진 상대.', distractors: ['for', 'as', 'of']),
  gCompose('b14-w18', '그 팀은 다섯 명의 구성원으로 이루어져 있다.', ['The', 'team', 'is', 'composed', 'of', 'five', 'members'], 'composed of.', distractors: ['from', 'with', 'by']),
  gCompose('b14-w19', '그녀는 의사와 결혼한 상태이다.', ['She', 'is', 'married', 'to', 'a', 'doctor'], 'married to.', distractors: ['with', 'at', 'for']),
  gCompose('b14-w20', '이 문제는 기후 변화와 관련되어 있다.', ['This', 'problem', 'is', 'related', 'to', 'climate', 'change'], 'related to.', distractors: ['at', 'for', 'as']),
  gCompose('b14-w21', '그는 그 여행에 들떠 있다.', ['He', 'is', 'excited', 'about', 'the', 'trip'], 'excited about.', distractors: ['with', 'in', 'at']),
  gCompose('b14-w22', '나는 음악에 관심이 있다.', ['I', 'am', 'interested', 'in', 'music'], '관심 상태. 지금 당하는 사건으로만 읽지 않습니다.', distractors: ['at', 'with', 'for']),
  gCompose('b14-w23', '그 빵은 미나가 칼로 잘랐다.', ['The', 'bread', 'was', 'cut', 'by', 'Mina', 'with', 'a', 'knife'], 'by=행위자, with=도구.', distractors: ['at', 'in', 'for']),
  gCompose('b14-w24', '그는 친절한 선생님으로 알려져 있습니다.', ['He', 'is', 'known', 'as', 'a', 'kind', 'teacher'], 'known as = 역할.', distractors: ['for', 'to', 'with']),
  gCompose('b14-w25', '종이는 나무로 만들어집니다.', ['Paper', 'is', 'made', 'from', 'wood'], '원료가 변하는 이미지에 가깝습니다.', distractors: ['of', 'as', 'at']),
  gCompose('b14-w26', '그 방은 연기로 가득 찼다.', ['The', 'room', 'was', 'filled', 'with', 'smoke'], '내용물 with. 행위자 by가 아닙니다.', distractors: ['by', 'at', 'in']),
  gCompose('b14-w27', '그녀는 과학에 관심이 있다.', ['She', 'is', 'interested', 'in', 'science'], 'interested in.', distractors: ['at', 'with', 'for']),
  gCompose('b14-w28', '나는 그 선물에 만족한다.', ['I', 'am', 'pleased', 'with', 'the', 'gift'], 'pleased with.', distractors: ['at', 'in', 'for']),
  gCompose('b14-w29', '그는 그 시험이 걱정된다.', ['He', 'is', 'worried', 'about', 'the', 'test'], 'worried about.', distractors: ['with', 'of', 'as']),
  gCompose('b14-w30', '제주는 해변으로 유명하다.', ['Jeju', 'is', 'known', 'for', 'its', 'beaches'], 'known for.', distractors: ['as', 'to', 'with']),
];
