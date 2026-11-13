import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 부사절접속사 · 시간·조건·이유·양보·목적·결과
/// 원고: Downloads/54_부사절접속사_시간조건이유양보목적결과_내용정리_개정최종본.docx
/// 맵 unitIndex 133 · IDs: E-GR-D-52E-T/P
/// Word 헤더 앱 맵 54 · E-GR-B-37 는 쓰지 않음.

const grammarAdvClause2Levels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-D-52E-T',
    unitIndex: 56,
    kind: GrammarNodeKind.theory,
    titleKo: '56 부사절접속사',
    subtitleKo: '시간·조건·이유·양보·목적·결과를 설명하다',
    goalKo:
        '부사절이 중심 문장에 시간·조건·이유·양보·목적·결과를 덧붙이는 절임을 이해합니다. '
        'when / before / after / while / until로 시간 관계를, if로 조건을 읽고, '
        '시간·조건절의 미래는 기본적으로 현재형임을 익힙니다. '
        'because / although / so that / so...that·such...that을 관계로 가릅니다.',
  ),
  GrammarLevel(
    id: 'E-GR-D-52E-P',
    unitIndex: 56,
    kind: GrammarNodeKind.practice,
    titleKo: '56 연습문제',
    subtitleKo: '여섯 관계 부사절 작문',
    goalKo: '종속절이 중심 내용에 어떤 관계를 붙이는지 먼저 보고 문장을 세웁니다.',
  ),
];

const d52eGlossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '부사절',
    definition: '주어와 동사를 가진 절이지만, 중심 내용에 언제·조건·왜·그런데도·무엇을 위해·어떤 결과를 덧붙입니다.',
  ),
  GrammarGlossaryEntry(
    term: '시간 접속사',
    definition: 'when 시점, before 먼저, after 끝난 뒤, while 겹침, until 그 시점까지입니다.',
  ),
  GrammarGlossaryEntry(
    term: 'if절',
    definition: '사실을 단정하기보다, 그 조건이 성립할 때의 결과를 연결합니다.',
  ),
  GrammarGlossaryEntry(
    term: '시간·조건절의 현재형',
    definition: '문장 전체의 미래는 주절 will이 표시하고, when/if절은 기본적으로 현재형을 씁니다.',
  ),
  GrammarGlossaryEntry(
    term: 'so that / so ... that',
    definition: 'so that은 목적. so + 형용사·부사 + that, such + 명사 표현 + that은 정도에 따른 결과입니다.',
  ),
];

final d52eTheory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '부사절은 중심 문장에 시간·조건·이유·양보·목적·결과 같은 추가 정보를 덧붙이는 절입니다.',
      'when / before / after / while / until / as soon as로 두 사건의 시간 관계를 읽습니다.',
      'if / unless / as long as / in case절은 어떤 사실을 단정하기보다, 그 조건이 성립할 때의 결과를 연결합니다.',
      'because / since / as로 이유와 배경을, although / though / even though로 양보와 예상 밖의 상황을 표현합니다.',
      'so that으로 목적을, so ... that / such ... that으로 정도에 따른 결과를 구분합니다.',
      '시간·조건절에서 미래의 일을 말하더라도 기본적으로 현재형이 쓰입니다.',
      '한 줄 정리 : 부사절은 중심 문장에 ‘언제, 어떤 조건에서, 왜, 어떤 상황인데도, 무엇을 위해, 어떤 결과로’라는 정보를 덧붙입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '이번 단원의 핵심',
    paragraphs: [
      '부사절은 주어와 동사를 가진 하나의 절이지만, 문장 전체에서는 중심 내용에 추가 관계를 설명하는 역할을 합니다.',
      '<<I stayed home because I was sick.>>  →  중심 내용은 I stayed home이고, because I was sick는 왜 집에 있었는지를 설명합니다.',
      '<<I will call you when I arrive home.>>  →  when I arrive home은 언제 전화할지를 설명합니다.',
      '부사절의 핵심은 접속사의 뜻을 따로 외우는 것이 아니라, 그 절이 중심 문장에 어떤 관계를 붙이는지 읽는 것입니다.',
      '한 줄 정리 : 부사절의 종류는 ‘무엇을 설명하는가?’라는 질문으로 구분합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 시간 · when / before / after / while / until / as soon as',
    paragraphs: [
      '시간 부사절은 중심 내용이 언제 일어나는지, 두 사건이 어떤 순서나 겹침을 가지는지 설명합니다.',
      '<<when>> 특정 시점  <<I called him when I arrived home.>>',
      '<<before>> 한 사건보다 먼저  <<I washed my hands before I ate dinner.>>',
      '<<after>> 한 사건이 끝난 뒤  <<I went home after school ended.>>',
      '<<while>> 두 사건의 시간이 겹침  <<I listened to music while I was studying.>>',
      '같은 while이라도 두 내용을 나란히 대조할 때는 ‘동안’이 아니라 ‘반면’으로 읽습니다. <<Mina likes tea, while Joon prefers coffee.>>  →  미나는 차를 좋아하고, 준은 커피를 더 좋아합니다. 구조는 접속사 + 절이지만, 문맥에서 시간인지 대조인지를 가립니다.',
      '<<until>> 특정 시점까지 지속  <<I waited until he came.>>',
      '<<as soon as>> 한 사건에 바로 이어짐  <<I called my mother as soon as I arrived home.>>  →  집에 도착하자마자 어머니께 전화했습니다. when보다 ‘바로 이어서’라는 긴박한 느낌이 있습니다.',
      '한 줄 정리 : 시간 접속사는 두 사건의 시점·순서·겹침·지속·바로 이음의 관계를 보여 줍니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52e-a1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I called him ___ I arrived home.',
        options: ['when', 'because', 'if', 'although'],
        correctIndex: 0,
        explanation: '도착한 시점에 전화했다는 시간 관계입니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-a2',
        prompt: '‘저녁을 먹기 전에’의 뜻은?',
        sentence: 'I washed my hands ___ I ate dinner.',
        options: ['after', 'before', 'while', 'until'],
        correctIndex: 1,
        explanation: '손 씻기가 식사보다 먼저입니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-a3',
        prompt: '두 행동의 시간이 겹치는 표현은?',
        sentence: 'I listened to music ___ I was studying.',
        options: ['after', 'until', 'while', 'because'],
        correctIndex: 2,
        explanation: 'while은 두 사건이 같은 시간 범위에서 진행되는 관계를 나타냅니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-a4',
        prompt: '‘그가 올 때까지’의 뜻은?',
        sentence: 'I waited ___ he came.',
        options: ['until', 'before', 'as', 'so that'],
        correctIndex: 0,
        explanation: '기다림이 그가 오는 시점까지 지속됩니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 조건 · if / unless / as long as / in case',
    paragraphs: [
      '<<If it rains, I will stay home.>>  →  if it rains는 결과가 성립하는 조건을 제시합니다.',
      'if절은 ‘비가 온다’는 사실을 먼저 확정하는 것이 아니라, 비가 오는 경우를 조건으로 놓고 그때의 결과를 연결합니다.',
      'If it rains = 조건, I will stay home = 그 조건에서의 결과.',
      'if절을 읽을 때는 ‘이 일이 사실인가?’보다 ‘어떤 조건을 제시하고 있는가?’를 먼저 봅니다.',
      '<<Unless it rains, we will start.>>  →  unless는 if not에 가깝습니다. ‘비가 오지 않으면 출발한다’이니, 예외가 되는 조건을 막아 두는 느낌입니다. 비가 오는 경우는 출발하지 않겠다는 뜻이 됩니다.',
      '<<You can stay here as long as you keep quiet.>>  →  as long as는 ‘~하는 한, 그 조건이 유지되는 동안’입니다. 조용히 하는 상태가 이어지는 한 머무를 수 있다는 조건입니다.',
      '<<Take an umbrella in case it rains.>>  →  in case는 ‘~할 경우에 대비하여’입니다. 비가 온다고 단정하지 않고, 그 가능성에 미리 준비하는 느낌입니다.',
      '한 줄 정리 : if는 조건을 열고, unless는 예외 조건을 막으며, as long as는 조건의 유지를, in case는 만일의 대비를 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52e-b4',
        prompt: 'Unless it rains, we will start.와 가장 가까운 의미는?',
        sentence: 'Unless it rains, we will start.',
        options: [
          '비가 오면 출발한다',
          '비가 오지 않으면 출발한다',
          '비가 오는 동안 출발한다',
          '비가 오자마자 출발한다',
        ],
        correctIndex: 1,
        explanation: 'unless는 if not에 가깝습니다. 비가 오는 예외를 막아 두고, 그렇지 않으면 출발한다는 느낌입니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-b5',
        prompt: 'as long as의 기본 느낌은?',
        sentence: 'You can stay here as long as you keep quiet.',
        options: [
          '~하자마자',
          '~하는 한 / 그 조건이 유지되는 동안',
          '~인데도',
          '~하기 위해서',
        ],
        correctIndex: 1,
        explanation: 'as long as는 그 조건이 유지되는 한 주절이 성립한다는 느낌을 줍니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 시간·조건절에서 미래 의미의 현재형',
    paragraphs: [
      '<<I will call you when I arrive.>>  →  미래의 도착이지만 when절에서는 arrive를 씁니다.',
      '<<If it rains tomorrow, I will stay home.>>  →  tomorrow가 있어도 if절에서는 rains를 씁니다.',
      '문장 전체의 미래 시점은 주절의 will이 이미 표시합니다. 시간·조건절은 그 미래 안에서 ‘언제’ 또는 ‘어떤 조건에서’인지를 설명하므로, 기본적으로 현재형을 사용합니다.',
      'when I arrive (O) / when I will arrive (학습 단계에서 피함)\n'
          'if it rains (O) / if it will rain (피함)\n'
          'before she leaves (O) / before she will leave (피함)',
      '이 규칙은 모든 미래 문장에서 will을 금지한다는 뜻이 아닙니다. 미래를 나타내는 일반적인 시간·조건 부사절의 기본 패턴입니다. as soon as / unless / as long as / in case처럼 시간·조건을 잇는 접속사에도 같은 현재형 원칙이 적용됩니다.',
      '한 줄 정리 : 문장 전체의 미래는 주절이 표시하고, 시간·조건절은 기본적으로 현재형으로 관계를 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52e-b1',
        prompt: '빈칸에 알맞은 것은?',
        sentence: '___ it rains, I will stay home.',
        options: ['If', 'Because of', 'During', 'But'],
        correctIndex: 0,
        explanation: '비가 오는 경우를 조건으로 제시합니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-b2',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'I will call you when I ___.',
        options: ['will arrive', 'arrive', 'arrived', 'arriving'],
        correctIndex: 1,
        explanation: '미래 의미의 시간절에서는 기본적으로 현재형을 씁니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-b3',
        prompt: '빈칸에 알맞은 것은?',
        sentence: 'If it ___ tomorrow, I will stay home.',
        options: ['will rain', 'rains', 'raining', 'rain will'],
        correctIndex: 1,
        explanation: '조건절에서 미래 의미라도 현재형 rains를 씁니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 이유 · because / since / as',
    paragraphs: [
      '<<I stayed home because I was sick.>>  →  because는 이유를 직접적으로 연결합니다.',
      '<<Since it was late, we went home.>>  →  since는 이유나 이미 주어진 배경을 덧붙일 때 자주 쓰입니다.',
      '<<As I was tired, I went to bed early.>>  →  as도 이유·배경을 자연스럽게 덧붙일 수 있습니다.',
      '세 표현을 완전히 같은 말로 외우기보다, because가 가장 직접적인 이유 표현이고 since/as는 이유를 배경처럼 덧붙이는 경우가 많다는 정도로 이해하면 충분합니다.',
      '한 줄 정리 : 이유 부사절은 중심 내용이 왜 일어났는지를 설명합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 양보 · although / though / even though',
    paragraphs: [
      '<<Although I was tired, I studied.>>  →  피곤하다는 배경에서 예상되는 결과와 달리 실제로 공부했습니다.',
      '<<Though it was cold, we went outside.>>  →  though도 although와 비슷한 양보 관계를 나타냅니다.',
      '<<Even though it was raining heavily, they played outside.>>  →  although / though와 같은 양보 관계이지만, ‘그런 상황인데도’라는 느낌이 더 강합니다. 비가 많이 오는 상황임에도 밖에서 놀았다는 예외성이 더 선명하게 들립니다.',
      '양보절은 ‘A라면 보통 B일 것 같다’는 예상이 있지만, 실제 중심 내용은 그 예상과 다르게 이어지는 관계를 보여 줍니다.',
      '한 줄 정리 : 양보 부사절은 예상과 어긋나는 배경을 중심 내용에 붙입니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52e-c1',
        prompt: '가장 직접적인 이유 표현은?',
        sentence: 'I stayed home ___ I was sick.',
        options: ['because', 'although', 'while', 'so that'],
        correctIndex: 0,
        explanation: 'because는 이유를 직접 제시합니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-c2',
        prompt: '‘피곤했지만’의 뜻은?',
        sentence: '___ I was tired, I studied.',
        options: ['Because', 'Although', 'If', 'Until'],
        correctIndex: 1,
        explanation: '예상과 어긋나는 배경을 나타내는 양보절입니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-c3',
        prompt: 'even though의 기본 관계는?',
        sentence: 'Even though it was raining, they played.',
        options: ['시간 관계', '조건 관계', '강한 양보', '목적 관계'],
        correctIndex: 2,
        explanation: '실제 사실임에도 예상과 다른 결과가 이어짐을 강하게 강조합니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '6. 목적 · so that',
    paragraphs: [
      '<<I spoke slowly so that everyone could understand.>>  →  천천히 말한 목적이 everyone could understand입니다.',
      '<<She left early so that she could catch the bus.>>  →  일찍 출발한 목적을 so that절이 설명합니다.',
      '목적의 so that은 can / could / will / would처럼 가능성·의도를 드러내는 조동사와 자주 함께 갑니다. so that을 목적 관계로 읽기 쉬운 이유입니다.',
      '같은 so that이라도 조동사 없이 뒤 절이 실제 일어난 일처럼 읽히면, 목적보다 결과에 가깝게 이해될 수 있습니다. <<He spoke clearly so that everyone understood.>>  →  모두가 이해했다는 결과로 읽히는 경우입니다. 목적을 분명히 하려면 so that everyone could understand처럼 의도·가능성을 드러내는 편이 더 분명합니다.',
      'so that은 중심 행동을 ‘무엇을 위해 했는가?’라는 질문으로 먼저 읽습니다. 결과가 더 자연스러우면, 뒤에서 배울 so ... that의 결과 관계와 함께 자리를 가립니다.',
      '한 줄 정리 : so that은 목적을 나타내는 것이 기본이며, can / could류와 자주 함께 가고, 실제 결과처럼 읽히는 경우와 구분이 필요합니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '7. 결과 · so ... that / such ... that',
    paragraphs: [
      '<<He was so tired that he fell asleep.>>  →  so + 형용사 tired + that + 결과',
      '<<She ran so quickly that I could not catch her.>>  →  so + 부사 quickly + that + 결과',
      '<<It was such a difficult test that many students failed.>>  →  such + 명사 중심 표현 a difficult test + that + 결과',
      '목적의 so that과 결과의 so ... that은 모양이 비슷하지만 구조와 의미가 다릅니다.',
      '한 줄 정리 : 결과 표현은 앞의 정도가 커서 뒤의 결과로 이어지는 관계를 나타냅니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52e-d1',
        prompt: '목적을 나타내는 표현은?',
        sentence: 'I spoke slowly ___ everyone could understand.',
        options: ['so that', 'so ... that', 'although', 'until'],
        correctIndex: 0,
        explanation: '모두가 이해하도록이라는 목적입니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-d2',
        prompt: '알맞은 구조는?',
        sentence: 'He was ___ tired ___ he fell asleep.',
        options: ['so / that', 'such / that', 'because / so', 'if / that'],
        correctIndex: 0,
        explanation: '형용사 tired의 정도가 결과로 이어집니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-d3',
        prompt: '알맞은 구조는?',
        sentence: 'It was ___ a difficult test ___ many students failed.',
        options: ['so / that', 'such / that', 'although / but', 'when / that'],
        correctIndex: 1,
        explanation: '명사 중심 표현 a difficult test 앞에는 such가 옵니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '8. 비슷해 보여도 관계는 다르다',
    paragraphs: [
      '<<I stayed home because it was raining.>>  →  집에 있었던 이유',
      '<<It was raining, so I stayed home.>>  →  앞 내용에서 결과',
      '<<Although I was tired, I studied.>>  →  피곤함을 양보·배경으로 붙임',
      '<<I was tired, but I studied.>>  →  두 내용을 대등하게 대비',
      '<<I spoke slowly so that everyone could understand.>>  →  목적',
      '<<I spoke so slowly that everyone understood.>>  →  정도에 따른 결과',
      '해석이 비슷하더라도 문장 속 관계가 다를 수 있습니다. 접속사를 고를 때는 중심 내용과 종속절 사이의 의미 관계를 먼저 확인합니다.',
      '한 줄 정리 : 뜻이 비슷한 표현은 ‘이유·결과·양보·대비·목적’ 중 어떤 관계인지 구분합니다.',
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'd52e-e1',
        prompt: 'so의 관계는?',
        sentence: 'It was raining, so I stayed home.',
        options: ['이유', '결과', '양보', '시간'],
        correctIndex: 1,
        explanation: '앞의 비가 온다는 내용에서 집에 있었다는 결과가 이어집니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-e2',
        prompt: 'because절의 관계는?',
        sentence: 'I stayed home because it was raining.',
        options: ['결과', '목적', '이유', '조건'],
        correctIndex: 2,
        explanation: '왜 집에 있었는지를 설명합니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-e3',
        prompt: '두 문장의 차이는?',
        sentence:
            'I spoke slowly so that everyone could understand. / I spoke so slowly that everyone understood.',
        options: [
          '둘 다 조건',
          '앞은 목적, 뒤는 결과',
          '앞은 결과, 뒤는 이유',
          '차이가 없음',
        ],
        correctIndex: 1,
        explanation: 'so that은 목적, so + 부사 + that은 정도에 따른 결과입니다.',
      ),
      GrammarMcProblem(
        id: 'd52e-e4',
        prompt: '두 문장의 차이로 알맞은 것은?',
        sentence: 'I was tired, but I studied. / Although I was tired, I studied.',
        options: [
          '접속사만 다를 뿐 두 문장은 완전히 같은 구조이다',
          '앞은 대등한 대비, 뒤는 종속된 양보·배경',
          '앞은 이유를 잇고 뒤는 결과를 잇는 연결이다',
          '앞은 시간을 잇고 뒤는 조건을 잇는 연결이다',
        ],
        correctIndex: 1,
        explanation: 'but은 등위접속사, although는 양보 부사절 접속사입니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '부사절은 중심 문장에 시간·조건·이유·양보·목적·결과를 덧붙입니다.',
      '접속사의 번역만 외우기보다 종속절이 중심 내용에 어떤 관계를 설명하는지 먼저 묻고, 시간·조건절에서는 미래 의미라도 기본적으로 현재형을 사용한다는 구조를 함께 확인합니다.',
      '부사절이 앞에 오면 쉼표가 절의 경계를 보여 주는 경우가 많습니다.',
      '다음 단원 명사절접속사1에서는 that절이 명사 자리를 채우는 구조를 읽습니다.',
    ],
  ),
];
