import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 총괄평가2 · 문장 안쪽의 관계를 읽다
/// 원고: Downloads/48_문장의형식_총괄평가2_문장안쪽의관계를읽다_개정최종본.docx
/// 맵 unitIndex 128 · IDs: E-GR-D-51-T/P
/// Word 번호 48은 쓰지 않음.

const grammarEval2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-51-T',
    unitIndex: 51,
    kind: GrammarNodeKind.theory,
    titleKo: '51 총괄평가2',
    subtitleKo: '문장 안쪽의 관계를 읽습니다 · 준동사와 목적격보어까지 연결하기',
    goalKo:
        '같은 형태라도 자리와 역할에 따라 동명사·분사·목적격보어가 달라짐을 판단합니다. '
        '준동사 덩어리의 문장에서의 역할과 안쪽 동사 관계를 읽고, '
        'O → V / O → V-ing / O ← p.p. / O = C와 사역·지각·감각, 수동 관계를 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-51-P',
    unitIndex: 51,
    kind: GrammarNodeKind.practice,
    titleKo: '51 연습문제',
    subtitleKo: '안쪽 관계를 영작으로 확인',
    goalKo: '준동사·목적격보어·사역·지각 영역을 섞어 문장을 세운 뒤, 정답·오답 영역을 확인합니다.',
  ),
];

const d51Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '문장에서의 역할',
    definition: '준동사·목적격보어 덩어리가 문장에서 주어·목적어·수식 등 어떤 칸을 차지하는지를 나타냅니다.',
  ),
  GrammarGlossaryEntry(
    term: '안쪽 관계',
    definition: '덩어리 안에서 누가 행동하고, 무엇을 목적어·부사로 데려오는지를 나타냅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'O → V / O ← p.p.',
    definition: '목적어가 뒤 행동의 주체인지, 그 행동을 받는 대상인지를 나타냅니다.',
  ),
];

const d51Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '총괄평가1이 문장의 바깥 뼈대를 확인했다면, 총괄평가2는 그 뼈대 안에 들어간 관계까지 읽는 평가입니다.',
      '같은 형태라도 문장 속 자리와 역할에 따라 동명사·분사·목적격보어가 달라짐을 판단합니다.',
      '동명사와 to부정사 덩어리가 바깥에서는 어떤 자리를 차지하고, 안쪽에서는 어떤 동사 관계를 유지하는지 읽습니다.',
      '목적어와 목적격보어 사이의 관계를 O → V / O → V-ing / O ← p.p. / O = C로 구분합니다.',
      '사역동사·지각동사·감각동사가 비슷한 형태를 가질 때 앞동사의 의미와 실제 구조로 구분합니다.',
      '한 줄 정리 : 형태 이름을 먼저 붙이지 말고, 문장에서의 역할과 안쪽 관계의 방향을 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '먼저 문장의 핵심 동사를 찾고, 준동사·목적격보어 덩어리가 바깥에서 어떤 자리에 들어가는지 확인합니다.',
      '그다음 안쪽에서 누가 행동하고, 누가 행동을 받는지 관계의 방향을 읽습니다.',
      '<<Swimming is fun.>>  →  동명사가 주어 자리. <<I saw a swimming boy.>>  →  현재분사가 명사 수식. <<I saw the boy swimming.>>  →  목적격보어.',
      '한 줄 정리 : 같은 -ing라도 자리부터 보면 역할이 갈립니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 진단 · 같은 형태를 자리로 판별하기',
    paragraphs: [
      '-ing와 p.p.의 뜻은 이미 배웠으니, 여기서는 한 형태가 여러 자리에 놓일 때의 오답을 진단해 봅시다.',
      '<<Swimming is fun.>>은 덩어리 전체가 주어이고, <<a swimming boy>>는 명사 앞 수식, <<the boy swimming>>은 목적어 뒤 보충 설명입니다.',
      '형태만 보고 동명사나 분사를 고르면 틀릴 수 있습니다. 문장에서 차지한 문장에서의 역할과 설명하는 대상을 함께 표시합니다.',
      '<<homework to do>>처럼 뒤에서 명사를 꾸미는 말도 안쪽에는 do homework라는 동사 관계가 남아 있습니다.',
      '진단 한 줄 : 형태 이름을 붙이기 전에 문장에서의 역할과 안쪽 관계를 나눠 봅시다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd51-a1',
        prompt: 'Swimming의 역할로 알맞은 것은?',
        sentence: 'Swimming is fun.',
        options: ['문장의 주어 자리에 온 동명사', 'boy를 꾸미는 현재분사', '목적격보어', '핵심 동사'],
        correctIndex: 0,
        explanation: 'Swimming 전체가 문장의 주어 자리이므로 동명사입니다.',
        areaId: 'role',
      ),
      GrammarMcProblem(
        id: 'd51-a2',
        prompt: 'swimming의 역할로 알맞은 것은?',
        sentence: 'I saw a swimming boy.',
        options: [
          '문장 맨 앞에 온 동명사 주어이다',
          'boy를 꾸미는 현재분사',
          'boy에 붙는 목적격보어이다',
          '이미 끝나 버린 과거분사이다',
        ],
        correctIndex: 1,
        explanation: 'swimming이 boy를 꾸미므로 현재분사입니다.',
        areaId: 'role',
      ),
      GrammarMcProblem(
        id: 'd51-a3',
        prompt: 'swimming의 역할로 알맞은 것은?',
        sentence: 'I saw the boy swimming.',
        options: [
          '목적어 boy의 행동을 설명하는 목적격보어',
          '이 문장 전체에서 주어 자리에 온 동명사이다',
          'boy보다 앞에서 그 명사를 꾸미는 분사이다',
          'saw 자리에 대신 온 문장의 핵심 동사이다',
        ],
        correctIndex: 0,
        explanation: 'swimming이 목적어 the boy의 진행 중 행동을 설명합니다.',
        areaId: 'role',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 통합 판별 · 준동사 덩어리의 안과 밖',
    paragraphs: [
      '준동사 문제는 문장에서의 역할만 맞고 안쪽 관계가 틀린 보기를 걸러 내는 종합 문제로 자주 나옵니다.',
      '<<Reading English books quietly is relaxing.>>에서 덩어리 전체는 주어지만, 안쪽에서는 reading이 English books를 목적어로 데려가.',
      '<<a chair to sit on>>은 겉으로 chair를 꾸미면서 안쪽에는 sit on a chair 관계가 남아 있습니다. 전치사를 빠뜨리면 안 됩니다.',
      '<<It is difficult for him to finish the work.>>에서는 It의 문장에서의 역할과 for him의 의미상 주체 역할을 따로 읽습니다.',
      '진단 한 줄 : 덩어리의 바깥 역할을 고른 뒤 안쪽 동사의 목적어·전치사·주체까지 검산합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd51-b1',
        prompt: 'Reading English books quietly의 바깥 역할은?',
        sentence: 'Reading English books quietly is relaxing.',
        options: ['주어', '목적어', '목적격보어', '부사어'],
        correctIndex: 0,
        explanation: 'Reading English books quietly 전체가 is의 주어입니다.',
        areaId: 'chunk',
      ),
      GrammarMcProblem(
        id: 'd51-b2',
        prompt: 'It의 역할을 가장 정확하게 설명한 것은?',
        sentence: 'It is important to exercise regularly.',
        options: [
          '뒤의 to exercise를 받는 가주어',
          'regularly를 받는 목적어',
          'exercise의 의미상 주어',
          'important과 to를 잇는 접속사',
        ],
        correctIndex: 0,
        explanation: 'It이 주어 자리를 먼저 채우고 실제 내용인 to V가 뒤에 옵니다.',
        areaId: 'chunk',
      ),
      GrammarMcProblem(
        id: 'd51-b3',
        prompt: 'for him의 역할로 알맞은 것은?',
        sentence: 'It is difficult for him to finish the work today.',
        options: ['to finish의 의미상 주체', '문장의 핵심 주어', 'finish의 목적어', '과거분사'],
        correctIndex: 0,
        explanation: 'for him의 him은 finish의 의미상 주체입니다.',
        areaId: 'chunk',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 목적어와 목적격보어',
    paragraphs: [
      '목적어가 뒤 행동을 하는지, 진행 중인지, 행동을 받는지, 상태를 설명받는지 판단합니다.',
      '<<I made him clean the room.>>  →  him → clean.',
      '<<I saw him cleaning the room.>>  →  him → cleaning.',
      '<<I had the room cleaned.>>  →  the room ← cleaned.',
      '<<The movie made me sad.>>  →  me = sad. <<I heard my name called.>>  →  my name ← called.',
      'him repair는 목적어가 행동하고, the computer repaired는 목적어가 행동을 받습니다.',
      '한 줄 정리 : V / V-ing는 O가 행동하는 쪽, p.p.는 O가 행동을 받는 쪽입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd51-c1',
        prompt: 'him과 clean의 안쪽 관계는?',
        sentence: 'I made him clean the room.',
        options: ['him → clean', 'him ← clean', 'I → clean', 'clean = him'],
        correctIndex: 0,
        explanation: 'him이 실제 clean의 행동 주체입니다.',
        areaId: 'ocdir',
      ),
      GrammarMcProblem(
        id: 'd51-c2',
        prompt: 'the room과 cleaned의 관계는?',
        sentence: 'I had the room cleaned.',
        options: [
          'the room ← cleaned',
          'the room → cleaned',
          'I → cleaned',
          'room = had',
        ],
        correctIndex: 0,
        explanation: 'the room은 clean의 행동을 받는 대상입니다.',
        areaId: 'ocdir',
      ),
      GrammarMcProblem(
        id: 'd51-c3',
        prompt: 'my name과 called의 관계는?',
        sentence: 'I heard my name called.',
        options: [
          'my name ← called',
          'my name → called',
          'I → called',
          'heard = called',
        ],
        correctIndex: 0,
        explanation: 'my name은 call의 행동을 받습니다.',
        areaId: 'ocdir',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 사역·지각·감각 비교',
    paragraphs: [
      '겉 구조가 비슷해도 앞동사가 만드는 관계가 다릅니다.',
      '<<I made him leave.>>  →  행동에 영향을 줌. <<I saw him leave.>>  →  행동을 지각함.',
      'make는 원인·압력, let은 허락, have는 지시·부탁·역할 부여. get은 O + to V를 쓸 수 있습니다.',
      '<<The fabric feels soft.>>  →  2형식 S = C. <<I felt the ground shake.>>  →  5형식 O → V.',
      'look은 주어의 인상, see는 목적어의 행동 지각. sound는 주어가 어떻게 들리는지, hear는 무엇을 들었는지.',
      '<<The music sounds beautiful.>>  →  beautiful은 주어의 상태·인상을 설명하는 주격보어.',
      '한 줄 정리 : 같은 5형식이라도 앞동사의 의미가 관계를 결정하고, feel/look은 2형식일 수도 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd51-d1',
        prompt: '두 문장의 차이로 알맞은 것은?',
        sentence: 'I made him leave. / I saw him leave.',
        options: [
          'make는 사역, see는 지각',
          '둘 다 허락의 뜻이다',
          '둘 다 2형식 동사이다',
          'see에는 목적어가 없다',
        ],
        correctIndex: 0,
        explanation: 'make는 행동을 일으키고 see는 행동을 지각합니다.',
        areaId: 'sense',
      ),
      GrammarMcProblem(
        id: 'd51-d2',
        prompt: '두 문장의 형식과 관계를 알맞게 설명한 것은?',
        sentence: 'The fabric feels soft. / I felt the ground shake.',
        options: [
          '첫 문장 2형식 S=C / 둘째 문장 5형식 O→V',
          '첫 문장과 둘째 문장 모두 같은 2형식 S=C 관계이다',
          '첫 문장과 둘째 문장 모두 같은 5형식 O→V 관계이다',
          '첫 문장만 5형식 O→V / 둘째 문장만 2형식 S=C',
        ],
        correctIndex: 0,
        explanation: 'feels soft는 S=C, felt the ground shake는 O→V의 5형식입니다.',
        areaId: 'sense',
      ),
      GrammarMcProblem(
        id: 'd51-d3',
        prompt: 'beautiful이 형용사인 이유는?',
        sentence: 'The music sounds beautiful.',
        options: [
          'music이라는 주어의 상태·인상을 설명하는 주격보어이기 때문',
          'sounds라는 동사가 일어나는 방식을 꾸미는 부사이기 때문이다',
          'beautiful이 sounds의 목적어로 쓰였기 때문이다',
          'beautiful이 문장의 현재 시제를 알려 주는 표지이기 때문이다',
        ],
        correctIndex: 0,
        explanation: 'beautiful은 The music의 상태·인상을 설명하는 주격보어입니다.',
        areaId: 'sense',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 수동 관계와 문장 변환',
    paragraphs: [
      'p.p.가 보인다고 모두 문장 전체의 수동태는 아닙니다. 핵심 동사를 따로 확인합니다.',
      '<<I had my computer repaired.>>  →  핵심은 had. repaired는 목적격보어.',
      '<<My name was called.>>  →  was called가 핵심인 문장 전체 수동태.',
      '<<I heard my name called.>>  →  called는 my name과 수동 관계를 만드는 목적격보어.',
      '<<They made him wait.>> → <<He was made to wait.>>  원형 wait가 수동에서 to wait.',
      '<<People saw him enter the building.>> → <<He was seen to enter the building.>>',
      '한 줄 정리 : O+p.p.의 수동 관계와 핵심 동사의 be+p.p. 수동태를 가릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd51-e1',
        prompt: '문장 전체가 수동태가 아닌 이유는?',
        sentence: 'I had my computer repaired.',
        options: [
          '핵심 동사는 had이고 repaired는 목적격보어이기 때문',
          'repaired가 과거형이 아니므로 문장 전체가 수동태가 아니기 때문',
          'computer가 had의 목적어가 아니라서 문장 수동태가 아니기 때문',
          'had는 조동사라서 repaired라는 본동사가 없기 때문',
        ],
        correctIndex: 0,
        explanation: 'had가 문장의 핵심 동사이고 repaired는 목적격보어입니다.',
        areaId: 'passive',
      ),
      GrammarMcProblem(
        id: 'd51-e2',
        prompt: '능동문을 수동문으로 자연스럽게 바꾼 것은?',
        sentence: 'They made him wait.',
        options: [
          'He was made wait.',
          'He was made to wait.',
          'He made to wait.',
          'He was making wait.',
        ],
        correctIndex: 1,
        explanation: 'make의 능동 원형부정사는 수동에서 to wait로 나타납니다.',
        areaId: 'passive',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 복합 구조를 문장에 적용하기',
    paragraphs: [
      '여러 관계를 한 문장 안에서 나누어 읽고, 필요한 형태를 직접 선택합니다. 연습문제는 이 적용을 무작위로 묻습니다.',
      '<<My mother made me clean the room carefully.>>  →  made / me / clean … / me가 clean의 의미상 주어 / the room이 clean의 목적어.',
      '<<I heard my name called outside.>>  →  핵심은 heard. my name ← called. 문장 전체 수동태가 아님.',
      '진행 중 이미지: <<I saw him crossing the street.>>  받는 쪽: <<I got my phone fixed.>>',
      '한 줄 정리 : 문장에서의 역할과 안쪽 방향을 읽은 다음, 그 관계에 맞는 형태를 고릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 문장의 핵심 동사를 찾습니다.',
      '② 준동사·목적격보어 덩어리가 바깥에서 어떤 자리인지 봅니다.',
      '③ 안쪽에서 누가 행동하고, 무엇을 목적어·부사로 데려오는지 읽습니다.',
      '④ O → V / O → V-ing / O ← p.p. / O = C 중 어느 방향인지 확인합니다.',
      '⑤ p.p.가 보여도 핵심이 be + p.p.인지, 목적격보어인지 따로 봅니다.',
      '한 줄 정리 : 핵심 동사 → 문장에서의 역할 → 안쪽 방향 → 수동인지 목적격보어인지 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 한 번에 보기',
    paragraphs: ['앞에서 본 영역을 한 번에 확인해 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd51-f1',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '-ing 형태만 보면 언제나 동명사이다',
          'p.p.가 보이면 언제나 문장 전체가 수동태이다',
          '형태보다 문장 속 자리와 관계를 먼저 봐야 한다',
          'to V는 언제나 목적만 나타낸다',
        ],
        correctIndex: 2,
        explanation: '같은 형태도 자리와 관계에 따라 역할이 달라집니다.',
        areaId: 'role',
      ),
      GrammarMcProblem(
        id: 'd51-f2',
        prompt: '세 구조의 설명으로 알맞은 것은?',
        sentence: 'O+V / O+V-ing / O+p.p.',
        options: [
          'V와 V-ing는 주체 쪽, p.p.는 받는 쪽',
          '세 구조는 모두 같은 의미이다',
          'p.p.에서 O가 항상 행동의 주체이다',
          'V-ing는 언제나 수동 관계이다',
        ],
        correctIndex: 0,
        explanation: 'V/V-ing는 O가 행동하는 쪽, p.p.는 O가 행동을 받는 쪽의 대표 관계입니다.',
        areaId: 'ocdir',
      ),
      GrammarMcProblem(
        id: 'd51-f3',
        prompt: '능동문을 수동문으로 자연스럽게 바꾼 것은?',
        sentence: 'People saw him enter the building.',
        options: [
          'He was seen enter the building.',
          'He was seen to enter the building.',
          'He seen to enter the building.',
          'He was saw entering the building.',
        ],
        correctIndex: 1,
        explanation: '지각동사의 능동 원형부정사는 수동에서 to enter로 나타날 수 있습니다.',
        areaId: 'passive',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '문장 안쪽의 관계를 읽을 때는 형태 이름부터 외우지 않습니다. 준동사나 목적격보어가 바깥에서 어떤 자리를 차지하는지 보고, 안쪽에서 누가 행동하고 누가 행동을 받는지를 확인하면 동명사·to부정사·분사·사역·지각 구조가 하나의 원리로 연결됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: grammarEvalDiagnosisTitle,
    paragraphs: [
      '앞에서 고른 답을 영역별로 모았습니다. 맞은 영역과 다시 볼 영역을 함께 봅니다.',
      '연습문제에서는 같은 영역을 영작으로 무작위로 확인합니다.',
    ],
  ),
];
