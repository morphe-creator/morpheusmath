// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'generate_emotion_adjectives_json.dart';

/// 중등 감정 단어장 JSON 생성 — 감정동사 + 감정형용사
void main() {
  final verbGroups = _emotionVerbGroups;
  final adjGroups = buildEmotionAdjectiveGroups();

  Map<String, dynamic> theme({
    required String id,
    required String nameKo,
    required String nameEn,
    required String pos,
    required List<Map<String, dynamic>> groups,
  }) {
    final words = groups
        .map(
          (g) => {
            'en': g['essential']['en'],
            'ko': g['essential']['ko'],
            'pos': pos,
            'example_en': g['mainExample'],
            'example_ko': g['example_ko'],
          },
        )
        .toList();
    return {
      'id': id,
      'grade': 'middle',
      'name_ko': nameKo,
      'name_en': nameEn,
      'quiz_type': 'cloze_handwriting',
      'words': words,
      'groups': groups,
    };
  }

  final json = {
    'description': '중등 감정 어휘 — 예문 빈칸·필기 입력 (유의어/반의어 확장)',
    'themes': [
      theme(
        id: 'middle_emotion_verbs',
        nameKo: '감정동사',
        nameEn: 'Emotion Verbs',
        pos: 'verb',
        groups: verbGroups,
      ),
      theme(
        id: 'middle_emotion_adjectives',
        nameKo: '감정형용사',
        nameEn: 'Emotion Adjectives',
        pos: 'adjective',
        groups: adjGroups,
      ),
    ],
  };

  final path = 'assets/words/middle_words.json';
  File(path).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(json),
  );
  print(
    'Wrote ${verbGroups.length} verbs + ${adjGroups.length} adjectives to $path',
  );
}

/// 각 항목: essential, synonyms[], antonyms[], mainExample, example_ko, cloze{}
final _emotionVerbGroups = <Map<String, dynamic>>[
  _g(
    'interest', '흥미를 끌다, 관심을 가지게 하다',
    syns: [('attract', '끌다'), ('fascinate', '매료시키다'), ('excite', '신나게 하다')],
    ants: [('bore', '지루하게 하다'), ('tire', '지치게 하다')],
    ex: 'Space travel interests many students.',
    exampleKo: '우주여행은 많은 학생들의 흥미를 끈다.',
    blank: 'interests',
    third: 'interests', past: 'interested',
  ),
  _g(
    'shame', '부끄럽게 하다, 망신시키다',
    syns: [('embarrass', '당황하게 하다'), ('humiliate', '굴욕감을 주다'), ('disgrace', '체면을 깎다')],
    ants: [('honor', '명예롭게 하다'), ('praise', '칭찬하다')],
    ex: 'My sudden mistake shamed me in front of my friends.',
    exampleKo: '나의 갑작스러운 실수는 친구들 앞에서 나를 부끄럽게 했다.',
    blank: 'shamed', tense: 'past', past: 'shamed',
  ),
  _g(
    'frighten', '겁먹게 하다, 놀라게 하다',
    syns: [('scare', '무섭게 하다'), ('terrify', '겁에 질리게 하다'), ('alarm', '불안하게 하다')],
    ants: [('calm', '진정시키다'), ('comfort', '위로하다'), ('soothe', '달래다')],
    ex: 'The sudden lightning frightened the children.',
    exampleKo: '갑작스러운 번개가 아이들을 겁먹게 했다.',
    blank: 'frightened', tense: 'past', past: 'frightened',
  ),
  _g(
    'shock', '충격을 주다, 깜짝 놀라게 하다',
    syns: [('surprise', '놀라게 하다'), ('startle', '깜짝 놀라게 하다'), ('stun', '큰 충격을 주다')],
    ants: [('expect', '예상하다'), ('comfort', '안심시키다')],
    ex: 'The bad news shocked the whole country.',
    exampleKo: '그 나쁜 소식은 온 나라에 충격을 주었다.',
    blank: 'shocked', tense: 'past', past: 'shocked',
  ),
  _g(
    'comfort', '위로하다, 편안하게 하다',
    syns: [('soothe', '진정시키다'), ('calm', '차분하게 하다'), ('reassure', '안심시키다')],
    ants: [('worry', '걱정시키다'), ('annoy', '짜증나게 하다'), ('upset', '속상하게 하다')],
    ex: 'The warm tea comforted my cold body.',
    exampleKo: '따뜻한 차가 추위에 떨던 내 몸을 편안하게 해 주었다.',
    blank: 'comforted', tense: 'past', past: 'comforted',
  ),
  _g(
    'regret', '후회하다, 아쉬워하다',
    // lament = 한탄하다 (단순 '후회하다'는 regret/rue). grieve 쪽과 중복 금지.
    syns: [
      ('repent', '뉘우치다'),
      ('rue', '후회하다'),
      ('lament', '한탄하다'),
    ],
    ants: [('celebrate', '축하하다'), ('welcome', '반가워하다')],
    ex: 'I deeply regret my harsh words to her.',
    exampleKo: '나는 그녀에게 심한 말을 한 것을 깊이 후회한다.',
    blank: 'regret',
    person: 'first',
    number: 'singular',
    third: 'regrets',
    past: 'regretted',
  ),
  _g(
    'fascinate', '매료시키다, 마음을 빼앗다',
    syns: [('attract', '끌다'), ('interest', '흥미를 끌다'), ('charm', '매력으로 사로잡다')],
    ants: [('bore', '지루하게 하다'), ('disgust', '혐오감을 주다')],
    ex: 'The beautiful night view of Seoul fascinated the tourists.',
    exampleKo: '서울의 아름다운 야경은 관광객들을 매료시켰다.',
    blank: 'fascinated', tense: 'past', past: 'fascinated',
  ),
  _g(
    'disgust', '혐오감을 주다, 역겹게 하다',
    // revolt = 역겹게 하다(타동사). '반란을 일으키다' 뜻과 혼동 주의.
    // The smell revolted/sickened/repelled everyone — 모두 성립.
    syns: [
      ('sicken', '메스껍게 하다, 불쾌하게 하다'),
      ('revolt', '역겹게 하다'),
      ('repel', '거부감을 일으키다'),
    ],
    ants: [('please', '기쁘게 하다'), ('attract', '끌다'), ('delight', '기쁘게 하다')],
    ex: 'The terrible smell from the trash disgusted everyone.',
    exampleKo: '쓰레기에서 나는 끔찍한 냄새가 모두를 역겹게 했다.',
    blank: 'disgusted',
    tense: 'past',
    past: 'disgusted',
    third: 'disgusts',
  ),
  _g(
    'grieve', '비통해하다, 슬프게 하다',
    // lament은 regret 그룹 전용 (이 예문 자리에 넣으면 *lamented him 비문)
    syns: [
      ('sadden', '슬프게 하다'),
      ('distress', '괴롭히다'),
      ('pain', '마음 아프게 하다'),
    ],
    ants: [('rejoice', '기뻐하다'), ('delight', '기쁘게 하다'), ('cheer', '기운을 북돋우다')],
    ex: 'The loss of his pet dog grieved him deeply.',
    exampleKo: '그의 반려견을 잃은 일은 그를 깊이 슬프게 했다.',
    blank: 'grieved',
    tense: 'past',
    past: 'grieved',
  ),
  _g(
    'hate', '미워하다, 싫어하다',
    syns: [('dislike', '싫어하다'), ('detest', '혐오하다'), ('loathe', '몹시 싫어하다')],
    ants: [('love', '사랑하다'), ('like', '좋아하다'), ('admire', '존경하다')],
    ex: 'I hate waking up early on Sundays.',
    exampleKo: '나는 일요일에 일찍 일어나는 것을 싫어한다.',
    blank: 'hate', person: 'first', number: 'singular',
  ),
  _g(
    'amuse', '즐겁게 하다, 재미있게 하다',
    syns: [('entertain', '즐겁게 하다'), ('delight', '기쁘게 하다'), ('please', '기쁘게 하다')],
    ants: [('bore', '지루하게 하다'), ('annoy', '짜증나게 하다')],
    ex: 'The funny clown amused the children.',
    exampleKo: '재미있는 광대가 아이들을 즐겁게 했다.',
    blank: 'amused', tense: 'past', past: 'amused',
  ),
  _g(
    'annoy', '짜증나게 하다, 성가시게 하다',
    syns: [('bother', '귀찮게 하다'), ('irritate', '짜증나게 하다'), ('upset', '속상하게 하다')],
    ants: [('please', '기쁘게 하다'), ('satisfy', '만족시키다'), ('comfort', '위로하다')],
    ex: 'The loud noise annoyed everyone.',
    exampleKo: '시끄러운 소음이 모두를 짜증 나게 했다.',
    blank: 'annoyed', tense: 'past', past: 'annoyed',
  ),
  _g(
    'surprise', '놀라게 하다',
    syns: [('astonish', '깜짝 놀라게 하다'), ('amaze', '매우 놀라게 하다'), ('shock', '충격을 주다')],
    ants: [('expect', '예상하다')],
    ex: 'The birthday party surprised my sister.',
    exampleKo: '생일 파티가 내 여동생을 놀라게 했다.',
    blank: 'surprised', tense: 'past', past: 'surprised',
  ),
  _g(
    'amaze', '매우 놀라게 하다, 감탄하게 하다',
    syns: [('astonish', '깜짝 놀라게 하다'), ('surprise', '놀라게 하다'), ('impress', '감명을 주다')],
    ants: [('disappoint', '실망시키다'), ('bore', '지루하게 하다')],
    ex: 'The magician amazed the audience.',
    exampleKo: '그 마술사는 관객들을 매우 놀라게 했다.',
    blank: 'amazed', tense: 'past', past: 'amazed',
  ),
  _g(
    'astonish', '깜짝 놀라게 하다',
    syns: [('amaze', '매우 놀라게 하다'), ('surprise', '놀라게 하다'), ('shock', '충격을 주다')],
    ants: [('expect', '예상하다'), ('calm', '진정시키다')],
    ex: 'His excellent performance astonished everyone.',
    exampleKo: '그의 뛰어난 공연은 모두를 깜짝 놀라게 했다.',
    blank: 'astonished', tense: 'past', past: 'astonished',
  ),
  _g(
    'disappoint', '실망시키다',
    syns: [('discourage', '낙담시키다'), ('upset', '속상하게 하다')],
    ants: [('satisfy', '만족시키다'), ('please', '기쁘게 하다'), ('delight', '기쁘게 하다')],
    ex: 'The movie disappointed many fans.',
    exampleKo: '그 영화는 많은 팬들을 실망시켰다.',
    blank: 'disappointed', tense: 'past', past: 'disappointed',
  ),
  _g(
    'satisfy', '만족시키다',
    syns: [('please', '기쁘게 하다'), ('fulfill', '충족시키다'), ('content', '만족시키다')],
    ants: [('disappoint', '실망시키다'), ('frustrate', '좌절시키다')],
    ex: 'The result satisfied our teacher.',
    exampleKo: '그 결과는 우리 선생님을 만족시켰다.',
    blank: 'satisfied', tense: 'past', past: 'satisfied',
  ),
  _g(
    'upset', '속상하게 하다, 마음을 상하게 하다',
    syns: [('sadden', '슬프게 하다'), ('annoy', '짜증나게 하다'), ('distress', '괴롭히다')],
    ants: [('comfort', '위로하다'), ('cheer', '기운을 북돋우다'), ('encourage', '격려하다')],
    ex: 'His rude words upset me.',
    exampleKo: '그의 무례한 말이 나를 속상하게 했다.',
    blank: 'upset', tense: 'past', past: 'upset',
  ),
  _g(
    'encourage', '용기를 주다, 격려하다',
    syns: [('inspire', '격려하다'), ('support', '지지하다'), ('cheer', '응원하다')],
    ants: [('discourage', '낙담시키다'), ('disappoint', '실망시키다')],
    ex: 'My parents always encourage me.',
    exampleKo: '부모님은 항상 나를 격려해 주신다.',
    blank: 'encourage', person: 'third', number: 'plural',
  ),
  _g(
    'discourage', '낙담시키다, 의욕을 꺾다',
    syns: [('disappoint', '실망시키다'), ('depress', '의기소침하게 하다')],
    ants: [('encourage', '격려하다'), ('inspire', '고무하다'), ('motivate', '동기를 부여하다')],
    ex: 'The failure discouraged him.',
    exampleKo: '그 실패는 그를 낙담하게 했다.',
    blank: 'discouraged', tense: 'past', past: 'discouraged',
  ),
  _g(
    'worry', '걱정시키다',
    syns: [('concern', '걱정시키다'), ('trouble', '괴롭히다'), ('upset', '속상하게 하다')],
    ants: [('reassure', '안심시키다'), ('comfort', '위로하다'), ('calm', '진정시키다')],
    ex: 'The test results worried my parents.',
    exampleKo: '시험 결과가 부모님을 걱정시켰다.',
    blank: 'worried', tense: 'past', past: 'worried',
  ),
  _g(
    'please', '기쁘게 하다',
    syns: [('satisfy', '만족시키다'), ('delight', '기쁘게 하다'), ('amuse', '즐겁게 하다')],
    ants: [('annoy', '짜증나게 하다'), ('disappoint', '실망시키다'), ('upset', '속상하게 하다')],
    ex: 'The gift pleased my little brother.',
    exampleKo: '그 선물이 내 남동생을 기쁘게 했다.',
    blank: 'pleased', tense: 'past', past: 'pleased',
  ),
  _g(
    'delight', '기쁘게 하다',
    syns: [('please', '기쁘게 하다'), ('satisfy', '만족시키다'), ('amuse', '즐겁게 하다')],
    ants: [('disappoint', '실망시키다'), ('upset', '속상하게 하다'), ('sadden', '슬프게 하다')],
    ex: 'The good news delighted everyone.',
    exampleKo: '그 좋은 소식은 모두를 기쁘게 했다.',
    blank: 'delighted', tense: 'past', past: 'delighted',
  ),
  _g(
    'excite', '신나게 하다, 흥분시키다',
    syns: [('thrill', '신나게 하다'), ('interest', '흥미를 끌다'), ('stimulate', '자극하다')],
    ants: [('bore', '지루하게 하다'), ('calm', '진정시키다'), ('tire', '지치게 하다')],
    ex: 'The school trip excited the students.',
    exampleKo: '수학여행이 학생들을 신나게 했다.',
    blank: 'excited', tense: 'past', past: 'excited',
  ),
  _g(
    'tire', '지치게 하다',
    syns: [('exhaust', '기진맥진하게 하다'), ('fatigue', '피곤하게 하다')],
    ants: [('refresh', '상쾌하게 하다'), ('energize', '활력을 주다'), ('excite', '신나게 하다')],
    ex: 'The long walk tired the children.',
    exampleKo: '긴 산책이 아이들을 지치게 했다.',
    blank: 'tired', tense: 'past', past: 'tired',
  ),
  _g(
    'bore', '지루하게 하다',
    syns: [('tire', '지치게 하다'), ('dull', '따분하게 하다'), ('weary', '지루하게 하다')],
    ants: [('interest', '흥미를 끌다'), ('amuse', '즐겁게 하다'), ('excite', '신나게 하다')],
    ex: 'The long speech bored the students.',
    exampleKo: '긴 연설이 학생들을 지루하게 했다.',
    blank: 'bored', tense: 'past', past: 'bored',
  ),
];

String _regularPast(String base) {
  final b = base.toLowerCase();
  if (b.endsWith('e')) return '${b}d';
  if (b.endsWith('y') && b.length > 1 && !_isVowel(b[b.length - 2])) {
    return '${b.substring(0, b.length - 1)}ied';
  }
  return '${b}ed';
}

String _presentParticiple(String base) {
  final b = base.toLowerCase();
  if (b.endsWith('ie')) {
    return '${b.substring(0, b.length - 2)}ying';
  }
  if (b.endsWith('e') && !b.endsWith('ee') && !b.endsWith('ye')) {
    return '${b.substring(0, b.length - 1)}ing';
  }
  // regret → regretting, commit → committing (짧은 모음 + 단자음)
  if (b.length >= 3 &&
      !_isVowel(b[b.length - 1]) &&
      _isVowel(b[b.length - 2]) &&
      !_isVowel(b[b.length - 3]) &&
      !b.endsWith('w') &&
      !b.endsWith('x') &&
      !b.endsWith('y')) {
    return '$b${b[b.length - 1]}ing';
  }
  return '${b}ing';
}

bool _isVowel(String c) => 'aeiou'.contains(c);

Map<String, dynamic> _g(
  String en,
  String ko, {
  required List<(String, String)> syns,
  required List<(String, String)> ants,
  required String ex,
  required String exampleKo,
  required String blank,
  String tense = 'present',
  String person = 'third',
  String number = 'singular',
  String? third,
  String? past,
}) {
  final base = en;
  final clozeSentence = ex.replaceAll(RegExp('\\b$blank\\b'), '_____');
  return {
    'essential': {'en': en, 'ko': ko},
    'synonyms': [
      for (final s in syns) {'en': s.$1, 'ko': s.$2},
    ],
    'antonyms': [
      for (final a in ants) {'en': a.$1, 'ko': a.$2},
    ],
    'mainExample': ex,
    'example_ko': exampleKo,
    'difference': '',
    'cloze': {
      'sentence': clozeSentence.contains('_____') ? clozeSentence : '$clozeSentence _____',
      'blank_form': blank,
      'example_ko': exampleKo,
      'agreement': {
        'word_class': 'verb',
        'usage': 'finite',
        'tense': tense,
        'person': person,
        'number': number,
      },
      'verb_forms': {
        'base': base,
        if (third != null) 'third_singular': third,
        if (past != null) 'past': past,
        'present_participle': _presentParticiple(base),
        'past_participle': past ?? _regularPast(base),
      },
    },
  };
}