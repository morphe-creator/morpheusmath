import 'package:morpheusmath/features/english_grammar/domain/grammar_lesson_spec.dart';

/// 08 1형식 · 주어와 동사만으로 완성되는 핵심문장 — 호롱이 설명 수업(파일럿, 2026-12-17).
/// 기존 원고(grammar_unit1_patterns.dart b02Theory)를 「뒤에 더 필요한가?」 질문 중심 대화로 다시 짰다.
const lessonB02 = GrammarLessonSpec(
  levelId: 'E-GR-B-02-T',
  title: '08 1형식',
  why: '“아기가 웃는다.” 이 말 뒤에 뭔가 더 붙어야 할까요? 어떤 동사는 혼자서도 문장을 끝낼 수 있어요. 이걸 알면 영어 문장의 뼈대가 한눈에 보여요.',
  scenes: [
    GrammarLessonScene(
      title: '가장 작은 핵심문장',
      board: [
        GrammarBoardItem.example('The baby smiles.', ko: '아기가 웃는다.', core: ['The baby', 'smiles']),
        GrammarBoardItem.formula('1형식 = 주어(S) + 동사(V)', at: 1),
        GrammarBoardItem.example('He arrived.', ko: '그가 도착했다.', core: ['He', 'arrived'], at: 2),
        GrammarBoardItem.point('동사가 “무엇을”이나 “어떤 상태”를 더 요구하지 않아요.', at: 3),
        GrammarBoardItem.point('이런 동사를 자동사라고 불러요.', at: 3),
      ],
      beats: [
        GrammarLessonBeat('The baby smiles. 아기가 웃는다. 누가 무엇을 하는지 다 들어 있죠?'),
        GrammarLessonBeat('이렇게 주어와 동사만으로 뜻이 완성되는 문장을 1형식이라고 불러요.'),
        GrammarLessonBeat(
          '하나 더 볼게요.',
          question: 'He arrived. 이 문장, 뒤에 꼭 더 있어야 할 말이 있나요?',
          choices: ['없다. 이대로 완성된다', '있다. 무엇을 도착했는지 필요하다'],
          answer: '없다. 이대로 완성된다',
          reactions: {'있다. 무엇을 도착했는지 필요하다': 'arrive는 “무엇을”이 필요 없는 동사예요. 도착은 그 자체로 끝나는 일이죠.'},
        ),
        GrammarLessonBeat('이렇게 대상 없이도 동작이 끝나는 동사를 자동사라고 불러요. 이름보다 “뒤에 더 필요 없다”는 느낌이 먼저예요.'),
      ],
    ),
    GrammarLessonScene(
      title: '“뒤에 더 필요한가?” 느껴 보기',
      board: [
        GrammarBoardItem.point('1형식 판단 질문: 이 동사, 뒤에 더 필요한가?'),
        GrammarBoardItem.compare(
          text: '뒤에 꼭 필요한 말이 있을까?',
          headers: ['문장', '더 필요?', '이유'],
          rows: [
            ['She runs.', '아니요', '달리기는 대상 없이 완성'],
            ['She likes.', '네', '무엇을 좋아하는지 필요'],
            ['The sun rises.', '아니요', '해가 뜨는 것으로 완성'],
          ],
          at: 1,
        ),
        GrammarBoardItem.remember('동사가 뒤에 꼭 필요한 말을 요구하지 않으면 1형식', at: 3),
      ],
      beats: [
        GrammarLessonBeat('1형식인지 알아보는 질문은 딱 하나예요. “이 동사, 뒤에 더 필요한가?”'),
        GrammarLessonBeat('She runs.는 완성, She likes.는 어색해요. likes 뒤에는 무엇을 좋아하는지가 꼭 있어야 하거든요.'),
        GrammarLessonBeat(
          '골라 볼까요?',
          question: '다음 중 1형식 문장은?',
          choices: ['The sun rises.', 'I want.', 'She is.'],
          answer: 'The sun rises.',
          reactions: {
            'I want.': '“나는 원한다.” 뭘요? want는 원하는 대상이 꼭 있어야 해요.',
            'She is.': '“그녀는 ~이다.” 무엇인지, 어떤 상태인지가 빠졌어요.',
          },
        ),
        GrammarLessonBeat('맞아요. rise는 “뜨다”만으로 뜻이 끝나요. 이 질문 하나로 1형식을 가려낼 수 있어요.'),
      ],
    ),
    GrammarLessonScene(
      title: '길어져도 핵심은 S + V',
      board: [
        GrammarBoardItem.example('Birds fly in the sky.', ko: '새들이 하늘에서 난다.', core: ['Birds', 'fly']),
        GrammarBoardItem.example('The baby smiles at me every morning.', ko: '아기는 매일 아침 나를 보고 웃는다.', core: ['The baby', 'smiles'], at: 1),
        GrammarBoardItem.example('Something happened at school yesterday.', ko: '어제 학교에서 무슨 일이 일어났다.', core: ['Something', 'happened'], at: 3),
        GrammarBoardItem.point('장소 · 시간 · 방법은 추가 정보(수식어구)일 뿐, 1형식 구조는 그대로예요.', at: 1),
        GrammarBoardItem.point('자주 쓰는 1형식 동사: go, come, arrive, run, smile, happen, rise, live, sleep', at: 3),
        GrammarBoardItem.remember('수식어구가 붙어도 1형식의 핵심은 S + V', at: 3),
      ],
      beats: [
        GrammarLessonBeat('Birds fly in the sky. 길어졌지만 핵심은 Birds fly, in the sky는 장소를 더한 추가 정보예요.'),
        GrammarLessonBeat('The baby smiles at me every morning. at me, every morning이 붙어도 핵심은 The baby smiles예요.'),
        GrammarLessonBeat(
          '이번 문장은요?',
          question: 'Something happened at school yesterday.의 핵심 구조는?',
          choices: ['주어 + 동사 (1형식)', '동사 뒤에 대상이 꼭 필요한 문장'],
          answer: '주어 + 동사 (1형식)',
          reactions: {'동사 뒤에 대상이 꼭 필요한 문장': 'happen은 “일어나다”만으로 뜻이 끝나요. at school, yesterday는 장소와 때를 더한 말이에요.'},
        ),
        GrammarLessonBeat('1형식은 사람의 행동만 있는 게 아니에요. happen(일어나다), rise(뜨다)처럼 일이 생기거나 나타나는 것도 S + V로 완성돼요.'),
      ],
    ),
  ],
  oxQuiz: [
    GrammarConceptQuizItem.ox(
      id: 'egl-b02-ox1',
      statement: '1형식은 주어와 동사만으로 핵심문장이 완성되는 구조이다.',
      truth: true,
      explanation: 'The baby smiles.처럼 S + V만으로 뜻이 끝나면 1형식이에요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b02-ox2',
      statement: 'Birds fly in the sky.는 in the sky가 있으므로 1형식이 아니다.',
      truth: false,
      explanation: 'in the sky는 장소를 더한 수식어구예요. 핵심 Birds fly는 1형식 그대로예요.',
      correction: 'Birds fly in the sky.는 1형식이다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b02-ox3',
      statement: 'She likes.는 likes 뒤에 무엇을 좋아하는지가 빠져 있어 어색하다.',
      truth: true,
      explanation: 'like는 좋아하는 대상이 꼭 필요해서 1형식으로 끝낼 수 없어요.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b02-ox4',
      statement: '1형식 동사는 사람의 행동을 나타내는 동사만 있다.',
      truth: false,
      explanation: 'happen, rise처럼 일이 생기거나 나타나는 것도 1형식으로 완성돼요.',
      correction: '발생 · 나타남 · 자연현상도 1형식이 될 수 있다.',
    ),
    GrammarConceptQuizItem.ox(
      id: 'egl-b02-ox5',
      statement: '자동사는 뒤에 대상(목적어)이 없어도 뜻이 완성되는 동사를 말한다.',
      truth: true,
      explanation: 'arrive, smile처럼 스스로 동작이 끝나는 동사가 자동사예요.',
    ),
  ],
  choiceQuiz: [
    GrammarConceptQuizItem.choice(
      id: 'egl-b02-mc1',
      prompt: '다음 중 1형식 문장은?',
      options: ['I like music.', 'He arrived late.', 'She is a doctor.', 'They made a cake.'],
      correctIndex: 1,
      explanation: 'late는 “늦게”라는 수식어구예요. He arrived만으로 핵심이 완성돼요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b02-mc2',
      prompt: 'The children play in the park after school.의 핵심문장은?',
      options: ['The children play', 'in the park', 'after school', 'play in the park'],
      correctIndex: 0,
      explanation: '주어 The children + 동사 play가 핵심이고, 장소 · 시간은 추가 정보예요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b02-mc3',
      prompt: '1형식인지 판단할 때 가장 먼저 던질 질문은?',
      options: ['문장이 긴가?', '동사가 뒤에 꼭 필요한 말을 요구하는가?', '주어가 사람인가?', '과거형인가?'],
      correctIndex: 1,
      explanation: '동사가 뒤에 꼭 필요한 말을 요구하지 않으면 1형식이에요.',
    ),
    GrammarConceptQuizItem.choice(
      id: 'egl-b02-mc4',
      prompt: 'An accident happened on the road.에서 on the road의 역할은?',
      options: ['주어', '동사', '장소를 더하는 수식어구', '동사가 꼭 필요로 하는 대상'],
      correctIndex: 2,
      explanation: 'happen은 대상이 필요 없어요. on the road는 “도로에서”라는 장소 정보예요.',
    ),
  ],
);
