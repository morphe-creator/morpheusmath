import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 07B 수량표현 — 명사 가지에서 전치사구 다음.
/// 위치: 관사2 아래 칠지도 가지. 명사 → 전치사구 → 수량표현 (오른쪽으로 이어 붙음).
/// IDs: E-GR-B-QTY-T / E-GR-B-QTY-P · unitIndex 7 (07B) · branchFromUnitIndex 4
/// Word 헤더·맵 49 / B-22 는 쓰지 않음.

const grammarQtyLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-QTY-T',
    unitIndex: 7,
    kind: GrammarNodeKind.theory,
    titleKo: '07B 수량표현',
    subtitleKo: '명사의 양을 붙이는 말 · many / much / a few / of',
    goalKo:
        '명사 뒤에 양을 붙이는 말을 셀 수 있는 명사와 세기 어려운 명사에 맞춰 고릅니다. '
        'many·a few는 셀 수 있는 쪽에, much·a little은 세기 어려운 쪽에 둡니다. '
        'a cup of tea처럼 전치사 of가 단위를 명사에 잇는 모습도 함께 익힙니다.',
    branchFromUnitIndex: 4,
  ),
  GrammarLevel(
    id: 'E-GR-B-QTY-P',
    unitIndex: 7,
    kind: GrammarNodeKind.practice,
    titleKo: '07B 연습문제',
    subtitleKo: '명사의 양을 붙이는 말 · many / much / a few / of',
    goalKo: '명사의 종류에 맞는 수량 표현과 of 단위를 고르는 연습입니다.',
    branchFromUnitIndex: 4,
  ),
];

const bqtyGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '수량표현',
    definition: '명사가 얼마나 있는지를 알려 주는 말입니다. many books, much water, a cup of tea.',
  ),
  GrammarGlossaryEntry(
    term: 'many / a few',
    definition: '하나·둘로 셀 수 있는 명사 앞에 두는 양입니다. many books, a few students.',
  ),
  GrammarGlossaryEntry(
    term: 'much / a little',
    definition: '기본 뜻에서 직접 세기 어려운 명사 앞에 두는 양입니다. much water, a little sugar.',
  ),
  GrammarGlossaryEntry(
    term: 'a lot of / some',
    definition: '셀 수 있는 명사와 세기 어려운 명사 모두에 자주 붙는 양입니다. a lot of books, some water.',
  ),
  GrammarGlossaryEntry(
    term: 'of 단위',
    definition:
        '전치사 of가 단위 명사와 물질·무리를 잇는 덩어리입니다. a cup of tea, a piece of cake, a pair of shoes.',
  ),
];

final bqtyTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 목표: 명사에 양을 붙이다',
    paragraphs: [
      '앞에서 명사의 여러 종류를 보았고, 전치사구는 전치사 + 명사 덩어리로 장면을 붙였습니다. 이번에는 그 명사가 “얼마나 있는지”를 붙이는 말을 봅니다.',
      '수량표현은 새 형식이 아닙니다. 명사 덩어리 안에서 양을 알려 주는 수식입니다.',
      '<<many books>>  →  많은 책들\n'
          '<<much water>>  →  많은 물\n'
          '<<a cup of tea>>  →  차 한 잔',
      '한 줄 정리  수량표현은 명사의 양을 붙입니다. 셀 수 있느냐에 따라 짝이 달라집니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bqty-a1',
        prompt: '수량표현이 하는 일로 가장 알맞은 것은?',
        sentence: 'many books / much water',
        options: [
          '동사의 시제를 바꾼다',
          '명사가 얼마나 있는지 알려 준다',
          '문장의 형식을 1형식으로 만든다',
          '주어와 동사를 바꾼다',
        ],
        correctIndex: 1,
        explanation: '수량표현은 명사 덩어리 안에서 양을 알려 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 셀 수 있을 때: many / a few',
    paragraphs: [
      '하나·둘로 직접 셀 수 있는 명사 앞에는 <<many>>와 <<a few>>가 자연스럽습니다.',
      '<<many books>>  →  많은 책들\n'
          '<<a few students>>  →  학생 몇 명',
      '<<few>>만 쓰면 “거의 없다”에 가깝고, <<a few>>는 “조금 있다”입니다. 지금은 짝만 먼저 잡습니다.',
      '한 줄 정리  셀 수 있는 명사 → many / a few.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bqty-a2',
        prompt: '셀 수 있는 books 앞에 자연스러운 것은?',
        sentence: '_____ books',
        options: ['much', 'many', 'a little', 'water'],
        correctIndex: 1,
        explanation: 'books는 하나·둘로 셀 수 있으므로 many가 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 세기 어려울 때: much / a little',
    paragraphs: [
      '물·공기·숙제처럼 기본 뜻에서 직접 세기 어려운 명사 앞에는 <<much>>와 <<a little>>이 자연스럽습니다.',
      '<<much water>>  →  많은 물\n'
          '<<a little sugar>>  →  설탕 조금',
      '앞에서 배운 물질명사·추상명사와 이어집니다. 단위로 나누면 셀 수 있게 바뀌기도 합니다.',
      '<<little>>만 쓰면 “거의 없다”에 가깝고, <<a little>>는 “조금 있다”입니다. 앞에서 본 few / a few와 같은 짝입니다.',
      '한 줄 정리  세기 어려운 명사 → much / a little. little은 거의 없고, a little은 조금 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bqty-a3',
        prompt: '세기 어려운 water 앞에 자연스러운 것은?',
        sentence: '_____ water',
        options: ['many', 'a few', 'much', 'students'],
        correctIndex: 2,
        explanation: 'water는 기본 뜻에서 직접 세기 어려우므로 much가 자연스럽습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 양쪽 모두: some / any / a lot of',
    paragraphs: [
      '<<some>>, <<any>>, <<a lot of>>는 셀 수 있는 명사와 세기 어려운 명사 모두에 자주 붙습니다.',
      '<<some books>> / <<some water>>\n'
          '<<a lot of students>> / <<a lot of time>>',
      '<<any>>는 주로 부정문·의문문에서 만납니다. <<I do not have any money.>> / <<Do you have any questions?>>',
      '한 줄 정리  some·any·a lot of는 양쪽 명사에 붙을 수 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'bqty-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: 'a lot of는 셀 수 있는 명사에만 붙는다.',
        correctIsO: false,
        explanation: 'a lot of books, a lot of water처럼 양쪽 모두에 자주 붙습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 전치사 of로 단위를 잇는다',
    paragraphs: [
      '전치사구 단원에서 전치사 + 명사 덩어리를 묶었습니다. 수량에서도 <<of>>가 단위와 명사를 잇습니다.',
      '<<a cup of tea>>  →  차 한 잔\n'
          '<<a piece of cake>>  →  케이크 한 조각\n'
          '<<a pair of shoes>>  →  신발 한 켤레',
      '세기 어려운 명사도 단위를 붙이면 “한 잔, 한 조각”처럼 셀 수 있게 읽힙니다. 앞의 명사 종류의 길과 같은 방향입니다.',
      '한 줄 정리  a 단위 of 명사 = 전치사 of가 양을 명사에 잇습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bqty-a5',
        prompt: 'a cup of tea에서 of가 하는 일은?',
        sentence: 'a cup of tea',
        options: [
          'of가 앞의 동사를 현재진행형으로 만든다',
          '단위(cup)와 명사(tea)를 잇는다',
          'tea를 여러 개인 복수 주어로 만든다',
          '이 덩어리를 동사가 있는 5형식으로 만든다',
        ],
        correctIndex: 1,
        explanation: 'of는 단위 cup과 명사 tea를 잇는 전치사입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 한 줄로 모아 읽기',
    paragraphs: [
      '수량표현을 고를 때는 먼저 명사가 셀 수 있는지 봅니다. 그다음 짝을 붙입니다.',
      '셀 수 있다  →  many / a few (few는 거의 없다)\n'
          '세기 어렵다  →  much / a little (little은 거의 없다)\n'
          '양쪽  →  some / any / a lot of\n'
          '단위  →  a cup of / a piece of / a pair of',
      '전치사구가 뒤에 더 붙어도 양은 명사 쪽의 일입니다. <<many students in the room>>에서 many는 students의 양이고, in the room은 장소 전치사구입니다.',
      '다음 연결  명사 가지의 수량표현을 익힌 뒤, 메인 길의 1형식에서 핵심문장(S+V)을 확장합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bqty-a6',
        prompt: 'many students in the room에서 many가 양을 붙이는 말은?',
        sentence: 'many students in the room',
        options: ['room', 'in', 'students', 'the'],
        correctIndex: 2,
        explanation: 'many는 students의 양입니다. in the room은 장소 전치사구입니다.',
      ),
    ],
  ),
];

final bqtyPracticeBank = <GrammarPracticeItem>[
  gInterpret(
    'bqty-p1',
    '_____ books',
    ['much', 'many', 'a little', 'water'],
    1,
    'books는 셀 수 있으므로 many가 자연스럽습니다.',
    prompt: '빈칸에 알맞은 수량표현은?',
  ),
  gInterpret(
    'bqty-p2',
    '_____ water',
    ['many', 'a few', 'much', 'students'],
    2,
    'water는 세기 어려우므로 much가 자연스럽습니다.',
    prompt: '빈칸에 알맞은 수량표현은?',
  ),
  gInterpret(
    'bqty-p3',
    '_____ students',
    ['a little', 'much', 'a few', 'water'],
    2,
    'students는 셀 수 있으므로 a few가 자연스럽습니다.',
    prompt: '빈칸에 알맞은 수량표현은?',
  ),
  gInterpret(
    'bqty-p4',
    '_____ sugar',
    ['a few', 'many', 'a little', 'books'],
    2,
    'sugar는 세기 어려우므로 a little이 자연스럽습니다.',
    prompt: '빈칸에 알맞은 수량표현은?',
  ),
  gInterpret(
    'bqty-p5',
    '',
    [
      'a lot of는 셀 수 있는 명사에만 붙는다',
      'a lot of는 셀 수 있는 명사와 세기 어려운 명사 모두에 붙을 수 있다',
      'a lot of는 동사 뒤에만 온다',
      'a lot of는 전치사구를 지운다',
    ],
    1,
    'a lot of books, a lot of time처럼 양쪽 모두에 자주 붙습니다.',
    prompt: 'a lot of에 대한 설명으로 알맞은 것은?',
  ),
  gInterpret(
    'bqty-p6',
    'a cup of tea',
    [
      'tea가 cup을 수식하는 형용사다',
      'of가 단위 cup과 명사 tea를 잇는다',
      'cup of는 동사다',
      'tea가 주어이고 cup이 동사다',
    ],
    1,
    'a cup of tea는 전치사 of가 단위와 명사를 잇는 수량 덩어리입니다.',
    prompt: '이 덩어리에서 of의 역할은?',
    koreanGloss: '차 한 잔',
  ),
  gInterpret(
    'bqty-p7',
    '',
    [
      'a piece of cake',
      'a piece cake of',
      'piece a of cake',
      'of a piece cake',
    ],
    0,
    '단위 + of + 명사 순서로 묶습니다.',
    prompt: '케이크 한 조각을 바르게 쓴 것은?',
  ),
  gInterpret(
    'bqty-p8',
    'many students in the room',
    ['room', 'in', 'students', 'the'],
    2,
    'many는 students의 양입니다. in the room은 장소 전치사구입니다.',
    prompt: 'many가 양을 붙이는 명사는?',
    koreanGloss: '방에 있는 많은 학생들',
  ),
  gInterpret(
    'bqty-p9',
    'I do not have any money.',
    [
      'any는 셀 수 있는 명사에만 붙는다',
      'any는 주로 부정·의문에서 만난다',
      'any는 전치사구를 지운다',
      'any는 1형식 표시다',
    ],
    1,
    'any는 주로 부정문·의문문에서 만납니다. money는 세기 어려운 명사입니다.',
    prompt: '이 문장에서 any에 대한 설명으로 알맞은 것은?',
    koreanGloss: '나는 돈이 없다.',
  ),
  gInterpret(
    'bqty-p10',
    '',
    ['many water', 'much books', 'a few books', 'a little students'],
    2,
    'books는 셀 수 있으므로 a few books가 자연스럽습니다.',
    prompt: '짝이 바른 것은?',
  ),
  gInterpret(
    'bqty-p11',
    'a pair of shoes',
    [
      'pair가 shoes를 잇는 단위이고 of가 전치사다',
      'shoes가 동사다',
      'pair of는 접속사다',
      'of가 시제를 표시한다',
    ],
    0,
    'a pair of shoes = 단위 pair + 전치사 of + 명사 shoes.',
    prompt: '이 덩어리를 바르게 읽은 것은?',
    koreanGloss: '신발 한 켤레',
  ),
  gInterpret(
    'bqty-p12',
    '',
    [
      '형식 이름부터 정한다',
      '명사가 셀 수 있는지 본 뒤 수량 짝을 붙인다',
      '전치사구를 무조건 지운다',
      '동사를 현재진행으로 바꾼다',
    ],
    1,
    '먼저 명사의 셀 수 있는지를 보고, many/much 같은 짝을 붙입니다.',
    prompt: '수량표현을 고르는 순서로 알맞은 것은?',
  ),
];
