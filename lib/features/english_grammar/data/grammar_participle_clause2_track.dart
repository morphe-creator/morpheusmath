import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 분사구문2 · 분사의 방향과 시간
/// 원고: Downloads/앱맵70__68_분사구문2_내용정리_개선본_v3.docx
/// 맵 unitIndex 70 · IDs: E-GR-D-52S-T/P
/// Word 헤더 앱 맵 68 · E-GR-B-51 는 쓰지 않음.

const grammarParticipleClause2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52S-T',
    unitIndex: 70,
    kind: GrammarNodeKind.theory,
    titleKo: '70 분사구문2',
    subtitleKo: '분사의 방향과 시간 · 누가 하고, 누가 받고, 무엇이 먼저인가?',
    goalKo:
        '중심 문장의 주어와 분사의 관계를 보고 V-ing와 p.p.를 구별합니다. '
        'p.p. 분사구문에서 중심 문장의 주어가 받은 행동이나 결과 상태를 어떻게 나타내는지 이해합니다. '
        '분사구문의 사건이 중심 사건보다 먼저 일어났음을 완료형 분사구문(Having + p.p.)으로 분명히 나타내는 이유를 이해합니다. '
        'Not과 완료형 수동 분사구문(Having been + p.p.)까지 연결하여 능동·수동과 시간 관계를 함께 읽습니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52S-P',
    unitIndex: 70,
    kind: GrammarNodeKind.practice,
    titleKo: '70 연습문제',
    subtitleKo: 'V-ing · p.p. · 완료형 분사구문 작문',
    goalKo:
        '주체인지 받는 쪽인지, 같은 때인지 먼저인지를 보고 '
        'V-ing · p.p. · 완료형 분사구문(Having + p.p.)을 골라 문장을 세웁니다.',
  ),
];

const d52sGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '의미상 주어',
    definition: '분사의 동작·상태를 실제로 담당하는 대상. 일반적인 분사구문에서는 보통 중심 문장의 주어와 같습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'V-ing',
    definition: '동사의 -ing형 분사. 이 단원에서는 중심 문장의 주어가 그 동작·상태의 주체인지 확인합니다.',
  ),
  GrammarGlossaryEntry(
    term: 'p.p.',
    definition: '과거분사 형태. 중심 문장의 주어가 그 동작을 받거나 결과 상태에 있는지 확인합니다.',
  ),
  GrammarGlossaryEntry(
    term: '완료형 분사구문',
    definition: 'Having + p.p. 형태. 분사구문의 사건이 중심 사건보다 먼저 일어났음을 분명히 나타냅니다. 과거시제를 만드는 형태가 아니다.',
  ),
  GrammarGlossaryEntry(
    term: '완료형 수동 분사구문',
    definition: 'Having been + p.p. 형태. 앞선 일이면서 수동 관계일 때입니다. Having been chosen as the captain, Mina thanked her teammates.',
  ),
];

final d52sTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '중심 문장의 주어와 분사의 관계를 보고 V-ing와 p.p.를 구별합니다.',
      'p.p. 분사구문에서 중심 문장의 주어가 받은 행동이나 결과 상태를 어떻게 나타내는지 이해합니다.',
      '분사구문의 사건이 중심 사건보다 먼저 일어났음을 완료형 분사구문(Having + p.p.)으로 분명히 나타내는 이유를 이해합니다.',
      'Not과 완료형 수동 분사구문(Having been + p.p.)까지 연결하여 능동·수동과 시간 관계를 함께 읽습니다.',
      '한 줄 정리 : 중심 문장의 주어가 분사의 동작·상태의 주체인지, 동작을 받거나 결과 상태에 있는지를 먼저 보고, 이어서 그 사건이 중심 사건과 비슷한 때인지 더 먼저인지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이전 단원의 핵심',
    paragraphs: [
      '분사구문1에서는 부사절의 부수적인 정보를 더 간결하게 표현할 때 먼저 중심 문장의 주어와 분사의 의미상 주어가 같은지 확인했습니다.',
      '<<Walking home, I met my teacher.>>  →  walking의 의미상 주어와 met의 주어는 모두 I입니다. Walking은 현재시제가 아니라 met이 보여 주는 과거 상황에 덧붙은 분사구문입니다.',
      '<<Feeling tired, she went to bed early.>>  →  feeling의 의미상 주어는 she입니다. tired는 she의 상태를 설명하며, Feeling 자체를 현재시제로 읽지 않습니다.',
      '두 절의 주어가 다르면 일반적인 분사구문으로 함부로 줄이지 않았고, 선후 관계를 분명히 보여 주어야 할 때는 접속사를 남기거나 완전한 부사절을 유지할 수 있었습니다.',
      '한 줄 정리 : 일반적인 분사구문에서는 분사의 의미상 주어가 중심 문장의 주어와 같고, 분사 자체의 시제 대신 중심 문장과 문맥을 통해 시간 관계를 읽습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. V-ing와 p.p. · 모양보다 중심 주어와의 관계를 읽기',
    paragraphs: [
      '<<Because Mina knew the answer, she raised her hand.>>  →  Mina가 know의 동작·상태 주체입니다.',
      '<<Knowing the answer, Mina raised her hand.>>  →  Mina → know이므로 V-ing를 사용합니다.',
      '<<Because Mina was surprised by the news, she said nothing.>>  →  Mina는 surprise의 행동을 받는 쪽입니다.',
      '<<Surprised by the news, Mina said nothing.>>  →  Mina ← surprise이므로 p.p. 관계로 읽습니다.',
      'V-ing를 무조건 “능동”, p.p.를 무조건 “수동”이라고 번역하는 것보다 중심 문장의 주어와 분사의 관계를 먼저 확인하는 것이 중요합니다. Knowing처럼 상태를 나타내는 V-ing도 있고, Tired처럼 p.p. 모양이 형용사적 상태로 굳어진 경우도 있습니다.',
      '참고 : ‘현재분사’의 ‘현재’와 ‘과거분사’의 ‘과거’는 이 자리에서 문장의 현재시제·과거시제를 뜻하지 않습니다. 분사형 자체는 독립된 시제를 표시하지 않습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '관계 질문',
        afterParagraphIndex: 3,
        headers: ['형태', '질문', '예문'],
        rows: [
          [
            'V-ing',
            '중심 주어가 V하는가?',
            'Knowing the answer, Mina raised her hand.',
          ],
          [
            'p.p.',
            '중심 주어가 V되는가, V된 상태인가?',
            'Surprised by the news, Mina said nothing.',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-a1',
        prompt: 'seeing의 주체는 누구인가?',
        sentence: 'Seeing the smoke, Mina called the fire station.',
        options: ['the smoke', 'Mina', 'the fire station', '알 수 없다'],
        correctIndex: 1,
        explanation: 'Mina가 see의 주체입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a2',
        prompt: 'Joon과 surprised의 관계로 가장 알맞은 것은?',
        sentence: 'Surprised by the question, Joon stayed silent.',
        options: [
          'Joon이 질문을 놀라게 한다',
          'Joon이 surprise와 관계없다',
          'Joon이 놀라게 된 쪽이다',
          'surprised가 과거시제이다',
        ],
        correctIndex: 2,
        explanation: 'Joon이 놀라게 된 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a3',
        prompt: '현재분사와 과거분사의 이름에 들어 있는 현재·과거는?',
        sentence: '시제 이름',
        options: [
          '분사의 현재·과거는 문장 시제를 그대로 직접 나타낸다고 본다',
          '분사의 형태 이름이며 문장의 시제와 같다고 볼 수 없다',
          '현재분사는 언제나 현재, 과거분사는 언제나 과거를 뜻한다',
          '그 현재·과거 이름이 주절의 시제를 직접 바꾸어 놓는다',
        ],
        correctIndex: 1,
        explanation: '형태 이름이며 문장의 시제와 같다고 볼 수 없습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. p.p. 분사구문은 어떻게 만들어질까?',
    paragraphs: [
      'p.p. 분사구문을 이해할 때는 be동사를 지우는 과정보다, 완전한 부사절에서 중심 문장의 주어와 p.p.가 어떤 관계를 이루는지 먼저 확인하는 것이 중요합니다.',
      '<<Because Mina was surprised by the news, Mina said nothing.>>  →  두 절의 주어는 Mina로 같습니다. Mina는 surprise의 행동을 하는 쪽이 아니라 받는 쪽입니다.',
      '① 두 절의 주어가 같은지 확인합니다. → Mina = Mina',
      '② 중심 주어 Mina와 surprise의 관계를 확인합니다. → Mina ← surprise',
      '③ 반복되는 접속사와 주어를 줄이고, 받은 행동·상태를 나타내는 p.p.를 남깁니다.',
      '④ <<Surprised by the news, Mina said nothing.>>이 됩니다.',
      '<<Because Mina was exhausted after the trip, she went straight to bed.>>',
      '<<Exhausted after the trip, Mina went straight to bed.>>  →  exhausted는 중심 주어 Mina가 놓인 상태를 설명합니다.',
      '주의 : “be동사가 보이면 무조건 지운다”고 암기해서는 안 됩니다. 중요한 것은 중심 문장의 주어와 p.p.의 관계가 자연스럽게 이어지고, 받은 행동이나 결과 상태가 분명하게 남는지 확인하는 것입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        afterParagraphIndex: 1,
        steps: ['주어가 같은가', '받는가 / 상태인가', '접속사·주어를 줄임', 'p.p.를 남김'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. p.p.는 “당했다”로만 해석할까?',
    paragraphs: [
      '<<Surprised by the result, the students became quiet.>>  →  students는 surprise의 행동을 받은 쪽이며, 놀란 상태가 이어집니다.',
      '<<Exhausted after the trip, Mina went straight to bed.>>  →  exhausted는 Mina가 매우 지친 결과 상태에 있음을 나타냅니다.',
      '<<Encouraged by her teacher, Mina tried the problem again.>>  →  Mina는 encourage의 행동을 받은 쪽이고, 그 결과 다시 시도합니다.',
      '한 줄 정리 : p.p.는 중심 주어가 어떤 행동을 받은 관계뿐 아니라, 그 결과 어떤 상태에 놓여 있는지도 나타낼 수 있습니다. “~당했다”로만 기계적으로 번역하지 않고 문맥에 맞게 자연스럽게 읽습니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '받은 행동과 결과 상태',
        afterParagraphIndex: 2,
        headers: ['예문', '관계', '읽기'],
        rows: [
          [
            'Surprised by the result, the students became quiet.',
            'students ← surprise',
            '받은 행동 + 놀란 상태',
          ],
          [
            'Exhausted after the trip, Mina went straight to bed.',
            'Mina의 상태',
            '지친 결과 상태',
          ],
          [
            'Encouraged by her teacher, Mina tried the problem again.',
            'Mina ← encourage',
            '격려를 받고 다시 시도',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-a4',
        prompt: 'exhausted가 설명하는 대상은?',
        sentence: 'Exhausted after the trip, Mina went straight to bed.',
        options: ['the trip', 'bed', 'Mina', 'straight'],
        correctIndex: 2,
        explanation: 'exhausted가 설명하는 대상은 Mina입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a5',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Surprised by the result, the students became quiet.',
        options: [
          'students가 놀란 쪽이 아니라 result를 직접 놀라게 한다',
          'surprised가 상태 분사가 아니라 문장의 과거시제를 만든다고 본다',
          'students가 surprise의 행동을 받고 놀란 상태에 놓인다',
          'students가 아니라 quiet이 surprised의 주어라고 보는 것이다',
        ],
        correctIndex: 2,
        explanation: 'students가 surprise의 행동을 받고 놀란 상태에 놓입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a6',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Encouraged by her teacher, Mina tried the problem again.',
        options: [
          'Mina가 격려를 받은 것이 아니라 teacher를 격려한다',
          'Encouraged가 주절의 현재시제를 만드는 말이라고 본다',
          'teacher가 tried의 주어이고 Mina는 대상이라고 본다',
          'Mina가 격려를 받은 쪽이며 그 결과 다시 시도한다',
        ],
        correctIndex: 3,
        explanation: 'Mina가 격려를 받은 쪽이며 그 결과 다시 시도합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 완료형 분사구문(Having + p.p.)',
    paragraphs: [
      '<<Walking home, I listened to music.>>  →  걷기와 음악 듣기는 같은 시간대의 상황으로 자연스럽게 읽힙니다.',
      '<<After Mina finished her homework, she went outside.>>  →  after가 숙제를 끝낸 일이 먼저라는 관계를 직접 밝혀 줍니다.',
      '<<After finishing her homework, Mina went outside.>>  →  after를 남긴 채 선후 관계를 분명하게 유지할 수 있습니다.',
      '<<Having finished her homework, Mina went outside.>>  →  완료형 분사구문 Having finished her homework는 숙제를 끝낸 일이 밖으로 나간 일보다 먼저였음을 분명하게 나타냅니다.',
      '단순 V-ing도 문맥에 따라 먼저 일어난 일을 나타낼 수 있습니다. 그러나 두 사건의 선후 관계를 분명하게 보여 주고 싶다면 after를 남기거나 완료형 분사구문(Having + p.p.)을 사용할 수 있습니다.',
      '<<Having finished the report, he sent it to his manager.>>  →  finish가 send보다 먼저 일어났습니다.',
      '<<Having seen the movie before, Mina knew the ending.>>  →  영화를 본 일이 결말을 알고 있는 상황보다 먼저입니다.',
      '원래 문장의 시제가 반드시 had + p.p.여야만 완료형 분사구문이 되는 것은 아닙니다. 원래 시제 모양을 외워 바꾸기보다, 두 사건 중 분사구문의 사건이 먼저인지 확인하는 것이 핵심입니다.',
      '한 줄 정리 : 완료형 분사구문(Having + p.p.)은 과거시제를 만드는 형태가 아니라, 분사구문의 사건이 중심 사건보다 먼저 일어났음을 분명하게 나타내는 구조입니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 때인가, 더 먼저인가',
        afterParagraphIndex: 3,
        headers: ['표현', '시간 관계'],
        rows: [
          ['Walking home, I listened to music.', '같은 시간대의 상황'],
          ['After finishing her homework, Mina went outside.', 'after가 선후를 남김'],
          [
            'Having finished her homework, Mina went outside.',
            '완료형 분사구문이 선후를 분명히 함',
          ],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-a7',
        prompt: '먼저 일어난 사건은?',
        sentence: 'Having finished the report, Joon sent it to his manager.',
        options: [
          '보고서를 끝낸 일',
          '관리자에게 보낸 일',
          '두 사건이 반드시 동시에 일어남',
          '문장만으로는 어떤 관계도 알 수 없음',
        ],
        correctIndex: 0,
        explanation: '보고서를 끝낸 일이 보낸 일보다 먼저입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a8',
        prompt: '완료형 분사구문 Having finished the report가 나타내는 관계는?',
        sentence: 'Having finished the report, Joon sent it to his manager.',
        options: [
          '선후 관계가 아니라 시제와 상관없이 항상 현재완료만을 바로 뜻한다',
          '보고서를 끝낸 일이 보내는 일보다 먼저 일어났음을 분명히 한다',
          '끝낸 일의 순서가 아니라 주절의 과거시제를 현재시제로만 바꾼다',
          '먼저 끝낸 능동이 아니라 보고서를 받은 수동 관계만 나타낸다고 본다',
        ],
        correctIndex: 1,
        explanation: '보고서를 끝낸 일이 보내는 일보다 먼저임을 분명히 합니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a9',
        prompt: 'after가 하는 일로 가장 알맞은 것은?',
        sentence: 'After finishing her homework, Mina went outside.',
        options: [
          'after가 Mina를 finishing의 목적어로 만들어 준다',
          'after가 finishing을 과거시제 동사로 바꾸어 준다',
          '숙제를 끝낸 일이 먼저라는 시간 관계를 분명하게 남긴다',
          'after가 outside를 꾸미는 형용사처럼 쓰인다고 본다',
        ],
        correctIndex: 2,
        explanation: '선후 관계를 분명하게 남깁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–6. 완료형 수동 분사구문 · Not + 분사',
    paragraphs: [
      '<<After Mina had been chosen as the captain, she thanked her teammates.>>  →  Mina는 선택받은 사람이고, 선택된 일이 감사한 일보다 먼저입니다.',
      '<<Having been chosen as the captain, Mina thanked her teammates.>>  →  완료형 수동 분사구문 Having been chosen as the captain은 선택받은 수동 관계와 그 일이 감사보다 먼저라는 시간 관계를 함께 나타냅니다.',
      '앞선 일과 수동 관계가 동시에 필요하면 두 정보를 모두 남깁니다. “중심 주어가 그 행동을 받는가?”와 “그 일이 중심 사건보다 먼저인가?”를 차례로 판단합니다.',
      '<<Not knowing the answer, I asked my teacher.>>  →  not이 knowing이라는 동작·상태 자체를 부정하므로 분사 앞에 놓입니다.',
      '<<Not having finished the work, I stayed at the office.>>  →  not은 having finished 전체를 부정하며, 일이 아직 완료되지 않았다는 상태가 중심 사건보다 앞서 존재합니다.',
      '한 줄 정리 : 부정은 분사구문의 동작·상태 전체를 부정하므로 일반적으로 Not을 분사 앞에 둡니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-a10',
        prompt: 'Joon과 invite의 관계는?',
        sentence: 'Having been invited to the ceremony, Joon prepared a short speech.',
        options: [
          'Joon이 다른 사람을 초대한다',
          'Joon이 초대받은 쪽이다',
          'Joon이 ceremony를 초대한다',
          'invite가 미래시제이다',
        ],
        correctIndex: 1,
        explanation: 'Joon이 초대받은 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a11',
        prompt: 'not이 부정하는 것은?',
        sentence: 'Not knowing the answer, I asked my teacher.',
        options: ['my teacher', 'asked my teacher', 'the answer', 'knowing the answer'],
        correctIndex: 3,
        explanation: 'not은 분사구문의 내용 자체를 부정합니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-a12',
        prompt: '구조를 가장 잘 설명한 것은?',
        sentence: 'Having been warned about the storm, we stayed inside.',
        options: [
          '앞선 사건 + 수동 관계',
          '동시 사건 + 능동 관계',
          '현재시제 + 목적격보어',
          '과거시제 + 동명사',
        ],
        correctIndex: 0,
        explanation: '완료형 수동 분사구문은 앞선 사건과 수동 관계를 함께 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 해석의 순서 · 관계를 복원하기',
    paragraphs: [
      '형태를 바로 번역하지 말고, 중심 주어와 분사의 관계를 먼저 복원합니다.',
      '<<Seeing the dog, Mina stopped.>>  →  ① 중심 주어는 Mina  ② Mina가 see의 주체  ③ 문맥에서 시간·계기 관계.',
      '<<Surprised by the news, Mina said nothing.>>  →  ① 중심 주어는 Mina  ② Mina가 surprise를 받는 쪽  ③ 문맥에서 이유 관계.',
      '<<Having finished her homework, Mina went outside.>>  →  ① 중심 주어는 Mina  ② Mina가 finish의 주체  ③ finish가 go보다 먼저.',
      '<<Having been invited to the party, Mina bought a gift.>>  →  ① 중심 주어는 Mina  ② Mina가 invite를 받는 쪽  ③ 초대가 선물 구매보다 먼저.',
      '참고 : 분사구문이 문장 앞에서 상황을 먼저 제시할 때는 보통 뒤에 쉼표를 두고 중심 문장을 이어 줍니다. 분사구문은 문장 뒤에 올 수도 있습니다. <<I walked home, listening to music.>>',
      '시간·이유·선후만이 전부가 아닙니다. 문맥에 따라 조건이나 양보로 읽힐 수도 있습니다. <<Turning left, you will see the station.>>은 ‘돌면’이라는 조건, <<Worn by anyone, the coat looks nice.>>는 ‘누가 입어도’라는 양보에 가깝습니다. 앞 단원에서 본 것처럼, 별도의 공식으로 외우기보다 관계를 문맥에서 가립니다.',
      '한 줄 정리 : 중심 주어와 분사의 관계를 복원한 뒤, 시간·이유·선후·조건·양보를 문맥에서 읽습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        afterParagraphIndex: 0,
        steps: ['중심 주어', '하는가 / 받는가', '같은 때 / 먼저', '문맥 해석'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 최종 판단 순서',
    paragraphs: [
      '중심 문장의 주어와 핵심 동사를 먼저 찾고, 분사구문의 의미상 주어가 중심 문장의 주어와 같은지 확인합니다.',
      '중심 주어가 분사의 동작·상태의 주체인지, 동작을 받거나 결과 상태에 있는지 확인합니다.',
      '주체 관계라면 V-ing, 수동·결과 상태라면 p.p. 관계를 먼저 봅니다.',
      '분사구문의 사건이 중심 사건과 비슷한 때인지, 더 먼저 일어났는지 확인합니다.',
      '앞선 완료를 분명히 나타내야 하면 완료형 분사구문(Having + p.p.)을, 앞선 사건이 수동이면 완료형 수동 분사구문(Having been + p.p.)을 사용할 수 있습니다.',
      '분사구문의 내용을 부정할 때는 Not을 분사 앞에 둡니다. 마지막으로 시간·이유·동시 상황·조건·양보 등 문맥에 맞게 자연스럽게 해석합니다.',
      '한 줄 정리 : 중심 주어 → 하는가/받는가 → 같은 때인가/먼저인가 → 부정인가를 순서대로 확인하면 분사구문의 형태와 해석을 함께 판단할 수 있습니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['중심 주어', '관계 방향', '시간의 앞뒤', '부정 여부'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-b1',
        prompt: 'seeing의 의미상 주어는?',
        sentence: 'Seeing the smoke, Mina called the fire station.',
        options: ['the smoke', 'Mina', 'the fire station', '알 수 없다'],
        correctIndex: 1,
        explanation: 'Mina가 see의 의미상 주어입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b2',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Surprised by the question, Joon stayed silent.',
        options: [
          'Joon이 질문을 놀라게 했다',
          'surprised는 과거시제이다',
          'question이 stayed의 주어이다',
          'Joon이 놀라게 된 쪽이다',
        ],
        correctIndex: 3,
        explanation: 'Joon이 놀라게 된 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b3',
        prompt: '완료형 분사구문이 나타내는 핵심 관계는?',
        sentence: 'Having finished her homework, Mina went outside.',
        options: [
          '숙제를 끝낸 일이 밖으로 나간 일보다 먼저이다',
          '두 사건이 반드시 동시에 일어난다',
          'Mina가 수동 관계이다',
          'outside가 homework를 꾸민다',
        ],
        correctIndex: 0,
        explanation: '숙제를 끝낸 일이 밖으로 나간 일보다 먼저입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b4',
        prompt: '다음 설명으로 알맞은 것은?',
        sentence: 'Having been chosen as the captain, Mina thanked her teammates.',
        options: [
          'Mina가 다른 사람을 주장으로 선택했다',
          'chosen이 현재시제이다',
          'Mina가 선택받았고 그 일이 감사보다 먼저이다',
          'thanked가 분사이다',
        ],
        correctIndex: 2,
        explanation: 'Mina가 선택받았고 그 일이 감사보다 먼저입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b5',
        prompt: '현재분사의 “현재”에 대한 설명으로 알맞은 것은?',
        sentence: '현재분사',
        options: [
          '현재분사의 현재는 항상 그 문장의 현재시제를 나타낸다',
          '형태 이름이며 문장의 현재시제를 직접 뜻하지 않는다',
          '현재분사는 항상 현재진행 시제를 만드는 형태라고 본다',
          '현재분사가 있으면 주절 동사를 현재시제로 바꾼다고 본다',
        ],
        correctIndex: 1,
        explanation: '형태 이름이며 문장의 현재시제를 직접 뜻하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b6',
        prompt: 'not의 위치가 보여 주는 원리는?',
        sentence: 'Not knowing the answer, I asked my teacher.',
        options: [
          '분사구문의 내용 자체를 부정하므로 분사 앞에 둔다',
          '분사구문의 내용이 아니라 주절의 주어 I만 부정한다',
          '답을 모르는 일이 아니라 teacher만을 부정한다',
          'asked의 과거시제만을 부정하려고 Not을 앞에 둔다',
        ],
        correctIndex: 0,
        explanation: '분사구문의 내용 자체를 부정하므로 분사 앞에 둡니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b7',
        prompt: 'after를 남긴 이유로 가장 알맞은 것은?',
        sentence: 'After finishing the report, Joon sent it to his manager.',
        options: [
          'finishing이라는 분사를 보통 명사로 만들기 위해서이다',
          '앞에 나온 주어인 Joon만을 문장에서 생략하기 위해서이다',
          '뒤에 있는 manager를 꾸미는 수식어로 쓰기 위해서이다',
          '보고서 완료가 먼저라는 시간 관계를 분명히 하기 위해서이다',
        ],
        correctIndex: 3,
        explanation: '선후 관계를 분명히 하기 위해서입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b8',
        prompt: 'nervous의 역할에 대한 설명으로 알맞은 것은?',
        sentence: 'Nervous, Joon spoke slowly.',
        options: [
          'Joon과 무관한 부사이다',
          '과거시제의 핵심 동사이다',
          'Joon의 상태를 설명한다',
          'slowly의 목적어이다',
        ],
        correctIndex: 2,
        explanation: 'nervous가 Joon의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b9',
        prompt: 'warned의 관계는?',
        sentence: 'Having been warned about the storm, we stayed inside.',
        options: [
          'we가 경고를 받은 쪽이다',
          'we가 storm을 경고한 쪽이다',
          'warned가 현재시제이다',
          'inside가 warned의 주어이다',
        ],
        correctIndex: 0,
        explanation: 'we가 경고를 받은 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-b10',
        prompt: '분사구문2를 판단하는 순서로 가장 알맞은 것은?',
        sentence: '판단 순서',
        options: [
          '시제 이름부터 보고 → 단어 뜻 → 주어 생략 순서로 판단한다',
          '먼저 번역하고 → 시제를 정한 뒤 → 접속사를 복원한다',
          '분사의 모양만 보고 → 뜻은 따지지 않고 무조건 번역한다',
          '중심 주어 → 관계 방향 → 시간의 앞뒤 → 부정 여부',
        ],
        correctIndex: 3,
        explanation: '중심 주어 → 관계 방향 → 시간의 앞뒤 → 부정 여부입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 형태와 관계를 판단하기',
    paragraphs: [
      '모양만 보고 고르지 말고, 중심 주어와 분사의 관계 방향, 그다음 사건의 시간 관계를 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-g1',
        prompt: '빈칸에 가장 알맞은 것은?',
        sentence: '___ by the sudden noise, the baby began to cry.',
        options: ['Surprising', 'Surprised', 'Having surprised', 'To surprise'],
        correctIndex: 1,
        explanation: '행동을 받는 the baby와 surprise의 관계이므로 Surprised가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g2',
        prompt: '가장 가까운 뜻의 문장은?',
        sentence: 'Having finished the report, Joon sent it to his manager.',
        options: [
          'While Joon was finishing the report, his manager sent it.',
          'Because the report finished Joon, he sent it.',
          'Joon sent the report before he finished it.',
          'After Joon finished the report, he sent it to his manager.',
        ],
        correctIndex: 3,
        explanation: 'Having finished는 보고서 완료가 발송보다 먼저임을 나타내므로 After절과 대응합니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g3',
        prompt: '자연스럽게 줄인 문장은?',
        sentence: 'Because Mina did not know the answer, she asked for help.',
        options: [
          'Not knowing the answer, Mina asked for help.',
          'Knowing not the answer, Mina asked for help.',
          'Not known the answer, Mina asked for help.',
          'Having not know the answer, Mina asked for help.',
        ],
        correctIndex: 0,
        explanation: '부정은 분사 앞에 두어 Not knowing으로 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g4',
        prompt: 'Mina와 choose의 관계는?',
        sentence: 'Having been chosen as the leader, Mina thanked everyone.',
        options: [
          'Mina가 everyone을 선택한다',
          'Mina가 choose와 무관하다',
          'Mina가 선택받은 쪽이다',
          'Mina가 leader를 선택한다',
        ],
        correctIndex: 2,
        explanation: 'Mina는 choose의 행동을 받는 쪽입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g5',
        prompt: '중심 문장의 주어가 분사의 동작 주체인 문장은?',
        sentence: '동작 주체',
        options: [
          'Surprised by the news, Mina said nothing.',
          'Knowing the answer, Mina raised her hand.',
          'Chosen as captain, Joon thanked the team.',
          'Warned about the storm, we stayed inside.',
        ],
        correctIndex: 1,
        explanation: 'Mina가 know의 동작·상태 주체이므로 Knowing이 능동 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g6',
        prompt: '완료형 분사구문(Having + p.p.)에 대한 설명으로 가장 알맞은 것은?',
        sentence: '완료형 분사구문',
        options: [
          '분사구문의 사건이 중심 사건보다 먼저임을 분명히 할 수 있다',
          '두 사건 중 먼저인지와 상관없이 항상 현재완료 시제만을 뜻한다',
          'Having 뒤 p.p.는 시제와 상관없이 항상 과거시제이다',
          'Having의 V-ing는 완료형이 아니라 항상 현재시제이다',
        ],
        correctIndex: 0,
        explanation: '완료형 분사구문은 분사구문의 사건이 중심 사건보다 먼저임을 분명하게 나타낼 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g7',
        prompt: 'after의 역할은?',
        sentence: 'After finishing her homework, Mina went outside.',
        options: [
          'after가 사람 Mina를 꾸미는 수식어가 된다',
          'after가 finishing을 동명사 명사로 바꾸어 준다',
          'after가 outside를 went의 목적어로 만들어 준다',
          '숙제 완료가 먼저라는 시간 관계를 분명하게 한다',
        ],
        correctIndex: 3,
        explanation: 'after가 선후 관계를 남깁니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g8',
        prompt: '앞선 사건과 수동 관계를 함께 나타내는 문장은?',
        sentence: '완료형 수동',
        options: [
          'Seeing the sign by the front door, I stopped and looked around.',
          'Having finished the work on my desk, I left the room quietly.',
          'Having been invited to the ceremony, Joon prepared a speech.',
          'Not knowing the answer to that hard question, I asked for help.',
        ],
        correctIndex: 2,
        explanation: '완료형 수동 분사구문은 앞선 사건과 수동 관계를 함께 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 상태·복원·해석의 출발점',
    paragraphs: [
      'p.p.의 상태, Not의 위치, 원래 부사절로 복원하기, 해석에서 가장 먼저 볼 것을 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52s-g9',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Nervous, Joon spoke slowly.',
        options: [
          'Nervous가 과거시제의 동사이다',
          'Nervous가 Joon의 상태를 설명한다',
          'slowly가 Nervous를 수식하는 주어이다',
          'Joon이 nervous라는 행동을 한다',
        ],
        correctIndex: 1,
        explanation: 'Nervous는 Joon의 상태를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g10',
        prompt: 'Not의 위치가 자연스러운 문장은?',
        sentence: 'Not의 위치',
        options: [
          'Knowing not the answer, I asked my teacher.',
          'Having not finished the work, I stayed late.',
          'Not the answer knowing, I asked my teacher.',
          'Not knowing the answer, I asked my teacher.',
        ],
        correctIndex: 3,
        explanation: 'Not은 knowing 앞에서 분사구문의 내용을 부정합니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g11',
        prompt: '완전한 부사절로 가장 자연스러운 것은?',
        sentence: 'Surprised by the result, the students became quiet.',
        options: [
          'Because the students were surprised by the result, they became quiet.',
          'Because the result surprised them at once, the students were quieting down.',
          'While the students surprised the result themselves, they became very quiet.',
          'After the result was quiet for a while, the students were surprised by it.',
        ],
        correctIndex: 0,
        explanation: '원래의 수동·상태 관계는 Because the students were surprised...로 복원할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g12',
        prompt: '시간 관계로 알맞은 것은?',
        sentence: 'Having seen the movie before, Mina knew the ending.',
        options: [
          '영화를 본 일과 결말을 아는 일이 반드시 동시에 일어났다',
          '결말을 안 뒤 영화를 보았다',
          '영화를 본 일이 먼저이고, 그 뒤 결말을 알고 있는 상태이다',
          '시간 관계를 전혀 나타낼 수 없다',
        ],
        correctIndex: 2,
        explanation: '영화를 본 일이 먼저이고 그 결과 결말을 알고 있는 상태가 뒤에 옵니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g13',
        prompt: '분사의 형태 이름과 시제를 올바르게 설명한 것은?',
        sentence: '현재분사 · 과거분사',
        options: [
          '현재분사라는 이름만 보고 그 문장 전체가 항상 현재시제라고 보아야 한다',
          '과거분사라는 이름만 보고 그 문장 전체가 항상 과거시제라고 보아야 한다',
          '현재분사와 과거분사의 이름이 문장의 현재·과거 시제를 직접 정한다고 본다',
          '현재분사·과거분사의 이름은 문장의 현재·과거 시제를 직접 뜻하지 않는다',
        ],
        correctIndex: 3,
        explanation: '분사 이름의 현재·과거는 문장 시제를 직접 뜻하지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g14',
        prompt: '자연스럽게 줄인 문장은?',
        sentence: 'Because Mina was exhausted after the trip, she went straight to bed.',
        options: [
          'Exhausting after the trip, Mina went straight to bed.',
          'Exhausted after the trip, Mina went straight to bed.',
          'Having exhaust the trip, Mina went straight to bed.',
          'Mina exhausted, the trip went to bed.',
        ],
        correctIndex: 1,
        explanation: 'exhausted가 Mina의 상태를 설명하므로 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52s-g15',
        prompt: '분사구문을 해석할 때 가장 먼저 확인할 내용은?',
        sentence: '해석의 출발점',
        options: [
          '중심 문장의 주어가 분사의 동작·상태와 어떤 관계인지 확인한다',
          '뜻을 읽기보다 먼저 알맞은 접속사 하나를 무조건 바로 복원한다',
          '-ing로 보이면 중심 관계와 상관없이 현재시제로 바로 번역한다',
          'p.p.로 보이면 중심 관계와 상관없이 과거시제로 바로 번역한다',
        ],
        correctIndex: 0,
        explanation: '해석은 중심 주어와 분사의 관계 방향을 먼저 확인하는 데서 시작합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '분사구문의 모양을 먼저 외우지 않습니다. 중심 문장의 주어가 분사의 동작·상태를 하는지 받는지, 그 사건이 중심 사건보다 먼저인지를 확인합니다. 그다음 V-ing · p.p. · 완료형 분사구문(Having + p.p.) · 완료형 수동 분사구문(Having been + p.p.)을 고릅니다.',
    ],
  ),
];
