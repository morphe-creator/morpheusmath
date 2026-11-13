import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 06 핵심문장의 5가지 — 동사가 만드는 문장의 틀.
/// 위치: 관사2(B-ARTB) · 명사 가지(B-NOUN) 다음, 메인 스파인에서 1형식(B-02) 앞.
/// 전치사구(PREP)·수량표현(QTY)은 명사 가지에서 오른쪽으로 이어진다.
/// Word: 05_핵심문장의_5가지_종류_개정본.docx
/// IDs: E-GR-B-FIVE-T / E-GR-B-FIVE-P · unitIndex 6 (다음 메인=1형식)

const grammarFivePatternsIntroLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-FIVE-T',
    unitIndex: 6,
    kind: GrammarNodeKind.theory,
    titleKo: '06 핵심문장의 5가지',
    subtitleKo: '동사가 만드는 문장의 틀',
    goalKo:
        '영어 문장은 동사에 따라 꼭 필요한 자리가 달라진다는 것을 이해합니다. '
        '핵심문장이 완성되었다는 것은, 그 문장에서 동사가 요구하는 필수 자리가 채워졌다는 뜻임을 익힙니다. '
        '주어(S)·동사(V)·목적어(O)·보어(C)의 역할을 이름보다 의미로 먼저 이해합니다. '
        '1~5형식은 다섯 개의 암기 공식이 아니라, 동사가 만드는 대표적인 핵심문장 모양이라는 감각을 잡습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-FIVE-P',
    unitIndex: 6,
    kind: GrammarNodeKind.practice,
    titleKo: '06 연습문제',
    subtitleKo: '동사가 만드는 문장의 틀',
    goalKo: '긴 문장에서 핵심문장만 골라 보는 연습입니다.',
  ),
];

const bfiveGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '핵심문장',
    definition: '그 문장에서 동사가 요구하는 필수 자리가 채워져 기본 의미가 완성된 문장입니다.',
  ),
  GrammarGlossaryEntry(
    term: '주어(S)',
    definition: '문장에서 누가 또는 무엇이 중심인지 나타내는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '동사(V)',
    definition: '주어가 무엇을 하는지, 어떤 상태인지, 무엇이 일어나는지 나타내는 말입니다.',
  ),
  GrammarGlossaryEntry(
    term: '목적어(O)',
    definition:
        '동사가 문장에서 필요로 하는 대상 자리. “무엇을/누구를/누구에게”처럼 읽히는 경우가 많음입니다.',
  ),
  GrammarGlossaryEntry(
    term: '보어(C)',
    definition: '주어나 목적어가 무엇인지·어떤 상태인지 설명해 주는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '문장의 형식',
    definition:
        '동사가 요구하는 필수 성분이 어떤 관계로 채워졌는지를 나타내는 핵심문장의 대표적인 모양입니다.',
  ),
];

const bfiveTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 왜 문장의 형식이 생길까요?',
    paragraphs: [
      '영어의 동사는 모두 같은 방식으로 문장을 만들지 않습니다. 어떤 동사는 주어와 동사만 있어도 이야기가 끝나고, 어떤 동사는 뒤에 대상이나 설명이 더 있어야 자연스럽게 핵심문장이 완성됩니다.',
      '다섯 문장을 먼저 비교해 봅시다.',
      '<<Birds fly.>>  →  새들이 난다.',
      '<<She is happy.>>  →  그녀는 행복하다.',
      '<<I like music.>>  →  나는 음악을 좋아한다.',
      '<<She gave me a gift.>>  →  그녀는 나에게 선물을 주었다.',
      '<<They made me happy.>>  →  그들은 나를 행복하게 만들었다.',
      '문장의 길이가 다른 이유는 동사가 문장에서 요구하는 내용이 서로 다르기 때문입니다. 영어 문법에서는 이런 대표적인 핵심 모양을 1형식부터 5형식이라고 부릅니다.',
      '한 줄 정리  형식 = 동사가 문장에서 요구하는 필수 자리가 어떻게 채워졌는지 보여 주는 핵심문장의 모양.',
      '이 단원의 약속  형식 이름과 기호를 한꺼번에 외우지 않습니다. 먼저 짧은 문장을 보고 “동사가 무엇을 더 필요로 하는가?”를 느낀 뒤, 그 모습에 이름을 붙입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-a2',
        prompt: '문장의 형식을 나누는 가장 중요한 기준은?',
        sentence: '',
        options: [
          '문장 전체의 글자 수가 많고 적은지 여부',
          '동사가 문장에서 요구하는 자리와 관계',
          '주어로 쓰인 말의 길이만 보고 나눈다',
          '문장에 관사가 들어 있는지 없는지만 본다',
        ],
        correctIndex: 1,
        explanation:
            '1~5형식은 동사가 어떤 필수 자리를 요구하고, 그 자리들이 어떤 관계인지에 따라 나눕니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 핵심문장을 만드는 네 가지 역할',
    paragraphs: [
      '처음부터 S·V·O·C를 암기하지 않아도 됩니다. 먼저 각 자리가 무슨 일을 하는지만 봅니다.',
      '주어(S)  쉬운 의미: 누가 / 무엇이\n'
          '예문 속 자리: <<Tom runs.>> → Tom\n'
          '기호: S',
      '동사(V)  쉬운 의미: 무엇을 하는지 / 어떤 상태인지\n'
          '예문 속 자리: <<Tom runs.>> → runs\n'
          '기호: V',
      '목적어(O)  쉬운 의미: 동사가 필요로 하는 대상\n'
          '예문 속 자리: <<I like music.>> → music\n'
          '기호: O',
      '보어(C)  쉬운 의미: 주어나 목적어를 설명하는 말\n'
          '예문 속 자리: <<She is happy.>> → happy\n'
          '기호: C',
      '보어(C)는 “앞의 대상을 설명하는 말”이라고 먼저 생각하면 됩니다. 주어를 설명하면 주격보어(SC), 목적어를 설명하면 목적격보어(OC)라고 부릅니다. 이 이름들은 해당 형식을 배울 때 다시 만납니다.',
      '기억할 것  목적어와 보어는 모두 동사 뒤에 올 수 있지만 역할이 다릅니다. 목적어는 동사가 필요로 하는 대상이고, 보어는 주어나 목적어가 무엇인지·어떤 상태인지 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-a3',
        prompt: '목적어와 보어의 차이를 가장 잘 설명한 것은?',
        sentence: '',
        options: [
          '목적어와 보어는 이름만 다를 뿐 하는 역할이 언제나 같다',
          '목적어는 대상을 채우고, 보어는 앞의 대상을 설명한다',
          '보어만 명사가 될 수 있고 목적어는 명사가 아니다',
          '목적어는 동사가 요구해도 문장에 없어도 되는 자리다',
        ],
        correctIndex: 1,
        explanation: '목적어는 동사가 요구하는 대상이고, 보어는 주어나 목적어를 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. “핵심문장이 완성됐다”는 뜻',
    paragraphs: [
      '문장이 길다고 완성되는 것은 아닙니다. 중요한 것은 그 문장에서 동사가 필요로 하는 내용이 채워졌는지입니다.',
      '<<Birds fly.>>  →  새들이 난다.\n'
          '<<fly>>는 이 문장에서 주어와 동사만으로 핵심이 완성됩니다.',
      '<<I like music.>>  →  나는 음악을 좋아한다.\n'
          '<<like>>는 이 문장에서 “무엇을 좋아하는지”가 필요하므로 <<music>>까지 있어야 핵심이 완성됩니다.',
      '<<She gave me a gift.>>  →  그녀는 나에게 선물을 주었다.\n'
          '<<give>>는 이 문장에서 “누구에게 + 무엇을”이라는 두 자리를 사용합니다.',
      '중요  동사 하나가 언제나 한 가지 형식에만 고정되는 것은 아닙니다. 앞으로는 단어 이름보다 “이 문장에서 동사가 어떻게 쓰였는가?”를 보고 판단합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-a1',
        prompt: '핵심문장이 완성되었다는 뜻으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '단어가 더해져 문장의 길이만 늘어났다',
          '동사가 요구하는 필수 자리가 채워졌다',
          '필수 자리와 상관없이 전치사가 반드시 들어갔다',
          '핵심이 되려면 단어가 다섯 개 이상이어야 한다',
        ],
        correctIndex: 1,
        explanation:
            '핵심문장은 동사가 이 문장에서 필요로 하는 필수 자리가 채워진 상태입니다. 문장이 길다고 핵심이 완성되는 것은 아닙니다.',
      ),
      GrammarMcProblem.ox(
        id: 'bfive-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '동사 하나는 언제나 한 가지 형식으로만 쓰인다.',
        correctIsO: false,
        explanation:
            '같은 동사도 문장에서 어떻게 쓰였는지에 따라 구조가 달라질 수 있습니다. 앞으로 실제 문장 속 쓰임을 기준으로 봅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 핵심문장의 5가지 대표 모양',
    paragraphs: [
      '지금은 다섯 이름을 외우지 말고, 동사가 어떤 자리를 필요로 하는지만 비교합니다.',
      '1형식  핵심 구조: S + V\n'
          '동사가 만드는 그림: 주어와 동사만으로 핵심이 섬\n'
          '대표 문장: <<Birds fly.>>\n'
          '관계: S → V',
      '2형식  핵심 구조: S + V + SC\n'
          '동사가 만드는 그림: 주어를 설명하는 말이 필요\n'
          '대표 문장: <<She is happy.>>\n'
          '관계: S = SC',
      '3형식  핵심 구조: S + V + O\n'
          '동사가 만드는 그림: 대상 하나가 필요\n'
          '대표 문장: <<I like music.>>\n'
          '관계: V → O',
      '4형식  핵심 구조: S + V + IO + DO\n'
          '동사가 만드는 그림: 누구에게 + 무엇을\n'
          '대표 문장: <<She gave me a gift.>>\n'
          '관계: IO + DO',
      '5형식  핵심 구조: S + V + O + OC\n'
          '동사가 만드는 그림: 목적어 + 목적어 설명\n'
          '대표 문장: <<They made me happy.>>\n'
          '관계: O = OC',
      '※ IO·DO·SC·OC 같은 이름은 지금 외울 필요가 없습니다. 4형식에서는 “누구에게 + 무엇을”, 5형식에서는 “목적어 + 그 목적어 설명”이라는 관계만 느끼면 충분합니다.',
      '한 줄 정리  1~5형식의 차이는 “동사 뒤에 몇 단어가 있느냐”가 아니라, 동사가 요구하는 필수 자리와 그 자리들의 관계가 무엇이냐입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-b1',
        prompt: 'Birds fly.에 가장 가까운 구조는?',
        sentence: 'Birds fly.',
        options: [
          'S + V',
          'S + V + C',
          'S + V + O',
          'S + V + O + C',
        ],
        correctIndex: 0,
        explanation:
            'fly는 이 문장에서 주어 Birds와 동사만으로 핵심이 완성됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 다섯 문장을 관계로 읽어 보기',
    paragraphs: [
      '<<Birds fly.>>  →  새들이 난다.\n'
          'Birds가 fly한다. → 더 필요한 핵심 자리 없음',
      '<<She is happy.>>  →  그녀는 행복하다.\n'
          'She = happy → happy가 She를 설명',
      '<<I like music.>>  →  나는 음악을 좋아한다.\n'
          'like → music → 좋아하는 대상',
      '<<She gave me a gift.>>  →  그녀는 나에게 선물을 주었다.\n'
          'me = 누구에게 / a gift = 무엇을',
      '<<They made me happy.>>  →  그들은 나를 행복하게 만들었다.\n'
          'me = happy → happy가 me의 상태를 설명합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-b2',
        prompt: 'She is happy.에서 happy의 역할에 가장 가까운 것은?',
        sentence: 'She is happy.',
        options: [
          '동사의 대상',
          'She를 설명하는 말',
          '시간 정보',
          '장소 정보',
        ],
        correctIndex: 1,
        explanation:
            'She = happy의 관계입니다. happy가 주어 She의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'bfive-b3',
        prompt: 'I like music.에서 music의 역할은?',
        sentence: 'I like music.',
        options: [
          '주어',
          '목적어',
          '주격보어',
          '수식어구',
        ],
        correctIndex: 1,
        explanation: 'music은 like가 필요로 하는 대상입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 긴 문장은 핵심문장에 가지가 붙은 모습',
    paragraphs: [
      '앞으로 문장이 길어져도 먼저 핵심문장을 찾습니다. 시간·장소·방법 같은 추가 정보는 핵심에 붙는 가지가 될 수 있습니다.',
      '<<Birds fly.>>  →  새들이 난다.',
      '<<Birds fly in the sky.>>  →  새들이 하늘에서 난다.\n'
          '핵심은 <<Birds fly.>> / <<in the sky>>는 장소 정보를 더한 부분입니다.',
      '<<She gave me a gift after school.>>  →  그녀는 방과 후에 나에게 선물을 주었다.\n'
          '핵심은 <<She gave me a gift.>> / <<after school>>은 시간을 더한 부분입니다.',
      '전치사구와 수량표현은 관사2 아래 명사 가지에서 이어서 익힙니다. 메인 길은 다음 단원 1형식에서 핵심문장(S+V)을 확장합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-b4',
        prompt: 'She gave me a gift.의 핵심 관계로 가장 알맞은 것은?',
        sentence: 'She gave me a gift.',
        options: [
          '주어만 설명한다',
          '누구에게 + 무엇을',
          '목적어를 설명한다',
          '장소만 더한다',
        ],
        correctIndex: 1,
        explanation:
            'me는 누구에게, a gift는 무엇을에 해당합니다. 4형식의 기본 그림입니다.',
      ),
      GrammarMcProblem(
        id: 'bfive-b5',
        prompt: 'They made me happy.에서 happy는 무엇을 설명하나요?',
        sentence: 'They made me happy.',
        options: [
          'They',
          'made',
          'me',
          '시간',
        ],
        correctIndex: 2,
        explanation:
            'me = happy의 관계입니다. happy가 목적어 me의 상태를 설명합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 읽는 순서: 세 단계만',
    paragraphs: [
      '1단계\n'
          '동사를 찾는다. 문장의 중심에서 어떤 동사가 쓰였는지 봅니다.',
      '2단계\n'
          '동사가 요구하는 핵심 자리를 확인한다. 주어만으로 끝나는지, 대상이나 설명이 필요한지 살펴봅니다.',
      '3단계\n'
          '핵심 밖의 추가 정보를 나눈다. 시간·장소·방법 같은 말은 다음 단원에서 수식어구로 연결합니다.',
      '최종 한 줄  형식은 외우는 번호가 아니라, 동사가 요구하는 자리를 채워 핵심문장을 만드는 다섯 가지 대표 방법입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bfive-b6',
        prompt: '다음 중 “주어 = 설명” 관계가 있는 문장은?',
        sentence: '',
        options: [
          'Birds fly.',
          'She is happy.',
          'I like music.',
          'She gave me a gift.',
        ],
        correctIndex: 1,
        explanation:
            'She = happy의 관계가 있으므로 주어를 설명하는 보어가 있는 구조입니다.',
      ),
    ],
  ),
];

final bfivePracticeBank = <GrammarPracticeItem>[
  gInterpret(
    'bfive-p1',
    'We arrived at noon.',
    [
      'We arrived',
      'at noon',
      'noon',
      'arrived at',
    ],
    0,
    'at noon은 언제인지 더하는 정보입니다. 핵심은 We arrived입니다.',
    prompt: 'We arrived at noon.에서 핵심문장은?',
    koreanGloss: '우리는 정오에 도착했다.',
  ),
  gInterpret(
    'bfive-p2',
    'The baby slept in the room.',
    [
      'The baby slept',
      'in the room',
      'the room',
      'slept in',
    ],
    0,
    'in the room은 장소 정보를 더합니다. 핵심은 The baby slept입니다.',
    prompt: 'The baby slept in the room.에서 핵심문장은?',
    koreanGloss: '아기는 방에서 잠들었다.',
  ),
  gInterpret(
    'bfive-p3',
    'She gave me a book after class.',
    [
      'She gave',
      'me a book after class',
      'She gave me a book',
      'after class',
    ],
    2,
    'after class는 시간을 더합니다. give가 요구하는 핵심은 누구에게(me) + 무엇을(a book)까지입니다.',
    prompt: 'She gave me a book after class.에서 핵심문장은?',
    koreanGloss: '그녀는 수업이 끝난 뒤 나에게 책을 주었다.',
  ),
  gInterpret(
    'bfive-p4',
    'They made Tom happy yesterday.',
    [
      'They made Tom happy',
      'yesterday',
      'Tom happy yesterday',
      'They made',
    ],
    0,
    'yesterday는 시간을 더합니다. 핵심은 Tom + happy의 관계까지 포함한 They made Tom happy입니다.',
    prompt: 'They made Tom happy yesterday.에서 핵심문장은?',
    koreanGloss: '그들은 어제 톰을 행복하게 만들었다.',
  ),
];
