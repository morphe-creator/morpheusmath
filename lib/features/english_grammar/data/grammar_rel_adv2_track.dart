import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 관계부사2 · 생략과 how · -ever
/// 원고: Downloads/앱맵67__65_관계부사2_개정안.docx
/// 맵 unitIndex 67 · IDs: E-GR-D-52P-T/P
/// Word 헤더 앱 맵 65 · E-GR-B-48 는 쓰지 않음.

const grammarRelAdv2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52P-T',
    unitIndex: 67,
    kind: GrammarNodeKind.theory,
    titleKo: '67 관계부사2',
    subtitleKo: '생략과 how · 관계가 분명하면 줄이고, -ever의 범위를 넓혀 보기',
    goalKo:
        'when·where·why는 선행사와 뒤 절의 관계가 분명하면 생략할 수 있음을 이해합니다. '
        'how와 the way는 방법 기능이 겹쳐 함께 쓰지 않고, the reason why는 가능한 결합임을 가릅니다. '
        'whenever·wherever·however가 열어 두는 범위와 no matter + 의문사의 가까운 점·다른 점을 봅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52P-P',
    unitIndex: 67,
    kind: GrammarNodeKind.practice,
    titleKo: '67 연습문제',
    subtitleKo: '생략 · how/the way · -ever와 no matter',
    goalKo: '관계가 복원되는지, 방법 표현이 겹치는지, -ever가 어떤 자리를 채우는지 보고 문장을 세웁니다.',
  ),
];

const d52pGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '관계부사 생략',
    definition: 'when·where·why를 빼도 선행사와 뒤 절의 시간·장소·이유 관계가 자연스럽게 복원되면 생략할 수 있습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'how',
    definition: '방법·방식을 나타내는 관계부사. how절 자체가 방법을 나타냅니다.',
  ),
  GrammarGlossaryEntry(
    term: 'the way',
    definition: '방법·방식을 뜻하는 명사. the way 뒤의 절이 그 방법을 설명합니다. the way how는 쓰지 않습니다.',
  ),
  GrammarGlossaryEntry(
    term: 'the reason why',
    definition: '이유 관계를 직접 표시하는 가능한 결합. why를 생략한 the reason + 절도 가능합니다.',
  ),
  GrammarGlossaryEntry(
    term: '-ever / no matter',
    definition: '범위를 열어 둡니다. 양보·무관계 문맥에서는 no matter + 의문사와 가까워지지만, 목적어 자리를 채우면 기계적으로 바꾸지 않습니다.',
  ),
];

final d52pTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      'when·where·why가 선행사와 뒤 절의 관계가 분명할 때 생략될 수 있다는 공통 원리를 예문으로 이해합니다.',
      '관계부사의 생략이 아무 문장에서나 가능한 것이 아니라, 생략해도 시간·장소·이유의 관계가 자연스럽게 복원되어야 함을 이해합니다.',
      'how와 the way가 모두 방법·방식을 나타내므로 두 표현의 기능이 겹칠 때 함께 쓰지 않는 이유를 이해합니다.',
      'the reason why와 the reason + 절이 모두 가능하며, why를 남기면 뒤 절과의 이유 관계를 더 분명하게 연결할 수 있음을 이해합니다.',
      'whenever·wherever·however와 no matter + 의문사가 어떤 문맥에서 비슷한 관계를 만들고, 언제 직접 바꾸어 쓸 수 없는지 구분합니다.',
      '한 줄 정리 : 관계부사2의 핵심은 “생략해도 관계가 보이는가?”, “방법 표현이 겹치는가?”, “-ever가 어떤 범위를 열어 두는가?”를 판단하는 것입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '<<the day when we met>>  →  the day we met. 우리가 만난 날. 시간 관계가 분명하면 when을 생략할 수 있습니다.',
      '<<the place where we first met>>  →  the place we first met. 우리가 처음 만난 장소. 장소 관계가 자연스럽게 복원되면 where를 생략한 표현도 가능합니다.',
      '<<the reason why he left>>  →  the reason he left. 그가 떠난 이유. 이유 관계가 분명하면 why를 생략할 수 있습니다.',
      '<<how I solved it>>  ↔  the way I solved it. 내가 그것을 해결한 방법. how와 the way는 방법 정보를 각각 나타내므로 둘을 겹쳐 쓰지 않습니다.',
      '한 줄 정리 : when·where·why는 관계의 복원 가능성을 보고, how는 the way와의 기능 중복을 보고 판단합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. when·where·why · 관계가 분명하면 줄일 수 있다',
    paragraphs: [
      '관계부사는 선행사와 뒤 절 사이에 시간·장소·이유의 관계를 표시합니다. 선행사와 문맥만으로 그 관계가 충분히 분명하면 관계부사를 생략해도 의미가 자연스럽게 이어지는 경우가 있습니다.',
      '시간: the day when we met ↔ the day we met. 그 날에 우리가 만남.',
      '장소: the place where we met ↔ the place we met. 그 장소에서 우리가 만남.',
      '이유: the reason why he left ↔ the reason he left. 그 이유 때문에 그가 떠남.',
      '세 표현을 따로 외우기보다 한 가지 질문을 사용합니다. “관계부사를 빼도 선행사와 뒤 절의 시간·장소·이유 관계가 자연스럽게 보이는가?”',
      '생략 가능성은 모든 선행사와 모든 문장에서 똑같지 않습니다. 특히 장소 관계는 where를 남기면 관계가 더 분명해지는 경우가 많으므로, 생략한 문장이 실제로 자연스러운지 확인합니다.',
      '<<This is the place where we first met.>>  →  where가 장소 관계를 직접 표시합니다.',
      '<<This is the place we first met.>>  →  the place와 meet의 문맥으로 장소 관계가 자연스럽게 복원됩니다.',
      '한 줄 정리 : 생략은 “관계부사를 지운다”가 아니라, 지워도 원래 관계가 그대로 읽히는지를 보는 것입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52p-a1',
        prompt: '다음 두 표현의 관계로 가장 알맞은 것은?',
        sentence: 'the day when we met / the day we met',
        options: [
          '시간 관계가 분명할 때 둘 다 가능하다',
          'when을 생략하면 day가 met의 목적어가 된다',
          'when은 어떤 문장에서도 반드시 써야 한다',
          '두 표현은 서로 다른 날짜를 뜻한다',
        ],
        correctIndex: 0,
        explanation: '시간 관계가 분명하면 when을 쓴 형태와 생략한 형태가 모두 가능합니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-a2',
        prompt: '“우리가 처음 만난 장소”를 자연스럽게 나타낸 것은?',
        sentence: 'the place ___ we first met',
        options: [
          'the place where we first met',
          'the place why we first met',
          'the place how we first met',
          'the place when we first met',
        ],
        correctIndex: 0,
        explanation: 'where가 장소 관계를 직접 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-a3',
        prompt: '관계부사를 생략할 때 가장 먼저 확인할 것은?',
        sentence: '생략의 기준',
        options: [
          '선행사의 길이를 보는가',
          '시간·장소·이유가 살아나는가',
          '뒤 절의 단어 수를 보는가',
          '관계부사의 위치를 보는가',
        ],
        correctIndex: 1,
        explanation: '관계부사를 빼도 시간·장소·이유 관계가 자연스럽게 복원되는지가 핵심입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. how · the way와 방법 기능이 겹치면 하나만 쓴다',
    paragraphs: [
      'how는 방법·방식을 나타냅니다. the way도 “방법·방식”이라는 뜻을 가진 명사입니다. 두 표현이 같은 방법 정보를 동시에 담당하면 기능이 겹치므로 하나의 구조를 선택합니다.',
      '<<This is how I solved the problem.>>  →  how절 자체가 방법을 나타냅니다.',
      '<<This is the way I solved the problem.>>  →  the way 뒤의 절이 그 방법을 설명합니다.',
      'how I solved it — O. how가 방법 관계를 직접 나타냅니다.',
      'the way I solved it — O. the way 뒤의 절이 방법을 설명합니다.',
      'the way that I solved it — O. that절이 the way를 설명합니다.',
      'the way in which I solved it — O. in which가 방법 관계를 연결합니다.',
      'the way how I solved it — X. the way와 how의 방법 기능이 겹칩니다.',
      '“중의적이다”라고 외우기보다 the way와 how가 모두 방법 정보를 담당한다고 보면 이해하기 쉽습니다. how를 쓰면 how절을 만들고, the way를 쓰면 the way 뒤의 설명 구조를 사용합니다.',
      '한 줄 정리 : how와 the way는 둘 다 방법을 나타내지만 한 구조 안에서 겹쳐 쓰지 않습니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '3. why · the reason why는 왜 함께 쓸 수 있을까?',
    paragraphs: [
      '<<I know the reason why he left.>>  →  why가 reason과 뒤 절 사이의 이유 관계를 직접 표시합니다.',
      '<<I know the reason he left.>>  →  이유 관계가 분명해 why를 생략한 형태입니다.',
      'the reason과 why는 모두 이유와 관련되어 있지만 영어에서는 the reason why를 자연스럽게 사용합니다. why를 남기면 뒤 절이 바로 그 reason의 이유 내용이라는 관계를 더 또렷하게 연결하고, 문맥상 충분히 분명하면 why를 생략할 수도 있습니다.',
      '즉 “의미가 겹치면 언제나 하나를 지운다”는 규칙은 아닙니다. the way와 how는 방법 기능이 직접 겹쳐 함께 쓰지 않지만, the reason why는 가능한 결합입니다.',
      '한 줄 정리 : the reason why = 가능 / the reason + 절 = 가능. why는 생략할 수도 있고 남겨서 이유 관계를 더 분명하게 표시할 수도 있습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52p-a4',
        prompt: '다음 중 가장 자연스러운 문장은?',
        sentence: 'how / the way',
        options: [
          'This is the way how I solved it.',
          'This is how I solved it.',
          'This is why I solved the way.',
          'This is when I solved the way.',
        ],
        correctIndex: 1,
        explanation: 'how절 자체가 방법을 나타냅니다. the way와 how는 방법 기능이 겹치므로 함께 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-a5',
        prompt: 'the reason why he left에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'the reason why he left',
        options: [
          'why가 이미 있으므로 the reason why 전체는 틀린 표현이다',
          'why는 이유와 겹치므로 반드시 생략해야만 바른 말이 된다',
          'why를 쓰거나 생략할 수 있으며, 쓰면 이유 관계가 더 분명해진다',
          'why 자리에는 how만 올 수 있고 why는 쓸 수 없는 표현이다',
        ],
        correctIndex: 2,
        explanation: 'the reason why와 the reason + 절은 모두 가능합니다. why를 남기면 이유 관계를 더 명시적으로 표시합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. -ever와 no matter + 의문사',
    paragraphs: [
      '-ever가 붙은 표현은 사람·사물·시간·장소·방법의 범위를 하나로 고정하지 않는 뜻을 만들 수 있습니다. 관계부사에서는 whenever·wherever·however가 대표적입니다.',
      '<<Come whenever you want.>>  →  원할 때 언제든 와. whenever가 시간의 범위를 열어 둡니다.',
      '<<Sit wherever you like.>>  →  원하는 곳 어디든 앉아. wherever가 장소의 범위를 열어 둡니다.',
      '<<Do it however you like.>>  →  원하는 방식대로 해. however가 방법의 범위를 열어 둡니다.',
      '<<However carefully you plan, mistakes can happen.>>  →  아무리 주의 깊게 계획해도 실수는 생길 수 있다. however + 형용사/부사는 정도의 범위를 엽니다.',
      '이 가운데 “어느 경우가 되더라도 뒤의 결과는 달라지지 않는다”는 양보·무관계의 뜻이 강해지면 -ever 표현은 no matter + 의문사와 매우 가까워집니다.',
      'whatever ↔ no matter what. whoever ↔ no matter who. whenever ↔ no matter when. wherever ↔ no matter where. however ↔ no matter how.',
      '이 단원에서는 no matter와의 공통 원리를 보기 위해 whatever·whoever도 함께 비교합니다. no matter why도 “이유가 무엇이든 상관없이”라는 뜻으로 사용할 수 있습니다. 다만 why에는 whatever·whenever처럼 자주 쓰이는 대응 -ever형을 따로 두지 않고 no matter why 자체로 익힙니다.',
      '<<Whatever happens, stay calm.>>  =  No matter what happens, stay calm. 무슨 일이 생기든 뒤의 행동은 달라지지 않습니다.',
      '<<Wherever you go, I will support you.>>  =  No matter where you go, I will support you. 장소가 달라져도 주절의 내용은 그대로입니다.',
      '<<However carefully you plan, mistakes can happen.>>  =  No matter how carefully you plan, mistakes can happen. 정도가 달라져도 결과가 가능하다는 뜻입니다.',
      '-ever를 언제나 no matter + 의문사로 단어만 바꾸어 쓸 수 있는 것은 아닙니다. -ever 덩어리 자체가 문장 안에서 목적어·장소·방법 같은 자리를 채우는 경우에는 구조가 다릅니다.',
      '<<Eat whatever you want.>>  →  whatever you want 전체가 eat의 목적어이므로 no matter what으로 그대로 바꿀 수 없습니다.',
      'whatever·whoever는 명사 자리를 맡을 수 있는 복합관계대명사이고, whenever·wherever·however는 시간·장소·방법 관계를 만드는 복합관계부사입니다.',
      '한 줄 정리 : -ever는 범위를 열어 두고, “어느 경우라도 결과가 달라지지 않는다”는 문맥에서는 no matter + 의문사와 가까워집니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52p-a6',
        prompt: 'Wherever you go, I will support you.와 가장 가까운 관계의 문장은?',
        sentence: 'Wherever you go, I will support you.',
        options: [
          'No matter where you go, I will support you.',
          'No matter why you go, I will support you.',
          'Whenever you go, I will support you.',
          'However you go, I will support you.',
        ],
        correctIndex: 0,
        explanation: 'wherever와 no matter where는 양보·무관계 문맥에서 매우 가까운 관계를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-a7',
        prompt: 'Eat whatever you want.에서 whatever you want에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Eat whatever you want.',
        options: [
          'eat의 목적어 역할을 하므로 no matter what으로 그대로 바꿀 수 없다',
          'whatever you want는 언제나 no matter what과 같은 구조이다',
          'whatever you want는 장소를 나타내는 부사절이라 eat의 목적어가 아니다',
          'whatever you want는 반드시 문장 맨 앞에만 올 수 있는 양보절이다',
        ],
        correctIndex: 0,
        explanation: 'whatever you want 전체가 eat의 목적어이므로 no matter what으로 단어만 바꿀 수 없습니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-a8',
        prompt: 'However carefully you plan과 같은 양보 관계를 만드는 표현은?',
        sentence: 'However carefully you plan',
        options: [
          'no matter how carefully you plan',
          'no matter what carefully you plan',
          'the way carefully you plan',
          'whenever carefully you plan',
        ],
        correctIndex: 0,
        explanation: 'however + 부사와 no matter how + 부사는 양보·무관계 문맥에서 매우 가까운 뜻을 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5. 판단 순서',
    paragraphs: [
      '① 선행사와 뒤 절의 관계가 시간·장소·이유·방법 중 무엇인지 확인합니다.',
      '② when·where·why라면 관계부사를 빼도 그 관계가 자연스럽게 복원되는지 확인합니다.',
      '③ how라면 the way와 방법 기능이 겹치는지 확인하고 둘을 한 구조에 겹치지 않습니다.',
      '④ reason + why는 가능한 결합이며, why를 남길지 생략할지 문맥을 봅니다.',
      '⑤ -ever가 보이면 먼저 어떤 범위를 열어 두는지 확인합니다. 양보·무관계의 뜻이면 no matter + 의문사와 가까운지 비교합니다.',
      '⑥ -ever 덩어리가 목적어·장소·방법 자리를 직접 채우는 경우에는 no matter로 기계적으로 바꾸지 않습니다.',
      '한 줄 정리 : 관계의 종류 → 생략 가능성 → how/the way → reason/why → -ever의 범위 → no matter와의 관계 순서로 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52p-b1',
        prompt: '다음 두 문장에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'I remember the day when we met. / I remember the day we met.',
        options: [
          'when을 남긴 첫 문장만 가능하고, 생략한 둘째 문장은 틀린다',
          '둘 다 가능하며 둘째는 시간 관계가 분명해 when을 생략한 형태이다',
          '둘째 문장에서는 day가 met의 직접 목적어가 되어 생략이 불가능하다',
          '두 문장은 서로 반대 뜻이라 하나만 옳고 다른 하나는 틀리다',
        ],
        correctIndex: 1,
        explanation: '시간 관계가 분명하면 when을 쓴 형태와 생략한 형태가 모두 가능합니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-b2',
        prompt: '관계부사 생략의 판단 기준으로 가장 알맞은 것은?',
        sentence: '생략의 기준',
        options: [
          '모든 when·where·why를 무조건 생략한다',
          '생략해도 선행사와 뒤 절의 관계가 자연스럽게 복원되는지 본다',
          '선행사가 두 음절 이상이면 생략한다',
          '뒤 절이 과거시제이면 생략한다',
        ],
        correctIndex: 1,
        explanation: '생략해도 선행사와 뒤 절의 관계가 자연스럽게 복원되는지가 기준입니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-b3',
        prompt: '방법 표현의 기능이 겹쳐 사용하지 않는 것은?',
        sentence: 'how / the way',
        options: [
          'This is how I did it.',
          'This is the way I did it.',
          'This is the way that I did it.',
          'This is the way how I did it.',
        ],
        correctIndex: 3,
        explanation: 'the way와 how는 방법 기능이 겹치므로 함께 쓰지 않습니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-b4',
        prompt: 'the reason why에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'the reason why',
        options: [
          '의미가 겹치므로 항상 틀리다',
          'why를 남긴 형태와 생략한 형태가 모두 가능하다',
          'why 대신 where를 써야 한다',
          'reason 뒤에는 절을 붙일 수 없다',
        ],
        correctIndex: 1,
        explanation: 'the reason why와 the reason + 절은 모두 가능합니다.',
      ),
      GrammarMcProblem(
        id: 'd52p-b5',
        prompt: '다음 두 표현의 관계로 가장 알맞은 것은?',
        sentence: 'Whatever happens, stay calm. / No matter what happens, stay calm.',
        options: [
          '양보·무관계의 문맥에서 매우 가까운 뜻을 나타낸다',
          'whatever는 언제나 장소만 나타낸다',
          'no matter what은 명사 목적어만 만든다',
          '두 문장은 서로 반대 뜻이다',
        ],
        correctIndex: 0,
        explanation: '양보·무관계 문맥에서 두 표현은 매우 가까운 뜻을 나타냅니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52p-b6',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'how를 쓰면 반드시 앞에 the way가 있어야 한다.',
        correctIsO: false,
        explanation: 'how절 자체가 방법을 나타냅니다. 앞에 the way를 두지 않습니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52p-b7',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'the reason why는 허용되며, why는 이유 관계를 더 명시적으로 보여 줄 수 있다.',
        correctIsO: true,
        explanation: 'the reason why는 가능한 결합이고, why를 남기면 이유 관계가 더 분명해집니다.',
      ),
      GrammarMcProblem.ox(
        id: 'd52p-b8',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '-ever가 보이면 언제나 no matter + 의문사로 단어만 바꾸면 된다.',
        correctIsO: false,
        explanation: 'Eat whatever you want처럼 목적어 자리를 채우면 no matter로 기계적으로 바꿀 수 없습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '관계부사를 먼저 외우지 않습니다. 기본 작문에서는 관계부사 자체의 선택·생략·확장을 단계적으로 조립합니다. 응용 작문에서는 관계부사를 중심에 두고, 앞에서 배운 문법을 하나씩 겹쳐 실제 문장을 만듭니다.',
      '관계가 분명하면 when·where·why를 줄일 수 있고, how와 the way는 방법 기능이 겹쳐 함께 쓰지 않으며, the reason why는 가능합니다. -ever는 범위를 열어 두되, 목적어 자리를 채우면 no matter로 바꾸지 않습니다.',
    ],
  ),
];
