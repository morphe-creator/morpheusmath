import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// D-57B 화법 (맵 85-1) · 완료진행형 다음, that의 다양한 역할 앞.
/// 표시 번호는 titleKo의 85-1. unitIndex는 기존 86 이후를 밀지 않도록 85를 유지합니다.
const grammarReportedSpeechLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-57B-T',
    unitIndex: 85,
    kind: GrammarNodeKind.theory,
    titleKo: '85-1 화법',
    subtitleKo: '직접·간접 · 시제 후퇴 · 평서·의문·명령',
    goalKo:
        '다른 사람의 말을 전할 때, 직접화법과 간접화법이 어떻게 다른지를 이해합니다. '
        '전달동사 say와 tell의 쓰임, 인칭·지시어·시간·장소가 바뀌는 이유, '
        '시제 후퇴와 예외, 평서문·의문문·명령문을 간접화법으로 바꾸는 방법을 배웁니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-57B-P',
    unitIndex: 85,
    kind: GrammarNodeKind.practice,
    titleKo: '85-1 연습문제',
    subtitleKo: '간접화법 작문',
    goalKo:
        '전달동사와 인칭·시제·부사 자리를 맞추어, 평서문·의문문·명령문을 간접화법으로 세웁니다.',
  ),
];

const d57bGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '직접화법',
    definition: '따옴표 안에 원래 말을 그대로 두는 전달. He said, "I am tired."',
  ),
  GrammarGlossaryEntry(
    term: '간접화법',
    definition:
        '전하는 사람 쪽에서 내용을 다시 정리해 말하는 전달. He said (that) he was tired.',
  ),
  GrammarGlossaryEntry(
    term: '전달동사',
    definition: '말을 전하는 동사. say는 내용에, tell / ask는 듣는 사람(목적어)과 함께 자주 씀',
  ),
  GrammarGlossaryEntry(
    term: '시제 후퇴',
    definition:
        '전달동사가 과거일 때, 원래 말의 시제를 전하는 시점에 맞게 한 칸 물리는 일. will → would',
  ),
  GrammarGlossaryEntry(
    term: '간접의문',
    definition:
        '전달동사 뒤에서 물음을 내용 절로 넣는 표현. if / whether 또는 의문사 + 평서 어순. 59에서 이미 배웠습니다.',
  ),
];

const d57bPractice = <GrammarMcProblem>[];

const d57bTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '앞에서 배운 85 완료진행형에서는 “어느 시점까지 일이 이어져 왔는가”를 시제로 나타냈습니다. 화법에서도 시점은 중요합니다. 다만 이번에는 기준이 두 개입니다. 하나는 “원래 말한 때”이고, 다른 하나는 “지금 그 말을 전하는 때”입니다.',
      '친구의 말을 다른 사람에게 전한다고 생각해 봅시다. 따옴표를 열고 그 말을 그대로 옮길 수도 있습니다. 이것을 직접화법이라고 합니다. 반대로, 내가 정리해서 “누가 이렇게 말했다”고 풀어 전할 수도 있습니다. 이것을 간접화법이라고 합니다.',
      '이 단원에서는 직접화법을 간접화법으로 바꿀 때 무엇이 달라지는지를 봅니다. 전달동사, 인칭, 지시어, 시간·장소, 시제, 그리고 평서문·의문문·명령문의 바꾸기입니다. 59 명사절접속사3에서 배운 간접의문(if / whether, 의문사 + 평서 어순)도 여기에서 다시 쓰입니다.',
      '한 줄 정리 : 화법은 다른 사람의 말을, 지금 전하는 상황에 맞게 다시 말하는 방법입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '먼저 쉬운 예를 봅시다.',
      '직접화법은 원래 말을 따옴표 안에 그대로 둡니다. <<He said, "I am tired.">>  →  그는 “나는 피곤하다”고 말했다. 그때 그 사람이 한 말이 생생하게 남습니다.',
      '간접화법은 그 내용을 전하는 사람 쪽에서 다시 말합니다. <<He said (that) he was tired.>>  →  그는 피곤하다고 말했다. 여기서 I가 he로, am이 was로 바뀌었습니다. 규칙을 먼저 외울 필요는 없습니다. 지금 전하는 입장에서 “누가, 언제 한 일인가?”만 물으면 됩니다. 말한 사람은 그 남자이므로 I가 he가 되고, 전달하는 동사 said가 과거이므로 am이 was가 됩니다.',
      '한 줄 정리 : 먼저 “누구의 말을, 언제 전하는가”를 확인하고, 그다음 인칭·시제·부사를 맞춥니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 왜 화법이 필요한가',
    paragraphs: [
      '이야기나 대화에서는 다른 사람이 한 말을 옮겨야 할 때가 많습니다. 그때마다 따옴표를 열고 목소리를 그대로 재현할 수도 있습니다. 하지만 내용을 이야기에 자연스럽게 풀어 전하는 편이 더 편한 때도 있습니다.',
      '<<Mina said, "I am tired.">>  →  미나가 “나는 피곤하다”고 말했다. 현장에 있는 것처럼, 그 말을 그대로 들려 주는 느낌입니다.',
      '<<Mina said (that) she was tired.>>  →  미나가 피곤하다고 말했다. 전하는 사람이 내용을 정리해 줍니다. 듣는 사람은 이야기의 흐름을 끊지 않고 이해할 수 있습니다.',
      '두 표현 가운데 하나만 옳은 것은 아닙니다. 직접화법은 생생함이 장점입니다. 간접화법은 전하는 사람이 내용을 정리해 주는 느낌이 있습니다. 이 단원에서는 간접화법으로 바꿀 때 무엇이 달라지는지를 중심으로 봅니다.',
      '한 줄 정리 : 화법을 고를 때는 형태보다, “그 말을 지금 어떻게 전하는 것이 자연스러운가?”를 먼저 생각합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 전달동사 say와 tell',
    paragraphs: [
      '말을 전하는 동사 가운데 가장 자주 쓰는 것이 say와 tell입니다. 둘 다 “말하다”로 옮기기 쉽지만, 쓰는 방법이 다릅니다. tell은 바로 뒤에 듣는 사람이 와야 합니다.',
      'say는 말한 내용에 초점이 있습니다. <<He said (that) he was tired.>> 듣는 사람을 나타낼 때는 <<He said to me that he was tired.>>처럼 to를 둡니다. said me that는 어색합니다.',
      '그래서 tell은 <<He told me (that) he was tired.>>처럼, 바로 뒤에 듣는 사람(목적어)을 둡니다. told that만 쓰고 목적어를 빼면, 누구에게 말했는지가 빠집니다.',
      '내용 절을 이끄는 that은 자주 생략됩니다. 하지만 that이 남아 있으면 “여기서부터 말한 내용이 시작된다”는 표시가 되어, 문장을 읽기가 더 분명해집니다. 다음 86단원에서는 that이 문장에서 어떤 역할들을 하는지 하나씩 정리합니다.',
      '한 줄 정리 : say는 말한 내용, tell은 “누구에게 + 내용”입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 인칭·지시어·시간·장소가 바뀌는 이유',
    paragraphs: [
      '간접화법에서 I, you, tomorrow, here 같은 말이 바뀌는 이유는 단순합니다. 가리키는 기준이 “원래 말한 사람”에서 “지금 전하는 사람”으로 옮겨 가기 때문입니다.',
      '예를 봅시다. <<He said, "I will call you tomorrow.">>  →  <<He said he would call me the next day.>> I는 말한 사람이므로 he가 됩니다. you는 그때 말을 듣던 사람이므로, 지금 전하는 장면에서는 me가 됩니다. tomorrow는 말한 날을 기준으로 한 “내일”입니다. 그래서 전하는 문장에서는 the next day가 자연스럽습니다.',
      '자주 바뀌는 말입니다. this → that, here → there, now → then, today → that day, yesterday → the day before, tomorrow → the next day, ago → before.',
      '또 한 예를 봅니다. <<She said, "My brother is here now.">>  →  <<She said her brother was there then.>> my는 말한 사람의 것이므로 her가 됩니다. here와 now는 그때 그 장소를 가리키므로 there와 then으로 바꿉니다.',
      '다만 모든 단어를 기계적으로 바꾸지는 않습니다. 전하는 지금에도 같은 사람, 같은 장소, 같은 날을 가리킨다면 그대로 두는 편이 자연스럽습니다. 먼저 “지금 누가, 어디서, 어느 날을 가리키는가?”를 묻습니다.',
      '한 줄 정리 : 인칭과 부사는 표를 외우기보다, 지금 전하는 상황에 맞게 다시 가리킵니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 시제 후퇴 — 왜 한 칸 물러서는가',
    paragraphs: [
      '전달동사가 과거이면, 원래 말의 시제를 한 칸 물러 두는 경우가 많습니다. 85에서 기준 시점이 바뀌면 시제 형태도 함께 바뀌었던 것과 비슷합니다. 여기서는 “말한 그때”를 “전하는 지금”에서 바라보기 때문입니다.',
      '현재는 과거로 바뀝니다. <<"I live in Seoul.">>  →  <<She said she lived in Seoul.>>',
      '현재완료와 과거는 과거완료로 바뀝니다. <<"I have finished.">> / <<"I bought a book.">>  →  <<She said she had finished.>> / <<Mina said she had bought a book.>>',
      'will은 would, can은 could, may는 might로 바뀝니다. <<"I will come.">>  →  <<They said they would come.>>  <<"I can swim.">>  →  <<He said he could swim.>>',
      'must는 과거의 의무로 옮길 때 had to가 자연스러운 경우가 많습니다. <<"I must go.">>  →  <<She said she had to go.>> musted는 쓰지 않습니다. 31-1에서 본 had to와 같습니다.',
      '한 줄 정리 : 전달동사가 과거이면, 원래 말의 시제를 전하는 시점에 맞게 한 칸 물러 두는 경우가 많습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 시제가 그대로인 경우',
    paragraphs: [
      '시제 후퇴는 언제나 적용하는 공식이 아닙니다. 그 내용이 전하는 지금도 그대로 맞다면, 현재형을 유지할 수 있습니다.',
      '먼저 불변의 진리입니다. <<The teacher said, "The earth is round.">>  →  <<The teacher said the earth is round.>> 지구가 둥글다는 사실은 지금 전할 때도 그대로입니다. 그래서 is를 두는 편이 자연스럽습니다. was를 쓰면 “그때만 그랬다”는 느낌이 생길 수 있습니다.',
      '지금도 유효한 습관이나 상태도 같습니다. <<She said, "I like coffee.">> 그리고 지금도 커피를 좋아한다면 <<She said she likes coffee.>>가 가능합니다. liked로 바꾸어도 문법은 맞습니다. 다만 “이제는 아닐 수도 있다”는 거리가 생깁니다.',
      '이유는 이렇습니다. 시제 후퇴는 시제를 무조건 한 칸 옮기는 기계가 아닙니다. “그 내용이 지금에도 그대로인가?”를 묻는 판단입니다. 이미 끝나 지난 일은 후퇴합니다. 지금도 성립하는 사실이나 습관은 현재형을 남길 수 있습니다.',
      '한 줄 정리 : 시제를 바꿀지, 그대로 둘지는 “지금에도 유효한가?”로 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '6. 평서문 — that절으로 내용을 잇다',
    paragraphs: [
      '평서문을 간접화법으로 바꾸면, 전달동사 뒤에 (that) + 절이 옵니다. that은 생략할 수 있습니다. 다만 that이 있으면 말한 내용이 어디서 시작되는지 표시해 줍니다.',
      '<<He said, "I am tired.">>  →  <<He said (that) he was tired.>>',
      '<<She told me, "I live in Seoul.">>  →  <<She told me (that) she lived in Seoul.>>',
      '따옴표와 쉼표, 그리고 따옴표 안 첫 글자의 대문자는 사라집니다. 내용이 하나의 절로 이어집니다. 느낌은 “그의 목소리를 그대로 재현한다”기보다, “그가 한 말을 내용으로 받아 적는다”에 가깝습니다.',
      '한 줄 정리 : 평서문의 간접화법은 say / tell + (that) + 절입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 의문문 — 59 간접의문과 잇기',
    paragraphs: [
      '59 명사절접속사3에서, 물음을 동사의 목적어로 넣을 때 의문 어순이 평서 어순으로 바뀐다는 점을 배웠습니다. 화법에서도 같습니다. 물음이 전달동사 뒤에 오는 내용 절이 되기 때문입니다.',
      'Yes / No 물음은 if 또는 whether로 잇습니다. <<He asked, "Are you ready?">>  →  <<He asked if I was ready.>> asked if was I ready처럼 의문 어순을 그대로 두면 어색합니다. 이미 내용 절이 되었는데, 다시 독립된 질문처럼 보이기 때문입니다.',
      '의문사가 있는 물음은 의문사를 앞에 두고, 그 뒤에 평서 어순을 둡니다. <<She asked, "Where do you live?">>  →  <<She asked where I lived.>> where did I live가 아닙니다. <<He asked, "What is your name?">>  →  <<He asked what my name was.>>',
      '이유는 이렇습니다. 간접의문은 이제 독립된 질문이 아닙니다. asked 뒤에 오는 내용 절입니다. 그래서 물음표도 사라지고, 어순은 보통 절처럼 평서로 돌아갑니다.',
      '한 줄 정리 : 의문의 간접화법은 if / whether 또는 의문사 + 평서 어순입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '8. 명령문 — tell / ask + 목적어 + to V',
    paragraphs: [
      '명령문은 절이 아니라 to부정사로 바꾸는 경우가 많습니다. 지시나 부탁의 내용이 “그 사람이 할 일”이 되기 때문입니다.',
      '<<"Be quiet.">>  →  <<He told me to be quiet.>>  <<"Please sit down.">>  →  <<She asked me to sit down.>> tell은 지시나 요구에 가깝고, ask는 부탁에 가깝습니다. 둘 다 바로 뒤에 목적어가 오고, 그다음 to + 원형이 옵니다.',
      '부정 명령은 not을 to 앞에 둡니다. <<"Don\'t open the door.">>  →  <<He told me not to open the door.>> told me to not open보다 not to가 자연스럽습니다.',
      '명령을 전할 때 say를 그대로 쓰면, 누구에게 말한 것인지가 빠지거나 문장이 어색해지는 경우가 많습니다. 그래서 명령을 전할 때는 told / asked + 목적어 + to V를 먼저 생각합니다.',
      '한 줄 정리 : 명령의 간접화법은 tell / ask + 목적어 + (not) to + 원형입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '9. 읽고 고르는 순서',
    paragraphs: [
      '1. 직접화법인가, 간접화법인가? 따옴표가 있으면 원래 말을 그대로 둔 문장입니다.',
      '2. 전달동사는 say인가, tell / ask인가? tell / ask라면 듣는 사람(목적어)이 있는지 확인합니다.',
      '3. 인칭·지시어·시간·장소가 지금 전하는 상황에 맞게 바뀌었는지 봅니다.',
      '4. 시제를 한 칸 물러야 하는가, 지금에도 유효해서 그대로 두는가?',
      '5. 평서문은 (that) + 절, 의문문은 if / whether 또는 의문사 + 평서 어순, 명령문은 (not) to + 원형입니다.',
      '한 줄 정리 : 전달동사와 문장 종류(절 / to V)를 먼저 확인하고, 그다음 인칭과 시제를 맞춥니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 A · 직접과 간접, 전달동사',
    paragraphs: ['짧게 판단해 봅시다. 정답은 선택 후 해설에서 확인합니다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57b-a1',
        prompt: '간접화법으로 자연스러운 것은?',
        sentence: 'He said, "I am tired."',
        options: [
          'He said I am tired 그대로 따옴표만 없앤다',
          'He said that he was tired.',
          'He said that I am tired.',
          'He said me that he was tired.',
        ],
        correctIndex: 1,
        explanation:
            '전달자의 자리에서는 말한 사람이 he이고, 전달동사가 과거이므로 am이 was로 물러납니다. said me that는 자리가 어색합니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-a2',
        prompt: '빈칸에 자연스러운 것은?',
        sentence: 'He _____ me that he was tired.',
        options: ['said', 'told', 'said to', 'told to'],
        correctIndex: 1,
        explanation: 'tell은 듣는 사람(목적어)을 바로 뒤에 둡니다. said me는 어색하고, said to me가 짝입니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-a3',
        prompt: 'say와 tell의 자리로 알맞은 것은?',
        sentence: '내용을 전할 때',
        options: [
          '둘 다 목적어 없이 that절만 온다',
          'say는 내용에, tell은 듣는 사람 + 내용에 초점이 있다',
          'tell 뒤에는 목적어를 쓰지 않는다',
          'said me that가 가장 기본 자리이다',
        ],
        correctIndex: 1,
        explanation: 'say는 말한 내용, tell은 “누구에게 그 내용을 전하는가”가 중심입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd57b-a4',
        prompt: '다음 설명은 맞을까요?',
        sentence: '직접화법과 간접화법은 옳고 그름의 대립이며, 간접만 바른 영어이다.',
        correctIsO: false,
        explanation: '직접은 현장의 생생함, 간접은 전달자가 정리한 거리감입니다. 둘 다 쓰임이 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-a5',
        prompt: '인칭이 바뀌는 이유로 가장 알맞은 것은?',
        sentence: 'He said, "I will call you." → he would call me',
        options: [
          '모든 대명사는 무조건 he로 바꾼다',
          '가리키는 기준이 말한 사람에서 전하는 사람으로 옮겨 가기 때문이다',
          '시제 후퇴의 공식에 I와 you가 포함되어 있기 때문이다',
          'tell을 썼기 때문에 인칭이 바뀐다',
        ],
        correctIndex: 1,
        explanation: 'I는 말한 사람이므로 he, you는 그때의 청자이므로 지금 장면의 me가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-a6',
        prompt: '시간 부사의 이동으로 자연스러운 것은?',
        sentence: 'He said, "I will call you tomorrow."',
        options: [
          'He said he would call me tomorrow. (언제나 tomorrow 그대로)',
          'He said he would call me the next day.',
          'He said he will call me yesterday.',
          'He said he would call me ago.',
        ],
        correctIndex: 1,
        explanation:
            'tomorrow는 말한 날의 “내일”이므로, 전하는 자리에서는 the next day가 자연스러운 경우가 많습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 B · 시제 후퇴와 예외',
    paragraphs: ['시제를 바꿀지, 지금에도 유효한지를 구분해 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57b-b1',
        prompt: '시제 후퇴로 자연스러운 것은?',
        sentence: 'He said, "I can swim."',
        options: [
          'He said he can swam.',
          'He said he could swim.',
          'He said he can to swim.',
          'He said he could swam.',
        ],
        correctIndex: 1,
        explanation: '전달동사가 과거이면 can은 could로 물러나고, 바로 뒤는 원형 swim입니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-b2',
        prompt: '현재완료를 전할 때 자연스러운 것은?',
        sentence: 'She said, "I have finished."',
        options: [
          'She said she has finished.',
          'She said she had finished.',
          'She said she finished have.',
          'She said she have finished.',
        ],
        correctIndex: 1,
        explanation: '현재완료는 과거완료 had + p.p.로 물러나는 경우가 많습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-b3',
        prompt: 'must를 과거 전달로 옮길 때 자연스러운 것은?',
        sentence: 'She said, "I must go."',
        options: [
          'She said she musted go.',
          'She said she had to go.',
          'She said she must go to.',
          'She said she have to go.',
        ],
        correctIndex: 1,
        explanation: 'must의 과거 의무는 had to + 원형이 자연스럽습니다. musted는 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-b4',
        prompt: '불변의 진리를 전할 때 더 자연스러운 것은?',
        sentence: 'The teacher said, "The earth is round."',
        options: [
          'The teacher said the earth was round.만 가능하다',
          'The teacher said the earth is round.처럼 현재형을 유지할 수 있다',
          '진리이므로 전달동사도 현재여야 한다',
          '시제 후퇴가 없으면 비문이다',
        ],
        correctIndex: 1,
        explanation: '전하는 지금도 유효한 진리이므로 is를 유지하는 편이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-b5',
        prompt: '지금도 유효한 습관을 전할 때 알맞은 설명은?',
        sentence: 'She said, "I like coffee." (지금도 좋아한다)',
        options: [
          'liked로만 써야 한다',
          'likes처럼 현재형을 유지할 수 있다',
          '시제를 빼고 like만 남긴다',
          '직접화법만 쓸 수 있다',
        ],
        correctIndex: 1,
        explanation: '지금도 성립하는 습관·상태는 현재형을 남길 수 있습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd57b-b6',
        prompt: '다음 설명은 맞을까요?',
        sentence: '지금에도 유효한 진리·습관·상태는 전달동사가 과거여도 현재형을 유지할 수 있다.',
        correctIsO: true,
        explanation: '불변의 진리나 지금도 성립하는 습관·상태는 현재형을 남길 수 있습니다. 후퇴는 기계적 공식이 아니라 판단입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '개념확인 C · 평서·의문·명령',
    paragraphs: ['문장 종류에 따라 어떻게 바꾸는지 봅시다.'],
    miniChecks: [
      GrammarMcProblem(
        id: 'd57b-c1',
        prompt: 'Yes / No 의문의 간접화법으로 자연스러운 것은?',
        sentence: 'He asked, "Are you ready?"',
        options: [
          'He asked were I ready.',
          'He asked if I was ready.',
          'He asked that I was ready?',
          'He asked if was I ready.',
        ],
        correctIndex: 1,
        explanation: 'Yes / No 물음은 if / whether + 평서 어순입니다. if was I는 의문 어순이 남은 자리입니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-c2',
        prompt: '의문사 의문의 간접화법으로 자연스러운 것은?',
        sentence: 'She asked, "Where do you live?"',
        options: [
          'She asked where did I live.',
          'She asked where I lived.',
          'She asked where do I live.',
          'She asked if where I lived.',
        ],
        correctIndex: 1,
        explanation: '의문사를 앞에 두고 평서 어순을 잇습니다. 59에서 본 간접의문 자리와 같습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-c3',
        prompt: '명령의 간접화법으로 자연스러운 것은?',
        sentence: 'He said, "Be quiet."',
        options: [
          'He said me be quiet.',
          'He told me to be quiet.',
          'He told me be quiet.',
          'He asked that I be quiet to.',
        ],
        correctIndex: 1,
        explanation: '명령은 tell / ask + 목적어 + to + 원형입니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-c4',
        prompt: '부정 명령의 간접화법으로 자연스러운 것은?',
        sentence: 'He said, "Don\'t open the door."',
        options: [
          'He told me to not opening the door.',
          'He told me not to open the door.',
          'He told me do not open the door.',
          'He said me not open the door.',
        ],
        correctIndex: 1,
        explanation: '부정은 not to + 원형이 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-c5',
        prompt: '부탁의 느낌에 더 가까운 전달은?',
        sentence: 'She said, "Please sit down."',
        options: [
          'She told that sit down.',
          'She asked me to sit down.',
          'She said me sit down.',
          'She asked to me sitting down.',
        ],
        correctIndex: 1,
        explanation: 'please가 있는 부탁은 ask + 목적어 + to V가 가깝습니다.',
      ),
      GrammarMcProblem(
        id: 'd57b-c6',
        prompt: 'He asked what my name was.의 읽기로 알맞은 것은?',
        sentence: 'He asked what my name was.',
        options: [
          '독립 질문이므로 물음표와 의문 어순이 필요하다',
          'asked 뒤의 내용 절이므로 의문사 + 평서 어순이다',
          'what이 전달동사라서 시제를 후퇴시키지 않는다',
          'if를 쓰지 않으면 비문이다',
        ],
        correctIndex: 1,
        explanation: '의문사 간접의문은 전달동사 뒤의 내용 절이므로 평서 어순을 씁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '화법은 다른 사람의 말을, 지금 전하는 상황에 맞게 다시 말하는 방법입니다. 직접화법은 원래 말을 따옴표 안에 그대로 둡니다. 간접화법은 전달동사와 인칭·시제·부사를 전하는 상황에 맞춥니다.',
      '시제 후퇴는 기계적인 공식이 아닙니다. “지금에도 유효한가?”를 묻는 판단입니다. 평서문은 (that) + 절, 의문문은 if / whether 또는 의문사 + 평서 어순, 명령문은 tell / ask + 목적어 + (not) to V입니다.',
      '다음 단원 · 86 that의 다양한 역할: 이 단원에서 He said that ...처럼 that절을 자주 만났습니다. 다음 86단원에서는 that이 문장에서 어떤 역할들을 하는지 하나씩 정리합니다.',
    ],
  ),
];
