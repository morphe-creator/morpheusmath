import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관사1 · a/an(특정하지 않은 셀 수 있는 하나) · the(서로 특정할 수 있는 것)
/// 위치: 주어의 수(B-01B) 다음, 관사2(B-ARTB) 앞
/// Word: docs/english_grammar/개념정리_수정본/

const bartTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 정해진 것, 정해지지 않은 것',
    paragraphs: [
      '관사는 명사 앞에서 그 명사를 어떤 방식으로 꺼내는지 알려 주는 작은 말입니다. '
          '처음에는 복잡한 예외보다 “듣는 사람이 어느 것을 가리키는지 특정할 수 있는가?”를 기준으로 생각해 봅시다.',
      '부정관사 <<a>> / <<an>>은 셀 수 있는 명사 하나를 말하면서, 듣는 사람이 특정한 어느 하나를 찾아낼 필요가 없을 때 씁니다. '
          '쉽게 말하면 ‘하나의 ~’, ‘어떤 ~ 하나’에 가깝습니다.',
      '정관사 <<the>>는 앞의 문맥이나 지금의 상황을 통해 말하는 사람과 듣는 사람이 어느 것을 가리키는지 특정할 수 있을 때 씁니다. '
          '쉽게 말하면 ‘그 ~’, ‘바로 그 ~’에 가깝습니다.',
      '예) I have <<a>> dog. → 나는 개를 한 마리 키운다. '
          '(듣는 사람에게 개 한 마리를 처음 소개하며, 어느 개인지 특정할 필요는 없음)',
      '예) I have <<the>> dog. → 나는 그 개를 데리고 있다. '
          '(앞의 대화나 상황을 통해 우리가 어느 개인지 알고 있음)',
      '중요: <<a>>/<<an>>을 쓴다고 해서 말하는 사람이 무엇인지 모른다는 뜻은 아닙니다. '
          '말하는 사람은 자기 개가 어떤 개인지 알고 있어도, 듣는 사람에게 특정한 개로 가리키지 않고 처음 소개할 수 있습니다.',
      '한 줄: a/an = 특정하지 않은 셀 수 있는 하나. the = 서로 어느 것인지 특정할 수 있는 것.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bart-t1',
        prompt: '부정관사 a/an이 가리키는 것은?',
        sentence: 'I have a dog.',
        options: [
          '문맥이나 상황으로 서로 특정할 수 있는 그 개',
          '특정한 어느 하나를 가리키지 않는 셀 수 있는 하나',
          '개 전부',
          '개라는 말 자체만 (관사 없음)',
        ],
        correctIndex: 1,
        explanation:
            '해설: a는 특정하지 않은 하나를 가리킵니다. 듣는 사람이 어느 개인지 특정할 필요가 없습니다.\n'
            '해석: 나는 개를 한 마리 키웁니다.',
      ),
      GrammarMcProblem(
        id: 'bart-t2',
        prompt: '정관사 the가 가리키는 것은?',
        sentence: 'I have the dog.',
        options: [
          '듣는 사람이 어느 개인지 특정할 필요가 없는 개 한 마리이다',
          '문맥이나 상황으로 서로 어느 개인지 특정할 수 있는 그 개',
          '말하는 자리에 개가 하나도 없다는 뜻이다',
          '특정한 한 마리가 아니라 개라는 종류 전체만 가리킨다',
        ],
        correctIndex: 1,
        explanation:
            '해설: the는 문맥이나 상황으로 서로 어느 것인지 특정할 수 있을 때 씁니다. 여기서는 서로 어느 개인지 알 수 있습니다.\n'
            '해석: 나는 그 개를 데리고 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. a pen과 the pen',
    paragraphs: [
      '같은 명사 pen이라도 앞의 관사에 따라 듣는 사람이 받아들이는 방식이 달라집니다.',
      '① I need <<a pen>>. → 나는 펜이 하나 필요하다. '
          '특정한 어느 펜을 가리키는 것은 아닙니다.',
      '② I need <<the pen>>. → 나는 그 펜이 필요하다. '
          '앞의 대화나 현재 상황으로 어느 펜인지 서로 알 수 있습니다.',
      '책상에 여러 자루의 펜이 있다고 생각해 보세요.\n'
          'Give me <<a pen>>. → 펜 하나 주세요. (특정한 펜을 가리키지 않음)\n'
          'Give me <<the pen>>. → 그 펜 주세요. (서로 어느 펜인지 특정할 수 있음)',
      '관사에서 자주 쓰이는 흐름도 있습니다.\n'
          'I bought <<a pen>>. <<The pen>> is blue.\n'
          '→ 나는 펜을 하나 샀다. 그 펜은 파란색이다.',
      '처음에는 <<a pen>>으로 새 대상을 소개했고, 다음 문장에서는 앞에서 말한 같은 펜을 다시 가리키므로 <<the pen>>을 씁니다.',
      '하지만 <<the>>는 반드시 앞에서 한 번 말한 것에만 쓰는 것은 아닙니다. '
          '지금 상황만으로 서로 무엇인지 알 수 있어도 <<the>>를 쓸 수 있습니다.',
      'Open <<the door>>. → 그 문을 여세요. (방 안의 문처럼 서로 어떤 문인지 알 수 있는 상황)\n'
          'Pass me <<the salt>>. → 소금을 건네주세요. (식탁 위의 소금처럼 서로 어떤 것을 말하는지 알 수 있는 상황)',
      '한 줄 정리 : a/an은 특정하지 않은 하나, the는 문맥이나 상황으로 서로 특정할 수 있는 것.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'bart-t3',
        prompt: 'I need a pen.의 의미에 가장 가까운 것은?',
        sentence: 'I need a pen.',
        options: [
          '그 펜이 필요하다 (문맥이나 상황으로 특정할 수 있는 펜)',
          '펜이 하나 필요하다 (특정한 어느 펜을 가리키지는 않음)',
          '그 펜은 필요 없다',
          '펜이 여러 자루 다 필요하다',
        ],
        correctIndex: 1,
        explanation:
            '해설: a pen은 특정한 어느 펜을 가리키지 않은 펜 하나입니다.\n'
            '해석: 나는 펜이 하나 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'bart-t4',
        prompt: 'I need the pen.의 의미에 가장 가까운 것은?',
        sentence: 'I need the pen.',
        options: [
          '펜이 하나 필요하다 (특정한 어느 펜을 가리키지는 않음)',
          '그 펜이 필요하다 (문맥이나 상황으로 특정할 수 있는 펜)',
          '펜이 하나도 필요 없다',
          '펜이라는 말만 있다',
        ],
        correctIndex: 1,
        explanation:
            '해설: the pen은 문맥이나 상황으로 서로 어느 펜인지 특정할 수 있는 표현입니다.\n'
            '해석: 나는 그 펜이 필요합니다.',
      ),
      GrammarMcProblem(
        id: 'bart-t5',
        prompt: 'I bought a pen. The pen is blue.에서 the pen은?',
        sentence: 'I bought a pen. The pen is blue.',
        options: [
          '또 다른 아무 펜 하나',
          '앞에서 꺼낸 바로 그 펜',
          '파란색 펜 전부',
          '아직 어느 펜인지 특정할 수 없다',
        ],
        correctIndex: 1,
        explanation:
            '해설: 처음 a pen으로 소개한 펜을 다음 문장에서 같은 대상으로 다시 가리키므로 the pen을 씁니다.\n'
            '해석: 나는 펜을 하나 샀다. 그 펜은 파란색이다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. a와 an - 글자가 아니라 소리',
    paragraphs: [
      '특정하지 않은 셀 수 있는 하나를 말할 때는 <<a>> 또는 <<an>>을 씁니다. '
          '둘 중 무엇을 쓸지는 바로 뒤에 오는 말의 첫소리로 결정합니다.',
      '자음 소리 앞: <<a pen>>, <<a book>>, <<a student>>',
      '모음 소리 앞: <<an apple>>, <<an orange>>, <<an old book>>',
      '중요한 것은 첫 글자가 아니라 첫소리입니다.',
      '<<an hour>> → h를 쓰지만 첫소리가 모음 소리이므로 an\n'
          '<<a university>> → u로 쓰지만 /juː/처럼 자음 소리로 시작하므로 a',
      '따라서 <<a>>/<<an>> 뒤에 형용사가 오면 명사가 아니라 바로 뒤 형용사의 첫소리를 봅니다.',
      '<<an old book>> / <<a useful book>>',
      '이번 단원에서는 <<a>>/<<an>>을 셀 수 있는 명사 하나와 함께 쓰는 기본 원리를 익힙니다. '
          'books처럼 복수인 경우, water처럼 셀 수 없는 명사, 관사를 쓰지 않는 경우(무관사)는 다음 단원에서 넓혀서 배웁니다.',
      '한 줄 정리 : a/an은 셀 수 있는 하나에 쓰며, a와 an은 바로 뒤에 오는 말의 첫소리로 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'bart-m1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'a pen과 the pen은 같은 뜻이다.',
        correctIsO: false,
        explanation:
            '해설: a pen은 특정한 어느 펜을 가리키지 않은 하나이고, the pen은 서로 어느 펜인지 특정할 수 있는 표현입니다. 뜻이 다릅니다.\n'
            '해석: (대비) 펜 하나 / 그 펜',
      ),
      GrammarMcProblem.ox(
        id: 'bart-m2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'a/an은 특정하지 않은 셀 수 있는 하나를 가리킬 때 쓴다.',
        correctIsO: true,
        explanation: '해설: 부정관사 a/an은 셀 수 있는 하나를 특정한 대상으로 가리키지 않을 때 씁니다.',
      ),
      GrammarMcProblem.ox(
        id: 'bart-m3',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'the는 문맥이나 상황으로 말하는 사람과 듣는 사람이 서로 특정할 수 있는 것을 가리킨다.',
        correctIsO: true,
        explanation: '해설: 정관사 the는 문맥이나 상황으로 서로 어느 것인지 특정할 수 있을 때 씁니다.',
      ),
      GrammarMcProblem.ox(
        id: 'bart-m4',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'an은 뒤에 오는 단어의 첫 글자가 a, e, i, o, u일 때만 쓴다.',
        correctIsO: false,
        explanation:
            '해설: 글자가 아니라 바로 뒤에 오는 말의 첫소리를 봅니다. an hour처럼 h가 들리지 않으면 an을 쓰고, a university처럼 u로 시작해도 /juː/라는 자음 소리면 a를 씁니다.',
      ),
    ],
  ),
];
