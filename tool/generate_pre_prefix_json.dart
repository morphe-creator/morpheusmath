// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 pre- 접두어 단어장 JSON 생성 — re-/un-/dis- 와 동일 형식·정책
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
    'description': '중등 pre- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'pre-',
      'meaning_ko': '앞, 미리, 사전에',
      'note_ko':
          "pre-는 'before / in advance'의 뜻으로, "
          '시간·순서·위치상 앞서거나 미리 하는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_pre',
        'grade': 'middle',
        'name_ko': 'pre- 접두어',
        'name_en': 'Prefix pre-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_pre_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} pre- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'prepare',
  'preview',
  'predict',
  'prevent',
  'prefer',
  'preheat',
  'precede',
  'prejudge',
  'preorder',
};

const _nouns = {
  'prefix',
  'precaution',
  'preposition',
  'preschool',
  'pretest',
};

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
    'prepare',
    '준비하다',
    structureKo: 'pre(미리) + pare(갖추다) = 미리 갖추다 = 준비하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리, 앞서'},
      {'form': 'pare', 'role': 'root', 'meaning_ko': '갖추다, 마련하다'},
    ],
    syns: [('get ready', '준비하다'), ('plan', '계획하다'), ('arrange', '마련하다')],
    ants: [('neglect', '소홀히 하다'), ('ignore', '무시하다'), ('delay', '미루다')],
    ex: 'I prepare my school bag every night before bed.',
    exampleKo: '나는 매일 밤 자기 전에 학교 가방을 준비한다.',
  ),
  _g(
    'preview',
    '미리 보다, 예고편',
    structureKo: 'pre(미리) + view(보다) = 미리 보다, 예고편',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'view', 'role': 'root', 'meaning_ko': '보다'},
    ],
    syns: [('sneak peek', '살짝 보기'), ('trailer', '예고편'), ('sample', '견본')],
    ants: [('review', '복습하다'), ('recall', '상기하다')],
    ex: 'We watched a preview of the new science movie.',
    exampleKo: '우리는 새 과학 영화의 예고편을 봤다.',
  ),
  _g(
    'predict',
    '예측하다',
    structureKo: 'pre(미리) + dict(말하다) = 미리 말하다 = 예측하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'dict', 'role': 'root', 'meaning_ko': '말하다'},
    ],
    syns: [('forecast', '예보하다'), ('expect', '예상하다'), ('guess', '추측하다')],
    ants: [('doubt', '의심하다'), ('recall', '회상하다')],
    ex: 'Scientists predict warmer weather next week.',
    exampleKo: '과학자들은 다음 주에 더 따뜻한 날씨를 예측한다.',
  ),
  _g(
    'prevent',
    '막다, 예방하다',
    structureKo: 'pre(미리) + vent(오다) = 미리 막다 = 예방하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'vent', 'role': 'root', 'meaning_ko': '오다, 나오다'},
    ],
    syns: [('stop', '멈추다'), ('block', '막다'), ('avoid', '피하다')],
    ants: [('allow', '허락하다'), ('cause', '야기하다'), ('encourage', '조장하다')],
    ex: 'Washing your hands can prevent many illnesses.',
    exampleKo: '손을 씻으면 많은 질병을 예방할 수 있다.',
  ),
  _g(
    'prefer',
    '더 좋아하다, 선호하다',
    structureKo: 'pre(앞서) + fer(나르다, 가져가다) = 앞세우다 = 더 좋아하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '앞서'},
      {'form': 'fer', 'role': 'root', 'meaning_ko': '나르다, 가져가다'},
    ],
    syns: [('like better', '더 좋아하다'), ('favor', '선호하다'), ('choose', '선택하다')],
    ants: [('dislike', '싫어하다'), ('reject', '거부하다'), ('avoid', '피하다')],
    ex: 'I prefer tea to coffee in the morning.',
    exampleKo: '나는 아침에 커피보다 차를 더 좋아한다.',
  ),
  _g(
    'prefix',
    '접두사',
    structureKo: 'pre(앞) + fix(붙이다) = 앞에 붙이는 것 = 접두사',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'fix', 'role': 'root', 'meaning_ko': '붙이다'},
    ],
    syns: [('beginning', '앞부분'), ('lead-in', '도입부')],
    ants: [('suffix', '접미사'), ('ending', '끝부분')],
    ex: 'The prefix re- means again in many English words.',
    exampleKo: '접두사 re-는 많은 영어 단어에서 다시라는 뜻이다.',
  ),
  _g(
    'prehistoric',
    '선사 시대의',
    structureKo: 'pre(이전) + historic(역사의) = 역사 이전의 = 선사 시대의',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '이전'},
      {'form': 'historic', 'role': 'root', 'meaning_ko': '역사의'},
    ],
    syns: [('ancient', '고대의'), ('early', '이른'), ('primitive', '원시의')],
    ants: [('modern', '현대의'), ('recent', '최근의'), ('current', '현재의')],
    ex: 'We learned about prehistoric animals in science class.',
    exampleKo: '우리는 과학 시간에 선사 시대 동물에 대해 배웠다.',
  ),
  _g(
    'precaution',
    '예방 조치',
    structureKo: 'pre(미리) + caution(주의) = 미리 조심함 = 예방 조치',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'caution', 'role': 'root', 'meaning_ko': '주의'},
    ],
    syns: [('prevention', '예방'), ('safety measure', '안전 조치'), ('care', '주의')],
    ants: [('risk', '위험'), ('neglect', '소홀'), ('carelessness', '부주의')],
    ex: 'Wear a helmet as a precaution when you ride a bike.',
    exampleKo: '자전거를 탈 때는 예방 조치로 헬멧을 쓰세요.',
  ),
  _g(
    'preposition',
    '전치사',
    structureKo: 'pre(앞) + position(위치) = 앞에 놓는 말 = 전치사',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'position', 'role': 'root', 'meaning_ko': '위치'},
    ],
    syns: [('connector', '연결어')],
    ants: [('conjunction', '접속사')],
    ex: 'In is a preposition that shows location.',
    exampleKo: 'in은 위치를 나타내는 전치사이다.',
  ),
  _g(
    'preschool',
    '유치원, 학령전의',
    structureKo: 'pre(이전) + school(학교) = 학교 이전 = 유치원',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '이전'},
      {'form': 'school', 'role': 'root', 'meaning_ko': '학교'},
    ],
    syns: [('kindergarten', '유치원'), ('nursery school', '보육원')],
    ants: [('elementary school', '초등학교'), ('high school', '고등학교')],
    ex: 'My little sister goes to preschool every morning.',
    exampleKo: '내 여동생은 매일 아침 유치원에 간다.',
  ),
  _g(
    'preheat',
    '예열하다',
    structureKo: 'pre(미리) + heat(데우다) = 미리 데우다 = 예열하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'heat', 'role': 'root', 'meaning_ko': '데우다'},
    ],
    syns: [('warm up', '예열하다'), ('heat beforehand', '미리 가열하다')],
    ants: [('cool', '식히다'), ('freeze', '얼리다')],
    ex: 'Preheat the oven to 180 degrees before baking.',
    exampleKo: '굽기 전에 오븐을 180도로 예열하세요.',
  ),
  _g(
    'prepaid',
    '선불의, 미리 지불한',
    structureKo: 'pre(미리) + paid(지불한) = 미리 지불한 = 선불의',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'pay', 'role': 'root', 'meaning_ko': '지불하다'},
      {'form': 'd', 'role': 'suffix', 'meaning_ko': '과거분사'},
    ],
    syns: [('paid in advance', '선불의'), ('advance-paid', '선납한')],
    ants: [('postpaid', '후불의'), ('unpaid', '미지불의')],
    ex: 'She bought a prepaid card for the bus.',
    exampleKo: '그녀는 버스용 선불 카드를 샀다.',
  ),
  _g(
    'pretest',
    '사전 시험, 예비 시험',
    structureKo: 'pre(사전) + test(시험) = 사전 시험',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '사전'},
      {'form': 'test', 'role': 'root', 'meaning_ko': '시험'},
    ],
    syns: [('practice test', '연습 시험'), ('trial test', '예비 시험')],
    ants: [('final exam', '기말 시험'), ('post-test', '사후 시험')],
    ex: 'Our teacher gave us a pretest before the real exam.',
    exampleKo: '선생님은 본 시험 전에 사전 시험을 내주셨다.',
  ),
  _g(
    'precede',
    '앞서다, 선행하다',
    structureKo: 'pre(앞) + cede(가다) = 앞서 가다 = 앞서다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'cede', 'role': 'root', 'meaning_ko': '가다'},
    ],
    syns: [('come before', '앞서다'), ('lead', '이끌다'), ('go ahead', '먼저 가다')],
    ants: [('follow', '따르다'), ('come after', '뒤따르다'), ('trail', '뒤처지다')],
    ex: 'Dinner usually precedes dessert at our house.',
    exampleKo: '우리 집에서는 보통 저녁 식사 후에 디저트가 나온다.',
  ),
  _g(
    'prejudge',
    '미리 판단하다, 편견을 갖다',
    structureKo: 'pre(미리) + judge(판단하다) = 미리 판단하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'judge', 'role': 'root', 'meaning_ko': '판단하다'},
    ],
    syns: [('assume', '추정하다'), ('stereotype', '고정관념을 갖다')],
    ants: [('judge fairly', '공정히 판단하다'), ('wait', '기다리다')],
    ex: 'Try not to prejudge people before you know them.',
    exampleKo: '사람을 알기 전에 미리 판단하지 않도록 하세요.',
  ),
  _g(
    'prewar',
    '전쟁 이전의',
    structureKo: 'pre(이전) + war(전쟁) = 전쟁 이전의',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '이전'},
      {'form': 'war', 'role': 'root', 'meaning_ko': '전쟁'},
    ],
    syns: [('before the war', '전쟁 전의'), ('earlier', '이전의')],
    ants: [('postwar', '전후의'), ('wartime', '전시의')],
    ex: 'The museum shows photos of prewar city life.',
    exampleKo: '그 박물관은 전쟁 이전 도시 생활 사진을 전시한다.',
  ),
  _g(
    'preorder',
    '미리 주문하다, 선주문하다',
    structureKo: 'pre(미리) + order(주문하다) = 미리 주문하다',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '미리'},
      {'form': 'order', 'role': 'root', 'meaning_ko': '주문하다'},
    ],
    syns: [('reserve', '예약하다'), ('book ahead', '미리 예약하다')],
    ants: [('cancel', '취소하다'), ('return', '반품하다')],
    ex: 'Fans preordered the new album online.',
    exampleKo: '팬들은 새 앨범을 온라인으로 선주문했다.',
  ),
  _g(
    'premature',
    '조숙한, 때 이른',
    structureKo: 'pre(이르게) + mature(성숙한) = 성숙하기 이른 = 조숙한, 때 이른',
    parts: [
      {'form': 'pre', 'role': 'prefix', 'meaning_ko': '이르게, 앞서'},
      {'form': 'mature', 'role': 'root', 'meaning_ko': '성숙한'},
    ],
    syns: [('early', '이른'), ('untimely', '시기상조의'), ('hasty', '성급한')],
    ants: [('late', '늦은'), ('mature', '성숙한'), ('timely', '때맞은')],
    ex: 'It is premature to decide before hearing all the facts.',
    exampleKo: '모든 사실을 듣기 전에 결정하는 것은 때가 이르다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'prepare': _ClozeCfg(
    blank: 'prepare',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'prepares', 'past': 'prepared'},
  ),
  'preview': _ClozeCfg(
    blank: 'preview',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'previews', 'past': 'previewed'},
  ),
  'predict': _ClozeCfg(
    blank: 'predict',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'predicts', 'past': 'predicted'},
  ),
  'prevent': _ClozeCfg(
    blank: 'prevent',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'prevents', 'past': 'prevented'},
  ),
  'prefer': _ClozeCfg(
    blank: 'prefer',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'prefers', 'past': 'preferred'},
  ),
  'prefix': _ClozeCfg(
    blank: 'prefix',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'prefix'},
  ),
  'prehistoric': _ClozeCfg(
    blank: 'prehistoric',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'prehistoric'},
  ),
  'precaution': _ClozeCfg(
    blank: 'precaution',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'precaution'},
  ),
  'preposition': _ClozeCfg(
    blank: 'preposition',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'preposition'},
  ),
  'preschool': _ClozeCfg(
    blank: 'preschool',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'preschool'},
  ),
  'preheat': _ClozeCfg(
    blank: 'Preheat',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'preheats', 'past': 'preheated'},
  ),
  'prepaid': _ClozeCfg(
    blank: 'prepaid',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'prepaid'},
  ),
  'pretest': _ClozeCfg(
    blank: 'pretest',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'pretest'},
  ),
  'precede': _ClozeCfg(
    blank: 'precedes',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'precedes', 'past': 'preceded'},
  ),
  'prejudge': _ClozeCfg(
    blank: 'prejudge',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'prejudges', 'past': 'prejudged'},
  ),
  'prewar': _ClozeCfg(
    blank: 'prewar',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'prewar'},
  ),
  'preorder': _ClozeCfg(
    blank: 'preordered',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'preorders', 'past': 'preordered'},
  ),
  'premature': _ClozeCfg(
    blank: 'premature',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'premature'},
  ),
};