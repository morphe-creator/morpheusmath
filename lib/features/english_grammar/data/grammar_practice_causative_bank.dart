import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

final d46PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'd46-w1',
    '나는 그에게 방을 청소하게 한다.',
    ['I', 'make', 'him', 'clean', 'the', 'room'],
    '현재의 핵심 동사는 make입니다. '
        'him이 clean의 의미상 주체입니다. '
        'clean은 시제가 없는 동사원형입니다.',
    distractors: ['cleans', 'cleaned', 'cleaning'],
  ),
  gCompose(
    'd46-w2',
    '나는 그에게 방을 청소하게 했다.',
    ['I', 'made', 'him', 'clean', 'the', 'room'],
    '과거는 made가 나타냅니다. '
        'clean은 원형으로 둡니다. '
        'him이 실제로 청소하는 사람입니다.',
    distractors: ['cleans', 'cleaned', 'to'],
  ),
  gCompose(
    'd46-w3',
    '그녀는 그에게 방을 청소하게 한다.',
    ['She', 'makes', 'him', 'clean', 'the', 'room'],
    '3인칭 단수 -s는 makes에 붙습니다. '
        'clean에는 -s가 붙지 않습니다. '
        '시제·주어 일치는 앞의 사역동사가 담당합니다.',
    distractors: ['make', 'cleans', 'cleaned'],
  ),
  gCompose(
    'd46-w4',
    '선생님은 우리를 방과 후에 남게 했다.',
    ['The', 'teacher', 'made', 'us', 'stay', 'after', 'school'],
    'us가 stay의 행동 주체입니다. '
        '핵심 동사는 made입니다. '
        'after school은 stay의 시간을 더합니다.',
    distractors: ['stayed', 'stays', 'to'],
  ),
  gCompose(
    'd46-w5',
    '그 농담은 모두를 웃게 했다.',
    ['The', 'joke', 'made', 'everyone', 'laugh'],
    'everyone이 laugh합니다. '
        '농담이 원인이 됩니다. '
        '사람이 명령한 상황이 아니어도 make를 씁니다.',
    distractors: ['laughed', 'laughs', 'laughing'],
  ),
  gCompose(
    'd46-w6',
    '그 소식은 나를 울게 했다.',
    ['The', 'news', 'made', 'me', 'cry'],
    'me가 cry의 행동 주체입니다. '
        'cry는 목적격보어입니다. '
        'sad처럼 상태가 아니라 행동입니다.',
    distractors: ['cried', 'cries', 'crying'],
  ),
  gCompose(
    'd46-w7',
    '어머니는 나에게 설거지를 하게 했다.',
    ['My', 'mother', 'made', 'me', 'wash', 'the', 'dishes'],
    'me가 wash합니다. '
        'the dishes는 wash의 목적어로 안쪽에 남아 있습니다. '
        '바깥은 mother → made → me입니다.',
    distractors: ['washed', 'washes', 'washing'],
  ),
  gCompose(
    'd46-w8',
    '선생님은 우리에게 그 책을 읽게 했다.',
    ['The', 'teacher', 'made', 'us', 'read', 'the', 'book'],
    'us → read → the book 관계입니다. '
        'us는 made의 목적어이면서 read의 주체입니다. '
        'read는 원형입니다.',
    distractors: ['reads', 'readed', 'reading'],
  ),
  gCompose(
    'd46-w9',
    '그녀는 그에게 영어를 천천히 말하게 했다.',
    ['She', 'made', 'him', 'speak', 'English', 'slowly'],
    'speak → English, slowly → speak 관계가 남습니다. '
        'him이 speak의 주체입니다. '
        '뒤 동사는 원래 목적어·부사를 유지합니다.',
    distractors: ['speaks', 'spoke', 'speaking'],
  ),
  gCompose(
    'd46-w10',
    '그 노래는 나를 행복하게 만들었다.',
    ['The', 'song', 'made', 'me', 'happy'],
    'happy는 행동이 아니라 me의 상태를 설명합니다. '
        '목적격보어가 형용사입니다. '
        'made me cry와 자리가 같습니다.',
    distractors: ['happily', 'happiness', 'cry'],
  ),
  gCompose(
    'd46-w11',
    '그녀는 케이크를 만들었다.',
    ['She', 'made', 'a', 'cake'],
    '일반적인 make + 목적어 구조입니다. '
        '목적어 뒤에 행동 보어가 없습니다. '
        '사역 구조가 아닙니다.',
    distractors: ['make', 'makes', 'making'],
  ),
  gCompose(
    'd46-w12',
    '그 영화는 나를 웃게 했다.',
    ['The', 'movie', 'made', 'me', 'laugh'],
    'me가 laugh합니다. '
        '영화가 원인이 됩니다. '
        'laugh는 동사원형 목적격보어입니다.',
    distractors: ['laughed', 'laughs', 'laughing'],
  ),
  gCompose(
    'd46-w13',
    '그의 말은 나를 다시 생각하게 했다.',
    ['His', 'words', 'made', 'me', 'think', 'again'],
    'me가 think의 행동 주체입니다. '
        'again은 think를 수식합니다. '
        '핵심 동사는 made입니다.',
    distractors: ['thinks', 'thought', 'thinking'],
  ),
  gCompose(
    'd46-w14',
    '비는 우리를 집에 머물게 했다.',
    ['The', 'rain', 'made', 'us', 'stay', 'home'],
    'us가 stay합니다. '
        '비가 원인이 됩니다. '
        '사람이 명령하지 않아도 make를 씁니다.',
    distractors: ['stayed', 'stays', 'to'],
  ),
  gCompose(
    'd46-w15',
    '그 문제는 나를 오래 생각하게 했다.',
    ['The', 'problem', 'made', 'me', 'think', 'for', 'a', 'long', 'time'],
    'me가 think합니다. '
        'for a long time이 think에 시간 정보를 더합니다. '
        'think는 원형입니다.',
    distractors: ['thinks', 'thought', 'thinking'],
  ),
  gCompose(
    'd46-w16',
    '나는 그를 기다리게 한다.',
    ['I', 'make', 'him', 'wait'],
    '현재의 핵심 동사는 make입니다. him이 wait합니다. wait는 원형입니다.',
    distractors: ['waits', 'waited', 'waiting'],
  ),
  gCompose(
    'd46-w17',
    '그녀는 나를 기다리게 했다.',
    ['She', 'made', 'me', 'wait'],
    '과거는 made가 나타냅니다. me가 wait합니다. wait는 원형입니다.',
    distractors: ['waits', 'waited', 'to'],
  ),
  gCompose(
    'd46-w18',
    '그는 우리를 달리게 한다.',
    ['He', 'makes', 'us', 'run'],
    '3인칭 단수 -s는 makes에 붙습니다. us가 run합니다. run에는 -s가 붙지 않습니다.',
    distractors: ['make', 'runs', 'ran'],
  ),
  gCompose(
    'd46-w19',
    '선생님은 학생들을 앉게 했다.',
    ['The', 'teacher', 'made', 'the', 'students', 'sit', 'down'],
    'students가 sit합니다. 핵심 동사는 made입니다. sit은 원형입니다.',
    distractors: ['sits', 'sat', 'sitting'],
  ),
  gCompose(
    'd46-w20',
    '그 소식은 그녀를 울게 했다.',
    ['The', 'news', 'made', 'her', 'cry'],
    'her가 cry합니다. 소식이 원인입니다. cry는 원형입니다.',
    distractors: ['cried', 'cries', 'crying'],
  ),
  gCompose(
    'd46-w21',
    '그 영화는 우리를 울게 했다.',
    ['The', 'movie', 'made', 'us', 'cry'],
    'us가 cry합니다. 영화가 원인입니다. 사람이 명령하지 않아도 make를 씁니다.',
    distractors: ['cried', 'cries', 'crying'],
  ),
  gCompose(
    'd46-w22',
    '더위는 나를 지치게 했다.',
    ['The', 'heat', 'made', 'me', 'tired'],
    'tired가 me의 상태를 설명합니다. 행동이 아니라 상태입니다. make + O + 형용사입니다.',
    distractors: ['tire', 'tiring', 'to'],
  ),
  gCompose(
    'd46-w23',
    '그 이야기는 나를 슬프게 했다.',
    ['The', 'story', 'made', 'me', 'sad'],
    'sad가 me의 상태입니다. cry처럼 행동이 아닙니다. 형용사 목적격보어입니다.',
    distractors: ['sadly', 'sadden', 'to'],
  ),
  gCompose(
    'd46-w24',
    '그녀는 저녁을 만들었다.',
    ['She', 'made', 'dinner'],
    'dinner는 make의 목적어입니다. 별도의 행동 보어가 없습니다. 사역 구조가 아닙니다.',
    distractors: ['me', 'cook', 'to'],
  ),
  gCompose(
    'd46-w25',
    '나는 실수를 했다.',
    ['I', 'made', 'a', 'mistake'],
    'a mistake는 만든 대상입니다. 목적어만 있습니다. 사역 구조가 아닙니다.',
    distractors: ['me', 'do', 'to'],
  ),
  gCompose(
    'd46-w26',
    '그는 나를 다시 읽게 했다.',
    ['He', 'made', 'me', 'read', 'it', 'again'],
    'me가 read합니다. it은 안쪽 목적어입니다. again은 read를 수식합니다.',
    distractors: ['reads', 'readed', 'reading'],
  ),
  gCompose(
    'd46-w27',
    '엄마는 나에게 내 방을 청소하게 한다.',
    ['Mom', 'makes', 'me', 'clean', 'my', 'room'],
    'makes가 시제·주어 일치를 담당합니다. me가 clean합니다. clean은 원형입니다.',
    distractors: ['make', 'cleans', 'cleaned'],
  ),
  gCompose(
    'd46-w28',
    '코치는 우리를 뛰게 했다.',
    ['The', 'coach', 'made', 'us', 'run'],
    'us가 run합니다. 원인·압력의 make입니다. run은 원형입니다.',
    distractors: ['runs', 'ran', 'running'],
  ),
  gCompose(
    'd46-w29',
    '그 농담은 나를 웃게 한다.',
    ['The', 'joke', 'makes', 'me', 'laugh'],
    'makes가 현재 3인칭입니다. me가 laugh합니다. laugh는 원형입니다.',
    distractors: ['make', 'laughs', 'laughed'],
  ),
  gCompose(
    'd46-w30',
    '그녀는 나를 화나게 했다.',
    ['She', 'made', 'me', 'angry'],
    'angry가 me의 상태입니다. 행동이 아닙니다. make + O + 형용사입니다.',
    distractors: ['anger', 'angrily', 'to'],
  ),
];

final d47PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'd47-w1',
    '선생님은 우리를 방과 후에 남게 했다.',
    ['The', 'teacher', 'made', 'us', 'stay', 'after', 'school'],
    '요구·압력으로 us가 stay하게 된 관계입니다. '
        'make는 원인·압력입니다. '
        'stay는 동사원형입니다.',
    distractors: ['stays', 'stayed', 'staying'],
  ),
  gCompose(
    'd47-w2',
    '그 농담은 모두를 웃게 했다.',
    ['The', 'joke', 'made', 'everyone', 'laugh'],
    '농담이 laugh의 원인이 됩니다. '
        '사람이 시킨 상황이 아닙니다. '
        'make는 사건도 원인이 될 수 있습니다.',
    distractors: ['laughs', 'laughed', 'laughing'],
  ),
  gCompose(
    'd47-w3',
    '부모님은 나에게 사과하게 하셨다.',
    ['My', 'parents', 'made', 'me', 'apologize'],
    '부모님의 요구로 me가 apologize합니다. '
        'make의 원인·압력 관계입니다. '
        'apologize는 원형입니다.',
    distractors: ['apologizes', 'apologized', 'apologizing'],
  ),
  gCompose(
    'd47-w4',
    '어머니는 내가 밖에 나가는 것을 허락하셨다.',
    ['My', 'mother', 'let', 'me', 'go', 'out'],
    'let은 허락입니다. '
        'me가 go out하도록 막지 않았습니다. '
        'make처럼 밀어붙이는 이미지가 아닙니다.',
    distractors: ['goes', 'went', 'going'],
  ),
  gCompose(
    'd47-w5',
    '선생님은 우리가 사전을 사용하도록 허락하셨다.',
    ['The', 'teacher', 'let', 'us', 'use', 'a', 'dictionary'],
    'us가 use하도록 허락했습니다. '
        'let + 목적어 + 동사원형입니다. '
        'use는 원형입니다.',
    distractors: ['uses', 'used', 'using'],
  ),
  gCompose(
    'd47-w6',
    '내가 설명하게 해 줘.',
    ['Let', 'me', 'explain'],
    'me가 explain하도록 허락해 달라는 표현입니다. '
        'Let me …는 자주 쓰입니다. '
        'explain은 원형입니다.',
    distractors: ['explains', 'explained', 'explaining'],
  ),
  gCompose(
    'd47-w7',
    '나는 그에게 컴퓨터를 확인하게 했다.',
    ['I', 'had', 'him', 'check', 'the', 'computer'],
    'him에게 확인하는 일을 시키거나 맡겼습니다. '
        'have + O + V입니다. '
        'check는 원형입니다.',
    distractors: ['checks', 'checked', 'checking'],
  ),
  gCompose(
    'd47-w8',
    '선생님은 우리에게 그 글을 소리 내어 읽게 했다.',
    ['The', 'teacher', 'had', 'us', 'read', 'the', 'passage', 'aloud'],
    '수업 과제로 us에게 read하도록 했습니다. '
        'have는 지시·역할 부여입니다. '
        'aloud는 read를 수식합니다.',
    distractors: ['reads', 'reading', 'to'],
  ),
  gCompose(
    'd47-w9',
    '그녀는 비서에게 이메일을 보내게 했다.',
    ['She', 'had', 'her', 'assistant', 'send', 'the', 'email'],
    '업무를 맡긴 관계입니다. '
        'assistant가 send합니다. '
        'have + O + V입니다.',
    distractors: ['sends', 'sent', 'sending'],
  ),
  gCompose(
    'd47-w10',
    '그녀는 나를 남게 했다.',
    ['She', 'made', 'me', 'stay'],
    '원인·압력의 관계입니다. '
        '내 의사와 관계없이 stay하게 만들었습니다. '
        'let me stay와 관여 방식이 다릅니다.',
    distractors: ['stays', 'stayed', 'staying'],
  ),
  gCompose(
    'd47-w11',
    '그녀는 내가 남아 있도록 허락했다.',
    ['She', 'let', 'me', 'stay'],
    '허락의 관계입니다. '
        '내가 stay하는 것을 허용했습니다. '
        'make me stay와 방향이 다릅니다.',
    distractors: ['stays', 'stayed', 'staying'],
  ),
  gCompose(
    'd47-w12',
    '그녀는 나에게 남아 있으라고 했다.',
    ['She', 'had', 'me', 'stay'],
    '지시·요청의 관계입니다. '
        'stay라는 일을 정해서 맡겼습니다. '
        'have + O + V입니다.',
    distractors: ['stays', 'stayed', 'staying'],
  ),
  gCompose(
    'd47-w13',
    '그녀는 그에게 그것을 확인하게 한다.',
    ['She', 'has', 'him', 'check', 'it'],
    '현재시제 3인칭 단수는 has가 담당합니다. '
        'check는 원형입니다. '
        'him이 check하는 주체입니다.',
    distractors: ['have', 'checks', 'checked'],
  ),
  gCompose(
    'd47-w14',
    '그녀는 그에게 그것을 확인하게 했다.',
    ['She', 'had', 'him', 'check', 'it'],
    '과거시제는 had가 담당합니다. '
        'check는 원형입니다. '
        'have의 사역 과거입니다.',
    distractors: ['has', 'checks', 'checked'],
  ),
  gCompose(
    'd47-w15',
    '나는 그들이 놀도록 허락했다.',
    ['I', 'let', 'them', 'play'],
    '목적어 자리이므로 them을 사용합니다. '
        'they가 아닙니다. '
        'let은 허락입니다.',
    distractors: ['they', 'plays', 'played'],
  ),
  gCompose(
    'd47-w16',
    '코치는 그를 뛰게 했다.',
    ['The', 'coach', 'made', 'him', 'run'],
    '원인·압력입니다. him이 run합니다. let him run과 관여 방식이 다릅니다.',
    distractors: ['runs', 'ran', 'running'],
  ),
  gCompose(
    'd47-w17',
    '코치는 그가 뛰도록 허락했다.',
    ['The', 'coach', 'let', 'him', 'run'],
    '허락의 관계입니다. him이 run하는 것을 허용했습니다. make him run과 방향이 다릅니다.',
    distractors: ['runs', 'ran', 'running'],
  ),
  gCompose(
    'd47-w18',
    '코치는 그에게 뛰라고 했다.',
    ['The', 'coach', 'had', 'him', 'run'],
    '지시·훈련 과제입니다. him에게 run을 맡겼습니다. have + O + V입니다.',
    distractors: ['runs', 'ran', 'running'],
  ),
  gCompose(
    'd47-w19',
    '아버지는 내가 그 게임을 하도록 허락하셨다.',
    ['My', 'father', 'let', 'me', 'play', 'the', 'game'],
    '허락의 let입니다. me가 play합니다. the game은 안쪽 목적어입니다.',
    distractors: ['plays', 'played', 'playing'],
  ),
  gCompose(
    'd47-w20',
    '나는 그에게 창문을 열게 했다.',
    ['I', 'had', 'him', 'open', 'the', 'window'],
    '일을 맡긴 have입니다. him이 open합니다. open은 원형입니다.',
    distractors: ['opens', 'opened', 'opening'],
  ),
  gCompose(
    'd47-w21',
    '그녀는 나를 돕게 했다.',
    ['She', 'made', 'me', 'help', 'her'],
    '원인·압력의 make입니다. me가 help합니다. help는 원형입니다.',
    distractors: ['helps', 'helped', 'helping'],
  ),
  gCompose(
    'd47-w22',
    '나를 지나가게 해 줘.',
    ['Let', 'me', 'pass'],
    'Let me V는 자주 쓰이는 허락 요청입니다. me가 pass합니다. pass는 원형입니다.',
    distractors: ['passes', 'passed', 'passing'],
  ),
  gCompose(
    'd47-w23',
    '그는 매일 나를 기다리게 한다.',
    ['He', 'makes', 'me', 'wait', 'every', 'day'],
    '현재 3인칭은 makes입니다. me가 wait합니다. wait는 원형입니다.',
    distractors: ['make', 'lets', 'waited'],
  ),
  gCompose(
    'd47-w24',
    '그들은 우리가 들어가도록 허락했다.',
    ['They', 'let', 'us', 'go', 'in'],
    '허락의 let입니다. us가 go in합니다. go는 원형입니다.',
    distractors: ['goes', 'went', 'going'],
  ),
  gCompose(
    'd47-w25',
    '나는 비서에게 그에게 전화하게 했다.',
    ['I', 'had', 'my', 'assistant', 'call', 'him'],
    '업무를 맡긴 have입니다. assistant가 call합니다. call은 원형입니다.',
    distractors: ['calls', 'called', 'calling'],
  ),
  gCompose(
    'd47-w26',
    '선생님은 우리가 질문하도록 허락하셨다.',
    ['The', 'teacher', 'let', 'us', 'ask', 'questions'],
    '허락의 let입니다. us가 ask합니다. ask는 원형입니다.',
    distractors: ['asks', 'asked', 'asking'],
  ),
  gCompose(
    'd47-w27',
    '부모님은 나를 일찍 자게 하셨다.',
    ['My', 'parents', 'made', 'me', 'go', 'to', 'bed', 'early'],
    '원인·압력의 make입니다. me가 go합니다. go는 원형입니다.',
    distractors: ['goes', 'went', 'going'],
  ),
  gCompose(
    'd47-w28',
    '그녀는 그에게 그것을 고치게 한다.',
    ['She', 'has', 'him', 'fix', 'it'],
    '현재 3인칭은 has입니다. him이 fix합니다. fix는 원형입니다.',
    distractors: ['have', 'fixes', 'fixed'],
  ),
  gCompose(
    'd47-w29',
    '어제 그는 내가 그것을 쓰도록 허락했다.',
    ['He', 'let', 'me', 'use', 'it', 'yesterday'],
    'let은 현재·과거 모양이 같습니다. yesterday로 과거를 읽습니다. use는 원형입니다.',
    distractors: ['uses', 'used', 'using'],
  ),
  gCompose(
    'd47-w30',
    '나는 그녀에게 문을 닫게 했다.',
    ['I', 'had', 'her', 'close', 'the', 'door'],
    '일을 맡긴 have입니다. her가 close합니다. close는 원형입니다.',
    distractors: ['closes', 'closed', 'closing'],
  ),
];

final d48PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'd48-w1',
    '나는 그가 나를 돕게 했다.',
    ['I', 'got', 'him', 'to', 'help', 'me'],
    'him이 help하는 주체입니다. '
        'get + O + to V입니다. '
        'make처럼 원형만 두지 않습니다.',
    distractors: ['helped', 'helping', 'helps'],
  ),
  gCompose(
    'd48-w2',
    '그녀는 남동생이 상자를 나르게 했다.',
    ['She', 'got', 'her', 'brother', 'to', 'carry', 'the', 'box'],
    'get + O + to V입니다. '
        'brother가 carry합니다. '
        '설득·유도해 행동하게 한 관계입니다.',
    distractors: ['carried', 'carrying', 'carries'],
  ),
  gCompose(
    'd48-w3',
    '그녀는 내가 상자를 나르는 것을 도와주었다.',
    ['She', 'helped', 'me', 'carry', 'the', 'box'],
    'help + O + V입니다. '
        'me → carry 관계입니다. '
        'to가 없어도 기본 관계는 같습니다.',
    distractors: ['carried', 'carries', 'carrying'],
  ),
  gCompose(
    'd48-w4',
    '그녀는 내가 상자를 나르는 것을 도와주었다.',
    ['She', 'helped', 'me', 'to', 'carry', 'the', 'box'],
    'help + O + to V도 가능합니다. '
        'to가 있어도 me → carry입니다. '
        'help 뒤에서 to의 유무는 기본 의미를 크게 바꾸지 않습니다.',
    distractors: ['carried', 'carries', 'carrying'],
  ),
  gCompose(
    'd48-w5',
    '나는 머리를 잘랐다.',
    ['I', 'had', 'my', 'hair', 'cut'],
    'my hair가 cut되는 대상입니다. '
        'have + O + p.p.입니다. '
        '내가 직접 자른다는 뜻이 아닙니다.',
    distractors: ['cutted', 'cutting', 'cuts'],
  ),
  gCompose(
    'd48-w6',
    '나는 휴대전화를 수리받았다.',
    ['I', 'got', 'my', 'phone', 'repaired'],
    'my phone이 repair되는 대상입니다. '
        'get + O + p.p.입니다. '
        '내가 직접 수리한 문장이 아닙니다.',
    distractors: ['repair', 'to', 'repairing'],
  ),
  gCompose(
    'd48-w7',
    '그녀는 창문을 청소하게 했다.',
    ['She', 'had', 'the', 'windows', 'cleaned'],
    'the windows가 clean되는 대상입니다. '
        'have + O + p.p.입니다. '
        'had him clean과 목적어·뒤 형태가 다릅니다.',
    distractors: ['clean', 'to', 'cleaning'],
  ),
  gCompose(
    'd48-w8',
    '나는 그에게 자전거를 수리하게 했다.',
    ['I', 'had', 'him', 'repair', 'the', 'bike'],
    'him이 repair합니다. '
        'have + O + V입니다. '
        '목적어가 사람일 때 뒤는 동사원형이 대표적입니다.',
    distractors: ['repaired', 'to', 'repairing'],
  ),
  gCompose(
    'd48-w9',
    '나는 자전거를 수리받았다.',
    ['I', 'had', 'the', 'bike', 'repaired'],
    'the bike가 repair됩니다. '
        'have + O + p.p.입니다. '
        'had him repair와 관계가 반대입니다.',
    distractors: ['repair', 'to', 'repairing'],
  ),
  gCompose(
    'd48-w10',
    '그는 지갑을 도난당했다.',
    ['He', 'had', 'his', 'wallet', 'stolen'],
    '원하지 않은 일을 겪은 의미입니다. '
        'wallet이 steal되는 대상입니다. '
        '부탁해서 훔치게 한 문장이 아닙니다.',
    distractors: ['steal', 'stole', 'stealing'],
  ),
  gCompose(
    'd48-w11',
    '선생님은 우리를 방과 후에 남게 했다.',
    ['The', 'teacher', 'made', 'us', 'stay', 'after', 'school'],
    '능동 make + O + V입니다. '
        'us가 stay합니다. '
        'stay는 동사원형입니다.',
    distractors: ['to', 'stayed', 'staying'],
  ),
  gCompose(
    'd48-w12',
    '우리는 방과 후에 남도록 강요받았다.',
    ['We', 'were', 'made', 'to', 'stay', 'after', 'school'],
    '수동에서는 be made + to V입니다. '
        '능동의 stay가 to stay로 바뀝니다. '
        '주어 We는 하게 되는 쪽입니다.',
    distractors: ['stayed', 'staying', 'stays'],
  ),
  gCompose(
    'd48-w13',
    '그들은 내가 일찍 떠나는 것을 허락했다.',
    ['They', 'let', 'me', 'leave', 'early'],
    'let + O + V입니다. '
        'me가 leave합니다. '
        '허락의 능동 사역입니다.',
    distractors: ['to', 'left', 'leaving'],
  ),
  gCompose(
    'd48-w14',
    '나는 일찍 떠나는 것을 허락받았다.',
    ['I', 'was', 'allowed', 'to', 'leave', 'early'],
    'let의 수동 의미는 보통 be allowed to V입니다. '
        'I was let to leave는 쓰지 않습니다. '
        'to leave가 허락받은 행동입니다.',
    distractors: ['let', 'left', 'leaving'],
  ),
  gCompose(
    'd48-w15',
    '나는 그녀가 기다리게 했다.',
    ['I', 'got', 'her', 'to', 'wait'],
    'get + O + to V입니다. her가 wait합니다. to가 필요합니다.',
    distractors: ['waited', 'waiting', 'waits'],
  ),
  gCompose(
    'd48-w16',
    '그는 나를 공부하도록 했다.',
    ['He', 'got', 'me', 'to', 'study'],
    '설득·유도의 get입니다. me가 study합니다. to study입니다.',
    distractors: ['studied', 'studying', 'studies'],
  ),
  gCompose(
    'd48-w17',
    '이 앱은 학생들이 문법을 이해하도록 돕는다.',
    ['This', 'app', 'helps', 'students', 'understand', 'grammar'],
    'students가 understand합니다. help + O + V입니다. to understand도 가능합니다.',
    distractors: ['understands', 'understood', 'understanding'],
  ),
  gCompose(
    'd48-w18',
    '나는 차를 수리받았다.',
    ['I', 'got', 'my', 'car', 'repaired'],
    'my car가 repair되는 대상입니다. get + O + p.p.입니다. 내가 직접 수리한 것이 아닙니다.',
    distractors: ['repair', 'repairing', 'repairs'],
  ),
  gCompose(
    'd48-w19',
    '그녀는 머리를 잘랐다.',
    ['She', 'had', 'her', 'hair', 'cut'],
    'her hair가 잘리는 대상입니다. have + O + p.p.입니다. 그녀가 직접 자른 뜻이 아닙니다.',
    distractors: ['cutted', 'cutting', 'cuts'],
  ),
  gCompose(
    'd48-w20',
    '나는 그에게 방을 청소하게 했다.',
    ['I', 'had', 'him', 'clean', 'the', 'room'],
    'him이 clean하는 주체입니다. have + O + V입니다. p.p. cleaned가 아닙니다.',
    distractors: ['cleaned', 'cleaning', 'cleans'],
  ),
  gCompose(
    'd48-w21',
    '나는 방을 청소받았다.',
    ['I', 'had', 'the', 'room', 'cleaned'],
    'the room이 청소되는 대상입니다. have + O + p.p.입니다. him clean과 관계가 반대입니다.',
    distractors: ['clean', 'cleaning', 'cleans'],
  ),
  gCompose(
    'd48-w22',
    '그녀는 가방을 도난당했다.',
    ['She', 'got', 'her', 'bag', 'stolen'],
    '원하지 않은 일을 겪었습니다. bag이 steal되는 대상입니다. get + O + p.p.입니다.',
    distractors: ['steal', 'stealing', 'stole'],
  ),
  gCompose(
    'd48-w23',
    '그는 기다리게 되었다.',
    ['He', 'was', 'made', 'to', 'wait'],
    'make의 수동은 be made + to V입니다. 능동의 wait가 to wait가 됩니다. 핵심은 was made입니다.',
    distractors: ['waited', 'waiting', 'waits'],
  ),
  gCompose(
    'd48-w24',
    '그들은 그를 기다리게 했다.',
    ['They', 'made', 'him', 'wait'],
    '능동 make + O + V입니다. him이 wait합니다. to wait가 아닙니다.',
    distractors: ['to', 'waited', 'waiting'],
  ),
  gCompose(
    'd48-w25',
    '우리는 집에 가도 되었다.',
    ['We', 'were', 'allowed', 'to', 'go', 'home'],
    'let의 수동 의미는 be allowed to V입니다. We were let to go는 쓰지 않습니다. to go가 허락받은 행동입니다.',
    distractors: ['let', 'went', 'going'],
  ),
  gCompose(
    'd48-w26',
    '그녀는 내가 짐을 나르도록 도왔다.',
    ['She', 'helped', 'me', 'carry', 'the', 'bags'],
    'me가 carry합니다. help + O + V입니다. bags는 안쪽 목적어입니다.',
    distractors: ['carries', 'carried', 'carrying'],
  ),
  gCompose(
    'd48-w27',
    '나는 창문을 고치게 했다.',
    ['I', 'got', 'the', 'window', 'fixed'],
    'the window가 fix되는 대상입니다. get + O + p.p.입니다. 창문이 고치는 주체가 아닙니다.',
    distractors: ['fix', 'fixing', 'fixes'],
  ),
  gCompose(
    'd48-w28',
    '나는 그에게 창문을 고치게 했다.',
    ['I', 'got', 'him', 'to', 'fix', 'the', 'window'],
    'him이 fix하는 주체입니다. get + O + to V입니다. p.p. fixed가 아닙니다.',
    distractors: ['fixed', 'fixing', 'fixes'],
  ),
  gCompose(
    'd48-w29',
    '우리는 숙제를 끝내게 되었다.',
    ['We', 'were', 'made', 'to', 'finish', 'the', 'homework'],
    'be made + to V입니다. 능동의 finish가 to finish가 됩니다. 핵심은 were made입니다.',
    distractors: ['finished', 'finishing', 'finishes'],
  ),
  gCompose(
    'd48-w30',
    '엄마는 내가 접시를 닦도록 도왔다.',
    ['Mom', 'helped', 'me', 'wash', 'the', 'dishes'],
    'me가 wash합니다. help + O + V입니다. to wash도 가능합니다.',
    distractors: ['washes', 'washed', 'washing'],
  ),
];

final d48bPracticeBank = <GrammarPracticeItem>[
  gCompose(
    'd48b-w1',
    '선생님은 그를 남게 했다.',
    ['The', 'teacher', 'made', 'him', 'stay'],
    'him이 stay의 행동 주체입니다. '
        'make는 원인·압력입니다. '
        'stay는 동사원형입니다.',
    distractors: ['stays', 'stayed', 'staying'],
  ),
  gCompose(
    'd48b-w2',
    '부모님은 내가 밖에 나가는 것을 허락하셨다.',
    ['My', 'parents', 'let', 'me', 'go', 'out'],
    'let은 허락의 관계입니다. '
        'me가 go out합니다. '
        'go는 동사원형입니다.',
    distractors: ['goes', 'went', 'going'],
  ),
  gCompose(
    'd48b-w3',
    '나는 그에게 보고서를 확인하게 했다.',
    ['I', 'had', 'him', 'check', 'the', 'report'],
    'have는 일을 맡기거나 지시하는 관계입니다. '
        'him이 check합니다. '
        'check는 원형입니다.',
    distractors: ['checks', 'checked', 'checking'],
  ),
  gCompose(
    'd48b-w4',
    '나는 그가 보고서를 확인하도록 했다.',
    ['I', 'got', 'him', 'to', 'check', 'the', 'report'],
    'get은 to V를 사용합니다. '
        'him이 check하는 주체입니다. '
        '설득·유도의 관계입니다.',
    distractors: ['checked', 'checking', 'checks'],
  ),
  gCompose(
    'd48b-w5',
    '그녀는 내가 상자를 나르는 것을 도왔다.',
    ['She', 'helped', 'me', 'carry', 'the', 'box'],
    'help + O + V가 가능합니다. '
        'me가 carry합니다. '
        'to가 없어도 안쪽 관계는 같습니다.',
    distractors: ['carried', 'carries', 'carrying'],
  ),
  gCompose(
    'd48b-w6',
    '나는 차를 세차받았다.',
    ['I', 'had', 'the', 'car', 'washed'],
    'the car는 wash의 대상입니다. '
        'have + O + p.p.입니다. '
        'had him wash와 관계가 반대입니다.',
    distractors: ['wash', 'to', 'washing'],
  ),
  gCompose(
    'd48b-w7',
    '우리는 컴퓨터를 수리받았다.',
    ['We', 'got', 'the', 'computer', 'repaired'],
    'the computer는 repair의 대상입니다. '
        'get + O + p.p.입니다. '
        'got him to repair과 목적어 역할이 다릅니다.',
    distractors: ['repair', 'to', 'repairing'],
  ),
  gCompose(
    'd48b-w8',
    '그는 지갑을 도난당했다.',
    ['He', 'had', 'his', 'wallet', 'stolen'],
    '원하지 않은 일을 겪는 의미입니다. '
        'wallet이 steal되는 대상입니다. '
        '부탁해서 훔치게 한 문장이 아닙니다.',
    distractors: ['steal', 'stole', 'stealing'],
  ),
  gCompose(
    'd48b-w9',
    '그들은 우리를 밖에서 기다리게 했다.',
    ['They', 'made', 'us', 'wait', 'outside'],
    '능동 make + O + V입니다. '
        'us가 wait합니다. '
        'wait는 동사원형입니다.',
    distractors: ['to', 'waited', 'waiting'],
  ),
  gCompose(
    'd48b-w10',
    '우리는 밖에서 기다리게 되었다.',
    ['We', 'were', 'made', 'to', 'wait', 'outside'],
    '수동에서는 be made + to V입니다. '
        '능동의 wait가 to wait로 바뀝니다. '
        '주어 We는 하게 되는 쪽입니다.',
    distractors: ['waited', 'waiting', 'waits'],
  ),
  gCompose(
    'd48b-w11',
    '그들은 우리가 일찍 떠나는 것을 허락했다.',
    ['They', 'let', 'us', 'leave', 'early'],
    'let + O + V입니다. '
        'us가 leave합니다. '
        '허락의 능동 사역입니다.',
    distractors: ['to', 'left', 'leaving'],
  ),
  gCompose(
    'd48b-w12',
    '우리는 일찍 떠나는 것이 허락되었다.',
    ['We', 'were', 'allowed', 'to', 'leave', 'early'],
    'let의 수동 의미를 자연스럽게 나타냅니다. '
        'be allowed to V입니다. '
        'We were let to leave는 쓰지 않습니다.',
    distractors: ['let', 'left', 'leaving'],
  ),
  gCompose(
    'd48b-w13',
    '그 소식은 나를 울게 했다.',
    ['The', 'news', 'made', 'me', 'cry'],
    '사건이 행동의 원인이 될 수 있습니다. '
        'me가 cry합니다. '
        'make + O + V입니다.',
    distractors: ['cried', 'cries', 'crying'],
  ),
  gCompose(
    'd48b-w14',
    '나는 그가 나를 돕도록 했다.',
    ['I', 'got', 'him', 'to', 'help', 'me'],
    'him이 help의 주체입니다. '
        'get + O + to V입니다. '
        '설득·유도의 관계입니다.',
    distractors: ['helped', 'helping', 'helps'],
  ),
  gCompose(
    'd48b-w15',
    '그녀는 내가 침착함을 유지하도록 도왔다.',
    ['She', 'helped', 'me', 'stay', 'calm'],
    'help 뒤에서는 me가 침착함을 유지하는 사람이에요. '
        'stay와 to stay를 모두 쓸 수 있고, '
        'calm은 그 사람의 상태를 나타내요.',
    distractors: ['stayed', 'stays'],
    acceptedVariants: [
      ['She', 'helped', 'me', 'to', 'stay', 'calm'],
    ],
  ),
  gCompose(
    'd48b-w16',
    '나는 그에게 방을 청소하게 했다.',
    ['I', 'made', 'him', 'clean', 'the', 'room'],
    'him이 clean하는 주체입니다. make + O + V입니다. 방이 청소되는 구조가 아닙니다.',
    distractors: ['cleaned', 'cleaning', 'cleans'],
  ),
  gCompose(
    'd48b-w17',
    '나는 방을 청소받았다.',
    ['I', 'had', 'the', 'room', 'cleaned'],
    'the room이 청소되는 대상입니다. have + O + p.p.입니다. him clean과 관계가 반대입니다.',
    distractors: ['clean', 'cleaning', 'cleans'],
  ),
  gCompose(
    'd48b-w18',
    '그녀는 내가 공부하도록 도왔다.',
    ['She', 'helped', 'me', 'study'],
    'me가 study합니다. help + O + V입니다. to study도 가능합니다.',
    distractors: ['studies', 'studied', 'studying'],
  ),
  gCompose(
    'd48b-w19',
    '나는 그가 팀에 들어오도록 했다.',
    ['I', 'got', 'him', 'to', 'join', 'the', 'team'],
    '설득·유도의 get입니다. him이 join합니다. to V를 씁니다.',
    distractors: ['joined', 'joining', 'joins'],
  ),
  gCompose(
    'd48b-w20',
    '소음이 아기를 울게 했다.',
    ['The', 'noise', 'made', 'the', 'baby', 'cry'],
    '소음이 원인입니다. baby가 cry합니다. make + O + V입니다.',
    distractors: ['cried', 'cries', 'crying'],
  ),
  gCompose(
    'd48b-w21',
    '나는 휴대전화를 수리받았다.',
    ['I', 'got', 'my', 'phone', 'repaired'],
    'phone이 repair되는 대상입니다. get + O + p.p.입니다. 내가 직접 수리한 것이 아닙니다.',
    distractors: ['repair', 'repairing', 'repairs'],
  ),
  gCompose(
    'd48b-w22',
    '그는 기다리게 되었다.',
    ['He', 'was', 'made', 'to', 'wait'],
    'make의 수동은 be made + to V입니다. 능동의 wait가 to wait가 됩니다. 핵심은 was made입니다.',
    distractors: ['waited', 'waiting', 'waits'],
  ),
  gCompose(
    'd48b-w23',
    '우리는 가도 되었다.',
    ['We', 'were', 'allowed', 'to', 'go'],
    'let의 수동 의미는 be allowed to V입니다. We were let to go는 쓰지 않습니다. to go가 허락받은 행동입니다.',
    distractors: ['let', 'went', 'going'],
  ),
  gCompose(
    'd48b-w24',
    '나는 그에게 차를 세차하게 했다.',
    ['I', 'had', 'him', 'wash', 'the', 'car'],
    'him이 wash하는 주체입니다. have + O + V입니다. 차가 세차되는 구조가 아닙니다.',
    distractors: ['washed', 'washing', 'washes'],
  ),
  gCompose(
    'd48b-w25',
    '나는 창문을 고치게 했다.',
    ['I', 'got', 'the', 'window', 'fixed'],
    'window가 fix되는 대상입니다. get + O + p.p.입니다. him to fix과 관계가 반대입니다.',
    distractors: ['fix', 'fixing', 'fixes'],
  ),
  gCompose(
    'd48b-w26',
    '그녀는 내가 전화를 쓰도록 허락했다.',
    ['She', 'let', 'me', 'use', 'her', 'phone'],
    '허락의 let입니다. me가 use합니다. use는 원형입니다.',
    distractors: ['uses', 'used', 'using'],
  ),
  gCompose(
    'd48b-w27',
    '나는 어제 머리를 잘랐다.',
    ['I', 'had', 'my', 'hair', 'cut', 'yesterday'],
    'hair가 잘리는 대상입니다. have + O + p.p.입니다. 내가 직접 자른 뜻이 아닙니다.',
    distractors: ['cutted', 'cutting', 'cuts'],
  ),
  gCompose(
    'd48b-w28',
    '선생님은 그가 남도록 했다.',
    ['The', 'teacher', 'got', 'him', 'to', 'stay'],
    '설득·유도의 get입니다. him이 stay합니다. to stay입니다.',
    distractors: ['stayed', 'staying', 'stays'],
  ),
  gCompose(
    'd48b-w29',
    '그들은 우리를 기다리게 했다.',
    ['They', 'made', 'us', 'wait'],
    '능동 make + O + V입니다. us가 wait합니다. to wait가 아닙니다.',
    distractors: ['to', 'waited', 'waiting'],
  ),
  gCompose(
    'd48b-w30',
    '나는 그녀가 상자를 나르도록 도왔다.',
    ['I', 'helped', 'her', 'carry', 'the', 'box'],
    'her가 carry합니다. help + O + V입니다. to carry도 가능합니다.',
    distractors: ['carries', 'carried', 'carrying'],
  ),
];
