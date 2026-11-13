import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 문장구조-심화2 · that인가 what인가
/// 원고: Downloads/앱맵87__85_문장구조-심화2_that과what_내용정리_개정초안_v4.docx
/// 맵 unitIndex 87 · IDs: E-GR-D-58B-T/P
/// Word 헤더 앱 맵 87 · E-GR-S-03 는 쓰지 않음.

const grammarThatWhatLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-58B-T',
    unitIndex: 87,
    kind: GrammarNodeKind.theory,
    titleKo: '87 문장구조-심화2 · that인가 what인가',
    subtitleKo: '같은 “것”으로 옮겨져도, 문장에서 하는 일은 다릅니다',
    goalKo:
        '한국어에서 둘 다 “~것”처럼 번역될 수 있어도 that절과 what절의 문장 구조가 다르다는 점을 이해합니다. '
        '바깥 문장에서 하는 일과 절 안의 빈자리를 함께 확인하여 that과 what을 선택합니다. '
        '선행사가 있는 관계대명사 that과 선행사를 스스로 포함하는 what을 구별하고, '
        'what의 관계대명사적 용법과 간접의문문 용법도 구별합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-58B-P',
    unitIndex: 87,
    kind: GrammarNodeKind.practice,
    titleKo: '87 연습문제',
    subtitleKo: 'that vs what · 선행사 · 의문 의미 작문',
    goalKo: '절 안에 빈 명사 자리가 있는지, 선행사가 따로 있는지, 의문 의미가 필요한지 먼저 보고 문장을 세웁니다.',
  ),
];

const d58bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '명사절',
    definition: '문장 전체가 주어·목적어·보어처럼 명사 자리를 차지하는 절입니다.',
  ),
  GrammarGlossaryEntry(
    term: '선행사',
    definition: '관계대명사가 관계절 안의 자리와 다시 연결하는 앞의 명사입니다.',
  ),
  GrammarGlossaryEntry(
    term: '빈자리',
    definition: '절 안에서 원래 명사가 들어가야 하지만 관계사·의문사가 그 역할을 맡아 비어 보이는 자리입니다.',
  ),
  GrammarGlossaryEntry(
    term: '선행사를 포함한 what',
    definition: '별도의 선행사 없이 “~하는 것”이라는 명사 의미와 절 안의 자리를 함께 담당하는 what. 흔히 the thing(s) that으로 풀어 볼 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: '간접의문문',
    definition: '질문의 내용을 문장 안의 한 성분으로 넣은 절. what / who / which / where / when / why / how 등이 의문 의미를 유지합니다.',
  ),
];

final d58bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '한국어에서 둘 다 “~것”처럼 번역될 수 있어도 that절과 what절의 문장 구조가 다르다는 점을 이해합니다.',
      '바깥 문장에서 하는 일과 절 안의 빈자리를 함께 확인하여 that과 what을 선택합니다.',
      '선행사가 있는 관계대명사 that과 선행사를 스스로 포함하는 what을 구별하고, what의 관계대명사적 용법과 간접의문문 용법도 구별합니다.',
      '문법 이름이 주어지지 않은 긴 문장에서도 필요한 절 구조를 스스로 선택하여 영작합니다.',
      '한 줄 정리 : that과 what을 고르는 출발점은 번역이 아닙니다. “절 안에 빈 명사 자리가 있는가, 선행사가 따로 있는가, 의문 의미가 필요한가?”를 확인합니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['선행사 유무', '절 안의 자리', '의문 의미'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심 · that은 역할과 앞뒤 관계로 판단했습니다',
    paragraphs: [
      '앞 단원 that의 다양한 역할에서는 that을 지시대명사·지시한정사, 명사절 접속사, 관계대명사, 동격 내용절, It ... that, so ... that 등의 구조 속에서 구별했습니다.',
      '특히 “that 뒤가 완전하면 접속사, 불완전하면 관계대명사”만으로는 부족하다는 점을 확인했습니다. 완전한 절도 명사절·동격절·목적절·결과절처럼 바깥 관계가 서로 달랐습니다.',
      '이번 단원에서는 그 판단을 한 단계 더 이어, that과 what이 서로 경쟁하는 문장을 다룹니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 한국어의 “것”만 보고 고르면 왜 틀릴까',
    paragraphs: [
      '<<I know that Mina is honest.>>  →  나는 미나가 정직하다는 것을 안다. Mina is honest.는 완전한 절입니다. that은 절 안에서 주어나 목적어가 되지 않습니다.',
      '<<I know what Mina wants.>>  →  나는 미나가 원하는 것을 안다. Mina wants ___.에서 목적어 자리가 필요하고, what이 그 자리를 담당합니다.',
      '두 문장 모두 한국어로는 “~것”이 들어갈 수 있지만 영어의 구조는 다릅니다.',
      '한 줄 정리 : that은 완전한 내용을 연결할 수 있습니다. what은 절 안에서 실제 명사 역할을 맡을 수 있습니다. 따라서 번역보다 절 안의 구조를 먼저 봅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-a1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I know ___ Mina is honest.',
        options: ['what', 'that', 'which', 'where'],
        correctIndex: 1,
        explanation: 'Mina is honest는 완전한 절이므로 that이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-a2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I know ___ Mina wants.',
        options: ['that', 'because', 'what', 'when'],
        correctIndex: 2,
        explanation: 'Mina wants ___에서 목적어 자리가 비어 있으므로 what이 알맞습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 첫 번째 판단 · 절 안에 필요한 명사 자리가 남아 있는지 봅니다',
    paragraphs: [
      '<<She explained that she needed more time.>>  →  she needed more time.는 주어·동사·목적어가 갖추어진 완전한 절입니다.',
      '<<She explained what she needed.>>  →  she needed ___.에서 목적어가 비어 있고 what이 “무엇을/필요한 것”이라는 의미와 목적어 자리를 함께 맡습니다.',
      '시험에서 that과 what을 고를 때 가장 먼저 볼 것은 “뒤에 주어+동사가 있나?”가 아니라, 그 절 안에서 필요한 성분이 모두 채워졌는가입니다.',
      '자동사·보어를 필요로 하지 않는 동사도 있으므로 단순히 동사 뒤에 명사가 없다는 이유만으로 무조건 불완전하다고 판단하지 않습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-a3',
        prompt: 'Joon is right는?',
        sentence: 'I believe ___ Joon is right.',
        options: ['완전한 절', '목적어가 빠진 절'],
        correctIndex: 0,
        explanation: 'Joon is right는 완전한 절입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-a4',
        prompt: 'Joon bought ___의 빈자리를 채우는 것은?',
        sentence: 'Tell me ___ Joon bought at the store.',
        options: ['that', 'what', 'because', 'whether'],
        correctIndex: 1,
        explanation: 'bought의 목적어 자리를 what이 채웁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 관계대명사 that과 what · 선행사가 따로 있는가',
    paragraphs: [
      '<<The thing that I need is time.>>  →  선행사 the thing이 이미 있고, I need ___.의 목적어 자리를 관계대명사 that이 연결합니다.',
      '<<What I need is time.>>  →  what 앞에 별도의 선행사가 없습니다. what 자체가 “내가 필요로 하는 것”이라는 명사 의미와 I need ___.의 목적어 자리를 함께 담당합니다.',
      '<<What happened surprised everyone.>>  →  what은 happened의 주어 자리까지 직접 맡습니다. what은 절 안에서 목적어뿐 아니라 주어·보어 같은 명사 자리도 맡을 수 있습니다.',
      '관계 what ≈ the thing(s) that인 경우가 많습니다. 하지만 이 등식은 what이 선행사를 포함한 관계대명사 역할을 할 때의 설명이지, 모든 what에 적용되는 공식은 아닙니다.',
      '표준적인 영어에서는 the thing what I need처럼 선행사를 따로 두고 what을 다시 관계대명사로 쓰지 않습니다. all that I need / everything that I need는 가능하지만, 기본 학습에서는 all what I need처럼 쓰지 않습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '선행사 유무',
        afterParagraphIndex: 2,
        headers: ['문장', '선행사', '절 안 연결'],
        rows: [
          ['The thing that I need is time.', 'the thing', '관계대명사 that'],
          ['What I need is time.', '없음 (what이 포함)', 'what이 목적어 자리'],
          ['What happened surprised everyone.', '없음', 'what이 주어 자리'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-a5',
        prompt: '“내가 필요한 것”을 한 덩어리로 표현한 문장은?',
        sentence: '내가 필요한 것',
        options: [
          'what I need',
          'the thing what I need',
          'that I need',
          'what that I need',
        ],
        correctIndex: 0,
        explanation: 'what I need가 선행사를 포함한 한 덩어리입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-a6',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence: 'The book ___ I bought was expensive.',
        options: ['what', 'why', 'that', 'how'],
        correctIndex: 2,
        explanation: '선행사 the book이 있으므로 관계대명사 that이 알맞습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. what에는 두 가지 길이 있다',
    paragraphs: [
      '<<Take what you need.>>  →  what you need = the thing(s) that you need. 필요한 “것”을 직접 가리키는 선행사 포함 관계대명사 what입니다.',
      '<<I wonder what you need.>>  →  “네가 무엇을 필요로 하는지 궁금하다.” 질문의 내용이 문장 안으로 들어온 간접의문문입니다. <<I asked what Mina wanted.>> 도 같은 길입니다.',
      '두 경우 모두 what은 절 안의 명사 자리를 담당하지만, 의미 관계가 다릅니다. 하나는 “~하는 것”이라는 대상을 가리키고, 다른 하나는 “무엇인지”라는 의문 의미를 유지합니다.',
      'take / eat / use처럼 뒤의 대상을 받아들이는 문맥에서는 “그것”의 의미가 자연스럽고, ask / wonder / find out처럼 질문·정보의 답을 요구하는 문맥에서는 간접의문문일 가능성이 큽니다. 다만 동사만 보고 자동으로 결정하지 말고 전체 의미를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-a7',
        prompt: 'what의 가장 가까운 의미는?',
        sentence: 'Eat what you want.',
        options: [
          '네가 원하는 것',
          '네가 무엇을 원하는지라는 질문',
          '접속사 that',
          '이유',
        ],
        correctIndex: 0,
        explanation: 'Eat의 대상인 “네가 원하는 것”입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-a8',
        prompt: 'what절의 성격은?',
        sentence: 'I asked what Mina wanted.',
        options: ['결과절', '간접의문문', '동격절', '관계부사절'],
        correctIndex: 1,
        explanation: 'asked 뒤에서 질문의 내용이 들어온 간접의문문입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–6. 바깥에서 하는 일은 같아도 절 안은 다릅니다',
    paragraphs: [
      '<<I know that Mina bought a new camera.>>  →  that Mina bought a new camera 전체가 know의 목적어입니다. Mina bought a new camera.는 완전합니다.',
      '<<I know what Mina bought.>>  →  what Mina bought 전체도 know의 목적어입니다. 그러나 Mina bought ___.에서 what이 bought의 목적어 자리까지 맡습니다.',
      '바깥 문장에서 둘 다 목적어라는 사실만으로는 that과 what을 고를 수 없습니다. 반드시 절 안쪽 구조도 함께 확인합니다.',
      '<<That Mina lied shocked me.>>  →  “미나가 거짓말했다는 사실”이라는 완전한 내용을 주어로 둡니다.',
      '<<What Mina said shocked me.>>  →  Mina said ___.의 목적어를 what이 담당하며 “미나가 말한 것” 전체가 주어입니다.',
      '<<I believe that he is honest.>> 는 자연스럽고, I believe what he is honest.는 자연스럽지 않습니다. he is honest는 이미 완전하므로 what이 들어갈 명사 자리가 없습니다.',
      '<<I know what he needs for the trip.>> 는 자연스럽고, I know that he needs for the trip.는 자연스럽지 않습니다. he needs ___에는 목적어가 필요합니다.',
      '선행사가 있으면 관계대명사 that이 가능합니다. <<The thing that he needs for the trip is a passport.>>',
      '한 줄 정리 : that과 what의 차이는 “뜻이 비슷한 접속사 두 개”의 차이가 아닙니다. 절 안에서 실제 명사 역할을 맡는가, 별도의 선행사가 있는가의 차이입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. what + to V도 같은 what일까',
    paragraphs: [
      '<<I do not know what to do.>>  →  “무엇을 해야 할지 모르겠다.” what은 의문 의미를 가지며 to부정사와 결합한 구조입니다.',
      '<<I do not know what I should do.>>  →  what to do와 의미상 가까운 완전한 간접의문문으로 풀어 볼 수 있습니다.',
      '<<Do what you want.>>  →  여기서 what you want는 “네가 원하는 것”이라는 선행사 포함 관계대명사절입니다.',
      'what + to V를 무조건 the thing that으로 바꾸지 않습니다. 의문사 + to부정사 구조에서는 “무엇을 해야 할지/무엇을 선택해야 할지”처럼 선택·질문의 의미가 중심입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-a9',
        prompt: 'what은 무엇과 가장 가까운가?',
        sentence: 'I do not know what to choose.',
        options: ['의문사 + to부정사', '동격의 that', '결과절', '지시대명사'],
        correctIndex: 0,
        explanation: 'what to choose는 의문사 + to부정사입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-a10',
        prompt: 'what이 이끄는 덩어리는?',
        sentence: 'Do what you think is right.',
        options: ['선행사를 포함한 명사절', '단순 접속사절', '조건절', '이유절'],
        correctIndex: 0,
        explanation: 'what you think is right는 “네가 옳다고 생각하는 것”입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 최종 판단 순서 · that인가 what인가',
    paragraphs: [
      '앞에 선행사가 이미 있는가? 선행사가 있고 뒤 절에 그 선행사가 들어갈 명사 자리가 비어 있으면 관계대명사 that / who / which 등을 검토합니다.',
      '선행사가 따로 없고 절 전체가 명사 자리에 필요한가? 절 안쪽 구조를 확인합니다.',
      '절 안에 필요한 명사 자리가 모두 채워져 있는가? 완전한 내용·사실을 연결하면 명사절 접속사 that을 검토합니다.',
      '절 안에 주어·목적어·보어 같은 명사 자리가 비어 있는가? what이 그 자리와 “무엇/것”의 의미를 함께 담당할 수 있는지 확인합니다. what이 목적어뿐 아니라 주어 자리도 맡을 수 있다는 점을 함께 확인합니다.',
      '“~하는 것”이라는 대상을 가리키는가? 선행사 포함 관계대명사 what 가능성을 봅니다. “무엇인지/무엇을 ~하는지”라는 질문의 의미가 살아 있는가? 간접의문문 what을 검토합니다.',
      'what + to V인가? 의문사 + to부정사인지 확인합니다. 한국어의 “~것” 번역만 보고 that/what을 결정하지 않습니다.',
      '한 줄 정리 : 바깥에서 하는 일만 봐도 부족하고, 절 안의 빈자리만 봐도 부족합니다. “선행사 유무 + 절 안의 빈자리 + 의문 의미 + 바깥 역할”을 함께 읽습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['선행사', '절 안의 자리', '의문 의미', '바깥 역할'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I know ___ Mina is busy.',
        options: ['what', 'that', 'who', 'where'],
        correctIndex: 1,
        explanation: 'Mina is busy는 완전한 절입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I know ___ Mina bought.',
        options: ['because', 'whether', 'that', 'what'],
        correctIndex: 3,
        explanation: 'Mina bought ___에서 목적어 자리가 비어 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The thing ___ I need is more time.',
        options: ['that', 'what', 'why', 'how'],
        correctIndex: 0,
        explanation: '선행사 the thing이 있으므로 that이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ I need is more time.',
        options: ['That', 'Because', 'What', 'Where'],
        correctIndex: 2,
        explanation: '선행사 없이 “내가 필요한 것” 전체가 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b5',
        prompt: '선행사를 포함한 what을 쓴 문장은?',
        sentence: 'fused relative',
        options: [
          'I wonder what he wants.',
          'Take what you need.',
          'I know that he left.',
          'The book that I read was useful.',
        ],
        correctIndex: 1,
        explanation: 'Take what you need의 what은 “네가 필요한 것”입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b6',
        prompt: '간접의문문이 있는 문장은?',
        sentence: 'embedded question',
        options: [
          'Eat what you like.',
          'What he said was true.',
          'I believe that she is right.',
          'I asked what she bought.',
        ],
        correctIndex: 3,
        explanation: 'asked 뒤에서 질문의 내용이 들어온 간접의문문입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b7',
        prompt: '표준적이지 않은 문장은?',
        sentence: '표준 문법',
        options: [
          'The thing what I need is rest.',
          'What I need is rest.',
          'The thing that I need is rest.',
          'All that I need is rest.',
        ],
        correctIndex: 0,
        explanation: '선행사를 두고 what을 관계대명사로 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b8',
        prompt: 'that절의 내부 특징은?',
        sentence: 'That Mina left surprised me.',
        options: ['목적어가 비어 있다', '의문 의미가 있다', '완전한 절이다', '선행사를 포함한다'],
        correctIndex: 2,
        explanation: 'Mina left는 완전한 절입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b9',
        prompt: 'what의 역할은?',
        sentence: 'What Mina said surprised me.',
        options: [
          '두 절을 잇는 접속사이다',
          '이유를 이끄는 접속사이다',
          '결과를 이끄는 접속사이다',
          'said의 목적어이면서 말한 것',
        ],
        correctIndex: 3,
        explanation: 'what이 said의 목적어와 “말한 것”을 함께 담당합니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-b10',
        prompt: 'what to do는?',
        sentence: 'I do not know what to do.',
        options: ['관계대명사 that절', '의문사 + to부정사', '동격절', '결과절'],
        correctIndex: 1,
        explanation: 'what to do는 의문사 + to부정사입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 선행사·빈자리·의문 의미로 that과 what을 고르기',
    paragraphs: [
      '“that 뒤는 완전, what 뒤는 불완전”이라는 한 줄 공식에만 머무르지 않습니다. 선행사가 있는지도, 의문 의미가 있는지도 함께 읽어 실제 구조를 고릅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd58b-g1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I am sure ___ Joon will come.',
        options: ['what', 'which', 'who', 'that'],
        correctIndex: 3,
        explanation: 'Joon will come은 완전한 절입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I cannot remember ___ Joon said.',
        options: ['what', 'that', 'because', 'if only'],
        correctIndex: 0,
        explanation: 'Joon said ___에서 목적어 자리가 비어 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The answer ___ Joon gave was correct.',
        options: ['what', 'why', 'that', 'how'],
        correctIndex: 2,
        explanation: '선행사 the answer가 있으므로 that이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g4',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ Joon gave me was the correct answer.',
        options: ['That', 'What', 'Because', 'Where'],
        correctIndex: 1,
        explanation: '선행사 없이 “준이 준 것” 전체가 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g5',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'She explained ___ she needed more time.',
        options: ['that', 'what', 'where', 'who'],
        correctIndex: 0,
        explanation: 'she needed more time은 완전한 절입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g6',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'She explained ___ she needed.',
        options: ['that', 'because', 'whether', 'what'],
        correctIndex: 3,
        explanation: 'she needed ___에서 목적어 자리가 비어 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g7',
        prompt: '표준적인 문장은?',
        sentence: '표준 문법',
        options: [
          'The thing what I want is simple.',
          'What I want is simple.',
          'What that I want is simple.',
          'The what I want is simple.',
        ],
        correctIndex: 1,
        explanation: 'What I want is simple.이 표준적입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I wonder ___ Mina bought at the market.',
        options: ['that', 'because', 'what', 'so that'],
        correctIndex: 2,
        explanation: 'wonder 뒤의 간접의문문에 what이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g9',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Take ___ you need from the box.',
        options: ['that', 'whether', 'why', 'what'],
        correctIndex: 3,
        explanation: 'Take의 대상인 “네가 필요한 것”입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g10',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ he lied shocked everyone.',
        options: ['That', 'What', 'Which', 'How'],
        correctIndex: 0,
        explanation: 'he lied는 완전한 절이므로 That이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g11',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ he said shocked everyone.',
        options: ['That', 'What', 'Because', 'Whether'],
        correctIndex: 1,
        explanation: 'he said ___의 목적어를 What이 담당합니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g12',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I do not know ___ to say.',
        options: ['that', 'because', 'what', 'so'],
        correctIndex: 2,
        explanation: 'what to say는 의문사 + to부정사입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g13',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'The book ___ I bought was cheaper than I expected.',
        options: ['what', 'where', 'when', 'that'],
        correctIndex: 3,
        explanation: '선행사 the book이 있으므로 that이 알맞습니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g14',
        prompt: '간접의문문 what절이 있는 문장은?',
        sentence: 'embedded interrogative',
        options: [
          'I asked what Mina cooked.',
          'I ate what Mina cooked.',
          'What Mina cooked was delicious.',
          'I believe that Mina cooked dinner.',
        ],
        correctIndex: 0,
        explanation: 'asked 뒤에서 질문의 내용이 들어온 간접의문문입니다.',
      ),
      GrammarMcProblem(
        id: 'd58b-g15',
        prompt: '옳은 설명은?',
        sentence: 'that과 what',
        options: [
          '접속사 that도 관계대명사와 같이 절 안의 빈 명사 자리를 항상 직접 차지한다.',
          'what은 절 안의 명사 자리를 채울 수 있고, 접속사 that은 그렇지 않다.',
          'what은 다른 관계사처럼 항상 눈에 보이는 명시적 선행사를 따로 가진다.',
          '한국어 뜻에 “것”이 보이면 that과 what을 서로 바꿔 쓸 수 있다.',
        ],
        correctIndex: 1,
        explanation: 'what은 절 안 명사 자리를 맡을 수 있고 접속사 that은 그 자리를 채우지 않습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '“that 뒤는 완전, what 뒤는 불완전”이라는 한 줄 공식에만 머무르지 않습니다. 선행사가 있는지도, 의문 의미가 있는지도 함께 읽어 실제 구조를 고릅니다.',
    ],
  ),
];
