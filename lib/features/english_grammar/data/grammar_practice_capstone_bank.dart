import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// Lv1~32 구 캡스톤 뱅크 — 퀴즈(E-GR-B-Q) · 작문(E-GR-B-W)
/// 맵에서는 제거됨(22–29는 기초 단원·종합). 뱅크는 테스트/이관용으로 유지.

const grammarCycle1CapstoneLevels = <GrammarLevel>[
  GrammarLevel(
    id: 'E-GR-B-Q',
    unitIndex: 27,
    kind: GrammarNodeKind.practice,
    titleKo: '27 Lv1~32 개념이해 퀴즈',
    subtitleKo: '왜 쓰는가 · 핵심 vs 수식 · 관점·자리',
    goalKo: '형식을 고르는 것이 아니라, 그 문법이 해석에 하는 일을 말한다.',
  ),
  GrammarLevel(
    id: 'E-GR-B-W',
    unitIndex: 31,
    kind: GrammarNodeKind.practice,
    titleKo: '31 Lv1~32 작문',
    subtitleKo: '뼈대를 영어로 세우기',
    goalKo: 'Lv1~32에서 익힌 관계를 한글에서 영어 뼈대로 다시 세운다.',
  ),
];

final bqPracticeBank = <GrammarPracticeItem>[
  gInterpret(
    'bq-i1',
    'Birds fly in the sky.',
    [
      'in the sky가 핵심이고 Birds fly는 장면이다',
      'Birds–fly가 핵심이고 in the sky는 어디서라는 수식어구이다',
      'sky가 주어이다',
      '수식어구가 없으면 문장이 서지 않는다',
    ],
    1,
    '핵심은 “누가 무슨 일을 하는가”입니다. Birds–fly가 그 한 줄입니다. '
        'in the sky는 하늘에서라는 장면을 더할 뿐, 없어도 “새들이 난다”는 남습니다. '
        '문법은 이 자리(핵심/수식)를 표시해 주려고 있습니다. '
        '단어를 앞에서부터 붙이는 일과는 다릅니다.',
    prompt: '이 문장에서 문법이 하는 일에 가장 가까운 것은?',
  ),
  gInterpret(
    'bq-i2',
    'The door was opened.',
    [
      '누가 열었는지를 앞으로 내세우려고 수동을 쓴다',
      '문이 열렸다는 결과·받는 쪽에 초점을 두려고 수동을 쓴다',
      '사건이 능동과 완전히 다른 일이 되어서 수동을 쓴다',
      '과거형을 만들려고 수동을 쓴다',
    ],
    1,
    '수동은 사건을 바꾸는 변환 공식이 아닙니다. '
        '같은 일(문이 열림)을 받는 쪽·결과 쪽으로 내세울 때 씁니다. '
        'Someone opened the door는 누가 했는지가 앞에 옵니다. '
        'The door was opened는 문에 무슨 일이 있었는지를 이야기 중심에 둡니다.',
    prompt: '왜 수동으로 말했는가?',
  ),
  gInterpret(
    'bq-i3',
    'You must wear a helmet.',
    [
      'must는 시제를 과거로 바꾸려고 있다',
      'must는 사건(wear) 위에 태도·의무 층을 올리려고 있다',
      'must는 주어를 받는 쪽으로 뒤집으려고 있다',
      'must는 명사를 설명하는 수식어구이다',
    ],
    1,
    '조동사는 일의 뼈대를 대신하지 않습니다. wear가 일이고, must는 그 일 위에 “해야 한다”는 태도를 올립니다. '
        '그래서 해석은 “헬멧을 쓴다”가 아니라 “헬멧을 써야 한다”가 됩니다. '
        'be(상태 연결)와 자리도 다릅니다. 조동사는 태도 층입니다.',
    prompt: '왜 조동사 must가 있는가?',
  ),
  gInterpret(
    'bq-i4',
    'I saw a swimming boy. / Swimming is fun.',
    [
      '둘 다 주어 자리의 동명사이다',
      '앞은 boy를 설명하는 현재분사, 뒤는 주어 자리의 동명사이다',
      '둘 다 진행형이다',
      '-ing면 항상 같은 문법이다',
    ],
    1,
    '형태가 -ing로 같아도 하는 일이 다릅니다. '
        'a swimming boy에서 swimming은 boy를 설명합니다. 명사가 하는 일을 붙이는 현재분사입니다. '
        'Swimming is fun에서 swimming은 주어 자리입니다. 그 일 자체를 이름 붙인 동명사입니다. '
        '먼저 물을 것은 “누구를 설명하는가, 아니면 명사 자리인가?”입니다.',
    prompt: '왜 한쪽은 분사이고 한쪽은 동명사인가?',
  ),
  gInterpret(
    'bq-i5',
    'I need a pen. / I need the pen.',
    [
      '관사는 발음을 예쁘게 하려고 붙인다',
      'a는 아직 정하지 않은 하나, the는 정해진 그것을 가리키려고 있다',
      'a와 the는 같은 뜻이다',
      'the는 복수일 때만 쓴다',
    ],
    1,
    '관사는 명사 시험이 아니라 “어느 것인지”를 알려 주는 표시입니다. '
        'a pen은 아직 어느 펜인지 정하지 않은 하나입니다. '
        'the pen은 말하는 사람과 듣는 사람이 아는 그 펜입니다. '
        '같은 pen이라도 관사가 바뀌면 해석의 ‘누구/무엇’이 달라집니다.',
    prompt: '왜 a와 the를 가리는가?',
  ),
  gInterpret(
    'bq-i6',
    'She opened the door.',
    [
      'the door는 언제·어디서라는 장면이다',
      'opened가 향하는 대상이라서 핵심 관계의 한 축이다',
      'the door가 주어이다',
      '대상을 빼도 동사 의미는 흔들리지 않는다',
    ],
    1,
    '3형식에서 동사 의미는 “어디에 닿는가”가 한 축입니다. '
        'opened는 열다이고, 실제로 열린 것은 the door입니다. '
        'She opened.만 있으면 “무엇을?”이 비어 이야기가 흔들립니다. '
        '그래서 대상은 수식어구가 아니라 핵심 관계입니다.',
    prompt: 'the door는 왜 핵심에 가까운가?',
  ),
  gInterpret(
    'bq-i7',
    'The cake was baked.',
    [
      '행위자를 꼭 밝혀야 해서 by를 빼면 안 된다',
      '받는 쪽이 앞이고, 누가 했는지는 수식어구라 빼도 일이 서는 경우가 많다',
      '수동은 항상 by구가 있어야 한다',
      'baked는 조동사이다',
    ],
    1,
    '수동은 케이크가 구워졌다는 결과에 초점을 둡니다. '
        'by the cook 같은 행위자 구는 전치사구, 곧 수식어구입니다. '
        '누가 했는지가 중요하지 않거나 뻔하면 빼는 것이 자연스럽습니다. '
        '문법이 하는 일은 “받는 쪽을 앞으로”이지, by를 외우게 하는 일이 아닙니다.',
    prompt: '왜 행위자를 안 밝혔는가?',
  ),
  gInterpret(
    'bq-i8',
    'He can swim.',
    [
      'can은 swim을 과거로 만든다',
      'can은 swim이라는 일 위에 가능이라는 태도 층을 올린다',
      'can은 he를 설명하는 현재분사이다',
      'can은 주어를 받는 쪽으로 뒤집는다',
    ],
    1,
    '핵심 일은 swim입니다. can은 그 일 위에 “할 수 있다”는 태도를 올립니다. '
        '시제처럼 카메라를 옮기는 말도 아니고, 수동처럼 관점을 뒤집는 말도 아닙니다. '
        '조동사가 있는 이유는 일의 힘·태도·가능성을 해석에 더하기 위해서입니다.',
    prompt: '왜 can이 붙어 있는가?',
  ),
  gInterpret(
    'bq-ox1',
    '수식어구가 없어도 문장의 핵심(주어–동사)은 설 수 있다.',
    ['O', 'X'],
    0,
    '핵심은 주어와 동사가 만드는 한 줄입니다. '
        '장면(언제·어디서)은 없어도 이야기가 남습니다. '
        '그래서 해석은 수식어구부터가 아니라 핵심부터 읽습니다.',
    prompt: '이 설명이 맞으면 O, 틀리면 X',
  ),
  gInterpret(
    'bq-ox2',
    '능동을 수동으로 바꾸면 사건 자체가 다른 일이 된다.',
    ['O', 'X'],
    1,
    '사건은 같고 관점이 바뀝니다. '
        'The cook baked the cake와 The cake was baked는 같은 굽는 일입니다. '
        '앞으로 내세우는 말(요리사 vs 케이크)이 달라질 뿐입니다.',
    prompt: '이 설명이 맞으면 O, 틀리면 X',
  ),
  gInterpret(
    'bq-ox3',
    '-ing이면 항상 동명사이다.',
    ['O', 'X'],
    1,
    '같은 -ing라도 하는 일이 다릅니다. '
        '명사 자리면 동명사, 옆 명사를 설명하면 현재분사, be와 한 덩어리면 진행형입니다. '
        '형태를 외우기보다 “이 말이 어떤 자리에 있는가?”를 묻습니다.',
    prompt: '이 설명이 맞으면 O, 틀리면 X',
  ),
  gInterpret(
    'bq-ox4',
    '조동사는 사건 위에 태도·가능·의무 층을 올리려고 있다.',
    ['O', 'X'],
    0,
    'can·must·will은 일의 뼈대를 대신하지 않습니다. '
        '그 일 위에 힘과 태도를 올립니다. '
        '그래서 해석에 “할 수 있다 / 해야 한다 / 하겠다”가 생깁니다.',
    prompt: '이 설명이 맞으면 O, 틀리면 X',
  ),
  gInterpret(
    'bq-i9',
    'I want to swim.',
    [
      'to swim은 이미 끝난 수영을 과거로 말한다',
      'to swim은 명사 swim을 현재분사로 붙인다',
      'to swim은 원하는 앞일·할 일을 잇는다',
      'to swim은 주어를 받는 쪽으로 뒤집는다',
    ],
    2,
    'want 뒤에 to swim이 오면, 원하는 것은 앞으로 할 수영입니다. '
        '이미 한 일이 아니라 하려는 앞일입니다. '
        'to+원형이 그 앞일을 문장에 잇습니다. '
        'like swimming의 활동 이름과 쓰임이 다릅니다.',
    prompt: 'to swim이 이 문장에서 하는 일에 가장 가까운 것은?',
  ),
  gInterpret(
    'bq-i10',
    'I was tired, so I slept.',
    [
      'so가 피곤함과 잠, 두 이야기를 결과로 잇는다',
      'so가 tired를 현재분사로 만든다',
      'so가 주어를 받는 쪽으로 뒤집는다',
      'so가 시제를 과거로만 바꾼다',
    ],
    0,
    '앞 줄은 피곤했다, 뒤 줄은 잤다입니다. '
        'so는 그래서라는 결과로 두 핵심을 잇는 접착제입니다. '
        '접속사는 새 사건이 아니라 이야기 두 줄을 한 문장에 붙입니다. '
        'because는 이유를 밝히는 쪽으로, 방향이 다릅니다.',
    prompt: 'so가 이 문장에서 하는 일에 가장 가까운 것은?',
  ),
  gInterpret(
    'bq-i11',
    'I wonder where she is.',
    [
      'where is she를 그대로 넣는다',
      '접속사 so로 두 줄을 잇는다',
      '가정법 were를 쓴다',
      'where she is처럼 절 안은 주어 다음 동사다',
    ],
    3,
    '묻는 말을 큰 문장 안으로 넣을 때 절 안은 평서입니다. '
        'where she is입니다. where is she를 그대로 넣지 않습니다. '
        '큰 줄은 I wonder입니다. '
        '어순만 바꾸면 됩니다.',
    prompt: '안으로 넣을 때 가까운 그림은?',
  ),
  gInterpret(
    'bq-i12',
    'When it rained, we stayed.',
    [
      'when이 명사 rain만 붙이는 전치사다',
      'when이 때를 열고, 뒤에 주어+동사 절이 온다',
      'when이 목적을 to로 잇는다',
      'when이 주어를 받는 쪽으로 뒤집는다',
    ],
    1,
    'when이 때를 엽니다. '
        'it rained는 주어+동사 절입니다. '
        '주절 we stayed가 뼈대입니다. '
        '접속사 뒤에 절이 붙어 장면을 엽니다.',
    prompt: 'when이 이 문장에서 하는 일에 가장 가까운 것은?',
  ),
  gInterpret(
    'bq-i13',
    'Even though it rained, we went out.',
    [
      '비는 올지도 모르는 가정이다',
      'because와 같은 이유이다',
      '비는 이미 온 사실이고, 그런데도 나갔다',
      '말끝 though와 같은 자리이다',
    ],
    2,
    'even though는 그런데도입니다. '
        '절 안 it rained는 이미 온 사실입니다. '
        'even if it rains는 올지도 모르는 가정입니다. '
        '사실이냐 가정이냐로 고릅니다.',
    prompt: 'even though it rained에서 비는?',
  ),
  gInterpret(
    'bq-i14',
    'He is taller than me.',
    [
      'he를 설명하는 관계절이다',
      '목적을 to로 붙인다',
      '수동으로 뒤집는다',
      '키를 견주는 기준을 than me로 잇는다',
    ],
    3,
    'taller는 더 크다는 뜻입니다. '
        'than me가 견주는 기준입니다. '
        '비교는 누구와 누구를 한 줄에 놓는 일입니다. '
        '먼저 대상과 기준을 잡습니다.',
    prompt: 'than me가 하는 일에 가장 가까운 것은?',
  ),
  gInterpret(
    'bq-i15',
    'The boy who smiled is my friend.',
    [
      '문장의 핵심 동사를 바꾼다',
      'boy가 어느 소년인지를 who smiled가 잇는다',
      '장소를 더하는 전치사구이다',
      '비교의 기준을 잇는다',
    ],
    1,
    '뼈대는 The boy is my friend입니다. '
        'who smiled는 어느 소년인지를 잇는 작은 문장입니다. '
        '주격: 소년이 미소 지은 쪽입니다. '
        '핵 주어 boy에 is가 앉습니다.',
    prompt: 'who smiled가 하는 일에 가장 가까운 것은?',
  ),
  gInterpret(
    'bq-i16',
    'If I were a bird, I would fly.',
    [
      '어제 새였다는 과거 사실이다',
      '목적을 to로 잇는다',
      '실제로 새가 아님을 표시한다',
      '비교의 기준을 잇는다',
    ],
    2,
    'were는 어제 새였다는 과거 사실이 아닙니다. '
        '실제로 새가 아님을 표시하는 지금-가정입니다. '
        'would fly는 그 그림 위의 날 텐데입니다. '
        '모양은 과거처럼 보여도 하는 일은 비현실입니다.',
    prompt: 'were가 이 문장에서 하는 일은?',
  ),
];

final bwPracticeBank = <GrammarPracticeItem>[
  gCompose(
    'bw-c1',
    '고양이들이 잔다.',
    ['Cats', 'sleep'],
    '이 문장은 수식어구 없이 핵심만 있습니다. '
        'Cats가 주어, sleep이 동사라서 “고양이들이 잔다”가 됩니다. '
        '영어는 누가(주어) 다음에 바로 무슨 일(동사)을 둡니다. '
        '장면이 없으면 핵심만 놓으면 됩니다.',
  ),
  gCompose(
    'bw-c2',
    '새들이 하늘에서 난다.',
    ['Birds', 'fly', 'in', 'the', 'sky'],
    '핵심은 Birds–fly입니다. in the sky는 어디서 나는지를 더하는 수식어구입니다. '
        '수식어구는 핵심이 아니므로 보통 뒤에 붙입니다. '
        '먼저 “새들이 난다”를 세우고, 그다음 하늘을 붙입니다.',
  ),
  gCompose(
    'bw-c3',
    '문이 열렸다.',
    ['The', 'door', 'was', 'opened'],
    '받는 쪽 the door를 앞으로 내세운 수동입니다. '
        'was opened는 열렸다는 결과이고, 누가 열었는지는 말하지 않습니다. '
        '행위자가 중요하지 않으면 빼는 것이 자연스럽습니다. '
        '사건이 달라진 것이 아니라 초점이 문으로 간 것입니다.',
  ),
  gCompose(
    'bw-c4',
    '그는 수영할 수 있다.',
    ['He', 'can', 'swim'],
    '일은 swim입니다. can은 그 일 위에 가능이라는 태도 층을 올립니다. '
        '조동사 뒤에는 원형을 둡니다. '
        '해석은 “수영한다”가 아니라 “수영할 수 있다”입니다.',
  ),
  gCompose(
    'bw-c5',
    '나는 수영하는 것을 좋아한다.',
    ['I', 'like', 'swimming'],
    'like가 동사이고 swimming은 목적어 자리입니다. '
        '수영하는 그 일 자체를 이름 붙인 동명사입니다. '
        'a swimming boy처럼 명사를 설명하는 현재분사와 쓰임이 다릅니다.',
  ),
  gCompose(
    'bw-c6',
    '나는 수영하는 소년을 봤다.',
    ['I', 'saw', 'a', 'swimming', 'boy'],
    'saw가 동사이고 swimming은 boy를 설명합니다. '
        '명사가 하는 일을 붙이는 현재분사입니다. '
        'Swimming is fun의 주어 자리 동명사와 형태는 같아도 하는 일이 다릅니다.',
  ),
  gCompose(
    'bw-c7',
    '나는 펜이 하나 필요하다.',
    ['I', 'need', 'a', 'pen'],
    'a pen은 아직 어느 펜인지 정하지 않은 하나입니다. '
        'the pen이라고 쓰면 우리가 아는 그 펜이 됩니다. '
        '관사는 발음 장식이 아니라 “정해졌는지”를 표시합니다.',
  ),
  gCompose(
    'bw-c8',
    '그녀는 나에게 책을 주었다.',
    ['She', 'gave', 'me', 'a', 'book'],
    'gave는 누구에게(me) 무엇을(a book) 건네는 전달입니다. '
        '실제로 오가는 내용물은 a book이라 직접목적어에 가깝습니다. '
        '순서가 바뀌면 전달 그림이 흔들립니다.',
  ),
  gCompose(
    'bw-c9',
    '그녀는 행복하다.',
    ['She', 'is', 'happy'],
    'is는 행동을 나열하지 않고 주어를 상태에 잇습니다. '
        'She smiles는 일이고, She is happy는 상태입니다. '
        '같은 “주어+말”처럼 보여도 동사가 여는 이야기가 다릅니다.',
  ),
  gCompose(
    'bw-c10',
    '그녀가 문을 열었다.',
    ['She', 'opened', 'the', 'door'],
    'opened는 대상에 닿는 일입니다. 실제로 열린 것은 the door입니다. '
        '대상을 빼면 “무엇을?”이 비어 의미가 흔들립니다. '
        'the door는 장면이 아니라 핵심 관계의 한 축입니다.',
  ),
  gCompose(
    'bw-c11',
    '그 개는 소파 위에서 잔다.',
    ['The', 'dog', 'sleeps', 'on', 'the', 'sofa'],
    '핵은 The dog–sleeps입니다. '
        'on the sofa는 어디서라는 장면입니다. '
        'the는 정해진 그 개를 가리키는 말입니다.',
  ),
  gCompose(
    'bw-c12',
    '문은 열려 있어야 한다.',
    ['The', 'door', 'must', 'be', 'opened'],
    '받는 쪽 the door를 앞에 둔 수동입니다. '
        'must는 해야 한다는 태도 층입니다. '
        '핵 위에 관점과 태도를 올린 그림입니다.',
  ),
  gCompose(
    'bw-c13',
    '나는 수영하고 싶다.',
    ['I', 'want', 'to', 'swim'],
    'to swim은 하려는 앞일입니다. '
        'want 뒤에 할 일을 잇는 자리입니다. '
        'like swimming의 활동 이름과 다른 것입니다.',
  ),
  gCompose(
    'bw-c14',
    '나는 피곤해서 잤다.',
    ['I', 'was', 'tired', 'so', 'I', 'slept'],
    '앞 이야기는 피곤했다, 뒤는 잤다입니다. '
        'so가 그래서라는 결과로 잇는 접착제입니다. '
        '이야기 두 줄을 한 문장에 붙인 것입니다.',
  ),
  gCompose(
    'bw-c15',
    '그는 나보다 키가 크다.',
    ['He', 'is', 'taller', 'than', 'me'],
    'taller는 더 크다는 뜻입니다. '
        'than me가 견주는 기준입니다. '
        '대상과 기준을 한 줄에 둔 비교입니다.',
  ),
  gCompose(
    'bw-c16',
    '미소 지은 그 소년은 내 친구이다.',
    ['The', 'boy', 'who', 'smiled', 'is', 'my', 'friend'],
    '뼈대는 The boy is my friend입니다. '
        'who smiled가 어느 소년인지를 잇는 주격입니다. '
        '핵 주어 boy에 is가 앉은 그림입니다.',
  ),
  gCompose(
    'bw-c17',
    '내가 새라면 날 텐데.',
    ['If', 'I', 'were', 'a', 'bird', 'I', 'would', 'fly'],
    'were는 어제 새였다는 과거가 아니라 지금-가정입니다. '
        '실제로 새가 아님을 표시하는 말입니다. '
        'would fly는 그 그림 위의 날 텐데입니다.',
  ),
  gCompose(
    'bw-c18',
    '그녀가 어디 있는지 궁금하다.',
    ['I', 'wonder', 'where', 'she', 'is'],
    '묻는 말을 안으로 넣은 그림입니다. '
        '절 안은 where she is, 평서입니다. '
        '큰 줄은 I wonder입니다.',
  ),
  gCompose(
    'bw-c19',
    '비가 왔는데도 우리는 나갔다.',
    ['Even', 'though', 'it', 'rained', 'we', 'went', 'out'],
    'even though는 그런데도, 이미 사실입니다. '
        'it rained는 온 일입니다. '
        '주절은 we went out입니다.',
  ),
  gCompose(
    'bw-c20',
    '책을 읽는 것이 나를 돕는다.',
    ['Reading', 'books', 'helps', 'me'],
    'Reading books가 주어 자리입니다. '
        'reading은 그 일 이름인 동명사입니다. '
        'helps가 문장의 동사입니다.',
  ),
];
