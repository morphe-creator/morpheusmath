import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 기초 순환1 — 형식 5단계 + 여러형식인 동사
///
/// B-02 1형식 · B-03 2형식 · B-04 3형식 · B-05 4형식 · B-06 5형식·정리 · B-07 여러형식인 동사
/// 맵 번호: 08 1형식 (전치사구 다음). Word 파일명은 07. B-07 맵 13 / Word 12.
///
/// 공통 지침:
/// - 라벨 암기보다 그 형식에서 동사가 만드는 의미
/// - 수식어구는 예문에서 보통 핵심 뒤
/// - 같은 동사라도 문장 구조에 따라 해석이 달라질 수 있음
///
/// // ── B-02 1형식 · 주어와 동사만으로 완성되는 핵심문장 ──
/// Word: 07_1형식_내용정리_개정본.docx (맵 번호는 08; Word 파일명은 07)
/// IDs: E-GR-B-02-T / E-GR-B-02-P · unitIndex 8

const b02Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '1형식',
    definition: '주어(S)와 동사(V)만으로 핵심문장이 완성되는 형식입니다.',
  ),
  GrammarGlossaryEntry(
    term: '자동사',
    definition: '목적어 없이도 사용할 수 있는 동사 또는 그런 쓰임입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적어',
    definition: '동사가 필요로 하는 대상. 자세한 내용은 3형식에서 배웁니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심문장에 시간·장소·방법 등의 추가 정보를 더하는 말입니다.',
  ),
];

const b02Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 가장 작은 핵심문장',
    paragraphs: [
      '앞에서 핵심문장은 “그 문장에서 동사가 요구하는 필수 자리가 모두 채워진 문장”이라고 배웠습니다. 1형식은 그중 가장 단순한 모습입니다.',
      '<<Birds fly.>>  →  새들이 난다.',
      '누가?  <<Birds>> / 무엇을 하는가?  <<fly>>',
      '여기까지 말하고 끝내도 문장이 자연스럽습니다. <<fly>>는 이 문장에서 뒤에 목적어나 보어를 반드시 요구하지 않습니다.',
      '이 단원의 약속  S+V를 외우는 것보다 “동사가 더 이상 필수 자리를 요구하지 않아 핵심문장이 완성되는가?”를 먼저 느낍니다. 동사 목록은 마지막에 한 번만 정리하고, 문제에서는 짧은 문장을 반복해서 읽습니다.',
      '한 줄 정리  1형식 = 주어(S) + 동사(V)만으로 핵심문장이 완성되는 구조.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b02-a1',
        prompt: '1형식의 핵심 구조로 알맞은 것은?',
        sentence: '',
        options: [
          'S + V',
          'S + V + O',
          'S + V + C',
          'S + V + O + C',
        ],
        correctIndex: 0,
        explanation: '1형식은 주어와 동사만으로 핵심문장이 완성됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. “뒤에 더 필요한가?”를 느껴 보기',
    paragraphs: [
      '형식 이름을 먼저 외우기보다 두 문장을 비교해 봅니다.',
      '<<The baby cried.>>  →  아기가 울었다.\n'
          '↳ <<cried>> 뒤에 반드시 “무엇을?”이 없어도 문장이 끝납니다. → S + V로 완성',
      '<<I like ...>>  →  나는 좋아한다 ...\n'
          '↳ 무엇을 좋아하는지 더 필요합니다. → <<I like music.>>처럼 대상이 있어야 자연스럽습니다.',
      '지금은 첫 번째 그림만 익힙니다. 동사 뒤에 필수적인 대상이나 설명이 더 필요하지 않으면 1형식의 핵심문장이 될 수 있습니다.',
      '한 줄 정리  1형식에서는 동사가 목적어나 보어를 더 요구하지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b02-a2',
        prompt: 'Birds fly.가 핵심문장으로 완성되는 이유는?',
        sentence: 'Birds fly.',
        options: [
          'fly 뒤에 목적어가 반드시 더 있어야 문장이 완성돼서',
          'fly가 이 문장에서 목적어나 보어를 더 요구하지 않아서',
          'Birds가 복수 명사라서 그 사실만으로 문장이 완성돼서',
          '문장 자체가 짧기만 하면 핵심문장으로 완성돼서',
        ],
        correctIndex: 1,
        explanation: 'fly는 이 문장에서 목적어나 보어를 더 요구하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b02-a5',
        prompt: '다음 중 1형식의 핵심문장으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          'The baby cried.',
          'I like music.',
          'She is happy.',
          'He gave me a book.',
        ],
        correctIndex: 0,
        explanation: 'cried는 목적어 없이도 이 문장에서 핵심 의미가 완성됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 자동사라는 이름',
    paragraphs: [
      '<<fly>>, <<cry>>, <<arrive>>, <<sleep>>처럼 목적어 없이도 사용할 수 있는 동사 또는 그런 쓰임을 자동사라고 합니다.',
      '<<Birds fly.>>  /  <<The baby cried.>>  /  <<We arrived.>>',
      '학교 문법에서는 1형식에 쓰이는 자동사를 “완전자동사”라고 부르기도 합니다. 지금은 이 이름을 외우기보다 “목적어 없이도 핵심문장이 완성된다”는 감각을 먼저 익히면 됩니다.',
      '용어보다 먼저  자동사 = 목적어 없이도 사용할 수 있는 동사 또는 그런 쓰임. 자세한 동사 분류는 단원 마지막에서 가볍게 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 문장이 길어져도 핵심은 그대로',
    paragraphs: [
      '앞 단원에서 전치사구를 배웠습니다. 1형식 문장에도 시간·장소 같은 수식어구가 자연스럽게 붙습니다.',
      '<<We arrived.>>  →  We + arrived → S + V',
      '<<We arrived at noon.>>  →  핵심은 <<We arrived>> / <<at noon>> = 언제?',
      '<<We arrived at the station.>>  →  핵심은 <<We arrived>> / <<at the station>> = 어디에?',
      '<<at noon>>, <<at the station>>을 붙였다고 새로운 형식이 생기는 것은 아닙니다. 핵심문장은 이미 <<We arrived>>에서 완성되었습니다.',
      '한 줄 정리  수식어구가 붙어 문장이 길어져도 S + V라는 핵심 구조는 바뀌지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b02-a3',
        prompt: 'We arrived at noon.에서 핵심문장은?',
        sentence: 'We arrived at noon.',
        options: [
          'We arrived',
          'at noon',
          'arrived at',
          'noon',
        ],
        correctIndex: 0,
        explanation: 'at noon은 “언제?”를 더하는 수식어구입니다.',
      ),
      GrammarMcProblem(
        id: 'b02-a4',
        prompt: 'We arrived at noon.에서 at noon의 역할은?',
        sentence: 'We arrived at noon.',
        options: [
          '목적어',
          '주격보어',
          '시간 수식어',
          '주어',
        ],
        correctIndex: 2,
        explanation: '핵심은 We arrived이고 at noon이 시간을 덧붙입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 장소·시간·방법을 붙여 보기',
    paragraphs: [
      '핵심문장 <<She laughed.>>에 장면을 하나씩 붙여 봅니다.',
      '방법  <<She laughed loudly.>>  →  <<loudly>> = 어떻게?',
      '장소  <<She laughed in the kitchen.>>  →  <<in the kitchen>> = 어디서?',
      '시간  <<She laughed after dinner.>>  →  <<after dinner>> = 언제?',
      '<<She laughed loudly in the kitchen after dinner.>>처럼 문장이 길어져도, 수식어를 잠시 걷어내면 핵심은 <<She laughed>>입니다.',
      '읽는 습관  문장이 길어지면 먼저 시간·장소·방법 같은 수식어구를 잠시 걷어내고, 동사가 요구하는 핵심 자리를 찾습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b02-a7',
        prompt: 'She laughed loudly in the kitchen.에서 수식어를 걷어낸 핵심은?',
        sentence: 'She laughed loudly in the kitchen.',
        options: [
          'She laughed',
          'loudly',
          'in the kitchen',
          'laughed in',
        ],
        correctIndex: 0,
        explanation: 'loudly와 in the kitchen은 방법·장소를 더하는 말입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 1형식은 “사람이 하는 행동”만 있는 것이 아니다',
    paragraphs: [
      '1형식을 “주어가 행동하는 문장”으로만 외우면 범위가 너무 좁아집니다. 목적어나 보어 없이 사건·변화·자연현상이 일어나는 문장도 1형식이 될 수 있습니다.',
      '<<An accident happened.>>  →  사고가 일어났다. → 어떤 일이 발생함',
      '<<The sun appeared.>>  →  해가 나타났다. → 나타남',
      '<<It rained.>>  →  비가 왔다. → 자연현상',
      '즉 1형식의 핵심은 “주어가 무엇을 한다”보다 더 넓게, S + V만으로 필요한 핵심 내용이 완성되는지 보는 것입니다.',
      '한 줄 정리  1형식은 움직임·반응뿐 아니라 발생·나타남·자연현상도 S + V만으로 완성될 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b02-a6',
        prompt: '다음 설명은 맞을까요?',
        sentence: '1형식은 사람이 행동하는 문장만을 말한다.',
        correctIsO: false,
        explanation: '1형식에는 행동뿐 아니라 사건의 발생, 나타남, 자연현상도 포함될 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 1형식 읽는 순서 · 세 단계만',
    paragraphs: [
      '예문  <<The children played outside.>>',
      '1단계  동사는 무엇인가?  →  <<played>>',
      '2단계  동사가 목적어나 보어를 더 요구하는가?  →  <<The children played.>>만으로 핵심문장 완성',
      '3단계  남은 말은 추가 정보인가?  →  <<outside>> = 어디서? → 수식어',
      '한 줄 정리  동사를 찾습니다 → 필수 자리가 더 필요한지 봅니다 → 남은 수식어를 구분합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 마지막 정리 · 1형식으로 자주 쓰이는 동사',
    paragraphs: [
      '아래 표는 외우기 위한 목록이라기보다, 1형식에서 자주 만나는 동사의 뜻을 눈에 익히기 위한 지도입니다. 지금은 “이런 동사들이 S + V로 자주 쓰이는구나” 정도로 기억하면 충분합니다.',
      '이동·도착  go, come, arrive, run, walk, swim  ·  예: arrive / run',
      '몸의 반응·소리  smile, laugh, cry, sleep, cough, bark  ·  예: smile / bark',
      '발생·나타남·사라짐  happen, appear, disappear  ·  예: happen / appear',
      '자연현상  rain, snow  ·  예: rain / snow',
      '다음에 확장할 내용  지금은 대표적인 1형식 쓰임으로 기억하고, 여러 형식으로 쓰이는 동사는 1~5형식을 모두 배운 뒤 별도 단원에서 비교합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b02-b1',
        prompt: 'The dog barked loudly.에서 핵심문장은?',
        sentence: 'The dog barked loudly.',
        options: [
          'The dog barked',
          'loudly',
          'barked loudly',
          'The dog',
        ],
        correctIndex: 0,
        explanation: 'loudly는 “어떻게?”를 더하는 수식어입니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b2',
        prompt: 'We swam at the beach.에서 at the beach는?',
        sentence: 'We swam at the beach.',
        options: [
          '목적어',
          '장소 수식어구',
          '주격보어',
          '동사',
        ],
        correctIndex: 1,
        explanation: 'We swam이 핵심이고 at the beach가 장소를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b3',
        prompt: '다음 중 S + V만으로 핵심문장이 완성되는 것은?',
        sentence: '',
        options: [
          'The children slept.',
          'I opened the box.',
          'She became tired.',
          'He gave me water.',
        ],
        correctIndex: 0,
        explanation: 'slept는 목적어나 보어 없이 핵심문장이 완성됩니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b4',
        prompt: 'An accident happened yesterday.에서 yesterday를 빼면 핵심문장이 완성되는가?',
        sentence: 'An accident happened yesterday.',
        options: [
          '완성된다',
          '완성되지 않는다',
        ],
        correctIndex: 0,
        explanation: 'An accident happened.만으로도 핵심문장이 완성됩니다. yesterday는 시간을 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b5',
        prompt: '다음 중 자동사적으로 쓰인 동사를 고르세요.',
        sentence: '',
        options: [
          'arrived - We arrived.',
          'liked - I liked music.',
          'made - She made a cake.',
          'gave - He gave me a book.',
        ],
        correctIndex: 0,
        explanation: 'We arrived.에서 arrive는 목적어 없이 쓰였습니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b6',
        prompt: 'It rained in the morning.의 핵심 구조는?',
        sentence: 'It rained in the morning.',
        options: [
          'It + rained',
          'rained + in',
          'in + the morning',
          'It + morning',
        ],
        correctIndex: 0,
        explanation: 'in the morning은 시간을 더하는 전치사구입니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b7',
        prompt: 'She smiled after class.에서 after class는 무엇을 더하는가?',
        sentence: 'She smiled after class.',
        options: [
          '시간',
          '목적 대상',
          '주어 설명',
          '목적어 설명',
        ],
        correctIndex: 0,
        explanation: 'after class는 “언제?”를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b8',
        prompt: '다음 중 수식어가 붙어 있지만 핵심은 1형식인 문장은?',
        sentence: '',
        options: [
          'They ran in the park.',
          'I need a pen.',
          'She is a student.',
          'They made me happy.',
        ],
        correctIndex: 0,
        explanation: '핵심은 They ran이고 in the park가 장소를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b9',
        prompt: 'The students arrived at school early.에서 핵심문장은?',
        sentence: 'The students arrived at school early.',
        options: [
          'The students arrived',
          'at school',
          'early',
          'at school early',
        ],
        correctIndex: 0,
        explanation: 'at school과 early를 걷어내면 S + V 핵심이 남습니다.',
      ),
      GrammarMcProblem(
        id: 'b02-b10',
        prompt: '1형식을 판단할 때 가장 중요한 질문은?',
        sentence: '',
        options: [
          '이 문장은 단어가 몇 개인가?',
          '동사 뒤에 필수 자리가 더 있나?',
          '이 문장에 전치사가 있나?',
          '이 문장의 주어가 사람인가?',
        ],
        correctIndex: 1,
        explanation: '형식은 문장 길이가 아니라 동사가 요구하는 필수 자리를 보고 판단합니다.',
      ),
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b02Practice = <GrammarMcProblem>[];



// ── B-03 2형식 · 주어를 설명하는 말이 있어야 완성되는 핵심문장 ──
/// Word: 08_2형식_내용정리_개정본2.docx (맵 번호는 09; Word 파일명은 08)
/// IDs: E-GR-B-03-T / E-GR-B-03-P · unitIndex 9

const b03Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '2형식',
    definition: '주어(S) + 동사(V) + 주격보어(SC)로 핵심문장이 완성되는 형식입니다.',
  ),
  GrammarGlossaryEntry(
    term: '보어(C)',
    definition: '앞에 나온 대상을 설명하여 문장의 의미를 완성하는 말입니다.',
  ),
  GrammarGlossaryEntry(
    term: '주격보어(SC)',
    definition: '주어가 무엇인지·어떤 상태인지 설명하는 보어입니다.',
  ),
  GrammarGlossaryEntry(
    term: '연결동사',
    definition:
        '주어와 주격보어를 이어 주는 2형식 동사를 설명할 때 쓰는 표현. be, become, look 등이 대표적입니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심문장에 시간·장소 등의 추가 정보를 더하는 말입니다.',
  ),
];

const b03Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 1형식에서 한 자리 더',
    paragraphs: [
      '앞 단원에서 1형식은 주어와 동사만으로 핵심문장이 완성된다고 배웠습니다.',
      '<<Birds fly.>>  →  새들이 난다.\n'
          '↳ <<Birds>> + <<fly>>만으로 핵심문장이 완성됩니다. → 1형식',
      '2형식은 동사 뒤에 “주어를 설명하는 자리”가 하나 더 있는 구조입니다.',
      '<<She is happy.>>  →  그녀는 행복하다.\n'
          '↳ 이 문장에서 <<is>>는 <<She>>가 어떤 상태인지 설명하는 <<happy>>와 함께 읽어야 합니다. → 2형식',
      '이 단원의 핵심  S+V+C라는 글자를 먼저 외우기보다 “동사 뒤의 말이 주어를 설명하고 있는가?”를 먼저 봅니다. 보어의 종류를 한꺼번에 암기하지 않고, 짧은 문장을 반복해서 읽으며 감각을 익힙니다.',
      '한 줄 정리  2형식 = 주어(S) + 동사(V) + 주어를 설명하는 말(SC).',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b03-a1',
        prompt: '2형식의 핵심 구조로 알맞은 것은?',
        sentence: '',
        options: [
          'S + V',
          'S + V + SC',
          'S + V + O',
          'S + V + O + OC',
        ],
        correctIndex: 1,
        explanation: '2형식은 주어와 동사 뒤에 주어를 설명하는 주격보어가 있어 핵심문장이 완성됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 보어는 주어를 설명한다',
    paragraphs: [
      '보어는 C를 약자로 쓰는데 complement의 약자로 뜻은 ‘보충, 보완하다.’입니다.',
      '2형식에서 동사 뒤에 와서 주어가 무엇인지, 어떤 상태인지 설명하는 말을 주격보어라고 합니다.',
      '<<She is happy.>>  →  <<happy>>가 <<She>>의 상태를 설명(행복함)  ·  She → happy\n'
          '<<Tom is a student.>>  →  <<a student>>가 <<Tom>>이 무엇인지 설명(학생)  ·  Tom → a student',
      '<<The soup smells good.>>  →  <<good>>이 <<The soup>>의 상태를 설명(좋음)  ·  The soup → good',
      '초입에서는 “S = C”처럼 생각해도 도움이 됩니다. 정확히는 수학의 등호라기보다, C가 S에 대한 설명이라는 뜻입니다.',
      '한 줄 정리  주격보어(SC) = 주어가 무엇인지·어떤 상태인지 설명하는 말.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b03-a2',
        prompt: 'She is happy.에서 happy의 역할은?',
        sentence: 'She is happy.',
        options: [
          'She를 설명하는 주격보어',
          'is 동사가 취하는 목적어',
          '때나 시간을 덧붙이는 수식어구',
          '문장에서 역할을 하는 본동사',
        ],
        correctIndex: 0,
        explanation: 'happy는 She가 어떤 상태인지 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-a3',
        prompt: 'Tom is a student.에서 a student가 목적어가 아닌 가장 큰 이유는?',
        sentence: 'Tom is a student.',
        options: [
          'a student가 Tom과 전혀 관계없는 말이라서',
          'a student가 Tom이 무엇인지 설명해서',
          'student가 명사 품사이기 때문에 목적어가 아니라서',
          'is가 과거형이 아니라 현재형이기 때문',
        ],
        correctIndex: 1,
        explanation: 'a student는 Tom이 무엇인지 설명합니다. Tom → a student 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 보어와 목적어를 가볍게 구분하기',
    paragraphs: [
      '동사 뒤에 명사나 형용사가 있다고 모두 목적어인 것은 아닙니다. “뒤의 말이 주어를 설명하는가?”를 먼저 확인합니다.',
      '2형식 · 주어 설명  <<Tom is a student.>>  →  Tom → a student · 보어\n'
          '3형식 · 대상  <<Tom likes music.>>  →  Tom ≠ music · 목적어',
      '2형식 · 주어 설명  <<She looks tired.>>  →  She → tired · 보어\n'
          '3형식 · 대상  <<She likes coffee.>>  →  She ≠ coffee · 목적어',
      '3형식은 뒤 단원에서 자세히 배웁니다. 지금은 “주어를 설명하면 보어”라는 감각만 잡으면 충분합니다.',
      '판단 질문  동사 뒤의 말이 “주어가 무엇인지 / 어떤 상태인지”를 설명하고 있는가? → 그렇다면 2형식의 주격보어일 가능성이 큽니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b03-a4',
        prompt: '다음 중 2형식의 핵심문장으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          'Birds fly.',
          'She looks tired.',
          'I like music.',
          'He gave me a book.',
        ],
        correctIndex: 1,
        explanation: 'tired가 She의 상태를 설명하므로 S + V + SC입니다.',
      ),
      GrammarMcProblem(
        id: 'b03-a8',
        prompt: '2형식에서 보어를 판단할 때 가장 중요한 질문은?',
        sentence: '',
        options: [
          '뒤에 오는 단어가 몇 글자인지 세는가?',
          '동사 뒤의 말이 주어를 설명하는가?',
          '문장 안에 전치사가 들어 있는지만 보는가?',
          '나오는 명사가 복수로 쓰였는지만 보는가?',
        ],
        correctIndex: 1,
        explanation: '2형식에서는 동사 뒤의 말이 주어를 설명하는지 확인하는 것이 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 보어 자리에는 무엇이 올까?',
    paragraphs: [
      '2형식의 보어 자리에는 초급 단계에서 주로 형용사나 명사가 옵니다. 지금은 두 모습만 익히면 충분합니다.',
      '형용사 · 상태를 설명  <<She is happy.>>  /  <<The soup tastes good.>>  /  <<The sky became dark.>>',
      '명사 · 주어가 무엇인지 설명  <<Tom is a student.>>  /  <<My brother became a doctor.>>',
      '형용사냐 명사냐를 따로 외우기보다, 둘 다 “주어를 설명한다”는 공통점에 먼저 집중합니다.',
      '한 줄 정리  보어는 모양보다 역할이 중요하다: 주어를 설명하면 주격보어.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b03-a5',
        prompt: 'The soup tastes good.에서 good이 설명하는 것은?',
        sentence: 'The soup tastes good.',
        options: [
          'tastes',
          'The soup',
          '숨겨진 목적어',
          '시간',
        ],
        correctIndex: 1,
        explanation: 'good은 수프가 어떤 상태로 맛이 나는지 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 문장이 길어져도 핵심은 그대로',
    paragraphs: [
      '전치사구 단원에서 배운 것처럼, 2형식에도 시간·장소 같은 수식어구가 붙을 수 있습니다.',
      '<<She was happy at school.>>  →  핵심 <<She was happy.>> (S + V + SC)  /  <<at school>> = 어디서?',
      '<<Tom became a doctor in 2020.>>  →  핵심 <<Tom became a doctor.>> (S + V + SC)  /  <<in 2020>> = 언제?',
      '<<The soup smells good in the kitchen.>>  →  핵심 <<The soup smells good.>> (S + V + SC)  /  <<in the kitchen>> = 어디서?',
      '수식어구를 걷어내도 주어를 설명하는 보어는 남아 있어야 2형식의 핵심문장이 유지됩니다.',
      '한 줄 정리  수식어구가 붙어 길어져도 핵심은 S + V + SC.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b03-a6',
        prompt: 'She was happy at school.에서 at school을 빼면 핵심 형식이 바뀌는가?',
        sentence: 'She was happy at school.',
        options: [
          '바뀐다',
          '바뀌지 않는다',
        ],
        correctIndex: 1,
        explanation: '핵심은 She was happy이고 at school은 장소를 더하는 수식어구입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. be만 2형식인 것은 아니다',
    paragraphs: [
      '처음에는 be동사가 가장 쉽지만, 2형식에서는 “주어의 상태·변화·느낌”을 연결하는 여러 동사를 만납니다.',
      '상태·정체  be  ·  예: <<She is happy.>>  ·  She → happy\n'
          '변화  become, get, grow, turn  ·  예: <<The sky became dark.>>  ·  sky → dark',
      '감각·인상  look, sound, smell, taste, feel  ·  예: <<The soup tastes good.>>  ·  soup → good\n'
          '유지·계속  stay, remain  ·  예: <<He stayed calm.>>  ·  He → calm',
      '겉보기·판단  seem  ·  예: <<She seems tired.>>  ·  She → tired',
      '지금은 이 동사들을 한꺼번에 외우지 않습니다. “뒤의 보어가 주어를 설명한다”는 공통점만 먼저 봅니다.',
      '한 줄 정리  2형식 동사는 주어와 보어를 이어 주는 역할을 합니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b03-a7',
        prompt: '다음 설명은 맞을까요?',
        sentence: '2형식에서는 be동사만 사용할 수 있다.',
        correctIsO: false,
        explanation:
            'be 외에도 become, look, sound, smell, taste, feel, stay, seem 등이 2형식으로 자주 쓰입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 감각동사 뒤에서는 주어의 상태를 설명한다',
    paragraphs: [
      'look, sound, smell, taste, feel은 2형식에서 주어가 어떻게 보이고·들리고·느껴지는지를 설명합니다.',
      '<<The soup tastes good.>>  →  수프가 good한 상태로 맛이 난다. → <<good>>은 soup 설명',
      '<<The music sounds beautiful.>>  →  음악이 beautiful하게 들린다. → <<beautiful>>은 music 설명',
      '<<She looks tired.>>  →  그녀가 tired해 보인다. → <<tired>>는 She 설명',
      '여기서는 “어떻게 동작했는가?”보다 “주어가 어떤 상태로 느껴지는가?”를 표현합니다. 자세한 형용사·부사 구분은 해당 단원에서 다시 다룹니다.',
      '읽는 질문  동사 뒤의 말이 행동 방식을 꾸미는가, 아니면 주어의 상태를 설명하는가? 2형식에서는 주어의 상태를 설명합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 2형식 읽는 순서 · 세 단계만',
    paragraphs: [
      '예문  <<The soup tastes good.>>',
      '1단계  동사는 무엇인가?  →  <<Tastes>>',
      '2단계  동사 뒤의 말은 누구를 설명하는가?  →  <<good>>은 <<The soup>>를 설명',
      '3단계  주어 설명이 맞다면?  →  S + V + SC → 2형식',
      '한 줄 정리  동사를 찾습니다 → 뒤의 말이 주어를 설명하는지 봅니다 → S + V + SC를 확인합니다. 해석은 “주어는 보어입니다.”',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 마지막 정리 · 2형식으로 자주 쓰이는 동사',
    paragraphs: [
      '아래 표는 외우기 위한 목록이라기보다, 2형식에서 자주 만나는 동사의 의미를 눈에 익히기 위한 지도입니다. 지금은 “이 동사 뒤의 말이 주어를 설명하는구나” 정도로 기억하면 충분합니다.',
      '상태·정체  be  ·  예: <<She is happy.>>\n'
          '변화  become, get, grow, turn  ·  예: <<The sky became dark.>>',
      '감각·인상  look, sound, smell, taste, feel  ·  예: <<The soup tastes good.>>',
      '유지·계속  stay, remain  ·  예: <<He stayed calm.>>\n'
          '겉보기·판단  seem  ·  예: <<She seems tired.>>',
      '기억할 것  지금은 이 동사들의 대표적인 2형식 쓰임을 먼저 익힙니다. 1~5형식을 모두 배운 뒤에는 같은 동사가 다른 형식으로 쓰이는 경우를 별도의 단원에서 비교합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b03-b1',
        prompt: 'The sky became dark.에서 주격보어는?',
        sentence: 'The sky became dark.',
        options: [
          'The sky',
          'became',
          'dark',
          '없음',
        ],
        correctIndex: 2,
        explanation: 'dark가 The sky의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b2',
        prompt: 'My brother is a doctor.에서 a doctor가 설명하는 것은?',
        sentence: 'My brother is a doctor.',
        options: [
          'My brother',
          'is',
          '숨겨진 목적어',
          'doctor 자신',
        ],
        correctIndex: 0,
        explanation: 'a doctor는 My brother가 무엇인지 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b3',
        prompt: '다음 중 2형식인 문장은?',
        sentence: '',
        options: [
          'The baby slept.',
          'The milk smells fresh.',
          'I opened the door.',
          'She bought a book.',
        ],
        correctIndex: 1,
        explanation: 'fresh가 The milk를 설명하므로 2형식입니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b4',
        prompt: 'He stayed calm during the test.에서 핵심문장은?',
        sentence: 'He stayed calm during the test.',
        options: [
          'He stayed calm',
          'during the test',
          'stayed during',
          'calm during',
        ],
        correctIndex: 0,
        explanation: 'during the test는 시간을 더하는 수식어구입니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b5',
        prompt: 'The music sounds beautiful.에서 beautiful의 역할은?',
        sentence: 'The music sounds beautiful.',
        options: [
          'music을 설명하는 주격보어',
          'sounds의 목적어',
          '방법 부사',
          '주어',
        ],
        correctIndex: 0,
        explanation: 'beautiful은 The music의 느낌을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b6',
        prompt: '다음 중 보어가 명사인 2형식 문장은?',
        sentence: '',
        options: [
          'She is kind.',
          'Tom became a teacher.',
          'The soup tastes good.',
          'The room looks clean.',
        ],
        correctIndex: 1,
        explanation: 'a teacher는 명사이고 Tom이 무엇이 되었는지 설명하는 보어입니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b7',
        prompt: '다음 중 보어가 형용사인 2형식 문장은?',
        sentence: '',
        options: [
          'My father is a teacher.',
          'She became a doctor.',
          'The water feels cold.',
          'Tom is my friend.',
        ],
        correctIndex: 2,
        explanation: 'cold는 형용사이고 The water의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b8',
        prompt: 'She looks tired in the morning.에서 in the morning은?',
        sentence: 'She looks tired in the morning.',
        options: [
          '주격보어',
          '목적어',
          '시간 수식어구',
          '주어',
        ],
        correctIndex: 2,
        explanation: '핵심은 She looks tired이고 in the morning이 시간을 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b9',
        prompt: '다음 중 1형식과 2형식의 차이를 가장 잘 설명한 것은?',
        sentence: '',
        options: [
          '1형식의 문장은 언제나 짧고 2형식의 문장은 언제나 더 길다고 본다',
          '1형식은 S+V로 완성되고 2형식은 주어 설명인 SC가 더 필요하다',
          '2형식 문장에는 동사 자리가 아예 하나도 들어가지 않는다고 본다',
          '1형식 문장에는 주어 자리가 아예 하나도 들어가지 않는다고 본다',
        ],
        correctIndex: 1,
        explanation: '1형식은 S + V로 완성되지만 2형식은 주어 설명인 SC가 더 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'b03-b10',
        prompt: 'The cookies smell sweet.를 읽는 방법으로 알맞은 것은?',
        sentence: 'The cookies smell sweet.',
        options: [
          'sweet가 cookies의 상태를 설명한다',
          'sweet가 숨겨진 대상을 뜻한다',
          'cookies가 sweet를 목적어로 가진다',
          'smell이 주어다',
        ],
        correctIndex: 0,
        explanation: 'sweet는 cookies의 상태·느낌을 설명하는 주격보어입니다.',
      ),
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b03Practice = <GrammarMcProblem>[];

// ── B-04 3형식 · 동사가 필요로 하는 대상을 목적어로 채우는 핵심문장 ──
/// Word: 09_3형식_내용정리_개정본.docx (맵 번호는 10; Word 파일명은 09)
/// IDs: E-GR-B-04-T / E-GR-B-04-P · unitIndex 10

const b04Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '3형식',
    definition: '주어(S) + 동사(V) + 목적어(O)로 핵심문장이 완성되는 형식입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적어(O)',
    definition: '동사가 필요로 하는 대상이나 내용을 채우는 말입니다.',
  ),
  GrammarGlossaryEntry(
    term: '타동사',
    definition: '목적어를 취하는 동사 또는 그런 쓰임입니다.',
  ),
  GrammarGlossaryEntry(
    term: '주격보어(SC)',
    definition: '주어를 설명하는 말. 2형식에서 배운 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심문장에 시간·장소 등의 추가 정보를 더하는 말입니다.',
  ),
];

const b04Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 2형식과 3형식은 무엇이 다를까?',
    paragraphs: [
      '앞 단원에서 2형식은 동사 뒤의 말이 주어를 설명한다고 배웠습니다. 3형식에서는 동사 뒤에 “주어를 설명하는 말”이 아니라, 동사가 필요로 하는 대상이 옵니다.',
      '<<She is happy.>>  →  그녀는 행복하다.\n'
          '↳ <<happy>>가 <<She>>의 상태를 설명 → 2형식',
      '<<I like music.>>  →  나는 음악을 좋아한다.\n'
          '↳ <<music>>은 <<like>>의 대상 → 3형식',
      '<<Tom knows Mina.>>  →  톰은 미나를 안다.\n'
          '↳ <<Mina>>는 <<know>>의 대상 → 3형식',
      '이 단원의 약속  S+V+O라는 글자를 먼저 외우기보다 “이 동사는 무엇을? 누구를? 어디를? 같은 대상이 더 필요한가?”를 먼저 봅니다. 목적어를 단순히 ‘행동을 받는 것’으로 외우지 않고, 동사의 뜻을 완성하는 대상·내용의 자리로 이해합니다.',
      '한 줄 정리  2형식은 주어를 설명하고, 3형식은 동사가 필요로 하는 대상을 목적어로 채웁니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-a1',
        prompt: '3형식의 핵심 구조로 알맞은 것은?',
        sentence: '',
        options: [
          'S + V',
          'S + V + SC',
          'S + V + O',
          'S + V + IO + DO',
        ],
        correctIndex: 2,
        explanation: '3형식은 주어와 동사 뒤에 동사가 필요로 하는 목적어가 있어 핵심문장이 완성됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 3형식의 기본 모습',
    paragraphs: [
      '다음 문장을 읽어 봅시다.',
      '<<I like music.>>  →  I = 누가? / like = 좋아한다 / music = 무엇을?',
      '<<She needs water.>>  →  She = 누가? / needs = 필요로 한다 / water = 무엇을?',
      '<<We visited the museum.>>  →  We = 누가? / visited = 방문했다 / the museum = 어디를?',
      '이 문장들에서는 동사 뒤에 대상이 있어야 우리가 말하려는 뜻이 완성됩니다. “I like ...”, “She needs ...”처럼 끝내면 보통 무엇을 좋아하는지, 무엇이 필요한지 더 알고 싶어집니다.',
      '한 줄 정리  3형식 = 주어(S) + 동사(V) + 목적어(O).',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-a2',
        prompt: 'I like music.에서 music의 역할은?',
        sentence: 'I like music.',
        options: [
          'I를 설명하는 주격보어',
          'like의 목적어',
          '시간 수식어구',
          '동사',
        ],
        correctIndex: 1,
        explanation: 'music은 I를 설명하는 말이 아니라 “무엇을 좋아하는가?”를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b04-a4',
        prompt: '다음 중 3형식의 핵심문장으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          'Birds fly.',
          'She is happy.',
          'I need water.',
          'Tom became tired.',
        ],
        correctIndex: 2,
        explanation: 'need가 “무엇이 필요한가?”라는 대상을 요구하고 water가 그 자리를 채웁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 목적어는 동사가 필요로 하는 대상을 채운다',
    paragraphs: [
      '3형식에서 동사 뒤에 와서 “무엇을?”, “누구를?”, “어디를?”처럼 동사가 필요로 하는 대상·내용을 채우는 자리를 목적어라고 합니다.',
      '목적어를 “행동을 받는 것”이라고만 외우면 like, know, have 같은 동사를 설명하기 어렵습니다. 실제로는 물리적인 행동이 없어도 동사가 필요로 하는 대상·내용을 채우면 목적어가 될 수 있습니다.',
      '<<I like music.>>  →  목적어 <<music>>  ·  무엇을 좋아하는가? → music',
      '<<She knows him.>>  →  목적어 <<him>>  ·  누구를 아는가? → him',
      '<<We have a car.>>  →  목적어 <<a car>>  ·  무엇을 가지고 있는가? → a car',
      '<<They need help.>>  →  목적어 <<help>>  ·  무엇이 필요한가? → help',
      '한 줄 정리  목적어(O) = 동사의 뜻을 완성하기 위해 필요한 대상이나 내용을 채우는 말.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-a3',
        prompt: '목적어에 대한 설명으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '언제나 물리적인 행동을 직접 받는 대상만을 말함',
          '동사가 필요로 하는 대상이나 내용을 채우는 말',
          '주어가 어떤 상태인지만 설명하는 보어를 말함',
          '언제나 전치사 바로 뒤에만 놓이는 말을 가리킴',
        ],
        correctIndex: 1,
        explanation: '목적어는 물리적인 행동 여부와 상관없이 동사가 필요로 하는 대상·내용을 채울 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b04-a6',
        prompt: '다음 설명은 맞을까요?',
        sentence: '목적어는 반드시 행동을 직접 받는 사물이어야 한다.',
        correctIsO: false,
        explanation:
            'like music, know him, have a bike처럼 행동을 직접 받지 않아도 목적어가 될 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 보어와 목적어는 역할이 다르다',
    paragraphs: [
      '동사 뒤에 명사가 온다고 모두 목적어는 아닙니다. 2형식에서는 뒤의 말이 주어를 설명했고, 3형식에서는 뒤의 말이 동사의 대상입니다.',
      '2형식 · 주어 설명  <<Tom is a student.>>  →  Tom → a student  ·  a student가 Tom을 설명 → SC\n'
          '3형식 · 동사의 대상  <<Tom likes music.>>  →  Tom ≠ music  ·  music은 likes의 대상 → O',
      '2형식 · 주어 설명  <<Mina became a doctor.>>  →  Mina → a doctor  ·  a doctor가 Mina를 설명 → SC\n'
          '3형식 · 동사의 대상  <<Mina knows the doctor.>>  →  Mina ≠ the doctor  ·  the doctor는 knows의 대상 → O',
      '판단 질문  동사 뒤의 말이 “주어가 무엇인지·어떤 상태인지” 설명하는가? → 보어. 동사가 “무엇을·누구를·어디를” 같은 대상을 요구하고 있는가? → 목적어.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-a5',
        prompt: 'Tom is a student.와 Tom likes music.의 차이를 가장 잘 설명한 것은?',
        sentence: '',
        options: [
          '두 문장 모두 동사 뒤의 명사가 목적어 자리라고 본다',
          'a student는 Tom을 설명하고 music은 likes의 대상이다',
          'music이 Tom이 어떤 사람인지 설명하는 보어라고 본다',
          'a student와 music은 둘 다 문장을 꾸며 주는 수식어라고 본다',
        ],
        correctIndex: 1,
        explanation:
            'a student는 Tom이 무엇인지 설명하는 보어이고, music은 likes의 대상인 목적어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 목적어 자리에는 명사와 대명사가 자주 온다',
    paragraphs: [
      '목적어 자리에는 사람·사물·생각 등을 나타내는 명사나 대명사가 자주 옵니다. 지금은 모양을 많이 외우기보다 “동사의 대상 자리”라는 역할에 집중합니다.',
      '명사·명사구  <<I read a book.>>  /  <<She likes chocolate.>>  /  <<We visited the park.>>',
      '대명사  <<I know him.>>  /  <<She helped me.>>  /  <<We saw them.>>',
      'me, him, her, us, them 같은 목적격 대명사의 자세한 변화는 대명사 단원에서 다시 배웁니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 타동사라는 이름',
    paragraphs: [
      '목적어를 취하는 동사 또는 그런 쓰임을 타동사라고 합니다. 3형식에서는 타동사가 목적어 하나와 함께 핵심문장을 만듭니다.',
      '<<I like music.>>  →  I(S) + like(V) + music(O)',
      '<<She needs water.>>  →  She(S) + needs(V) + water(O)',
      '<<They watched the movie.>>  →  They(S) + watched(V) + the movie(O)',
      '기억할 것  지금은 “타동사 = 목적어가 필요한 동사 또는 쓰임” 정도로 이해하면 충분합니다. 4형식과 5형식에서도 목적어가 등장하므로, 더 자세한 구분은 뒤에서 자연스럽게 확장합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 문장이 길어져도 핵심은 그대로',
    paragraphs: [
      '전치사구 단원에서 배운 것처럼, 3형식에도 시간·장소 등의 수식어구가 붙을 수 있습니다. 수식어구를 걷어내면 S + V + O의 핵심문장이 남습니다.',
      '<<I read a book at home.>>  →  핵심 <<I read a book.>> (S + V + O)  /  <<at home>> = 어디서?',
      '<<She watches TV after dinner.>>  →  핵심 <<She watches TV.>> (S + V + O)  /  <<after dinner>> = 언제?',
      '<<We visited the museum on Sunday.>>  →  핵심 <<We visited the museum.>> (S + V + O)  /  <<on Sunday>> = 언제?',
      '한 줄 정리  수식어구가 붙어 길어져도 핵심은 S + V + O.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-a7',
        prompt: 'I read a book at home.에서 3형식의 목적어는?',
        sentence: 'I read a book at home.',
        options: [
          'I',
          'read',
          'a book',
          'at home',
        ],
        correctIndex: 2,
        explanation: 'read의 대상은 a book이고 at home은 장소를 더하는 수식어구입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 전치사 뒤의 명사와 3형식 목적어를 섞지 않기',
    paragraphs: [
      '예를 들어 <<I read a book in the library.>>에서 3형식의 목적어는 <<a book>>입니다. <<in the library>>는 장소를 더하는 전치사구입니다.',
      'I  →  주어 S\n'
          'read  →  동사 V\n'
          'a book  →  목적어 O · read의 대상\n'
          'in the library  →  장소 수식어구 · 이번 문장의 핵심 형식 밖의 추가 정보',
      '문법에서는 전치사 뒤의 명사를 “전치사의 목적어”라고 부르기도 하지만, 문장의 1~5형식을 찾을 때 말하는 O와는 역할을 구분해서 봅니다. 지금은 전치사구 전체를 한 덩어리로 읽으면 충분합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 3형식 읽는 순서 · 세 단계만',
    paragraphs: [
      '예문  <<She likes music.>>',
      '1단계  동사는 무엇인가?  →  <<likes>>',
      '2단계  동사가 필요로 하는 대상은 무엇인가?  →  무엇을 좋아하는가? → <<music>>',
      '3단계  대상까지 채우면?  →  She + likes + music → S + V + O → 3형식',
      '한 줄 정리  동사를 찾습니다 → 무엇을·누구를·어디를 같은 대상이 필요한지 봅니다 → 목적어까지 채워 S + V + O를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-a8',
        prompt: '3형식을 판단할 때 가장 중요한 질문은?',
        sentence: '',
        options: [
          '이 문장은 단어가 몇 개인가?',
          '동사가 목적어를 필요로 하는가?',
          '이 문장에 전치사가 있나?',
          '이 문장의 주어가 사람인가?',
        ],
        correctIndex: 1,
        explanation: '3형식은 동사가 무엇을·누구를·어디를 같은 대상을 필요로 하는지 확인하는 것이 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '10. 마지막 정리 · 3형식으로 자주 쓰이는 동사',
    paragraphs: [
      '아래 표는 외우기 위한 긴 목록이라기보다, 3형식에서 자주 만나는 동사의 뜻을 무리로 눈에 익히기 위한 지도입니다. 지금은 “이 동사는 뒤에 대상 하나를 자주 데리고 오는구나” 정도로 기억하면 충분합니다.',
      '좋아함·원함·필요  like, love, want, need, prefer  ·  예: <<I like music.>>  /  <<She needs help.>>',
      '앎·이해·기억  know, understand, remember, forget  ·  예: <<I know him.>>  /  <<She remembers the name.>>',
      '소유  have, own  ·  예: <<We have a car.>>  /  <<He owns a bike.>>',
      '보고·읽고·사용  watch, read, use  ·  예: <<They watched the movie.>>  /  <<I use a computer.>>',
      '만남·방문  meet, visit  ·  예: <<We met Mina.>>  /  <<They visited Seoul.>>',
      '먹고·마심  eat, drink  ·  예: <<He ate lunch.>>  /  <<She drank water.>>',
      '대상에 하는 행동  open, close, help  ·  예: <<She opened the door.>>  /  <<I helped him.>>',
      '기억할 것  지금은 위 동사들의 대표적인 3형식 쓰임을 먼저 익힙니다. 한 동사가 언제나 한 형식으로만 쓰이는 것은 아니며, 1~5형식을 모두 배운 뒤 「여러 형식으로 쓰이는 동사」에서 문장 구조와 의미를 함께 비교합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b04-b1',
        prompt: 'She needs help.에서 목적어는?',
        sentence: 'She needs help.',
        options: [
          'She',
          'needs',
          'help',
          '없음',
        ],
        correctIndex: 2,
        explanation: 'help가 needs의 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b2',
        prompt: 'We visited the park yesterday.에서 핵심문장은?',
        sentence: 'We visited the park yesterday.',
        options: [
          'We visited',
          'the park yesterday',
          'We visited the park',
          'yesterday',
        ],
        correctIndex: 2,
        explanation: 'yesterday는 시간을 더하는 수식어입니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b3',
        prompt: '다음 중 3형식인 문장은?',
        sentence: '',
        options: [
          'The baby cried.',
          'The soup smells good.',
          'I know Mina.',
          'The sky became dark.',
        ],
        correctIndex: 2,
        explanation: 'Mina가 know의 대상이므로 S + V + O입니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b4',
        prompt: 'I have a bike.에서 a bike의 역할은?',
        sentence: 'I have a bike.',
        options: [
          'I를 설명하는 보어',
          'have의 목적어',
          '장소 수식어',
          '동사',
        ],
        correctIndex: 1,
        explanation: 'a bike는 “무엇을 가지고 있는가?”를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b5',
        prompt: 'She is a teacher.에서 a teacher와 같은 역할을 하는 것은?',
        sentence: 'She is a teacher.',
        options: [
          'I like music.의 music',
          'Tom became a doctor.의 a doctor',
          'We visited Seoul.의 Seoul',
          'She needs water.의 water',
        ],
        correctIndex: 1,
        explanation: '두 표현 모두 주어가 무엇인지 설명하는 주격보어입니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b6',
        prompt: 'They watched the movie at home.에서 at home은?',
        sentence: 'They watched the movie at home.',
        options: [
          '목적어',
          '주격보어',
          '장소 수식어구',
          '주어',
        ],
        correctIndex: 2,
        explanation: '핵심은 They watched the movie이고 at home은 장소를 더합니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b7',
        prompt: 'I know him.에서 him은 무엇을 채우는가?',
        sentence: 'I know him.',
        options: [
          '누가 아는가?',
          '누구를 아는가?',
          '어디에서 아는가?',
          '어떤 상태인가?',
        ],
        correctIndex: 1,
        explanation: 'him은 know가 필요로 하는 사람 대상을 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b8',
        prompt: '다음 중 목적어가 대명사인 문장은?',
        sentence: '',
        options: [
          'She likes apples.',
          'We know him.',
          'Tom is happy.',
          'Birds fly.',
        ],
        correctIndex: 1,
        explanation: 'him은 목적격 대명사로 목적어 자리에 쓰였습니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b9',
        prompt: '다음 중 2형식과 3형식의 차이를 가장 잘 설명한 것은?',
        sentence: '',
        options: [
          '2형식은 언제나 be동사만 쓰고 3형식은 언제나 과거 시제만 쓴다고 본다',
          '2형식의 뒤 말은 주어를 설명하고 3형식의 뒤 말은 동사의 대상이다',
          '3형식 문장에는 동사 자리가 하나도 필요하지 않다고 본다',
          '2형식 문장에는 주어 자리가 하나도 필요하지 않다고 본다',
        ],
        correctIndex: 1,
        explanation: '2형식은 주어 설명, 3형식은 동사의 대상이라는 역할 차이가 핵심입니다.',
      ),
      GrammarMcProblem(
        id: 'b04-b10',
        prompt: 'We use computers at school.을 읽는 방법으로 알맞은 것은?',
        sentence: 'We use computers at school.',
        options: [
          'computers가 We라는 사람이 무엇인지 설명해 주는 보어라고 본다',
          'computers는 use의 대상이고 at school은 장소 정보다',
          'at school이 use가 필요로 하는 목적어의 자리라고 본다',
          'use가 문장의 주어이고 computers가 동사 자리라고 본다',
        ],
        correctIndex: 1,
        explanation: 'computers는 use의 목적어이고 at school은 장소 수식어구입니다.',
      ),
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b04Practice = <GrammarMcProblem>[];

// ── B-05 4형식 · 동사가 “누구에게 + 무엇을” 두 자리를 채우는 핵심문장 ──
/// Word: 10_4형식_내용정리_개정본.docx (맵 번호는 11; Word 파일명은 10)
/// IDs: E-GR-B-05-T / E-GR-B-05-P · unitIndex 11

const b05Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '4형식',
    definition: '주어(S) + 동사(V) + 간접목적어(IO) + 직접목적어(DO)로 핵심문장이 완성되는 형식입니다.',
  ),
  GrammarGlossaryEntry(
    term: '간접목적어(IO)',
    definition: '보통 “누구에게?”에 해당하며, 전달·혜택을 받는 쪽을 나타내는 목적어입니다.',
  ),
  GrammarGlossaryEntry(
    term: '직접목적어(DO)',
    definition: '보통 “무엇을?”에 해당하며, 전달되는 물건·정보·내용 등을 나타내는 목적어입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적어(O)',
    definition: '동사가 필요로 하는 대상이나 내용을 채우는 말. 4형식에서는 목적어가 두 개 등장합니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심문장에 시간·장소 등의 추가 정보를 더하는 말입니다.',
  ),
];

const b05Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 3형식에서 한 자리 더 늘어난다',
    paragraphs: [
      '3형식에서는 동사 뒤에 목적어 하나가 왔습니다. 4형식에서는 동사가 “누구에게?”와 “무엇을?” 두 자리를 함께 채웁니다.',
      '<<I read a book.>>  →  나는 책을 읽는다.\n'
          '↳ <<a book>> = 무엇을?  →  S + V + O → 3형식',
      '<<I gave Mina a book.>>  →  나는 미나에게 책을 주었다.\n'
          '↳ <<Mina>> = 누구에게? / <<a book>> = 무엇을?  →  S + V + IO + DO → 4형식',
      '<<She showed me the picture.>>  →  그녀는 나에게 그 사진을 보여 주었다.\n'
          '↳ <<me>> = 누구에게? / <<the picture>> = 무엇을?  →  S + V + IO + DO → 4형식',
      '이 단원의 약속  이번 단원의 핵심약자를 먼저 외우기보다 “이 동사는 누구에게? 무엇을? 두 내용을 함께 필요로 하는가?”를 먼저 봅니다. 4형식은 사람과 사물 두 개를 무조건 세는 구조가 아니라, 동사가 ‘받는 사람·대상’과 ‘전달되는 것·내용’을 함께 요구하는 구조입니다.',
      '한 줄 정리  3형식은 동사 뒤에 목적어 하나, 4형식은 “누구에게 + 무엇을” 두 목적어가 핵심문장을 채웁니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-a1',
        prompt: '4형식의 핵심 구조로 알맞은 것은?',
        sentence: '',
        options: [
          'S + V',
          'S + V + O',
          'S + V + IO + DO',
          'S + V + O + OC',
        ],
        correctIndex: 2,
        explanation: '4형식은 동사 뒤에 “누구에게?”와 “무엇을?” 두 목적어가 옵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 4형식의 기본 모습',
    paragraphs: [
      '다음 문장을 읽어 봅시다.',
      '<<She gave me a gift.>>  →  She = 누가? / gave = 주었다 / me = 누구에게? / a gift = 무엇을?',
      '<<Dad bought me lunch.>>  →  Dad = 누가? / bought = 사 주었다 / me = 누구에게? / lunch = 무엇을?',
      '<<The teacher taught us English.>>  →  The teacher = 누가? / taught = 가르쳤다 / us = 누구에게? / English = 무엇을?',
      '4형식으로 쓸 때는 동사 뒤의 두 목적어가 모두 핵심 성분입니다. 하나를 뺀다고 언제나 틀린 문장이 되는 것은 아니지만, 4형식 구조가 아니게 되거나 전달되는 의미가 달라질 수 있습니다.',
      '한 줄 정리  4형식 = 주어(S) + 동사(V) + 간접목적어(IO) + 직접목적어(DO).',
      '해석 : 주어가 간접목적어에게 직접목적어를 동사한다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-a2',
        prompt: 'She gave me a gift.에서 me의 역할은?',
        sentence: 'She gave me a gift.',
        options: [
          '주어',
          '간접목적어',
          '직접목적어',
          '수식어구',
        ],
        correctIndex: 1,
        explanation: 'me는 “누구에게 주었나?”를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b05-a3',
        prompt: 'She gave me a gift.에서 a gift의 역할은?',
        sentence: 'She gave me a gift.',
        options: [
          '간접목적어',
          '직접목적어',
          '주격보어',
          '동사',
        ],
        correctIndex: 1,
        explanation: 'a gift는 “무엇을 주었나?”를 채웁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 첫 번째 목적어는 “누구에게?”',
    paragraphs: [
      '동사 바로 뒤의 첫 번째 목적어는 보통 어떤 사람이나 대상을 가리키며, 전달·혜택을 받는 쪽을 나타냅니다. 이를 간접목적어라고 합니다.',
      '<<She gave me a gift.>>  →  간접목적어 <<me>>  ·  누구에게 주었나? → 나에게',
      '<<Tom sent Mina a message.>>  →  간접목적어 <<Mina>>  ·  누구에게 보냈나? → 미나에게',
      '<<Dad bought us lunch.>>  →  간접목적어 <<us>>  ·  누구를 위해 사 주었나? → 우리에게',
      '한 줄 정리  간접목적어(IO) = 보통 “누구에게?”에 해당하며, 전달이나 혜택을 받는 쪽을 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-a4',
        prompt: '간접목적어를 찾을 때 가장 도움이 되는 질문은?',
        sentence: '',
        options: [
          '누가?',
          '어떤 상태인가?',
          '누구에게?',
          '언제?',
        ],
        correctIndex: 2,
        explanation: '간접목적어는 보통 전달·혜택을 받는 쪽을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 두 번째 목적어는 “무엇을?”',
    paragraphs: [
      '두 번째 목적어는 실제로 전달되는 물건, 정보, 내용 등을 나타냅니다. 이를 직접목적어라고 합니다.',
      '<<She gave me a gift.>>  →  직접목적어 <<a gift>>  ·  무엇을 주었나? → 선물을',
      '<<Tom sent Mina a message.>>  →  직접목적어 <<a message>>  ·  무엇을 보냈나? → 메시지를',
      '<<The teacher taught us English.>>  →  직접목적어 <<English>>  ·  무엇을 가르쳤나? → 영어를',
      '한 줄 정리  직접목적어(DO) = 보통 “무엇을?”에 해당하며, 전달되는 물건·정보·내용 등을 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-a5',
        prompt: '직접목적어를 찾을 때 가장 도움이 되는 질문은?',
        sentence: '',
        options: [
          '무엇을?',
          '어디에서?',
          '왜?',
          '어떤가?',
        ],
        correctIndex: 0,
        explanation: '직접목적어는 전달되는 물건·정보·내용을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 두 목적어의 순서를 하나의 덩어리로 읽기',
    paragraphs: [
      '4형식은 단어 네 개를 따로 외우기보다 다음처럼 읽으면 쉽습니다.',
      'S  →  누가?  →  <<She>>\n'
          'V  →  무엇을 했나?  →  <<gave>>\n'
          'IO  →  누구에게?  →  <<me>>\n'
          'DO  →  무엇을?  →  <<a gift>>',
      '즉, She / gave / me / a gift를 “그녀는 / 주었다 / 나에게 / 선물을”처럼 역할 순서대로 읽어 보면 4형식의 구조가 보입니다.',
      '핵심 읽기  누가? → 동사 → 누구에게? → 무엇을?',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-a6',
        prompt: '다음 중 4형식 문장은?',
        sentence: '',
        options: [
          'Birds fly across the sky.',
          'She is happy in class.',
          'I like quiet music now.',
          'Tom sent me a message.',
        ],
        correctIndex: 3,
        explanation: 'me와 a message 두 목적어가 차례로 옵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 3형식과 4형식을 비교하기',
    paragraphs: [
      '4형식에서는 목적어가 두 개지만, 3형식에서는 목적어가 하나입니다. 같은 전달 상황도 다른 구조로 표현할 수 있습니다.',
      '4형식  <<She gave me a gift.>>\n'
          '3형식 + 전치사구  <<She gave a gift to me.>>\n'
          '구조 차이  4형식: me(IO) + a gift(DO) / 3형식: a gift(O) + to me(전치사구)',
      '4형식  <<Tom sent Mina a message.>>\n'
          '3형식 + 전치사구  <<Tom sent a message to Mina.>>\n'
          '구조 차이  4형식: Mina(IO) + a message(DO) / 3형식: a message(O) + to Mina(전치사구)',
      '4형식  <<Dad bought me lunch.>>\n'
          '3형식 + 전치사구  <<Dad bought lunch for me.>>\n'
          '구조 차이  4형식: me(IO) + lunch(DO) / 3형식: lunch(O) + for me(전치사구)',
      '여기서 중요한 것은 to와 for를 한꺼번에 외우는 것이 아닙니다. 4형식의 “누구에게 + 무엇을” 구조가, 3형식에서는 “무엇을 + 전치사구”로 표현될 수도 있다는 흐름을 먼저 이해합니다. 문득 무엇을 전달했는지를 먼저 말했는데 누구한테 보냈는지를 나중에 말하면 듣는 사람이 오해를 할 수 있음으로 전치사구를 이용해서 보완할 수 있습니다.',
      '한 줄 정리  4형식은 자주 “받는 쪽 + 전달되는 것·내용”, 3형식 표현은 “것·내용 + to/for + 받는 쪽”의 순서가 됩니다. 세부 전치사 선택은 동사와 함께 뒤에서 더 익힌다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-a7',
        prompt: 'She gave a gift to me.의 기본 문장 형식은?',
        sentence: 'She gave a gift to me.',
        options: [
          '1형식 동사만 있는 문장',
          '2형식 보어가 있는 문장',
          '3형식 + 전치사구',
          '4형식 목적어가 둘인 문장',
        ],
        correctIndex: 2,
        explanation: 'a gift가 send/give의 목적어이고 to me는 전치사구입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. to와 for는 느낌이 조금 다르다',
    paragraphs: [
      '기초 단계에서는 다음 정도의 감각만 잡으면 충분합니다.',
      'to  →  무언가가 상대에게 전달·이동  ·  대표 예: give, send, show, tell, teach',
      'for  →  상대를 위해 준비·구매  ·  대표 예: buy, make, cook, get',
      '예: give a gift to Mina = 선물이 Mina에게 전달됨 / buy lunch for Mina = Mina를 위해 점심을 사 줌',
      '주의  모든 4형식 동사를 같은 전치사로 바꿀 수 있는 것은 아닙니다. 지금은 to와 for의 대표적인 흐름만 익히고, 동사별 세부 사용은 뒤에서 확장합니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b05-a8',
        prompt: '다음 설명은 맞을까요?',
        sentence: '모든 4형식 동사는 to를 사용해 같은 방식으로 바꿀 수 있다.',
        correctIsO: false,
        explanation:
            '동사에 따라 to, for 등이 쓰이고, 모든 동사가 같은 방식으로 바뀌는 것은 아닙니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 수식어구가 붙어도 핵심은 그대로',
    paragraphs: [
      '4형식 문장에도 시간·장소 같은 수식어구가 붙을 수 있습니다. 수식어구를 걷어 내면 S + V + IO + DO가 남습니다.',
      '<<She gave me a gift yesterday.>>  →  핵심 <<She gave me a gift.>>  /  <<yesterday>> = 언제?',
      '<<Dad bought me lunch at the cafe.>>  →  핵심 <<Dad bought me lunch.>>  /  <<at the cafe>> = 어디서?',
      '<<The teacher taught us English after school.>>  →  핵심 <<The teacher taught us English.>>  /  <<after school>> = 언제?',
      '한 줄 정리  수식어구가 붙어 길어져도 핵심은 S + V + IO + DO.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 4형식 읽는 순서 · 세 단계만',
    paragraphs: [
      '예문  <<She gave me a gift.>>',
      '1단계  동사는 무엇인가?  →  <<gave>>',
      '2단계  누구에게?  →  <<me>> → 간접목적어(IO)',
      '3단계  무엇을?  →  <<a gift>> → 직접목적어(DO)\n'
          'She + gave + me + a gift → 4형식',
      '한 줄 정리  동사를 찾습니다 → “누구에게?”를 찾습니다 → “무엇을?”을 찾습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 4형식으로 자주 쓰이는 동사 · 마지막 한 줄 정리',
    paragraphs: [
      '지금은 아래 동사들을 “4형식으로 자주 쓰이는 동사”로 먼저 익힙니다. 하나의 동사가 언제나 한 형식으로만 쓰이는 것은 아니며, 여러 형식으로 쓰이는 경우는 1~5형식을 모두 배운 뒤 따로 비교합니다.',
      '주기·보내기  give, send, lend, offer  ·  예: <<She gave me a gift.>>  /  <<Tom sent me a message.>>',
      '보여주기·말하기  show, tell  ·  예: <<He showed us the picture.>>  /  <<She told me the story.>>',
      '가르치기  teach  ·  예: <<The teacher taught us English.>>',
      '사 주기·준비하기  buy, make, cook, get  ·  예: <<Dad bought me lunch.>>  /  <<Mom made me breakfast.>>',
      '기억할 것  동사 목록을 완벽히 외우는 것이 목표는 아닙니다. 예문을 반복하면서 “누구에게 + 무엇을” 구조와 함께 동사를 익히는 것이 우선입니다.',
      '마지막 한 줄 정리  4형식 = S + V + IO + DO. 동사가 “누구에게?”와 “무엇을?” 두 목적어를 요구하며, 첫 번째 목적어가 간접목적어(IO), 두 번째 목적어가 직접목적어(DO)입니다.',
      '해석 : 주어는 간접목적어에게 직접목적어를 동사한다.',
      '쉽게 읽기 : 주어는 누구에게 무엇을 동사한다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b05-b1',
        prompt: 'Dad bought me lunch.에서 간접목적어는?',
        sentence: 'Dad bought me lunch.',
        options: [
          'Dad',
          'bought',
          'me',
          'lunch',
        ],
        correctIndex: 2,
        explanation: '누구에게 점심을 사 주었나? → me',
      ),
      GrammarMcProblem(
        id: 'b05-b2',
        prompt: 'Dad bought me lunch.에서 직접목적어는?',
        sentence: 'Dad bought me lunch.',
        options: [
          'Dad',
          'bought',
          'me',
          'lunch',
        ],
        correctIndex: 3,
        explanation: '무엇을 사 주었나? → lunch',
      ),
      GrammarMcProblem(
        id: 'b05-b3',
        prompt: 'The teacher taught us English.의 구조는?',
        sentence: 'The teacher taught us English.',
        options: [
          'S + V',
          'S + V + SC',
          'S + V + O',
          'S + V + IO + DO',
        ],
        correctIndex: 3,
        explanation: 'us가 간접목적어, English가 직접목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b4',
        prompt: 'Tom sent Mina a message yesterday.에서 수식어는?',
        sentence: 'Tom sent Mina a message yesterday.',
        options: [
          'Mina',
          'a message',
          'yesterday',
          'sent',
        ],
        correctIndex: 2,
        explanation: '시간을 더하는 수식어입니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b5',
        prompt: '다음 중 3형식 + 전치사구인 문장은?',
        sentence: '',
        options: [
          'She gave me a gift.',
          'She gave a gift to me.',
          'She is kind.',
          'She smiled.',
        ],
        correctIndex: 1,
        explanation: 'a gift가 목적어이고 to me가 전치사구입니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b6',
        prompt: 'He showed us the picture.에서 “누구에게?”에 해당하는 말은?',
        sentence: 'He showed us the picture.',
        options: [
          'He',
          'showed',
          'us',
          'the picture',
        ],
        correctIndex: 2,
        explanation: 'showed의 받는 쪽, 즉 “누구에게?”를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b7',
        prompt: 'Mom made me breakfast.에서 breakfast의 역할은?',
        sentence: 'Mom made me breakfast.',
        options: [
          '간접목적어',
          '직접목적어',
          '주격보어',
          '장소 수식어',
        ],
        correctIndex: 1,
        explanation: 'breakfast는 “무엇을 만들어 주었나?”를 채웁니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b8',
        prompt: 'Tom told me the story.를 역할 순서대로 읽은 것은?',
        sentence: 'Tom told me the story.',
        options: [
          '누가-동사-무엇을',
          '누가-동사-누구에게-무엇을',
          '누가-보어-동사',
          '누가-언제-동사',
        ],
        correctIndex: 1,
        explanation: '4형식은 “누가-동사-누구에게-무엇을”의 흐름으로 읽을 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b9',
        prompt: '다음 중 4형식의 두 목적어를 올바르게 구분한 것은?',
        sentence: '',
        options: [
          'She gave / me = DO / a gift = IO',
          'She gave / me = IO / a gift = DO',
          'She = IO / gave = DO',
          'me와 a gift 모두 수식어',
        ],
        correctIndex: 1,
        explanation: 'me가 IO, a gift가 DO입니다.',
      ),
      GrammarMcProblem(
        id: 'b05-b10',
        prompt: 'We sent him a letter at school.의 핵심문장은?',
        sentence: 'We sent him a letter at school.',
        options: [
          'We sent only yesterday',
          'We sent him yesterday',
          'We sent him a letter',
          'at school last Friday',
        ],
        correctIndex: 2,
        explanation: 'at school은 장소를 더하는 수식어구입니다.',
      ),
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b05Practice = <GrammarMcProblem>[];

/// IDs: E-GR-B-06-T / E-GR-B-06-P · unitIndex 12

const b06Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '5형식',
    definition: '주어 + 동사 + 목적어 + 목적격보어로 핵심문장이 이루어지는 형식입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적어(O)',
    definition: '동사가 필요로 하는 대상입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적격보어(OC)',
    definition: '목적어의 상태·이름·역할 등을 설명하는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '주격보어(SC)',
    definition: '2형식에서 주어를 설명하는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '완성된 핵심문장에 시간·장소·방법 등의 정보를 더하는 말입니다.',
  ),
];

const b06Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 4형식과 비슷해 보이지만 관계가 다르다',
    paragraphs: [
      '4형식과 5형식은 모두 동사 뒤에 두 자리가 이어질 수 있습니다. 하지만 두 자리의 관계가 다릅니다.',
      '<<She gave me a gift.>>  →  그녀는 나에게 선물을 주었다.\n'
          '동사 뒤  me / a gift\n'
          '관계  me ≠ a gift  ·  두 목적어 → 4형식',
      '<<They made me happy.>>  →  그들은 나를 행복하게 만들었다.\n'
          '동사 뒤  me / happy\n'
          '관계  me → happy  ·  happy가 me를 설명 → 5형식',
      '<<We call him Tom.>>  →  우리는 그를 Tom이라고 부른다.\n'
          '동사 뒤  him / Tom\n'
          '관계  him = Tom  ·  Tom이 him의 이름을 설명 → 5형식',
      '이번 단원의 핵심  5형식은 동사 뒤에 말이 두 개 온다고 외우는 구조가 아닙니다. 먼저 목적어가 있고, 그 다음 말이 그 목적어의 상태·이름·모습을 설명합니다. 핵심은 O와 OC가 서로 관계를 이해하는 것입니다.',
      '한 줄 정리  4형식은 “누구에게 + 무엇을”, 5형식은 “목적어 + 그 목적어에 대한 설명”입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b06-a1',
        prompt: '5형식의 핵심 구조로 알맞은 것은?',
        sentence: '',
        options: [
          'S + V',
          'S + V + SC',
          'S + V + IO + DO',
          'S + V + O + OC',
        ],
        correctIndex: 3,
        explanation: '5형식의 핵심 구조는 S + V + O + OC입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 5형식의 기본 모습',
    paragraphs: [
      '다음 문장을 읽어 봅시다.',
      '<<They / made / me / happy>>를 역할 순서대로 보면 “그들은 / 만들었다 / 나를 / 행복한 상태가 되게”라는 구조가 보입니다.',
      'S  →  누가?  →  <<They>>\n'
          'V  →  무엇을 했나?  →  <<made>>\n'
          'O  →  누구를?  →  <<me>>\n'
          'OC  →  그 목적어가 어떤 상태가 되게?  →  <<happy>>',
      '한 줄 정리  5형식 = S + V + O + OC. 목적격보어(OC)는 목적어(O)를 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b06-a2',
        prompt: 'They made me happy.에서 me의 역할은?',
        sentence: 'They made me happy.',
        options: [
          '주어',
          '목적어',
          '목적격보어',
          '수식어구',
        ],
        correctIndex: 1,
        explanation: 'me는 made의 대상이므로 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'b06-a3',
        prompt: 'They made me happy.에서 happy의 역할은?',
        sentence: 'They made me happy.',
        options: [
          '동사',
          '목적어',
          '목적격보어',
          '수식어구',
        ],
        correctIndex: 2,
        explanation: 'happy는 me의 상태를 설명하므로 목적격보어입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 목적어(O)는 동사의 대상',
    paragraphs: [
      '3형식에서 배운 목적어와 같은 자리입니다. 동사가 필요로 하는 대상이 먼저 옵니다.',
      '<<They made me happy.>>  →  목적어 <<me>>  ·  누구를 행복하게 만들었나? → 나를',
      '<<We call him Tom.>>  →  목적어 <<him>>  ·  누구를 Tom이라고 부르나? → 그를',
      '<<She kept the door open.>>  →  목적어 <<the door>>  ·  무엇을 열린 상태로 두었나? → 문을',
      '한 줄 정리  목적어(O)는 동사의 대상이고, 그 뒤의 목적격보어(OC)가 그 목적어를 다시 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b06-a5',
        prompt: '다음 중 5형식 문장은?',
        sentence: '',
        options: [
          'Birds fly.',
          'She is happy.',
          'I like music.',
          'They made me happy.',
        ],
        correctIndex: 3,
        explanation: 'me가 목적어이고 happy가 me를 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 목적격보어(OC)는 목적어를 설명한다',
    paragraphs: [
      '목적격보어는 목적어가 “어떤 상태인지”, “무엇이라고 불리는지”, “무엇이 되었는지” 등을 설명하는 자리입니다.',
      '<<They made me happy.>>  →  me → happy  ·  나를 → 행복하게',
      '<<She kept the room clean.>>  →  the room → clean  ·  방을 → 깨끗한 상태로',
      '<<We call him Tom.>>  →  him = Tom  ·  그를 → Tom이라고',
      '<<They named the dog Coco.>>  →  the dog = Coco  ·  그 개를 → Coco라고',
      '한 줄 정리  목적격보어를 찾을 때는 “이 말이 바로 앞 목적어를 설명하고 있는가?”를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b06-a4',
        prompt: '목적격보어를 찾을 때 가장 중요한 확인은?',
        sentence: '',
        options: [
          '문장의 주어가 복수인지부터 확인하는가?',
          '목적어 다음 말이 목적어를 설명하는가?',
          '문장 안에 전치사가 하나라도 들어 있는가?',
          '전체 문장이 길게 이어져 있는지 보는가?',
        ],
        correctIndex: 1,
        explanation: '목적어 다음 말이 바로 그 목적어를 설명하는지 확인합니다.',
      ),
      GrammarMcProblem(
        id: 'b06-a7',
        prompt: 'We call him Tom.에서 him과 Tom의 관계는?',
        sentence: 'We call him Tom.',
        options: [
          '서로 관계가 없다.',
          'him = Tom이라는 설명 관계이다.',
          '둘 다 수식어구이다.',
          'him은 주어이고 Tom은 동사이다.',
        ],
        correctIndex: 1,
        explanation: 'him과 Tom은 같은 대상을 가리키는 설명 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 2형식과 5형식을 비교하기',
    paragraphs: [
      '보어는 앞의 대상을 설명한다는 점이 같습니다. 차이는 무엇을 설명하느냐입니다.',
      '2형식  <<She is happy.>>  →  She → happy  ·  주어를 설명 → 주격보어(SC)',
      '5형식  <<They made her happy.>>  →  her → happy  ·  목적어를 설명 → 목적격보어(OC)',
      '2형식  <<Tom is a student.>>  →  Tom = a student',
      '5형식  <<We call Tom a genius.>>  →  Tom = a genius',
      '한 줄 정리  2형식의 보어는 주어를 설명하고, 5형식의 보어는 목적어를 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b06-a6',
        prompt: '2형식과 5형식의 차이로 알맞은 것은?',
        sentence: '',
        options: [
          '2형식은 주어를 설명하고 5형식은 목적어를 설명한다.',
          '2형식 문장에는 동사 자리가 전혀 들어 있지 않다.',
          '5형식 문장에는 목적어 자리가 전혀 들어 있지 않다.',
          '2형식과 5형식은 자리의 구조가 완전히 똑같다.',
        ],
        correctIndex: 0,
        explanation: '2형식은 주어를, 5형식은 목적어를 보어가 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 형용사가 목적격보어가 되는 경우',
    paragraphs: [
      '기초 5형식에서 가장 먼저 익힐 모습입니다. 형용사가 목적어의 상태를 설명합니다.',
      '<<The news made me happy.>>  →  O <<me>> / OC <<happy>>  ·  그 소식은 나를 행복하게 만들었다.',
      '<<Keep the door open.>>  →  O <<the door>> / OC <<open>>  ·  문을 열린 상태로 두어라.',
      '<<I found the book interesting.>>  →  O <<the book>> / OC <<interesting>>  ·  나는 그 책이 흥미롭다고 느꼈다.',
      '여기서 <<happy>>, <<open>>, <<interesting>>은 동사의 대상 자체가 아니라 목적어가 어떤 상태인지 설명합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 명사가 목적격보어가 되는 경우',
    paragraphs: [
      '명사가 목적어의 이름, 지위, 역할 등을 설명할 수도 있습니다.',
      '<<We call him Tom.>>  →  O <<him>> / OC <<Tom>>  ·  him = Tom',
      '<<They named the dog Coco.>>  →  O <<the dog>> / OC <<Coco>>  ·  the dog = Coco',
      '<<They elected Mina president.>>  →  O <<Mina>> / OC <<president>>  ·  Mina = president',
      '이번 단원에서는 형용사와 명사 목적격보어를 중심으로 익힙니다. 뒤에서는 to부정사, 동사원형, 분사 등이 목적격보어 자리에 오는 경우도 별도로 배웁니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b06-a8',
        prompt: '다음 설명은 맞을까요?',
        sentence: '5형식은 동사 뒤에 단어가 두 개만 오면 된다.',
        correctIsO: false,
        explanation: '중요한 것은 단어 수가 아니라 O와 OC의 설명 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 수식어구가 붙어도 핵심 구조는 그대로',
    paragraphs: [
      '5형식 문장에도 시간·장소·방법을 더하는 수식어구가 붙을 수 있습니다.',
      '<<They made me happy yesterday.>>  →  핵심 <<They made me happy.>>  /  <<yesterday>>',
      '<<We called him Tom at school.>>  →  핵심 <<We called him Tom.>>  /  <<at school>>',
      '<<She kept the room clean all day.>>  →  핵심 <<She kept the room clean.>>  /  <<all day>>',
      '한 줄 정리  수식어구를 걷어 냈을 때 S + V + O + OC가 남으면 핵심 구조는 5형식입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 5형식을 읽는 순서 · 세 단계만',
    paragraphs: [
      '예문  <<They made me happy.>>',
      '①  동사를 찾는다.  →  <<made>>',
      '②  동사의 대상을 찾는다.  →  <<me>> → 목적어(O)',
      '③  그 다음 말이 목적어를 설명하는지 본다.  →  <<happy>> → me의 상태를 설명 → OC',
      '특히 ③번이 5형식의 핵심입니다. “목적어 다음에 말이 하나 더 있다”가 아니라 “그 말이 목적어와 연결되는가?”를 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 5형식으로 자주 쓰이는 동사 · 마지막 한 줄 정리',
    paragraphs: [
      '지금은 아래 동사들의 대표적인 5형식 쓰임을 먼저 익힙니다. 한 동사가 하나의 형식으로만 쓰이는 것은 아니며, 여러 형식으로 쓰이는 동사는 1~5형식을 모두 배운 뒤 따로 비교합니다.',
      '상태를 만들거나 유지  <<make>>, <<keep>>, <<leave>>  ·  O를 ~하게 / ~한 상태로  ·  예: <<They made me happy.>>  /  <<Keep the door open.>>',
      '이름을 붙이거나 부름  <<call>>, <<name>>  ·  O를 ~라고 부르다  ·  예: <<We call him Tom.>>  /  <<They named the dog Coco.>>',
      '판단·발견  <<find>>, <<consider>>  ·  O가 ~하다고 여기다  ·  예: <<I found the book interesting.>>',
      '선택·임명  <<elect>>  ·  O를 ~로 뽑다  ·  예: <<They elected Mina president.>>',
      '동사 이름만 보고 형식을 정하기보다, 지금은 “5형식에서 이런 뜻으로 자주 만나는구나” 정도로 익히면 충분합니다.',
      '마지막 한 줄 정리  5형식 = S + V + O + OC. 목적격보어(OC)는 목적어(O)의 상태·이름·역할 등을 설명합니다.',
      '해석 : 주어는 목적어를 목적격보어로/하게 동사한다.',
      '예) <<They made me happy.>> → 그들은 나를 행복하게 만들었다. / <<We call him Tom.>> → 우리는 그를 Tom이라고 부른다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b06-b1',
        prompt: 'She kept the door open.에서 목적어는?',
        sentence: 'She kept the door open.',
        options: [
          'She',
          'kept',
          'the door',
          'open',
        ],
        correctIndex: 2,
        explanation: 'the door — kept의 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b2',
        prompt: 'She kept the door open.에서 목적격보어는?',
        sentence: 'She kept the door open.',
        options: [
          'She',
          'kept',
          'the door',
          'open',
        ],
        correctIndex: 3,
        explanation: 'open — the door가 어떤 상태인지 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b3',
        prompt: 'We named the dog Coco.의 구조는?',
        sentence: 'We named the dog Coco.',
        options: [
          'S + V',
          'S + V + O',
          'S + V + IO + DO',
          'S + V + O + OC',
        ],
        correctIndex: 3,
        explanation: 'the dog(O) + Coco(OC)의 구조입니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b4',
        prompt: 'I found the book interesting.에서 interesting이 설명하는 것은?',
        sentence: 'I found the book interesting.',
        options: [
          'I',
          'found',
          'the book',
          '문장 전체',
        ],
        correctIndex: 2,
        explanation: 'the book — interesting이 the book을 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b5',
        prompt: '다음 중 4형식 문장은?',
        sentence: '',
        options: [
          'They made me happy.',
          'She gave me a gift.',
          'We call him Tom.',
          'Keep the door open.',
        ],
        correctIndex: 1,
        explanation: 'me와 a gift는 각각 간접목적어와 직접목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b6',
        prompt: 'Tom is kind.와 They made Tom kind.의 차이로 알맞은 것은?',
        sentence: '',
        options: [
          '두 kind 모두 주격보어이다.',
          '앞은 주격보어, 뒤는 목적격보어이다.',
          '두 kind 모두 목적어이다.',
          '두 kind 모두 4형식 보어이다.',
        ],
        correctIndex: 1,
        explanation: 'Tom is kind에서는 kind가 SC, made Tom kind에서는 kind가 OC입니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b7',
        prompt: 'They made me happy yesterday.에서 수식어구는?',
        sentence: 'They made me happy yesterday.',
        options: [
          'They',
          'me',
          'happy',
          'yesterday',
        ],
        correctIndex: 3,
        explanation: 'yesterday — 시간 정보를 더하는 수식어입니다.',
      ),
      GrammarMcProblem(
        id: 'b06-b8',
        prompt: 'They elected Mina president.에서 president의 역할은?',
        sentence: 'They elected Mina president.',
        options: [
          '목적어',
          '목적격보어',
          '간접목적어',
          '수식어구',
        ],
        correctIndex: 1,
        explanation: 'president는 Mina의 지위·역할을 설명하는 목적격보어입니다.',
      ),
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b06Practice = <GrammarMcProblem>[];

/// IDs: E-GR-B-07-T / E-GR-B-07-P · unitIndex 13
/// Word: 12_여러형식인_동사_내용정리_개정본3.docx (맵 번호는 13; Word 파일명은 12)

const b07Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '문장의 형식',
    definition: '동사가 필요로 하는 자리들이 채워져 만들어진 핵심문장의 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '동사의 쓰임',
    definition: '같은 동사가 실제 문장에서 어떤 구조와 의미로 사용되는지 나타내는 것입니다.',
  ),
  GrammarGlossaryEntry(
    term: '문장 구조',
    definition: '주어·동사·목적어·보어 등이 문장에서 이루는 관계입니다.',
  ),
];

const b07Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '형식은 동사에 붙어 있는 번호가 아닙니다. 그 문장에서 동사가 어떤 자리를 만들고, 그 자리들이 어떤 관계를 이루는지를 확인합니다.',
      '하나의 동사가 항상 하나의 형식으로만 쓰이는 것은 아닙니다. 동사 이름만 보고 형식을 정하지 않고, 문장의 구조를 먼저 확인합니다.',
      '같은 동사가 구조에 따라 의미와 쓰임이 달라지는 모습을 비교합니다. 1~5형식에서 배운 핵심 관계를 한 번에 다시 연결합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 같은 open인데 왜 형식이 다를까?',
    paragraphs: [
      '먼저 같은 동사가 들어간 두 문장을 비교해 봅시다.',
      '<<The door opened.>>  →  문이 열렸다.\n'
          '구조  The door / opened  ·  S / V  →  1형식',
      '<<She opened the door.>>  →  그녀는 문을 열었다.\n'
          '구조  She / opened / the door  ·  S / V / O  →  3형식',
      '첫 문장에서는 opened 뒤에 꼭 필요한 대상이 없습니다. 두 번째 문장에서는 무엇을 열었는지 나타내는 the door가 목적어로 필요합니다.',
      '한 줄 정리  open이라는 단어만 보고 형식을 정하지 않습니다. 실제 문장에서 open 뒤에 어떤 자리가 만들어졌는지를 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b07-a1',
        prompt: '다음 설명은 맞을까요?',
        sentence: '하나의 동사는 언제나 하나의 형식으로만 사용된다.',
        correctIsO: false,
        explanation: '같은 동사도 문장에서 어떤 구조로 쓰이느냐에 따라 형식이 달라질 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'b07-a3',
        prompt: 'The door opened.와 She opened the door.의 형식이 다른 가장 큰 이유는?',
        sentence: '',
        options: [
          'open의 철자가 달라서',
          '주어의 인칭이 달라서',
          '둘째 문장에만 목적어가 있어서',
          '첫 문장이 더 짧아서',
        ],
        correctIndex: 2,
        explanation: '둘째 문장에만 목적어 the door가 있어 3형식이 됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. grow도 다른 형식으로 쓰일 수 있습니다',
    paragraphs: [
      '<<The child grew.>>  →  아이가 자랐다.\n'
          '핵심 관계  S + V로 완성  →  1형식',
      '<<The child grew tall.>>  →  아이는 자라서 키가 커졌다.\n'
          '핵심 관계  the child → tall  ·  주어를 설명  →  2형식',
      '첫 번째 grow는 “자라다”라는 뜻으로 S+V만으로 핵심문장이 완성됩니다. 두 번째 grow는 “어떤 상태가 되어 가다”라는 뜻으로 tall이라는 주격보어가 필요합니다.',
      '한 줄 정리  형식이 달라지면 동사의 쓰임이나 의미도 달라질 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. make는 세 가지 형식으로도 쓰여요',
    paragraphs: [
      '<<She made a cake.>>  →  그녀는 케이크를 만들었다.\n'
          '구조와 관계  S + V + O  ·  a cake = 만든 대상  →  3형식',
      '<<She made me a cake.>>  →  그녀는 나에게 케이크를 만들어 주었다.\n'
          '구조와 관계  S + V + IO + DO  ·  me = 누구에게 / a cake = 무엇을  →  4형식',
      '<<She made me happy.>>  →  그녀는 나를 행복하게 만들었다.\n'
          '구조와 관계  S + V + O + OC  ·  me → happy  →  5형식',
      '중요한 것은 make = 몇 형식이라고 외우는 것이 아닙니다. make 뒤에 어떤 구조가 만들어졌는지 확인해야 합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b07-a2',
        prompt: '형식을 판단할 때 가장 좋은 방법은?',
        sentence: '',
        options: [
          '동사의 형식 번호를 외운다.',
          '문장의 구조와 의미를 함께 확인한다.',
          '문장의 길이를 확인한다.',
          '단어 수를 센다.',
        ],
        correctIndex: 1,
        explanation: '문장의 구조와 의미를 함께 확인합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 특히 4형식과 5형식을 비교해 봅시다',
    paragraphs: [
      '<<She made me a cake.>>  →  그녀는 나에게 케이크를 만들어 주었다.\n'
          '두 자리의 관계  me ≠ a cake  ·  누구에게? me / 무엇을? a cake  →  4형식',
      '<<She made me happy.>>  →  그녀는 나를 행복하게 만들었다.\n'
          '두 자리의 관계  me → happy  ·  happy가 me의 상태를 설명  →  5형식',
      '기억하기  누구에게 + 무엇을 → 4형식  ·  목적어 + 목적어의 설명 → 5형식',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b07-a4',
        prompt: '4형식과 5형식을 구분할 때 가장 중요한 것은?',
        sentence: '',
        options: [
          '마지막 단어의 길이',
          '동사 뒤 두 자리의 관계',
          '주어의 수',
          '동사의 시제',
        ],
        correctIndex: 1,
        explanation: '동사 뒤 두 자리의 관계를 확인합니다.',
      ),
      GrammarMcProblem(
        id: 'b07-a5',
        prompt: 'She made me happy.에서 me와 happy의 관계로 알맞은 것은?',
        sentence: 'She made me happy.',
        options: [
          'me ≠ happy, 서로 다른 두 목적어',
          'happy가 me의 상태를 설명한다',
          'me가 happy를 설명한다',
          '아무 관계가 없다',
        ],
        correctIndex: 1,
        explanation: 'happy가 me의 상태를 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. call도 구조에 따라 달라집니다',
    paragraphs: [
      '<<I called Tom.>>  →  나는 Tom에게 전화했다.\n'
          '관계  Tom = 동사의 대상  →  3형식',
      '<<They called him Tom.>>  →  그들은 그를 Tom이라고 불렀다.\n'
          '관계  him = Tom  ·  Tom이 him의 이름을 설명  →  5형식',
      '같은 call이지만 첫 문장에서는 “전화하다”, 두 번째 문장에서는 “~라고 부르다”라는 뜻으로 사용됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. leave도 여러 모습으로 나타납니다',
    paragraphs: [
      '<<The train left.>>  →  기차가 떠났다.\n'
          '구조  S + V  →  1형식',
      '<<She left the room.>>  →  그녀는 방을 떠났다.\n'
          '구조  S + V + O  →  3형식',
      '<<She left the door open.>>  →  그녀는 문을 열린 채로 두었다.\n'
          '구조  S + V + O + OC  ·  the door → open  →  5형식',
      '같은 leave라도 “떠나다”, “~을 떠나다”, “~을 어떤 상태로 두다”처럼 구조와 의미가 함께 달라질 수 있습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 형식을 판단하는 순서 · 네 단계',
    paragraphs: [
      '① 주어와 동사를 찾습니다.  <<She / made ...>>  →  그녀는 / 만들었다 ...',
      '② 동사 뒤에 어떤 자리가 있는지 봅니다.  <<She made / me / a cake.>>  →  그녀는 만들었다 / 나에게 / 케이크를',
      '③ 뒤의 말들이 어떤 관계인지 확인합니다.\n'
          'me ≠ a cake → 누구에게 + 무엇을 → 4형식',
      '④ 마지막으로 문장의 의미를 확인합니다.\n'
          '구조와 뜻이 서로 맞는지 확인합니다.',
      '동사를 보자마자 형식을 떠올릴 필요는 없습니다. 구조를 먼저 보고, 각 자리의 관계를 확인한 뒤 의미를 확인하면 됩니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 지금까지 배운 다섯 가지 구조로 다시 보기',
    paragraphs: [
      '1형식  S + V  ·  동사만으로 핵심문장이 완성되는가?',
      '2형식  S + V + SC  ·  SC가 주어를 설명하는가?',
      '3형식  S + V + O  ·  동사가 대상 하나를 필요로 하는가?',
      '4형식  S + V + IO + DO  ·  누구에게 + 무엇을의 관계인가?',
      '5형식  S + V + O + OC  ·  OC가 목적어를 설명하는가?',
      '한 줄 정리  형식을 찾습니다는 것은 결국 동사 뒤에 어떤 자리가 있고, 그 자리들이 어떤 관계를 가지는지 확인하는 것입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b07-b1',
        prompt: 'The baby grew. — 아기가 자랐다. 형식은?',
        sentence: 'The baby grew.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '5형식',
        ],
        correctIndex: 0,
        explanation: 'S + V로 핵심문장이 완성됩니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b2',
        prompt: 'The baby grew sleepy. — 아기가 졸리게 되었다. 형식은?',
        sentence: 'The baby grew sleepy.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '4형식',
        ],
        correctIndex: 1,
        explanation: 'sleepy가 the baby의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b3',
        prompt: 'She made dinner. — 그녀는 저녁을 만들었다. 형식은?',
        sentence: 'She made dinner.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '4형식',
        ],
        correctIndex: 2,
        explanation: 'dinner가 made의 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b4',
        prompt: 'She made me dinner. — 그녀는 나에게 저녁을 만들어 주었다. 형식은?',
        sentence: 'She made me dinner.',
        options: [
          '2형식',
          '3형식',
          '4형식',
          '5형식',
        ],
        correctIndex: 2,
        explanation: 'me = 누구에게, dinner = 무엇을의 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b5',
        prompt: 'She made me angry. — 그녀는 나를 화나게 만들었다. 형식은?',
        sentence: 'She made me angry.',
        options: [
          '2형식',
          '3형식',
          '4형식',
          '5형식',
        ],
        correctIndex: 3,
        explanation: 'angry가 me의 상태를 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 · 문장에서 확인하기',
    paragraphs: [
      '다음 문장의 형식을 판단해 봅시다. 정답을 맞히는 것보다 왜 그런 구조인지 확인하는 것이 더 중요합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b07-b6',
        prompt: 'I called Mina. — 나는 Mina에게 전화했다. 형식은?',
        sentence: 'I called Mina.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '5형식',
        ],
        correctIndex: 2,
        explanation: 'Mina가 called의 대상입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b7',
        prompt: 'They called her Mina. — 그들은 그녀를 Mina라고 불렀다. 형식은?',
        sentence: 'They called her Mina.',
        options: [
          '2형식',
          '3형식',
          '4형식',
          '5형식',
        ],
        correctIndex: 3,
        explanation: 'her = Mina의 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b8',
        prompt: 'The train left. — 기차가 떠났다. 형식은?',
        sentence: 'The train left.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '5형식',
        ],
        correctIndex: 0,
        explanation: 'S + V로 완성됩니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b9',
        prompt: 'He left the house. — 그는 집을 떠났다. 형식은?',
        sentence: 'He left the house.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '5형식',
        ],
        correctIndex: 2,
        explanation: 'the house가 목적어입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-b10',
        prompt: 'He left the door open. — 그는 문을 열린 채로 두었다. 형식은?',
        sentence: 'He left the door open.',
        options: [
          '1형식',
          '3형식',
          '4형식',
          '5형식',
        ],
        correctIndex: 3,
        explanation: 'open이 the door의 상태를 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '9. 여러 형식으로 자주 만나는 동사 (1)',
    paragraphs: [
      '모든 경우를 한꺼번에 외울 필요는 없습니다. 지금은 대표적인 모습을 비교하면서 눈에 익히면 충분합니다.',
      '<<open>>  1 · 3형식\n'
          '<<The door opened.>> — 문이 열렸다.  /  <<She opened the door.>> — 그녀는 문을 열었다.',
      '<<grow>>  1 · 2 · 3형식\n'
          '<<Plants grow.>> — 식물이 자란다.  /  <<He grew tall.>> — 그는 키가 커졌다.  /  <<They grow tomatoes.>> — 그들은 토마토를 재배한다.',
      '<<make>>  3 · 4 · 5형식\n'
          '<<She made a cake.>> — 그녀는 케이크를 만들었다.  /  <<She made me a cake.>> — 그녀는 나에게 케이크를 만들어 주었다.  /  <<She made me happy.>> — 그녀는 나를 행복하게 만들었다.',
      '<<call>>  3 · 5형식\n'
          '<<I called Tom.>> — 나는 Tom에게 전화했다.  /  <<They called him Tom.>> — 그들은 그를 Tom이라고 불렀다.',
      '<<leave>>  1 · 3 · 5형식\n'
          '<<The train left.>> — 기차가 떠났다.  /  <<She left the room.>> — 그녀는 방을 떠났다.  /  <<She left the door open.>> — 그녀는 문을 열린 채로 두었다.',
      '<<keep>>  3 · 5형식\n'
          '<<I kept the book.>> — 나는 그 책을 가지고 있었다.  /  <<I kept the room clean.>> — 나는 방을 깨끗하게 유지했다.',
      '<<find>>  3 · 5형식\n'
          '<<I found the key.>> — 나는 열쇠를 찾았다.  /  <<I found the room empty.>> — 나는 방이 비어 있는 것을 알게 되었다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 여러 형식으로 자주 만나는 동사 (2)',
    paragraphs: [
      '<<show>>  3 · 4형식\n'
          '<<She showed the picture.>> — 그녀는 그 그림을 보여 주었다.  /  <<She showed me the picture.>> — 그녀는 나에게 그 그림을 보여 주었다.',
      '<<teach>>  3 · 4형식\n'
          '<<He teaches English.>> — 그는 영어를 가르친다.  /  <<He teaches me English.>> — 그는 나에게 영어를 가르친다.',
      '<<count>>  1 · 3 · 5형식\n'
          '<<Every point counts.>> — 모든 점수가 중요하다.  /  <<She counted the books.>> — 그녀는 책의 수를 셌다.  /  <<I count myself lucky.>> — 나는 내가 운이 좋다고 여긴다.',
      '<<turn>>  1 · 2 · 3형식\n'
          '<<The wheel turned.>> — 바퀴가 돌았다.  /  <<The leaves turned red.>> — 나뭇잎이 빨갛게 변했다.  /  <<She turned the handle.>> — 그녀는 손잡이를 돌렸다.',
      '<<get>>  2 · 3 · 4 · 5형식\n'
          '<<He got angry.>> — 그는 화가 났다.  /  <<He got a gift.>> — 그는 선물을 받았다.  /  <<He got me a ticket.>> — 그는 나에게 표를 구해 주었다.  /  <<He got the room ready.>> — 그는 방을 준비된 상태로 만들었다.',
      '<<run>>  1 · 3형식\n'
          '<<He runs every morning.>> — 그는 매일 아침 달린다.  /  <<She runs a company.>> — 그녀는 회사를 운영한다.',
      '<<feel>>  2 · 3형식\n'
          '<<I feel tired.>> — 나는 피곤하게 느낀다.  /  <<I felt the wall.>> — 나는 벽을 만져 보았다.',
      '<<smell>>  2 · 3형식\n'
          '<<The soup smells good.>> — 수프에서 좋은 냄새가 난다.  /  <<She smelled the flower.>> — 그녀는 꽃의 냄새를 맡았다.',
      '<<write>>  1 · 3 · 4형식\n'
          '<<He writes every day.>> — 그는 매일 글을 쓴다.  /  <<He wrote a letter.>> — 그는 편지를 썼다.  /  <<He wrote me a letter.>> — 그는 나에게 편지를 써 주었다.',
      '중요한 점  이 표를 통째로 외우는 것이 목표는 아닙니다. 먼저 각 동사의 대표적인 쓰임을 익히고, 실제 문장에서 다른 구조를 만나면 새 쓰임을 하나씩 추가합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '10. 형식이 바뀌면 의미도 달라질 수 있습니다',
    paragraphs: [
      '<<The child grew.>>  →  아이가 자랐다.',
      '<<The child grew tired.>>  →  아이가 점점 피곤해졌다.',
      '첫 번째 grow는 “자라다”라는 의미가 강하고, 두 번째 grow는 “어떤 상태가 되어 가다”라는 의미로 사용됩니다. 따라서 구조만 보거나 의미만 보는 것이 아니라 둘을 함께 확인합니다.',
      '이번 단원의 판단 공식  문장 구조 확인 → 각 자리의 관계 확인 → 의미 확인 → 형식 판단',
    ],
  ),
  GrammarTheoryPage(
    title: '11. 같은 동사, 여러 문장으로 한눈에 보기 (1)',
    paragraphs: [
      '아래 표는 암기표가 아닙니다. 같은 동사가 문장의 구조에 따라 어떤 형식으로 쓰이고, 뜻이 어떻게 달라지는지를 한 묶음씩 비교하는 표입니다.',
      '읽는 순서  같은 동사 찾기 → 뒤에 필요한 자리 확인하기 → 자리의 관계 확인하기 → 뜻 비교하기',
      '<<count>>\n'
          '<<Every point counts.>> — 모든 점수가 중요하다.  →  1형식 — 중요하다\n'
          '<<She counted the books.>> — 그녀는 책의 수를 셌다.  →  3형식 — 세다\n'
          '<<I count myself lucky.>> — 나는 내가 운이 좋다고 여긴다.  →  5형식 — ~라고 여기다 (조금 격식 있는 표현)',
      '<<turn>>\n'
          '<<The wheel turned.>> — 바퀴가 돌았다.  →  1형식 — 돌다\n'
          '<<The leaves turned red.>> — 나뭇잎이 빨갛게 변했다.  →  2형식 — ~한 상태로 변하다\n'
          '<<She turned the handle.>> — 그녀는 손잡이를 돌렸다.  →  3형식 — ~을 돌리다',
      '<<grow>>\n'
          '<<Plants grow.>> — 식물이 자란다.  →  1형식 — 자라다\n'
          '<<He grew tall.>> — 그는 키가 커졌다.  →  2형식 — ~한 상태가 되어 가다\n'
          '<<They grow tomatoes.>> — 그들은 토마토를 재배한다.  →  3형식 — ~을 기르다·재배하다',
      '<<get>>\n'
          '<<He got angry.>> — 그는 화가 났다.  →  2형식 — ~한 상태가 되다\n'
          '<<He got a gift.>> — 그는 선물을 받았다.  →  3형식 — ~을 얻다·받다\n'
          '<<He got me a ticket.>> — 그는 나에게 표를 구해 주었다.  →  4형식 — 누구에게 무엇을 구해 주다\n'
          '<<He got the room ready.>> — 그는 방을 준비된 상태로 만들었다.  →  5형식 — 목적어를 ~한 상태가 되게 하다',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b07-c1',
        prompt: 'Every point counts.에서 count의 형식과 뜻은?',
        sentence: 'Every point counts.',
        options: [
          '1형식 — 중요하다',
          '2형식 — 변하다',
          '3형식 — 세다',
          '5형식 — 여기다',
        ],
        correctIndex: 0,
        explanation: 'counts 뒤에 목적어나 보어가 필요하지 않으며, 여기서는 “중요하다”라는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-c2',
        prompt: 'She counted the books.에서 the books의 역할은?',
        sentence: 'She counted the books.',
        options: [
          '주격보어',
          '목적어',
          '목적격보어',
          '수식어구',
        ],
        correctIndex: 1,
        explanation: '무엇을 세었는지 나타내는 대상이므로 목적어입니다. 따라서 3형식입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-c3',
        prompt: 'I count myself lucky.에서 myself와 lucky의 관계는?',
        sentence: 'I count myself lucky.',
        options: [
          'myself ≠ lucky, 두 목적어이다',
          'lucky가 myself의 상태를 설명한다',
          'myself가 lucky를 수식한다',
          '아무 관계가 없다',
        ],
        correctIndex: 1,
        explanation: 'myself → lucky의 관계이므로 S + V + O + OC, 5형식입니다. count는 “~라고 여기다”의 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-c4',
        prompt: 'The leaves turned red.의 형식은?',
        sentence: 'The leaves turned red.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '4형식',
        ],
        correctIndex: 1,
        explanation: 'red가 the leaves의 상태를 설명합니다. turn은 “~한 상태로 변하다”의 뜻입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '11. 같은 동사, 여러 문장으로 한눈에 보기 (2)',
    paragraphs: [
      '<<run>>\n'
          '<<He runs every morning.>> — 그는 매일 아침 달린다.  →  1형식 — 달리다\n'
          '<<She runs a company.>> — 그녀는 회사를 운영한다.  →  3형식 — ~을 운영하다',
      '<<feel>>\n'
          '<<I feel tired.>> — 나는 피곤하게 느낀다.  →  2형식 — ~하게 느껴지다·상태를 느끼다\n'
          '<<I felt the wall.>> — 나는 벽을 만져 보았다.  →  3형식 — ~을 만져 보다',
      '<<smell>>\n'
          '<<The soup smells good.>> — 수프에서 좋은 냄새가 난다.  →  2형식 — ~한 냄새가 나다\n'
          '<<She smelled the flower.>> — 그녀는 꽃의 냄새를 맡았다.  →  3형식 — ~의 냄새를 맡다',
      '<<write>>\n'
          '<<He writes every day.>> — 그는 매일 글을 쓴다.  →  1형식 — 글을 쓰다\n'
          '<<He wrote a letter.>> — 그는 편지를 썼다.  →  3형식 — 무엇을 쓰다\n'
          '<<He wrote me a letter.>> — 그는 나에게 편지를 써 주었다.  →  4형식 — 누구에게 무엇을 써 주다',
      '특히 count를 비교해 보세요. “중요하다 → 세다 → ~라고 여기다”처럼 형식이 달라지면서 뜻도 크게 달라집니다. 그래서 아는 동사라도 문장 안에서 구조와 의미를 다시 확인해야 합니다.',
      '한 줄 정리  같은 동사를 만나도 먼저 형식을 단정하지 않습니다. 문장의 구조를 확인한 뒤, 그 구조에서 어떤 뜻으로 쓰였는지를 연결합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b07-c5',
        prompt: 'She turned the handle.의 형식은?',
        sentence: 'She turned the handle.',
        options: [
          '1형식',
          '2형식',
          '3형식',
          '5형식',
        ],
        correctIndex: 2,
        explanation: 'the handle은 turned의 대상입니다. turn은 여기서 “~을 돌리다”의 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-c6',
        prompt: 'He got me a ticket.에서 me와 a ticket의 관계로 알맞은 것은?',
        sentence: 'He got me a ticket.',
        options: [
          'me = a ticket',
          'me → a ticket',
          '누구에게? me / 무엇을? a ticket',
          'a ticket이 me의 상태를 설명한다',
        ],
        correctIndex: 2,
        explanation: '누구에게 + 무엇을의 관계이므로 4형식입니다.',
      ),
      GrammarMcProblem(
        id: 'b07-c7',
        prompt: 'He got the room ready.의 형식은?',
        sentence: 'He got the room ready.',
        options: [
          '2형식',
          '3형식',
          '4형식',
          '5형식',
        ],
        correctIndex: 3,
        explanation: 'the room → ready의 관계입니다. ready가 the room의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'b07-c8',
        prompt: 'He runs every morning.과 She runs a company.의 차이로 알맞은 것은?',
        sentence: '',
        options: [
          '둘 다 1형식 “달리다”이고 두 문장의 뜻도 서로 같다고 본다',
          '첫 문장은 1형식 “달리다”, 두 번째는 3형식 “운영하다”',
          '첫 문장은 2형식의 보어 문장이고 두 번째는 4형식이다',
          'company는 주어 She를 설명하는 주격보어로 쓰인 말이다',
        ],
        correctIndex: 1,
        explanation: '같은 run이라도 구조에 따라 “달리다”와 “운영하다”로 뜻이 달라집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄 정리',
    paragraphs: [
      '가장 중요한 생각  하나의 동사가 하나의 형식으로만 쓰이는 것은 아닙니다. 동사 이름만 보고 형식을 정하지 않고, 문장의 구조를 먼저 확인한 뒤 그 구조에서 동사가 어떤 의미로 쓰였는지 살펴봅니다.',
      '판단 순서  문장 구조 확인 → 각 자리의 관계 확인 → 의미 확인 → 형식 판단',
      '형식은 동사에 붙어 있는 번호가 아니라, 그 문장에서 동사가 만들어 낸 구조입니다.',
      '확인 포인트  count, turn, get, run처럼 익숙한 동사도 문장 구조가 달라지면 의미가 크게 달라질 수 있습니다. 형식을 먼저 단정하지 말고 구조 → 관계 → 의미의 순서로 확인합니다.',
    ],
  ),
];

// 예전 practiceProblemsFor 호환용(미사용). 개념확인은 theory miniChecks로 이동.
const b07Practice = <GrammarMcProblem>[];

