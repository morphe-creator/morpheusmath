import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 05 명사 종류의 길 — 관사2 아래 칠지도 가지 · 명사의 여러 종류를 관사와 연결하기
/// 위치: 맵에서 관사2(B-ARTB) 아래 가지 (branchFromUnitIndex: 4). 오른쪽으로 전치사구(PREP)·수량표현(QTY)이 이어진다.
/// Word: 명사_종류의_길_개정본.docx

const grammarNounKindsLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-NOUN-T',
    unitIndex: 5,
    kind: GrammarNodeKind.theory,
    titleKo: '05 명사 종류의 길',
    subtitleKo: '관사2 아래 가지 · 명사의 여러 종류를 관사와 연결하기',
    goalKo:
        '명사의 여러 종류를 외우는 것이 아니라, 각 명사가 어떤 특징을 가진지 가볍게 알아봅니다. '
        '보통·추상·물질·복합·집합·고유명사의 기본 모습을 보고, 관사2의 “셀 수 있나 / 특정할 수 있나”와 연결합니다. '
        '명사의 종류가 서로 겹칠 수 있음을 이해하고, 최종 관사 선택은 다시 가산성·특정성으로 판단합니다.',
    branchFromUnitIndex: 4,
  ),
  GrammarLevel(
    id: 'E-GR-B-NOUN-P',
    unitIndex: 5,
    kind: GrammarNodeKind.practice,
    titleKo: '05 연습문제',
    subtitleKo: '관사2 아래 가지 · 명사의 여러 종류를 관사와 연결하기',
    goalKo: '중등단어장의 명사로 종류·셀 수 있는지·관사를 연결해 고르는 연습입니다.',
    branchFromUnitIndex: 4,
  ),
];

const bnounGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '보통명사',
    definition: '보통명사 = 공통된 이름. 이번에는 직접 셀 수 있는 기본 예를 중심으로 봅니다.',
  ),
  GrammarGlossaryEntry(
    term: '추상명사',
    definition:
        '추상명사 = 기본 의미에서는 직접 세기 어려운 경우가 많습니다. 일반적인 개념은 무관사, 특정되면 the가 가능합니다.',
  ),
  GrammarGlossaryEntry(
    term: '물질명사',
    definition: '물질명사 = 물질 자체는 직접 세기 어려운 경우가 많습니다. 단위로 세고, 특정되면 the를 쓸 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: '복합명사',
    definition: '복합명사 = 여러 말이 합쳐진 하나의 이름. 셀 수 있는지는 다시 따로 판단합니다.',
  ),
  GrammarGlossaryEntry(
    term: '집합명사',
    definition: '집합명사 = 여러 대상을 한 무리로 부르는 이름. 무리 자체는 하나·둘로 셀 수 있는 경우가 많습니다.',
  ),
  GrammarGlossaryEntry(
    term: '고유명사',
    definition: '고유명사 = 특정 대상의 이름. 기본은 무관사·대문자입니다.',
  ),
];

const _nounKindOptions = <String>[
  '보통명사',
  '추상명사',
  '물질명사',
  '복합명사',
  '집합명사',
  '고유명사',
];

const _articleOptions = <String>['a', 'an', 'the', '관사 없음'];

const _oxOptions = <String>['O', 'X'];

const bnounTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '0. 관사2에서 뻗어 나온 길',
    paragraphs: [
      '앞에서 관사2는 세 가지 질문으로 관사를 골랐습니다.',
      '① 지금 쓰인 뜻에서 직접 하나·둘로 셀 수 있는가?',
      '② 말하는 사람과 듣는 사람이 서로 어느 것인지 특정할 수 있는가?',
      '③ 그다음 <<a>>/<<an>> · <<the>> · 복수형 · 관사 없음 중에서 고릅니다.',
      '이번 길은 이 질문에 “명사의 종류”라는 힌트를 하나 더 얹습니다. 보통명사, 추상명사, 물질명사, 복합명사, 집합명사, 고유명사가 무엇을 가리키는지 알아두면 셀 수 있는지 판단하기가 조금 쉬워집니다.',
      '주의  명사의 종류는 서로 완전히 따로 떨어진 상자가 아닙니다. 예를 들어 <<classroom>>은 보통명사이면서 복합명사로 볼 수 있습니다. 이번 곁길에서는 이름 자체를 외우기보다 “어떤 특징을 가진 명사인가?”를 살펴봅니다.',
      '한 줄 정리 : 명사의 종류는 힌트이고, 관사의 마지막 결정은 여전히 “셀 수 있는가 / 특정할 수 있는가”입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bnoun-a1',
        prompt: '명사의 종류를 알아보는 가장 중요한 이유는?',
        sentence: '',
        options: [
          '명사 종류 이름을 하나도 빠뜨리지 않고 모조리 외우기 위해',
          '관사와 셀 수 있는 방식을 판단하는 데 도움을 받기 위해',
          '모든 명사의 복수 형태를 종류와 상관없이 외우기 위해',
          '이 단원에서 문장 동사의 시제를 찾아내기 위해',
        ],
        correctIndex: 1,
        explanation: '명사 종류는 관사를 정하는 절대 공식이 아니라, 셀 수 있는지와 특정 가능한지를 판단하는 힌트입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '1. 보통명사',
    paragraphs: [
      '사람·동물·사물·장소 등을 그 종류의 공통된 이름으로 부르는 명사입니다. <<student>>, <<dog>>, <<book>>, <<city>>처럼 우리가 일상에서 가장 자주 만나는 명사가 여기에 많이 들어갑니다.',
      '이번에는 그중에서도 직접 하나·둘로 셀 수 있는 보통명사를 중심으로 봅니다.',
      '<<a student>> / <<two students>> / <<the student>>\n'
          '한 학생 / 학생 두 명 / 그 학생\n'
          '<<student>>는 보통명사이고, 이 뜻에서는 직접 셀 수 있습니다.',
      '<<a book>> / <<books>> / <<the book>>\n'
          '책 한 권 / 책들 / 그 책',
      '보통명사라고 해서 관사가 자동으로 정해지는 것은 아닙니다. 다시 하나인지, 여러 개인지, 특정됐는지를 봅니다.',
      '한 줄 정리 : 보통명사 = 공통된 이름. 이번에는 직접 셀 수 있는 기본 예를 중심으로 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'bnoun-a2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '복합명사도 단어마다 셀 수 있는 방식을 따로 확인해야 한다.',
        correctIsO: true,
        explanation: 'classroom과 homework처럼 둘 다 복합명사여도 셀 수 있는 방식이 다를 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 추상명사',
    paragraphs: [
      '손으로 잡기 어려운 성질·감정·상태·생각의 이름입니다. <<freedom>>, <<honesty>>, <<courage>>, <<patience>>처럼 눈앞의 물건 하나를 세듯 직접 세기 어려운 경우가 많습니다.',
      '기본적인 개념 자체를 말할 때는 관사 없이 쓰는 경우가 많고, 어떤 하나의 구체적인 상황으로 범위가 좁아지면 <<the>>가 올 수 있습니다.',
      '<<Courage is important.>>\n'
          '용기는 중요하다.\n'
          '<<courage>>라는 개념을 일반적으로 말하므로 관사 없이 씁니다.',
      '<<The courage that he showed was impressive.>>\n'
          '그가 보여 준 그 용기는 인상적이었다.\n'
          '<<that he showed>>는 앞의 <<courage>>를 뒤에서 설명해 주는 수식어구(관계절)입니다. 그냥 “용기 일반”이 아니라 “그가 보여 준 용기”로 범위가 좁아져 <<the courage>>가 됩니다. 관계절은 뒤 단원에서 자세히 배웁니다.',
      '한 줄 정리 : 추상명사 = 기본 의미에서는 직접 세기 어려운 경우가 많습니다. 일반적인 개념은 무관사, 특정되면 the가 가능합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bnoun-a3',
        prompt: '추상명사 courage에 the가 붙을 수 있는 경우로 가장 알맞은 것은?',
        sentence: '',
        options: [
          '용기 일반을 말할 때도 항상 붙는다',
          '용기라는 말에는 어떤 경우에도 붙지 않는다',
          '어느 용기인지 문맥에서 특정할 수 있을 때',
          '용기를 복수형으로 쓸 때만 붙는다',
        ],
        correctIndex: 2,
        explanation:
            'The courage that he showed처럼 뒤의 수식어구가 어느 용기인지 범위를 좁혀 주면 the가 가능합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 물질명사',
    paragraphs: [
      '물·우유·쌀·빵처럼 물질 자체를 가리키는 이름입니다. 관사2에서 본 “직접 하나·둘로 세기 어려운 명사”의 대표적인 예입니다.',
      '<<Water is important.>>\n'
          '물은 중요하다.\n'
          '물이라는 물질을 일반적으로 말하므로 무관사입니다.',
      '<<The water in this bottle is cold.>>\n'
          '이 병 안의 물은 차갑다.\n'
          '<<in this bottle>>이 어느 물인지 알려 주므로 <<the water>>가 됩니다.',
      '한국어와 영어는 사물을 세는 방식이 항상 같지는 않습니다. 영어에서는 <<water>>나 <<bread>> 자체를 바로 하나·둘로 세기보다 <<a glass of water>>, <<a bottle of water>>, <<a slice of bread>>처럼 그릇이나 단위를 붙여 세는 경우가 많습니다. 이 차이는 규칙을 외우기보다 “언어마다 세는 방식이 다를 수 있다” 정도로 이해하면 충분합니다.',
      '한 줄 정리 : 물질명사 = 물질 자체는 직접 세기 어려운 경우가 많습니다. 단위로 세고, 특정되면 the를 쓸 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'bnoun-a4',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence:
            '한국어에서 “빵 하나”라고 말할 수 있으므로 영어도 bread 자체를 항상 one bread, two breads처럼 세면 된다.',
        correctIsO: false,
        explanation:
            '한국어와 영어의 세는 방식은 항상 같지 않습니다. 영어에서는 bread를 기본 뜻에서 직접 세기보다 a slice of bread처럼 단위를 붙이는 경우가 많습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 복합명사',
    paragraphs: [
      '둘 이상의 말이 합쳐져 하나의 명사 역할을 하는 것입니다. <<classroom>>, <<notebook>>, <<firefighter>>, <<toothpaste>>, <<homework>>처럼 생김새가 여러 말의 결합에서 온 명사입니다.',
      '중요한 점은 “복합명사”라는 사실만으로 관사가 결정되지 않는다는 것입니다.',
      '<<a classroom>> / <<two classrooms>>\n'
          '교실 하나 / 교실 두 개\n'
          '<<classroom>>은 복합명사이지만 직접 셀 수 있습니다.',
      '<<homework>>\n'
          '숙제\n'
          '<<homework>>도 복합명사이지만 기본적인 뜻에서는 직접 하나·둘로 세기 어렵습니다.',
      '비교  <<classroom>>과 <<homework>>는 둘 다 복합명사입니다. 그러나 <<classroom>>은 셀 수 있고, <<homework>>는 기본 뜻에서 직접 세기 어렵습니다. 따라서 “복합명사 = 가산명사”처럼 외우면 안 됩니다.',
      '한 줄 정리 : 복합명사 = 여러 말이 합쳐진 하나의 이름. 셀 수 있는지는 다시 따로 판단합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bnoun-a5',
        prompt: '집합명사 team에 대한 설명으로 알맞은 것은?',
        sentence: '',
        options: [
          '무리를 한 단위로 세는 가산명사이다',
          '사람이 모여도 셀 수 없는 불가산이다',
          '특정 팀만 가리키는 고유명사이다',
          '관사를 붙이지 못하는 명사이다',
        ],
        correctIndex: 0,
        explanation:
            'team은 여러 사람을 한 무리로 부르는 집합명사이며 a team, two teams처럼 무리 자체를 셀 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'bnoun-b1',
        prompt: 'courage에 가장 가까운 명사 종류는?',
        sentence: 'courage',
        options: ['보통명사', '추상명사', '물질명사', '고유명사'],
        correctIndex: 1,
        explanation: 'courage는 성질·상태와 관련된 이름으로, 기본 의미에서는 직접 세기 어려운 경우가 많습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 집합명사',
    paragraphs: [
      '여러 사람이나 대상을 하나의 무리로 묶어 부르는 이름입니다. <<family>>, <<team>>, <<group>>, <<audience>>처럼 “여럿을 한 이름으로” 부르는 말입니다.',
      '무리 자체는 하나의 단위로 셀 수 있는 경우가 많습니다.',
      '<<a team>> / <<two teams>>\n'
          '한 팀 / 두 팀\n'
          '여러 사람이 모여 있지만 <<team>>이라는 무리 자체는 하나, 둘로 셀 수 있습니다.',
      '<<The audience was quiet.>>\n'
          '그 관객들은 조용했다.\n'
          '<<audience>>는 여러 사람을 한 무리로 부르는 집합명사입니다. 구성원 각각을 강조하는 더 깊은 수일치 문제는 나중에 다룹니다.',
      '한 줄 정리 : 집합명사 = 여러 대상을 한 무리로 부르는 이름. 무리 자체는 하나·둘로 셀 수 있는 경우가 많습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bnoun-b2',
        prompt: 'water에 가장 가까운 명사 종류는?',
        sentence: 'water',
        options: ['집합명사', '물질명사', '고유명사', '보통명사'],
        correctIndex: 1,
        explanation: 'water는 물질 자체의 이름으로, 기본 의미에서는 직접 하나·둘로 세기 어렵습니다.',
      ),
      GrammarMcProblem(
        id: 'bnoun-b3',
        prompt: 'team에 가장 가까운 명사 종류는?',
        sentence: 'team',
        options: ['집합명사', '추상명사', '물질명사', '고유명사'],
        correctIndex: 0,
        explanation: 'team은 여러 사람을 하나의 무리로 부르는 이름입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 고유명사',
    paragraphs: [
      '사람·나라·도시·요일처럼 특정 대상에 붙인 고유한 이름입니다. <<Tom>>, <<Korea>>, <<Seoul>>, <<Monday>>가 대표적입니다. 보통 첫 글자를 대문자로 씁니다.',
      '이름 자체는 이미 대상을 가리키므로 보통 관사를 붙이지 않습니다.',
      '<<Tom is a student.>>\n'
          '톰은 학생이다.\n'
          '<<Tom>>은 이름이므로 보통 관사가 없고, <<student>>는 셀 수 있는 단수 보통명사이므로 <<a student>>가 됩니다.',
      '<<the United States>>처럼 <<the>>가 붙는 이름도 있지만, 지금은 예외를 모으지 않습니다. “이름은 보통 그대로 쓴다” 정도만 기억하면 충분합니다.',
      '한 줄 정리 : 고유명사 = 특정 대상의 이름. 기본은 무관사·대문자입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bnoun-b4',
        prompt: 'Seoul에 가장 가까운 명사 종류는?',
        sentence: 'Seoul',
        options: ['복합명사', '물질명사', '고유명사', '집합명사'],
        correctIndex: 2,
        explanation: 'Seoul은 특정 도시의 고유한 이름입니다.',
      ),
      GrammarMcProblem(
        id: 'bnoun-b5',
        prompt: 'toothpaste에 가장 눈에 띄는 특징은?',
        sentence: 'toothpaste',
        options: ['복합명사', '고유명사', '집합명사', '추상명사'],
        correctIndex: 0,
        explanation: 'tooth + paste처럼 둘 이상의 말이 합쳐져 하나의 명사 역할을 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 읽는 순서 · 명사의 종류를 힌트로 쓰기',
    paragraphs: [
      '명사의 종류를 먼저 가볍게 살펴보되, 마지막 판단은 다시 관사2의 질문으로 돌아옵니다.',
      '1단계\n'
          '이 단어는 어떤 특징을 가진 명사인가?',
      '2단계\n'
          '지금 쓰인 뜻에서 직접 하나·둘로 셀 수 있는가?',
      '3단계\n'
          '말하는 사람과 듣는 사람이 서로 어느 것인지 특정할 수 있는가?',
      '4단계\n'
          '<<a>>/<<an>> · <<the>> · 복수형 · 관사 없음 중에서 고릅니다.',
      '한 줄 정리 : 종류는 힌트입니다. 관사의 최종 결정은 “셀 수 있는가 / 특정할 수 있는가”로 돌아옵니다.',
      '한눈에 비교하기',
      '단어 · 눈에 띄는 특징 · 셀 수 있나? · 기본 모습',
      '<<student>> · 보통명사 · 직접 셀 수 있음 · <<a student>>',
      '<<courage>> · 추상명사 · 기본 의미에서는 직접 세기 어려움 · <<Courage is important.>>',
      '<<water>> · 물질명사 · 직접 세기 어려움 · <<Water is important.>>',
      '<<classroom>> · 보통명사 + 복합명사 · 직접 셀 수 있음 · <<a classroom>>',
      '<<homework>> · 복합명사 · 기본 의미에서는 직접 세기 어려움 · <<I have homework.>>',
      '<<team>> · 집합명사 · 무리 자체를 셀 수 있음 · <<a team>>',
      '<<Korea>> · 고유명사 · 이름 · <<Korea>>',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bnoun-b6',
        prompt: 'classroom과 homework의 공통점과 차이로 알맞은 것은?',
        sentence: 'classroom / homework',
        options: [
          '둘 다 복합명사이고 둘 다 가산이다',
          '복합명사이지만 classroom만 셀 수 있다',
          'homework만 복합명사이다',
          'classroom은 고유명사이다',
        ],
        correctIndex: 1,
        explanation:
            '두 단어 모두 복합명사이지만 classroom은 직접 셀 수 있고 homework는 기본 뜻에서 직접 세기 어렵습니다.',
      ),
    ],
  ),
];

final bnounPracticeBank = <GrammarPracticeItem>[
  gInterpret(
    'bnoun-p1',
    'student',
    _nounKindOptions,
    0,
    '종류 보통명사 → 셀 수 있나 직접 셀 수 있음 → 특정 안 됨 → a student. 예: A student asked a careful question.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '학생',
  ),
  gInterpret(
    'bnoun-p2',
    'book',
    _nounKindOptions,
    0,
    '종류 보통명사 → 셀 수 있나 직접 셀 수 있음 → 특정 안 됨 → a book. 예: She borrowed a book from the library.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '책',
  ),
  gInterpret(
    'bnoun-p3',
    'courage',
    _nounKindOptions,
    1,
    '종류 추상명사 → 셀 수 있나 기본 의미에서는 직접 세기 어려움 → 일반 개념 → 관사 없음. 예: Courage is quiet when nobody is watching.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '용기',
  ),
  gInterpret(
    'bnoun-p4',
    'freedom',
    _nounKindOptions,
    1,
    '종류 추상명사 → 셀 수 있나 기본 의미에서는 직접 세기 어려움 → 일반 개념 → 관사 없음. 예: Freedom is more than a loud slogan.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '자유',
  ),
  gInterpret(
    'bnoun-p5',
    'water',
    _nounKindOptions,
    2,
    '종류 물질명사 → 셀 수 있나 직접 세기 어려움 → 일반 → 관사 없음. 예: Water boiled over the small pot.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '물',
  ),
  gInterpret(
    'bnoun-p6',
    'bread',
    _nounKindOptions,
    2,
    '종류 물질명사 → 셀 수 있나 기본 뜻에서 직접 세기보다 a slice of bread처럼 단위로 셈 → 일반 → 관사 없음. 예: Bread smells sweet in the morning bakery.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '빵',
  ),
  gInterpret(
    'bnoun-p7',
    'classroom',
    _nounKindOptions,
    3,
    '종류 복합명사(보통명사와도 겹침) → 셀 수 있나 직접 셀 수 있음 → a classroom. 예: The classroom grew quiet before the quiz.',
    prompt: '이 단어에 가장 눈에 띄는 명사 종류는?',
    koreanGloss: '교실',
  ),
  gInterpret(
    'bnoun-p8',
    'homework',
    _nounKindOptions,
    3,
    '종류 복합명사 → 셀 수 있나 기본 뜻에서 직접 세기 어려움 → 관사 없음. 예: Homework followed us even on the trip.',
    prompt: '이 단어에 가장 눈에 띄는 명사 종류는?',
    koreanGloss: '숙제',
  ),
  gInterpret(
    'bnoun-p9',
    'toothpaste',
    _nounKindOptions,
    3,
    '종류 복합명사(tooth + paste) → 셀 수 있는지는 따로 판단. 예: Toothpaste was missing from the bathroom shelf.',
    prompt: '이 단어에 가장 눈에 띄는 명사 종류는?',
    koreanGloss: '치약',
  ),
  gInterpret(
    'bnoun-p10',
    'team',
    _nounKindOptions,
    4,
    '종류 집합명사 → 셀 수 있나 무리 자체를 셀 수 있음 → a team. 예: The team is practicing in the gym.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '팀',
  ),
  gInterpret(
    'bnoun-p11',
    'family',
    _nounKindOptions,
    4,
    '종류 집합명사 → 셀 수 있나 무리 자체를 셀 수 있는 경우가 많음. 예: My family eats dinner at the same table.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '가족',
  ),
  gInterpret(
    'bnoun-p12',
    'Korea',
    _nounKindOptions,
    5,
    '종류 고유명사 → 이름 → 기본 무관사·대문자. 예: Korea has four clear seasons.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '한국',
  ),
  gInterpret(
    'bnoun-p13',
    'Seoul',
    _nounKindOptions,
    5,
    '종류 고유명사 → 이름 → 기본 무관사·대문자. 예: Seoul lights up along the river at night.',
    prompt: '이 단어에 가장 가까운 명사 종류는?',
    koreanGloss: '서울',
  ),
  gInterpret(
    'bnoun-p14',
    'classroom',
    _oxOptions,
    0,
    '종류 복합명사(+보통명사) → 셀 수 있나 직접 셀 수 있음 → a classroom / two classrooms.',
    prompt: '이 뜻에서 classroom을 직접 하나·둘로 셀 수 있는가?',
    koreanGloss: '교실',
  ),
  gInterpret(
    'bnoun-p15',
    'homework',
    _oxOptions,
    1,
    '종류 복합명사 → 셀 수 있나 기본 뜻에서 직접 세기 어려움. classroom과 달리 복합명사라는 이름만으로 가산이 정해지지 않는다.',
    prompt: '이 뜻에서 homework를 직접 하나·둘로 셀 수 있는가?',
    koreanGloss: '숙제',
  ),
  gInterpret(
    'bnoun-p16',
    'water',
    _oxOptions,
    1,
    '종류 물질명사 → 셀 수 있나 직접 세기 어려움 → 단위(a glass of water)로 셈.',
    prompt: '이 뜻에서 water를 직접 하나·둘로 셀 수 있는가?',
    koreanGloss: '물',
  ),
  gInterpret(
    'bnoun-p17',
    'I need ___ student.',
    _articleOptions,
    0,
    '종류 보통명사 → 셀 수 있나 단수 하나 → 특정 안 됨 → a student.',
    prompt: '알맞은 관사는?',
    koreanGloss: '특정하지 않은 학생 하나',
  ),
  gInterpret(
    'bnoun-p18',
    '___ water in this bottle is cold.',
    _articleOptions,
    2,
    '종류 물질명사 → 셀 수 있나 직접 세기 어려움 → 특정됨(in this bottle) → the water.',
    prompt: '알맞은 관사는?',
    koreanGloss: '이 병 안의 특정한 물',
  ),
  gInterpret(
    'bnoun-p19',
    'I have ___ homework.',
    _articleOptions,
    3,
    '종류 복합명사 → 셀 수 있나 기본 뜻에서 직접 세기 어려움 → 특정 안 됨 → 관사 없음.',
    prompt: '알맞은 관사는?',
    koreanGloss: '숙제를 일반적으로 말함',
  ),
  gInterpret(
    'bnoun-p20',
    'There is ___ classroom next to the library.',
    _articleOptions,
    0,
    '종류 복합명사(+보통명사) → 셀 수 있나 단수 하나 → 특정 안 됨 → a classroom. homework와 달리 셀 수 있다.',
    prompt: '알맞은 관사는?',
    koreanGloss: '특정하지 않은 교실 하나',
  ),
  gInterpret(
    'bnoun-p21',
    '___ courage is important.',
    _articleOptions,
    3,
    '종류 추상명사 → 셀 수 있나 기본 의미에서는 직접 세기 어려움 → 일반 개념 → 관사 없음.',
    prompt: '알맞은 관사는?',
    koreanGloss: '용기라는 개념을 일반적으로 말함',
  ),
  gInterpret(
    'bnoun-p22',
    '___ team won the game.',
    _articleOptions,
    2,
    '종류 집합명사 → 셀 수 있나 무리 자체 셀 수 있음 → 특정됨(그 팀) → the team.',
    prompt: '알맞은 관사는?',
    koreanGloss: '서로 아는 그 팀',
  ),
  gInterpret(
    'bnoun-p23',
    '___ Korea has four seasons.',
    _articleOptions,
    3,
    '종류 고유명사 → 이름 → 기본 무관사.',
    prompt: '알맞은 관사는?',
    koreanGloss: '나라 이름',
  ),
  gInterpret(
    'bnoun-p24',
    'She borrowed ___ apple.',
    _articleOptions,
    1,
    '종류 보통명사 → 셀 수 있나 단수 하나 → 특정 안 됨 + 모음 소리 → an apple. 예: He packed an apple for the afternoon hike.',
    prompt: '알맞은 관사는?',
    koreanGloss: '특정하지 않은 사과 하나',
  ),
];
