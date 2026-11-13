import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// D-49 지각동사1 · D-49B 지각동사2 · D-49C 지각동사3
/// 원고: Downloads/44–46_지각동사1–3_내용정리_개정최종본.docx
/// 맵 unitIndex 124–126 · IDs: E-GR-D-49 / D-49B / D-49C
/// Word 번호 44–46 · Word 헤더 E-GR-B-30~B-32는 쓰지 않음.

const grammarPerceptionLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-49-T',
    unitIndex: 47,
    kind: GrammarNodeKind.theory,
    titleKo: '47 지각동사1',
    subtitleKo: '목적어가 하는 행동을 보고·듣고·느끼다',
    goalKo:
        'see / hear / watch / feel이 목적어가 하는 행동을 지각하는 5형식임을 이해합니다. '
        '동사원형은 전체 행동, V-ing는 진행 중 이미지입니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-49-P',
    unitIndex: 47,
    kind: GrammarNodeKind.practice,
    titleKo: '47 연습문제',
    subtitleKo: '보고·듣고·느끼기 작문',
    goalKo: '지각동사 + 목적어 + 원형/V-ing로 짧은 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-49B-T',
    unitIndex: 48,
    kind: GrammarNodeKind.theory,
    titleKo: '48 지각동사2',
    subtitleKo: '목적어가 행동을 받는 경우 · V / V-ing / p.p.',
    goalKo:
        'O + p.p.는 목적어가 행동을 받거나 결과 상태에 놓인 관계임을 가릅니다. '
        '목적격보어의 수동 관계와 문장 전체의 수동태, be seen/heard + to V를 구분합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-49B-P',
    unitIndex: 48,
    kind: GrammarNodeKind.practice,
    titleKo: '48 연습문제',
    subtitleKo: '받는가 · 상태인가 · 수동태인가 작문',
    goalKo: 'V / V-ing / p.p.와 be seen to V를 가려 문장을 세웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-49C-T',
    unitIndex: 49,
    kind: GrammarNodeKind.theory,
    titleKo: '49 지각동사3',
    subtitleKo: '감각동사와 지각동사 · 2형식과 5형식 비교',
    goalKo:
        'look / sound / smell / taste / feel의 2형식 주격보어와 '
        'see / hear / watch / feel의 5형식 목적격보어를 역할로 구분합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-49C-P',
    unitIndex: 49,
    kind: GrammarNodeKind.practice,
    titleKo: '49 연습문제',
    subtitleKo: '주어 상태인가 · 목적어 행동인가 작문',
    goalKo: '2형식 감각동사와 5형식 지각동사를 가려 짧은 문장을 세웁니다.',
  ),
];

const d49Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '지각동사',
    definition: '보다·듣다·지켜보다·느끼다. 목적어가 하는 행동까지 한 문장에 담습니다. see/hear/watch/feel',
  ),
  GrammarGlossaryEntry(
    term: '원형부정사',
    definition: 'to 없이 쓰인 동사원형 목적격보어. 목적어의 행동 전체 이미지입니다. I saw him run',
  ),
  GrammarGlossaryEntry(
    term: 'O + V-ing',
    definition: '목적어의 진행 중인 행동 이미지입니다. I saw him running',
  ),
];

const d49Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '지각동사가 주어의 행동만 말하는 것이 아니라, 목적어가 하는 행동을 주어가 보고·듣고·느끼는 관계를 나타냄을 이해합니다.',
      'see / hear / watch / feel 뒤에서 목적어와 목적격보어가 어떤 관계를 만드는지 이해합니다.',
      '목적어가 바깥에서는 지각동사의 목적어이면서, 안쪽에서는 뒤 행동의 의미상 주어가 됨을 이해합니다.',
      '목적어 뒤 동사원형은 전체 행동, V-ing는 진행 중인 행동 이미지라는 대표 차이를 이해합니다.',
      '문장의 시제와 주어 일치는 앞의 지각동사가 담당하고, 뒤의 동사원형·V-ing는 목적격보어로 목적어의 행동을 설명합니다.',
      '한 줄 정리 : 지각동사는 ‘누가 → 누구의 어떤 행동을 보고·듣고·느꼈는가’를 한 문장 안에 나타냅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '지각동사는 사람이나 사물을 단순히 지각하는 것에서 더 나아가, 그 대상이 어떤 행동을 하는지까지 한 문장에 담을 수 있습니다.',
      '<<I saw him.>>  →  그를 보았다. <<I saw him run.>>  →  him이 run하는 행동까지 보았다.',
      '문장 전체에서는 I가 saw의 주어이고 him이 목적어입니다. 안쪽 행동 관계에서는 him이 run의 주체입니다.',
      '<<I saw him running.>>  →  running은 him의 진행 중인 행동 이미지를 보여 줍니다.',
      '한 줄 정리 : 지각동사 + 목적어 + 목적격보어 = 목적어의 행동까지 지각한 구조.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 일반 문장과 지각동사 문장을 비교하기',
    paragraphs: [
      '일반 문장: <<He ran across the street.>>  →  He → ran. He가 직접 행동합니다.',
      '지각동사 문장: <<I saw him run across the street.>>  →  I → saw → him / him → run.',
      '<<I heard her sing.>>  →  her는 heard의 목적어이면서 sing의 의미상 주어입니다.',
      '<<We watched the children play.>>  →  the children이 실제로 play합니다.',
      '한 줄 정리 : 지각동사 문장에서는 목적어가 뒤 행동의 의미상 주어가 됩니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49-a1',
        prompt: '문장의 핵심 동사는?',
        sentence: 'I saw him run.',
        options: ['saw', 'him', 'run', 'I'],
        correctIndex: 0,
        explanation: '시제는 saw가 나타내며 문장의 핵심 동사입니다.',
      ),
      GrammarMcProblem(
        id: 'd49-a2',
        prompt: '실제로 run하는 사람은?',
        sentence: 'I saw him run.',
        options: ['I', 'him', 'saw', '아무도 아님'],
        correctIndex: 1,
        explanation: 'him은 saw의 목적어이면서 run의 의미상 주어입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd49-a3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '지각동사 + 목적어 + 동사원형 구조에서는 목적어가 뒤 행동을 한다.',
        correctIsO: true,
        explanation: '뒤 행동은 목적어가 하는 관계가 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 왜 목적어 뒤에 또 하나의 동사가 올까?',
    paragraphs: [
      '<<I saw him.>>이라고 하면 ‘그를 보았다’는 사실만 알 수 있습니다. 무엇을 하고 있는 그를 보았는지까지 말하려면 목적어 뒤에 행동을 덧붙여야 합니다.',
      '<<I saw him open the door.>>  →  open the door가 him이 한 행동을 구체적으로 보여 줍니다.',
      '목적어 뒤의 동사 형태는 새로운 독립 문장을 시작하는 것이 아니라, 그 목적어가 어떤 행동을 했는지를 보충 설명하는 목적격보어입니다.',
      '바깥: I → saw → him / 안쪽: him → open → the door. She → heard → me / me → call.',
      '한 줄 정리 : 목적어 뒤의 동사 형태는 ‘그 목적어가 무엇을 하는가’를 보여 주는 목적격보어입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 왜 동사원형을 사용할까?',
    paragraphs: [
      '독립된 문장의 핵심 동사는 시제와 주어에 따라 형태가 바뀝니다. <<He runs every morning.>> / <<He ran yesterday.>>',
      '지각동사 문장에서는 시제와 주어 일치를 앞의 지각동사가 담당합니다.',
      '<<I see him run.>>  →  현재는 see. <<I saw him run.>>  →  과거는 saw. run은 그대로입니다.',
      '뒤의 run은 독립된 핵심 동사가 아니므로 자체적으로 현재·과거·3인칭 단수 형태를 표시하지 않습니다. 학교 문법에서는 이렇게 to 없이 쓰인 동사원형을 원형부정사라고 부릅니다.',
      '한 줄 정리 : 문장의 시제는 지각동사가 담당하고, 목적어의 행동은 시제가 없는 동사원형으로 나타낼 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49-b1',
        prompt: '과거를 나타내는 말은?',
        sentence: 'I saw him run yesterday.',
        options: ['saw', 'run', 'him', 'yesterday만'],
        correctIndex: 0,
        explanation: '문장의 시제는 saw가 담당합니다.',
      ),
      GrammarMcProblem(
        id: 'd49-b2',
        prompt: '지각동사 뒤의 동사원형에 대한 설명으로 알맞은 것은?',
        sentence: 'I saw him run.',
        options: [
          '독립된 핵심 동사라 자체 시제를 표시함',
          '목적어의 행동을 나타내는 시제 없는 목적격보어',
          '항상 명사를 꾸밈',
          '과거분사',
        ],
        correctIndex: 1,
        explanation: '뒤 동사는 목적어의 행동 내용을 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'd49-b3',
        prompt: '학교 문법에서 see + O + 동사원형의 동사원형을 무엇이라고 부를 수 있나요?',
        sentence: 'I saw him run.',
        options: ['원형부정사', '동명사', '과거분사', '접속사'],
        correctIndex: 0,
        explanation: 'to 없이 쓰인 동사원형 목적격보어를 원형부정사라고 부릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 동사원형과 V-ing는 무엇이 다를까?',
    paragraphs: [
      '<<I saw him cross the street.>>  →  cross라는 행동을 하나의 전체 행동으로 지각하는 대표 이미지입니다.',
      '<<I saw him crossing the street.>>  →  crossing은 진행 중인 행동 이미지를 보여 줍니다.',
      '<<I heard her sing a song.>> 행동 자체에 초점. <<I heard her singing a song.>> 진행되는 모습·소리에 초점.',
      '다만 ‘동사원형 = 처음부터 끝까지 100% 지각함’처럼 절대 규칙으로 외우지는 않습니다. 문맥에 따라 차이가 흐려질 수 있으므로 대표적인 의미 차이로 이해합니다.',
      '한 줄 정리 : 동사원형은 전체 행동, V-ing는 진행 중인 행동 이미지에 초점을 두는 경우가 많습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49-c1',
        prompt: 'crossing의 대표 이미지는?',
        sentence: 'I saw him crossing the street.',
        options: ['진행 중인 행동', '완료된 결과', '미래 계획', '수동 관계'],
        correctIndex: 0,
        explanation: 'crossing은 진행 중인 행동 이미지를 보여 줍니다.',
      ),
      GrammarMcProblem(
        id: 'd49-c2',
        prompt: '대표 이미지로 알맞은 것은?',
        sentence: 'I saw him cross the street.',
        options: ['행동 전체를 하나로 지각', '진행 중인 장면만 강조', '수동으로 당한 일', '상태만 설명하는 말'],
        correctIndex: 0,
        explanation: '동사원형은 전체 행동에 초점을 두는 경우가 많습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd49-c3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '동사원형은 항상 행동을 처음부터 끝까지 100% 보았다는 뜻이다.',
        correctIsO: false,
        explanation: '대표 의미 차이이지 절대 규칙은 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. see / hear / watch / feel',
    paragraphs: [
      'see 보다: <<I saw him leave.>>  hear 듣다: <<I heard her sing.>>',
      'watch 지켜보다: <<We watched them play.>>  feel 느끼다: <<I felt the ground shake.>>',
      '네 동사는 지각 방법은 다르지만, 목적어 뒤에 그 목적어가 하는 행동을 목적격보어로 붙일 수 있다는 점이 같습니다.',
      '한 줄 정리 : see / hear / watch / feel + O + V 또는 V-ing로 목적어의 행동을 함께 지각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 현재분사에서 배운 -ing와 자리 비교',
    paragraphs: [
      '<<I saw a running dog.>>  →  running이 dog 바로 앞에서 명사를 설명하는 현재분사입니다.',
      '<<I saw the dog running.>>  →  running이 목적격보어 자리에서 the dog의 행동을 설명합니다.',
      '형태는 같은 -ing라도 자리를 먼저 봐야 합니다. 명사 바로 옆에서 수식하는지, 목적어 뒤에서 그 목적어의 행동을 설명하는지에 따라 역할이 달라집니다.',
      '한 줄 정리 : 같은 -ing라도 명사 수식인지 목적격보어인지 자리를 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 사역동사와 지각동사는 같은 5형식, 다른 관계',
    paragraphs: [
      '<<I made him leave.>>  →  주어가 목적어의 행동에 영향을 주어 leave하게 만듭니다.',
      '<<I saw him leave.>>  →  주어는 목적어가 leave하는 행동을 지각합니다.',
      '둘 다 S + V + O + 목적격보어의 5형식이지만, 앞동사의 의미가 목적어와 뒤 행동의 관계를 결정합니다.',
      '한 줄 정리 : 같은 5형식이라도 사역은 행동에 영향을 주고, 지각은 행동을 받아들여 인식합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 뒤 동사는 원래의 성질을 유지합니다',
    paragraphs: [
      '<<I heard her sing the song beautifully.>>  →  안쪽에서는 her → sing → the song, beautifully → sing 관계가 남아 있습니다.',
      '<<We watched them play soccer in the park.>>  →  play → soccer, in the park → play 관계가 유지됩니다.',
      '목적격보어가 동사원형이나 V-ing가 되어도, 그 안쪽 동사는 원래 동사처럼 목적어·부사·전치사구를 데리고 올 수 있습니다.',
      '한 줄 정리 : 바깥에서는 목적격보어, 안쪽에서는 원래 동사의 목적어·부사 관계가 유지됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 동사를 찾습니다. → see / hear / watch / feel처럼 시제를 가진 지각동사가 무엇인지 봅니다.',
      '② 그 지각동사의 목적어를 찾습니다. → 누구 또는 무엇을 지각했는지 확인합니다.',
      '③ 목적어 뒤의 동사원형 또는 V-ing를 찾고, ‘O가 V한다’는 안쪽 관계가 성립하는지 봅니다.',
      '④ 동사원형이면 전체 행동, V-ing면 진행 중 이미지에 초점이 있는 대표 관계인지 확인합니다.',
      '⑤ 뒤 동사 안에 목적어·부사·전치사구가 있다면 원래 동사의 관계대로 묶습니다.',
      '한 줄 정리 : 핵심 지각동사 → 목적어 → 목적어의 행동 → V/V-ing 이미지 → 안쪽 동사 관계 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 자리와 관계',
    paragraphs: ['앞에서 본 자리를 한 번에 확인해 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49-d1',
        prompt: 'running은?',
        sentence: 'I saw a running dog.',
        options: [
          'dog를 꾸미는 현재분사',
          'dog의 행동을 보충하는 목적격보어',
          '시제를 표시하는 문장의 핵심 동사',
          '이미 끝난 일을 나타내는 과거형',
        ],
        correctIndex: 0,
        explanation: 'running이 명사 dog를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd49-d2',
        prompt: 'running은?',
        sentence: 'I saw the dog running.',
        options: [
          '목적어 dog의 행동을 설명하는 목적격보어',
          'running이 명사 dog보다 앞에 놓인 형용사이다',
          '이 문장에서 시제를 담당하는 핵심 동사',
          '앞의 dog와 뒤 동사를 이어 주는 접속사',
        ],
        correctIndex: 0,
        explanation: '목적어 뒤에서 dog의 행동을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd49-d3',
        prompt: '두 문장의 공통점은?',
        sentence: 'I made him leave. / I saw him leave.',
        options: [
          '둘 다 목적어 + 동사원형의 5형식',
          'make와 see의 의미 관계까지 서로 같다',
          '두 문장 모두 목적어가 행동을 받는 수동태이다',
          '뒤의 leave가 둘 다 앞 명사를 수식한다',
        ],
        correctIndex: 0,
        explanation: '구조는 비슷하지만 앞동사의 의미 관계는 다릅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '지각동사는 주어가 목적어가 하는 행동을 보고·듣고·느끼는 관계를 나타냅니다. 목적어는 뒤 행동의 의미상 주어가 되며, 동사원형은 행동 전체를, V-ing는 진행 중인 행동 이미지를 나타내는 경우가 많습니다.',
    ],
  ),
];

const d49bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: 'O + p.p.',
    definition: '목적어가 뒤 행동을 받거나 결과 상태에 놓입니다. I heard my name called',
  ),
  GrammarGlossaryEntry(
    term: '수동 관계 ≠ 수동태',
    definition: '목적격보어 p.p.는 O와 p.p.의 관계. 문장 전체 수동태는 핵심이 be + p.p.입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'be seen/heard + to V',
    definition: '지각동사 + O + 원형의 수동입니다. He was seen to enter the building',
  ),
];

const d49bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '지각동사 뒤 목적격보어로 과거분사(p.p.)가 올 때, 목적어가 뒤 행동을 하는 쪽이 아니라 행동을 받거나 결과 상태에 놓인 쪽임을 이해합니다.',
      'O + V / O + V-ing / O + p.p.를 목적어와 뒤말의 관계로 비교합니다.',
      '과거분사 목적격보어가 만드는 수동 관계와 문장 전체의 수동태를 구분합니다.',
      '과거분사가 단순히 ‘받은 행동’만이 아니라, 그 행동 뒤의 결과·상태 이미지를 나타낼 수도 있음을 이해합니다.',
      '지각동사 문장 자체가 수동태가 될 때 원형부정사가 to부정사로 바뀌는 대표 구조를 이해합니다.',
      '한 줄 정리 : 지각동사 뒤의 목적격보어는 목적어가 행동하는지, 진행 중인지, 행동을 받는지를 보여 줍니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '지각동사1에서는 목적어가 뒤 행동의 의미상 주어가 되는 관계를 배웠습니다. <<I heard her sing.>> her → sing.',
      '하지만 과거분사가 오면 관계의 방향이 달라질 수 있습니다.',
      '<<I heard my name called.>>  →  my name ← called. my name은 부르는 주체가 아니라 불림을 받는 대상입니다.',
      '따라서 지각동사 뒤의 형태를 판단할 때는 단순히 V / V-ing / p.p.의 모양만 보는 것이 아니라, 목적어가 그 행동을 하는지 받는지를 먼저 봐야 합니다.',
      '한 줄 정리 : O → V / V-ing인지, O ← p.p.인지 관계의 방향을 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. O + p.p. · 목적어가 행동을 받는 경우',
    paragraphs: [
      '<<I heard my name called.>>  →  my name ← called.',
      '<<We saw the man surrounded by reporters.>>  →  the man ← surrounded.',
      '<<I felt my arm pulled.>>  →  my arm ← pulled.',
      '이 구조에서도 문장의 핵심 동사는 heard / saw / felt입니다. called / surrounded / pulled는 목적어가 어떤 상태나 관계에 놓여 있는지를 설명하는 목적격보어입니다.',
      '한 줄 정리 : O + p.p. = 목적어가 뒤 행동을 받거나 그 결과 상태에 놓인 관계.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49b-a1',
        prompt: 'called의 역할은?',
        sentence: 'I heard my name called.',
        options: ['목적격보어', '핵심 동사', '현재분사', '접속사'],
        correctIndex: 0,
        explanation: 'called는 my name과 수동 관계를 만듭니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-a2',
        prompt: '실제로 call의 행동을 받는 것은?',
        sentence: 'I heard my name called.',
        options: ['I', 'my name', 'heard', 'called'],
        correctIndex: 1,
        explanation: 'my name이 불림을 받는 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-a3',
        prompt: '관계로 알맞은 것은?',
        sentence: 'We saw the man surrounded by reporters.',
        options: [
          'the man → surround',
          'the man ← surrounded',
          'reporters ← the man',
          'saw → surrounded',
        ],
        correctIndex: 1,
        explanation: 'the man은 둘러싸임을 받는 대상입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. V / V-ing / p.p. 세 형태를 한 번에 비교',
    paragraphs: [
      '<<I heard her sing.>>  →  her → sing. 목적어가 하는 행동 전체.',
      '<<I heard her singing.>>  →  her → singing. 진행 중 행동.',
      '<<I heard my name called.>>  →  my name ← called. 받은 행동 또는 결과 상태.',
      '세 구조를 구분하는 가장 좋은 질문은 ‘목적어가 뒤 행동을 하는가, 아니면 그 행동을 받는가?’입니다.',
      '한 줄 정리 : V / V-ing는 목적어가 행동하는 쪽, p.p.는 목적어가 행동을 받는 쪽의 대표 관계입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49b-b1',
        prompt: 'her와 singing의 관계는?',
        sentence: 'I heard her singing.',
        options: ['her → singing', 'her ← singing', 'singing → heard', '수동태'],
        correctIndex: 0,
        explanation: 'her가 노래하고 있는 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-b2',
        prompt: 'my name과 called의 관계는?',
        sentence: 'I heard my name called.',
        options: [
          'my name → called',
          'my name ← called',
          'called → heard',
          '능동태',
        ],
        correctIndex: 1,
        explanation: 'my name은 불림을 받습니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-b3',
        prompt: 'O + p.p.의 대표 이미지로 가장 가까운 것은?',
        sentence: 'I heard my name called.',
        options: [
          'O가 행동의 주체',
          'O가 행동을 받거나 결과 상태에 놓임',
          'O가 항상 미래 행동을 함',
          'O가 문장의 주어',
        ],
        correctIndex: 1,
        explanation: 'p.p.는 받은 일·결과 상태 쪽의 이미지입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 수동 관계와 문장 전체의 수동태는 다릅니다',
    paragraphs: [
      '과거분사가 보인다고 문장 전체가 수동태인 것은 아닙니다.',
      '<<I heard my name called.>>  →  핵심 동사는 heard. called는 my name과 수동 관계를 만드는 목적격보어입니다.',
      '<<My name was called.>>  →  was called가 문장의 핵심이므로 문장 전체가 수동태입니다.',
      '한 줄 정리 : 수동 관계 ≠ 항상 수동태. 문장의 핵심이 be + p.p.인지 따로 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49b-c1',
        prompt: '문장 전체 핵심 동사는?',
        sentence: 'I heard my name called.',
        options: ['heard', 'called', 'my name', 'was called'],
        correctIndex: 0,
        explanation: 'called는 목적격보어입니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-c2',
        prompt: '문장 전체 수동태인 이유는?',
        sentence: 'My name was called.',
        options: [
          'my name 뒤에 p.p.가 있어서',
          'was called가 문장의 핵심을 이루어서',
          'called가 목적격보어라서',
          'see가 생략되어서',
        ],
        correctIndex: 1,
        explanation: 'be + p.p.가 핵심 동사 구조입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd49b-c3',
        prompt: '다음 설명은 맞을까요?',
        sentence: '목적어 + p.p.가 보이면 문장 전체는 항상 수동태이다.',
        correctIsO: false,
        explanation: '목적어와 p.p.의 수동 관계일 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 과거분사는 받은 행동과 결과 상태를 함께 보여 줄 수 있습니다',
    paragraphs: [
      '<<I saw the door closed.>>  →  closed는 문이 닫힌 결과 상태를 나타낼 수 있습니다.',
      '<<We saw the man surrounded by reporters.>>  →  둘러싸인 관계와 그 상태를 함께 보여 줍니다.',
      '<<I found the window broken.>>  →  broken은 깨진 결과 상태를 설명합니다. find는 지각동사가 아니라 일반 5형식입니다.',
      '문맥에 따라 ‘행동을 받는 순간’보다 ‘그 결과 어떤 상태인가’가 더 중요할 수 있습니다.',
      '한 줄 정리 : p.p. = 받은 행동만이 아니라, 그 뒤의 결과·상태 이미지까지 나타낼 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 지각동사 문장 자체가 수동태가 되면',
    paragraphs: [
      '<<People saw him enter the building.>>  →  능동 saw + him + enter.',
      '<<He was seen to enter the building.>>  →  수동 was seen + to enter.',
      '<<They heard her sing.>> / <<She was heard to sing.>>',
      '여기서 to V는 I heard my name called.의 목적격보어 p.p.와 다른 구조입니다. 문장 핵심이 be seen/heard입니다.',
      '한 줄 정리 : 능동의 지각동사 + O + 원형부정사는 수동에서 be seen/heard + to V 형태로 나타날 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 두 종류의 ‘수동’을 구분하기',
    paragraphs: [
      '지각동사 + O + p.p.: <<I heard my name called.>>  →  O와 p.p. 사이가 수동 관계. 핵심은 heard.',
      '지각동사 문장 자체의 수동태: <<She was heard to sing.>>  →  hear라는 문장 핵심 동사가 수동태.',
      '두 구조는 겉으로 p.p.가 보인다는 점 때문에 혼동하기 쉽지만, 핵심 동사가 무엇인지 보면 구분할 수 있습니다.',
      '한 줄 정리 : 목적격보어의 p.p.인지, 핵심 동사의 be + p.p.인지 먼저 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 지각동사를 찾습니다. → see / hear / watch / feel 또는 그 수동형인지 확인합니다.',
      '② 목적어가 있다면 그 목적어와 뒤 목적격보어를 묶고, V / V-ing / p.p. 중 무엇인지 확인합니다.',
      '③ V / V-ing라면 O가 행동의 주체인지, p.p.라면 O가 행동을 받거나 결과 상태에 놓이는지 봅니다.',
      '④ p.p.가 보여도 문장 전체의 핵심이 be + p.p.인지 따로 확인하여 수동태 여부를 판단합니다.',
      '⑤ 문장 자체가 지각동사의 수동태라면 be seen/heard + to V 구조인지 확인합니다.',
      '한 줄 정리 : 핵심 동사 → 목적어 → 목적격보어 형태 → O-C 관계 → 문장 전체의 수동태 여부 순서로 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 지각동사의 수동태',
    paragraphs: ['앞에서 본 관계를 한 번에 확인해 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49b-d1',
        prompt: '자연스러운 수동형은?',
        sentence: 'People saw him enter the building.',
        options: [
          'He was seen enter the building.',
          'He was seen to enter the building.',
          'He seen to enter the building.',
          'He was saw entering the building.',
        ],
        correctIndex: 1,
        explanation: '지각동사의 원형부정사는 수동에서 to V가 나타납니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-d2',
        prompt: '수동형으로 알맞은 것은?',
        sentence: 'They heard her sing.',
        options: [
          'She was heard to sing.',
          'She was heard sing.',
          'She heard to sing.',
          'She was hearing sing.',
        ],
        correctIndex: 0,
        explanation: 'be heard + to V 형태입니다.',
      ),
      GrammarMcProblem(
        id: 'd49b-d3',
        prompt: '수동태의 핵심 동사는?',
        sentence: 'She was heard to sing.',
        options: ['was heard', 'to sing', 'sing', 'She'],
        correctIndex: 0,
        explanation: 'hear 자체가 수동태가 되었습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '지각동사 뒤에서 V와 V-ing는 목적어가 행동하는 쪽, p.p.는 목적어가 행동을 받거나 결과 상태에 놓인 쪽을 나타내는 경우가 많습니다. 목적격보어의 수동 관계와 문장 전체의 수동태는 구분하며, 지각동사 문장 자체가 수동태가 되면 be seen/heard + to V 형태가 나타날 수 있습니다.',
    ],
  ),
];

const d49cGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '감각동사',
    definition: '2형식에서 주어의 상태·성질을 주격보어로 설명합니다. look/sound/smell/taste/feel',
  ),
  GrammarGlossaryEntry(
    term: 'S = C',
    definition: '주격보어가 주어와 같은 대상을 설명합니다. She looks tired → She = tired',
  ),
  GrammarGlossaryEntry(
    term: 'O → C',
    definition: '목적격보어가 목적어의 행동·상태를 설명합니다. I saw him run → him → run',
  ),
];

const d49cTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '2형식의 감각동사와 5형식의 지각동사가 모두 감각과 관련되지만, 문장 안에서 만드는 구조가 다름을 이해합니다.',
      '감각동사 뒤의 보어가 주어의 상태·성질을 설명하는 주격보어임을 이해합니다.',
      '지각동사 뒤의 목적격보어가 목적어의 행동·상태를 설명함을 이해합니다.',
      'look / sound / smell / taste / feel의 2형식 구조를 관계 중심으로 읽습니다.',
      'see / hear / watch / feel의 5형식 구조를 목적어와 목적격보어의 관계로 읽습니다.',
      '특히 feel처럼 같은 동사가 2형식과 5형식에서 모두 쓰일 수 있음을 문장 구조로 구분합니다.',
      '한 줄 정리 : 감각동사는 주어를 설명하고, 지각동사는 목적어의 행동·상태를 지각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '‘감각동사’와 ‘지각동사’는 이름이 비슷하지만, 학교 문법에서 주로 다루는 구조는 다릅니다.',
      '감각동사는 2형식에서 주어가 어떤 상태로 보이거나 들리거나 느껴지는지를 설명합니다. 지각동사는 5형식에서 목적어가 무엇을 하거나 어떤 상태인지 지각한 내용을 나타냅니다.',
      '<<The soup smells good.>>  →  good가 주어 The soup의 상태·성질을 설명합니다. The soup = good.',
      '<<I saw him run.>>  →  run이 목적어 him이 하는 행동을 설명합니다. him → run.',
      '두 문장을 비교할 때 가장 먼저 볼 것은 ‘보어가 누구를 설명하는가?’입니다.',
      '한 줄 정리 : 2형식은 주어를 보충하고, 5형식은 목적어를 보충합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 복습 한 줄 · 감각동사에서 지각동사로',
    paragraphs: [
      '2형식 감각동사는 앞 단원에서 배웠습니다. 여기서는 지각동사와 나란히 놓고 보어가 설명하는 대상이 바뀌는 순간을 찾습니다.',
      '<<She looks tired.>>와 <<I saw her running.>>을 비교하면, 첫 문장은 She = tired이고 둘째 문장은 her → running입니다.',
      'look / sound / smell / taste / feel 뒤의 형용사를 다시 외우는 게 목표가 아니야. 목적어가 생겼는지, 보어가 주어와 목적어 중 누구를 설명하는지 판별하는 게 목표야.',
      '<<The fabric feels soft.>>와 <<I felt the ground shake.>>처럼 같은 feel도 실제 자리에 따라 2형식과 5형식으로 달라져.',
      '복습 한 줄 : S = C인지 O와 C의 관계인지 먼저 표시합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49c-a1',
        prompt: 'tired가 설명하는 대상은?',
        sentence: 'She looks tired.',
        options: ['She', 'looks', '별도의 목적어', 'tired 자신'],
        correctIndex: 0,
        explanation: 'tired는 주어 She의 상태를 설명하는 주격보어입니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-a2',
        prompt: '이 문장의 형식으로 알맞은 것은?',
        sentence: 'The cake tastes sweet.',
        options: ['1형식', '2형식', '3형식', '5형식'],
        correctIndex: 1,
        explanation: 'sweet가 주어 The cake를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-a3',
        prompt: '핵심 관계로 알맞은 것은?',
        sentence: 'The music sounds beautiful.',
        options: [
          'music → beautiful을 행동함',
          'The music = beautiful',
          'beautiful이 목적어',
          'sound가 목적격보어',
        ],
        correctIndex: 1,
        explanation: 'beautiful은 주어의 상태·인상을 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 오답 진단 · 동사 이름만 보고 형식을 고르지 않기',
    paragraphs: [
      '“feel은 감각동사니까 언제나 2형식”처럼 동사에 형식을 하나만 붙이면 심화 문제에서 틀려.',
      '<<The music sounds strange.>>는 목적어가 없고 The music = strange야. 반면 <<I heard him shout.>>에는 목적어 him과 그 행동 shout가 있어.',
      '형식을 고를 때는 동사 뜻보다 먼저 목적어 유무를 확인하고, 보어가 누구를 설명하는지 화살표로 표시합니다.',
      '오답 보기에서 문장 길이나 동사 이름만 근거로 형식을 단정하면 제외해야 합니다.',
      '진단 한 줄 : 실제 자리와 설명 관계가 형식을 결정해.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 5형식 지각동사 · 목적어가 무엇을 하는지 지각하다',
    paragraphs: [
      '지각동사는 주어가 어떤 대상뿐 아니라 그 대상의 행동이나 상태까지 보고·듣고·느낀 내용을 5형식으로 나타낼 수 있습니다.',
      '<<I saw him run.>>  →  바깥: I → saw → him / 안쪽: him → run',
      '<<I heard her singing.>>  →  바깥: I → heard → her / 안쪽: her → singing',
      '<<I felt the ground shake.>>  →  바깥: I → felt → the ground / 안쪽: the ground → shake',
      '여기서는 보어가 주어 I를 설명하지 않습니다. 목적어 him / her / the ground가 무엇을 하는지를 설명합니다.',
      '한 줄 정리 : 5형식 지각동사의 목적격보어는 목적어의 행동·상태를 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49c-b1',
        prompt: 'run이 설명하는 대상은?',
        sentence: 'I saw him run.',
        options: ['I', 'him', 'saw', '문장 전체'],
        correctIndex: 1,
        explanation: 'him이 실제로 run합니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-b2',
        prompt: '안쪽 관계로 알맞은 것은?',
        sentence: 'I heard her singing.',
        options: [
          'I → singing',
          'her → singing',
          'singing → her',
          'heard = singing',
        ],
        correctIndex: 1,
        explanation: 'her가 노래하고 있는 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-b3',
        prompt: '이 문장의 형식으로 알맞은 것은?',
        sentence: 'I felt the ground shake.',
        options: ['2형식', '3형식', '4형식', '5형식'],
        correctIndex: 3,
        explanation: 'the ground가 목적어이고 shake가 목적격보어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 2형식과 5형식의 핵심 비교',
    paragraphs: [
      '2형식 감각동사: S + V + C. 보어가 주어 S를 설명. 대표 관계 S = C. <<She looks tired.>>',
      '5형식 지각동사: S + V + O + C. 보어가 목적어 O를 설명. 대표 관계 O → V / O → V-ing / O ← p.p. <<I saw him run.>>',
      '2형식의 핵심 질문: 주어가 어떤 상태인가? 5형식의 핵심 질문: 목적어가 무엇을 하거나 어떤 상태인가?',
      '단어의 뜻만 보고 형식을 결정하지 않습니다. 목적어가 있는지, 보어가 누구를 설명하는지를 실제 문장에서 확인해야 합니다.',
      '한 줄 정리 : 2형식은 S = C, 5형식은 O와 C의 관계를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. feel · 같은 동사, 다른 문장형식',
    paragraphs: [
      'feel은 감각동사와 지각동사 비교에 가장 좋은 동사입니다. 같은 feel이라도 뒤 구조가 달라지면 문장형식과 의미 관계가 달라집니다.',
      '<<The fabric feels soft.>>  →  2형식: The fabric = soft',
      '<<I feel tired.>>  →  2형식: I = tired',
      '<<I felt the ground shake.>>  →  5형식: I → felt → the ground / the ground → shake',
      '<<I felt someone touch my shoulder.>>  →  5형식: someone → touch → my shoulder',
      '따라서 ‘feel은 2형식 동사’ 또는 ‘feel은 5형식 동사’라고 단어 자체에 하나의 형식만 붙이면 안 됩니다. 실제로 어떤 자리가 채워졌는지를 봐야 합니다.',
      '한 줄 정리 : 같은 동사도 실제 문장 구조에 따라 2형식과 5형식으로 달라질 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49c-c1',
        prompt: 'soft의 역할은?',
        sentence: 'The fabric feels soft.',
        options: ['주격보어', '목적어', '목적격보어', '핵심 동사'],
        correctIndex: 0,
        explanation: 'soft가 주어 the fabric을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-c2',
        prompt: 'someone의 역할은?',
        sentence: 'I felt someone touch my shoulder.',
        options: [
          'felt의 주어로만 쓰인다',
          'felt의 목적어이자 touch의 주어',
          'touch의 보어로만 쓰인다',
          'shoulder의 부사로 쓰인다',
        ],
        correctIndex: 1,
        explanation: '바깥에서는 목적어, 안쪽에서는 touch의 행동 주체입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd49c-c3',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'feel은 항상 2형식으로만 쓰인다.',
        correctIsO: false,
        explanation: 'feel은 실제 구조에 따라 2형식과 5형식 모두 가능합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. look과 see · sound와 hear를 비교하기',
    paragraphs: [
      '감각동사와 지각동사는 감각의 종류가 비슷해 보여도, 정보의 방향이 다릅니다.',
      'look ↔ see: <<She looks tired.>>  →  She가 어떤 상태로 보이는지. She = tired. <<I saw her crying.>>  →  I가 her의 행동을 봄. her → crying.',
      'sound ↔ hear: <<The music sounds strange.>>  →  The music이 어떤 느낌으로 들리는지. The music = strange. <<I heard him shout.>>  →  I가 him의 행동을 들음. him → shout.',
      'look / sound는 2형식에서 주어의 인상을 설명하는 대표 감각동사이고, see / hear는 목적어와 그 행동을 지각하는 5형식 구조를 만들 수 있는 대표 지각동사입니다.',
      '한 줄 정리 : 감각동사는 주어가 어떻게 느껴지는지, 지각동사는 주어가 무엇을 지각했는지를 말합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 심화 판별 · 형용사와 부사를 구조로 검산하기',
    paragraphs: [
      '감각동사 뒤에 형용사가 온다는 기본 규칙은 이미 배웠습니다. 심화에서는 같은 단어가 보어인지 동작을 꾸미는 부사인지 구조로 검산합니다.',
      '<<The soup smells good.>>의 good은 soup의 상태를 설명하지만, <<She smelled the soup carefully.>>의 carefully는 smelled라는 동작 방식을 꾸며.',
      '한국어 번역이 “좋게”처럼 보여도 S = C 관계라면 형용사를 쓰고, 실제 행동 방식을 꾸민다면 부사를 써.',
      '<<She looks well.>>의 well은 ‘건강한’이라는 형용사 뜻이므로 예외처럼 외우지 말고 문맥의 품사를 확인합니다.',
      '검산 한 줄 : 설명 대상이 명사면 보어 형용사, 행동 방식이면 부사인지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 감각동사와 지각동사를 구조로 판별하기',
    paragraphs: [
      '동사의 이름보다 문장 안의 자리를 보는 것이 가장 정확합니다.',
      '2형식 감각동사: 목적어가 보통 없음. 보어가 주어를 설명. S = C. <<The cake tastes sweet.>>',
      '5형식 지각동사: 목적어가 있음. 보어가 목적어를 설명. O가 V함 / O가 어떤 상태임. <<I saw him running.>>',
      'feel을 봐도 목적어가 없고 뒤 형용사가 주어를 설명하면 2형식입니다. 목적어 뒤에 그 목적어의 행동을 설명하는 말이 있으면 5형식입니다.',
      '한 줄 정리 : 동사 이름보다 ‘목적어가 있는가, 보어가 누구를 설명하는가’를 먼저 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 동사를 찾습니다.',
      '② 동사 뒤에 목적어가 있는지 확인합니다.',
      '③ 목적어가 없고 뒤 말이 주어의 상태·성질을 설명하면 2형식인지 확인합니다. → S = C',
      '④ 목적어가 있고 그 뒤 말이 목적어의 행동·상태를 설명하면 5형식인지 확인합니다. → O와 C의 관계',
      '⑤ feel처럼 여러 형식에 쓰이는 동사는 단어 이름으로 결정하지 말고 실제 자리를 봅니다.',
      '⑥ 2형식 감각동사 뒤에서는 한국어 번역이 ‘~하게’처럼 보여도 주어를 설명하는 형용사인지 확인합니다.',
      '한 줄 정리 : 목적어 유무 → 보어가 설명하는 대상 → S = C인지 O-C 관계인지 순서로 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 형식 판별',
    paragraphs: ['앞에서 본 자리를 한 번에 확인해 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd49c-d1',
        prompt: '두 문장의 가장 중요한 차이는?',
        sentence: 'She looks happy. / I saw her crying.',
        options: [
          '둘 다 주어를 설명하는 2형식',
          '앞은 주어의 상태, 뒤는 목적어의 행동',
          '둘 다 목적어가 없는 문장',
          '둘 다 수동태로 된 문장',
        ],
        correctIndex: 1,
        explanation: '보어가 누구를 설명하는지가 다릅니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-d2',
        prompt: '2형식 감각동사 뒤에 형용사가 오는 이유로 가장 알맞은 것은?',
        sentence: 'The soup smells good.',
        options: [
          'smell이라는 동사 자체를 꾸미기 위해',
          '주어의 상태·성질을 설명하기 위해',
          '없는 목적어 자리를 새로 만들기 위해',
          '문장의 시제가 현재임을 표시하기 위해',
        ],
        correctIndex: 1,
        explanation: '보어가 주어를 설명하므로 형용사가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd49c-d3',
        prompt: '문장형식을 가장 정확하게 판단하는 방법은?',
        sentence: 'The fabric feels soft. / I felt the ground shake.',
        options: [
          '사전 속 한국어 뜻만 외우고 형식을 정한다',
          'feel이라는 동사 이름만 보고 형식을 정한다',
          '실제 자리와 보어가 누구를 설명하는지 본다',
          '문장이 길면 5형식, 짧으면 2형식으로 판단한다',
        ],
        correctIndex: 2,
        explanation: '형식은 실제 문장 구조로 판단합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '감각동사는 2형식에서 주어가 어떤 상태로 보이거나 들리거나 느껴지는지를 주격보어로 설명하고, 지각동사는 5형식에서 목적어의 행동이나 상태를 목적격보어로 나타냅니다. 동사의 이름보다 목적어의 유무와 보어가 누구를 설명하는지를 보면 두 구조를 정확하게 구분할 수 있습니다.',
    ],
  ),
];
