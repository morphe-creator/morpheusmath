// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 dis- 접두어 단어장 JSON 생성 — re-/un- 와 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': _posFor(ess['en'] as String),
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 dis- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'dis-',
      'meaning_ko': '아니다, 부정, 반대 / 떨어짐, 벗김, 해체',
      'note_ko':
          "dis-는 'not'으로 부정·반대를 나타내거나, "
          'cover→discover처럼 덮인 것을 벗기거나, connect→disconnect처럼 연결을 끊는 뜻이 됩니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_dis',
        'grade': 'middle',
        'name_ko': 'dis- 접두어',
        'name_en': 'Prefix dis-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_dis_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} dis- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'disagree',
  'disappear',
  'dislike',
  'disappoint',
  'discover',
  'discuss',
  'discount',
  'dismiss',
  'disconnect',
  'discourage',
  'disobey',
  'disapprove',
  'displace',
  'disorganize',
};

const _nouns = {'disorder', 'disadvantage', 'discomfort'};

Map<String, dynamic> _attachCloze(Map<String, dynamic> g) {
  final ess = (g['essential'] as Map).cast<String, dynamic>();
  final en = ess['en'] as String;
  final ex = g['mainExample'] as String;
  final cfg = _clozeFor[en]!;
  final blank = cfg.blank;
  final sentence = ex.replaceAll(RegExp('\\b$blank\\b'), '_____');
  return {
    ...g,
    'difference': '',
    'cloze': {
      'sentence': sentence.contains('_____') ? sentence : '$sentence _____',
      'blank_form': blank,
      'example_ko': g['example_ko'],
      'agreement': cfg.agreement,
      'verb_forms': {'base': en, ...cfg.extraForms},
    },
  };
}

class _ClozeCfg {
  const _ClozeCfg({
    required this.blank,
    required this.agreement,
    this.extraForms = const {},
  });

  final String blank;
  final Map<String, dynamic> agreement;
  final Map<String, String> extraForms;
}

Map<String, dynamic> _g(
  String en,
  String ko, {
  required String structureKo,
  required List<Map<String, String>> parts,
  required List<(String, String)> syns,
  required List<(String, String)> ants,
  required String ex,
  required String exampleKo,
}) {
  return {
    'essential': {'en': en, 'ko': ko},
    'morpheme': {
      'structure_ko': structureKo,
      'parts': parts,
    },
    'mainExample': ex,
    'example_ko': exampleKo,
    'synonyms': [for (final s in syns) {'en': s.$1, 'ko': s.$2}],
    'antonyms': [for (final a in ants) {'en': a.$1, 'ko': a.$2}],
  };
}

final _groups = <Map<String, dynamic>>[
  _g(
    'disagree',
    '동의하지 않다, 의견이 다르다',
    structureKo: 'dis(부정) + agree(동의하다) = 동의하지 않다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정, 아니다'},
      {'form': 'agree', 'role': 'root', 'meaning_ko': '동의하다'},
    ],
    syns: [('differ', '의견이 다르다'), ('object', '반대하다'), ('dispute', '논쟁하다')],
    ants: [('agree', '동의하다'), ('accept', '받아들이다'), ('approve', '찬성하다')],
    ex: 'My friends and I disagree about the best movie of the year.',
    exampleKo: '나는 친구들과 올해 최고의 영화에 대해 의견이 다르다.',
  ),
  _g(
    'dishonest',
    '부정직한, 정직하지 않은',
    structureKo: 'dis(부정) + honest(정직한) = 정직하지 않은 = 부정직한',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'honest', 'role': 'root', 'meaning_ko': '정직한'},
    ],
    syns: [('deceitful', '속이는'), ('lying', '거짓말하는'), ('corrupt', '부패한')],
    ants: [('honest', '정직한'), ('truthful', '진실한'), ('sincere', '성실한')],
    ex: 'The dishonest student copied answers during the test.',
    exampleKo: '그 부정직한 학생은 시험 중에 답을 베꼈다.',
  ),
  _g(
    'disappear',
    '사라지다',
    structureKo: 'dis(없어짐) + appear(나타나다) = 나타나지 않게 되다 = 사라지다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '없어짐, 반대'},
      {'form': 'appear', 'role': 'root', 'meaning_ko': '나타나다'},
    ],
    syns: [('vanish', '사라지다'), ('fade', '사라지다'), ('go away', '없어지다')],
    ants: [('appear', '나타나다'), ('emerge', '나타나다'), ('arrive', '도착하다')],
    ex: 'The rabbit disappeared behind the bushes.',
    exampleKo: '그 토끼는 덤불 뒤로 사라졌다.',
  ),
  _g(
    'dislike',
    '싫어하다, 미워하다',
    structureKo: 'dis(부정) + like(좋아하다) = 좋아하지 않다 = 싫어하다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'like', 'role': 'root', 'meaning_ko': '좋아하다'},
    ],
    syns: [('hate', '미워하다'), ('detest', '혐오하다'), ('mind', '꺼리다')],
    ants: [('like', '좋아하다'), ('love', '사랑하다'), ('enjoy', '즐기다')],
    ex: 'Many students dislike getting up early on Mondays.',
    exampleKo: '많은 학생들은 월요일에 일찍 일어나는 것을 싫어한다.',
  ),
  _g(
    'disappoint',
    '실망시키다',
    structureKo: 'dis(부정) + appoint(정하다, 기대하게 하다) = 기대를 저버리다 = 실망시키다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'appoint', 'role': 'root', 'meaning_ko': '정하다, 기대하게 하다'},
    ],
    syns: [('let down', '실망시키다'), ('discourage', '낙담시키다'), ('fail', '실패시키다')],
    ants: [('please', '기쁘게 하다'), ('satisfy', '만족시키다'), ('delight', '기쁘게 하다')],
    ex: 'The movie disappointed many fans.',
    exampleKo: '그 영화는 많은 팬들을 실망시켰다.',
  ),
  _g(
    'discover',
    '발견하다',
    structureKo: 'dis(벗김) + cover(덮다) = 덮인 것을 벗겨 내다 = 발견하다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '벗김, 드러냄'},
      {'form': 'cover', 'role': 'root', 'meaning_ko': '덮다'},
    ],
    syns: [('find', '찾다'), ('uncover', '발견하다'), ('detect', '발견하다')],
    ants: [('hide', '숨기다'), ('lose', '잃다'), ('conceal', '감추다')],
    ex: 'Scientists discovered a new planet last year.',
    exampleKo: '과학자들은 작년에 새로운 행성을 발견했다.',
  ),
  _g(
    'discuss',
    '토론하다, 논의하다',
    structureKo: 'dis(따로, 나누어) + cuss(이야기하다) = 나누어 이야기하다 = 토론하다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '따로, 나누어'},
      {'form': 'cuss', 'role': 'root', 'meaning_ko': '이야기하다'},
    ],
    syns: [('talk about', '이야기하다'), ('debate', '토론하다'), ('review', '검토하다')],
    ants: [('ignore', '무시하다'), ('avoid', '피하다'), ('skip', '건너뛰다')],
    ex: 'We will discuss the project after lunch.',
    exampleKo: '우리는 점심 후에 그 프로젝트를 논의할 것이다.',
  ),
  _g(
    'discount',
    '할인하다, 깎다',
    structureKo: 'dis(빼다) + count(세다, 가치를 매기다) = 가격을 깎다 = 할인하다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '빼다, 깎다'},
      {'form': 'count', 'role': 'root', 'meaning_ko': '세다, 계산하다'},
    ],
    syns: [('reduce', '줄이다'), ('mark down', '값을 깎다'), ('lower', '낮추다')],
    ants: [('raise', '올리다'), ('increase', '늘리다'), ('charge', '청구하다')],
    ex: 'The store discounted winter coats by thirty percent.',
    exampleKo: '그 가게는 겨울 코트를 30퍼센트 할인했다.',
  ),
  _g(
    'dismiss',
    '묵살하다, 해고하다, 떠나보내다',
    structureKo: 'dis(떠나보냄) + miss(보내다) = 보내 버리다 = 해고하다, 묵살하다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '떠나보냄'},
      {'form': 'miss', 'role': 'root', 'meaning_ko': '보내다'},
    ],
    syns: [('fire', '해고하다'), ('reject', '거절하다'), ('ignore', '무시하다')],
    ants: [('hire', '고용하다'), ('accept', '받아들이다'), ('welcome', '환영하다')],
    ex: 'The coach dismissed the team early after practice.',
    exampleKo: '코치는 연습 후에 팀을 일찍 해산시켰다.',
  ),
  _g(
    'disorder',
    '무질서, 혼란',
    structureKo: 'dis(부정) + order(질서) = 질서가 없음 = 무질서, 혼란',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'order', 'role': 'root', 'meaning_ko': '질서'},
    ],
    syns: [('chaos', '혼란'), ('mess', '어질러짐'), ('confusion', '혼란')],
    ants: [('order', '질서'), ('arrangement', '정리'), ('organization', '조직')],
    ex: 'The classroom was in disorder after the break.',
    exampleKo: '쉬는 시간 후에 교실은 무질서했다.',
  ),
  _g(
    'disconnect',
    '연결을 끊다',
    structureKo: 'dis(끊음) + connect(연결하다) = 연결을 끊다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '끊음, 반대'},
      {'form': 'connect', 'role': 'root', 'meaning_ko': '연결하다'},
    ],
    syns: [('unplug', '플러그를 뽑다'), ('separate', '분리하다'), ('cut off', '끊다')],
    ants: [('connect', '연결하다'), ('link', '연결하다'), ('attach', '붙이다')],
    ex: 'Please disconnect the charger when the battery is full.',
    exampleKo: '배터리가 가득 차면 충전기를 분리해 주세요.',
  ),
  _g(
    'discourage',
    '낙담시키다, 의욕을 꺾다',
    structureKo: 'dis(부정) + courage(용기) = 용기를 빼다 = 낙담시키다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정, 빼다'},
      {'form': 'courage', 'role': 'root', 'meaning_ko': '용기'},
    ],
    syns: [('dishearten', '의기소침하게 하다'), ('deter', '단념시키다'), ('dissuade', '설득하여 그만두게 하다')],
    ants: [('encourage', '격려하다'), ('inspire', '고무하다'), ('motivate', '동기를 부여하다')],
    ex: 'One failure should not discourage you from trying again.',
    exampleKo: '한 번의 실패가 다시 도전하지 못하게 해서는 안 된다.',
  ),
  _g(
    'disobey',
    '복종하지 않다, 따르지 않다',
    structureKo: 'dis(부정) + obey(복종하다) = 복종하지 않다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'obey', 'role': 'root', 'meaning_ko': '복종하다'},
    ],
    syns: [('defy', '거역하다'), ('ignore', '무시하다'), ('break', '어기다')],
    ants: [('obey', '복종하다'), ('follow', '따르다'), ('comply', '준수하다')],
    ex: 'The puppy disobeyed and ran into the street.',
    exampleKo: '그 강아지는 말을 듣지 않고 거리로 뛰어들었다.',
  ),
  _g(
    'disapprove',
    '찬성하지 않다, 반대하다',
    structureKo: 'dis(부정) + approve(승인하다) = 승인하지 않다 = 반대하다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'approve', 'role': 'root', 'meaning_ko': '승인하다'},
    ],
    syns: [('oppose', '반대하다'), ('object', '반대하다'), ('reject', '거부하다')],
    ants: [('approve', '승인하다'), ('support', '지지하다'), ('accept', '받아들이다')],
    ex: 'My parents disapprove of staying up too late.',
    exampleKo: '부모님은 너무 늦게까지 깨어 있는 것을 좋지 않게 생각하신다.',
  ),
  _g(
    'disadvantage',
    '불리, 약점',
    structureKo: 'dis(부정) + advantage(이점) = 이점이 없음 = 불리, 약점',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'advantage', 'role': 'root', 'meaning_ko': '이점'},
    ],
    syns: [('drawback', '단점'), ('weakness', '약점'), ('handicap', '불리함')],
    ants: [('advantage', '이점'), ('benefit', '이익'), ('strength', '강점')],
    ex: 'Being short can be a disadvantage in basketball.',
    exampleKo: '키가 작은 것은 농구에서 불리할 수 있다.',
  ),
  _g(
    'discomfort',
    '불편함',
    structureKo: 'dis(부정) + comfort(편안함) = 편안하지 않음 = 불편함',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'comfort', 'role': 'root', 'meaning_ko': '편안함'},
    ],
    syns: [('pain', '통증'), ('unease', '불안'), ('soreness', '쑤심')],
    ants: [('comfort', '편안함'), ('ease', '편안'), ('relief', '안도')],
    ex: 'He felt some discomfort after eating too quickly.',
    exampleKo: '그는 너무 빨리 먹은 뒤 약간의 불편함을 느꼈다.',
  ),
  _g(
    'displace',
    '(자리를) 옮기다, 대체하다',
    structureKo: 'dis(떨어져) + place(놓다, 자리) = 자리에서 떠나게 하다 = 대체하다, 옮기다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '떨어져, 옮김'},
      {'form': 'place', 'role': 'root', 'meaning_ko': '놓다, 자리'},
    ],
    syns: [('replace', '대체하다'), ('remove', '제거하다'), ('shift', '옮기다')],
    ants: [('keep', '유지하다'), ('retain', '보유하다'), ('install', '설치하다')],
    ex: 'The flood displaced many families from their homes.',
    exampleKo: '홍수는 많은 가족들을 집에서 쫓아냈다.',
  ),
  _g(
    'disorganize',
    '체계를 무너뜨리다, 어지럽히다',
    structureKo: 'dis(부정) + organize(조직하다) = 조직을 무너뜨리다 = 어지럽히다',
    parts: [
      {'form': 'dis', 'role': 'prefix', 'meaning_ko': '부정, 해체'},
      {'form': 'organize', 'role': 'root', 'meaning_ko': '조직하다'},
    ],
    syns: [('mess up', '엉망으로 만들다'), ('upset', '뒤흔들다'), ('confuse', '혼란스럽게 하다')],
    ants: [('organize', '정리하다'), ('arrange', '배열하다'), ('order', '정돈하다')],
    ex: 'The sudden change disorganized our study plan.',
    exampleKo: '갑작스러운 변화가 우리 학습 계획을 어지럽혔다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'disagree': _ClozeCfg(
    blank: 'disagree',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'disagrees', 'past': 'disagreed'},
  ),
  'dishonest': _ClozeCfg(
    blank: 'dishonest',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dishonest'},
  ),
  'disappear': _ClozeCfg(
    blank: 'disappeared',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'disappears', 'past': 'disappeared'},
  ),
  'dislike': _ClozeCfg(
    blank: 'dislike',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'dislikes', 'past': 'disliked'},
  ),
  'disappoint': _ClozeCfg(
    blank: 'disappointed',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'disappoints', 'past': 'disappointed'},
  ),
  'discover': _ClozeCfg(
    blank: 'discovered',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'discovers', 'past': 'discovered'},
  ),
  'discuss': _ClozeCfg(
    blank: 'discuss',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'discusses', 'past': 'discussed'},
  ),
  'discount': _ClozeCfg(
    blank: 'discounted',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'discounts', 'past': 'discounted'},
  ),
  'dismiss': _ClozeCfg(
    blank: 'dismissed',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'dismisses', 'past': 'dismissed'},
  ),
  'disorder': _ClozeCfg(
    blank: 'disorder',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'disorder'},
  ),
  'disconnect': _ClozeCfg(
    blank: 'disconnect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'disconnects', 'past': 'disconnected'},
  ),
  'discourage': _ClozeCfg(
    blank: 'discourage',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'discourages', 'past': 'discouraged'},
  ),
  'disobey': _ClozeCfg(
    blank: 'disobeyed',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'disobeys', 'past': 'disobeyed'},
  ),
  'disapprove': _ClozeCfg(
    blank: 'disapprove',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'disapproves', 'past': 'disapproved'},
  ),
  'disadvantage': _ClozeCfg(
    blank: 'disadvantage',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'disadvantage'},
  ),
  'discomfort': _ClozeCfg(
    blank: 'discomfort',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'discomfort'},
  ),
  'displace': _ClozeCfg(
    blank: 'displaced',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'displaces', 'past': 'displaced'},
  ),
  'disorganize': _ClozeCfg(
    blank: 'disorganized',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'disorganizes', 'past': 'disorganized'},
  ),
};