import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 07 전치사구 — 핵심문장에 장면을 붙이는 가장 흔한 말.
/// 위치: 관사2 아래 칠지도 가지. 명사 종류의 길 다음, 수량표현(07B) 앞.
/// Word: 06_전치사구_내용정리_개정본.docx (맵 번호는 07; Word 파일명은 06)
/// IDs: E-GR-B-PREP-T / E-GR-B-PREP-P · unitIndex 7 · branchFromUnitIndex 4

const grammarPrepPhraseIntroLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-PREP-T',
    unitIndex: 7,
    kind: GrammarNodeKind.theory,
    titleKo: '07 전치사구',
    subtitleKo: '핵심문장에 장면을 붙이는 가장 흔한 말',
    goalKo:
        '핵심문장이 완성된 뒤에도 시간·장소·방법 같은 정보를 더 붙일 수 있음을 이해합니다. '
        '전치사구의 기본 모양을 “전치사 + 명사 덩어리”로 읽습니다. '
        '전치사구를 핵심 성분과 구분하고, 붙거나 빠져도 핵심 형식이 그대로인 모습을 익힙니다. '
        '전치사 이름을 많이 외우기보다 짧은 덩어리를 여러 문장에서 반복해서 익힙니다.',
    branchFromUnitIndex: 4,
  ),
  GrammarLevel(
    id: 'E-GR-B-PREP-P',
    unitIndex: 7,
    kind: GrammarNodeKind.practice,
    titleKo: '07 연습문제',
    subtitleKo: '핵심문장에 장면을 붙이는 가장 흔한 말',
    goalKo: '짧은 문제를 빠르게 풀면서 “핵심문장 + 전치사구”를 반복합니다.',
    branchFromUnitIndex: 4,
  ),
];

const bprepGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '전치사',
    definition: '명사 앞에서 장소·시간·방향·관계 등을 이어 주는 말입니다. 예: in, at, after, with.',
  ),
  GrammarGlossaryEntry(
    term: '전치사구',
    definition: '전치사와 뒤의 명사 덩어리가 함께 만든 구입니다. 예: in the room, after class.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '핵심 성분에 장소·시간·방법·설명 같은 추가 정보를 붙이는 말의 덩어리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '핵심문장',
    definition: '동사가 요구하는 필수 자리를 채워 기본 의미가 완성된 문장입니다.',
  ),
  GrammarGlossaryEntry(
    term: '명사 수식',
    definition: '전치사구가 바로 앞 명사를 뒤에서 설명해 “어느 것인지” 정보를 더하는 쓰임입니다.',
  ),
];

const bprepTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 핵심문장은 끝났지만, 이야기는 더 길어질 수 있다',
    paragraphs: [
      '앞 단원에서 핵심문장은 동사가 요구하는 필수 자리를 채워 완성된다고 배웠습니다. 하지만 실제 문장에서는 그 뒤에 “언제, 어디서, 누구와, 어떤 방법으로” 같은 장면 정보가 자주 붙습니다.',
      '<<Birds fly.>>  →  새들이 난다.',
      '<<Birds fly in the sky.>>  →  새들이 하늘에서 난다.',
      '↳ <<in the sky>>가 장소를 더합니다. 핵심 골격 <<Birds fly>>는 그대로입니다.',
      '<<I read books.>>  →  나는 책을 읽는다.',
      '<<I read books after dinner.>>  →  나는 저녁 식사 후에 책을 읽는다.',
      '↳ <<after dinner>>가 시간을 더합니다.',
      '이 단원의 약속  in·on·at의 세부 규칙이나 전치사 목록을 한꺼번에 외우지 않습니다. 먼저 “핵심문장 + 덧붙는 정보”라는 그림을 익힌 뒤, 세부 전치사는 나중 「전치사의 길」에서 천천히 넓힙니다.',
      '한 줄 정리  핵심문장을 먼저 만들고, 그 뒤에 장면 정보를 더할 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bprep-a2',
        prompt: 'Birds fly in the sky.에서 핵심문장은?',
        sentence: 'Birds fly in the sky.',
        options: [
          'Birds fly',
          'in the sky',
          'the sky',
          'fly in',
        ],
        correctIndex: 0,
        explanation: 'in the sky를 잠시 걷어내도 Birds fly가 완성됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 전치사구의 기본 모양',
    paragraphs: [
      '영어에서 장면을 붙이는 가장 흔한 방법 중 하나가 전치사구입니다.',
      '기본 모양  전치사 + 명사(또는 명사 덩어리)\n'
          '예: <<in>> + <<the room>>   /   <<at>> + <<noon>>   /   <<after>> + <<school>>   /   <<with>> + <<my friend>>',
      '전치사는 뒤의 명사 덩어리와 함께 읽습니다. <<in>>만 따로, <<the room>>만 따로 떼기보다 <<in the room>> 전체를 하나의 덩어리로 보는 것이 좋습니다.',
      '전치사란 명사 앞에서 장소·시간·방향·관계 같은 연결을 만들어 주는 작은 말입니다. 지금은 이름보다 문장에서 어떤 장면을 더하는지 먼저 봅니다.',
      '한 줄 정리  전치사구 = 전치사 + 명사 덩어리. 한 덩어리로 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bprep-a1',
        prompt: '전치사구의 기본 모양으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '동사 + 형용사',
          '전치사 + 명사 덩어리',
          '주어 + 동사',
          '관사 + 동사',
        ],
        correctIndex: 1,
        explanation: '전치사구의 기본 모양은 전치사 + 명사 덩어리입니다.',
      ),
      GrammarMcProblem(
        id: 'bprep-a6',
        prompt: '다음 중 전치사구를 한 덩어리로 바르게 묶은 것은?',
        sentence: '',
        options: [
          '[in] [the room]',
          '[in the room]',
          'in [the] room',
          '[the room]만',
        ],
        correctIndex: 1,
        explanation: '전치사와 뒤의 명사 덩어리를 함께 묶어 읽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 가장 자주 만나는 네 가지 장면',
    paragraphs: [
      '종류 이름을 외울 필요는 없습니다. 문장에서 무엇을 더해 주는지만 느껴 봅니다.',
      '장소  자주 보는 전치사구: <<in the room>> / <<on the table>> / <<at school>>\n'
          '문장에서 묻는 느낌: 어디서?',
      '시간  자주 보는 전치사구: <<at noon>> / <<after class>> / <<before dinner>>\n'
          '문장에서 묻는 느낌: 언제?',
      '방향  자주 보는 전치사구: <<to the park>> / <<into the room>>\n'
          '문장에서 묻는 느낌: 어디로?',
      '함께·방법  자주 보는 전치사구: <<with my friend>> / <<by bus>>\n'
          '문장에서 묻는 느낌: 누구와? 어떻게?',
      '※ 같은 전치사가 여러 뜻으로 쓰일 수 있습니다. 지금은 전치사의 뜻표를 외우기보다 문장 속 덩어리를 반복해서 익히면 됩니다.',
      '한 줄 정리  전치사구는 장소·시간·방향·관계 같은 장면을 짧게 붙여 줍니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bprep-a3',
        prompt: 'I read books after dinner.에서 after dinner가 더하는 정보는?',
        sentence: 'I read books after dinner.',
        options: [
          '주어',
          '목적어',
          '시간',
          '보어',
        ],
        correctIndex: 2,
        explanation: 'after dinner는 “언제?”라는 시간을 더합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 1~5형식에 붙어도 핵심 형식은 그대로',
    paragraphs: [
      '수식어구가 붙었다고 해서 핵심문장의 형식이 새로 생기는 것은 아닙니다. 먼저 수식어구를 잠시 걷어내고, 동사가 요구하는 핵심 자리를 봅니다.',
      '핵심문장 <<Birds fly.>> → 장면을 붙인 문장 <<Birds fly in the sky.>> → 핵심 형식 1형식 S+V',
      '핵심문장 <<She is happy.>> → 장면을 붙인 문장 <<She is happy at school.>> → 핵심 형식 2형식 S+V+SC',
      '핵심문장 <<I read books.>> → 장면을 붙인 문장 <<I read books after dinner.>> → 핵심 형식 3형식 S+V+O',
      '핵심문장 <<She gave me a gift.>> → 장면을 붙인 문장 <<She gave me a gift after class.>> → 핵심 형식 4형식 S+V+IO+DO',
      '핵심문장 <<They made me happy.>> → 장면을 붙인 문장 <<They made me happy at the party.>> → 핵심 형식 5형식 S+V+O+OC',
      '한 줄 정리  수식어구가 붙어 문장이 길어져도, 동사가 요구하는 핵심 자리는 그대로입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bprep-a4',
        prompt: 'She is happy at school.에서 at school을 붙여도 핵심 형식이 바뀌는가?',
        sentence: 'She is happy at school.',
        options: [
          '바뀐다',
          '바뀌지 않는다',
        ],
        correctIndex: 1,
        explanation: 'at school은 장면을 더하지만 She is happy의 핵심 형식은 그대로입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 전치사구는 문장에도, 명사에도 정보를 붙인다',
    paragraphs: [
      '전치사구는 가장 자주 두 가지 방식으로 보입니다. 지금은 어려운 용어 대신 “어디에 정보를 붙이는가?”만 구분합니다.',
      '<<We study in the library.>>  →  우리는 도서관에서 공부한다.',
      '↳ <<in the library>>는 study에 “어디서?”라는 장면을 붙입니다.',
      '<<The book on the desk is mine.>>  →  책상 위의 책은 내 것이다.',
      '↳ <<on the desk>>는 바로 앞의 book을 설명해 “어느 책?”인지 좁혀 줍니다.',
      '두 그림만 기억  ① 동작·상태에 장면을 붙임: study [<<in the library>>]  ② 명사를 뒤에서 설명함: the book [<<on the desk>>]',
      '앞에서 배운 관사와도 연결됩니다. <<the book on the desk>>처럼 뒤의 전치사구가 “어느 책인지” 범위를 좁혀 주면 <<the>>를 쓰는 이유도 더 분명해집니다.',
      '한 줄 정리  전치사구는 문장의 장면을 더하기도 하고, 앞의 명사를 설명하기도 합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bprep-a5',
        prompt: 'The book on the desk is mine.에서 on the desk가 가장 직접 설명하는 것은?',
        sentence: 'The book on the desk is mine.',
        options: [
          'is',
          'mine',
          'book',
          'the',
        ],
        correctIndex: 2,
        explanation: 'on the desk는 “어느 book?”인지 뒤에서 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 긴 문장을 읽는 순서',
    paragraphs: [
      '전치사구가 많아져도 한 번에 모두 해석하려고 하지 않습니다. 다음 세 단계만 반복합니다.',
      '1. 전치사 + 명사 덩어리를 먼저 묶어 표시합니다.',
      '2. 그 덩어리를 잠시 걷어내고 핵심문장을 찾습니다.',
      '3. 마지막에 전치사구가 언제·어디서·어느 명사에 정보를 붙이는지 연결합니다.',
      '<<The students in the library study after school.>>  →  도서관에 있는 학생들은 방과 후에 공부한다.',
      '덩어리로 보면: The students [<<in the library>>] study [<<after school>>].',
      '수식어를 잠시 걷어내면 핵심 골격은 <<The students study.>>입니다.',
      '<<in the library>> → students를 설명 / <<after school>> → study에 시간을 더함',
      '한 줄 정리  묶기 → 핵심 찾기 → 다시 장면 연결. 긴 문장도 같은 순서로 읽습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bprep-a8',
        prompt: '긴 문장에서 먼저 할 일로 가장 좋은 것은?',
        sentence: '',
        options: [
          '전치사를 전부 먼저 암기한다',
          '전치사구를 묶고 핵심문장을 찾는다',
          '단어를 역순으로 먼저 읽는다',
          '문장 형식 이름부터 먼저 정한다',
        ],
        correctIndex: 1,
        explanation: '먼저 전치사구를 묶고, 잠시 걷어낸 뒤 핵심문장을 찾습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 한 가지 주의: 모든 전치사구가 항상 “빼도 되는 말”은 아니다',
    paragraphs: [
      '이번 단원에서는 시간·장소처럼 핵심문장에 장면을 덧붙이는 전치사구를 중심으로 배웁니다. 하지만 영어에는 어떤 동사와 특정 전치사가 자주 한 덩어리처럼 쓰이는 경우도 있습니다.',
      '그런 표현은 뒤에서 1~5형식의 동사 종류와 연결해 따로 배웁니다. 지금은 “전치사구가 보이면 무조건 필요 없는 말”이라고 외우지만 않으면 충분합니다.',
      '지금 기억할 것  전치사구는 매우 자주 수식어구로 쓰인다. 하지만 모든 전치사구가 항상 선택적인 것은 아니다. 세부 쓰임은 뒤에서 동사와 함께 배운다.',
      '다음 연결  전치사구 다음에는 같은 가지에서 수량표현을 익힙니다. 메인 길은 1형식에서 핵심문장의 동사 종류를 확장합니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'bprep-a7',
        prompt: '다음 설명은 맞을까요?',
        sentence: '전치사구가 보이면 언제나 삭제해도 문법적으로 아무 문제가 없다.',
        correctIsO: false,
        explanation: '전치사구는 자주 수식어구지만, 모든 전치사구가 언제나 선택적인 것은 아닙니다.',
      ),
    ],
  ),
];

final bprepPracticeBank = <GrammarPracticeItem>[
  gInterpret(
    'bprep-p1',
    'The dog sleeps under the table.',
    [
      'The dog',
      'sleeps',
      'under the table',
      'the dog sleeps',
    ],
    2,
    'under the table 전체가 장소를 더하는 전치사구입니다.',
    prompt: '전치사구를 고르세요.',
    koreanGloss: '그 개는 탁자 아래에서 잔다.',
  ),
  gInterpret(
    'bprep-p2',
    'We played in the park.',
    [
      'We played',
      'in the park',
      'the park',
      'played in',
    ],
    0,
    'in the park를 빼면 We played가 남습니다.',
    prompt: '핵심문장을 고르세요.',
    koreanGloss: '우리는 공원에서 놀았다.',
  ),
  gInterpret(
    'bprep-p3',
    '',
    [
      'after class',
      'in the room',
      'with Tom',
      'to school',
    ],
    0,
    'after class = 수업 후에 → 시간.',
    prompt: '시간 정보를 더하는 전치사구는?',
  ),
  gInterpret(
    'bprep-p4',
    '',
    [
      'before dinner',
      'at school',
      'with my friend',
      'by bus',
    ],
    1,
    'at school = 학교에서 → 장소.',
    prompt: '장소 정보를 더하는 전치사구는?',
  ),
  gInterpret(
    'bprep-p5',
    'I read books ____.',
    [
      'after dinner',
      'a student',
      'happy',
      'the book',
    ],
    0,
    'I read books after dinner.로 시간 정보를 자연스럽게 덧붙입니다.',
    prompt: '문장을 가장 자연스럽게 완성하세요.',
  ),
  gInterpret(
    'bprep-p6',
    'Birds fly. / Birds fly in the sky.',
    [
      '서로 다른 형식',
      '같은 형식, 뒤 문장에 수식어구가 추가됨',
    ],
    1,
    '두 문장 모두 핵심은 Birds fly입니다.',
    prompt: '다음 두 문장의 핵심 형식 관계는?',
  ),
  gInterpret(
    'bprep-p7',
    '',
    [
      'The book on the table is mine.',
      'The book is on the table mine.',
      'On the table the book mine.',
      'The on table book is mine.',
    ],
    0,
    'on the table이 book 바로 뒤에 붙어 어느 책인지 설명합니다.',
    prompt: '[on the table]이 book을 설명하도록 알맞은 문장은?',
  ),
  gInterpret(
    'bprep-p8',
    'She gave me a gift after class.',
    [
      'She [gave me] [a gift after] class',
      'She gave me a gift [after class]',
      '[She gave] [me a] gift after class',
      'She gave [me a gift after class]',
    ],
    1,
    'after class를 한 덩어리로 묶습니다.',
    prompt: '괄호로 가장 알맞게 묶으세요.',
    koreanGloss: '그녀는 수업이 끝난 뒤 나에게 선물을 주었다.',
  ),
  gInterpret(
    'bprep-p9',
    'The students in the library study after school.',
    [
      'in the library',
      'after school',
      'study after',
      'the students',
    ],
    0,
    'in the library가 students를 뒤에서 설명합니다.',
    prompt: '다음 문장에서 students를 설명하는 전치사구는?',
    koreanGloss: '도서관에 있는 학생들은 방과 후에 공부한다.',
  ),
  gInterpret(
    'bprep-p10',
    'The students in the library study after school.',
    [
      'in the library',
      'after school',
      'the library',
      'students',
    ],
    1,
    'after school이 study에 시간을 더합니다.',
    prompt: '같은 문장에서 study에 시간을 더하는 전치사구는?',
  ),
  gInterpret(
    'bprep-p11',
    'They made me happy at the party.',
    [
      'They made me happy.',
      'at the party',
      'They made.',
      'me happy at',
    ],
    0,
    'at the party를 걷어내면 They made me happy가 핵심문장으로 남습니다.',
    prompt: '전치사구를 빼고 핵심 골격만 남기세요.',
    koreanGloss: '그들은 파티에서 나를 행복하게 만들었다.',
  ),
  gInterpret(
    'bprep-p12',
    '',
    [
      '형식 이름 암기 → 전치사 암기',
      '전치사구 묶기 → 핵심 찾기 → 정보 연결',
      '번역부터 완성',
      '명사만 찾기',
    ],
    1,
    '묶기 → 핵심 찾기 → 다시 정보 연결 순서가 긴 문장을 읽는 기본 습관입니다.',
    prompt: '이번 단원에서 가장 중요한 읽기 순서는?',
  ),
];
