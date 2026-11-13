import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-11E 구동사
/// 원고: docs/english_grammar/개념정리_수정본/20_구동사_내용정리_개정본.docx
/// 맵 번호 23 (unitIndex 23) · IDs: E-GR-B-11E-T / E-GR-B-11E-P
/// Word 표기 「20 구동사」; 앱 맵은 미래완료(22) 다음 · 전치사1 앞

// ── B-11E 구동사 ─────────────────────────────────────────

const b11eGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '구동사',
    definition: '기본동사에 up / out / on / off / back 같은 짧은 말이 붙어 새로운 이미지와 뜻을 만드는 표현(phrasal verb)입니다.',
  ),
  GrammarGlossaryEntry(
    term: '짧은 말의 이미지',
    definition: 'up(위·일어남·끝까지), out(밖으로·드러남), on(붙어 있습니다·작동), off(떨어짐·멈춤), back(원래 위치로). 뜻을 예상하는 힌트이지 정답표는 아닙니다.',
  ),
  GrammarGlossaryEntry(
    term: 'wake up / get up',
    definition: 'wake up = 잠에서 깨다. get up = 자리에서 몸을 일으키다. 한국어로 비슷해도 이미지가 다릅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'put on / take off / turn on / turn off',
    definition: '옷을 입히거나 벗기고, 전원을 켜거나 끄는 대표 구동사. 목적어를 가운데에 둘 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: '대명사 목적어 위치',
    definition: 'turn it on / pick it up처럼 대명사 목적어는 동사와 짧은 말 사이에 두는 경우를 먼저 익힘입니다.',
  ),
];

const b11eTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '구동사(phrasal verb)가 무엇인지 알고, 기본동사와 뒤의 짧은 말이 합쳐 새로운 뜻과 이미지를 만드는 원리를 이해합니다.',
      'get up / wake up처럼 한국어 뜻이 비슷해도 실제로 떠올리는 이미지가 다른 표현을 구분합니다.',
      'up / out / on / off / back이 자주 만드는 기본 이미지를 이용해 낯선 구동사의 뜻을 어느 정도 예상합니다.',
      'put on / take off / turn on / pick up처럼 목적어의 위치가 달라질 수 있는 대표 구동사의 기본 어순을 익힙니다.',
      '같은 구동사가 문맥에 따라 여러 뜻으로 넓어질 수 있음을 예문으로 확인합니다.',
      '한국어 뜻만 외우기보다 이미지와 문맥을 보고 알맞은 구동사를 선택해 문장을 만듭니다.',
      '한 줄 정리 : 구동사는 기본동사에 짧은 말이 붙어 새로운 이미지와 뜻을 만드는 표현입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 구동사란 무엇일까요?',
    paragraphs: [
      '영어에는 get, take, put, give, go, come, turn처럼 매우 자주 쓰이는 기본동사가 있습니다. 이런 동사 뒤에 up, out, on, off, back 같은 짧은 말이 붙으면 전체가 하나의 새로운 뜻처럼 쓰이는 경우가 많습니다.',
      'get + up → get up일어나다→ 단순히 get의 뜻과 up의 뜻을 따로 번역하기보다, “몸을 일으켜 위쪽 상태로 가는 이미지”를 함께 봅니다.',
      'find + out → find out알아내다→ 감춰져 있던 사실이 밖으로 드러나고, 그것을 알게 되는 이미지로 이해할 수 있습니다.',
      'give + up → give up포기하다→ 실제 뜻이 많이 굳어진 표현이라 낱말 뜻만으로 완벽하게 계산하기 어렵습니다. 이런 표현은 대표 예문과 함께 익힙니다.',
      '이처럼 동사와 짧은 말이 강하게 결합하여 하나의 뜻처럼 쓰이는 표현을 구동사(phrasal verb)라고 합니다. 이 단원에서는 중학교 영어에서 자주 만나는 대표 표현을 중심으로 익힙니다.',
      '한 줄 정리 : 구동사는 “동사 뜻 + 짧은 말 뜻”을 기계적으로 더하는 것이 아니라, 둘이 합쳐 만든 전체 이미지를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 영어는 왜 구동사를 많이 사용할까요?',
    paragraphs: [
      '영어에서는 아주 자주 쓰는 기본동사에 방향·이동·상태 이미지를 가진 짧은 말을 붙여 다양한 뜻을 표현하는 방식이 흔합니다. 그래서 일상적인 말과 대화에서 구동사를 매우 자주 만납니다.',
      'go → 가다\n'
          '<<go out>> → 밖으로 나가다 / 외출하다\n'
          '<<go back>> → 돌아가다',
      'turn → 돌리다 / 방향을 바꾸다\n'
          '<<turn on>> → 켜다\n'
          '<<turn off>> → 끄다',
      'take → 가지다 / 가져가다 등의 기본 의미\n'
          '<<take off>> → 벗다 / 이륙하다',
      '중요한 것은 “왜 이런 한국어 뜻이 되었지?”를 매번 억지로 계산하는 것이 아닙니다. 기본 이미지가 뜻을 이해하는 데 도움을 주면 활용하고, 뜻이 많이 굳어졌다면 표현 전체를 예문과 함께 익힙니다.',
      '한 줄 정리 : 기본동사는 중심 동작을, 뒤의 짧은 말은 방향·상태 이미지를 더해 전체 뜻을 넓혀 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 자주 만나는 짧은 말의 기본 이미지',
    paragraphs: [
      '아래 이미지는 정답표가 아니라 뜻을 예상하게 하는 힌트입니다. 같은 up이나 out이라도 구동사에 따라 뜻이 많이 달라질 수 있습니다.',
      'up — 위쪽 / 일어남 / 끝까지\n'
          '<<Stand up.>>  →  일어서.\n'
          '<<I grew up in Seoul.>>  →  나는 서울에서 자랐다.\n'
          "<<Don't give up.>>  →  포기하지 마.\n"
          '→ give up은 뜻이 많이 굳어진 표현이므로 “up=위”만으로 해석하지 않습니다.',
      'out — 밖으로 / 밖에 드러남\n'
          '<<We went out after dinner.>>  →  우리는 저녁 식사 후에 외출했다.\n'
          '<<He found out the truth.>>  →  그는 진실을 알아냈다.',
      'on — 붙어 있음 / 작동하는 상태\n'
          '<<Put on your coat.>>  →  코트를 입어.\n'
          '<<Turn on the light.>>  →  불을 켜.',
      'off — 떨어짐 / 분리 / 작동이 멈춘 상태\n'
          '<<Take off your shoes.>>  →  신발을 벗어.\n'
          '<<Turn off the TV.>>  →  TV를 꺼.',
      'back — 원래 있던 곳이나 이전 위치로 돌아감\n'
          '<<Come back soon.>>  →  곧 돌아와.\n'
          '<<Please give the book back to me.>>  →  그 책을 나에게 돌려줘.',
      '한 줄 정리 : 짧은 말의 이미지는 뜻을 예상하는 힌트이고, 실제 뜻은 구동사 전체와 문맥으로 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 비슷하게 번역되어도 이미지는 다를 수 있습니다',
    paragraphs: [
      '한국어로 비슷하게 번역되는 표현도 영어에서 초점이 다를 수 있습니다. 이 차이를 알면 구동사를 단순 암기하지 않고 실제 상황에 맞게 고를 수 있습니다.',
      'wake up / get up — 둘 다 “일어나다”처럼 번역되지만 다릅니다.',
      'wake up — 잠에서 깨다\n'
          '<<I woke up at six.>>  →  나는 여섯 시에 잠에서 깼다.\n'
          '→ 잠든 상태에서 의식이 깨어나는 이미지입니다. 눈을 떴지만 아직 침대에 누워 있을 수도 있습니다.',
      'get up — 자리에서 몸을 일으키다\n'
          '<<I got up at six thirty.>>  →  나는 여섯 시 반에 자리에서 일어났다.\n'
          '→ 누워 있거나 앉아 있던 자리에서 몸을 일으키는 이미지입니다.',
      '<<I woke up at six, but I got up at six thirty.>>  →  나는 여섯 시에 잠에서 깼지만, 여섯 시 반에 자리에서 일어났다.\n'
          '→ 한 문장 안에서도 두 표현의 차이가 분명하게 드러납니다.',
      'come back / go back — 둘 다 “돌아가다·돌아오다”와 관련되지만 기준점이 다릅니다.',
      '<<Please come back soon.>>  →  곧 돌아와 줘.\n'
          '→ 말하는 사람이나 기준점 쪽으로 돌아오는 이미지입니다.',
      '<<I have to go back to school.>>  →  나는 학교로 돌아가야 한다.\n'
          '→ 지금 있는 곳에서 다른 기준점으로 돌아가는 이미지입니다.',
      'put on / wear — 둘 다 옷과 관계 있지만 동작과 상태가 다릅니다.',
      '<<Put on your jacket.>>  →  재킷을 입어.\n'
          '→ 옷을 몸에 입히는 동작입니다.',
      '<<She is wearing a jacket.>>  →  그녀는 재킷을 입고 있다.\n'
          '→ 이미 입은 뒤 그 상태가 유지되고 있습니다.',
      'turn on / turn off — 같은 대상의 상태를 반대로 바꿉니다.',
      '<<Turn on the computer.>>  →  컴퓨터를 켜.\n'
          '→ 작동하지 않던 것을 작동하게 하는 이미지입니다.',
      '<<Turn off the computer.>>  →  컴퓨터를 꺼.\n'
          '→ 작동하던 것을 멈추게 하는 이미지입니다.',
      '한 줄 정리 : 한국어 뜻이 비슷해도 “무엇이 바뀌는가, 어느 방향인가, 동작인가 상태인가”를 보면 차이가 보입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 같은 구동사가 여러 뜻으로 넓어지기도 합니다',
    paragraphs: [
      '앞에서 같은 동사가 문장 구조에 따라 여러 뜻으로 쓰일 수 있다는 것을 배웠습니다. 구동사도 문맥에 따라 뜻이 넓어질 수 있습니다.',
      'take off — 벗다 / 이륙하다\n'
          '<<She took off her coat.>>  →  그녀는 코트를 벗었다.\n'
          '<<The plane took off at nine.>>  →  비행기는 아홉 시에 이륙했다.\n'
          '→ 둘 다 “붙어 있던 곳에서 떨어져 나가는” off의 이미지와 어느 정도 연결됩니다.',
      'pick up — 집어 들다 / 데리러 가다\n'
          '<<He picked up the pencil.>>  →  그는 연필을 집어 들었다.\n'
          '<<My dad picked me up at school.>>  →  아빠가 학교로 나를 데리러 왔다.\n'
          '→ 같은 pick up이라도 뒤에 오는 대상과 상황에 따라 자연스러운 한국어 뜻이 달라집니다.',
      'go out — 밖에 나가다 / 불이 꺼지다\n'
          '<<We went out after dinner.>>  →  우리는 저녁 식사 후 밖에 나갔다.\n'
          '<<The lights went out.>>  →  불이 꺼졌다.\n'
          '→ 문맥을 보지 않고 go out을 항상 “외출하다”로만 외우면 해석이 어색해질 수 있습니다.',
      '한 줄 정리 : 구동사의 뜻은 표현 하나만 보지 말고 주어·목적어·상황까지 함께 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 일반 부사와 구동사의 짧은 말은 역할이 다릅니다',
    paragraphs: [
      'quickly, often, yesterday 같은 부사는 문장에 방법·빈도·시간 정보를 덧붙입니다.',
      '<<She runs quickly.>>  →  그녀는 빠르게 달린다.\n'
          '→ quickly는 “어떻게 달리는가?”를 덧붙입니다.',
      '<<She often runs.>>  →  그녀는 자주 달린다.\n'
          '→ often은 빈도를 덧붙입니다.',
      '반면 get up, find out, give up의 up / out은 동사와 강하게 결합하여 전체 동사의 뜻을 만드는 데 참여합니다.',
      '<<He got up early.>>  →  그는 일찍 일어났다.\n'
          '→ up은 단순히 “어디에서?” 정보를 덧붙인 것이 아니라 get up이라는 전체 표현의 뜻을 만듭니다.',
      '<<He found out the answer.>>  →  그는 답을 알아냈다.\n'
          '→ out도 find와 함께 find out이라는 새로운 뜻을 만듭니다.',
      '한 줄 정리 : 일반 부사는 문장에 정보를 더하고, 구동사의 짧은 말은 동사와 결합해 전체 뜻을 만드는 데 참여합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 목적어가 가운데 들어갈 수 있는 구동사가 있습니다',
    paragraphs: [
      '일부 구동사는 목적어를 뒤에 둘 수도 있고, 동사와 짧은 말 사이에 둘 수도 있습니다.',
      '<<Turn on the light.>> = <<Turn the light on.>>  →  불을 켜.\n'
          '<<Pick up the book.>> = <<Pick the book up.>>  →  그 책을 집어 들어.\n'
          '<<Put on your coat.>> = <<Put your coat on.>>  →  코트를 입어.\n'
          '<<Take off your shoes.>> = <<Take your shoes off.>>  →  신발을 벗어.',
      '하지만 목적어가 it / them 같은 대명사라면 이 단원에서 배우는 대표 표현에서는 가운데에 놓습니다.',
      '<<Turn it on.>>  →  그것을 켜.\n'
          '<<Pick it up.>>  →  그것을 집어 들어.\n'
          '<<Put it on.>>  →  그것을 입어.\n'
          '<<Take them off.>>  →  그것들을 벗어.',
      '모든 구동사가 이런 식으로 나뉘는 것은 아닙니다. 이 단원에서는 turn on / turn off / put on / take off / pick up처럼 자주 쓰이는 대표 표현의 어순만 먼저 익힙니다.',
      '한 줄 정리 : 일부 구동사는 목적어가 가운데 들어갈 수 있고, 대명사 목적어는 가운데에 놓는 경우를 먼저 익힙니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 구동사를 읽고 고르는 순서',
    paragraphs: [
      '1. 기본동사가 어떤 중심 동작을 나타내는지 봅니다.',
      '2. up / out / on / off / back이 더하는 기본 이미지를 떠올립니다.',
      '3. 둘을 합쳤을 때 굳어진 전체 뜻이 있는지 확인합니다.',
      '4. 주어와 목적어, 앞뒤 문맥을 보고 이 문장에서 어떤 뜻인지 결정합니다.',
      '5. 목적어가 있다면 가운데에 들어갈 수 있는 대표 구동사인지 확인합니다.',
      '판단 순서 : 기본동사 → 짧은 말의 이미지 → 전체 뜻 → 문맥 → 목적어 위치',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 상황을 보고 알맞은 구동사를 고릅니다',
    paragraphs: [
      '짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11e-a1',
        prompt: '아침 6시에 눈은 떴지만 아직 침대에 누워 있습니다. 가장 알맞은 표현은?',
        sentence: '아직 침대에 누워 있어도 잠에서 의식이 깨어난 상황',
        options: [
          'get up',
          'wake up',
          'turn on',
          'go back',
        ],
        correctIndex: 1,
        explanation: '아직 침대에 누워 있어도 잠에서 의식이 깨어났다면 wake up이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a2',
        prompt: '잠에서 깬 뒤 침대에서 몸을 일으켜 하루를 시작합니다. 가장 알맞은 표현은?',
        sentence: '누워 있던 자리에서 몸을 일으키는 이미지',
        options: [
          'get up',
          'find out',
          'take off',
          'come back',
        ],
        correctIndex: 0,
        explanation: '누워 있던 자리에서 몸을 일으키는 이미지이므로 get up입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a3',
        prompt: '친구가 포기하려고 합니다. “포기하지 마.”라고 말하려면?',
        sentence: '포기하지 말라는 말',
        options: [
          "Don't give up.",
          "Don't go out.",
          "Don't get up.",
          "Don't turn off.",
        ],
        correctIndex: 0,
        explanation: 'give up은 “포기하다”라는 뜻이 굳어진 대표 구동사입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a4',
        prompt: '방이 어두워 전등을 켜려고 합니다. 가장 자연스러운 문장은?',
        sentence: '전등을 켜는 상황',
        options: [
          'Turn on the light.',
          'Take off the light.',
          'Find out the light.',
          'Give back the light.',
        ],
        correctIndex: 0,
        explanation: 'turn on은 전원이나 불을 작동하는 상태로 바꾸는 표현입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a5',
        prompt: '처음 알지 못했던 사실을 조사한 뒤 알아냈습니다. 가장 알맞은 표현은?',
        sentence: '몰랐던 사실을 알아낸 상황',
        options: [
          'find out',
          'get up',
          'put on',
          'come back',
        ],
        correctIndex: 0,
        explanation: 'find out은 몰랐던 사실이나 정보를 알아내는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a6',
        prompt: '집을 나가 외출하려고 합니다. 가장 알맞은 표현은?',
        sentence: '밖으로 나가거나 외출하는 상황',
        options: [
          'go out',
          'wake up',
          'turn off',
          'give back',
        ],
        correctIndex: 0,
        explanation: 'go out은 밖으로 나가거나 외출하는 대표 이미지입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a7',
        prompt: '밖이 추워 코트를 입으려고 합니다. 가장 알맞은 표현은?',
        sentence: '코트를 몸에 입히는 동작',
        options: [
          'put on the coat',
          'take off the coat',
          'turn off the coat',
          'find out the coat',
        ],
        correctIndex: 0,
        explanation: 'put on은 옷을 몸에 입히는 동작입니다. take off는 반대로 벗습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-a8',
        prompt: '학교가 끝난 뒤 아빠가 차로 나를 데리러 옵니다. 가장 알맞은 표현은?',
        sentence: '차로 데리러 오는 상황',
        options: [
          'pick me up',
          'give me up',
          'turn me on',
          'take me off',
        ],
        correctIndex: 0,
        explanation: 'pick up은 문맥에 따라 “차로 데리러 오다”라는 뜻으로도 자주 쓰입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 비슷한 표현의 이미지 차이를 가릅니다',
    paragraphs: [
      '한국어로 비슷해 보이는 표현의 이미지 차이를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11e-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ at six, but I stayed in bed until six thirty. / 나는 여섯 시에 잠에서 깼지만 여섯 시 반까지 침대에 있었다.',
        options: [
          'woke up',
          'got up',
          'went out',
          'came back',
        ],
        correctIndex: 0,
        explanation: '잠에서 깼지만 침대에 계속 있었다는 문맥이므로 wake up입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I ___ at six thirty and went to the bathroom. / 나는 여섯 시 반에 자리에서 일어나 화장실에 갔다.',
        options: [
          'woke up',
          'got up',
          'found out',
          'gave up',
        ],
        correctIndex: 1,
        explanation: '침대에서 일어나 이동하기 시작했으므로 get up의 이미지가 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-b3',
        prompt: '외출 직전, 지금 재킷을 몸에 입는 동작을 말합니다.',
        sentence: '옷을 입는 동작',
        options: [
          'Put on your jacket.',
          'You are wearing your jacket.',
          'Take off your jacket.',
          'Turn on your jacket.',
        ],
        correctIndex: 0,
        explanation: 'put on은 옷을 입는 동작입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-b4',
        prompt: '“그녀는 지금 재킷을 입고 있다.”처럼 이미 입은 상태를 말합니다.',
        sentence: '이미 옷을 입고 있는 상태',
        options: [
          'She puts on a jacket.',
          'She is wearing a jacket.',
          'She takes off a jacket.',
          'She turns on a jacket.',
        ],
        correctIndex: 1,
        explanation: 'wear는 이미 옷을 입고 있는 상태를 말합니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-b5',
        prompt: '친구가 집에서 기다리고 있습니다. “곧 돌아와.”라고 친구가 나에게 말합니다.',
        sentence: '말하는 사람 쪽으로 돌아오라는 뜻',
        options: [
          'Come back soon.',
          'Go back soon.',
          'Find out soon.',
          'Get up soon.',
        ],
        correctIndex: 0,
        explanation: '말하는 사람 쪽으로 돌아오라는 뜻이므로 come back이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-b6',
        prompt: '학교에 물건을 두고 와서 “학교로 돌아가야 해.”라고 말합니다.',
        sentence: '다른 기준점으로 돌아가는 상황',
        options: [
          'I have to come back to school.',
          'I have to go back to school.',
          'I have to wake up school.',
          'I have to turn off school.',
        ],
        correctIndex: 1,
        explanation: '현재 위치에서 학교라는 다른 기준점으로 돌아가는 뜻입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 같은 구동사도 문맥에 따라 뜻이 달라집니다',
    paragraphs: [
      '주어·목적어·상황을 함께 읽고 뜻을 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11e-c1',
        prompt: 'She took off her shoes.에서 take off가 표현하는 이미지는?',
        sentence: 'She took off her shoes.',
        options: [
          '신발을 몸에서 벗겨 냄',
          '비행기가 땅에서 떠오름',
          '사실을 알아냄',
          '전원을 켬',
        ],
        correctIndex: 0,
        explanation: '사람이 옷·신발을 대상으로 take off를 쓰면 “벗다”가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-c2',
        prompt: 'The plane took off at nine.에서 take off의 뜻은?',
        sentence: 'The plane took off at nine.',
        options: [
          '옷을 벗다',
          '이륙하다',
          '포기하다',
          '돌아오다',
        ],
        correctIndex: 1,
        explanation: '주어가 plane이면 땅에서 떨어져 떠오르는 이미지로 뜻이 넓어집니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-c3',
        prompt: 'My mom picked me up after school.에서 pick up의 뜻은?',
        sentence: 'My mom picked me up after school.',
        options: [
          '나를 집어 들다',
          '나를 데리러 오다',
          '나를 깨우다',
          '나를 포기하다',
        ],
        correctIndex: 1,
        explanation: '사람을 목적어로 하고 이동 상황이 있으면 pick up은 “데리러 오다”로 자주 쓰입니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-c4',
        prompt: 'The lights went out.에서 go out의 뜻으로 가장 자연스러운 것은?',
        sentence: 'The lights went out.',
        options: [
          '불이 꺼졌다',
          '불이 외출했다',
          '불을 찾았다',
          '불을 켰다',
        ],
        correctIndex: 0,
        explanation: 'lights가 주어인 go out은 불이 꺼지는 뜻으로 쓰일 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 D · 목적어의 위치를 확인합니다',
    paragraphs: [
      '명사 목적어와 대명사 목적어의 위치를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b11e-d1',
        prompt: '“불을 켜.”를 두 가지로 표현했을 때 모두 자연스러운 것은?',
        sentence: 'Turn on + the light',
        options: [
          'Turn on the light. / Turn the light on.',
          'Turn on the light. / Turn light the on.',
          'Turn the on light. / Turn on light the.',
          'Turn the light. / On the light.',
        ],
        correctIndex: 0,
        explanation: 'turn on은 명사 목적어를 뒤에 두거나 가운데 둘 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-d2',
        prompt: 'the light 대신 it을 쓸 때 가장 자연스러운 것은?',
        sentence: 'Turn ___ on',
        options: [
          'Turn on it.',
          'Turn it on.',
          'It turn on.',
          'Turn on the it.',
        ],
        correctIndex: 1,
        explanation: '대명사 목적어 it은 turn과 on 사이에 둡니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-d3',
        prompt: '“그 책을 집어 들어.”를 올바르게 바꾼 것은?',
        sentence: 'Pick up + the book',
        options: [
          'Pick up the book. / Pick the book up.',
          'Pick the up book. / Pick book up the.',
          'Pick the book. / Up the book.',
          'Pick up it book.',
        ],
        correctIndex: 0,
        explanation: 'pick up도 명사 목적어를 뒤에 두거나 가운데 둘 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b11e-d4',
        prompt: 'the shoes 대신 them을 쓸 때 가장 자연스러운 것은?',
        sentence: 'Take ___ off',
        options: [
          'Take off them.',
          'Take them off.',
          'Them take off.',
          'Take the them off.',
        ],
        correctIndex: 1,
        explanation: '대명사 목적어 them은 take와 off 사이에 둡니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '구동사 = 기본동사와 짧은 말이 결합해 하나의 새로운 이미지와 뜻을 만드는 표현.',
      '판단 질문 : “한국어로 무슨 뜻이지?”만 외우기보다 “기본동사에 어떤 이미지가 더해졌고, 이 문맥에서는 어떤 뜻이 자연스러운가?”를 먼저 봅니다.',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b11ePractice = <GrammarMcProblem>[];

final b11ePracticeBank = <GrammarPracticeItem>[
  // Word 작문 1–10
  gCompose('b11e-c1', '나는 매일 여섯 시 반에 자리에서 일어난다.', ['I', 'get', 'up', 'at', 'six', 'thirty', 'every', 'day'], '자리에서 몸을 일으킴 → get up.', distractors: ['wake', 'woke']),
  gCompose('b11e-c2', '그는 그 사실을 알아냈다.', ['He', 'found', 'out', 'the', 'truth'], '사실을 알아냄 → found out.', distractors: ['find', 'gave', 'up']),
  gCompose('b11e-c3', '불을 꺼 주세요.', ['Please', 'turn', 'off', 'the', 'light'], '작동을 멈춤 → turn off.', distractors: ['on', 'take']),
  gCompose('b11e-c4', '그녀는 코트를 벗었다.', ['She', 'took', 'off', 'her', 'coat'], '몸에서 벗겨 냄 → took off.', distractors: ['put', 'on', 'turned']),
  gCompose('b11e-c5', '나는 여섯 시에 잠에서 깼지만 여섯 시 반에 자리에서 일어났다.', ['I', 'woke', 'up', 'at', 'six', 'but', 'I', 'got', 'up', 'at', 'six', 'thirty'], '깨다 wake up / 일어나다 get up.', distractors: ['wake', 'get']),
  gCompose('b11e-c6', '그것을 켜.', ['Turn', 'it', 'on'], '대명사 목적어는 가운데 → Turn it on.', distractors: ['Turn', 'on', 'it', 'the', 'computer']),
  gCompose('b11e-c7', '아빠가 학교에서 나를 데리러 왔다.', ['My', 'dad', 'picked', 'me', 'up', 'at', 'school'], '사람을 데리러 옴 → picked me up.', distractors: ['took', 'off', 'gave']),
  gCompose('b11e-c8', '우리는 저녁 식사 후에 밖에 나갔다.', ['We', 'went', 'out', 'after', 'dinner'], '밖으로 나감 → went out.', distractors: ['came', 'back', 'turned']),
  gCompose('b11e-c9', '비행기는 아홉 시에 이륙했다.', ['The', 'plane', 'took', 'off', 'at', 'nine'], '비행기 주어 → took off(이륙).', distractors: ['put', 'on', 'went']),
  gCompose('b11e-c10', '포기하지 마.', ["Don't", 'give', 'up'], '포기하다 → give up.', distractors: ['find', 'out', 'turn', 'off']),
  // 확장 11–30 · 비슷한 구동사 / 어순 / 문맥
  gCompose('b11e-c11', '나는 여섯 시에 잠에서 깼다.', ['I', 'woke', 'up', 'at', 'six'], '잠에서 깨다 → woke up.', distractors: ['got', 'up', 'went']),
  gCompose('b11e-c12', '나는 여섯 시 반에 자리에서 일어났다.', ['I', 'got', 'up', 'at', 'six', 'thirty'], '자리에서 일어남 → got up.', distractors: ['woke', 'up', 'came']),
  gCompose('b11e-c13', '불을 켜.', ['Turn', 'on', 'the', 'light'], '작동하게 함 → turn on.', distractors: ['off', 'take', 'put']),
  gCompose('b11e-c14', '코트를 입어.', ['Put', 'on', 'your', 'coat'], '옷을 입히는 동작 → put on.', distractors: ['take', 'off', 'wear']),
  gCompose('b11e-c15', '신발을 벗어.', ['Take', 'off', 'your', 'shoes'], '몸에서 벗김 → take off.', distractors: ['put', 'on', 'turn']),
  gCompose('b11e-c16', '곧 돌아와.', ['Come', 'back', 'soon'], '말하는 쪽으로 돌아옴 → come back.', distractors: ['Go', 'find', 'out']),
  gCompose('b11e-c17', '나는 학교로 돌아가야 한다.', ['I', 'have', 'to', 'go', 'back', 'to', 'school'], '다른 기준으로 돌아감 → go back.', distractors: ['come', 'wake', 'up']),
  gCompose('b11e-c18', '그는 연필을 집어 들었다.', ['He', 'picked', 'up', 'the', 'pencil'], '물건을 집어 듦 → picked up.', distractors: ['took', 'off', 'found']),
  gCompose('b11e-c19', '그것을 집어 들어.', ['Pick', 'it', 'up'], '대명사 목적어는 가운데 → Pick it up.', distractors: ['Pick', 'up', 'it', 'the']),
  gCompose('b11e-c20', '그것들을 벗어.', ['Take', 'them', 'off'], '대명사 목적어는 가운데 → Take them off.', distractors: ['Take', 'off', 'them', 'on']),
  gCompose('b11e-c21', '컴퓨터를 꺼.', ['Turn', 'off', 'the', 'computer'], '작동을 멈춤 → turn off.', distractors: ['on', 'take', 'put']),
  gCompose('b11e-c22', '그녀는 재킷을 입고 있다.', ['She', 'is', 'wearing', 'a', 'jacket'], '입은 상태 → is wearing (put on 아님).', distractors: ['puts', 'on', 'takes']),
  gCompose('b11e-c23', '불이 꺼졌다.', ['The', 'lights', 'went', 'out'], 'lights 주어 → went out(꺼짐).', distractors: ['turned', 'on', 'came']),
  gCompose('b11e-c24', 'TV를 켜.', ['Turn', 'on', 'the', 'TV'], '작동하게 함 → turn on.', distractors: ['off', 'take', 'put']),
  gCompose('b11e-c25', '그것을 입어.', ['Put', 'it', 'on'], '대명사 목적어는 가운데 → Put it on.', distractors: ['Put', 'on', 'it', 'off']),
  gCompose('b11e-c26', '그는 일찍 일어났다.', ['He', 'got', 'up', 'early'], '자리에서 일어남 → got up.', distractors: ['woke', 'went', 'out']),
  gCompose('b11e-c27', '그는 답을 알아냈다.', ['He', 'found', 'out', 'the', 'answer'], '알아냄 → found out.', distractors: ['gave', 'up', 'turned']),
  gCompose('b11e-c28', '재킷을 입어.', ['Put', 'on', 'your', 'jacket'], '옷을 입는 동작 → put on.', distractors: ['Take', 'off', 'Wear']),
  gCompose('b11e-c29', '책을 가운데에 두고 집어 들어.', ['Pick', 'the', 'book', 'up'], '명사 목적어 가운데 가능 → Pick the book up.', distractors: ['Pick', 'up', 'it', 'off']),
  gCompose('b11e-c30', '불을 가운데에 두고 켜.', ['Turn', 'the', 'light', 'on'], '명사 목적어 가운데 가능 → Turn the light on.', distractors: ['Turn', 'on', 'it', 'off']),
];
