import 'package:morpheusmath/features/english_grammar/data/grammar_eval.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 총괄평가1 · 문장의 뼈대를 읽다
/// 원고: Downloads/47_문장의형식_총괄평가1_문장의뼈대를읽다_개정최종본.docx
/// 맵 unitIndex 127 · IDs: E-GR-D-50-T/P
/// Word 번호 47은 쓰지 않음.

const grammarEval1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-50-T',
    unitIndex: 50,
    kind: GrammarNodeKind.theory,
    titleKo: '50 총괄평가1',
    subtitleKo: '문장의 뼈대를 읽습니다 · 핵심 구조를 스스로 판단하기',
    goalKo:
        '수식어구에 흔들리지 않고 주어와 핵심 동사를 찾습니다. '
        '동사가 필요로 하는 자리를 보고 목적어와 보어를 가릅니다. '
        '1~5형식을 S / V / O / C의 관계로 판단하고, 시제·조동사·태를 핵심 동사부에서 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-50-P',
    unitIndex: 50,
    kind: GrammarNodeKind.practice,
    titleKo: '50 연습문제',
    subtitleKo: '뼈대를 영작으로 확인',
    goalKo: '영역 전체를 섞어 짧은 문장을 세운 뒤, 정답·오답 영역을 확인합니다.',
  ),
];

const d50Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '문장의 뼈대',
    definition: '수식어를 걷어 낸 주어와 핵심 동사, 그리고 동사가 꼭 필요로 하는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심에 시간·장소·방법을 더하는 말. 형식 판단에서는 잠시 걷어 냅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'S = C / O = C',
    definition: '주격보어는 주어를, 목적격보어는 목적어를 설명하는 관계입니다.',
  ),
];

const d50Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '몇 형식인지 외웠는가보다, 문장의 뼈대를 스스로 읽을 수 있는가를 확인합니다.',
      '수식어구에 흔들리지 않고 주어의 중심어와 핵심 동사를 찾습니다.',
      '동사가 필요로 하는 자리를 보고 목적어와 보어를 구분합니다.',
      '같은 동사라도 실제 문장 구조에 따라 형식이 달라질 수 있음을 확인합니다.',
      '시제·조동사·능동태·수동태의 정보를 핵심 동사부에서 읽습니다.',
      '한 줄 정리 : 이름을 먼저 외우지 말고, 주어와 핵심 동사부터 찾습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '먼저 주어와 핵심 동사를 찾고, 그다음 동사가 꼭 필요로 하는 자리를 확인합니다.',
      '전치사구·부사구 같은 수식어는 잠시 걷어 내고 뼈대를 먼저 보면 쉽습니다.',
      '<<The dog in the yard barked loudly at night.>>  →  뼈대는 The dog barked.',
      '형식은 동사 이름이 아니라, 실제로 어떤 자리가 채워졌는지로 판단합니다.',
      '한 줄 정리 : 수식어를 걷어 내면 문장의 뼈대가 보입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 진단 · 수식어에 가려진 핵심',
    paragraphs: [
      '핵심 찾기는 이미 배웠으니 여기서는 오답이 생기는 장면을 진단해 봅시다.',
      '<<The students in the classroom study English every day.>>에서 classroom을 주어로 잡았다면, 전치사 in 뒤의 명사를 중심어로 착각한 것입니다.',
      '<<The books on the desk are new.>>에서 desk와 are를 연결했다면, on the desk를 먼저 괄호로 묶어 보자. 뼈대는 The books are new야.',
      '긴 문장에서도 전치사구와 시간·장소 표현을 잠시 걷어 낸 뒤 주어의 중심어와 시제를 가진 동사를 연결하면 돼.',
      '진단 한 줄 : 가까이 있는 명사보다 수식어 바깥의 중심어를 먼저 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd50-a1',
        prompt: '주어의 중심어는?',
        sentence: 'The students in the classroom study English every day.',
        options: ['students', 'classroom', 'English', 'every day'],
        correctIndex: 0,
        explanation: 'in the classroom은 students를 꾸미는 수식어구입니다.',
        areaId: 'core',
      ),
      GrammarMcProblem(
        id: 'd50-a2',
        prompt: '핵심성분에 가장 가까운 것은?',
        sentence: 'The dog in the yard barked loudly at night.',
        options: [
          'The dog barked.',
          'The dog in the yard.',
          'in the yard loudly',
          'barked at night loudly',
        ],
        correctIndex: 0,
        explanation: '수식어구를 걷어 내면 The dog barked.가 뼈대입니다.',
        areaId: 'core',
      ),
      GrammarMcProblem(
        id: 'd50-a3',
        prompt: '주어와 핵심 동사의 연결로 알맞은 것은?',
        sentence: 'The students near the teacher listened carefully.',
        options: [
          'teacher → in',
          'students → listened',
          'teacher → spoke',
          'students → carefully',
        ],
        correctIndex: 1,
        explanation: '주어의 중심어는 students, 핵심 동사는 listened입니다.',
        areaId: 'core',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 진단 · 목적어와 보어를 혼동할 때',
    paragraphs: [
      '동사 뒤에 명사가 보인다는 이유만으로 목적어라고 고르면 총괄 문제에서 자주 틀려.',
      '<<She became a teacher.>>와 <<She met a teacher.>>를 나란히 놓고, She = a teacher가 되는지 먼저 확인합니다.',
      '<<He looks tired.>>는 He = tired이고, <<They elected him captain.>>은 him = captain입니다. 설명받는 대상이 누구인지가 핵심입니다.',
      '동사의 뜻을 외운 뒤 형식을 고르는 게 아니라, 실제 문장에서 대상 관계인지 설명 관계인지 검증해야 합니다.',
      '진단 한 줄 : O는 행동의 대상, C는 S 또는 O를 다시 설명하는 자리야.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd50-b1',
        prompt: 'a teacher의 역할은?',
        sentence: 'She became a teacher.',
        options: ['목적어', '주격보어', '목적격보어', '부사어'],
        correctIndex: 1,
        explanation: 'She = a teacher 관계이므로 주격보어입니다.',
        areaId: 'oc',
      ),
      GrammarMcProblem(
        id: 'd50-b2',
        prompt: 'a teacher의 역할은?',
        sentence: 'She met a teacher.',
        options: ['목적어', '주격보어', '목적격보어', '주어'],
        correctIndex: 0,
        explanation: 'a teacher는 met의 행동 대상이므로 목적어입니다.',
        areaId: 'oc',
      ),
      GrammarMcProblem(
        id: 'd50-b3',
        prompt: 'tired의 역할을 가장 정확하게 설명한 것은?',
        sentence: 'He looks tired.',
        options: ['looks의 행동 대상', 'He의 상태를 설명하는 주격보어', '목적격보어', '부사'],
        correctIndex: 1,
        explanation: 'He = tired 관계이므로 tired는 주격보어입니다.',
        areaId: 'oc',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 통합 판별 · 같은 동사, 다른 형식',
    paragraphs: [
      '1~5형식의 정의를 다시 외우기보다, 같은 동사가 문장마다 어떻게 달라지는지 판별해 봅시다.',
      '<<The soup smells good.>>는 The soup = good이므로 2형식이고, <<She smelled the soup.>>는 soup가 행동의 대상이므로 3형식입니다.',
      '<<My uncle gave me a camera.>>에서는 me와 a camera가 서로 다른 두 목적어이고, <<They painted the wall blue.>>에서는 the wall = blue 관계가 생겨.',
      '보기에서 동사 이름만으로 형식을 단정하는 설명은 먼저 의심하고, 필요한 자리와 등식 관계를 직접 표시합니다.',
      '진단 한 줄 : 형식 이름보다 S=C, 두 목적어, O=C 관계를 먼저 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd50-c1',
        prompt: '문장의 형식은?',
        sentence: 'The baby cried.',
        options: ['1형식', '2형식', '3형식', '5형식'],
        correctIndex: 0,
        explanation: '주어+동사만으로 핵심 의미가 완성되는 1형식입니다.',
        areaId: 'pattern',
      ),
      GrammarMcProblem(
        id: 'd50-c2',
        prompt: '문장의 형식은?',
        sentence: 'My uncle gave me a camera.',
        options: ['2형식', '3형식', '4형식', '5형식'],
        correctIndex: 2,
        explanation: 'me와 a camera 두 목적어가 있으므로 4형식입니다.',
        areaId: 'pattern',
      ),
      GrammarMcProblem(
        id: 'd50-c3',
        prompt: '5형식인 가장 중요한 이유는?',
        sentence: 'The news made me happy.',
        options: [
          'me = happy라는 설명 관계가 있어서',
          'made 뒤에 단어가 두 개라서',
          'happy가 목적어라서',
          'made는 언제나 5형식이라서',
        ],
        correctIndex: 0,
        explanation: 'happy가 me의 상태를 설명합니다.',
        areaId: 'pattern',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 통합 판별 · 핵심 동사부의 정보',
    paragraphs: [
      '시제·조동사·태는 따로 배웠으니, 여기서는 한 문장 안에서 정보를 동시에 읽어 보자.',
      '<<They visited the museum yesterday.>>에서 yesterday는 시간 단서이고, 실제 과거 표시는 visited에 있어.',
      '<<He can swim well.>>은 can + 동사원형, <<The window was broken by Tom.>>은 be + p.p.라는 동사부를 한 덩어리로 읽어야 해.',
      '문장을 고칠 때는 시간 부사만 바꾸지 말고, 주어와 핵심 동사부의 형태가 서로 맞는지 확인합니다.',
      '진단 한 줄 : 시간·태도·능동/수동은 핵심 동사부에서 함께 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd50-d1',
        prompt: '과거 시제를 나타내는 핵심 동사는?',
        sentence: 'They visited the museum yesterday.',
        options: ['yesterday', 'visited', 'museum', 'They'],
        correctIndex: 1,
        explanation: 'visited가 과거형으로 시제를 표시합니다.',
        areaId: 'tense',
      ),
      GrammarMcProblem(
        id: 'd50-d2',
        prompt: 'swim이 원형인 가장 중요한 이유는?',
        sentence: 'He can swim well.',
        options: [
          '주어가 He라는 이유만으로',
          'can이 조동사라 뒤는 원형이라서',
          'swim은 언제나 원형이라는 이유로',
          '현재시제가 아니라는 이유만으로',
        ],
        correctIndex: 1,
        explanation: '조동사 can 뒤의 첫 동사는 원형을 씁니다.',
        areaId: 'tense',
      ),
      GrammarMcProblem(
        id: 'd50-d3',
        prompt: '능동태와 수동태의 관계를 가장 정확하게 설명한 것은?',
        sentence: 'Tom broke the window. / The window was broken by Tom.',
        options: [
          '능동태와 수동태는 서로 완전히 다른 두 사건을 만든다',
          '수동태는 항상 행위자를 숨겨서 by를 함께 쓸 수 없다',
          '대체로 같은 사건을 서로 다른 출발점에서 보여 준다',
          '수동태는 과거시제로만 만들고 현재나 미래는 불가능하다',
        ],
        correctIndex: 2,
        explanation: '사건은 대체로 같고 초점과 정보 구조가 달라집니다.',
        areaId: 'tense',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 오류 판단·수정',
    paragraphs: [
      '형태만 고르지 말고 왜 그 형태가 필요한지를 관계로 판단합니다.',
      '<<She can sings well.>>  →  can 뒤의 첫 동사는 원형. sings → sing.',
      '<<The cake tastes sweetly.>>  →  주격보어는 형용사 sweet.',
      '<<He play soccer every day.>>  →  주어 He이므로 plays.',
      'Mina cleaned the room.의 수동은 <<The room was cleaned by Mina.>> 입니다.',
      '한 줄 정리 : 틀린 형태를 고칠 때도 구조의 이유를 말합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd50-e1',
        prompt: '고쳐야 할 부분은?',
        sentence: 'She can sings well.',
        options: ['She', 'can', 'sings', 'well'],
        correctIndex: 2,
        explanation: 'can 뒤의 첫 동사는 원형이므로 sings → sing입니다.',
        areaId: 'error',
      ),
      GrammarMcProblem(
        id: 'd50-e2',
        prompt: '자연스럽게 고친 문장은?',
        sentence: 'The cake tastes sweetly.',
        options: [
          'The cake tastes sweet.',
          'The cake tastes sweetly.',
          'The cake taste sweetly.',
          'The cake is taste sweet.',
        ],
        correctIndex: 0,
        explanation: 'sweet는 주어 The cake의 성질을 설명하는 주격보어입니다.',
        areaId: 'error',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 구조를 문장에 적용하기',
    paragraphs: [
      '분석한 뼈대를 그대로 영작에 옮깁니다. 연습문제는 이 적용을 무작위로 묻습니다.',
      '<<She sent me a letter.>>  →  me와 a letter 두 목적어. 4형식.',
      '<<They kept the room clean.>>  →  the room = clean. 5형식.',
      '<<The movie made me sad.>>  →  me = sad. 목적격보어.',
      '한 줄 정리 : 자리를 읽은 다음, 그 자리대로 문장을 세웁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '판단 순서',
    paragraphs: [
      '① 수식어구를 잠시 걷어 내고 주어의 중심어를 찾습니다.',
      '② 시제를 가진 핵심 동사를 찾습니다.',
      '③ 동사가 꼭 필요로 하는 자리가 있는지 봅니다.',
      '④ 그 자리가 대상(O)인지 설명(C)인지, S = C인지 O = C인지 확인합니다.',
      '⑤ 시제·조동사·태는 핵심 동사부에서 읽습니다.',
      '한 줄 정리 : 중심어 → 핵심 동사 → 필요한 자리 → O/C 관계 순서로 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 한 번에 보기',
    paragraphs: ['앞에서 본 영역을 한 번에 확인해 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd50-f1',
        prompt: '두 문장을 비교한 설명으로 알맞은 것은?',
        sentence: 'She gave me a book. / The news made me happy.',
        options: [
          'a book과 happy는 둘 다 동사가 받는 같은 목적어이다',
          'me는 공통 목적어, book은 목적어, happy는 보어',
          'me는 앞 문장에서만 목적어이고 뒤 문장에서는 목적어가 아니다',
          '두 문장은 모두 4형식 수여 문장이고 보어는 어디에도 없다',
        ],
        correctIndex: 1,
        explanation: 'give는 두 목적어, make는 목적어+목적격보어 관계를 만듭니다.',
        areaId: 'oc',
      ),
      GrammarMcProblem(
        id: 'd50-f2',
        prompt: '같은 동사라도 형식이 달라질 수 있음을 가장 잘 보여 주는 것은?',
        sentence: '',
        options: [
          'She runs in the park. / He runs every morning.',
          'The soup smells good. / She smelled the soup.',
          'I am happy at home. / You are happy there now.',
          'He can swim very well. / She can swim very well.',
        ],
        correctIndex: 1,
        explanation: 'smell이 첫 문장에서는 2형식, 둘째 문장에서는 3형식으로 쓰였습니다.',
        areaId: 'pattern',
      ),
      GrammarMcProblem(
        id: 'd50-f3',
        prompt: '조동사 뒤 형태가 올바른 문장은?',
        sentence: '',
        options: [
          'She can sings well.',
          'She can sing well.',
          'She can singing well.',
          'She can sang well.',
        ],
        correctIndex: 1,
        explanation: 'can 뒤에는 동사원형 sing이 옵니다.',
        areaId: 'tense',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '문장의 형식을 판단할 때는 이름을 먼저 외우지 않습니다. 수식어를 잠시 걷어 내고 주어와 핵심 동사를 찾은 뒤, 동사가 어떤 자리를 필요로 하고 그 자리가 목적어인지 보어인지 관계를 확인하면 문장의 뼈대가 보입니다.',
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
