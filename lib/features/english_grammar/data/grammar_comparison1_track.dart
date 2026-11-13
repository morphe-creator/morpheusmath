import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 비교1 · 원급에서 최상급까지
/// 원고: Downloads/앱맵73__71_비교1_내용정리_최종검토개선본_v3.docx
/// 맵 unitIndex 73 · IDs: E-GR-D-52V-T/P
/// Word 헤더 앱 맵 71 · E-GR-B-54 는 쓰지 않음.

const grammarComparison1Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52V-T',
    unitIndex: 73,
    kind: GrammarNodeKind.theory,
    titleKo: '73 비교1',
    subtitleKo: '같은 기준으로 재다 · 원급에서 최상급까지 비교의 기본 체계',
    goalKo:
        '비교 표현에서 무엇과 무엇을 어떤 기준으로 비교하는지 먼저 찾습니다. '
        'as + 원급 + as와 비교급 + than으로 같은 정도와 차이를 표현하는 원리를 이해합니다. '
        '최상급에서 어떤 범위 안의 “가장 ~한 정도”를 나타내는지 이해하고 원급·비교급·최상급을 한 체계로 연결합니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52V-P',
    unitIndex: 73,
    kind: GrammarNodeKind.practice,
    titleKo: '73 연습문제',
    subtitleKo: '같음 · 차이 · 가장 ~함 작문',
    goalKo: '비교 대상과 기준을 먼저 보고 원급·비교급·최상급으로 문장을 세웁니다.',
  ),
];

const d52vGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '비교 대상',
    definition: '서로 비교하는 사람·사물·상태. Mina와 Jisu, 이 책과 저 책입니다.',
  ),
  GrammarGlossaryEntry(
    term: '비교 기준',
    definition: '두 대상을 재는 공통 기준. tall이면 키, fast이면 속도입니다.',
  ),
  GrammarGlossaryEntry(
    term: '원급',
    definition: '형용사·부사의 기본 형태입니다. tall, fast, careful.',
  ),
  GrammarGlossaryEntry(
    term: '비교급',
    definition: '두 대상의 정도 차이를 나타내는 형태입니다. taller, more careful, less expensive.',
  ),
  GrammarGlossaryEntry(
    term: '최상급',
    definition: '일정한 비교 범위 안에서 “가장 ~한” 정도입니다. tallest, most careful, best.',
  ),
  GrammarGlossaryEntry(
    term: '비교 범위',
    definition: '최상급에서 “누구 가운데 / 어디 안에서” 가장 ~한지를 판단하는 범위입니다. in her class, of the three students.',
  ),
];

final d52vTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '비교 표현에서 무엇과 무엇을 어떤 기준으로 비교하는지 먼저 찾습니다.',
      'as + 원급 + as와 비교급 + than으로 같은 정도와 차이를 표현하는 원리를 이해합니다.',
      '형용사·부사의 비교급과 최상급이 어떻게 만들어지는지 문장 안의 관계와 함께 익힙니다.',
      '최상급에서 어떤 범위 안의 “가장 ~한 정도”를 나타내는지 이해하고 원급·비교급·최상급을 한 체계로 연결합니다.',
      '한 줄 정리 : 비교는 형태부터 외우는 문법이 아니라, 같은 기준으로 대상을 재어 “같다 · 더하다/덜하다 · 가장 높다”를 나타내는 문법입니다.',
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['같다', '더하다 / 덜하다', '가장 높다'],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '왜 비교가 필요할까',
    paragraphs: [
      '앞 단원까지는 분사구문으로 중심 문장에 상황을 붙이는 길을 읽었습니다. 이제부터는 두 대상이나 정도를 같은 기준으로 나란히 놓고 관계를 나타내는 비교 표현을 읽습니다.',
      '<<Mina is tall.>>만으로는 다른 사람과의 관계가 드러나지 않습니다. 비교가 필요한 이유는, 한 사람의 상태만으로는 “얼마나, 누구보다, 그 범위 안에서 어느 자리인지”를 말하기 어렵기 때문입니다.',
      '형용사와 부사는 이미 아는 설명의 재료입니다. 형용사는 사람·사물의 성질이나 주어의 상태를, 부사는 동작의 방식이나 정도를 나타냅니다. 비교 표현은 이 형용사·부사를 이용해 여러 대상의 관계를 더 정확하게 보여 줍니다.',
      '<<Mina is tall.>>  →  tall은 Mina의 상태를 설명하는 형용사입니다. 한 사람의 상태만 말합니다.',
      '<<Mina runs fast.>>  →  fast는 runs의 방식을 설명하는 부사입니다.',
      '<<Mina is as tall as Jisu.>>  →  tall이라는 같은 기준에서 두 사람의 정도가 같다고 봅니다.',
      '<<Mina is taller than Jisu.>>  →  같은 기준에서 Mina의 정도가 더 높습니다.',
      '<<Mina is the tallest student in her class.>>  →  her class라는 범위 안에서 Mina의 tall 정도가 가장 높습니다.',
      '한 줄 정리 : 비교가 필요한 이유는 한 대상의 상태만으로는 상대적 관계를 말할 수 없기 때문입니다. 하나의 기준을 놓고 “같다 → 더하다/덜하다 → 가장 높다”로 관계가 달라집니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '한 기준, 세 관계',
        afterParagraphIndex: 4,
        headers: ['관계', '문장', '의미'],
        rows: [
          ['같음', 'Mina is as tall as Jisu.', '키가 같다'],
          ['차이', 'Mina is taller than Jisu.', '키가 더 크다'],
          ['가장 ~함', 'Mina is the tallest student in her class.', '반에서 가장 크다'],
        ],
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 같은 정도 · as + 원급 + as',
    paragraphs: [
      '<<Mina is as tall as Jisu.>>  →  두 사람의 키를 같은 정도로 놓습니다.',
      '<<Joon runs as fast as Mina.>>  →  fast는 부사이지만 같은 원리로 속도를 비교합니다.',
      '<<This bag is not as heavy as that one.>>  →  not as + 원급 + as는 두 대상의 정도가 같지 않음을 나타냅니다.',
      'as와 as 사이에는 비교 기준이 되는 형용사 또는 부사의 원급이 옵니다. 어떤 품사를 써야 할지 헷갈리면 양쪽 as를 잠시 빼고 원래 문장을 확인하면 쉽습니다.',
      '<<Mina is tall.>>  →  <<Mina is as tall as Jisu.>>  tall은 be동사 뒤에서 Mina의 상태를 설명하므로 형용사를 그대로 사용합니다.',
      '<<Joon runs fast.>>  →  <<Joon runs as fast as Mina.>>  fast는 runs의 방식을 설명하므로 부사를 그대로 사용합니다.',
      '두 번째 as 뒤에는 명사·대명사만 오는 것이 아닙니다. <<Joon runs as fast as Mina does.>>  →  does는 앞의 runs를 반복하지 않기 위해 대신합니다.',
      '한 줄 정리 : 문장에 as가 보이면 두 번째 as까지 확인합니다. 실제 비교라면 as + 원급 + as를 한 덩어리로 보고 “~하다 / A만큼”으로 관계를 잡습니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-a1',
        prompt: '비교 기준은 무엇인가?',
        sentence: 'Mina is as tall as Jisu.',
        options: ['Mina라는 사람', 'Jisu라는 사람', '두 사람의 키', '두 사람의 나이'],
        correctIndex: 2,
        explanation: 'tall은 두 사람의 키를 재는 공통 기준입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a2',
        prompt: 'as와 as 사이에 fast가 쓰인 이유로 가장 알맞은 것은?',
        sentence: 'Joon runs as fast as Mina.',
        options: [
          'fast가 runs의 방식을 설명하는 부사이기 때문이다',
          'Mina가 runs의 목적어이기 때문에 그 사이에 온다',
          '문장이 과거시제이기 때문에 as 사이에 fast가 온다',
          'fast가 명사이기 때문에 as와 as 사이에 놓인다고 본다',
        ],
        correctIndex: 0,
        explanation: 'as를 빼면 Joon runs fast.가 되어 fast가 runs를 설명하는 부사임을 확인할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a3',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Joon runs as fast as Mina does.',
        options: [
          'does는 동사 runs가 아니라 주어인 Joon만을 대신한다고 보는 것이다',
          '두 번째 as 뒤에는 절도 올 수 있고 does는 runs의 반복을 대신한다',
          'as fast as는 같은 속도의 원급 비교가 아니라 가장 빠르다는 최상급이다',
          'Mina does는 속도 비교 절이 아니라 달리는 이유를 나타내는 절이라고 본다',
        ],
        correctIndex: 1,
        explanation: '두 번째 as 뒤에 절이 올 수 있고, does는 앞의 runs를 반복하지 않도록 대신합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 차이를 나타내기 · 비교급 + than',
    paragraphs: [
      '<<Mina is taller than Jisu.>>  →  tall이라는 기준에서 Mina의 정도가 더 높습니다.',
      '<<This book is more interesting than that one.>>  →  interesting의 정도를 more로 높여 두 책의 차이를 나타냅니다.',
      '<<This bag is less expensive than that one.>>  →  less는 기준의 정도가 상대적으로 더 낮음을 나타냅니다.',
      '<<Joon works more carefully than Mina.>>  →  carefully는 부사이지만 more carefully로 정도 차이를 비교할 수 있습니다.',
      'than은 단순한 번역표지가 아니라 앞에서 정한 비교 기준과 비교 대상을 연결합니다. 따라서 무엇과 무엇을 비교하는지가 논리적으로 맞아야 합니다.',
      '<<Mina\'s bag is heavier than Jisu\'s bag.>>  →  가방과 가방을 비교하므로 대상이 정확히 대응됩니다.',
      '한 줄 정리 : 비교급 + than에서는 “더한 쪽”만 보지 말고, than 뒤에 어떤 비교 대상이 놓였는지까지 확인합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 비교급·최상급의 기본 형태',
    paragraphs: [
      '형용사·부사의 형태에 따라 -er / -est를 붙이거나 more / most를 앞에 둡니다. 먼저 자주 쓰이는 기본 변화부터 문장 안에서 확인합니다.',
      '일반적으로 짧은 형용사·부사는 -er / -est를 붙이는 경우가 많고, 긴 형용사·부사는 more / most를 앞에 두는 경우가 많습니다.',
      '두 음절 단어 중에는 실제 사용에서 두 형태가 모두 가능한 경우도 있으므로 “몇 음절이면 무조건”이라고 암기해서는 안 됩니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '기본 형태',
        headers: ['원급', '비교급', '최상급', '예문'],
        rows: [
          ['tall', 'taller', 'tallest', 'Mina is the tallest student in her class.'],
          ['fast', 'faster', 'fastest', 'Joon runs faster than Mina.'],
          ['large', 'larger', 'largest', 'This is the largest room in the house.'],
          ['big', 'bigger', 'biggest', 'This box is bigger than that one.'],
          ['happy', 'happier', 'happiest', 'Mina is happier today than she was yesterday.'],
          ['careful', 'more careful', 'most careful', 'Joon is the most careful student in the group.'],
          ['carefully', 'more carefully', 'most carefully', 'Mina works more carefully than Jisu.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-a4',
        prompt: 'more가 쓰인 이유로 가장 알맞은 것은?',
        sentence: 'This book is more interesting than that one.',
        options: [
          'interesting을 비교 기준으로 삼아 더 높은 정도를 나타내기 위해서이다',
          'than 뒤에 that one 같은 사물이 오면 more를 써야 하기 때문이다',
          '동사가 과거시제일 때만 more interesting이 된다고 보기 때문이다',
          'interesting이 형용사가 아니라 명사이므로 more를 쓰기 때문이다',
        ],
        correctIndex: 0,
        explanation: 'interesting의 정도를 더 높여 두 책을 비교하기 위해 more를 사용합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a5',
        prompt: 'tall의 최상급 형태는 무엇인가?',
        sentence: 'Mina is the tallest student in her class.',
        options: ['taller', 'tallest', 'more tall', 'most tall'],
        correctIndex: 1,
        explanation: 'tall의 최상급은 tallest입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a6',
        prompt: 'most careful이 쓰인 이유로 가장 알맞은 것은?',
        sentence: 'Mina is the most careful student in the group.',
        options: [
          'careful의 “가장 조심스러운” 정도를 나타내기 위해서이다',
          'careful을 명사로 만들기 위해서이다',
          '현재시제를 만들기 위해서이다',
          'Mina와 group을 같은 대상으로 만들기 위해서이다',
        ],
        correctIndex: 0,
        explanation: 'careful처럼 긴 형용사는 최상급에서 most careful 형태를 자주 사용합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '5–6. 최상급 · 범위 안의 가장 ~함 · in / of',
    paragraphs: [
      '<<Mina is the tallest student in her class.>>  →  비교 기준은 tall이고, 비교 범위는 her class입니다.',
      '<<This is the most interesting book in the library.>>  →  interesting이라는 기준에서 library라는 범위 안의 “가장 흥미로운” 정도를 나타냅니다.',
      '<<Joon is the best of the three players.>>  →  정해진 세 선수 가운데 best의 위치를 나타냅니다.',
      '최상급은 “가장 ~하다”라는 형태만 보는 것이 아니라, 누구와 누구를 묶어 놓은 범위 안에서 가장 ~한지를 함께 확인해야 합니다. 범위가 바뀌면 같은 사람·사물의 최상급 판단도 달라질 수 있습니다.',
      'in은 하나의 장소·집단·범위 안을, of는 정해진 대상들 가운데를 나타내는 경우가 많습니다. 그러나 단순히 “장소면 in, 숫자면 of”라고 외우기보다 문장이 어떤 비교 범위를 만들고 있는지 보는 것이 중요합니다.',
      '형용사의 최상급이 명사를 특정하여 설명할 때는 the와 함께 쓰는 경우가 많습니다. the를 별도의 뜻으로 억지로 번역하기보다 “그 범위에서 가장 ~한 대상”을 특정한다고 이해하면 좋습니다.',
      '비교 범위는 문장에 in / of로 직접 나타날 수도 있지만, 대화나 앞 문장에서 이미 분명하면 생략될 수 있습니다.',
      '한 줄 정리 : 최상급은 비교 기준만큼 비교 범위도 중요합니다. “무엇이 가장 ~한가?”와 함께 “어디에서 / 누구 가운데?”를 확인합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '비교 범위',
        afterParagraphIndex: 3,
        headers: ['연결', '하는 일', '예문'],
        rows: [
          ['in', '장소·집단·범위 안', 'Mina is the tallest student in her class.'],
          ['of', '정해진 대상들 가운데', 'Mina is the tallest of the three students.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-a7',
        prompt: '비교 범위는 무엇인가?',
        sentence: 'Mina is the tallest student in her class.',
        options: ['Mina', 'tall', 'student', 'her class'],
        correctIndex: 3,
        explanation: '최상급은 her class라는 비교 범위 안에서 성립합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a8',
        prompt: 'of the three players가 하는 역할로 가장 알맞은 것은?',
        sentence: 'Joon is the best of the three players.',
        options: [
          '시제를 정한다',
          '비교 범위를 정한다',
          'Joon을 목적어로 만든다',
          'best를 비교급으로 만든다',
        ],
        correctIndex: 1,
        explanation: 'of the three players는 정해진 세 선수 가운데라는 비교 범위를 정합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a9',
        prompt: '“도서관 안에서 가장 흥미로운 책”이라는 뜻에 가장 알맞은 문장은?',
        sentence: '최상급 + 범위',
        options: [
          'This book is more interesting in the library.',
          'This is the most interesting book in the library.',
          'This is as interesting book as the library.',
          'This book is interesting than the library.',
        ],
        correctIndex: 1,
        explanation: 'most interesting이 최상급이고 in the library가 비교 범위를 나타냅니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '7. 불규칙 변화',
    paragraphs: [
      '일부 형용사·부사는 -er / -est나 more / most의 기본 형태로 바뀌지 않습니다. 이때도 형태 자체를 따로 외우기 전에 원급·비교급·최상급이 각각 어떤 관계를 나타내는지 함께 확인합니다.',
      '<<Joon plays soccer better than I do.>>  →  well의 비교급은 better입니다.',
      '<<Mina is the best player on the team.>>  →  good의 최상급은 best입니다.',
      '한 줄 정리 : 불규칙 변화도 원리는 같습니다. 원급은 기본 정도, 비교급은 두 대상의 차이, 최상급은 범위 안에서 가장 ~한 정도를 나타냅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '불규칙 변화',
        headers: ['원급', '비교급', '최상급'],
        rows: [
          ['good / well', 'better', 'best'],
          ['bad / badly', 'worse', 'worst'],
          ['many / much', 'more', 'most'],
          ['little', 'less', 'least'],
          ['far', 'farther / further', 'farthest / furthest'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-a10',
        prompt: 'better의 기본 형태와 가장 가까운 것은?',
        sentence: 'Joon plays soccer better than I do.',
        options: ['bad', 'far', 'well', 'many'],
        correctIndex: 2,
        explanation: 'well의 비교급은 better입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-a11',
        prompt: 'best에 대한 설명으로 가장 알맞은 것은?',
        sentence: 'Mina is the best player on the team.',
        options: [
          'better의 원급이다',
          'good의 최상급이다',
          'bad의 비교급이다',
          'most good과 항상 함께 쓴다',
        ],
        correctIndex: 1,
        explanation: 'good의 최상급은 best입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8–9. 세 단계로 읽기 · 최종 판단 순서',
    paragraphs: [
      '세 문장의 비교 기준은 모두 tall입니다. 달라지는 것은 형용사 자체의 기본 의미가 아니라, 그 기준으로 대상을 어떤 관계에 놓는가입니다.',
      '한 줄 정리 : 원급·비교급·최상급을 따로 외우지 말고, 하나의 비교 기준이 “같음 → 차이 → 범위 안의 가장 ~함”으로 확장되는 과정으로 이해합니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '같은 기준, 세 단계',
        headers: ['관계', '완전한 문장', '핵심 의미'],
        rows: [
          ['같은 정도', 'Mina is as tall as Jisu.', 'Mina와 Jisu의 tall 정도가 같다'],
          ['차이', 'Mina is taller than Jisu.', 'Mina의 tall 정도가 더 높다'],
          [
            '범위 안의 가장 ~함',
            'Mina is the tallest student in her class.',
            'her class 안에서 Mina가 가장 tall한 정도이다',
          ],
        ],
      ),
    ],
    steps: [
      GrammarTheorySteps(
        steps: ['비교 대상', '비교 기준', '같음 / 차이 / 가장 ~함', '비교 범위'],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-b1',
        prompt: 'as careful as가 나타내는 관계는?',
        sentence: 'Mina is as careful as Jisu.',
        options: [
          'Mina가 더 조심스럽다',
          'Jisu가 더 조심스럽다',
          '두 사람의 조심스러운 정도가 같다',
          '두 사람이 같은 사람이다',
        ],
        correctIndex: 2,
        explanation: 'as careful as는 두 사람의 조심스러운 정도가 같음을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b2',
        prompt: 'than의 역할로 가장 알맞은 것은?',
        sentence: 'This box is heavier than that one.',
        options: [
          '과거시제를 만든다',
          '비교 대상을 이어 준다',
          '형용사를 명사로 만든다',
          '이유를 연결한다',
        ],
        correctIndex: 1,
        explanation: 'than은 앞의 기준과 비교 대상을 연결합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b3',
        prompt: 'better의 기본 형태와 가장 가까운 것은?',
        sentence: 'Joon runs better than before.',
        options: ['well', 'bad', 'much', 'far'],
        correctIndex: 0,
        explanation: 'better는 well의 불규칙 비교급입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b4',
        prompt: '의미로 가장 알맞은 것은?',
        sentence: 'This bag is less expensive than that one.',
        options: [
          '이 가방이 더 비싸다',
          '두 가방의 가격이 같다',
          '가격을 비교하지 않는다',
          '이 가방이 덜 비싸다',
        ],
        correctIndex: 3,
        explanation: 'less expensive는 가격의 정도가 더 낮음을 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b5',
        prompt: 'her class가 필요한 이유는?',
        sentence: 'Mina is the tallest student in her class.',
        options: [
          'Mina를 목적어로 만들기 위해',
          '최상급의 비교 범위를 보여 주기 위해',
          'tall을 부사로 만들기 위해',
          '현재시제를 만들기 위해',
        ],
        correctIndex: 1,
        explanation: '최상급은 비교 범위가 있어야 “가장”의 기준이 분명해집니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b6',
        prompt: '다음 설명으로 가장 알맞은 것은?',
        sentence: 'Joon is the best of the three players.',
        options: [
          'best는 good의 최상급이고 세 선수 가운데를 비교한다',
          'best는 good의 최상급이 아니라 bad의 비교급이라고 본다',
          '세 명 가운데 가장이 아니라 세 선수가 같은 정도라고 본다',
          'of the three는 비교 범위가 아니라 이유를 나타낸다고 본다',
        ],
        correctIndex: 0,
        explanation: 'best는 good의 최상급이며 세 선수 가운데를 비교합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b7',
        prompt: '원급·비교급·최상급의 관계를 가장 잘 설명한 것은?',
        sentence: '비교의 체계',
        options: [
          '원급·비교급·최상급은 서로 전혀 다른 새 품사를 하나씩 만드는 문법이다',
          '원급·비교급·최상급은 문장의 현재나 과거 시제만 바꾸어 주는 문법이다',
          '같은 비교 기준을 같음·차이·범위 안의 가장 ~함으로 표현할 수 있다',
          '원급·비교급·최상급은 명사를 동작하는 새 동사의 형태로 바꾸는 문법이다',
        ],
        correctIndex: 2,
        explanation: '같은 기준을 같음·차이·범위 안의 가장 ~함으로 표현할 수 있습니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b8',
        prompt: 'does의 역할은?',
        sentence: 'Joon runs as fast as Mina does.',
        options: [
          '앞의 runs가 아니라 Mina를 대신한다',
          'fast를 더 빠른 비교가 아닌 최상급으로 만든다',
          '앞의 runs를 반복하지 않도록 대신한다',
          'as fast as 비교 자체를 없애 버린다',
        ],
        correctIndex: 2,
        explanation: 'does는 runs를 반복하지 않기 위해 대신합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b9',
        prompt: '비교 표현을 읽는 가장 좋은 출발점은?',
        sentence: '출발점',
        options: [
          '대상과 기준보다 -er이나 more의 형태부터 먼저 찾는다',
          '무엇을 비교하는지보다 as가 몇 번인지만 먼저 센다',
          '비교 기준보다 the가 붙어 있는지만 먼저 찾아 본다',
          '무엇과 무엇을 어떤 기준으로 비교하는지 찾는다',
        ],
        correctIndex: 3,
        explanation: '형태보다 비교 대상과 기준을 먼저 찾는 것이 출발점입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-b10',
        prompt: '최상급을 읽을 때 추가로 꼭 확인해야 하는 것은?',
        sentence: '최상급',
        options: [
          '문장이나 문맥의 비교 범위',
          '문장의 과거시제',
          '목적어의 개수',
          '접속사의 위치',
        ],
        correctIndex: 0,
        explanation: '최상급은 문장이나 문맥에서 어떤 비교 범위를 기준으로 하는지 확인해야 합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · 원급·비교급·최상급을 판단하기',
    paragraphs: [
      '-er / more / -est / most를 먼저 찾지 말고, 비교 대상과 비교 기준, 최상급의 경우 비교 범위를 먼저 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-g1',
        prompt: '두 사람의 키가 같다는 뜻에 알맞은 것은?',
        sentence: 'Mina is ___ tall ___ Jisu.',
        options: ['more / than', 'as / as', 'the / in', 'most / of'],
        correctIndex: 1,
        explanation: '같은 정도는 as + 원급 + as로 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g2',
        prompt: '“더 어렵다”는 뜻에 알맞은 것은?',
        sentence: 'This test is ___ difficult than the last one.',
        options: ['most', 'as', 'more', 'the'],
        correctIndex: 2,
        explanation: 'difficult는 일반적으로 more difficult로 비교합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g3',
        prompt: '“더 잘 달린다”는 뜻에 알맞은 것은?',
        sentence: 'Joon runs ___ than he did last year.',
        options: ['best', 'better', 'good', 'well'],
        correctIndex: 1,
        explanation: 'well의 비교급은 better입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g4',
        prompt: '가장 가까운 설명은?',
        sentence: 'This chair is not as comfortable as that one.',
        options: [
          '두 의자의 편안함이 반드시 같다',
          '이 의자가 반드시 더 편하다',
          '이 의자는 저 의자만큼 편하지 않다',
          '의자의 크기를 비교한다',
        ],
        correctIndex: 2,
        explanation: 'not as comfortable as는 “~만큼 편하지 않다”는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g5',
        prompt: '비교 대상이 가장 자연스럽게 대응되는 문장은?',
        sentence: '비교 대상',
        options: [
          'Mina\'s phone is newer than Jisu.',
          'Mina phone is newer than Jisu\'s phone.',
          'Mina\'s phone newer than Jisu\'s phone.',
          'Mina\'s phone is newer than Jisu\'s phone.',
        ],
        correctIndex: 3,
        explanation: 'phone과 phone을 비교해야 대상이 자연스럽게 대응됩니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g6',
        prompt: '“가장 키가 큰”에 알맞은 것은?',
        sentence: 'Mina is the ___ student in her class.',
        options: ['taller', 'most tall', 'tallest', 'as tall'],
        correctIndex: 2,
        explanation: 'tall의 최상급은 tallest입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g7',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'This is the ___ interesting book in the library.',
        options: ['most', 'more', 'as', 'less'],
        correctIndex: 0,
        explanation: 'interesting의 최상급은 most interesting입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g8',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Joon is the best ___ the three players.',
        options: ['in', 'than', 'as', 'of'],
        correctIndex: 3,
        explanation: '정해진 세 선수 가운데라는 범위는 of로 연결할 수 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '문법 종합 · in / of · 불규칙 · 범위',
    paragraphs: [
      '최상급의 범위, 불규칙 변화, less, 비교 범위를 문장 전체에서 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52v-g9',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'Mina is the tallest student ___ her class.',
        options: ['in', 'of', 'than', 'as'],
        correctIndex: 0,
        explanation: '반이라는 집단 범위 안에서의 최상급이므로 in her class가 자연스럽습니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g10',
        prompt: 'good의 비교급과 최상급을 바르게 짝지은 것은?',
        sentence: 'good',
        options: [
          'gooder / goodest',
          'better / best',
          'more good / most good',
          'well / better',
        ],
        correctIndex: 1,
        explanation: 'good은 better / best로 불규칙 변화합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g11',
        prompt: 'bad의 비교급과 최상급을 바르게 짝지은 것은?',
        sentence: 'bad',
        options: [
          'worse / worst',
          'badder / baddest',
          'more bad / most bad',
          'less / least',
        ],
        correctIndex: 0,
        explanation: 'bad는 worse / worst로 불규칙 변화합니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g12',
        prompt: 'as와 as 사이의 fast에 대한 설명으로 알맞은 것은?',
        sentence: 'Mina runs as fast as Jisu does.',
        options: [
          '명사의 자리이다',
          '부사의 원급이다',
          '부사의 비교급이다',
          '부사의 최상급이다',
        ],
        correctIndex: 1,
        explanation: 'fast는 runs의 방식을 설명하는 부사의 원급입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g13',
        prompt: 'less expensive의 뜻은?',
        sentence: 'This bag is less expensive than that one.',
        options: ['더 비싸다', '가장 비싸다', '덜 비싸다', '가격이 같다'],
        correctIndex: 2,
        explanation: 'less expensive는 덜 비싸다는 뜻입니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g14',
        prompt: 'of the four students는 무엇을 나타내는가?',
        sentence: 'Mina is the tallest of the four students.',
        options: ['비교 범위', '비교 기준', '과거 시점', '이유'],
        correctIndex: 0,
        explanation: 'of the four students는 최상급의 비교 범위를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52v-g15',
        prompt: '이 설명이 맞을까요?',
        sentence: '최상급은 형태만 찾으면 되고 비교 범위는 중요하지 않다.',
        options: [
          'O. 최상급은 형태만 찾으면 되고 비교 범위는 중요하지 않다',
          'X. 어떤 범위 안에서 가장 ~한지 함께 확인해야 한다',
          'O. 부사 최상급일 때만 범위 없이 형태만 보면 충분하다',
          'X. 최상급에는 비교 기준도 없고 비교 범위도 필요 없다',
        ],
        correctIndex: 1,
        explanation: '최상급은 형태뿐 아니라 비교 범위가 함께 있어야 관계가 분명해집니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '비교 표현을 형태 변화로만 외우지 않습니다. 무엇과 무엇을, 어떤 기준으로 비교하는지 먼저 찾습니다. 그다음 같음·차이·범위 안의 가장 ~함을 원급·비교급·최상급으로 연결합니다.',
    ],
  ),
];
