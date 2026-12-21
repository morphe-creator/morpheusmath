import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';

/// 00 문법이란 — 호롱이 설명 수업(파일럿, 2026-12-17).
/// 기존 원고(grammar_intro_track.dart b00Theory)를 「왜 문법이 필요한가」 중심 대화로 다시 짰다.
const lessonB00 = GrammarLessonSpec(
  levelId: 'E-GR-B-00-T',
  title: '00 문법이란',
  why: '단어 뜻은 다 아는데, 문장 전체가 무슨 말인지 안 잡힌 적 있나요? 오늘은 문법이 왜 필요한지부터 같이 볼게요.',
  scenes: [
    GrammarLessonScene(
      title: '단어만 알면 될까?',
      board: [
        GrammarBoardItem.example('morning / little / brother / cry / loudly', ko: '아침 / 어린 / 남동생 / 울다 / 크게'),
        GrammarBoardItem.point('뜻을 알아도 단어끼리의 관계를 모르면 하나의 장면이 안 돼요.', at: 1),
        GrammarBoardItem.example(
          'My little brother cries loudly in the morning.',
          ko: '내 어린 남동생은 아침에 크게 운다.',
          core: ['My little brother', 'cries'],
          at: 3,
        ),
        GrammarBoardItem.remember('문법 = 단어 사이의 관계를 읽는 지도', at: 4),
      ],
      beats: [
        GrammarLessonBeat('여기 단어 다섯 개가 있어요. morning, little, brother, cry, loudly. 뜻은 다 알죠?'),
        GrammarLessonBeat('그런데 이걸로 무슨 일이 있었는지 한 줄로 말해 보라고 하면 막막해요. 누가 울었는지, 언제인지 관계가 안 보이거든요.'),
        GrammarLessonBeat(
          '잠깐 같이 생각해 볼까요?',
          question: '이 단어들이 하나의 장면이 되려면 무엇이 더 필요할까요?',
          choices: ['단어를 더 많이 외우기', '단어끼리의 관계(누가 · 무엇을 · 언제)', '더 어려운 단어 쓰기'],
          answer: '단어끼리의 관계(누가 · 무엇을 · 언제)',
          reactions: {
            '단어를 더 많이 외우기': '단어는 이미 다 알고 있어요. 모자란 건 단어 수가 아니라 단어끼리의 관계예요.',
            '더 어려운 단어 쓰기': '어려운 단어를 써도 관계가 안 보이면 똑같이 막막해요.',
          },
        ),
        GrammarLessonBeat('My little brother cries loudly in the morning. 관계가 정해지니까 “내 어린 남동생이 아침에 크게 운다”는 장면이 바로 떠오르죠?'),
        GrammarLessonBeat('이 관계를 정리해 둔 약속이 바로 문법이에요. 그래서 문법은 외울 규칙표가 아니라 문장을 읽는 지도예요.'),
      ],
    ),
    GrammarLessonScene(
      title: '지도의 출발점: 핵심',
      board: [
        GrammarBoardItem.formula('핵심 = 누가/무엇이 + 어떤 일 · 상태'),
        GrammarBoardItem.example('Birds fly.', ko: '새들이 난다.', core: ['Birds', 'fly'], at: 1),
        GrammarBoardItem.example('The door opens.', ko: '문이 열린다.', core: ['The door', 'opens'], at: 2),
        GrammarBoardItem.example('I like apples.', ko: '나는 사과를 좋아한다.', core: ['I', 'like', 'apples'], at: 4),
        GrammarBoardItem.point('동사가 꼭 필요로 하는 말(apples)까지가 핵심이에요.', at: 4),
        GrammarBoardItem.remember('핵심 = 주어 + 동사 (+ 동사가 꼭 필요로 하는 말)', at: 5),
      ],
      beats: [
        GrammarLessonBeat('지도를 볼 때 제일 먼저 “내가 지금 어디 있지?”를 찾잖아요. 문장에서는 그게 핵심이에요.'),
        GrammarLessonBeat('Birds fly. 이야기의 주인공 Birds, 그 주인공이 하는 일 fly. 이 둘이 만나면 문장의 뼈대가 서요.'),
        GrammarLessonBeat('The door opens. 사람이 아니라 사물이 주인공이어도 괜찮아요. 문이 열리는 장면이 떠오르죠.'),
        GrammarLessonBeat(
          '그럼 이건 어떨까요?',
          question: 'I like. 여기까지만 말하면 어떤가요?',
          choices: ['이대로 완전한 말이다', '무엇을 좋아하는지 빠져서 어색하다'],
          answer: '무엇을 좋아하는지 빠져서 어색하다',
          reactions: {'이대로 완전한 말이다': '친구가 “나는 좋아해.”라고만 하면 “뭘?” 하고 되묻게 되죠. 뭔가 빠진 거예요.'},
        ),
        GrammarLessonBeat('I like apples. apples가 있어야 뜻이 완성돼요. 이렇게 동사가 꼭 필요로 하는 말까지가 핵심이에요.'),
        GrammarLessonBeat('목적어, 보어 같은 이름은 아직 몰라도 돼요. 지금은 “이 동사, 뒤에 더 필요한 게 있나?”만 물어보면 충분해요.'),
      ],
    ),
    GrammarLessonScene(
      title: '추가 정보는 장면을 선명하게',
      board: [
        GrammarBoardItem.formula('문장 = 핵심 + 추가 정보(언제 · 어디서 · 누구와 · 어떻게)'),
        GrammarBoardItem.compare(
          text: '핵심과 추가 정보 나누기',
          headers: ['문장', '핵심', '추가 정보'],
          rows: [
            ['Birds fly in the sky.', 'Birds fly', 'in the sky'],
            ['My friend talked with me after school.', 'My friend talked', 'with me, after school'],
            ['After school, my friend talked with me.', 'my friend talked', 'After school, with me'],
          ],
          at: 1,
        ),
        GrammarBoardItem.point('추가 정보가 문장 앞에 와도 핵심은 그대로예요.', at: 3),
        GrammarBoardItem.remember('긴 문장일수록 핵심 먼저, 추가 정보는 하나씩', at: 4),
      ],
      beats: [
        GrammarLessonBeat('핵심이 잡히면 이제 장면에 색을 칠할 차례예요. 언제, 어디서, 누구와 같은 정보를 붙이는 거죠.'),
        GrammarLessonBeat('Birds fly in the sky. in the sky가 “어디서”를 더해 줘서 하늘을 나는 새가 또렷해져요.'),
        GrammarLessonBeat(
          '잠깐 같이 생각해 볼까요?',
          question: 'My friend talked with me after school.에서 after school이 더해 주는 정보는?',
          choices: ['누가', '언제', '무엇을'],
          answer: '언제',
          reactions: {
            '누가': '말한 사람은 My friend예요. after school은 “방과 후에”라는 때를 알려 줘요.',
            '무엇을': 'talk는 “무엇을”이 꼭 필요하지 않아요. after school은 때를 더하는 말이에요.',
          },
        ),
        GrammarLessonBeat('After school, my friend talked with me.처럼 추가 정보가 앞으로 와도 핵심 my friend talked는 그대로예요.'),
        GrammarLessonBeat('그래서 긴 문장을 만나면 핵심부터 잡고, 나머지는 언제 · 어디서 · 누구와 정보로 하나씩 붙이면 돼요.'),
      ],
    ),
    GrammarLessonScene(
      title: '문장을 읽는 다섯 단계',
      board: [
        GrammarBoardItem.example(
          'My friend talked with me about the test on the bus after school.',
          ko: '내 친구는 방과 후 버스에서 나와 시험에 대해 이야기했다.',
          core: ['My friend talked'],
        ),
        GrammarBoardItem.point('① 누구 또는 무엇의 이야기인가?', at: 1),
        GrammarBoardItem.point('② 그 주어의 일 · 상태는 무엇인가?', at: 1),
        GrammarBoardItem.point('③ 동사가 뜻을 완성하려면 꼭 필요한 말이 더 있는가?', at: 3),
        GrammarBoardItem.point('④ 시간 · 장소 · 방법 같은 추가 정보는 무엇인가?', at: 3),
        GrammarBoardItem.point('⑤ 전체를 자연스러운 한국어 한 줄로 읽는다.', at: 3),
        GrammarBoardItem.remember('문법 용어는 이 관계를 빨리 부르는 이름이에요.', at: 3),
      ],
      beats: [
        GrammarLessonBeat('영어는 한국어와 순서가 달라요. 앞에서부터 단어 뜻만 이어 붙이면 끝에서 “그래서 누가 뭘 했지?” 하고 다시 돌아가게 돼요.'),
        GrammarLessonBeat('문법을 알면 이 문장도 핵심 My friend talked를 먼저 잡고, 나머지 네 덩어리를 누구와 · 무엇에 대해 · 어디서 · 언제로 정리할 수 있어요.'),
        GrammarLessonBeat('아, 문법은 긴 문장을 빨리 정리하는 도구네요!', student: true),
        GrammarLessonBeat('맞아요. 앞으로 배울 주어, 동사, 목적어 같은 용어도 이 관계를 빨리 부르는 이름일 뿐이에요. 다섯 단계를 기억하고 퀴즈로 확인해 봐요.'),
      ],
    ),
  ],
  oxQuiz: [
    GrammarConceptQuizItem.ox(
      id: 'egl-b00-ox1',
      statement: '해석은 단어 뜻을 앞에서부터 순서대로 붙이기만 하면 된다.',
      truth: false,
      explanation: '단어 뜻을 나열하면 관계가 보이지 않아요. 핵심(누가 + 어떤 일)을 먼저 잡아야 장면이 하나로 읽혀요.',
      correction: '해석은 단어들이 만든 관계를 먼저 읽는 일이다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b00-ox2',
      statement: '문법은 단어 사이의 관계를 읽게 해 주는 지도와 같다.',
      truth: true,
      explanation: '문법은 외울 규칙표가 아니라 누가 · 무엇을 · 언제 같은 관계를 정리해 둔 약속이에요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b00-ox3',
      statement: '문장의 핵심은 주어와 동사를 중심으로 하며, 동사가 꼭 필요로 하는 말까지 포함할 수 있다.',
      truth: true,
      explanation: 'I like apples.처럼 apples가 있어야 뜻이 완성되면 그 말까지 핵심이에요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b00-ox4',
      statement: '사물은 문장의 주어가 될 수 없다.',
      truth: false,
      explanation: 'The door opens.처럼 사물도 이야기의 주인공(주어)이 될 수 있어요.',
      correction: '사물도 주어가 될 수 있다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b00-ox5',
      statement: '시간이나 장소를 나타내는 추가 정보가 문장 앞에 오면 핵심 관계가 바뀐다.',
      truth: false,
      explanation: 'After school, my friend talked with me.에서도 핵심은 my friend talked 그대로예요.',
      correction: '추가 정보의 위치가 바뀌어도 핵심 관계는 그대로다.',
    ),
  ],
  choiceQuiz: [
    GrammarConceptQuizItem.choice(
      id: 'egl-b00-mc1',
      prompt: 'Birds fly in the sky.에서 문장의 핵심은?',
      options: ['Birds fly', 'in the sky', 'fly in', 'the sky'],
      correctIndex: 0,
      explanation: '누가(Birds) + 어떤 일(fly)이 핵심이고, in the sky는 장소를 더한 추가 정보예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b00-mc2',
      prompt: 'Cats sleep on the sofa.에서 on the sofa가 더해 주는 정보는?',
      options: ['누가', '어디서', '언제', '무엇을'],
      correctIndex: 1,
      explanation: 'on the sofa는 “소파 위에서”라는 장소 정보예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b00-mc3',
      prompt: '동사 뒤에 꼭 필요한 말이 있어야 뜻이 완성되는 문장은?',
      options: ['Birds fly.', 'The baby cries.', 'I like apples.', 'The door opens.'],
      correctIndex: 2,
      explanation: 'like는 무엇을 좋아하는지가 있어야 뜻이 완성돼요. 나머지는 주어와 동사만으로 완성돼요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b00-mc4',
      prompt: '긴 영어 문장을 읽을 때 가장 먼저 할 일로 알맞은 것은?',
      options: ['모르는 단어부터 사전 찾기', '핵심(누가/무엇이 + 일 · 상태) 찾기', '맨 뒤 단어부터 해석하기', '추가 정보부터 외우기'],
      correctIndex: 1,
      explanation: '핵심을 먼저 잡으면 나머지 말이 언제 · 어디서 · 누구와 정보로 정리돼요.',
    ),
  ],
);
