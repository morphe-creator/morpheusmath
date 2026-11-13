import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// B-17 분사1 · B-18 분사2 · B-19 분사3
/// 원고: Downloads/29·30·31_분사1·2·3_내용정리_최종본.docx
/// 맵 unitIndex 33 / 34 / 35 · IDs: E-GR-B-17 / B-18 / B-19

// ─── B-17 분사1: 현재분사 · 명사가 하는 일을 붙이다 ───────────────

const b17Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '현재분사',
    definition: '동사 + -ing. 명사의 행동·변화가 진행되는 모습을 붙여 설명합니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심(주어–동사) 옆에서 명사를 더 자세히 보여 주는 말. 이 단원의 한 단어 현재분사는 보통 명사 앞입니다.',
  ),
  GrammarGlossaryEntry(
    term: '진행형',
    definition: 'be + -ing가 한 덩어리로 주어의 일을 말하는 시제 자리입니다. is flying',
  ),
  GrammarGlossaryEntry(
    term: '핵심',
    definition: '주어–동사. Flying birds look happy에서 핵심은 birds – look입니다.',
  ),
];

const b17Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '분사가 새 품사를 잔뜩 늘리는 말이 아니라, 이미 아는 동사로 명사를 설명하는 수식어구임을 이해합니다.',
      '이 단원에서 분사는 형용사와 비슷한 자리(명사 옆)임을 가릅니다. 문장 전체를 꾸미는 분사구문은 뒤 순환에서 다룹니다.',
      '현재분사(-ing)가 명사의 행동·변화가 진행되는 쪽이나, 어떤 성질을 만들어 내는 쪽의 이미지를 붙인다는 관계를 읽습니다.',
      'be + -ing(진행형, 핵심)와 명사 옆 -ing(수식어구)는 형태가 같아도 자리가 다름을 확인합니다.',
      'sleep / fly / run처럼 아는 동사로 명사 앞 자리를 넓혀 짧은 표현을 만듭니다.',
      '한 줄 정리 : 현재분사(-ing)는 아는 동사로, 명사의 행동·변화가 진행되는 모습을 붙여 설명합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '앞에서 핵심문장은 주어–동사의 관계이고, 전치사구는 “어디서·누구와”처럼 이미지를 붙이는 수식어구였습니다. 분사는 그 수식어구 자리 중에서도 명사 바로 옆에서 “어떤 명사인가”를 설명합니다.',
      '새 형용사를 많이 외우기보다, 이미 아는 동사의 성질을 명사에 붙이면 문법 틀을 크게 벗어나지 않고 표현이 넓어집니다.',
      '<<Cats sleep.>>  →  고양이들이 잔다. (핵심: Cats – sleep)',
      '<<The sleeping cat is on the sofa.>>  →  자고 있는 고양이가 소파에 있다.',
      '같은 sleep입니다. 새 단어가 아니라, 동사가 자리만 바꿔 cat을 꾸민 것입니다.',
      '현재분사와 과거분사는 둘 다 명사를 설명할 수 있습니다. 기초에서는 현재분사를 그 명사가 행동·변화의 주체 쪽에 있거나 그 성질을 만들어 내는 쪽의 이미지로 읽습니다. 다음 단원에서는 과거분사의 받은 일·결과 이미지를 비교합니다.',
      '한 줄 정리 : 이 단원에서 분사 = 명사 옆의 수식어구. 현재분사 = 행동·변화가 진행되는 쪽의 대표 이미지.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 분사는 명사를 설명합니다',
    paragraphs: [
      '영어 문장은 핵심(주어–동사)과 수식어구로 읽습니다. 전치사구가 이미지를 붙였다면, 분사는 명사 옆에서 그 명사를 더 자세히 보여 줍니다.',
      '<<A bird is free.>>  →  새는 자유롭다. 핵심만 말한다. bird – is',
      '<<A flying bird is free.>>  →  날고 있는 새는 자유롭다. flying이 bird를 설명한다. 핵심은 그대로 bird – is',
      '이 단원에서 분사는 형용사와 비슷한 자리입니다. 부사처럼 문장 전체를 꾸미는 말(길을 걷다가…처럼 절을 접은 분사구문)은 나중에 봅니다. 지금은 명사 수식만 잡습니다.',
      '한 줄 정리 : 분사는 주로 명사를 설명하는 수식어구입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 현재분사: 그 명사가 하는 일',
    paragraphs: [
      '현재분사는 동사에 -ing를 붙인 형태입니다. 기초에서는 그 명사가 행동·변화를 직접 하거나, 어떤 성질을 만들어 내는 쪽의 이미지를 명사에 붙인다고 이해합니다. 이것은 대표적인 이미지이며 모든 -ing 표현을 한 가지 뜻으로만 해석하지 않습니다.',
      '주의할 점이 있습니다. be + -ing는 시제 줄에서 만난 현재진행입니다. “주어가 ~하는 중이다”처럼 be와 한 덩어리로 문장의 핵심이 됩니다. 명사 옆의 -ing는 그 명사를 설명하는 수식어구입니다. 형태는 같아도 성격이 다르므로, 자리를 먼저 봅니다.',
      '<<A bird is flying.>>  →  새가 날고 있는 중이다. is flying = 진행형. 주어의 일. 핵심',
      '<<A flying bird is free.>>  →  날고 있는 새는 자유롭다. flying = 명사 수식',
      '<<The baby is crying.>>  →  아기가 울고 있는 중이다. is crying = 진행형. 핵심',
      '<<I heard a crying baby.>>  →  울고 있는 아기가 들렸다. crying = baby를 설명하는 수식어구',
      '<<The running dog looks happy.>>  →  달리는 개가 행복해 보인다.',
      '<<A smiling girl waved at us.>>  →  웃고 있는 소녀가 우리에게 손을 흔들었다.',
      '한 줄 정리 : 현재분사 = 그 명사가 행동·변화의 주체 쪽에 가깝습니다. 진행형 is -ing와 하는 일을 구분합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 아는 동사로 자리를 넓힙니다',
    paragraphs: [
      '새 형용사를 잔뜩 외우지 않아도, 이미 배운 동사로 명사를 설명할 수 있습니다. 이 단원에서 다루는 한 단어 현재분사는 보통 설명하는 명사의 앞에 놓이는 경우부터 익힙니다. 여러 단어가 이어진 분사구는 뒤에서 명사 뒤에 오는 자리도 배웁니다.',
      'sleep  →  <<The sleeping cat is quiet.>>  자고 있는 고양이가 조용하다.',
      'fly  →  <<Flying birds look happy.>>  날고 있는 새들이 행복해 보인다.',
      'talk  →  <<The talking parrot surprised us.>>  말하는 앵무새가 우리를 놀라게 했다.',
      'wait  →  <<Waiting passengers stood at the gate.>>  기다리는 승객들이 문 앞에 서 있었다.',
      'shine  →  <<A shining star appeared.>>  빛나는 별이 나타났다.',
      'Flying birds look happy.에서 핵심은 birds – look입니다. flying은 birds를 설명하는 수식어구입니다. Flying이 문장의 핵심 동사가 아닙니다.',
      '한 줄 정리 : 이 단원에서 다루는 한 단어 현재분사는 보통 설명하는 명사의 앞자리에서 시작합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 자리를 가리는 순서',
    paragraphs: [
      '1. 문장의 핵심 동사 자리를 먼저 찾습니다. is flying이면 진행(핵심)입니다.',
      '2. -ing가 명사 바로 앞에 있으면, 그 명사의 행동·변화나 성질을 붙인 현재분사인지 봅니다.',
      '3. 핵심이 이미 다른 동사(looks, heard, waved)이면, -ing는 수식어구 쪽에 가깝습니다.',
      '4. 이번 단원에서는 과거분사의 받은 일·결과 이미지와 분사구문을 깊게 다루지 않습니다. 다음 단원과 뒤 순환에서 잇습니다.',
      '한 줄 정리 : 판단 순서 : 핵심 동사인가 → 명사 수식인가 → 그 명사가 행동·변화의 주체 쪽인가.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 원리 이해하기',
    paragraphs: ['분사 자리와 이번 단원의 범위를 가릅니다.'],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b17-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '분사는 주로 명사를 설명하는 수식어구이다.',
        correctIsO: true,
        explanation: '분사는 명사 옆에서 “어떤 명사인가”를 붙이는 수식어구입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b17-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '이 단원에서 분사는 부사와 비슷한 역할이다.',
        correctIsO: false,
        explanation: '이 단원에서 분사는 형용사와 비슷한 자리입니다. 부사처럼 문장 전체를 꾸미는 분사구문은 뒤입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b17-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '현재분사는 새 단어를 늘리기보다, 아는 동사의 성질을 명사에 붙인다.',
        correctIsO: true,
        explanation: '아는 동사의 성질을 명사에 붙입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b17-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '분사구문은 이번 단원의 핵심 학습 내용이다.',
        correctIsO: false,
        explanation: '분사구문은 이번 단원의 핵심이 아닙니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b17-a5',
        prompt: '다음 설명은 맞을까요?',
        sentence: '이 단원에서 다루는 한 단어 현재분사는 보통 설명하는 명사의 앞자리에 위치한다.',
        correctIsO: true,
        explanation:
            '이 단원에서는 한 단어 현재분사의 명사 앞 자리를 기본으로 잡습니다. 긴 분사구의 뒤 자리 수식은 뒤 단원에서 다룹니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 진행형과 수식',
    paragraphs: ['is flying과 a flying bird를 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b17-b1',
        prompt: 'flying의 역할로 옳은 것은?',
        sentence: 'Flying birds look happy.',
        options: [
          'look 대신 시제를 맡는 핵심 동사',
          'birds를 설명하는 수식어구',
          'birds 앞에 놓인 전치사이다',
          'look을 돕는 조동사로 쓰였다',
        ],
        correctIndex: 1,
        explanation: '핵심은 birds – look. flying은 수식어구입니다.',
      ),
      GrammarMcProblem(
        id: 'b17-b2',
        prompt: '진행형(시제 자리)인 것은?',
        sentence: '같은 cry',
        options: [
          'a crying baby',
          'The baby is crying.',
          '-ing이면 항상 수식',
          'cry baby as a preposition',
        ],
        correctIndex: 1,
        explanation: 'is crying은 진행(핵심). a crying baby는 명사 수식입니다.',
      ),
      GrammarMcProblem(
        id: 'b17-b3',
        prompt: '해석으로 더 가까운 것은?',
        sentence: 'A flying bird is free.',
        options: ['새가 날고 있는 중이다', '날고 있는 새는 자유롭다', '날아간 새는 자유롭다', '새를 날리고 있다'],
        correctIndex: 1,
        explanation: 'flying이 bird를 설명합니다. is flying이 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'b17-b4',
        prompt: '해석으로 더 가까운 것은?',
        sentence: 'A bird is flying.',
        options: ['날고 있는 새는 자유롭다', '새가 날고 있는 중이다', '날아간 새이다', '새를 수식하는 분사만이다'],
        correctIndex: 1,
        explanation: 'is flying = 진행형 자리입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b17-b5',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'The baby is crying.과 a crying baby는 -ing의 자리가 같다.',
        correctIsO: false,
        explanation: '앞은 주어의 일(진행), 뒤는 명사 수식입니다. 형태는 같아도 하는 일이 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 명사 앞 현재분사',
    paragraphs: ['sleeping / running / crying을 고릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b17-c1',
        prompt: '명사를 설명하는 현재분사는?',
        sentence: 'The sleeping cat is on the sofa.',
        options: ['The', 'sleeping', 'is', 'sofa'],
        correctIndex: 1,
        explanation: 'sleeping이 cat을 설명합니다. 핵심은 cat – is입니다.',
      ),
      GrammarMcProblem(
        id: 'b17-c2',
        prompt: '해석으로 더 가까운 것은?',
        sentence: 'running water',
        options: [
          '달아난 물 (이미 끝난 일)',
          '흐르는 물 (물이 하는 일)',
          '물을 달린 사람',
          '수동태의 be 자리',
        ],
        correctIndex: 1,
        explanation: '현재분사 running = 물이 흐르는(하는) 일입니다.',
      ),
      GrammarMcProblem(
        id: 'b17-c3',
        prompt: '명사를 현재분사로 설명한 것은?',
        sentence: '울고 있는 아기',
        options: [
          'The baby cries.',
          'a crying baby',
          'The baby is crying.',
          'cry the baby',
        ],
        correctIndex: 1,
        explanation: 'a crying baby는 명사 수식. The baby is crying.은 진행형입니다.',
      ),
      GrammarMcProblem(
        id: 'b17-c4',
        prompt: '빈칸에 알맞은 현재분사는?',
        sentence: 'a _____ cat (자고 있는 고양이)',
        options: ['sleep', 'sleeps', 'sleeping', 'slept'],
        correctIndex: 2,
        explanation: 'sleep + -ing로 명사를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b17-c5',
        prompt: '이 문장의 핵심에 해당하는 것은?',
        sentence: 'Flying birds look happy.',
        options: ['Flying birds', 'birds look', 'look happy flying', 'Flying만'],
        correctIndex: 1,
        explanation: 'Flying은 수식어구입니다. 핵심은 birds – look입니다.',
      ),
      GrammarMcProblem(
        id: 'b17-c6',
        prompt: '분사를 쓰는 이유로 더 가까운 것은?',
        sentence: 'a talking parrot',
        options: [
          '새 형용사 목록을 잔뜩 외워야 명사를 설명할 수 있어서',
          '아는 동사 talk의 성질로 명사를 설명하려고',
          '조동사 자리에 -ing 형태가 꼭 필요하기 때문에',
          'talking으로 그 앵무새의 과거 시제를 나타내려고',
        ],
        correctIndex: 1,
        explanation: '새 형용사를 늘리기보다 아는 동사의 자리를 넓힙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '현재분사(-ing)는 아는 동사로, 명사의 행동·변화가 진행되는 모습을 붙입니다. is flying은 진행(문장의 중심)이고, a flying bird는 수식입니다.',
      '다음 단원 예고 · 분사2: 과거분사는 받은 일·완료된 변화의 결과를 나타냅니다. 수동태·과거형과 하는 일을 구분합니다.',
    ],
  ),
];

const b17Practice = <GrammarMcProblem>[];

// ─── B-18 분사2: 과거분사 · 받은 일과 결과 ───────────────────────

const b18Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '과거분사',
    definition: '받은 일 또는 완료된 변화의 결과 쪽 이미지입니다. broken window, fallen leaves',
  ),
  GrammarGlossaryEntry(
    term: '받은 일',
    definition: '명사가 그 일의 대상 쪽에 있습니다. a broken window',
  ),
  GrammarGlossaryEntry(
    term: '완료된 결과',
    definition: '자동사 변화의 끝. fallen leaves는 누군가에게 떨어짐을 받은 것이 아닙니다.',
  ),
  GrammarGlossaryEntry(
    term: '과거형 자리',
    definition: '시제가 있는 핵심 동사입니다. She opened the door',
  ),
];

const b18Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '현재분사는 명사가 행동·변화의 주체 쪽에 있는 이미지, 과거분사는 일을 받았거나 변화가 끝난 뒤의 상태·결과 이미지를 나타낼 수 있음을 짝으로 이해합니다.',
      '과거분사의 ‘받은 일’ 이미지가 수동태(be + 과거분사)와 연결됨을 이해하고, 자동사의 과거분사처럼 완료된 변화·결과를 나타내는 경우도 함께 봅니다.',
      '명확한 be + 과거분사 수동 구조와 명사 옆 과거분사 수식을 자리로 구분합니다. 일부 be + p.p.는 상태를 설명할 수도 있으므로 문맥을 함께 봅니다.',
      '규칙 동사는 과거형과 과거분사가 둘 다 -ed여도, 핵심 동사 자리면 과거형, 명사 옆이면 과거분사임을 확인합니다.',
      '제시어를 보고 현재분사·과거분사·수동·과거형 자리를 골라 짧은 문장을 만듭니다.',
      '한 줄 정리 : 현재분사 = 행동·변화가 진행되는 쪽. 과거분사 = 받은 일 또는 완료된 변화의 결과 쪽. 형태가 같아도 하는 일을 먼저 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '분사1에서 현재분사는 명사가 행동·변화의 주체 쪽에 있는 이미지를 붙였습니다. 과거분사는 같은 수식 자리에서, 그 명사가 일을 받았거나 변화가 끝난 뒤 남은 상태·결과를 보여 줄 수 있습니다.',
      '<<I saw a flying bird.>>  →  날고 있는 새 (새가 나는 일을 함)',
      '<<I saw a broken window.>>  →  깨진 창문 (창문이 깨진 일을 받음)',
      '<<The crying baby looked at me.>>  →  울고 있는 아기',
      '<<The surprised boy looked at me.>>  →  놀란 소년',
      '<<boiling water>>  →  끓고 있는 물  /  <<boiled water>>  →  끓인 물',
      '한 줄 정리 : 같은 대비: boiling = 변화가 진행되는 쪽 / boiled = 끓이는 일을 받은 뒤의 결과.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 현재분사는 진행되는 쪽, 과거분사는 받은 일·완료된 결과 쪽',
    paragraphs: [
      '둘 다 명사를 설명할 수 있습니다. 기초에서는 -ing를 행동·변화가 진행되는 쪽으로, p.p.를 일을 받았거나 변화가 끝난 뒤의 결과 쪽으로 비교합니다. 단, 모든 과거분사가 수동 의미만 가지는 것은 아닙니다.',
      '<<I heard a crying baby.>>  →  나는 울고 있는 아기를 들었다. (아기가 우는 일을 함)',
      '<<I saw a broken window.>>  →  나는 깨진 창문을 봤다. (창문이 깨진 일을 받음)',
      '빈칸을 고를 때는 먼저 ‘그 명사가 행동·변화의 주체 쪽인가, 일을 받거나 변화가 끝난 결과 쪽인가’를 묻습니다. 창문은 깨는 쪽이 아니라 깨진 결과 쪽에 가깝습니다.',
      '한 줄 정리 : 진행되는 행동·변화 쪽 → -ing. 받은 일·완료된 결과 쪽 → 과거분사.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 과거분사는 수동과 결과 이미지에 연결됩니다',
    paragraphs: [
      '과거분사의 ‘받은 일’ 이미지는 수동태와 연결됩니다. 예를 들어 broken window의 창문은 깨는 쪽이 아니라 깨진 결과를 가진 대상입니다. 하지만 fallen leaves처럼 자동사 fall의 과거분사는 누군가에게 떨어짐을 ‘받은’ 것이 아니라, 떨어지는 변화가 완료된 결과를 나타냅니다. 따라서 과거분사를 수동 하나로만 외우지 않습니다.',
      '<<The window was broken.>>  →  창문이 깨졌다. be + 과거분사. 한 덩어리인 수동태. broken이 빠지면 문장이 서지 않는다.',
      '<<I saw a broken window.>>  →  나는 깨진 창문을 봤다. 명사 옆 수식어구. 없어도 I saw a window.는 성립한다.',
      '하나의 절에서는 시제가 표시된 핵심 동사 자리가 정해져 있습니다. I saw a broken window.에서는 saw가 핵심 동사이고, broken은 또 하나의 시제 동사가 아니라 동사의 변형인 분사로 window를 설명합니다.',
      '한 줄 정리 : 과거분사는 명사 옆에서는 수식이 되고, be와 결합하면 수동 사건이나 상태 표현을 만들 수 있으므로 문맥과 자리를 함께 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 동사의 과거형과 과거분사는 형태가 같아도 하는 일이 다릅니다',
    paragraphs: [
      '규칙 동사는 과거형과 과거분사가 둘 다 -ed인 경우가 많습니다. 모양이 닮아서, 먼저 물을 것은 “이 단어가 주어의 일인가, 옆 명사를 꾸미는가?”입니다.',
      '<<The news surprised me.>>  →  surprised는 과거형 동사. 핵심: The news – surprised',
      '<<The surprised boy looked at me.>>  →  surprised는 과거분사. boy를 설명하는 수식어구',
      '<<She opened the door.>>  →  opened는 과거형(핵심 동사)',
      '<<I saw a closed door.>>  →  closed는 과거분사(명사 수식)',
      '모양이 갈라지는 불규칙(broke / broken, wrote / written)은 다음 단원 분사3에서 3단변화로 정리합니다. 분사구문은 뒤 순환입니다.',
      '한 줄 정리 : 형태가 같아 보여도, 중심 동사로 쓰이면 과거형, 명사 옆이면 과거분사입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 하는 일 / 받는 일',
    paragraphs: ['crying / broken / boiled / fallen을 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b18-a1',
        prompt: '빈칸에 알맞은 것은? (깨진 창문)',
        sentence: 'I saw a _____ window.',
        options: ['breaking', 'broken', 'broke', 'breaks'],
        correctIndex: 1,
        explanation: '창문이 깨진 일을 받으므로 과거분사입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-a2',
        prompt: '빈칸에 알맞은 것은? (울고 있는 아기)',
        sentence: 'I heard a _____ baby.',
        options: ['cried', 'crying', 'cry', 'cries'],
        correctIndex: 1,
        explanation: '아기가 우는 일을 하므로 현재분사입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-a3',
        prompt: '빈칸에 알맞은 것은? (끓인 물)',
        sentence: 'The _____ water is for tea.',
        options: ['boiling', 'boiled', 'boils', 'boil'],
        correctIndex: 1,
        explanation: '물이 끓여진 일을 받습니다. boiling은 끓고 있는 물입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-a4',
        prompt: '해석으로 더 가까운 것은?',
        sentence: 'boiled water',
        options: ['끓고 있는 물 (물이 하는 일)', '끓인 물 (물이 받은 일)', '물을 끓이는 사람만', '미래 시제'],
        correctIndex: 1,
        explanation: '과거분사 boiled = 이미 끓여진, 받은 일입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-a5',
        prompt: '떨어진 잎에 가까운 것은?',
        sentence: '잎',
        options: [
          'falling leaves',
          'fallen leaves',
          'fall leaves as a tense',
          'fell leaves가 명사 수식',
        ],
        correctIndex: 1,
        explanation:
            'fall은 여기서 자동사입니다. fallen은 떨어지는 변화가 이미 완료된 결과를 나타내고, falling은 떨어지는 중의 이미지를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 수동과 수식',
    paragraphs: ['was broken by Tom과 a broken window를 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b18-b1',
        prompt: 'The window was broken by Tom.에서 broken은 A로 사용되었다. A는?',
        sentence: 'The window was broken by Tom.',
        options: ['동사의 과거형', 'be와 수동태', '현재분사', '조동사'],
        correctIndex: 1,
        explanation:
            'was broken by Tom에서 was broken은 명확한 수동태입니다. Tom은 by구의 행위자 정보입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-b2',
        prompt: 'I saw a broken window.에서 broken에 대한 설명으로 올바른 것은?',
        sentence: 'I saw a broken window.',
        options: [
          '빠지면 문장으로 성립하지 않는다.',
          '수식어구라 없어도 문장은 성립한다.',
          'broken 대신 breaking을 사용해야 한다.',
          '동사의 과거형으로 사용했다.',
        ],
        correctIndex: 1,
        explanation:
            'saw가 동사이고 broken은 window를 설명하는 수식어구입니다. I saw a window는 성립합니다.',
      ),
      GrammarMcProblem(
        id: 'b18-b3',
        prompt: '역할 설명이 알맞은 것은?',
        sentence: 'The window was broken by Tom. / a broken window',
        options: [
          '앞뒤 모두 broken이 명사를 수식하는 역할만 한다',
          '앞은 수동(핵심의 동사 자리), 뒤는 명사 수식',
          '두 자리 모두 broken을 과거형 동사로만 쓴다',
          'broken은 조동사라서 시제를 대신 표시한다',
        ],
        correctIndex: 1,
        explanation:
            '앞은 by Tom이 있어 명확한 수동 사건이고, 뒤의 broken은 window를 설명하는 명사 수식입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-b4',
        prompt: 'The cake was baked by Mina.에서 baked는?',
        sentence: 'The cake was baked by Mina.',
        options: ['동사의 과거형만이다', 'be와 수동태이다', '현재분사이다', '1형식만이다'],
        correctIndex: 1,
        explanation: 'was baked by Mina는 명확한 수동 사건입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-b5',
        prompt: 'The soup was made by the chef.에서 made에 대한 설명으로 알맞은 것은?',
        sentence: 'The soup was made by the chef.',
        options: [
          'by 뒤의 행위자가 없으면 수동 문장이 성립하지 않는다',
          'be와 수동태라 행위자가 없어도 문장은 선다',
          'made가 soup를 꾸미는 현재분사 수식이다',
          'made는 be 없이 쓰인 과거형 동사일 뿐이다',
        ],
        correctIndex: 1,
        explanation:
            'made는 be와 수동 구조를 이루고, by the chef는 행위자 정보입니다. by구가 없어도 수동문은 성립할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 과거형과 과거분사 자리',
    paragraphs: ['opened / surprised / closed / written을 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b18-c1',
        prompt: 'She opened the door.에서 opened에 대한 올바른 설명은?',
        sentence: 'She opened the door.',
        options: ['과거분사 수식', '과거형 동사', '현재분사', '조동사'],
        correctIndex: 1,
        explanation: 'opened가 동사 자리. 핵심은 She – opened입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-c2',
        prompt: 'The surprised boy looked at me.에서 surprised에 대한 올바른 설명은?',
        sentence: 'The surprised boy looked at me.',
        options: ['핵심 동사로 사용됨', 'boy를 설명하는 과거분사', '조동사로 사용됨', '현재분사'],
        correctIndex: 1,
        explanation: 'looked가 동사이고 surprised는 boy를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b18-c3',
        prompt: 'The news surprised me.에서 surprised에 대한 올바른 설명은?',
        sentence: 'The news surprised me.',
        options: ['boy를 설명하는 과거분사', '과거형 동사', '현재분사', '조동사'],
        correctIndex: 1,
        explanation: 'surprised가 동사 자리. 핵심은 The news – surprised입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-c4',
        prompt: 'I saw a closed door.에서 closed에 대한 설명으로 올바른 것은?',
        sentence: 'I saw a closed door.',
        options: [
          '문장의 시제를 맡은 과거형 동사',
          'door를 설명하는 과거분사',
          '지금 닫히는 중인 진행형 동사',
          '절을 압축해 문장 앞에 둔 분사구문',
        ],
        correctIndex: 1,
        explanation: 'saw가 동사이고 closed는 door를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b18-c5',
        prompt: '깨진 컵을 수식하는 말은?',
        sentence: 'a _____ cup',
        options: ['broke', 'broken', 'break', 'breaking만 가능'],
        correctIndex: 1,
        explanation: '과거분사 broken. broke는 과거형 동사 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'b18-c6',
        prompt: '빈칸에 알맞은 것은? (쓰여진 편지)',
        sentence: 'a _____ letter',
        options: ['wrote', 'written', 'write', 'writing만'],
        correctIndex: 1,
        explanation: 'write – wrote – written. 명사 수식은 과거분사입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '현재분사는 행동·변화가 진행되는 쪽, 과거분사는 받은 일·완료된 결과 쪽의 모습입니다. 명사 옆이면 수식이고, 과거형은 시제가 있는 중심 동사입니다. be + p.p.는 수동 사건인지 상태인지를 문맥으로 확인합니다.',
      '다음 단원 예고 · 분사3: 원형·과거·과거분사를 한 세트로. -ed와 불규칙, cutted 같은 함정.',
    ],
  ),
];

const b18Practice = <GrammarMcProblem>[];

// ─── B-19 분사3: 3단변화 · -ed와 불규칙 ─────────────────────────

const b19Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '3단변화',
    definition: '원형(A) · 과거(B) · 과거분사(C)를 한 세트로 보는 표입니다.',
  ),
  GrammarGlossaryEntry(
    term: '-ed 규칙',
    definition: '많은 규칙동사의 과거형·과거분사입니다. walk – walked – walked',
  ),
  GrammarGlossaryEntry(
    term: 'AAA·ABB·ABC',
    definition:
        '같은 모양끼리 묶는 학습용 분류입니다. cut–cut–cut / buy–bought–bought / go–went–gone',
  ),
  GrammarGlossaryEntry(
    term: '함정',
    definition: '불규칙에 -ed를 붙인 형태입니다. cutted, goed, buyed, writed',
  ),
];

const b19Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '영어가 동사 모양을 바꿔 과거 시제의 자리(과거형)와 완료·수동·결과 등에 쓰이는 자리(과거분사)를 구분함을 이해합니다.',
      '-ed가 지금의 일반 규칙임을 잡고, walk – walked – walked처럼 평범한 동사는 이 표를 씀을 확인합니다.',
      '불규칙을 하나씩만 외우지 않고 AAA / ABB / ABC / ABA / AAC처럼 같은 모양끼리 묶습니다.',
      '많은 불규칙 동사에 영어의 오래된 변화 방식이 남아 있음을 이해하고, 모음 변화나 -en/-n 같은 옛 과거분사 표지를 가볍게 살펴봅니다.',
      'cutted / goed / buyed / writed 같은 함정을 피해 과거형·과거분사 자리를 골라 문장을 만듭니다.',
      '한 줄 정리 : 많은 규칙동사 = -ed. 불규칙동사 = 원형·과거·과거분사를 한 세트로.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '분사2에서 과거형 자리와 과거분사 자리를 갈랐습니다. 규칙 동사는 두 자리가 둘 다 -ed라 형태만으로는 안 갈립니다. 불규칙은 형태가 갈라져서, 자리를 맞추려면 세 칸을 한 세트로 알아야 합니다.',
      '<<walk – walked – walked>>  →  일반 규칙. -ed',
      '<<cut – cut – cut>>  →  세 칸이 같음. cutted는 함정',
      '<<go – went – gone>>  →  셋이 모두 다름. goed는 함정',
      '한 줄 정리 : 3단변화 = 원형(A) · 과거(B) · 과거분사(C). 같은 모양끼리 묶으면 이유가 보입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 왜 원형·과거·과거분사를 한 세트로 익히나',
    paragraphs: [
      '영어는 동사 모양을 바꿔 과거 시제의 핵심 동사 자리에는 과거형을, 완료·수동·명사 수식 등의 자리에는 과거분사를 사용합니다.',
      '많은 규칙동사는 과거형과 과거분사에 -ed를 사용합니다. walk – walked – walked, open – opened – opened, play – played – played처럼 두 칸의 모양이 같을 수 있습니다. 이 -ed 패턴이 현대 영어의 대표적인 규칙입니다.',
      '그런데 go, buy, cut, write처럼 -ed 규칙을 따르지 않는 불규칙동사가 있습니다. 많은 불규칙 형태는 영어의 오래된 변화 방식이 남은 것이며, 자주 쓰이는 동사일수록 이런 옛 형태가 오래 유지된 경우가 많습니다. 이런 동사는 세 모양을 한 세트로 익힙니다.',
      '한 줄 정리 : -ed는 대표적인 규칙. 불규칙동사는 세 칸을 한 세트로.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. AAA · ABB · ABC · ABA · AAC',
    paragraphs: [
      '불규칙을 하나씩만 외우면 금방 섞입니다. 같은 ‘모양’끼리 묶으면 기억하기 쉬워집니다. 단어 훈련소 3단변화 탭의 AAA1, ABB1 같은 이름이 바로 이 분류입니다. 이 묶음은 학습을 돕는 형태 분류이며, 모든 동사가 같은 역사적 이유로 변했다는 뜻은 아닙니다.',
      'AAA  세 칸이 같음  →  cut–cut–cut, put–put–put, hit–hit–hit',
      'ABB  과거 = 과거분사  →  buy–bought–bought, think–thought–thought',
      'ABC  셋이 모두 다름  →  go–went–gone, write–wrote–written, break–broke–broken',
      'ABA  원형 = 과거분사  →  come–came–come, run–ran–run',
      'AAC  원형 = 과거, 분사만 다름  →  beat–beat–beaten',
      'AAA에는 cut–cut–cut처럼 세 형태가 같게 굳은 동사가 있습니다. ABC에는 모음이 바뀌거나 과거분사에 -en/-n 같은 오래된 표지가 남은 동사가 많습니다. -en/-n은 일부 동사에 남아 있는 오래된 과거분사 표지입니다.',
      '한 줄 정리 : 같은 모양끼리 모으면 불규칙을 낱개가 아니라 패턴으로 기억할 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 왜 -ed를 안 쓰는 동사가 남았나',
    paragraphs: [
      '현대 영어에서는 -ed가 대표적인 규칙이지만, 오래전 영어에는 여러 가지 과거·과거분사 변화 방식이 있었습니다. 그중 일부가 오늘날 불규칙 형태로 남아 있습니다.',
      '① 자주 쓰이는 오래된 동사에는 옛 형태가 오래 유지된 경우가 많습니다. go, be, have, come처럼 매우 자주 쓰는 동사에서 불규칙 형태를 쉽게 만납니다.',
      '② 모음을 바꾸는 오래된 변화 방식도 남아 있습니다. sing–sang–sung, drink–drank–drunk처럼 가운데 모양이 달라집니다.',
      '③ 일부 과거분사에는 오래된 -en/-n 표지가 남아 있습니다. write–written, eat–eaten, break–broken처럼 세 번째 칸을 기억하는 단서가 됩니다.',
      '④ cut–cut–cut, put–put–put, hit–hit–hit처럼 세 칸이 같은 동사도 있습니다. 현대 영어에서는 이 형태가 불규칙 변화로 굳어 있으므로 cutted·putted·hitted를 새로 만들지 않습니다.',
      '한 줄 정리 : 많은 규칙동사는 -ed를 쓰고, 불규칙동사는 오래된 변화 방식이 남은 세 칸을 한 세트로 익힙니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 함정 형태',
    paragraphs: [
      '규칙에 익숙해지면 불규칙에도 -ed를 붙이려 합니다. cutted, goed, buyed, writed가 대표적인 함정입니다.',
      'cutted  →  cut – cut – cut',
      'goed / wented  →  go – went – gone',
      'buyed  →  buy – bought – bought',
      'writed  →  write – wrote – written',
      'catched  →  catch – caught – caught',
      'eated  →  eat – ate – eaten',
      '단어 훈련소 3단변화에서 원형·과거·과거분사를 한 세트로 익히면, 분사2에서 배운 “과거형 자리 vs 과거분사 자리”와 맞춰 쓸 수 있습니다. 분사구문은 뒤 순환입니다.',
      '한 줄 정리 : 함정은 -ed를 불규칙에 붙인 형태입니다. 세 칸을 통째로 보면 구분됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 원리',
    paragraphs: ['-ed 규칙과 불규칙 세 칸을 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b19-a1',
        prompt: '설명으로 옳은 것은?',
        sentence: 'walk – walked – walked',
        options: [
          '불규칙이라 통째로만 외운다',
          '-ed 규칙의 일반 형태이다',
          'cutted와 같은 함정이다',
          '분사구문이다',
        ],
        correctIndex: 1,
        explanation: 'walk처럼 평범한 동사는 -ed 표를 씁니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b19-a2',
        prompt: '다음 설명은 맞을까요?',
        sentence: '많은 불규칙동사는 영어의 오래된 변화 방식이 남아 있는 형태이다.',
        correctIsO: true,
        explanation: '많은 불규칙동사는 오래된 변화 방식이 남아 있는 형태입니다.',
      ),
      GrammarMcProblem(
        id: 'b19-a3',
        prompt: 'cut의 과거형·과거분사에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'cut',
        options: [
          '형용사라 과거형이 없다',
          '세 형태가 모두 cut이다',
          '현재분사만 있는 동사이다',
          '조동사라 3단변화가 없다',
        ],
        correctIndex: 1,
        explanation:
            'cut은 불규칙동사이며 세 형태가 cut–cut–cut으로 같습니다. 끝소리 때문에 -ed를 못 붙이는 일반 규칙이 있는 것은 아닙니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b19-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '모든 동사의 과거형과 과거분사는 -ed를 붙여서 만든다.',
        correctIsO: false,
        explanation: '규칙동사는 보통 -ed를 쓰지만, 불규칙동사는 별도의 과거형·과거분사를 익혀야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 묶음 고르기',
    paragraphs: ['AAA / ABB / ABC / ABA / AAC를 고릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b19-b1',
        prompt: 'cut – cut – cut의 구조는?',
        sentence: 'cut',
        options: ['ABC', 'AAA', 'ABB', 'cutted가 과거분사'],
        correctIndex: 1,
        explanation: 'AAA. 세 칸이 같습니다. cutted는 함정입니다.',
      ),
      GrammarMcProblem(
        id: 'b19-b2',
        prompt: 'go – went – gone의 구조는?',
        sentence: 'go',
        options: ['AAA', 'ABB', 'ABC', 'ABA'],
        correctIndex: 2,
        explanation: 'ABC. 원형·과거·분사가 모두 다릅니다.',
      ),
      GrammarMcProblem(
        id: 'b19-b3',
        prompt: 'buy – bought – bought의 구조는?',
        sentence: 'buy',
        options: ['AAA', 'ABB', 'ABC', 'AAC'],
        correctIndex: 1,
        explanation: 'ABB. 과거와 과거분사가 같습니다.',
      ),
      GrammarMcProblem(
        id: 'b19-b4',
        prompt: 'come – came – come의 구조는?',
        sentence: 'come',
        options: ['ABC', 'ABB', 'ABA', 'AAA'],
        correctIndex: 2,
        explanation: 'ABA. 원형과 과거분사가 같습니다.',
      ),
      GrammarMcProblem(
        id: 'b19-b5',
        prompt: 'beat – beat – beaten의 구조는?',
        sentence: 'beat',
        options: ['AAA', 'ABB', 'AAC', 'ABA'],
        correctIndex: 2,
        explanation: 'AAC. 원형과 과거가 같고 분사만 다릅니다.',
      ),
      GrammarMcProblem(
        id: 'b19-b6',
        prompt: 'write – wrote – written의 구조는?',
        sentence: 'write',
        options: ['AAA', 'ABB', 'ABC', 'ABA'],
        correctIndex: 2,
        explanation: 'ABC. written에 옛 표 -en이 남습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 함정',
    paragraphs: ['cutted / goed / buyed / catched / eated를 가릅니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'b19-c1',
        prompt: '올바른 3단변화는?',
        sentence: 'go',
        options: [
          'go – goed – gone',
          'go – went – gone',
          'go – wented – gone',
          'go – go – goed',
        ],
        correctIndex: 1,
        explanation: 'go – went – gone. goed / wented는 함정입니다.',
      ),
      GrammarMcProblem(
        id: 'b19-c2',
        prompt: '올바른 3단변화는?',
        sentence: 'buy',
        options: [
          'buy – buyed – buyed',
          'buy – bought – bought',
          'buy – bought – buyed',
          'buy – buy – bought',
        ],
        correctIndex: 1,
        explanation: 'buy – bought – bought. buyed는 함정입니다.',
      ),
      GrammarMcProblem(
        id: 'b19-c3',
        prompt: '이 3단변화는?',
        sentence: 'cut – cutted – cutted',
        options: [
          'cutted가 들어가도 올바른 AAA형 변화이다',
          '틀린 형태이다. cut–cut–cut이 맞다',
          '세 형태가 모두 다른 ABC형 변화이다',
          '-ed를 규칙처럼 붙인 올바른 변화의 정석이다',
        ],
        correctIndex: 1,
        explanation: 'cut–cut–cut이 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b19-c4',
        prompt: '이 3단변화는?',
        sentence: 'catch – catched – catched',
        options: [
          '올바른 ABB 변화이다',
          '틀렸고 caught가 맞다',
          '올바른 AAA 변화이다',
          '올바른 AAC 변화이다',
        ],
        correctIndex: 1,
        explanation: 'catch–caught–caught이 맞습니다.',
      ),
      GrammarMcProblem(
        id: 'b19-c5',
        prompt: '올바른 3단변화는?',
        sentence: 'eat',
        options: [
          'eat – eated – eated',
          'eat – ate – eaten',
          'eat – ate – ate만 가능',
          'eat – eat – eaten이 AAA',
        ],
        correctIndex: 1,
        explanation: 'eat – ate – eaten. eated는 함정입니다.',
      ),
      GrammarMcProblem(
        id: 'b19-c6',
        prompt: 'put – put – put에 대한 설명으로 알맞은 것은?',
        sentence: 'put',
        options: ['putted가 과거이다', '올바른 AAA이다', 'ABB이다', 'ABC이다'],
        correctIndex: 1,
        explanation: 'putted는 함정입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '많은 규칙동사는 -ed를 사용하고, 불규칙동사는 원형·과거·과거분사를 한 세트로 익힙니다. cutted / goed / buyed는 함정입니다.',
      '다음 단원 예고 · 동명사1: 동사를 명사처럼 쓰는 방법을 봅니다. 현재분사와 하는 일을 구분합니다.',
    ],
  ),
];
