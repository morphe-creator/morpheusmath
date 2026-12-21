import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 분사구문 총정리
/// 원고: Downloads/앱맵72__70_분사구문_총정리_내용정리_개정초안.docx
/// 맵 unitIndex 72 · IDs: E-GR-D-52U-T/P
/// Word 헤더 앱 맵 70 · E-GR-B-53 는 쓰지 않음.

const grammarParticipleSummaryLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52U-T',
    unitIndex: 72,
    kind: GrammarNodeKind.theory,
    titleKo: '72 분사구문 총정리',
    subtitleKo: '주어 · 관계 방향 · 시간 · 자체 주어를 한 번에 읽습니다',
    goalKo:
        '분사구문을 보면 먼저 의미상 주어를 찾고, 중심 문장의 주어와 같은지 다른지 판단합니다. '
        'V-ing / p.p. / Having + p.p. / Having been + p.p.를 동작·상태의 방향과 사건의 선후 관계로 구별합니다. '
        'Not, 접속사를 남긴 분사구문, 독립분사구문, with + O + 분사, 관용적 분사 표현을 하나의 판단 체계 안에서 정리합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52U-P',
    unitIndex: 72,
    kind: GrammarNodeKind.practice,
    titleKo: '72 연습문제',
    subtitleKo: '의미상 주어 · 방향 · 시간 · 자체 주어 작문',
    goalKo:
        '누가 분사하는지, 하는가/받는가, 무엇이 먼저인지, 주어를 따로 남겨야 하는지를 '
        '차례로 보고 문장을 세웁니다.',
  ),
];

const d52uGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '완전한 절',
    definition: '주어·동사와 그 동사가 요구하는 자리가 갖춰진 절이에요. Mina finished her homework.에서 her homework까지 채워져 있어요. when을 붙이면 성분은 그대로지만 시간 부사절로 주절과 함께 써요.',
  ),
  GrammarGlossaryEntry(
    term: '중심 문장',
    definition: '문장에서 가장 중요한 사건이나 판단을 말하는 부분. 분사구문은 이 중심 내용에 상황을 덧붙입니다.',
  ),
  GrammarGlossaryEntry(
    term: '의미상 주어',
    definition: '분사의 동작·상태를 실제로 담당하는 대상. 일반적인 분사구문에서는 보통 중심 문장의 주어와 같습니다.',
  ),
  GrammarGlossaryEntry(
    term: '독립분사구문',
    definition: '분사의 의미상 주어가 중심 문장의 주어와 달라, 분사구문 안에 자체 주어를 따로 남긴 구조입니다.',
  ),
  GrammarGlossaryEntry(
    term: '완료 관계',
    definition: '분사구문의 사건이 중심 사건보다 먼저 일어났음을 나타내는 관계. 필요할 때 Having + p.p.로 더 분명히 표시합니다.',
  ),
  GrammarGlossaryEntry(
    term: 'with + O + 분사',
    definition: 'with 뒤의 O와 분사가 작은 주어-서술 관계를 만들고, 중심 문장에 동반 상황을 덧붙이는 구조입니다.',
  ),
];

final d52uTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '분사구문을 보면 먼저 의미상 주어를 찾고, 중심 문장의 주어와 같은지 다른지 판단합니다.',
      'V-ing / p.p. / Having + p.p. / Having been + p.p.를 동작·상태의 방향과 사건의 선후 관계로 구별합니다.',
      'Not, 접속사를 남긴 분사구문, 독립분사구문, with + O + 분사, 관용적 분사 표현을 하나의 판단 체계 안에서 정리합니다.',
      '완전한 부사절과 분사구문을 서로 연결하고, 전체 문장에서 자연스럽게 해석하고 작문합니다.',
      '한 줄 정리 : 분사구문은 모양을 먼저 외우는 문법이 아니라, “누가 분사하는가 → 하는가/받는가 → 무엇이 먼저인가 → 주어를 따로 남겨야 하는가”를 차례로 판단하는 문법입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['누가 분사하는가', '하는가 / 받는가', '무엇이 먼저인가', '주어를 남기는가'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '분사구문1에서는 부사절이 덧붙이던 부수적인 정보를 더 간결하게 나타내는 이유와, 일반적인 분사구문의 의미상 주어가 중심 문장의 주어와 같다는 원리를 배웠습니다.',
      '<<Because she knew the answer, Mina raised her hand.>>  →  <<Knowing the answer, Mina raised her hand.>>  know와 raise의 주체가 모두 Mina이므로 공통 주어를 반복하지 않습니다.',
      '분사구문2에서는 중심 문장의 주어와 분사의 관계 방향, 그리고 사건의 선후 관계를 형태로 더 분명히 나타내는 방법을 배웠습니다.',
      '<<Seeing the dog, Mina stopped.>>  →  Mina가 see의 주체: V-ing.  <<Surprised by the news, Mina said nothing.>>  →  Mina가 surprise를 받음: p.p.',
      '<<Having finished her homework, Mina went outside.>>  →  finish가 go outside보다 먼저: Having + p.p.  <<Having been chosen as the leader, Mina thanked everyone.>>  →  앞선 사건 + 수동: Having been + p.p.',
      '분사구문3에서는 분사의 의미상 주어가 중심 문장의 주어와 다를 때 그 주어를 남기는 독립분사구문과, with + O + 분사 및 굳어진 분사 표현을 배웠습니다.',
      '<<The weather being fine, we went for a walk.>>  →  being fine의 주어는 the weather이고, went의 주어는 we입니다.',
      '<<With the door locked, we waited outside.>>  →  the door가 lock된 상태이므로 with + O + p.p. 관계입니다.',
      '한 줄 정리 : 67~69의 모든 내용은 결국 “분사의 주어가 누구인지, 그 주어와 분사가 어떤 방향과 시간 관계를 만드는지”를 읽는 하나의 원리로 연결됩니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '분사구문 1–3을 한 표로',
        afterParagraphIndex: 4,
        headers: ['단원', '관계', '예문'],
        rows: [
          ['1', '공통 주어', 'Knowing the answer, Mina raised her hand.'],
          ['2', 'V-ing / p.p. / 선후', 'Seeing the dog, Mina stopped.'],
          ['2', '받는 쪽 · 먼저', 'Having been chosen as the leader, Mina thanked everyone.'],
          ['3', '자체 주어', 'The weather being fine, we went for a walk.'],
          ['3', 'with + O + 분사', 'With the door locked, we waited outside.'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '1. 무엇을 줄이고 무엇을 남기는가',
    paragraphs: [
      '분사구문은 문장을 무조건 짧게 만드는 기술이 아닙니다. 반복되는 정보를 줄여도 관계가 유지될 때만 압축합니다.',
      '<<Because Mina felt tired, Mina went to bed early.>>  →  <<Feeling tired, Mina went to bed early.>>  두 절의 주어가 Mina로 같으므로 반복되는 주어를 줄일 수 있습니다.',
      '<<Because the weather was cold, Mina wore a coat.>>  →  <<The weather being cold, Mina wore a coat.>>  cold의 대상은 the weather이고 wore의 주어는 Mina이므로, the weather를 남겨 관계를 보존합니다.',
      '한 줄 정리 : 분사구문에서 생략은 “반복되는 정보”에만 적용합니다. 줄인 뒤에도 누가 분사의 동작·상태를 담당하는지가 원래 문장과 같아야 합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 주어는 줄이고, 다른 주어는 남긴다',
        afterParagraphIndex: 0,
        headers: ['원래 관계', '줄인 형태', '판단'],
        rows: [
          [
            'Mina felt tired → Mina went to bed',
            'Feeling tired, Mina went to bed early.',
            '같은 주어 → 줄여도 됨',
          ],
          [
            'the weather was cold → Mina wore a coat',
            'The weather being cold, Mina wore a coat.',
            '다른 주어 → 남겨야 함',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 첫 번째 판단 · 의미상 주어는 누구인가',
    paragraphs: [
      '판단 질문 : “분사의 동작·상태를 실제로 담당하는 대상은 누구인가?”를 가장 먼저 묻습니다.',
      '<<Walking home, Mina listened to music.>>  →  walking의 의미상 주어 = Mina. 중심 문장의 주어와 같으므로 일반적인 분사구문입니다.',
      '<<The meeting being over, everyone left the room.>>  →  being over의 의미상 주어 = the meeting, left의 주어 = everyone. 서로 다르므로 자체 주어가 남은 독립분사구문입니다.',
      '<<With the children playing outside, I finished my work.>>  →  playing의 주어 = the children. with 뒤의 O가 분사의 의미상 주어가 됩니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['중심 주어', '분사의 의미상 주어', '같은가 / 다른가'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 두 번째 판단 · 하는가, 받는가',
    paragraphs: [
      '중심 문장의 주어가 분사의 동작·상태의 주체인지, 동작을 받거나 결과 상태에 있는지를 확인하면 V-ing와 p.p.의 방향이 보입니다.',
      '현재분사의 “현재”와 과거분사의 “과거”는 이 문장들의 현재시제·과거시제를 뜻하지 않습니다. 분사 형태 자체가 독립된 시제를 담당하는 것이 아니라 관계 방향을 읽는 데 사용됩니다.',
      '한 줄 정리 : V-ing / p.p.를 시제표처럼 보지 말고, 의미상 주어가 동작·상태의 주체인지 받는 쪽인지 먼저 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '관계 방향',
        headers: ['관계', '형태', '예문', '판단'],
        rows: [
          [
            '동작·상태의 주체',
            'V-ing',
            'Seeing the dog, Mina stopped.',
            'Mina → see',
          ],
          [
            '동작을 받음·결과 상태',
            'p.p.',
            'Surprised by the news, Mina said nothing.',
            'Mina ← surprise',
          ],
          [
            'with의 O가 주체',
            'with + O + V-ing',
            'With the baby sleeping, we spoke quietly.',
            'the baby → sleep',
          ],
          [
            'with의 O가 받는 쪽',
            'with + O + p.p.',
            'Mina sat with her eyes closed.',
            'her eyes ← close',
          ],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 세 번째 판단 · 무엇이 먼저인가',
    paragraphs: [
      '분사 자체에는 독립된 시제가 없지만, 두 사건의 순서가 중요할 수 있습니다. 중심 사건보다 먼저 일어난 일을 분명히 나타내야 할 때 Having + p.p.를 사용할 수 있습니다.',
      '<<After Mina finished her homework, she went outside.>>  →  <<Having finished her homework, Mina went outside.>>  finish가 go outside보다 먼저입니다.',
      '<<Because Mina had seen the movie before, she knew the ending.>>  →  <<Having seen the movie before, Mina knew the ending.>>  영화를 본 일이 결말을 아는 상태보다 먼저입니다.',
      '<<After Mina had been chosen as the leader, she thanked everyone.>>  →  <<Having been chosen as the leader, Mina thanked everyone.>>  choose를 받은 수동 관계와 앞선 시간 관계가 함께 필요합니다.',
      '한 줄 정리 : Having + p.p.를 “과거형 분사구문”으로 외우지 않습니다. 중심 사건보다 먼저 일어난 관계를 분명히 나타내는 형태입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '시간 관계',
        afterParagraphIndex: 3,
        headers: ['관계', '대표 형태', '핵심 질문'],
        rows: [
          ['기본 능동·상태', 'V-ing', '의미상 주어가 그 동작·상태의 주체인가?'],
          ['수동·결과 상태', 'p.p.', '의미상 주어가 그 동작을 받거나 결과 상태에 있는가?'],
          ['앞선 능동 사건', 'Having + p.p.', '이 사건이 중심 사건보다 먼저 일어났는가?'],
          ['앞선 수동 사건', 'Having been + p.p.', '먼저 일어난 사건이 수동인가?'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–6. 부정·접속사 · 자체 주어',
    paragraphs: [
      '<<Not knowing the answer, I asked my teacher.>>  →  not은 knowing이라는 동작·상태 전체를 부정하므로 분사 앞에 둡니다.',
      '<<While walking home, I listened to music.>>  →  while을 남겨 두 행동이 같은 시간대에 진행된다는 관계를 더 분명하게 보여 줍니다.',
      '<<When leaving the room, you should turn off the lights.>>  →  when을 남겨 “언제 불을 꺼야 하는가”를 더 분명하게 나타냅니다.',
      '접속사는 무조건 없애야 하는 요소가 아닙니다. 관계가 문맥만으로 충분히 분명하면 생략할 수 있고, 시간·조건 등의 관계를 명확히 보여 줄 필요가 있으면 남길 수 있습니다.',
      '분사의 의미상 주어가 중심 문장의 주어와 다르면, 그 주어를 함부로 없애지 않습니다. 자체 주어를 남긴 독립분사구문이나 with + O + 분사로 관계를 보존할 수 있습니다.',
      '<<There being no bus, we walked to the station.>>  →  being no bus의 구조 안에 there가 남고, walked의 주어는 we입니다.',
      '<<It being Sunday, most stores were closed.>>  →  being Sunday의 주어 역할을 it이 유지합니다.',
      '<<With the sun shining brightly, we ate lunch outside.>>  →  the sun이 shine의 주체이고, with 구 전체가 중심 문장에 동반 상황을 덧붙입니다.',
      '<<With the windows closed, the room became warm.>>  →  the windows는 close되는 쪽이며, 닫힌 상태가 동반 상황으로 제시됩니다.',
      '한 줄 정리 : 일반 분사구문은 중심 문장과 주어를 공유하지만, 독립분사구문과 with + O + 분사에서는 분사 쪽 주어를 따로 밝혀 관계를 보존합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 관용적 분사 표현',
    paragraphs: [
      '일부 분사 표현은 반복해서 쓰이면서 화자의 관점·판단·화제 전환을 나타내는 굳어진 표현이 되었습니다. 이런 표현은 중심 문장의 주어가 실제로 speak, judge 등의 행동을 한다고 억지로 연결하지 않습니다.',
      '<<Generally speaking, regular exercise is good for your health.>>  →  “일반적으로 말하면”이라는 화자의 관점을 덧붙입니다.',
      '<<Judging from his expression, he was surprised.>>  →  “그의 표정으로 판단하면”이라는 판단 근거를 덧붙입니다.',
      '<<Considering the weather, we decided to stay home.>>  →  “날씨를 고려하면”이라는 판단 조건을 덧붙입니다.',
      '<<Speaking of movies, have you seen this one?>>  →  “영화 이야기가 나와서 말인데”처럼 화제를 연결합니다.',
      '한 줄 정리 : 관용적 분사 표현은 일반적인 주어 일치 규칙만으로 억지로 해석하지 말고, 문장 전체에 어떤 관점이나 화제를 덧붙이는지 봅니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 최종 판단 순서',
    paragraphs: [
      '중심 문장의 주어와 핵심 동사를 찾고, 분사의 의미상 주어가 누구인지 찾습니다.',
      '의미상 주어가 중심 문장의 주어와 같으면 일반 분사구문인지, 다르면 자체 주어가 남은 구조인지 확인합니다.',
      '의미상 주어가 동작·상태의 주체인지, 동작을 받거나 결과 상태에 있는지 확인한 뒤 V-ing / p.p.의 관계 방향을 판단합니다.',
      '분사의 사건이 중심 사건보다 먼저인지 확인하고, 필요하면 Having + p.p. / Having been + p.p.를 판단합니다.',
      '부정이면 Not이 무엇을 부정하는지, 접속사가 남아 있다면 어떤 관계를 분명하게 하는지 확인합니다. with + O + 분사라면 O와 분사의 작은 주어-서술 관계를 확인합니다.',
      '관용적 분사 표현이라면 화자의 관점·판단·화제 기능으로 읽습니다. 마지막에 시간·이유·동시 상황 등 문맥에 맞게 자연스럽게 해석합니다.',
      '한 줄 정리 : 중심 문장 → 의미상 주어 → 관계 방향 → 시간의 앞뒤 → 자체 주어·부정·접속사 → 자연스러운 해석 순서로 보면 분사구문 전체가 하나의 체계로 연결됩니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: [
          '중심 문장',
          '의미상 주어',
          '관계 방향',
          '시간의 앞뒤',
          '자체 주어·부정·접속사',
          '해석',
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52u-a1',
        prompt: 'walking의 의미상 주어는 누구인가?',
        sentence: 'Walking through the park, Mina listened to music.',
        options: ['the park', 'Mina', 'music', '알 수 없다'],
        correctIndex: 1,
        explanation: 'walking의 의미상 주어는 중심 문장의 주어 Mina입니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a2',
        prompt: 'Joon과 surprised의 관계로 가장 알맞은 것은?',
        sentence: 'Surprised by the result, Joon said nothing.',
        options: [
          'Joon이 다른 사람을 놀라게 한다',
          'result가 Joon을 꾸민다',
          'Joon이 놀라게 된 쪽이다',
          'surprised가 과거시제이다',
        ],
        correctIndex: 2,
        explanation: 'Joon은 surprise하는 쪽이 아니라 놀라게 된 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a3',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Having finished the report, Mina sent it to her teacher.',
        options: [
          'finished와 sent는 반드시 동시에 일어난다',
          'report가 sent의 주어이다',
          'Having finished는 미래 사건을 나타낸다',
          '보고서를 끝낸 일이 보내는 일보다 먼저이다',
        ],
        correctIndex: 3,
        explanation: 'Having finished는 보고서를 끝낸 일이 sent보다 먼저라는 관계를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a4',
        prompt: 'Having been chosen을 사용한 이유는?',
        sentence: 'Having been chosen as the leader, Joon thanked his teammates.',
        options: [
          'Joon이 선택하는 주체이고 선택과 감사가 동시에 일어나기 때문이다',
          'Joon이 먼저 선택받은 뒤 감사했기 때문이다',
          'leader가 Joon을 선택하기 때문이다',
          'chosen이 현재시제이기 때문이다',
        ],
        correctIndex: 1,
        explanation: 'Joon이 먼저 선택받은 수동 사건 뒤에 감사한 사건이 이어집니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a5',
        prompt: 'Not의 역할은?',
        sentence: 'Not knowing the answer, I asked my teacher.',
        options: [
          'knowing의 동작·상태를 부정한다',
          '중심 동사 asked만 따로 부정한다',
          '목적어 teacher만을 따로 부정한다',
          'knowing의 현재시제를 과거로 바꾼다',
        ],
        correctIndex: 0,
        explanation: 'Not은 knowing이라는 동작·상태 전체를 부정합니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a6',
        prompt: 'the weather를 남긴 이유는?',
        sentence: 'The weather being cold, Mina wore a coat.',
        options: [
          'coat를 꾸미기 위해서이다',
          'being을 현재진행형으로 만들기 위해서이다',
          'cold의 대상과 wore의 주어가 서로 다르기 때문이다',
          '모든 분사구문에는 명사 주어가 반드시 필요하기 때문이다',
        ],
        correctIndex: 2,
        explanation: 'cold의 대상 the weather와 wore의 주어 Mina가 다르므로 자체 주어를 남깁니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a7',
        prompt: 'the windows와 closed의 관계는?',
        sentence: 'With the windows closed, the room became warm.',
        options: [
          'the windows가 닫힌 상태에 있다',
          'the windows가 room을 닫는다',
          'closed가 과거시제를 나타낸다',
          'room이 close의 행동을 한다',
        ],
        correctIndex: 0,
        explanation: 'the windows는 close의 동작을 받거나 닫힌 결과 상태에 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-a8',
        prompt: 'generally speaking의 기능은?',
        sentence: 'Generally speaking, regular exercise is good for your health.',
        options: [
          'regular exercise가 speak의 주어이다',
          '현재진행형을 만든다',
          'exercise를 꾸미는 현재분사이다',
          '“일반적으로 말하면”이라는 화자의 관점을 덧붙인다',
        ],
        correctIndex: 3,
        explanation: 'generally speaking은 중심 문장의 주어와 직접 연결하지 않는 관용적 관점 표현입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념유형 B · 전체를 한 번에 판단하기',
    paragraphs: [
      '개별 형태만 묻지 말고 의미상 주어, 관계 방향, 시간 선후, 일반/독립분사구문, with 구문, 관용 표현을 서로 비교합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52u-b1',
        prompt: '가장 자연스럽게 연결되는 분사구문은?',
        sentence: 'Because Mina was tired, she went to bed early.',
        options: [
          'Tired Mina, she went to bed early.',
          'Feeling tired, Mina went to bed early.',
          'Mina feeling tired, she went to bed early.',
          'Having tired, Mina went to bed early.',
        ],
        correctIndex: 1,
        explanation: 'Mina가 feel과 go의 주체이므로 Feeling tired로 자연스럽게 압축할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b2',
        prompt: 'Being icy, I drove slowly.로 바꾸면 문제가 되는 가장 중요한 이유는?',
        sentence: 'Because the road was icy, I drove slowly.',
        options: [
          '문두의 Being은 형용사 icy와 함께 써도 분사형이 결코 될 수 없기 때문이다',
          '중심 문장 I drove slowly가 아직 완전한 한 문장이 아니기 때문이다',
          'being icy의 주체가 I로 연결되어 원래 의미가 달라질 수 있기 때문이다',
          '이 문장의 형용사 icy는 동사처럼 언제나 직접 목적어가 꼭 필요하기 때문이다',
        ],
        correctIndex: 2,
        explanation: 'being icy의 주어가 중심 문장의 I로 연결되면 원래 “도로가 얼었다”는 뜻이 달라집니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b3',
        prompt: 'Having seen the movie before에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Having seen the movie before, Mina knew the ending.',
        options: [
          '영화를 본 일이 결말을 아는 상태보다 먼저이다',
          'Mina가 movie에게 보인 쪽이다',
          'Having은 현재진행형이다',
          '두 사건의 주어가 다르다',
        ],
        correctIndex: 0,
        explanation: '영화를 본 사건이 결말을 아는 상태보다 먼저입니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b4',
        prompt: '중심 문장의 주어가 분사의 동작을 받거나 결과 상태에 있는 문장은?',
        sentence: '받는 쪽',
        options: [
          'Knowing the answer, Mina raised her hand.',
          'Walking home, Mina called her friend.',
          'Seeing the light, Mina stopped.',
          'Shocked by the news, Mina sat down.',
        ],
        correctIndex: 3,
        explanation: 'Mina가 shock의 동작을 받는 관계이므로 p.p.가 사용됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b5',
        prompt: '자체 주어가 남은 독립분사구문은?',
        sentence: '독립분사구문',
        options: [
          'While walking home, I listened to music.',
          'The meeting being over, everyone left the room.',
          'Not knowing the answer, I stayed quiet.',
          'Having finished the work, Mina went home.',
        ],
        correctIndex: 1,
        explanation: 'the meeting이 being over의 자체 주어이고 everyone은 left의 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b6',
        prompt: 'with + O + 분사의 관계를 올바르게 설명한 것은?',
        sentence: 'with + O + 분사',
        options: [
          'with 뒤의 O는 언제나 중심 문장의 목적어이다',
          'V-ing와 p.p.는 모두 시제를 나타낸다',
          'with 뒤의 O와 분사가 작은 주어-서술 관계를 만든다',
          'with가 있으면 분사의 의미상 주어를 확인할 필요가 없다',
        ],
        correctIndex: 2,
        explanation: 'with 뒤의 O와 분사가 작은 주어-서술 관계를 만듭니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b7',
        prompt: '이 설명에 대한 판단은?',
        sentence: '현재분사의 현재, 과거분사의 과거는 문장의 현재시제·과거시제를 직접 뜻한다.',
        options: [
          'O. 이름에 현재와 과거가 들어가기 때문이다',
          'O. V-ing는 항상 현재 사건이다',
          'X. p.p.만 시제와 무관하다',
          'X. 분사 형태 자체는 독립된 시제를 담당하지 않는다',
        ],
        correctIndex: 3,
        explanation: '분사의 현재/과거라는 이름은 문장의 시제를 직접 표시한다는 뜻이 아닙니다.',
      ),
      GrammarMcProblem(
        id: 'd52u-b8',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence:
            'Walking through the park, I saw a boy riding a bike with his helmet fastened.',
        options: [
          'Walking, riding, fastened가 모두 분사구문이다',
          'Walking은 분사구문, riding과 fastened는 보어',
          'riding만 분사구문이고 나머지는 시제 동사이다',
          'fastened의 의미상 주어는 I이다',
        ],
        correctIndex: 1,
        explanation:
            'Walking은 분사구문, riding은 지각동사의 목적격보어, fastened는 with + O + p.p.의 상태 관계입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '분사구문의 형태를 먼저 고르지 않습니다. 완전한 문장 안에서 의미상 주어 → 관계 방향 → 시간의 앞뒤 → 자체 주어와 부가 관계를 차례로 판단한 뒤, 그 판단을 해석과 작문으로 연결합니다.',
    ],
  ),
];
