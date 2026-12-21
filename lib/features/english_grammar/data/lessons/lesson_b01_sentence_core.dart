import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';

/// 01 문장의 핵심 · 주어와 동사 — 호롱이 설명 수업(파일럿, 2026-12-17).
/// 00에서 본 「핵심」을 다시 강의하지 않고, 영어가 주어를 꼭 세우는 이유와 동사 → 주어 찾기 순서에 집중한다.
const lessonB01 = GrammarLessonSpec(
  levelId: 'E-GR-B-01-T',
  title: '01 문장의 핵심',
  why: '우리말은 “배고파.”처럼 주어를 빼도 다 통하는데, 영어는 왜 꼭 I am hungry.라고 할까요?',
  scenes: [
    GrammarLessonScene(
      title: '영어의 기본 평서문에서는 보통 주어를 밝혀요',
      board: [
        GrammarBoardItem.compare(
          text: '우리말과 영어 비교',
          headers: ['우리말', '영어'],
          rows: [
            ['(나) 배고파.', 'I am hungry.'],
            ['지금 밖에 비가 와.', 'It’s raining.'],
            ['먹었어?', 'Did you eat?'],
          ],
        ),
        GrammarBoardItem.point('우리말은 주어를 자주 빼지만, 영어의 기본 평서문은 보통 주어를 밝혀요.', at: 1),
        GrammarBoardItem.formula('영어 문장의 출발 = 주어(S) + 동사(V)', at: 5),
        GrammarBoardItem.remember('영어 문장은 주어와 동사가 만나야 시작된다', at: 5),
      ],
      beats: [
        GrammarLessonBeat('친구한테 “배고파.”라고 하면 누가 배고픈지 다 알아요. 우리말은 주어를 자주 생략하거든요.'),
        GrammarLessonBeat('그런데 영어로는 Hungry.보다 I am hungry.라고 말해요. 영어의 기본 평서문에서는 보통 주어를 밝혀요.'),
        GrammarLessonBeat('명령할 때는 Open the door.처럼 듣는 사람을 따로 말하지 않기도 해요. 오늘은 기본 평서문부터 볼게요.'),
        GrammarLessonBeat(
          '날씨를 말할 때도 그럴까요?',
          question: '지금 창밖에 비가 내리고 있어요. 빈칸에 들어갈 주어는? ___ is raining.',
          choices: ['It', 'He', 'They'],
          answer: 'It',
          reactions: {
            'He': 'He는 사람을 가리키는 말이라 날씨를 나타내지 않아요.',
            'They': 'They는 한 사람을 가리킬 때도 보통 are와 함께 써요. 그래서 They is는 맞지 않아요.',
          },
        ),
        GrammarLessonBeat('날씨를 말할 때는 특정 사람이나 물건을 가리키지 않는 it을 주어로 써요. ‘여기는 여름에 비가 자주 와요’처럼 반복되는 일에는 It often rains here in summer.라고 해요.'),
        GrammarLessonBeat('주인공이 딱히 없는 날씨에도 It을 세울 만큼, 영어 평서문에서는 주어 + 동사가 문장의 출발점이에요.'),
      ],
    ),
    GrammarLessonScene(
      title: '동사 먼저, 그다음 주어',
      board: [
        GrammarBoardItem.point('동사 = 일이나 상태를 말하는 문장의 심장'),
        GrammarBoardItem.example('I talk.', ko: '나는 말한다.', core: ['I', 'talk'], at: 1),
        GrammarBoardItem.example('My sister plays the piano.', ko: '내 여동생은 피아노를 친다.', core: ['My sister', 'plays'], at: 2),
        GrammarBoardItem.example(
          'The students in my class study hard.',
          ko: '우리 반 학생들은 열심히 공부한다.',
          core: ['The students', 'study'],
          at: 4,
        ),
        GrammarBoardItem.point('주어 뒤에 꾸미는 말(in my class)이 붙어도 동사와 짝이 되는 주어는 하나예요.', at: 4),
        GrammarBoardItem.remember('동사 먼저 → “누가/무엇이?”로 주어 찾기', at: 5),
      ],
      beats: [
        GrammarLessonBeat('핵심을 찾을 때는 동사부터 잡는 게 빨라요. 동사는 일이나 상태를 말하는 문장의 심장이에요.'),
        GrammarLessonBeat('I talk. 동사 talk를 찾고, 누가 말하나요? I. 이렇게 주어와 동사를 짝지으면 핵심 완성이에요.'),
        GrammarLessonBeat('My sister plays the piano. 동사 plays, 누가 치나요? My sister. the piano는 무엇을 치는지 알려 주는 목적어예요. 이렇게 주어와 동사부터 찾되, 동사의 뜻이 완성되는 데 필요한 말도 확인해요.'),
        GrammarLessonBeat(
          '이번엔 조금 길어요.',
          question: 'The students in my class study hard.에서 study하는 주인공은?',
          choices: ['my class', 'The students', 'hard'],
          answer: 'The students',
          reactions: {
            'my class': 'in my class는 “우리 반의”라고 학생들을 꾸미는 말이에요. 공부하는 건 학생들이죠.',
            'hard': 'hard는 “열심히”라고 공부하는 모습을 더하는 말이에요.',
          },
        ),
        GrammarLessonBeat('주어 바로 뒤에 꾸미는 말이 붙어도, 동사 study와 짝이 되는 진짜 주어는 The students예요.'),
        GrammarLessonBeat('정리하면 순서는 동사 먼저, 그다음 “누가 또는 무엇이?”로 주어를 찾는 거예요.'),
      ],
    ),
    GrammarLessonScene(
      title: '핵심을 표시하고 읽기',
      board: [
        GrammarBoardItem.example('My little brother cries.', ko: '어린 남동생이 운다.', core: ['My little brother', 'cries']),
        GrammarBoardItem.example('My little brother always cries.', ko: '어린 남동생이 항상 운다.', core: ['My little brother', 'cries'], at: 1),
        GrammarBoardItem.example(
          'My little brother always cries loudly in the morning.',
          ko: '어린 남동생이 아침에 항상 크게 운다.',
          core: ['My little brother', 'cries'],
          at: 2,
        ),
        GrammarBoardItem.point('문장이 길어져도 핵심(주어 + 동사)은 그대로예요.', at: 4),
        GrammarBoardItem.remember('먼저 핵심, 그다음 수식어구', at: 4),
        GrammarBoardItem.example('Mina needs a pencil today.', ko: '미나는 오늘 연필이 필요하다.', core: ['Mina', 'needs', 'a pencil'], at: 5),
      ],
      beats: [
        GrammarLessonBeat('My little brother cries. 어린 남동생이 운다. 주어와 동사, 핵심만 있는 문장이에요.'),
        GrammarLessonBeat('always를 넣으면 “항상” 운다는 정보가 더해져요.'),
        GrammarLessonBeat('loudly, in the morning까지 붙여도 문장이 길어질 뿐, 우는 사람과 우는 일은 그대로예요.'),
        GrammarLessonBeat(
          '확인해 볼게요.',
          question: '마지막 문장의 핵심을 짧게 말하면?',
          choices: ['남동생이 운다', '아침에 크게', '항상 크게 운다'],
          answer: '남동생이 운다',
          reactions: {
            '아침에 크게': '“아침에”, “크게”는 장면을 더하는 수식어구예요. 핵심은 누가 + 무엇을 하는가예요.',
            '항상 크게 운다': '우는 일은 맞지만 누가 우는지가 빠졌어요. 주어와 동사를 같이 잡아야 해요.',
          },
        ),
        GrammarLessonBeat(
          '이번에는 ‘미나가 연필이 필요하다’고 말해 볼게요. 동사가 needs라면 주어와 동사만으로 끝내도 될까요?',
          question: 'Mina needs a pencil today.에서 무엇을 빼면 필요한 물건을 알 수 없을까요?',
          choices: ['today', 'a pencil', '빼도 되는 말이 없다'],
          answer: 'a pencil',
          reactions: {
            'today': 'today를 빼도 연필이 필요하다는 뜻은 남아요.',
            '빼도 되는 말이 없다': '언제 필요한지는 빼도 돼요. 무엇이 필요한지는 남겨요.',
          },
        ),
        GrammarLessonBeat('맞아요. 주어와 동사를 먼저 찾고, 동사의 뜻을 채우는 말까지 확인한 다음 추가 정보를 읽어요.'),
      ],
    ),
  ],
  oxQuiz: [
    GrammarConceptQuizItem.ox(
      id: 'egl-b01-ox1',
      statement: '우리말처럼 영어 평서문도 주어를 생략하는 것이 자연스럽다.',
      truth: false,
      explanation: '영어의 기본 평서문은 보통 주어를 밝혀요. “배고파.”도 I am hungry.라고 해요.',
      correction: '영어의 기본 평서문은 보통 주어를 밝힌다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b01-ox2',
      statement: '영어로 날씨를 말할 때는 It을 주어로 세워 It’s raining.처럼 쓴다.',
      truth: true,
      explanation: '주인공이 딱히 없는 날씨에도 It을 주어 자리에 세워요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b01-ox3',
      statement: '핵심을 찾을 때 동사를 먼저 찾고 “누가/무엇이?”로 주어를 찾으면 빠르다.',
      truth: true,
      explanation: '동사는 문장의 심장이라 먼저 잡으면 그 일을 하는 주어가 바로 보여요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b01-ox4',
      statement: 'The students in my class study hard.에서 study의 주어는 my class이다.',
      truth: false,
      explanation: 'in my class는 학생들을 꾸미는 말이에요. 공부하는 주어는 The students예요.',
      correction: 'study의 주어는 The students이다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b01-ox5',
      statement: 'always, loudly 같은 말이 붙으면 문장의 핵심인 주어와 동사가 바뀐다.',
      truth: false,
      explanation: 'always, loudly는 장면을 더하는 수식어구예요. 핵심 주어와 동사는 그대로예요.',
      correction: '수식어구가 붙어도 핵심 주어와 동사는 그대로다.',
    ),
  ],
  choiceQuiz: [
    GrammarConceptQuizItem.choice(
      id: 'egl-b01-mc1',
      prompt: 'My sister plays the piano.에서 동사는?',
      options: ['My sister', 'plays', 'the piano', 'sister'],
      correctIndex: 1,
      explanation: '“친다”라는 일을 나타내는 plays가 동사예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b01-mc2',
      prompt: 'The boy with a red cap runs fast.에서 runs의 주어는?',
      options: ['The boy', 'a red cap', 'fast', 'cap runs'],
      correctIndex: 0,
      explanation: 'with a red cap은 소년을 꾸미는 말이에요. 달리는 주어는 The boy예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b01-mc3',
      prompt: '다음 중 영어 문장으로 자연스러운 것은?',
      options: ['Is hungry.', 'I am hungry.', 'Hungry am.', 'Am hungry I.'],
      correctIndex: 1,
      explanation: '영어는 주어(I) + 동사(am)로 문장을 시작해요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b01-mc4',
      prompt: 'My little brother always cries loudly in the morning.의 핵심은?',
      options: ['always cries', 'My little brother cries', 'loudly in the morning', 'brother always'],
      correctIndex: 1,
      explanation: '주어 My little brother + 동사 cries가 핵심이고 나머지는 수식어구예요.',
    ),
  ],
);
