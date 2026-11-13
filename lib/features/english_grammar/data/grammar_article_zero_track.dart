import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 04 관사2 — 셀 수 있는 명사 · 세기 어려운 명사 · the · 관사 없음.
/// 위치: 관사1(B-ART) 다음, 명사 종류의 길(B-NOUN) 앞 · 그다음 FIVE(핵심문장 5가지) · 1형식(B-02).
/// 전치사구(PREP)·수량표현(QTY)은 관사2 아래 명사 가지에서 이어진다.
/// Word: 04_관사2_문법정리_개선버전2.docx

const grammarArticleZeroLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-ARTB-T',
    unitIndex: 4,
    kind: GrammarNodeKind.theory,
    titleKo: '04 관사2',
    subtitleKo: '셀 수 있는 명사 · 세기 어려운 명사 · the · 관사 없음',
    goalKo:
        '명사를 볼 때 먼저 “하나, 둘처럼 직접 셀 수 있는가?”를 생각합니다. '
        '셀 수 있는 하나는 a/an, 일반적인 여러 개는 복수형을 사용하고, '
        '직접 하나·둘로 세기 어려운 명사는 기본적인 뜻에서 보통 a/an이나 일반적인 복수형을 쓰지 않으며, '
        '셀 수 있든 없든 말하는 사람과 듣는 사람이 서로 어느 것인지 특정할 수 있으면 the를 쓸 수 있습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-ARTB-P',
    unitIndex: 4,
    kind: GrammarNodeKind.practice,
    titleKo: '04 연습문제',
    subtitleKo: '셀 수 있는 명사 · 세기 어려운 명사 · the · 관사 없음',
    goalKo: '실제 문장에서 a/an, the, 관사 없음을 고르는 연습입니다.',
  ),
];

const bartbGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '가산명사',
    definition:
        '하나, 둘처럼 개수를 직접 셀 수 있는 명사. 하나와 여럿을 구별합니다. 예: dog, pen, student.',
  ),
  GrammarGlossaryEntry(
    term: '불가산명사',
    definition:
        '지금 쓰인 뜻에서 하나, 둘처럼 직접 세기 어려운 명사입니다. 예: water, music, information.',
  ),
  GrammarGlossaryEntry(
    term: '무관사',
    definition:
        '명사 앞에 a/an/the 같은 관사를 붙이지 않는 것. 일반적인 복수 가산명사나 불가산명사에서 자주 보입니다.',
  ),
  GrammarGlossaryEntry(
    term: '특정하다',
    definition:
        '말하는 사람과 듣는 사람이 “어느 것인지” 서로 알아볼 수 있는 상태. 이때 the를 사용할 수 있습니다.',
  ),
];

const _articleOptions = <String>['a', 'an', 'the', '관사 없음'];

const bartbTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 관사1에서 한 걸음 더',
    paragraphs: [
      '앞에서 <<a>>/<<an>>은 “특정하지 않은 하나”, <<the>>는 “서로 어느 것인지 특정할 수 있는 것”이라고 배웠습니다.',
      '그런데 영어에서는 명사 앞에 관사(<<a>>, <<an>>, <<the>>)가 없는 경우도 자주 보입니다.',
      '<<Dogs bark.>>\n'
          '개는 보통 짖는다.\n'
          '→ 복수 가산명사를 관사 없이 사용하여 개라는 종류를 일반적으로 말합니다.',
      '<<Water is important.>>\n'
          '물은 중요하다.\n'
          '→ <<water>>는 이 뜻에서 직접 하나, 둘로 세기 어려워 일반적인 물을 말할 때 관사를 붙이지 않습니다.',
      '<<a>>/<<an>>과 단수·복수의 구별은 기본적으로 “이 명사를 직접 셀 수 있느냐”와 관련됩니다.',
      '한 줄 정리  <<a>>/<<an>>이나 복수형을 고르기 전에, 먼저 이 명사를 지금 뜻에서 직접 셀 수 있는지 판단합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bartb-t1',
        prompt: '관사를 고르기 전에 가장 먼저 생각할 질문으로 알맞은 것은?',
        sentence: '',
        options: [
          '이 문장이 과거 시제인가?',
          '이 명사를 하나, 둘로 셀 수 있는가?',
          '이 동사의 길이가 긴 편인가?',
          '이 명사에 형용사가 붙어 있는가?',
        ],
        correctIndex: 1,
        explanation:
            '관사를 정하기 전에 명사가 지금 뜻에서 직접 셀 수 있는지 살펴보면 a/an, 복수형, 무관사 선택이 쉬워집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 셀 수 있는 명사: 하나와 여럿이 보인다',
    paragraphs: [
      '<<dog>>, <<pen>>, <<book>>, <<student>>처럼 하나, 둘로 개수를 셀 수 있는 명사를 가산명사라고 합니다.',
      '<<a dog>>\n'
          '개 한 마리\n'
          '→ 특정하지 않은 하나',
      '<<the dog>>\n'
          '그 개\n'
          '→ 서로 어느 개인지 알 수 있음',
      '<<dogs>>\n'
          '개들 / 개라는 종류\n'
          '→ 여러 개를 일반적으로 말함',
      '가산명사는 하나와 여럿을 구별합니다. 여러 개를 나타낼 때는 보통 <<-s>>/<<-es>>를 쓰지만, 모든 복수형이 <<-s>>로 끝나는 것은 아닙니다. 지금은 기본 형태만 익히면 됩니다.',
      '중요  셀 수 있는 단수명사는 보통 혼자 쓰지 않습니다. <<a>>/<<an>>, <<the>>, <<my>>, <<this>> 같은 말이 앞에 필요합니다.',
      'I bought book.  (X)\n'
          '<<I bought a book.>>\n'
          '나는 책을 한 권 샀다.\n'
          '→ 특정하지 않은 책 한 권을 소개합니다.',
      '<<I bought the book.>>\n'
          '나는 그 책을 샀다.\n'
          '→ 말하는 사람과 듣는 사람이 서로 어떤 책인지 알 수 있는 상황입니다.',
      '한 줄 정리  가산명사는 하나와 여럿을 구별합니다. 셀 수 있는 단수명사는 보통 혼자 쓰지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bartb-t2',
        prompt: '다음 중 가산명사의 설명으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '가산명사는 단어 끝이 항상 -s로 끝나야만 하는 명사뿐이라고 본다',
          '하나, 둘처럼 개수를 셀 수 있고 단수와 복수를 구별하는 명사',
          '가산명사는 어떤 경우에도 관사를 절대 쓰지 않는 명사다',
          '사람을 가리키는 명사만 가산명사에 해당한다고 보는 설명',
        ],
        correctIndex: 1,
        explanation:
            '가산명사는 하나, 둘처럼 개수를 셀 수 있고 단수와 복수를 구별하는 명사입니다.',
      ),
      GrammarMcProblem(
        id: 'bartb-t3',
        prompt: '“I bought book.”이 기본 문장으로 어색한 가장 큰 이유는?',
        sentence: 'I bought book.',
        options: [
          'book이 명사가 아니라 동사로 쓰였기 때문에',
          '셀 수 있는 단수명사 book이 혼자 쓰였기 때문에',
          '주어 I 바로 뒤에는 정관사 the만 와야 하기 때문에',
          'bought를 과거형이 아닌 현재형으로 썼기 때문에',
        ],
        correctIndex: 1,
        explanation:
            'book은 셀 수 있는 단수명사이므로 보통 a/an, the, my 같은 말 없이 혼자 쓰지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 직접 하나, 둘로 세기 어려운 명사',
    paragraphs: [
      '<<water>>, <<music>>, <<bread>>, <<information>>처럼 그 뜻에서 바로 “하나, 둘”이라고 세기 어려운 명사를 불가산명사라고 합니다.',
      '한국어에서 세는 방식과 영어에서 세는 방식은 항상 같지는 않습니다. 예를 들어 한국어에서는 “빵 하나”라고 쉽게 말하지만, 영어에서는 <<bread>> 자체를 <<one bread>>, <<two breads>>처럼 세기보다 <<a piece of bread>>, <<a slice of bread>>처럼 단위를 붙여 말하는 것이 기본입니다.',
      '세기 어려운 명사에는 여러 종류가 있지만, 지금은 종류 이름을 외우지 않습니다. 문법의 흐름에 집중해서 “지금 뜻에서 직접 하나, 둘로 셀 수 있는가?”만 판단하면 충분합니다.',
      '<<Water is important.>>\n'
          '물은 중요하다.\n'
          '<<I like music.>>\n'
          '나는 음악을 좋아한다.\n'
          '<<I need information.>>\n'
          '나는 정보가 필요하다.',
      '이런 명사는 기본적인 뜻에서는 보통 <<a>>/<<an>>이나 일반적인 복수형을 쓰지 않습니다. 필요하면 <<a glass of water>>(물 한 잔), <<a bottle of water>>(물 한 병)처럼 단위를 붙여 셀 수 있습니다.',
      '한 줄 정리  불가산명사는 “절대 셀 수 없는 단어”가 아니라, 그 뜻에서 직접 하나·둘로 세기 어려운 명사입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bartb-t4',
        prompt: '불가산명사를 가장 쉽게 판단하는 방법은?',
        sentence: '',
        options: [
          '적힌 단어의 길이가 긴지 짧은지만 보고 판단한다',
          '그 단어의 뜻이 어렵게 느껴지는지만 먼저 본다',
          '지금 뜻에서 하나, 둘로 직접 세기 쉬운지 본다',
          '명사 첫 글자가 모음인지 자음인지부터 보고 판단한다',
        ],
        correctIndex: 2,
        explanation:
            '세부 명사 종류를 외우기보다 “지금 뜻에서 하나, 둘로 바로 셀 수 있는가?”를 먼저 생각합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. the는 셀 수 있든 없든 쓸 수 있다',
    paragraphs: [
      '<<a>>/<<an>>이나 단수·복수의 구별은 “셀 수 있느냐”와 관련이 있습니다. 하지만 <<the>>의 기준은 다릅니다.',
      '말하는 사람과 듣는 사람이 서로 어느 것을 가리키는지 알 수 있다면, 가산명사와 불가산명사 모두에 <<the>>를 사용할 수 있습니다.',
      '<<I need the dog.>>\n'
          '나는 그 개가 필요하다.\n'
          '→ 앞에서 함께 이야기했던 개처럼, 둘 다 어떤 개인지 알고 있는 상황입니다.',
      '<<The water in this bottle is cold.>>\n'
          '이 병에 든 물은 차갑다.\n'
          '→ <<in this bottle>>이 어느 물인지 범위를 특정해 줍니다.',
      '<<The music in this movie is beautiful.>>\n'
          '이 영화의 음악은 아름답다.\n'
          '→ <<in this movie>>가 어느 음악인지 특정해 줍니다.',
      '<<the dog>> / <<the dogs>> / <<the water>>처럼 셀 수 있는지 여부와 관계없이, 서로 어느 것인지 특정할 수 있으면 <<the>>를 쓸 수 있습니다.',
      '한 줄 정리  <<the>>의 질문은 하나다: “말하는 사람과 듣는 사람이 서로 어느 것인지 알 수 있는가?”',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bartb-t5',
        prompt: 'the를 사용할 수 있는 조건으로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '셀 수 있는 명사일 때만',
          '셀 수 없는 명사일 때만',
          '서로 어느 것인지 알 수 있을 때',
          '여러 개일 때만 쓸 수 있을 때',
        ],
        correctIndex: 2,
        explanation:
            'the는 가산·불가산보다 “말하는 사람과 듣는 사람이 서로 어느 것인지 특정할 수 있는가?”가 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 관사가 없을 때',
    paragraphs: [
      '이번 단원에서는 관사가 없는 대표적인 경우를 두 가지 그림으로만 익힙니다.',
      '셀 수 있는 명사를 여러 개로 두고 종류를 일반적으로 말할 때: <<Dogs bark.>> / <<Cats sleep.>>',
      '직접 세기 어려운 명사를 일반적으로 말할 때: <<Water is important.>> / <<I like music.>>',
      '<<Tom>>처럼 사람의 이름은 보통 관사를 붙이지 않습니다. 지금은 “이름은 보통 그대로 쓴다” 정도만 기억하면 충분합니다.',
      '<<Tom is a student.>>\n'
          '톰은 학생이다.\n'
          '→ <<Tom>>은 이름이라 보통 관사가 없고, <<student>>는 셀 수 있는 단수라 <<a student>>를 씁니다.',
      '한 줄 정리  일반적으로 말할 때, 복수 가산명사와 불가산명사는 관사 없이 쓰는 경우가 많습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bartb-t6',
        prompt: 'Dogs bark.에서 관사가 없는 이유로 가장 알맞은 것은?',
        sentence: 'Dogs bark.',
        options: [
          'dog가 불가산이라서',
          '개라는 종류를 일반적으로 복수로 말해서',
          'dogs 앞에는 관사를 절대 못 써서',
          'bark가 동사라서',
        ],
        correctIndex: 1,
        explanation:
            'Dogs는 가산명사의 복수형이며 개라는 종류를 일반적으로 말하므로 관사를 쓰지 않았습니다.',
      ),
      GrammarMcProblem(
        id: 'bartb-t7',
        prompt: 'Water is cold.와 The water is cold.의 차이로 알맞은 것은?',
        sentence: 'Water is cold. / The water is cold.',
        options: [
          '둘은 완전히 같은 뜻이다',
          '앞은 물을 일반적으로, 뒤는 특정한 그 물을 말한다',
          '앞은 복수, 뒤는 단수다',
          'the가 붙으면 water가 가산명사가 된다',
        ],
        correctIndex: 1,
        explanation:
            'Water는 물을 일반적으로 말하고, the water는 문맥에서 특정할 수 있는 그 물을 말합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 같은 원리로 읽는 몇 가지 장면',
    paragraphs: [
      '관사를 고를 때도 앞에서 본 두 질문을 그대로 씁니다. 이 명사를 지금 뜻에서 셀 수 있는가, 말하는 사람과 듣는 사람이 서로 어느 것인지 특정할 수 있는가.',
      '<<the>> + 형용사는 그 성질을 가진 사람들 전체를 하나의 무리를 특정해 가리킬 때 자주 씁니다. <<The poor need help.>> / <<The rich are not always happy.>> 형용사 뒤에 명사가 없어도, “그 부류의 사람들”이라는 특정한 집단으로 묶어 읽는 경우가 많습니다.',
      '악기 이름 앞에는 흔히 <<the>>를 붙입니다. <<She plays the piano.>> / <<He plays the guitar.>> 지금 눈앞의 그 한 대만을 가리킨다기보다, 그 악기라는 종류를 관습적으로 특정해 말하는 쓰임입니다.',
      '학교에 가는 말도 같은 질문으로 가릅니다. <<go to school>>은 학생이 수업을 받으러 가는 것처럼, 장소의 기능·목적으로 일반적으로 말할 때 관사 없이 쓰는 경우가 많습니다. <<go to the school>>은 그 학교 건물이나 장소를 특정할 때 자연스럽습니다. “학교라는 제도”인지, “그 건물”인지가 관사를 가릅니다.',
      '한 줄 정리 : 새 공식을 외우기보다, 무엇을 일반적으로 말하는지와 무엇을 특정하는지를 먼저 묻습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bartb-t8',
        prompt: 'the + 형용사의 읽기로 알맞은 것은?',
        sentence: 'The poor need help.',
        options: [
          'poor가 불가산 물질이라서 the를 붙인다',
          '그 성질을 가진 사람들 전체를 하나의 무리로 묶어 특정한다',
          '형용사 앞에는 언제나 the만 쓴다',
          'poor가 고유명사라서 the를 붙인다',
        ],
        correctIndex: 1,
        explanation: 'the poor는 “가난한 사람들”이라는 부류를 묶어 특정해 가리키는 쓰임입니다.',
      ),
      GrammarMcProblem(
        id: 'bartb-t9',
        prompt: '악기와 학교 표현으로 알맞은 것은?',
        sentence: 'She plays ___ piano. / Students go to ___ school.',
        options: [
          'the / (관사 없음) — 악기 종류는 the, 기능으로서의 등교는 관사 없이 자주 쓴다',
          'a / the — 악기는 언제나 a, 학교는 언제나 the이다',
          '(관사 없음) / the — 악기 앞은 관사를 쓰지 않는다',
          'the / the — 두 자리 모두 항상 the만 가능하다',
        ],
        correctIndex: 0,
        explanation: 'play the piano처럼 악기 종류는 the를 자주 쓰고, go to school은 등교라는 기능·목적을 일반적으로 말할 때 관사 없이 쓰는 경우가 많습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 읽는 순서: 세 단계만',
    paragraphs: [
      '1단계\n'
          '이 명사를 지금 뜻에서 직접 하나, 둘로 셀 수 있는가?',
      '2단계\n'
          '말하는 사람과 듣는 사람이 서로 어느 것인지 특정할 수 있는가? → 그렇다면 <<the>>',
      '3단계\n'
          '특정하지 않았다면: 셀 수 있는 하나 → <<a>>/<<an>> / 셀 수 있는 여러 개 → 복수형·관사 없음 / 세기 어려운 명사 → 관사 없음',
      '한 줄 정리  셀 수 있나? → 서로 특정할 수 있나? → <<a>>/<<an>> · <<the>> · 복수형 · 관사 없음 중에서 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'bartb-ox1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '같은 단어도 상황과 뜻에 따라 가산·불가산 쓰임이 달라질 수 있다.',
        correctIsO: true,
        explanation:
            '가산·불가산은 단어에 영원히 고정된 딱지가 아닙니다. 뜻과 상황에 따라 달라질 수 있으며, 이 단원에서는 가장 기본적인 쓰임만 익힙니다.',
      ),
    ],
  ),
];

final bartbPracticeBank = <GrammarPracticeItem>[
  gInterpret(
    'bartb-p1',
    'I need ___ pen.',
    _articleOptions,
    0,
    'pen → 셀 수 있음 → 하나 → 특정하지 않음 → a pen',
    prompt: '알맞은 관사는?',
    koreanGloss: '특정하지 않은 펜 하나',
  ),
  gInterpret(
    'bartb-p2',
    'Please close ___ door.',
    _articleOptions,
    2,
    'door → 셀 수 있음 → 서로 어떤 문인지 특정 가능 → the door',
    prompt: '알맞은 관사는?',
    koreanGloss: '지금 서로 알고 있는 그 문',
  ),
  gInterpret(
    'bartb-p3',
    '___ dogs bark.',
    _articleOptions,
    3,
    'dogs → 셀 수 있는 복수 → 개라는 종류를 일반적으로 말함 → 관사 없음',
    prompt: '알맞은 관사는?',
    koreanGloss: '개라는 종류를 일반적으로 말함',
  ),
  gInterpret(
    'bartb-p4',
    'I drink ___ water every day.',
    _articleOptions,
    3,
    'water → 이 뜻에서 직접 세기 어려움 → 물을 일반적으로 말함 → 관사 없음',
    prompt: '알맞은 관사는?',
    koreanGloss: '물을 일반적으로 말함',
  ),
  gInterpret(
    'bartb-p5',
    '___ water in this bottle is cold.',
    _articleOptions,
    2,
    'in this bottle이 어느 물인지 특정해 줌 → the water',
    prompt: '알맞은 관사는?',
    koreanGloss: '이 병에 든 특정한 물',
  ),
  gInterpret(
    'bartb-p6',
    'She is ___ teacher.',
    _articleOptions,
    0,
    'teacher → 셀 수 있는 단수 → 직업 하나를 말함 → a teacher',
    prompt: '알맞은 관사는?',
    koreanGloss: '직업을 나타내는 셀 수 있는 단수명사',
  ),
  gInterpret(
    'bartb-p7',
    'I bought ___ apple.',
    _articleOptions,
    1,
    'apple → 셀 수 있는 단수 + 모음 소리 → an apple',
    prompt: '알맞은 관사는?',
    koreanGloss: '특정하지 않은 사과 하나',
  ),
  gInterpret(
    'bartb-p8',
    'I bought an apple. ___ apple is red.',
    _articleOptions,
    2,
    '앞 문장에서 소개한 apple을 다시 말하므로 서로 특정 가능 → the apple',
    prompt: '알맞은 관사는?',
    koreanGloss: '앞에서 산 바로 그 사과',
  ),
  gInterpret(
    'bartb-p9',
    'I like ___ music.',
    _articleOptions,
    3,
    'music → 직접 세기 어려운 명사 → 음악을 일반적으로 말함 → 관사 없음',
    prompt: '알맞은 관사는?',
    koreanGloss: '음악을 일반적으로 말함',
  ),
  gInterpret(
    'bartb-p10',
    '___ music in this movie is beautiful.',
    _articleOptions,
    2,
    'in this movie가 어느 음악인지 특정해 줌 → the music',
    prompt: '알맞은 관사는?',
    koreanGloss: '이 영화의 특정한 음악',
  ),
  gInterpret(
    'bartb-p11',
    'Tom is ___ student.',
    _articleOptions,
    0,
    'student → 셀 수 있는 단수 → a student. Tom은 이름이므로 보통 관사를 쓰지 않습니다.',
    prompt: '알맞은 관사는?',
    koreanGloss: 'student는 셀 수 있는 단수명사',
  ),
  gInterpret(
    'bartb-p12',
    'I need ___ information.',
    _articleOptions,
    3,
    'information → 기본 의미에서 직접 하나, 둘로 세기 어려움 → 관사 없음',
    prompt: '알맞은 관사는?',
    koreanGloss: '정보를 일반적으로 말함',
  ),
  gInterpret(
    'bartb-p13',
    '___ information you sent me was helpful.',
    _articleOptions,
    2,
    'you sent me가 어떤 information인지 특정해 줌 → the information',
    prompt: '알맞은 관사는?',
    koreanGloss: '네가 보낸 그 정보',
  ),
  gInterpret(
    'bartb-p14a',
    'I bought ___ book. The book is new.',
    _articleOptions,
    0,
    '처음에는 특정하지 않은 책 한 권 → a book. 다음에는 앞에서 산 그 책을 다시 가리킴 → the book.',
    prompt: '알맞은 관사는? (첫째 빈칸)',
    koreanGloss: '처음에는 특정하지 않은 책 한 권, 다음에는 그 책을 다시 가리킴',
  ),
  gInterpret(
    'bartb-p14b',
    'I bought a book. ___ book is new.',
    _articleOptions,
    2,
    '처음에는 특정하지 않은 책 한 권 → a book. 다음에는 앞에서 산 그 책을 다시 가리킴 → the book.',
    prompt: '알맞은 관사는? (둘째 빈칸)',
    koreanGloss: '처음에는 특정하지 않은 책 한 권, 다음에는 그 책을 다시 가리킴',
  ),
];
