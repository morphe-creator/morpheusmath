import 'package:morpheusmath/features/english_grammar/data/grammar_practice_items.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

final b00PracticeBank = <GrammarPracticeItem>[
  gCompose('b00-w1', '새들이 하늘에서 난다.', ['Birds', 'fly', 'in', 'the', 'sky'], '먼저 핵심인 Birds fly를 세웁니다. in the sky는 새들이 어디서 나는지 덧붙이는 장소 정보입니다.', distractors: ['flies', 'flying', 'flew']),
  gCompose('b00-w2', '고양이들이 잔다.', ['Cats', 'sleep'], 'Cats가 주어이고 sleep이 동사입니다. 주어와 동사만으로도 뜻이 완성되는 문장입니다.', distractors: ['sleeps', 'sleeping', 'is']),
  gCompose('b00-w3', '고양이들이 소파 위에서 잔다.', ['Cats', 'sleep', 'on', 'the', 'sofa'], '핵심은 Cats sleep입니다. on the sofa는 고양이들이 어디서 자는지 설명하는 장소 정보입니다.', distractors: ['sleeps', 'sleeping', 'is']),
  gCompose('b00-w4', '학생들이 교실에서 공부한다.', ['Students', 'study', 'in', 'the', 'classroom'], 'Students가 여러 학생을 가리키므로 동사는 study를 씁니다. in the classroom은 장소를 덧붙입니다.', distractors: ['studies', 'studying', 'studied']),
  gCompose('b00-w5', '내 친구가 나와 이야기한다.', ['My', 'friend', 'talks', 'with', 'me'], 'My friend가 주어이고 talks가 동사입니다. with me는 누구와 이야기하는지 보여 주는 추가 정보입니다.', distractors: ['talk', 'talking', 'talked']),
  gCompose('b00-w6', '새들이 공원에서 난다.', ['Birds', 'fly', 'in', 'the', 'park'], 'Birds fly가 문장의 핵심입니다. in the park는 새들이 어디서 나는지 설명하는 장소 정보입니다.', distractors: ['flies', 'flying', 'flew']),
  gCompose('b00-w7', '아이들이 공원에서 논다.', ['Children', 'play', 'in', 'the', 'park'], 'Children이 여러 아이를 가리키므로 play를 씁니다. in the park는 놀이가 일어나는 장소입니다.', distractors: ['plays', 'playing', 'played']),
  gCompose('b00-w8', '문이 열린다.', ['The', 'door', 'opens'], 'The door가 주어이고 opens가 동사입니다. 사물이 주어여도 스스로 일어나는 일을 나타내는 문장을 만들 수 있습니다.', distractors: ['open', 'opening', 'is']),
  gCompose('b00-w9', '개들이 마당에서 짖는다.', ['Dogs', 'bark', 'in', 'the', 'yard'], 'Dogs bark가 핵심입니다. in the yard는 개들이 어디서 짖는지 덧붙이는 장소 정보입니다.', distractors: ['barks', 'barking', 'barked']),
  gCompose('b00-w10', '우리는 저녁에 이야기한다.', ['We', 'talk', 'in', 'the', 'evening'], 'We talk가 핵심이고 in the evening은 언제 이야기하는지 보여 주는 시간 정보입니다.', distractors: ['talks', 'talking', 'talked']),
];
final b01PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b01-c1',
    '고양이들이 잔다.',
    ['Cats', 'sleep'],
    'Cats가 주어이고 sleep이 동사입니다. 주어와 동사만으로 뜻이 완성되는 1형식 문장입니다.',
    distractors: ['sleeps', 'sleeping', 'is'],
  ),
  gCompose(
    'b01-c2',
    '개가 짖는다.',
    ['The', 'dog', 'barks'],
    'The dog 전체가 주어이고 barks가 동사입니다. 주어가 한 단어가 아니어도 하나의 덩어리로 읽습니다.',
    distractors: ['bark', 'barking', 'barked'],
  ),
  gCompose(
    'b01-c3',
    '시간이 빨리 간다.',
    ['Time', 'flies'],
    'Time이 주어이고 flies가 동사입니다. 수식어구 없이 주어와 동사만으로 문장이 완성됩니다.',
    distractors: ['fly', 'flying', 'flew'],
  ),
  gCompose(
    'b01-c4',
    '우리는 점심 후에 걸었다.',
    ['We', 'walked', 'after', 'lunch'],
    'We walked가 핵심입니다. after lunch는 언제 걸었는지 설명하는 시간 정보입니다.',
    distractors: ['walk', 'walking', 'walks'],
  ),
  gCompose(
    'b01-c5',
    '아기가 운다.',
    ['The', 'baby', 'cries'],
    'The baby가 주어이고 cries가 동사입니다. 먼저 누구의 이야기인지와 그 주어의 일을 찾습니다.',
    distractors: ['cry', 'crying', 'cried'],
  ),
  gCompose(
    'b01-c6',
    '새들이 난다.',
    ['Birds', 'fly'],
    'Birds가 주어이고 fly가 동사입니다. 여러 새를 가리키는 Birds와 동사 원형 fly가 맞습니다.',
    distractors: ['flies', 'flying', 'flew'],
  ),
  gCompose(
    'b01-c7',
    '선생님이 미소 지었다.',
    ['The', 'teacher', 'smiled'],
    'The teacher가 주어이고 smiled가 동사입니다. 과거의 일을 나타내므로 smile이 아니라 smiled를 씁니다.',
    distractors: ['smile', 'smiles', 'smiling'],
  ),
  gCompose(
    'b01-c8',
    '남동생이 아침에 운다.',
    ['My', 'brother', 'cries', 'in', 'the', 'morning'],
    'My brother cries가 핵심입니다. in the morning은 언제 우는지 설명하는 시간 정보입니다.',
    distractors: ['cry', 'crying', 'cried'],
  ),
  gCompose(
    'b01-c9',
    '우리는 이야기했다.',
    ['We', 'talked'],
    'We가 주어이고 talked가 동사입니다. talked는 talk의 과거형으로, 이미 끝난 일을 나타냅니다.',
    distractors: ['talk', 'talks', 'talking'],
  ),
  gCompose(
    'b01-c10',
    '고양이들이 소파 위에서 잔다.',
    ['Cats', 'sleep', 'on', 'the', 'sofa'],
    'Cats sleep이 핵심입니다. on the sofa는 고양이들이 어디서 자는지 설명하는 장소 정보입니다.',
    distractors: ['sleeps', 'sleeping', 'is'],
  ),
  gCompose(
    'b01-c11',
    '학생이 대답한다.',
    ['The', 'student', 'answers'],
    'The student가 주어이고 answers가 동사입니다. 한 명의 학생이므로 현재형 동사에 -s가 붙습니다.',
    distractors: ['answer', 'answering', 'answered'],
  ),
  gCompose(
    'b01-c12',
    '아이들이 밖에서 논다.',
    ['The', 'children', 'play', 'outside'],
    'The children play가 핵심입니다. outside는 아이들이 어디에서 노는지 덧붙이는 장소 정보입니다.',
    distractors: ['plays', 'playing', 'played'],
  ),
  gCompose(
    'b01-c13',
    '비가 온다.',
    ['It', 'rains'],
    'It이 주어이고 rains가 동사입니다. 날씨를 말할 때 영어에서는 보통 주어 it을 함께 씁니다.',
    distractors: ['rain', 'raining', 'rained'],
  ),
  gCompose(
    'b01-c14',
    '그녀는 공원에서 달린다.',
    ['She', 'runs', 'in', 'the', 'park'],
    'She runs가 핵심입니다. 주어가 3인칭 단수 She이므로 run에 -s를 붙여 runs라고 합니다. in the park는 장소 정보입니다.',
    distractors: ['run', 'running', 'ran'],
  ),
  gCompose(
    'b01-c15',
    '내 친구가 웃는다.',
    ['My', 'friend', 'laughs'],
    'My friend 전체가 주어이고 laughs가 동사입니다. friend가 한 명이므로 현재형 동사에 -s가 붙습니다.',
    distractors: ['laugh', 'laughing', 'laughed'],
  ),
  gCompose(
    'b01-c16',
    '개가 밤에 짖는다.',
    ['The', 'dog', 'barks', 'at', 'night'],
    'The dog barks가 핵심입니다. at night는 개가 언제 짖는지 설명하는 시간 정보입니다.',
    distractors: ['bark', 'barking', 'barked'],
  ),
  gCompose(
    'b01-c17',
    '우리는 도착했다.',
    ['We', 'arrived'],
    'We가 주어이고 arrived가 동사입니다. arrive는 목적어 없이도 뜻이 완성될 수 있습니다.',
    distractors: ['arrives', 'arrive', 'arriving'],
  ),
  gCompose(
    'b01-c18',
    '학생들이 도서관에서 공부한다.',
    ['The', 'students', 'study', 'in', 'the', 'library'],
    'The students study가 핵심입니다. in the library는 학생들이 어디서 공부하는지 설명하는 장소 정보입니다.',
    distractors: ['studies', 'studying', 'studied'],
  ),
  gCompose(
    'b01-c19',
    '그는 잔다.',
    ['He', 'sleeps'],
    'He가 주어이고 sleeps가 동사입니다. 주어가 3인칭 단수 He이므로 sleep에 -s를 붙입니다.',
    distractors: ['sleep', 'sleeping', 'slept'],
  ),
  gCompose(
    'b01-c20',
    '새들이 나무에서 노래한다.',
    ['Birds', 'sing', 'in', 'the', 'trees'],
    'Birds sing이 핵심입니다. in the trees는 새들이 어디에서 노래하는지 덧붙이는 장소 정보입니다.',
    distractors: ['sings', 'singing', 'sang'],
  ),
];

final b02PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b02-c1',
    '새들이 하늘에서 난다.',
    ['Birds', 'fly', 'in', 'the', 'sky'],
    '핵심은 Birds–fly입니다. '
        'in the sky는 어디서 나는지를 더하는 전치사구입니다. '
        '장소는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c2',
    '우리는 정오에 도착했다.',
    ['We', 'arrived', 'at', 'noon'],
    '핵심은 We–arrived입니다. '
        'at noon은 언제인지를 더하는 전치사구입니다. '
        '시간은 장면이라 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c3',
    '그들은 공원에서 달렸다.',
    ['They', 'ran', 'in', 'the', 'park'],
    '핵심은 They–ran입니다. '
        'in the park는 어디서 달렸는지를 더합니다. '
        '수식어구는 핵심이 아닙니다.',
  ),
  gCompose(
    'b02-c4',
    '고양이들이 소파 위에서 잔다.',
    ['Cats', 'sleep', 'on', 'the', 'sofa'],
    '핵심은 Cats–sleep입니다. '
        'on the sofa는 어디서 자는지를 더하는 전치사구입니다. '
        '장소는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c5',
    '나는 학교에서 공부한다.',
    ['I', 'study', 'at', 'school'],
    '핵심은 I–study입니다. '
        'at school은 어디서 공부하는지를 더합니다. '
        '전치사구는 장면을 보탭니다.',
  ),
  gCompose(
    'b02-c6',
    '그녀는 수업 후에 미소 지었다.',
    ['She', 'smiled', 'after', 'class'],
    '핵심은 She–smiled입니다. '
        'after class는 언제인지를 더하는 전치사구입니다. '
        '시간은 핵심 뒤에 옵니다.',
  ),
  gCompose(
    'b02-c7',
    '개가 테이블 아래에서 잔다.',
    ['The', 'dog', 'sleeps', 'under', 'the', 'table'],
    '핵심은 The dog–sleeps입니다. '
        'under the table은 어디서인지를 더합니다. '
        '장소 전치사구는 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c8',
    '우리는 버스로 갔다.',
    ['We', 'went', 'by', 'bus'],
    '핵심은 We–went입니다. '
        'by bus는 무엇으로 갔는지를 더하는 전치사구입니다. '
        '수단도 장면이라 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c9',
    '그들은 해변에서 수영했다.',
    ['They', 'swam', 'at', 'the', 'beach'],
    '핵심은 They–swam입니다. '
        'at the beach는 어디서 수영했는지를 더합니다. '
        '수식어구는 핵심이 아닙니다.',
  ),
  gCompose(
    'b02-c10',
    '아기가 아침에 운다.',
    ['The', 'baby', 'cries', 'in', 'the', 'morning'],
    '핵심은 The baby–cries입니다. '
        'in the morning은 언제인지를 더하는 전치사구입니다. '
        '시간은 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c11',
    '나는 친구와 걸었다.',
    ['I', 'walked', 'with', 'my', 'friend'],
    '핵심은 I–walked입니다. '
        'with my friend는 누구와인지를 더합니다. '
        '함께하는 장면도 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c12',
    '비가 어제 왔다.',
    ['It', 'rained', 'yesterday'],
    '핵심은 It–rained입니다. '
        'yesterday는 언제 왔는지를 더하는 말입니다. '
        '시간을 빼도 S + V 핵심은 섭니다.',
  ),
  gCompose(
    'b02-c13',
    '학생들이 도서관에서 공부한다.',
    ['The', 'students', 'study', 'in', 'the', 'library'],
    '핵심은 The students–study입니다. '
        'in the library는 어디서인지를 더하는 전치사구입니다. '
        '장소는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c14',
    '그는 저녁 후에 앉았다.',
    ['He', 'sat', 'after', 'dinner'],
    '핵심은 He–sat입니다. '
        'after dinner는 언제인지를 더합니다. '
        '전치사구는 장면을 보탭니다.',
  ),
  gCompose(
    'b02-c15',
    '우리는 공원으로 간다.',
    ['We', 'go', 'to', 'the', 'park'],
    '핵심은 We–go입니다. '
        'to the park는 어디로 가는지를 더하는 전치사구입니다. '
        '방향도 장면이라 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c16',
    '그녀는 톰과 춤춘다.',
    ['She', 'dances', 'with', 'Tom'],
    '핵심은 She–dances입니다. '
        'with Tom은 누구와인지를 더합니다. '
        '함께하는 정보는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c17',
    '아이들이 학교에서 논다.',
    ['The', 'children', 'play', 'at', 'school'],
    '핵심은 The children–play입니다. '
        'at school은 어디서 노는지를 더하는 전치사구입니다. '
        '수식어구는 핵심이 아닙니다.',
  ),
  gCompose(
    'b02-c18',
    '사고가 학교에서 일어났다.',
    ['An', 'accident', 'happened', 'at', 'school'],
    '핵심은 An accident–happened입니다. '
        'at school은 어디서 일어났는지를 더합니다. '
        '발생 동사도 S + V만으로 핵심이 섭니다.',
  ),
  gCompose(
    'b02-c19',
    '해가 아침에 나타났다.',
    ['The', 'sun', 'appeared', 'in', 'the', 'morning'],
    '핵심은 The sun–appeared입니다. '
        'in the morning은 언제인지를 더하는 전치사구입니다. '
        '시간은 장면이라 핵심 뒤에 옵니다.',
  ),
  gCompose(
    'b02-c20',
    '우리는 저녁 전에 기다렸다.',
    ['We', 'waited', 'before', 'dinner'],
    '핵심은 We–waited입니다. '
        'before dinner는 언제인지를 더합니다. '
        '전치사구는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c21',
    '나는 방과 후에 달린다.',
    ['I', 'run', 'after', 'school'],
    '핵심은 I–run입니다. '
        'after school은 언제인지를 더하는 전치사구입니다. '
        '시간은 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c22',
    '그들은 친구와 왔다.',
    ['They', 'came', 'with', 'my', 'friend'],
    '핵심은 They–came입니다. '
        'with my friend는 누구와인지를 더합니다. '
        '함께하는 장면도 핵심이 아닙니다.',
  ),
  gCompose(
    'b02-c23',
    '우리는 해변에서 걸었다.',
    ['We', 'walked', 'at', 'the', 'beach'],
    '핵심은 We–walked입니다. '
        'at the beach는 어디서 걸었는지를 더하는 전치사구입니다. '
        '장소는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c24',
    '아기가 저녁 후에 웃는다.',
    ['The', 'baby', 'laughs', 'after', 'dinner'],
    '핵심은 The baby–laughs입니다. '
        'after dinner는 언제인지를 더합니다. '
        '시간은 장면이라 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c25',
    '새들이 공원에서 난다.',
    ['Birds', 'fly', 'in', 'the', 'park'],
    '핵심은 Birds–fly입니다. '
        'in the park는 어디서 나는지를 더하는 전치사구입니다. '
        '수식어구는 핵심이 아닙니다.',
  ),
  gCompose(
    'b02-c26',
    '그는 정오에 온다.',
    ['He', 'comes', 'at', 'noon'],
    '핵심은 He–comes입니다. '
        'at noon은 언제인지를 더합니다. '
        '전치사구는 핵심 뒤에 붙습니다.',
  ),
  gCompose(
    'b02-c27',
    '학생들이 수업 후에 온다.',
    ['The', 'students', 'come', 'after', 'class'],
    '핵심은 The students–come입니다. '
        'after class는 언제인지를 더하는 전치사구입니다. '
        '시간은 동사 뒤에 둡니다.',
  ),
  gCompose(
    'b02-c28',
    '우리는 소파에서 기다렸다.',
    ['We', 'waited', 'on', 'the', 'sofa'],
    '핵심은 We–waited입니다. '
        'on the sofa는 어디서 기다렸는지를 더합니다. '
        '장소는 장면이라 핵심 뒤에 옵니다.',
  ),
  gCompose(
    'b02-c29',
    '개가 공원에서 짖는다.',
    ['The', 'dog', 'barks', 'in', 'the', 'park'],
    '핵심은 The dog–barks입니다. '
        'in the park는 어디서 짖는지를 더하는 전치사구입니다. '
        '수식어구는 핵심이 아닙니다.',
  ),
  gCompose(
    'b02-c30',
    '그들은 버스로 도착했다.',
    ['They', 'arrived', 'by', 'bus'],
    '핵심은 They–arrived입니다. '
        'by bus는 무엇으로 도착했는지를 더합니다. '
        '수단 전치사구도 핵심 뒤에 붙습니다.',
  ),
];


final b03PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b03-c1',
    '그녀는 행복하다.',
    ['She', 'is', 'happy'],
    '핵심은 She–is–happy입니다. '
        'happy가 She의 상태를 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c2',
    '톰은 학생이다.',
    ['Tom', 'is', 'a', 'student'],
    '핵심은 Tom–is–a student입니다. '
        'a student가 Tom이 무엇인지 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c3',
    '하늘이 어두워졌다.',
    ['The', 'sky', 'became', 'dark'],
    '핵심은 The sky–became–dark입니다. '
        'dark가 The sky의 상태를 설명하는 주격보어입니다. '
        'become은 변화를 잇는 2형식 동사입니다.',
  ),
  gCompose(
    'b03-c4',
    '그 수프는 맛이 좋다.',
    ['The', 'soup', 'tastes', 'good'],
    '핵심은 The soup–tastes–good입니다. '
        'good이 The soup의 상태를 설명하는 주격보어입니다. '
        '감각동사 taste 뒤의 보어는 주어를 설명합니다.',
  ),
  gCompose(
    'b03-c5',
    '그 음악은 아름답게 들린다.',
    ['The', 'music', 'sounds', 'beautiful'],
    '핵심은 The music–sounds–beautiful입니다. '
        'beautiful이 The music의 느낌을 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c6',
    '그 물은 차갑게 느껴진다.',
    ['The', 'water', 'feels', 'cold'],
    '핵심은 The water–feels–cold입니다. '
        'cold가 The water의 상태를 설명하는 주격보어입니다. '
        '감각동사 feel 뒤의 보어는 주어를 설명합니다.',
  ),
  gCompose(
    'b03-c7',
    '그는 시험 중에도 침착했다.',
    ['He', 'stayed', 'calm', 'during', 'the', 'test'],
    '핵심은 He–stayed–calm입니다. '
        'calm이 He의 상태를 설명하는 주격보어입니다. '
        'during the test는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c8',
    '그녀는 학교에서 행복하다.',
    ['She', 'is', 'happy', 'at', 'school'],
    '핵심은 She–is–happy입니다. '
        'happy가 She의 상태를 설명하는 주격보어입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c9',
    '내 형은 의사가 되었다.',
    ['My', 'brother', 'became', 'a', 'doctor'],
    '핵심은 My brother–became–a doctor입니다. '
        'a doctor가 My brother가 무엇인지 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c10',
    '그 아이들은 조용해 보인다.',
    ['The', 'children', 'seem', 'quiet'],
    '핵심은 The children–seem–quiet입니다. '
        'quiet가 The children의 상태를 설명하는 주격보어입니다. '
        'seem은 겉보기·판단을 잇는 2형식 동사입니다.',
  ),
  gCompose(
    'b03-c11',
    '그 방은 깨끗해 보인다.',
    ['The', 'room', 'looks', 'clean'],
    '핵심은 The room–looks–clean입니다. '
        'clean이 The room의 상태를 설명하는 주격보어입니다. '
        '감각동사 look 뒤의 보어는 주어를 설명합니다.',
  ),
  gCompose(
    'b03-c12',
    '그녀는 피곤해 보인다.',
    ['She', 'seems', 'tired'],
    '핵심은 She–seems–tired입니다. '
        'tired가 She의 상태를 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c13',
    '그 꽃들은 달콤한 냄새가 난다.',
    ['The', 'flowers', 'smell', 'sweet'],
    '핵심은 The flowers–smell–sweet입니다. '
        'sweet가 The flowers의 상태를 설명하는 주격보어입니다. '
        '감각동사 smell 뒤의 보어는 주어를 설명합니다.',
  ),
  gCompose(
    'b03-c14',
    '그는 화가 났다.',
    ['He', 'got', 'angry'],
    '핵심은 He–got–angry입니다. '
        'angry가 He의 상태를 설명하는 주격보어입니다. '
        'get은 변화를 잇는 2형식 동사입니다.',
  ),
  gCompose(
    'b03-c15',
    '낮이 길어진다.',
    ['The', 'days', 'grow', 'longer'],
    '핵심은 The days–grow–longer입니다. '
        'longer가 The days의 상태를 설명하는 주격보어입니다. '
        'grow는 변화를 잇는 2형식 동사입니다.',
  ),
  gCompose(
    'b03-c16',
    '그녀는 조용히 있었다.',
    ['She', 'stayed', 'quiet'],
    '핵심은 She–stayed–quiet입니다. '
        'quiet가 She의 상태를 설명하는 주격보어입니다. '
        'stay는 유지를 잇는 2형식 동사입니다.',
  ),
  gCompose(
    'b03-c17',
    '톰은 선생님이 되었다.',
    ['Tom', 'became', 'a', 'teacher'],
    '핵심은 Tom–became–a teacher입니다. '
        'a teacher가 Tom이 무엇인지 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c18',
    '그 쿠키는 부엌에서 달콤하게 냄새가 난다.',
    ['The', 'cookies', 'smell', 'sweet', 'in', 'the', 'kitchen'],
    '핵심은 The cookies–smell–sweet입니다. '
        'sweet가 The cookies의 상태를 설명하는 주격보어입니다. '
        'in the kitchen은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c19',
    '그녀는 아침에 피곤해 보인다.',
    ['She', 'looks', 'tired', 'in', 'the', 'morning'],
    '핵심은 She–looks–tired입니다. '
        'tired가 She의 상태를 설명하는 주격보어입니다. '
        'in the morning은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c20',
    '그는 방과 후에 행복하게 느껴진다.',
    ['He', 'feels', 'happy', 'after', 'school'],
    '핵심은 He–feels–happy입니다. '
        'happy가 He의 상태를 설명하는 주격보어입니다. '
        'after school은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c21',
    '하늘은 파랗다.',
    ['The', 'sky', 'is', 'blue'],
    '핵심은 The sky–is–blue입니다. '
        'blue가 The sky의 상태를 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c22',
    '우리는 침착한 채로 있었다.',
    ['We', 'remained', 'calm'],
    '핵심은 We–remained–calm입니다. '
        'calm이 We의 상태를 설명하는 주격보어입니다. '
        'remain은 유지를 잇는 2형식 동사입니다.',
  ),
  gCompose(
    'b03-c23',
    '그 우유는 신선한 냄새가 난다.',
    ['The', 'milk', 'smells', 'fresh'],
    '핵심은 The milk–smells–fresh입니다. '
        'fresh가 The milk의 상태를 설명하는 주격보어입니다. '
        '감각동사 smell 뒤의 보어는 주어를 설명합니다.',
  ),
  gCompose(
    'b03-c24',
    '그녀는 아침에 준비가 되었다.',
    ['She', 'got', 'ready', 'in', 'the', 'morning'],
    '핵심은 She–got–ready입니다. '
        'ready가 She의 상태를 설명하는 주격보어입니다. '
        'in the morning은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c25',
    '날씨가 2020년에 추워졌다.',
    ['The', 'weather', 'became', 'cold', 'in', '2020'],
    '핵심은 The weather–became–cold입니다. '
        'cold가 The weather의 상태를 설명하는 주격보어입니다. '
        'in 2020은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c26',
    '우리 아버지는 선생님이다.',
    ['My', 'father', 'is', 'a', 'teacher'],
    '핵심은 My father–is–a teacher입니다. '
        'a teacher가 My father가 무엇인지 설명하는 주격보어입니다. '
        'S + V + SC 2형식입니다.',
  ),
  gCompose(
    'b03-c27',
    '아기는 행복해 보인다.',
    ['The', 'baby', 'looks', 'happy'],
    '핵심은 The baby–looks–happy입니다. '
        'happy가 The baby의 상태를 설명하는 주격보어입니다. '
        '감각동사 look 뒤의 보어는 주어를 설명합니다.',
  ),
  gCompose(
    'b03-c28',
    '그들은 학교에서 바빠 보인다.',
    ['They', 'seem', 'busy', 'at', 'school'],
    '핵심은 They–seem–busy입니다. '
        'busy가 They의 상태를 설명하는 주격보어입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c29',
    '그 물은 아침에 따뜻하게 느껴진다.',
    ['The', 'water', 'feels', 'warm', 'in', 'the', 'morning'],
    '핵심은 The water–feels–warm입니다. '
        'warm이 The water의 상태를 설명하는 주격보어입니다. '
        'in the morning은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b03-c30',
    '그녀는 키가 커졌다.',
    ['She', 'grew', 'tall'],
    '핵심은 She–grew–tall입니다. '
        'tall이 She의 상태를 설명하는 주격보어입니다. '
        'grow는 변화를 잇는 2형식 동사입니다.',
  ),
];

final b04PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b04-c1',
    '나는 음악을 좋아한다.',
    ['I', 'like', 'music'],
    '핵심은 I–like–music입니다. '
        'music이 “무엇을 좋아하는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c2',
    '그녀는 물이 필요하다.',
    ['She', 'needs', 'water'],
    '핵심은 She–needs–water입니다. '
        'water가 “무엇이 필요한가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c3',
    '우리는 그 공원을 방문했다.',
    ['We', 'visited', 'the', 'park'],
    '핵심은 We–visited–the park입니다. '
        'the park가 “어디를 방문했는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c4',
    '나는 그를 안다.',
    ['I', 'know', 'him'],
    '핵심은 I–know–him입니다. '
        'him이 “누구를 아는가?”를 채우는 목적어입니다. '
        '목적격 대명사도 목적어 자리에 올 수 있습니다.',
  ),
  gCompose(
    'b04-c5',
    '그들은 영화를 봤다.',
    ['They', 'watched', 'the', 'movie'],
    '핵심은 They–watched–the movie입니다. '
        'the movie가 “무엇을 봤는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c6',
    '그녀는 책을 읽는다.',
    ['She', 'reads', 'a', 'book'],
    '핵심은 She–reads–a book입니다. '
        'a book이 “무엇을 읽는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c7',
    '나는 자전거를 가지고 있다.',
    ['I', 'have', 'a', 'bike'],
    '핵심은 I–have–a bike입니다. '
        'a bike가 “무엇을 가지고 있는가?”를 채우는 목적어입니다. '
        '물리적인 행동이 없어도 목적어가 됩니다.',
  ),
  gCompose(
    'b04-c8',
    '우리는 학교에서 컴퓨터를 사용한다.',
    ['We', 'use', 'computers', 'at', 'school'],
    '핵심은 We–use–computers입니다. '
        'computers가 “무엇을 사용하는가?”를 채우는 목적어입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c9',
    '그는 저녁 식사 후에 TV를 본다.',
    ['He', 'watches', 'TV', 'after', 'dinner'],
    '핵심은 He–watches–TV입니다. '
        'TV가 “무엇을 보는가?”를 채우는 목적어입니다. '
        'after dinner는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c10',
    '그녀는 그 질문을 이해한다.',
    ['She', 'understands', 'the', 'question'],
    '핵심은 She–understands–the question입니다. '
        'the question이 “무엇을 이해하는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c11',
    '나는 집에서 책을 읽는다.',
    ['I', 'read', 'a', 'book', 'at', 'home'],
    '핵심은 I–read–a book입니다. '
        'a book이 “무엇을 읽는가?”를 채우는 목적어입니다. '
        'at home은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c12',
    '그녀는 나를 도와주었다.',
    ['She', 'helped', 'me'],
    '핵심은 She–helped–me입니다. '
        'me가 “누구를 도왔는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c13',
    '그는 일요일에 박물관을 방문했다.',
    ['He', 'visited', 'the', 'museum', 'on', 'Sunday'],
    '핵심은 He–visited–the museum입니다. '
        'the museum이 “어디를 방문했는가?”를 채우는 목적어입니다. '
        'on Sunday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c14',
    '우리는 점심을 먹었다.',
    ['We', 'ate', 'lunch'],
    '핵심은 We–ate–lunch입니다. '
        'lunch가 “무엇을 먹었는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c15',
    '그녀는 물을 마셨다.',
    ['She', 'drank', 'water'],
    '핵심은 She–drank–water입니다. '
        'water가 “무엇을 마셨는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c16',
    '나는 도서관에서 친구를 만났다.',
    ['I', 'met', 'a', 'friend', 'in', 'the', 'library'],
    '핵심은 I–met–a friend입니다. '
        'a friend가 “누구를 만났는가?”를 채우는 목적어입니다. '
        'in the library는 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c17',
    '그들은 선물을 샀다.',
    ['They', 'bought', 'a', 'gift'],
    '핵심은 They–bought–a gift입니다. '
        'a gift가 “무엇을 샀는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c18',
    '나는 그를 보았다.',
    ['I', 'saw', 'him'],
    '핵심은 I–saw–him입니다. '
        'him이 “누구를 보았는가?”를 채우는 목적어입니다. '
        '목적격 대명사도 목적어 자리에 올 수 있습니다.',
  ),
  gCompose(
    'b04-c19',
    '그녀는 열쇠를 찾았다.',
    ['She', 'found', 'the', 'key'],
    '핵심은 She–found–the key입니다. '
        'the key가 “무엇을 찾았는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c20',
    '그는 케이크를 만들었다.',
    ['He', 'made', 'a', 'cake'],
    '핵심은 He–made–a cake입니다. '
        'a cake가 “무엇을 만들었는가?”를 채우는 목적어입니다. '
        '여기서 make는 목적어만 취하는 3형식입니다.',
  ),
  gCompose(
    'b04-c21',
    '우리는 학교에서 영어를 좋아한다.',
    ['We', 'like', 'English', 'at', 'school'],
    '핵심은 We–like–English입니다. '
        'English가 “무엇을 좋아하는가?”를 채우는 목적어입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c22',
    '그녀는 도움이 필요하다.',
    ['She', 'needs', 'help'],
    '핵심은 She–needs–help입니다. '
        'help가 “무엇이 필요한가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c23',
    '나는 그 이름을 기억한다.',
    ['I', 'remember', 'the', 'name'],
    '핵심은 I–remember–the name입니다. '
        'the name이 “무엇을 기억하는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c24',
    '그들은 집에서 영화를 봤다.',
    ['They', 'watched', 'the', 'movie', 'at', 'home'],
    '핵심은 They–watched–the movie입니다. '
        'the movie가 “무엇을 봤는가?”를 채우는 목적어입니다. '
        'at home은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c25',
    '우리는 차를 가지고 있다.',
    ['We', 'have', 'a', 'car'],
    '핵심은 We–have–a car입니다. '
        'a car가 “무엇을 가지고 있는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c26',
    '그는 문을 열었다.',
    ['He', 'opened', 'the', 'door'],
    '핵심은 He–opened–the door입니다. '
        'the door가 “무엇을 열었는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c27',
    '그녀는 저녁 식사 후에 창문을 닫았다.',
    ['She', 'closed', 'the', 'window', 'after', 'dinner'],
    '핵심은 She–closed–the window입니다. '
        'the window가 “무엇을 닫았는가?”를 채우는 목적어입니다. '
        'after dinner는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c28',
    '나는 미나를 안다.',
    ['I', 'know', 'Mina'],
    '핵심은 I–know–Mina입니다. '
        'Mina가 “누구를 아는가?”를 채우는 목적어입니다. '
        'S + V + O 3형식입니다.',
  ),
  gCompose(
    'b04-c29',
    '그들은 도서관에서 컴퓨터를 사용한다.',
    ['They', 'use', 'computers', 'in', 'the', 'library'],
    '핵심은 They–use–computers입니다. '
        'computers가 “무엇을 사용하는가?”를 채우는 목적어입니다. '
        'in the library는 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b04-c30',
    '우리는 일요일에 서울을 방문했다.',
    ['We', 'visited', 'Seoul', 'on', 'Sunday'],
    '핵심은 We–visited–Seoul입니다. '
        'Seoul이 “어디를 방문했는가?”를 채우는 목적어입니다. '
        'on Sunday는 시간을 더하는 수식어구입니다.',
  ),
];


final b05PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b05-c1',
    '그녀는 나에게 선물을 주었다.',
    ['She', 'gave', 'me', 'a', 'gift'],
    '핵심은 She–gave–me–a gift입니다. '
        'me가 “누구에게?”(IO), a gift가 “무엇을?”(DO)입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c2',
    '톰은 나에게 메시지를 보냈다.',
    ['Tom', 'sent', 'me', 'a', 'message'],
    '핵심은 Tom–sent–me–a message입니다. '
        'me가 간접목적어, a message가 직접목적어입니다. '
        '누구에게 무엇을 보낸 4형식입니다.',
  ),
  gCompose(
    'b05-c3',
    '그는 우리에게 그 사진을 보여 주었다.',
    ['He', 'showed', 'us', 'the', 'picture'],
    '핵심은 He–showed–us–the picture입니다. '
        'us가 “누구에게?”, the picture가 “무엇을?”입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c4',
    '그녀는 나에게 그 이야기를 말해 주었다.',
    ['She', 'told', 'me', 'the', 'story'],
    '핵심은 She–told–me–the story입니다. '
        'me가 간접목적어, the story가 직접목적어입니다. '
        '누구에게 무엇을 말한 4형식입니다.',
  ),
  gCompose(
    'b05-c5',
    '선생님은 우리에게 영어를 가르쳤다.',
    ['The', 'teacher', 'taught', 'us', 'English'],
    '핵심은 The teacher–taught–us–English입니다. '
        'us가 “누구에게?”, English가 “무엇을?”입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c6',
    '아빠는 나에게 점심을 사 주었다.',
    ['Dad', 'bought', 'me', 'lunch'],
    '핵심은 Dad–bought–me–lunch입니다. '
        'me가 간접목적어, lunch가 직접목적어입니다. '
        '누구에게 무엇을 사 준 4형식입니다.',
  ),
  gCompose(
    'b05-c7',
    '엄마는 나에게 아침을 만들어 주었다.',
    ['Mom', 'made', 'me', 'breakfast'],
    '핵심은 Mom–made–me–breakfast입니다. '
        'me가 “누구에게?”, breakfast가 “무엇을?”입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c8',
    '그는 미나에게 책을 빌려주었다.',
    ['He', 'lent', 'Mina', 'a', 'book'],
    '핵심은 He–lent–Mina–a book입니다. '
        'Mina가 간접목적어, a book이 직접목적어입니다. '
        '누구에게 무엇을 빌려준 4형식입니다.',
  ),
  gCompose(
    'b05-c9',
    '우리는 그에게 도움을 제안했다.',
    ['We', 'offered', 'him', 'help'],
    '핵심은 We–offered–him–help입니다. '
        'him이 “누구에게?”, help가 “무엇을?”입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c10',
    '그녀는 어제 나에게 편지를 보냈다.',
    ['She', 'sent', 'me', 'a', 'letter', 'yesterday'],
    '핵심은 She–sent–me–a letter입니다. '
        'me가 IO, a letter가 DO입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c11',
    '나는 친구에게 선물을 주었다.',
    ['I', 'gave', 'my', 'friend', 'a', 'present'],
    '핵심은 I–gave–my friend–a present입니다. '
        'my friend가 “누구에게?”, a present가 “무엇을?”입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c12',
    '그는 어제 우리에게 이메일을 보냈다.',
    ['He', 'sent', 'us', 'an', 'email', 'yesterday'],
    '핵심은 He–sent–us–an email입니다. '
        'us가 간접목적어, an email이 직접목적어입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c13',
    '그녀는 학교에서 우리에게 지도를 보여 주었다.',
    ['She', 'showed', 'us', 'the', 'map', 'at', 'school'],
    '핵심은 She–showed–us–the map입니다. '
        'us가 IO, the map이 DO입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c14',
    '톰은 방과 후에 나에게 그 소식을 말해 주었다.',
    ['Tom', 'told', 'me', 'the', 'news', 'after', 'school'],
    '핵심은 Tom–told–me–the news입니다. '
        'me가 “누구에게?”, the news가 “무엇을?”입니다. '
        'after school은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c15',
    '선생님은 우리에게 노래를 가르쳤다.',
    ['The', 'teacher', 'taught', 'us', 'a', 'song'],
    '핵심은 The teacher–taught–us–a song입니다. '
        'us가 간접목적어, a song이 직접목적어입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c16',
    '아빠는 카페에서 나에게 커피를 사 주었다.',
    ['Dad', 'bought', 'me', 'coffee', 'at', 'the', 'cafe'],
    '핵심은 Dad–bought–me–coffee입니다. '
        'me가 IO, coffee가 DO입니다. '
        'at the cafe는 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c17',
    '엄마는 어제 나에게 케이크를 만들어 주었다.',
    ['Mom', 'made', 'me', 'a', 'cake', 'yesterday'],
    '핵심은 Mom–made–me–a cake입니다. '
        'me가 “누구에게?”, a cake가 “무엇을?”입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c18',
    '나는 그에게 우산을 빌려주었다.',
    ['I', 'lent', 'him', 'an', 'umbrella'],
    '핵심은 I–lent–him–an umbrella입니다. '
        'him이 간접목적어, an umbrella가 직접목적어입니다. '
        '누구에게 무엇을 빌려준 4형식입니다.',
  ),
  gCompose(
    'b05-c19',
    '그녀는 우리에게 자리를 제안했다.',
    ['She', 'offered', 'us', 'a', 'seat'],
    '핵심은 She–offered–us–a seat입니다. '
        'us가 “누구에게?”, a seat가 “무엇을?”입니다. '
        'S + V + IO + DO 4형식입니다.',
  ),
  gCompose(
    'b05-c20',
    '그는 학교에서 나에게 펜을 주었다.',
    ['He', 'gave', 'me', 'a', 'pen', 'at', 'school'],
    '핵심은 He–gave–me–a pen입니다. '
        'me가 IO, a pen이 DO입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c21',
    '우리는 어제 미나에게 카드를 보냈다.',
    ['We', 'sent', 'Mina', 'a', 'card', 'yesterday'],
    '핵심은 We–sent–Mina–a card입니다. '
        'Mina가 간접목적어, a card가 직접목적어입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c22',
    '그녀는 방과 후에 우리에게 사진을 보여 주었다.',
    ['She', 'showed', 'us', 'a', 'photo', 'after', 'school'],
    '핵심은 She–showed–us–a photo입니다. '
        'us가 “누구에게?”, a photo가 “무엇을?”입니다. '
        'after school은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c23',
    '엄마는 나에게 저녁을 요리해 주었다.',
    ['Mom', 'cooked', 'me', 'dinner'],
    '핵심은 Mom–cooked–me–dinner입니다. '
        'me가 간접목적어, dinner가 직접목적어입니다. '
        '누구에게 무엇을 요리해 준 4형식입니다.',
  ),
  gCompose(
    'b05-c24',
    '아빠는 카페에서 우리에게 음료를 사 주었다.',
    ['Dad', 'got', 'us', 'drinks', 'at', 'the', 'cafe'],
    '핵심은 Dad–got–us–drinks입니다. '
        'us가 IO, drinks가 DO입니다. '
        'at the cafe는 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c25',
    '나는 어제 여동생에게 장난감을 주었다.',
    ['I', 'gave', 'my', 'sister', 'a', 'toy', 'yesterday'],
    '핵심은 I–gave–my sister–a toy입니다. '
        'my sister가 “누구에게?”, a toy가 “무엇을?”입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c26',
    '선생님은 학교에서 우리에게 숙제를 내 주었다.',
    ['The', 'teacher', 'gave', 'us', 'homework', 'at', 'school'],
    '핵심은 The teacher–gave–us–homework입니다. '
        'us가 간접목적어, homework가 직접목적어입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c27',
    '그는 방과 후에 나에게 열쇠를 빌려주었다.',
    ['He', 'lent', 'me', 'the', 'key', 'after', 'school'],
    '핵심은 He–lent–me–the key입니다. '
        'me가 IO, the key가 DO입니다. '
        'after school은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c28',
    '그녀는 카페에서 나에게 이야기를 말해 주었다.',
    ['She', 'told', 'me', 'a', 'story', 'at', 'the', 'cafe'],
    '핵심은 She–told–me–a story입니다. '
        'me가 “누구에게?”, a story가 “무엇을?”입니다. '
        'at the cafe는 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c29',
    '우리는 어제 그에게 도움을 제안했다.',
    ['We', 'offered', 'him', 'help', 'yesterday'],
    '핵심은 We–offered–him–help입니다. '
        'him이 간접목적어, help가 직접목적어입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b05-c30',
    '엄마는 방과 후에 나에게 간식을 만들어 주었다.',
    ['Mom', 'made', 'me', 'a', 'snack', 'after', 'school'],
    '핵심은 Mom–made–me–a snack입니다. '
        'me가 “누구에게?”, a snack이 “무엇을?”입니다. '
        'after school은 시간을 더하는 수식어구입니다.',
  ),
];

final b06PracticeBankBare = <GrammarPracticeItem>[
  gCompose(
    'b06-c1',
    '그 소식은 나를 행복하게 만들었다.',
    ['The', 'news', 'made', 'me', 'happy'],
    '핵심은 The news–made–me–happy입니다. '
        'me가 목적어(O), happy가 me의 상태를 설명하는 목적격보어(OC)입니다. '
        'S + V + O + OC 5형식입니다.',
  ),
  gCompose(
    'b06-c2',
    '그녀는 문을 열어 둔다.',
    ['She', 'keeps', 'the', 'door', 'open'],
    '핵심은 She–keeps–the door–open입니다. '
        'the door가 목적어, open이 그 상태를 설명하는 OC입니다. '
        'keep + O + OC 5형식입니다.',
  ),
  gCompose(
    'b06-c3',
    '우리는 그를 Tom이라고 부른다.',
    ['We', 'call', 'him', 'Tom'],
    '핵심은 We–call–him–Tom입니다. '
        'him이 목적어, Tom이 him의 이름을 설명하는 OC입니다. '
        'him = Tom 설명 관계의 5형식입니다.',
  ),
  gCompose(
    'b06-c4',
    '그들은 그 개의 이름을 Coco라고 지었다.',
    ['They', 'named', 'the', 'dog', 'Coco'],
    '핵심은 They–named–the dog–Coco입니다. '
        'the dog가 목적어, Coco가 그 이름을 설명하는 OC입니다. '
        'the dog = Coco 5형식입니다.',
  ),
  gCompose(
    'b06-c5',
    '나는 그 책이 흥미롭다고 느꼈다.',
    ['I', 'found', 'the', 'book', 'interesting'],
    '핵심은 I–found–the book–interesting입니다. '
        'the book이 목적어, interesting이 그 상태를 설명하는 OC입니다. '
        'O → OC 관계의 5형식입니다.',
  ),
  gCompose(
    'b06-c6',
    '그 음악은 나를 편안하게 만든다.',
    ['The', 'music', 'makes', 'me', 'relaxed'],
    '핵심은 The music–makes–me–relaxed입니다. '
        'me가 목적어, relaxed가 me의 상태를 설명하는 OC입니다. '
        'S + V + O + OC 5형식입니다.',
  ),
  gCompose(
    'b06-c7',
    '그녀는 방을 깨끗하게 유지했다.',
    ['She', 'kept', 'the', 'room', 'clean'],
    '핵심은 She–kept–the room–clean입니다. '
        'the room이 목적어, clean이 그 상태를 설명하는 OC입니다. '
        'keep + O + OC 5형식입니다.',
  ),
  gCompose(
    'b06-c8',
    '우리는 그 아기를 Mina라고 불렀다.',
    ['We', 'called', 'the', 'baby', 'Mina'],
    '핵심은 We–called–the baby–Mina입니다. '
        'the baby가 목적어, Mina가 그 이름을 설명하는 OC입니다. '
        'the baby = Mina 5형식입니다.',
  ),
  gCompose(
    'b06-c9',
    '그들은 Mina를 회장으로 선출했다.',
    ['They', 'elected', 'Mina', 'president'],
    '핵심은 They–elected–Mina–president입니다. '
        'Mina가 목적어, president가 지위·역할을 설명하는 OC입니다. '
        'Mina = president 5형식입니다.',
  ),
  gCompose(
    'b06-c10',
    '그는 창문을 열린 채로 두었다.',
    ['He', 'left', 'the', 'window', 'open'],
    '핵심은 He–left–the window–open입니다. '
        'the window가 목적어, open이 그 상태를 설명하는 OC입니다. '
        'leave + O + OC 5형식입니다.',
  ),
  gCompose(
    'b06-c11',
    '그들은 그를 주장으로 만들었다.',
    ['They', 'made', 'him', 'captain'],
    '핵심은 They–made–him–captain입니다. '
        'him이 목적어, captain이 역할·지위를 설명하는 OC입니다. '
        'him = captain 5형식입니다.',
  ),
  gCompose(
    'b06-c12',
    '우리는 그녀를 정직하다고 여긴다.',
    ['We', 'consider', 'her', 'honest'],
    '핵심은 We–consider–her–honest입니다. '
        'her가 목적어, honest가 그 상태를 설명하는 OC입니다. '
        '판단·발견 동사의 5형식입니다.',
  ),
  gCompose(
    'b06-c13',
    '그녀는 문을 닫힌 채로 두었다.',
    ['She', 'left', 'the', 'door', 'closed'],
    '핵심은 She–left–the door–closed입니다. '
        'the door가 목적어, closed가 그 상태를 설명하는 OC입니다. '
        'leave + O + OC 5형식입니다.',
  ),
  gCompose(
    'b06-c14',
    '그들은 그 고양이를 Momo라고 부른다.',
    ['They', 'call', 'the', 'cat', 'Momo'],
    '핵심은 They–call–the cat–Momo입니다. '
        'the cat이 목적어, Momo가 그 이름을 설명하는 OC입니다. '
        'the cat = Momo 5형식입니다.',
  ),
  gCompose(
    'b06-c15',
    '나는 그 영화가 지루하다고 느꼈다.',
    ['I', 'found', 'the', 'movie', 'boring'],
    '핵심은 I–found–the movie–boring입니다. '
        'the movie가 목적어, boring이 그 상태를 설명하는 OC입니다. '
        'O → OC 관계의 5형식입니다.',
  ),
];

final b06PracticeBankWithPrep = <GrammarPracticeItem>[
  gCompose(
    'b06-c16',
    '그들은 어제 나를 행복하게 만들었다.',
    ['They', 'made', 'me', 'happy', 'yesterday'],
    '핵심은 They–made–me–happy입니다. '
        'me(O) → happy(OC) 설명 관계입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c17',
    '우리는 학교에서 그를 Tom이라고 불렀다.',
    ['We', 'called', 'him', 'Tom', 'at', 'school'],
    '핵심은 We–called–him–Tom입니다. '
        'him(O) = Tom(OC) 이름 설명 관계입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c18',
    '그녀는 하루 종일 방을 깨끗하게 유지했다.',
    ['She', 'kept', 'the', 'room', 'clean', 'all', 'day'],
    '핵심은 She–kept–the room–clean입니다. '
        'the room(O) → clean(OC) 상태 설명입니다. '
        'all day는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c19',
    '그 소식은 아침에 나를 행복하게 만들었다.',
    ['The', 'news', 'made', 'me', 'happy', 'in', 'the', 'morning'],
    '핵심은 The news–made–me–happy입니다. '
        'me(O) → happy(OC)입니다. '
        'in the morning은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c20',
    '그는 집에서 창문을 열린 채로 두었다.',
    ['He', 'left', 'the', 'window', 'open', 'at', 'home'],
    '핵심은 He–left–the window–open입니다. '
        'the window(O) → open(OC)입니다. '
        'at home은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c21',
    '그들은 방과 후에 그 개의 이름을 Coco라고 지었다.',
    ['They', 'named', 'the', 'dog', 'Coco', 'after', 'class'],
    '핵심은 They–named–the dog–Coco입니다. '
        'the dog(O) = Coco(OC)입니다. '
        'after class는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c22',
    '나는 어제 그 책이 흥미롭다고 느꼈다.',
    ['I', 'found', 'the', 'book', 'interesting', 'yesterday'],
    '핵심은 I–found–the book–interesting입니다. '
        'the book(O) → interesting(OC)입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c23',
    '그녀는 하루 종일 문을 열어 둔다.',
    ['She', 'keeps', 'the', 'door', 'open', 'all', 'day'],
    '핵심은 She–keeps–the door–open입니다. '
        'the door(O) → open(OC)입니다. '
        'all day는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c24',
    '우리는 집에서 그를 Tom이라고 부른다.',
    ['We', 'call', 'him', 'Tom', 'at', 'home'],
    '핵심은 We–call–him–Tom입니다. '
        'him(O) = Tom(OC)입니다. '
        'at home은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c25',
    '그들은 학교에서 Mina를 회장으로 선출했다.',
    ['They', 'elected', 'Mina', 'president', 'at', 'school'],
    '핵심은 They–elected–Mina–president입니다. '
        'Mina(O) = president(OC)입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c26',
    '그 음악은 아침에 나를 편안하게 만든다.',
    ['The', 'music', 'makes', 'me', 'relaxed', 'in', 'the', 'morning'],
    '핵심은 The music–makes–me–relaxed입니다. '
        'me(O) → relaxed(OC)입니다. '
        'in the morning은 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c27',
    '그녀는 집에서 방을 깨끗하게 유지했다.',
    ['She', 'kept', 'the', 'room', 'clean', 'at', 'home'],
    '핵심은 She–kept–the room–clean입니다. '
        'the room(O) → clean(OC)입니다. '
        'at home은 장소를 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c28',
    '우리는 어제 그 아기를 Mina라고 불렀다.',
    ['We', 'called', 'the', 'baby', 'Mina', 'yesterday'],
    '핵심은 We–called–the baby–Mina입니다. '
        'the baby(O) = Mina(OC)입니다. '
        'yesterday는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c29',
    '그는 방과 후에 문을 열린 채로 두었다.',
    ['He', 'left', 'the', 'door', 'open', 'after', 'class'],
    '핵심은 He–left–the door–open입니다. '
        'the door(O) → open(OC)입니다. '
        'after class는 시간을 더하는 수식어구입니다.',
  ),
  gCompose(
    'b06-c30',
    '그들은 학교에서 그를 주장으로 만들었다.',
    ['They', 'made', 'him', 'captain', 'at', 'school'],
    '핵심은 They–made–him–captain입니다. '
        'him(O) = captain(OC)입니다. '
        'at school은 장소를 더하는 수식어구입니다.',
  ),
];

final b06PracticeBank = <GrammarPracticeItem>[
  ...b06PracticeBankBare,
  ...b06PracticeBankWithPrep,
];

final b07PracticeBank = <GrammarPracticeItem>[
  gCompose(
    'b07-c1',
    '문이 열렸다.',
    ['The', 'door', 'opened'],
    '핵심은 The door–opened입니다. opened 뒤에 목적어가 없어 1형식입니다. open만 보고 형식을 정하지 않습니다.',
  ),
  gCompose(
    'b07-c2',
    '나는 문을 열었다.',
    ['I', 'opened', 'the', 'door'],
    '핵심은 I–opened–the door입니다. the door가 목적어라 3형식입니다. 같은 open이라도 구조가 다릅니다.',
  ),
  gCompose(
    'b07-c3',
    '그 아이가 자랐다.',
    ['The', 'child', 'grew'],
    '핵심은 The child–grew입니다. S + V만으로 완성되는 1형식입니다. grow는 “자라다”의 뜻입니다.',
  ),
  gCompose(
    'b07-c4',
    '그 아이는 키가 커졌다.',
    ['The', 'child', 'grew', 'tall'],
    '핵심은 The child–grew–tall입니다. tall이 주어를 설명하는 SC라 2형식입니다. grow는 “어떤 상태가 되어 가다”입니다.',
  ),
  gCompose(
    'b07-c5',
    '그녀는 케이크를 만들었다.',
    ['She', 'made', 'a', 'cake'],
    '핵심은 She–made–a cake입니다. a cake가 만든 대상(O)이라 3형식입니다.',
  ),
  gCompose(
    'b07-c6',
    '그녀는 나에게 케이크를 만들어 주었다.',
    ['She', 'made', 'me', 'a', 'cake'],
    '핵심은 She–made–me–a cake입니다. me = 누구에게, a cake = 무엇을 → 4형식입니다.',
  ),
  gCompose(
    'b07-c7',
    '그 소식은 나를 행복하게 만들었다.',
    ['The', 'news', 'made', 'me', 'happy'],
    '핵심은 The news–made–me–happy입니다. me → happy 설명 관계라 5형식입니다.',
  ),
  gCompose(
    'b07-c8',
    '나는 Tom에게 전화했다.',
    ['I', 'called', 'Tom'],
    '핵심은 I–called–Tom입니다. Tom이 동사의 대상이라 3형식입니다. call은 “전화하다”입니다.',
  ),
  gCompose(
    'b07-c9',
    '우리는 그를 Tom이라고 불렀다.',
    ['We', 'called', 'him', 'Tom'],
    '핵심은 We–called–him–Tom입니다. him = Tom 설명 관계라 5형식입니다. call은 “~라고 부르다”입니다.',
  ),
  gCompose(
    'b07-c10',
    '그녀는 문을 열린 채로 두었다.',
    ['She', 'left', 'the', 'door', 'open'],
    '핵심은 She–left–the door–open입니다. the door → open이라 5형식입니다. leave는 “~을 어떤 상태로 두다”입니다.',
  ),
  gCompose(
    'b07-c11',
    '기차가 떠났다.',
    ['The', 'train', 'left'],
    '핵심은 The train–left입니다. S + V만으로 완성되는 1형식입니다. leave는 “떠나다”입니다.',
  ),
  gCompose(
    'b07-c12',
    '그녀는 방을 떠났다.',
    ['She', 'left', 'the', 'room'],
    '핵심은 She–left–the room입니다. the room이 목적어라 3형식입니다. leave는 “~을 떠나다”입니다.',
  ),
  gCompose(
    'b07-c13',
    '모든 점수가 중요하다.',
    ['Every', 'point', 'counts'],
    '핵심은 Every point–counts입니다. 뒤에 목적어·보어가 없어 1형식입니다. count는 “중요하다”입니다.',
  ),
  gCompose(
    'b07-c14',
    '그녀는 책의 수를 셌다.',
    ['She', 'counted', 'the', 'books'],
    '핵심은 She–counted–the books입니다. the books가 목적어라 3형식입니다. count는 “세다”입니다.',
  ),
  gCompose(
    'b07-c15',
    '나는 내가 운이 좋다고 여긴다.',
    ['I', 'count', 'myself', 'lucky'],
    '핵심은 I–count–myself–lucky입니다. myself → lucky라 5형식입니다. count는 “~라고 여기다”입니다.',
  ),
  gCompose(
    'b07-c16',
    '바퀴가 돌았다.',
    ['The', 'wheel', 'turned'],
    '핵심은 The wheel–turned입니다. S + V 1형식입니다. turn은 “돌다”입니다.',
  ),
  gCompose(
    'b07-c17',
    '나뭇잎이 빨갛게 변했다.',
    ['The', 'leaves', 'turned', 'red'],
    '핵심은 The leaves–turned–red입니다. red가 주어를 설명하는 SC라 2형식입니다. turn은 “~한 상태로 변하다”입니다.',
  ),
  gCompose(
    'b07-c18',
    '그녀는 손잡이를 돌렸다.',
    ['She', 'turned', 'the', 'handle'],
    '핵심은 She–turned–the handle입니다. the handle이 목적어라 3형식입니다. turn은 “~을 돌리다”입니다.',
  ),
  gCompose(
    'b07-c19',
    '그는 화가 났다.',
    ['He', 'got', 'angry'],
    '핵심은 He–got–angry입니다. angry가 주어를 설명하는 SC라 2형식입니다. get은 “~한 상태가 되다”입니다.',
  ),
  gCompose(
    'b07-c20',
    '그는 선물을 받았다.',
    ['He', 'got', 'a', 'gift'],
    '핵심은 He–got–a gift입니다. a gift가 목적어라 3형식입니다. get은 “~을 얻다·받다”입니다.',
  ),
  gCompose(
    'b07-c21',
    '그는 나에게 표를 구해 주었다.',
    ['He', 'got', 'me', 'a', 'ticket'],
    '핵심은 He–got–me–a ticket입니다. 누구에게 me / 무엇을 a ticket → 4형식입니다.',
  ),
  gCompose(
    'b07-c22',
    '그는 방을 준비된 상태로 만들었다.',
    ['He', 'got', 'the', 'room', 'ready'],
    '핵심은 He–got–the room–ready입니다. the room → ready라 5형식입니다.',
  ),
  gCompose(
    'b07-c23',
    '그는 매일 아침 달린다.',
    ['He', 'runs', 'every', 'morning'],
    '핵심은 He–runs입니다. every morning은 시간 수식어구입니다. run은 “달리다” 1형식입니다.',
  ),
  gCompose(
    'b07-c24',
    '그녀는 회사를 운영한다.',
    ['She', 'runs', 'a', 'company'],
    '핵심은 She–runs–a company입니다. a company가 목적어라 3형식입니다. run은 “운영하다”입니다.',
  ),
  gCompose(
    'b07-c25',
    '나는 피곤하게 느낀다.',
    ['I', 'feel', 'tired'],
    '핵심은 I–feel–tired입니다. tired가 주어를 설명하는 SC라 2형식입니다.',
  ),
  gCompose(
    'b07-c26',
    '나는 벽을 만져 보았다.',
    ['I', 'felt', 'the', 'wall'],
    '핵심은 I–felt–the wall입니다. the wall이 목적어라 3형식입니다. feel은 “만져 보다”입니다.',
  ),
  gCompose(
    'b07-c27',
    '수프에서 좋은 냄새가 난다.',
    ['The', 'soup', 'smells', 'good'],
    '핵심은 The soup–smells–good입니다. good이 주어를 설명하는 SC라 2형식입니다.',
  ),
  gCompose(
    'b07-c28',
    '그녀는 꽃의 냄새를 맡았다.',
    ['She', 'smelled', 'the', 'flower'],
    '핵심은 She–smelled–the flower입니다. the flower가 목적어라 3형식입니다.',
  ),
  gCompose(
    'b07-c29',
    '그는 편지를 썼다.',
    ['He', 'wrote', 'a', 'letter'],
    '핵심은 He–wrote–a letter입니다. a letter가 목적어라 3형식입니다. write는 “무엇을 쓰다”입니다.',
  ),
  gCompose(
    'b07-c30',
    '그는 나에게 편지를 써 주었다.',
    ['He', 'wrote', 'me', 'a', 'letter'],
    '핵심은 He–wrote–me–a letter입니다. 누구에게 me / 무엇을 a letter → 4형식입니다.',
  ),
];
