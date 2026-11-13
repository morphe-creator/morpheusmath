import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 02 주어의 수 — 동사는 주어와 수를 맞춘다.
/// 위치: 주어·동사(B-01) 다음, 관사(B-ART) 앞.
/// 개선본(02_주어의_수_문법정리_개선본) 문장을 그대로 반영.
/// each / every / some of 예외는 순환2(49B)에서.

const grammarAgreementLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-01B-T',
    unitIndex: 2,
    kind: GrammarNodeKind.theory,
    titleKo: '02 주어의 수',
    subtitleKo: '동사는 주어와 수를 맞춘다',
    goalKo:
        '현재시제의 일반동사와 be동사에서 주어에 따라 동사의 모습이 어떻게 달라지는지 이해합니다. 주어가 길어졌을 때에는 수식어에 흔들리지 않고 주어의 중심어를 찾아 동사의 형태를 판단합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-01B-P',
    unitIndex: 2,
    kind: GrammarNodeKind.practice,
    titleKo: '02 연습문제',
    subtitleKo: '하나·여럿 · 주어의 중심어 작문',
    goalKo: '주어의 수에 맞는 동사 모습으로 문장을 세웁니다.',
  ),
];

const b01bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '단수',
    definition:
        '하나의 사람이나 사물을 나타내는 수. he, she, it, the dog처럼 하나를 가리키는 말이 주어이면 단수입니다.',
  ),
  GrammarGlossaryEntry(
    term: '복수',
    definition:
        '둘 이상의 사람이나 사물을 나타내는 수. they, the dogs처럼 여럿을 가리키는 말이 주어이면 복수입니다.',
  ),
  GrammarGlossaryEntry(
    term: '3인칭 단수',
    definition:
        '말하는 사람(I)과 듣는 사람(you)이 아닌 하나의 사람이나 사물을 가리키는 주어. he, she, it, Tom, the dog 등이 해당합니다. 현재 일반동사에서는 보통 -s가 붙습니다.',
  ),
  GrammarGlossaryEntry(
    term: '주어의 중심어',
    definition:
        '주어가 여러 단어로 길어졌을 때, 주어의 수와 문법적 성질을 결정하는 중심이 되는 말. The keys on the table에서는 keys가 중심어입니다.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition:
        '주어나 동사의 핵심 뜻에 추가 정보를 더하는 말. on the table, in the bag 같은 전치사구가 대표적입니다.',
  ),
  GrammarGlossaryEntry(
    term: '존재 표현 there is/are',
    definition:
        '“~이 있습니다”라는 뜻을 만드는 표현. be동사의 형태는 뒤에 오는 명사구의 수에 맞추어 is 또는 are를 고릅니다.',
  ),
];

const b01bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 같은 뜻, 다른 모습',
    paragraphs: [
      '앞에서 문장의 핵심은 주어와 동사라고 했습니다. 이번에는 주어가 하나인지 여럿인지에 따라 동사의 모습이 어떻게 달라지는지 살펴봅니다.',
      'The bird flies.\n→ 그 새가 난다. 주어는 the bird이고 하나를 가리킵니다. 현재 일반동사 fly는 3인칭 단수 주어와 함께 쓰여 flies가 됩니다.',
      'Birds fly.\n→ 새들이 난다. 주어는 birds이고 여럿을 가리킵니다. 이때 동사는 기본형 fly를 씁니다.',
      '하는 일은 같습니다. 그런데 현재시제에서는 주어에 따라 동사의 모습이 달라질 수 있습니다.',
      'The dog barks.\n→ 그 개가 짖는다.\nThe dogs bark.\n→ 그 개들이 짖는다.',
      '한 줄 정리 : 현재시제에서는 주어에 따라 동사의 모습이 달라질 수 있습니다.',
      '이번 단원에서는 현재시제의 일반동사와 be동사를 중심으로 수 일치를 살펴봅니다. 일반동사의 과거형이나 조동사는 형태가 달라지는 방식이 다르므로 뒤에서 따로 다룹니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. -s? -es? -ies?',
    paragraphs: [
      '현재 일반동사는 he, she, it이나 the dog처럼 3인칭 단수 주어와 함께 쓰일 때 보통 동사 끝에 -s를 붙입니다. 다만 동사의 마지막 철자에 따라 쓰는 모습이 조금 달라집니다.',
      '기본은 -s입니다.\nrun → runs, bark → barks.',
      's, sh, ch, x, o 등으로 끝나는 많은 동사는 -es를 붙입니다.\nwatch → watches, go → goes, kiss → kisses.',
      '자음 + y로 끝나면 y를 i로 바꾸고 -es를 붙여 -ies가 됩니다.\ncry → cries, fly → flies.',
      '모음 + y로 끝나면 y를 그대로 두고 -s만 붙입니다.\nplay → plays.',
      '-s, -es, -ies처럼 모양이 달라지는 것은 영어에서 오래 굳어진 철자 규칙과 발음 방식이 함께 반영된 결과입니다. 특히 자음 + y → -ies는 철자 규칙으로 익혀 두는 것이 정확합니다.',
      '한 줄: -s가 기본. s/sh/ch/x/o 등은 -es. 자음 + y는 -ies, 모음 + y는 -s.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 3인칭 단수면 동사에 -s',
    paragraphs: [
      '현재시제의 일반동사에서는 3인칭 단수 주어 뒤에 -s를 붙입니다.',
      '3인칭 단수란 말하는 사람(I)과 듣는 사람(you)이 아닌 하나의 사람이나 사물을 가리키는 주어입니다. he / she / it, Tom, the dog 등이 여기에 해당합니다.',
      'He runs.\n→ 그는 달린다.\nShe cries.\n→ 그녀는 운다.\nThe dog barks.\n→ 그 개가 짖는다.',
      'I, you, we, they와 복수 명사(birds, the dogs 등) 뒤에서는 일반동사의 기본형을 씁니다.',
      'I run.\n→ 나는 달린다. I는 단수이지만 1인칭이므로 runs가 아니라 run을 씁니다.\nThey run.\n→ 그들은 달린다. they는 3인칭 복수이므로 run을 씁니다.\nBirds fly.\n→ 새들이 난다. birds는 복수이므로 flies가 아니라 fly를 씁니다.',
      '중요: I와 you가 한 명을 가리키더라도 일반동사에 -s를 붙이지 않습니다. 핵심은 단순히 ‘하나인가?’가 아니라 ‘3인칭 단수인가?’입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. be동사의 수 일치',
    paragraphs: [
      '일반동사는 현재시제에서 주로 -s의 유무로 모습이 달라지지만, be동사는 주어에 따라 형태 자체가 크게 달라집니다. be동사는 아주 오래된 동사이고, 서로 다른 역사적 활용형이 현대 영어에 남아 있기 때문입니다.',
      '현재형은 다음처럼 나뉩니다.\nI → am\nhe / she / it / 하나의 명사 → is\nyou / we / they / 복수 명사 → are',
      '주어가 하나인 경우:\nShe is happy.\n→ 그녀는 행복하다.\nThe dog is loud.\n→ 그 개가 시끄럽다.',
      '주어가 여럿인 경우:\nThey are happy.\n→ 그들은 행복하다.\nThe dogs are loud.\n→ 그 개들이 시끄럽다.',
      '과거형은 was와 were로 나뉩니다.\nI / he / she / it / 하나의 명사 → was\nyou / we / they / 복수 명사 → were\nHe was tired.\n→ 그는 피곤했다.\nThey were tired.\n→ 그들은 피곤했다.',
      '한 줄: 현재는 am / is / are, 과거는 was / were. be동사는 주어에 맞는 형태를 고릅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 수식어구에 속지 말고 주어의 중심어 찾기',
    paragraphs: [
      '주어가 길어져도 동사의 수를 판단하는 기준은 주어의 중심어입니다. 주어 뒤에 전치사구 같은 수식어가 붙어 설명을 더하더라도, 그 수식어 속 명사가 동사의 수를 결정하지는 않습니다.',
      'The keys on the table are mine.\n→ 탁자 위의 그 열쇠들은 내 것이다.\n주어 전체는 the keys on the table이고, 그 중심어는 keys입니다. on the table은 keys를 설명하는 수식어구입니다. 동사 바로 앞에는 table이 보이지만, table이 아니라 복수인 keys에 맞추어 are를 씁니다.',
      'The pens in the bag are red.\n→ 가방 안의 그 펜들은 빨갛다.\n주어 전체는 the pens in the bag이고, 중심어는 pens입니다. in the bag은 수식어구이므로 동사의 수를 결정하지 않습니다. pens가 복수이므로 are를 씁니다.',
      'My little brother in the room cries.\n→ 방 안의 어린 남동생이 운다. 주어의 중심어는 brother이고 하나를 가리키므로 cries를 씁니다.',
      '한 줄: 긴 주어에서는 수식어를 걷어내고 주어의 중심어를 찾습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 주의해야 할 there is와 there are',
    paragraphs: [
      '“책이 있다”처럼 어떤 사람이나 사물이 존재한다고 말할 때 영어에서는 There + be동사 + 명사구의 형태를 자주 사용합니다.',
      '이때 there를 장소를 뜻하는 ‘거기에’로 직접 해석하지 않습니다. 여기서는 문장의 존재 표현을 만드는 역할을 합니다. be동사의 형태는 뒤에 오는 명사구가 하나인지 여럿인지에 따라 정하면 됩니다.',
      'There is a book.\n→ 책이 한 권 있다.\n→ 뒤의 a book이 하나이므로 is\nThere are books.\n→ 책들이 있다.\n→ 뒤의 books가 여럿이므로 are',
      'There is a dog in the yard.\n→ 마당에 개가 한 마리 있다.\n→ 뒤의 a dog가 하나이므로 is\nThere are dogs in the yard.\n→ 마당에 개들이 있다.\n→ 뒤의 dogs가 여럿이므로 are',
      'in the yard는 장소를 덧붙이는 수식어구입니다. is / are를 고를 때에는 dog / dogs의 수를 확인합니다.',
      '한 줄: there is/are에서는 뒤에 오는 명사구의 수를 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 같은 원리로 읽는 몇 가지 장면',
    paragraphs: [
      '앞에서 동사의 수는 주어의 중심어를 보고 정한다고 배웠습니다. 같은 원리를 조금 더 넓은 장면에도 그대로 적용할 수 있습니다.',
      '집합명사 team / class / family는 묶음 전체를 하나로 보면 단수 동사를, 구성원 하나하나를 보면 복수 동사를 쓰는 경우가 있습니다. <<The team is strong.>>은 팀을 하나의 묶음으로, <<The team are wearing new uniforms.>>는 구성원들을 가리키는 읽기에 가깝습니다. 겉모습보다 “지금 중심을 묶음으로 보는지, 구성원으로 보는지”를 확인합니다.',
      'either와 neither는 “둘 중 하나 / 둘 다 아님”이라 기본적으로 단수 동사와 자주 만납니다. <<Either answer is possible.>> / <<Neither of the answers is correct.>> 뒤에 of + 복수가 보여도, 중심은 either / neither 쪽입니다.',
      'the number of와 a number of도 중심어를 가립니다. <<The number of students is twenty.>>는 중심이 number이므로 단수 동사입니다. <<A number of students are absent.>>는 “여러 학생”이라는 뜻이라 복수 동사가 자연스럽습니다. 바로 앞 단어가 아니라, 무엇이 진짜 주어의 중심인지를 묻습니다.',
      '한 줄 정리 : 수식어나 of 뒤에 복수가 보여도, 동사의 수는 주어의 중심을 따라갑니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b01b-a16',
        prompt: '집합명사 team을 하나의 묶음으로 볼 때 자연스러운 것은?',
        sentence: 'The team ___ strong.',
        options: ['are', 'is', 'were always', 'have'],
        correctIndex: 1,
        explanation: '팀을 하나의 묶음·단위로 보면 단수 동사 is가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a17',
        prompt: 'Either of the answers ___ correct.에 더 자연스러운 것은?',
        sentence: 'Either of the answers ___ correct.',
        options: ['are', 'is', 'were', 'have'],
        correctIndex: 1,
        explanation: 'either는 “둘 중 하나”라 기본적으로 단수 동사와 자주 만납니다. of the answers의 복수가 동사의 수를 결정하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a18',
        prompt: 'The number of students ___ twenty.에 알맞은 것은?',
        sentence: 'The number of students ___ twenty.',
        options: ['are', 'is', 'have', 'were'],
        correctIndex: 1,
        explanation: 'the number of의 중심은 number이므로 단수 동사 is를 씁니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a19',
        prompt: 'A number of students ___ absent.에 알맞은 것은?',
        sentence: 'A number of students ___ absent.',
        options: ['is', 'was', 'are', 'has'],
        correctIndex: 2,
        explanation: 'a number of는 “여러”라는 뜻으로 뒤의 students에 맞춰 복수 동사 are가 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념연습',
    paragraphs: [
      '개념을 읽고 한 줄로 확인해 보세요.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b01b-ox1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'I나 you는 한 명을 의미하므로 현재 일반동사에 반드시 -s를 붙여야 한다.',
        correctIsO: false,
        explanation:
            '현재 일반동사에 -s가 붙는 것은 3인칭 단수 주어일 때입니다. I는 1인칭이고, you는 2인칭이므로 한 명을 가리켜도 -s를 붙이지 않습니다. I run. / You run.',
      ),
      GrammarMcProblem.ox(
        id: 'b01b-ox2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '동사의 수 일치는 동사 바로 앞의 명사에 맞춰야만 한다.',
        correctIsO: false,
        explanation:
            '동사 바로 앞의 명사가 항상 수 일치를 결정하는 것은 아닙니다. The keys on the table are mine.에서는 주어의 중심어 keys가 복수이므로 are를 씁니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b01b-ox3',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'be동사의 현재형은 주어에 따라 am, is, are로 달라진다.',
        correctIsO: true,
        explanation: 'I는 am, 3인칭 단수는 is, you / we / they와 복수 명사는 are를 씁니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b01b-ox4',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'There is/are 표현에서는 be동사를 항상 is로 쓰는 것이 원칙이다.',
        correctIsO: false,
        explanation:
            'there is/are에서는 뒤에 오는 명사구가 하나이면 is, 여럿이면 are를 씁니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b01b-ox5',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence:
            'The keys on the table are mine.에서 동사의 수를 결정하는 중심어는 table이 아니라 keys이다.',
        correctIsO: true,
        explanation:
            'on the table은 수식어구이고, 주어의 중심어는 keys입니다. keys가 복수이므로 are를 씁니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-es1',
        prompt: '언제 -es를 붙이나요?',
        sentence:
            'watch, go, kiss처럼 동사가 s, sh, ch, x, o 등으로 끝나면 3인칭 단수에서 어떻게 변하나요?',
        options: [
          '끝에 -s만 붙인다',
          '끝에 -es를 붙인다',
          'y를 i로 바꾸고 -es를 붙인다',
        ],
        correctIndex: 1,
        explanation:
            's, sh, ch, x, o 등으로 끝나는 많은 동사는 -es를 붙입니다. watch → watches, go → goes, kiss → kisses.',
      ),
      GrammarMcProblem(
        id: 'b01b-ies1',
        prompt: '언제 -ies가 되나요?',
        sentence: 'cry, fly처럼 자음 + y로 끝나면 3인칭 단수에서 어떻게 변하나요?',
        options: [
          'y를 그대로 두고 -s만 붙인다',
          'y를 그대로 두고 -es만 붙인다',
          'y를 i로 바꾼 뒤 -es를 붙인다',
        ],
        correctIndex: 2,
        explanation:
            '자음 + y로 끝나면 y를 i로 바꾸고 -es를 붙여 -ies가 됩니다. cry → cries, fly → flies. 모음 + y는 play → plays처럼 -s입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '수일치 확인',
    paragraphs: [
      '동사 자리에 알맞은 것을 고르세요.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b01b-a6',
        prompt: '올바른 동사는?',
        sentence: 'He ____ to the park every day.',
        options: ['walk', 'walks', 'walking'],
        correctIndex: 1,
        explanation: 'he는 하나입니다. walks입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a7',
        prompt: '올바른 동사는?',
        sentence: 'They ____ to the park every day.',
        options: ['walk', 'walks', 'walking'],
        correctIndex: 0,
        explanation: 'they는 여럿입니다. walk입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a8',
        prompt: '올바른 동사는?',
        sentence: 'The dog ____ loudly.',
        options: ['bark', 'barks', 'barking'],
        correctIndex: 1,
        explanation: 'the dog는 하나입니다. barks입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a9',
        prompt: '올바른 동사는?',
        sentence: 'The dogs ____ loudly.',
        options: ['bark', 'barks', 'barking'],
        correctIndex: 0,
        explanation: 'the dogs는 여럿입니다. bark입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a10',
        prompt: '올바른 동사는?',
        sentence: 'She ____ happy.',
        options: ['is', 'are', 'am'],
        correctIndex: 0,
        explanation: 'she는 하나입니다. is입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a11',
        prompt: '올바른 동사는?',
        sentence: 'They ____ happy.',
        options: ['is', 'are', 'am'],
        correctIndex: 1,
        explanation: 'they는 여럿입니다. are입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a12',
        prompt: '올바른 동사는?',
        sentence: 'The keys on the table ____ mine.',
        options: ['is', 'are', 'am'],
        correctIndex: 1,
        explanation: '주어의 중심어는 keys이고 복수입니다. on the table은 수식어구입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a13',
        prompt: '올바른 동사는?',
        sentence: 'The pen in the bag ____ red.',
        options: ['is', 'are', 'am'],
        correctIndex: 0,
        explanation: '주어의 중심어는 pen이고 단수입니다. in the bag은 수식어구입니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a14',
        prompt: '올바른 동사는?',
        sentence: 'There ____ a book on the desk.',
        options: ['is', 'are'],
        correctIndex: 0,
        explanation: '뒤의 명사구 a book이 단수이므로 is를 씁니다.',
      ),
      GrammarMcProblem(
        id: 'b01b-a15',
        prompt: '올바른 동사는?',
        sentence: 'There ____ many books on the desk.',
        options: ['is', 'are'],
        correctIndex: 1,
        explanation: '뒤의 명사구 books가 복수이므로 are를 씁니다.',
      ),
    ],
  ),
];

final b01bPracticeBank = <GrammarPracticeItem>[
  gComplete(
    'b01b-c1',
    '개가 짖는다.',
    ['The', 'dog', 'barks'],
    ['bark'],
    '주어 the dog가 하나입니다.\n그래서 barks입니다. bark가 아닙니다.',
  ),
  gComplete(
    'b01b-c2',
    '개들이 짖는다.',
    ['The', 'dogs', 'bark'],
    ['barks'],
    '주어 the dogs가 여럿입니다.\n그래서 bark입니다. barks가 아닙니다.',
  ),
  gComplete(
    'b01b-c3',
    '그는 달린다.',
    ['He', 'runs'],
    ['run'],
    'he는 하나입니다.\nruns입니다. run이 아닙니다.',
  ),
  gComplete(
    'b01b-c4',
    '그들은 달린다.',
    ['They', 'run'],
    ['runs'],
    'they는 여럿입니다.\nrun입니다. runs가 아닙니다.',
  ),
  gComplete(
    'b01b-c5',
    '나는 달린다.',
    ['I', 'run'],
    ['runs'],
    'I는 단수이지만 1인칭입니다.\n현재 일반동사에는 -s를 붙이지 않으므로 run을 씁니다.',
  ),
  gComplete(
    'b01b-c6',
    '그녀는 학생이다.',
    ['She', 'is', 'a', 'student'],
    ['are'],
    'she는 하나입니다.\nis입니다. are가 아닙니다.',
  ),
  gComplete(
    'b01b-c7',
    '그들은 학생이다.',
    ['They', 'are', 'students'],
    ['is'],
    'they는 여럿입니다.\nare입니다. is가 아닙니다.',
  ),
  gComplete(
    'b01b-c8',
    '탁자 위의 열쇠들은 내 것이다.',
    ['The', 'keys', 'on', 'the', 'table', 'are', 'mine'],
    ['is'],
    '주어의 중심어는 keys입니다.\non the table은 수식어구입니다. keys가 복수이므로 are를 씁니다.',
  ),
  gComplete(
    'b01b-c9',
    '가방 안의 펜은 빨갛다.',
    ['The', 'pen', 'in', 'the', 'bag', 'is', 'red'],
    ['are'],
    '주어의 중심어는 pen입니다.\nin the bag은 수식어구입니다. pen이 단수이므로 is를 씁니다.',
  ),
  gComplete(
    'b01b-c10',
    '책이 한 권 있다.',
    ['There', 'is', 'a', 'book'],
    ['are'],
    'there is/are에서는 뒤의 명사구 수를 확인합니다.\na book이 단수이므로 is를 씁니다.',
  ),
  gComplete(
    'b01b-c11',
    '책들이 있다.',
    ['There', 'are', 'books'],
    ['is'],
    'there is/are에서는 뒤의 명사구 수를 확인합니다.\nbooks가 복수이므로 are를 씁니다.',
  ),
  gComplete(
    'b01b-c12',
    '아기가 운다.',
    ['The', 'baby', 'cries'],
    ['cry'],
    'the baby가 하나입니다.\ncries입니다. cry가 아닙니다.',
  ),
  gComplete(
    'b01b-c13',
    '새가 난다.',
    ['The', 'bird', 'flies'],
    ['fly'],
    '주어 the bird가 하나입니다.\n그래서 flies입니다. fly가 아닙니다.',
  ),
  gComplete(
    'b01b-c14',
    '새들이 난다.',
    ['The', 'birds', 'fly'],
    ['flies'],
    '주어 the birds가 여럿입니다.\n그래서 fly입니다. flies가 아닙니다.',
  ),
  gComplete(
    'b01b-c15',
    '당신은 달린다.',
    ['You', 'run'],
    ['runs'],
    'you는 한 명 또는 여러 명을 가리킬 수 있지만 2인칭입니다.\n현재 일반동사에는 -s를 붙이지 않으므로 run을 씁니다.',
  ),
  gComplete(
    'b01b-c16',
    '그는 피곤했다.',
    ['He', 'was', 'tired'],
    ['were'],
    'he는 하나입니다.\nwas입니다. were가 아닙니다.',
  ),
  gComplete(
    'b01b-c17',
    '소파 위의 고양이는 잔다.',
    ['The', 'cat', 'on', 'the', 'sofa', 'sleeps'],
    ['sleep'],
    '주어의 중심어는 cat입니다.\non the sofa는 수식어구입니다. cat이 단수이므로 sleeps를 씁니다.',
  ),
  gComplete(
    'b01b-c18',
    '마당 안의 개들은 짖는다.',
    ['The', 'dogs', 'in', 'the', 'yard', 'bark'],
    ['barks'],
    '주어의 중심어는 dogs입니다.\nin the yard는 수식어구입니다. dogs가 복수이므로 bark를 씁니다.',
  ),
  gComplete(
    'b01b-c19',
    '펜이 하나 있다.',
    ['There', 'is', 'a', 'pen'],
    ['are'],
    'there is/are에서는 뒤의 명사구 수를 확인합니다.\na pen이 단수이므로 is를 씁니다.',
  ),
  gComplete(
    'b01b-c20',
    '펜들이 있다.',
    ['There', 'are', 'pens'],
    ['is'],
    'there is/are에서는 뒤의 명사구 수를 확인합니다.\npens가 복수이므로 are를 씁니다.',
  ),
];

