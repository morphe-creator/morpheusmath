import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

final b21PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b21-w1',
    '나는 수영하고 싶다.',
    ['I', 'want', 'to', 'swim'],
    'want 뒤에 to swim이 오면 원하는 행동이 이어집니다. '
        'to부정사는 미래시제가 아니라 마음이 가리키는 행동입니다. '
        'to 뒤에는 동사원형 swim을 둡니다.',
    distractors: ['swimming', 'swam', 'swims'],
  ),
  gCompose(
    'b21-w2',
    '그녀는 이기기를 바란다.',
    ['She', 'hopes', 'to', 'win'],
    'hope 뒤의 to win은 바라는 행동입니다. '
        '이미 이긴 결과가 아닙니다. '
        'to 뒤에는 원형 win을 둡니다.',
    distractors: ['winning', 'won', 'wins'],
  ),
  gCompose(
    'b21-w3',
    '우리는 다음 달에 여행할 계획이다.',
    ['We', 'plan', 'to', 'travel', 'next', 'month'],
    'plan이 가리키는 행동이 to travel입니다. '
        '계획은 아직 실행된 일이 아닙니다. '
        'next month는 여행 시점을 더합니다.',
    distractors: ['traveling', 'traveled', 'travels'],
  ),
  gCompose(
    'b21-w4',
    '그는 일찍 떠나기로 결정했다.',
    ['He', 'decided', 'to', 'leave', 'early'],
    'decide가 가리키는 내용이 to leave early입니다. '
        '결정한 행동을 to부정사로 잇습니다. '
        'to 뒤에는 원형 leave를 둡니다.',
    distractors: ['leaving', 'left', 'leaves'],
  ),
  gCompose(
    'b21-w5',
    '나는 공부하고 싶다.',
    ['I', 'want', 'to', 'study'],
    'want + to부정사입니다. '
        '원하는 행동이 to study입니다. '
        'to 뒤에는 원형 study를 둡니다.',
    distractors: ['studying', 'studied', 'studies'],
  ),
  gCompose(
    'b21-w6',
    '나는 빵을 사려고 밖에 나갔다.',
    ['I', 'went', 'out', 'to', 'buy', 'bread'],
    '핵심은 I went out입니다. '
        'to buy bread는 나간 목적입니다. '
        '앞 행동에 왜라고 물으면 목적 관계가 보입니다.',
    distractors: ['buying', 'bought', 'buys'],
  ),
  gCompose(
    'b21-w7',
    '그녀는 나를 도우려고 왔다.',
    ['She', 'came', 'to', 'help', 'me'],
    '온 이유는 나를 도우려는 것입니다. '
        'to help me가 목적을 잇습니다. '
        'came이 일이고 to help는 그 이유입니다.',
    distractors: ['helping', 'helped', 'helps'],
  ),
  gCompose(
    'b21-w8',
    '우리는 쉬려고 멈췄다.',
    ['We', 'stopped', 'to', 'rest'],
    '멈춘 목적은 쉬려는 것입니다. '
        'to rest가 왜 멈췄는지에 답합니다. '
        'stop to do는 멈춘 목적을 나타냅니다.',
    distractors: ['resting', 'rested', 'rests'],
  ),
  gCompose(
    'b21-w9',
    '그는 축구를 하려고 공원에 갔다.',
    ['He', 'went', 'to', 'the', 'park', 'to', 'play', 'soccer'],
    '첫 to는 전치사로 the park에 붙습니다. '
        '둘째 to는 목적의 to부정사입니다. '
        '공원에 간 이유는 축구를 하려는 것입니다.',
    distractors: ['playing', 'played', 'plays'],
  ),
  gCompose(
    'b21-w10',
    '나는 이 책을 읽고 싶다.',
    ['I', 'want', 'to', 'read', 'this', 'book'],
    'want가 가리키는 행동이 to read this book입니다. '
        'read의 목적어 this book이 to부정사 안에 있습니다. '
        '안쪽 동사 성질이 남아 있습니다.',
    distractors: ['reading', 'reads', 'reader'],
  ),
  gCompose(
    'b21-w11',
    '그는 영어를 잘 말하고 싶다.',
    ['He', 'wants', 'to', 'speak', 'English', 'well'],
    'speak → English, well → speak 관계가 남아 있습니다. '
        '바깥에서는 wants → [to speak English well]입니다. '
        'to V는 덩어리이지만 안쪽은 동사입니다.',
    distractors: ['speaking', 'spoke', 'speaks'],
  ),
  gCompose(
    'b21-w12',
    '우리는 도서관에서 공부할 계획이다.',
    ['We', 'plan', 'to', 'study', 'in', 'the', 'library'],
    'plan이 가리키는 행동이 to study입니다. '
        'in the library가 study의 장소 이미지를 더합니다. '
        '안쪽 전치사구가 동사 성질을 보여 줍니다.',
    distractors: ['studying', 'studied', 'studies'],
  ),
];

final b21bPracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b21b-w1',
    '영어를 배우는 데는 시간이 걸린다.',
    ['To', 'learn', 'English', 'takes', 'time'],
    'to learn English 전체가 주어입니다. '
        '명사적 용법으로 명사 자리를 차지합니다. '
        '무엇이 시간이 걸리는가를 보면 자리가 보입니다.',
    distractors: ['learning', 'learned', 'learns'],
  ),
  gCompose(
    'b21b-w2',
    '매일 운동하는 것은 건강에 좋다.',
    ['To', 'exercise', 'every', 'day', 'is', 'healthy'],
    'to exercise every day 전체가 주어입니다. '
        'to V 덩어리가 명사 자리를 차지합니다. '
        '안쪽 every day는 exercise를 수식합니다.',
    distractors: ['exercising', 'exercised', 'exercises'],
  ),
  gCompose(
    'b21b-w3',
    '내 꿈은 세계를 여행하는 것이다.',
    ['My', 'dream', 'is', 'to', 'travel', 'the', 'world'],
    'to travel the world가 dream의 내용을 설명하는 보어입니다. '
        '명사적 용법의 보어 자리입니다. '
        'travel의 목적어 the world가 안쪽에 남아 있습니다.',
    distractors: ['traveling', 'traveled', 'travels'],
  ),
  gCompose(
    'b21b-w4',
    '나는 해야 할 숙제가 있다.',
    ['I', 'have', 'homework', 'to', 'do'],
    'to do가 homework를 설명합니다. '
        '형용사적 용법입니다. '
        '숨은 관계는 do homework입니다.',
    distractors: ['doing', 'did', 'does'],
  ),
  gCompose(
    'b21b-w5',
    '나는 마실 것이 필요하다.',
    ['I', 'need', 'something', 'to', 'drink'],
    'to drink가 something을 설명합니다. '
        'drink → something 관계가 숨어 있습니다. '
        '형용사적 용법입니다.',
    distractors: ['drinking', 'drank', 'drinks'],
  ),
  gCompose(
    'b21b-w6',
    '그녀는 앉을 의자가 필요하다.',
    ['She', 'needs', 'a', 'chair', 'to', 'sit', 'on'],
    'sit on → a chair 관계가 남습니다. '
        '전치사가 필요한 동사는 to부정사 안에서도 전치사를 유지합니다. '
        'a chair to sit은 자연스럽지 않습니다.',
    distractors: ['sitting', 'sat', 'sits'],
  ),
  gCompose(
    'b21b-w7',
    '그에게는 이야기할 친구가 있다.',
    ['He', 'has', 'a', 'friend', 'to', 'talk', 'to'],
    'talk to → a friend 관계가 남습니다. '
        'to talk to가 friend를 설명합니다. '
        '형용사적 용법에서 전치사가 뒤에 남습니다.',
    distractors: ['talking', 'talked', 'talks'],
  ),
  gCompose(
    'b21b-w8',
    '나는 우유를 사려고 밖에 나갔다.',
    ['I', 'went', 'out', 'to', 'buy', 'milk'],
    '목적의 부사적 용법입니다. '
        '왜 나갔는가에 답합니다. '
        'to buy milk가 앞 행동에 정보를 더합니다.',
    distractors: ['buying', 'bought', 'buys'],
  ),
  gCompose(
    'b21b-w9',
    '그녀는 나를 만나려고 왔다.',
    ['She', 'came', 'to', 'see', 'me'],
    '왜 왔는지 목적을 나타냅니다. '
        '부사적 용법입니다. '
        'came이 일이고 to see me가 그 이유입니다.',
    distractors: ['seeing', 'saw', 'sees'],
  ),
  gCompose(
    'b21b-w10',
    '나는 너를 만나서 기쁘다.',
    ['I', 'am', 'happy', 'to', 'see', 'you'],
    '감정의 이유를 나타냅니다. '
        '왜 기쁜가에 to see you가 답합니다. '
        '부사적 용법입니다.',
    distractors: ['seeing', 'saw', 'sees'],
  ),
  gCompose(
    'b21b-w11',
    '그녀는 그 소식을 듣고 놀랐다.',
    ['She', 'was', 'surprised', 'to', 'hear', 'the', 'news'],
    '감정의 이유를 나타냅니다. '
        'to hear the news가 왜 놀랐는지 설명합니다. '
        'hear의 목적어 the news가 안쪽에 있습니다.',
    distractors: ['hearing', 'heard', 'hears'],
  ),
  gCompose(
    'b21b-w12',
    '나는 빨리 풀어야 할 문제가 있다.',
    ['I', 'have', 'a', 'problem', 'to', 'solve', 'quickly'],
    'to solve quickly가 problem을 설명합니다. '
        '형용사적 용법입니다. '
        'solve → a problem, quickly → solve 관계가 남아 있습니다.',
    distractors: ['solving', 'solved', 'solves'],
  ),
];

final b21cPracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b21c-w1',
    '나는 독서를 즐긴다.',
    ['I', 'enjoy', 'reading'],
    'enjoy 뒤에는 동명사가 자연스럽습니다. '
        'to read를 두면 결합 습관에 맞지 않습니다. '
        '독서라는 활동 자체를 즐깁니다.',
    distractors: ['to', 'read', 'reads'],
  ),
  gCompose(
    'b21c-w2',
    '그녀는 더 열심히 공부하기로 결정했다.',
    ['She', 'decided', 'to', 'study', 'harder'],
    'decide 뒤에는 to부정사가 자연스럽습니다. '
        '결정한 내용이 to study harder입니다. '
        'studying harder는 이 결합에서 어색합니다.',
    distractors: ['studying', 'studied', 'studies'],
  ),
  gCompose(
    'b21c-w3',
    '그는 담배 피우는 것을 그만두었다.',
    ['He', 'stopped', 'smoking'],
    'smoking이라는 행동 자체를 중단했습니다. '
        'stop doing은 그 행동을 멈춥니다. '
        'stop to smoke와 의미가 다릅니다.',
    distractors: ['to', 'smoke', 'smokes'],
  ),
  gCompose(
    'b21c-w4',
    '그는 담배를 피우려고 멈췄다.',
    ['He', 'stopped', 'to', 'smoke'],
    '멈춘 목적이 to smoke입니다. '
        '먼저 멈추는 행동이 있고 to V가 목적을 설명합니다. '
        'stop smoking과 관계가 다릅니다.',
    distractors: ['smoking', 'smoked', 'smokes'],
  ),
  gCompose(
    'b21c-w5',
    '나는 그녀를 만났던 것을 기억한다.',
    ['I', 'remember', 'meeting', 'her'],
    '이미 있었던 경험을 기억합니다. '
        'remember doing은 기억 속 내용입니다. '
        'remember to do와 시간·의도 관계가 다릅니다.',
    distractors: ['to', 'meet', 'meets'],
  ),
  gCompose(
    'b21c-w6',
    '그녀에게 전화할 것을 기억해라.',
    ['Remember', 'to', 'call', 'her'],
    '해야 할 행동을 잊지 말라는 뜻입니다. '
        'remember to do는 실행할 행동을 기억하라는 관계입니다. '
        'calling her는 이미 한 일의 기억에 가깝습니다.',
    distractors: ['calling', 'called', 'calls'],
  ),
  gCompose(
    'b21c-w7',
    '나는 문 잠그는 것을 깜빡했다.',
    ['I', 'forgot', 'to', 'lock', 'the', 'door'],
    '해야 할 행동을 기억하지 못했습니다. '
        'forget to do는 실행하지 않은 할 일입니다. '
        'locking은 경험의 기억 쪽에 가깝습니다.',
    distractors: ['locking', 'locked', 'locks'],
  ),
  gCompose(
    'b21c-w8',
    '컴퓨터를 다시 시작해 봐.',
    ['Try', 'restarting', 'the', 'computer'],
    '방법으로 시험해 보는 뜻입니다. '
        'try doing은 한 번 시험하는 이미지입니다. '
        'try to restart는 해내려고 노력하는 이미지입니다.',
    distractors: ['to', 'restart', 'restarts'],
  ),
  gCompose(
    'b21c-w9',
    '나는 컴퓨터를 다시 시작하려고 애썼다.',
    ['I', 'tried', 'to', 'restart', 'the', 'computer'],
    '그 행동을 해내려고 노력했습니다. '
        'try to do는 노력의 이미지입니다. '
        'restarting은 방법을 시험하는 쪽에 가깝습니다.',
    distractors: ['restarting', 'restarted', 'restarts'],
  ),
  gCompose(
    'b21c-w10',
    '나는 무엇을 해야 할지 모르겠다.',
    ['I', 'don\'t', 'know', 'what', 'to', 'do'],
    'what to do가 하나의 내용입니다. '
        '의문사 + to V는 무엇을 할지라는 덩어리입니다. '
        '단순히 의문문을 만드는 것이 아닙니다.',
    distractors: ['doing', 'did', 'does'],
  ),
  gCompose(
    'b21c-w11',
    '이 앱을 어떻게 사용하는지 알려 줘.',
    ['Tell', 'me', 'how', 'to', 'use', 'this', 'app'],
    'how가 방법을 나타냅니다. '
        'how to use this app이 하나의 내용입니다. '
        '의문사 + to V로 할 행동을 묶습니다.',
    distractors: ['using', 'used', 'uses'],
  ),
  gCompose(
    'b21c-w12',
    '그녀는 어디로 갈지 결정했다.',
    ['She', 'decided', 'where', 'to', 'go'],
    'where to go가 결정한 내용입니다. '
        'where가 장소 정보를 나타냅니다. '
        '의문사 + to V 전체가 하나의 덩어리입니다.',
    distractors: ['going', 'went', 'goes'],
  ),
];

final b21dPracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b21d-w1',
    '이 문제를 푸는 것은 어렵다.',
    ['It', 'is', 'difficult', 'to', 'solve', 'this', 'problem'],
    'it이 가주어이고 to V가 실제 내용입니다. '
        '긴 주어를 뒤로 보냅니다. '
        'it은 특정 물건을 가리키지 않습니다.',
    distractors: ['solving', 'solved', 'solves'],
  ),
  gCompose(
    'b21d-w2',
    '새로운 언어를 배우는 데는 시간이 걸린다.',
    ['It', 'takes', 'time', 'to', 'learn', 'a', 'new', 'language'],
    '긴 행동 내용을 뒤에 둡니다. '
        'it이 주어 자리를 먼저 채웁니다. '
        'to learn a new language가 실제 내용입니다.',
    distractors: ['learning', 'learned', 'learns'],
  ),
  gCompose(
    'b21d-w3',
    '내가 이 문제를 푸는 것은 어렵다.',
    ['It', 'is', 'difficult', 'for', 'me', 'to', 'solve', 'this', 'problem'],
    'for me가 solve의 행동 주체입니다. '
        '그 사람이 V하는 것을 나타냅니다. '
        'difficult는 행동의 난이도를 평가합니다.',
    distractors: ['of', 'solving', 'solved'],
  ),
  gCompose(
    'b21d-w4',
    '학생들이 충분히 자는 것은 중요하다.',
    ['It', 'is', 'important', 'for', 'students', 'to', 'get', 'enough', 'sleep'],
    'students가 행동 주체입니다. '
        'for + 사람이 to V를 실제로 하는 사람입니다. '
        'important는 그 행동의 중요성을 평가합니다.',
    distractors: ['of', 'getting', 'got'],
  ),
  gCompose(
    'b21d-w5',
    '나를 도와주다니 너는 친절했다.',
    ['It', 'was', 'kind', 'of', 'you', 'to', 'help', 'me'],
    'kind가 you의 태도를 평가합니다. '
        'of + 사람은 성질·태도 평가에 쓰입니다. '
        'to help me가 판단의 근거입니다.',
    distractors: ['for', 'helping', 'helped'],
  ),
  gCompose(
    'b21d-w6',
    '그녀의 말을 끊다니 그는 무례했다.',
    ['It', 'was', 'rude', 'of', 'him', 'to', 'interrupt', 'her'],
    'rude가 him의 태도를 평가합니다. '
        'of 구조는 사람의 성질·태도를 봅니다. '
        'to interrupt her가 그 판단의 근거입니다.',
    distractors: ['for', 'interrupting', 'interrupted'],
  ),
  gCompose(
    'b21d-w7',
    '나는 이 책을 이해하는 것이 어렵다고 느낀다.',
    ['I', 'find', 'it', 'difficult', 'to', 'understand', 'this', 'book'],
    'it은 가목적어입니다. '
        'find + 목적어 + 목적격보어 뼈대를 먼저 세웁니다. '
        'to understand this book이 실제 내용입니다.',
    distractors: ['understanding', 'understood', 'understands'],
  ),
  gCompose(
    'b21d-w8',
    '그녀는 약속을 지키는 것이 중요하다고 생각한다.',
    ['She', 'thinks', 'it', 'important', 'to', 'keep', 'promises'],
    'it이 목적어 자리, important가 목적격보어입니다. '
        '가목적어 구조입니다. '
        'to keep promises가 실제 내용입니다.',
    distractors: ['keeping', 'kept', 'keeps'],
  ),
  gCompose(
    'b21d-w9',
    '새 앱은 어휘를 복습하기 쉽게 해 준다.',
    ['The', 'new', 'app', 'makes', 'it', 'easy', 'to', 'review', 'vocabulary'],
    'it이 목적어 자리를 먼저 채웁니다. '
        'makes + it + easy가 뼈대입니다. '
        'to review vocabulary가 실제 행동 내용입니다.',
    distractors: ['reviewing', 'reviewed', 'reviews'],
  ),
  gCompose(
    'b21d-w10',
    '나는 초보자들이 이 규칙을 이해하는 것이 어렵다고 생각한다.',
    [
      'I',
      'find',
      'it',
      'difficult',
      'for',
      'beginners',
      'to',
      'understand',
      'this',
      'rule',
    ],
    'it은 find의 가목적어입니다. '
        'for beginners가 understand의 행동 주체입니다. '
        '실제 내용은 뒤의 to understand this rule입니다.',
    distractors: ['of', 'understanding', 'understood'],
  ),
];

final b21ePracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b21e-w1',
    '그는 너무 피곤해서 걸을 수 없다.',
    ['He', 'is', 'too', 'tired', 'to', 'walk'],
    'too tired와 to walk의 관계입니다. '
        '지나친 정도가 walk를 어렵게 만듭니다. '
        'too 자체가 할 수 없다라는 뜻은 아닙니다.',
    distractors: ['enough', 'walking', 'walked'],
  ),
  gCompose(
    'b21e-w2',
    '그녀는 운전할 수 있을 만큼 충분히 나이가 들었다.',
    ['She', 'is', 'old', 'enough', 'to', 'drive'],
    '필요한 정도에 도달했습니다. '
        'enough는 행동이 가능한 기준입니다. '
        'too old to drive와 방향이 반대입니다.',
    distractors: ['too', 'driving', 'drove'],
  ),
  gCompose(
    'b21e-w3',
    '나는 버스를 타기 위해 일찍 떠났다.',
    ['I', 'left', 'early', 'in', 'order', 'to', 'catch', 'the', 'bus'],
    '목적을 분명하게 나타냅니다. '
        'in order to는 목적의 to부정사를 강조합니다. '
        '기본 to catch도 목적은 같지만 더 분명합니다.',
    distractors: ['catching', 'caught', 'catches'],
  ),
  gCompose(
    'b21e-w4',
    '그녀는 아기를 깨우지 않기 위해 조용히 말했다.',
    ['She', 'spoke', 'quietly', 'so', 'as', 'not', 'to', 'wake', 'the', 'baby'],
    '부정 목적입니다. '
        'so as not to V처럼 not을 to 앞에 둡니다. '
        '아기를 깨우지 않기 위한 목적입니다.',
    distractors: ['waking', 'woke', 'wakes'],
  ),
  gCompose(
    'b21e-w5',
    '우리는 시작할 준비가 되어 있다.',
    ['We', 'are', 'ready', 'to', 'start'],
    'ready와 to start가 연결됩니다. '
        '준비 상태가 향하는 행동입니다. '
        'be + 형용사 + to V입니다.',
    distractors: ['starting', 'started', 'starts'],
  ),
  gCompose(
    'b21e-w6',
    '그녀는 기꺼이 도우려고 한다.',
    ['She', 'is', 'willing', 'to', 'help'],
    'willing은 의지를 나타냅니다. '
        '기꺼이 하려는 태도가 to help와 연결됩니다. '
        '가능성과 임박과는 다릅니다.',
    distractors: ['helping', 'helped', 'helps'],
  ),
  gCompose(
    'b21e-w7',
    '오늘 밤 비가 올 가능성이 높다.',
    ['It', 'is', 'likely', 'to', 'rain', 'tonight'],
    'likely가 가능성을 판단합니다. '
        'to rain이 그 판단의 대상 행동입니다. '
        '준비나 목적과는 다릅니다.',
    distractors: ['raining', 'rained', 'rains'],
  ),
  gCompose(
    'b21e-w8',
    '반드시 문을 잠가라.',
    ['Be', 'sure', 'to', 'lock', 'the', 'door'],
    '반드시 하라는 뜻입니다. '
        '명령문에서 be sure to는 잊지 말고 하라는 관계입니다. '
        '가능성이 높다는 뜻과는 다릅니다.',
    distractors: ['locking', 'locked', 'locks'],
  ),
  gCompose(
    'b21e-w9',
    '기차가 막 출발하려고 한다.',
    ['The', 'train', 'is', 'about', 'to', 'leave'],
    '출발 직전의 상태입니다. '
        'be about to V는 막 일어나려는 임박입니다. '
        '단순 미래보다 가까운 시점입니다.',
    distractors: ['leaving', 'left', 'leaves'],
  ),
  gCompose(
    'b21e-w10',
    '나는 막 너에게 전화하려던 참이었다.',
    ['I', 'was', 'about', 'to', 'call', 'you'],
    '전화 직전의 상태였습니다. '
        'was about to는 그때 막 하려던 참입니다. '
        'too/enough나 목적 표현과는 다릅니다.',
    distractors: ['calling', 'called', 'calls'],
  ),
];
