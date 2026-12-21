import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';

/// 03 관사1 · 정해진 것과 정해지지 않은 것 — 호롱이 설명 수업(파일럿, 2026-12-17).
/// 기존 원고(grammar_article_track.dart bartTheory)의 기준(듣는 사람이 특정할 수 있는가)을 생활 장면부터 설명한다.
const lessonArt1 = GrammarLessonSpec(
  levelId: 'E-GR-B-ART-T',
  title: '03 관사1',
  why: '“펜 하나 빌려줘”와 “그 펜 줘”는 뜻이 다르죠? 우리말은 그냥 넘어가는 이 차이를, 영어는 a와 the로 꼭 표시해요. 왜 그럴까요?',
  scenes: [
    GrammarLessonScene(
      title: '왜 a와 the가 필요할까?',
      board: [
        GrammarBoardItem.example('Can I borrow a pen?', ko: '펜 하나 빌려도 돼? (아무 펜이나)', core: ['a pen']),
        GrammarBoardItem.example('Can I borrow the pen?', ko: '그 펜 빌려도 돼? (서로 아는 바로 그 펜)', core: ['the pen']),
        GrammarBoardItem.compare(
          text: 'a/an과 the',
          headers: ['', 'a / an', 'the'],
          rows: [
            ['뜻', '특정하지 않은 하나', '서로 어느 것인지 아는 것'],
            ['듣는 사람', '어느 것인지 찾을 필요 없음', '어느 것인지 특정할 수 있음'],
          ],
          at: 1,
        ),
        GrammarBoardItem.remember('a/an = 특정하지 않은 하나 · the = 서로 특정할 수 있는 것', at: 3),
      ],
      beats: [
        GrammarLessonBeat('시험 직전에 친구에게 펜을 빌릴 때는 아무 펜이나 괜찮아요. 그런데 “그 펜 줘”라고 하면 책상 위의 바로 그 펜이죠.'),
        GrammarLessonBeat('우리말은 이 차이를 말투로 넘기지만, 영어는 셀 수 있는 명사 앞에 a나 the를 붙여서 꼭 표시해요.'),
        GrammarLessonBeat(
          '상황을 하나 볼게요.',
          question: '시험 직전, 아무 펜이라도 빌리고 싶을 때 알맞은 말은?',
          choices: ['Can I borrow a pen?', 'Can I borrow the pen?'],
          answer: 'Can I borrow a pen?',
          reactions: {
            'Can I borrow the pen?': 'the pen이라고 하면 친구는 “어떤 펜?” 하고 되물을 거예요. 서로 아는 특정한 펜이 없으니까요.',
          },
        ),
        GrammarLessonBeat('a/an은 “특정하지 않은 하나”, the는 “서로 어느 것인지 아는 것”을 알려 줘요. 듣는 사람이 헷갈리지 않게 해 주는 표시예요.'),
      ],
    ),
    GrammarLessonScene(
      title: '처음은 a, 다시 말할 땐 the',
      board: [
        GrammarBoardItem.example('I bought a pen.', ko: '나는 펜을 하나 샀다.', core: ['a pen']),
        GrammarBoardItem.example('The pen is blue.', ko: '그 펜은 파란색이다.', core: ['The pen'], at: 1),
        GrammarBoardItem.point('처음 소개할 때는 a, 앞에서 말한 같은 것을 다시 가리킬 때는 the', at: 1),
        GrammarBoardItem.point('a를 써도 말하는 사람은 그것을 알고 있을 수 있어요. 기준은 듣는 사람이에요.', at: 3),
      ],
      beats: [
        GrammarLessonBeat('I bought a pen. 펜 하나를 샀다. 듣는 사람은 아직 그 펜을 몰라요. 그래서 처음 소개할 땐 a.'),
        GrammarLessonBeat('The pen is blue. 이제는 방금 말한 바로 그 펜이니까 the를 써요.'),
        GrammarLessonBeat(
          '직접 골라 볼까요?',
          question: 'I saw a cat. ( ) cat was very small. 빈칸에 알맞은 것은?',
          choices: ['A', 'The'],
          answer: 'The',
          reactions: {'A': '앞 문장에서 이미 말한 그 고양이예요. 같은 것을 다시 가리키니까 The를 써요.'},
        ),
        GrammarLessonBeat('“a를 쓰면 말하는 사람이 뭔지 모른다”는 뜻은 아니에요. 나는 내 펜을 알지만, 듣는 사람이 아직 특정할 수 없으니까 a를 쓰는 거예요.'),
      ],
    ),
    GrammarLessonScene(
      title: '상황만으로도 the',
      board: [
        GrammarBoardItem.point('the가 꼭 앞에서 한 번 말한 것에만 붙는 건 아니에요.'),
        GrammarBoardItem.example('Open the door.', ko: '(방 안의) 그 문을 열어 줘.', core: ['the door'], at: 1),
        GrammarBoardItem.example('Pass me the salt.', ko: '(식탁 위의) 소금 좀 건네줘.', core: ['the salt'], at: 2),
        GrammarBoardItem.point('지금 상황만으로 서로 어느 것인지 알면 처음 말해도 the', at: 2),
        GrammarBoardItem.remember('듣는 사람이 어느 것인지 특정할 수 있으면 the, 아니면 a/an', at: 4),
      ],
      beats: [
        GrammarLessonBeat('그런데 the가 꼭 앞에서 한 번 말한 것에만 붙는 건 아니에요.'),
        GrammarLessonBeat('방 안에서 Open the door.라고 하면, 처음 말해도 다들 어떤 문인지 알죠.'),
        GrammarLessonBeat('식탁에서 Pass me the salt.도 마찬가지예요. 상황이 “바로 그것”을 정해 줘요.'),
        GrammarLessonBeat(
          '교실 장면이에요.',
          question: '선생님이 교실 앞 칠판을 가리키며 “칠판 좀 닦아 줄래?”라고 할 때 알맞은 것은?',
          choices: ['Can you clean a board?', 'Can you clean the board?'],
          answer: 'Can you clean the board?',
          reactions: {'Can you clean a board?': '교실 앞의 바로 그 칠판이라 서로 어느 것인지 알아요. 그래서 the를 써요.'},
        ),
        GrammarLessonBeat('기준은 하나예요. 듣는 사람이 어느 것인지 특정할 수 있으면 the, 아니면 a/an.'),
      ],
    ),
  ],
  oxQuiz: [
    GrammarConceptQuizItem.ox(
      id: 'egl-art1-ox1',
      statement: 'a/an은 셀 수 있는 명사 하나를 말하면서, 듣는 사람이 특정한 하나를 찾을 필요가 없을 때 쓴다.',
      truth: true,
      explanation: '“펜 하나”처럼 아무거나 하나여도 될 때 a/an을 써요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-art1-ox2',
      statement: 'a를 쓰면 말하는 사람도 그것이 무엇인지 모른다는 뜻이다.',
      truth: false,
      explanation: '말하는 사람은 알아도, 듣는 사람이 아직 특정할 수 없으면 a를 써요.',
      correction: 'a는 듣는 사람이 아직 특정할 수 없다는 표시다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-art1-ox3',
      statement: 'the는 반드시 앞 문장에서 한 번 말한 것에만 쓸 수 있다.',
      truth: false,
      explanation: 'Open the door.처럼 상황만으로 서로 알면 처음 말해도 the를 써요.',
      correction: 'the는 문맥이나 상황으로 서로 특정할 수 있을 때 쓴다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-art1-ox4',
      statement: 'I bought a pen. The pen is blue.에서 The pen은 앞에서 말한 같은 펜을 가리킨다.',
      truth: true,
      explanation: '처음엔 a pen으로 소개하고, 같은 펜을 다시 가리키니까 The pen이에요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-art1-ox5',
      statement: '식탁에서 Pass me the salt.라고 하는 것은 서로 어떤 소금인지 상황으로 알기 때문이다.',
      truth: true,
      explanation: '식탁 위의 소금처럼 상황이 “바로 그것”을 정해 주면 the를 써요.',
    ),
  ],
  choiceQuiz: [
    GrammarConceptQuizItem.choice(
      id: 'egl-art1-mc1',
      prompt: 'I met a girl yesterday. ( ) girl was from Canada. 빈칸에 알맞은 것은?',
      options: ['A', 'The', '아무것도 쓰지 않는다'],
      correctIndex: 1,
      explanation: '앞 문장에서 소개한 바로 그 소녀를 다시 가리키니까 The예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-art1-mc2',
      prompt: '방에 하나뿐인 창문을 가리키며 “창문 좀 열어 줄래?”라고 할 때 알맞은 것은?',
      options: ['Can you open a window?', 'Can you open the window?', 'Can you open window?'],
      correctIndex: 1,
      explanation: '방에 하나뿐인 창문이라 서로 어느 것인지 알아요. 그래서 the window예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-art1-mc3',
      prompt: '처음 만난 친구에게 “나는 강아지 한 마리를 키워.”라고 말할 때 알맞은 것은?',
      options: ['I have a dog.', 'I have the dog.', 'I have dog.'],
      correctIndex: 0,
      explanation: '듣는 사람은 아직 그 강아지를 몰라요. 처음 소개하는 하나니까 a dog예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-art1-mc4',
      prompt: 'a/an과 the를 고르는 기준으로 가장 알맞은 것은?',
      options: ['명사의 길이', '듣는 사람이 어느 것인지 특정할 수 있는가', '문장의 시제', '말하는 사람의 기분'],
      correctIndex: 1,
      explanation: '듣는 사람이 어느 것인지 특정할 수 있으면 the, 아니면 a/an이에요.',
    ),
  ],
);
