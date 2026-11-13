// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 under- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 under- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'under-',
      'meaning_ko': '아래, 밑 / 부족하게, 미만으로',
      'note_ko':
          "under-는 'below / beneath'의 뜻으로 위치가 아래임을 나타내거나, "
          'pay→underpay처럼 정도가 부족함을 나타냅니다. over-의 반대 느낌으로 학습하면 좋습니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_under',
        'grade': 'middle',
        'name_ko': 'under- 접두어',
        'name_en': 'Prefix under-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_under_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} under- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  if (_prepositions.contains(en)) return 'other';
  return 'adjective';
}

const _verbs = {
  'understand',
  'underestimate',
  'underpay',
  'undercook',
  'undergo',
  'underline',
  'undermine',
  'undervalue',
  'underachieve',
  'undercharge',
};

const _nouns = {'underdog', 'underpass'};

const _prepositions = {'underneath'};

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
    'understand',
    '이해하다',
    structureKo: 'under(그 가운데) + stand(서다) = 그 뜻 가운데 서다 = 이해하다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '그 가운데, 아래'},
      {'form': 'stand', 'role': 'root', 'meaning_ko': '서다'},
    ],
    syns: [('comprehend', '이해하다'), ('grasp', '파악하다'), ('get', '알다')],
    ants: [('misunderstand', '오해하다'), ('confuse', '혼동하다')],
    ex: 'I understand the main idea of this passage.',
    exampleKo: '나는 이 지문의 중심 내용을 이해한다.',
  ),
  _g(
    'underground',
    '지하의, 지하에',
    structureKo: 'under(아래) + ground(땅) = 땅 아래 = 지하의',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'ground', 'role': 'root', 'meaning_ko': '땅'},
    ],
    syns: [('below ground', '지하의'), ('subway', '지하의')],
    ants: [('aboveground', '지상의'), ('surface', '지표의')],
    ex: 'We took the underground train to the city center.',
    exampleKo: '우리는 도심까지 지하철을 탔다.',
  ),
  _g(
    'underwater',
    '수중의, 물속의',
    structureKo: 'under(아래) + water(물) = 물 아래 = 수중의',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'water', 'role': 'root', 'meaning_ko': '물'},
    ],
    syns: [('submerged', '잠긴'), ('beneath the water', '물밑의')],
    ants: [('above water', '수면 위의'), ('dry', '마른')],
    ex: 'The documentary shows colorful underwater plants.',
    exampleKo: '그 다큐멘터리는 알록달록한 수중 식물을 보여 준다.',
  ),
  _g(
    'underestimate',
    '과소평가하다',
    structureKo: 'under(부족하게) + estimate(평가하다) = 평가가 낮음 = 과소평가하다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게, 미만'},
      {'form': 'estimate', 'role': 'root', 'meaning_ko': '평가하다'},
    ],
    syns: [('underrate', '평가를 낮추다'), ('miscalculate', '잘못 계산하다')],
    ants: [('overestimate', '과대평가하다'), ('overrate', '과대평가하다')],
    ex: 'Never underestimate the power of steady practice.',
    exampleKo: '꾸준한 연습의 힘을 결코 과소평가하지 마라.',
  ),
  _g(
    'underpay',
    '적게 지불하다, 저임금을 주다',
    structureKo: 'under(부족하게) + pay(지불하다) = 덜 지불하다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'pay', 'role': 'root', 'meaning_ko': '지불하다'},
    ],
    syns: [('pay too little', '너무 적게 주다')],
    ants: [('overpay', '과다 지불하다'), ('reward', '보상하다')],
    ex: 'Some workers feel they are underpaid for long hours.',
    exampleKo: '일부 근로자들은 장시간 일에 비해 적게 받는다고 느낀다.',
  ),
  _g(
    'undercook',
    '덜 익히다',
    structureKo: 'under(부족하게) + cook(요리하다) = 충분히 익히지 않다 = 덜 익히다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'cook', 'role': 'root', 'meaning_ko': '요리하다, 익히다'},
    ],
    syns: [('leave raw', '덜 익히다')],
    ants: [('overcook', '너무 익히다'), ('bake well', '잘 굽다')],
    ex: 'Be careful not to undercook chicken for safety.',
    exampleKo: '안전을 위해 닭고기를 덜 익히지 않도록 주의하세요.',
  ),
  _g(
    'underdog',
    '약자, 열세자',
    structureKo: 'under(아래) + dog(개) = 아래에 있는 쪽 = 열세자, 약자',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'dog', 'role': 'root', 'meaning_ko': '개 (열세 쪽)'},
    ],
    syns: [('loser', '패배자'), ('weaker team', '약한 팀')],
    ants: [('favorite', '우세자'), ('champion', '우승자')],
    ex: 'Everyone cheered for the underdog team in the final.',
    exampleKo: '모두가 결승전에서 열세 팀을 응원했다.',
  ),
  _g(
    'undergo',
    '겪다, (치료·검사 등을) 받다',
    structureKo: 'under(아래로) + go(가다) = 아래로 들어가다 = (과정을) 겪다, 받다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래로, 속으로'},
      {'form': 'go', 'role': 'root', 'meaning_ko': '가다'},
    ],
    syns: [('experience', '경험하다'), ('endure', '견디다'), ('receive', '받다')],
    ants: [('avoid', '피하다'), ('skip', '건너뛰다')],
    ex: 'He will undergo a simple medical checkup tomorrow.',
    exampleKo: '그는 내일 간단한 건강 검진을 받을 것이다.',
  ),
  _g(
    'underline',
    '밑줄 긋다, 강조하다',
    structureKo: 'under(아래) + line(선) = 아래에 선을 긋다 = 밑줄 긋다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'line', 'role': 'root', 'meaning_ko': '선'},
    ],
    syns: [('highlight', '강조하다'), ('mark', '표시하다'), ('emphasize', '강조하다')],
    ants: [('ignore', '무시하다'), ('erase', '지우다')],
    ex: 'Please underline the key sentence in your notebook.',
    exampleKo: '노트에서 핵심 문장에 밑줄을 그어 주세요.',
  ),
  _g(
    'undermine',
    '약화시키다, 손상시키다',
    structureKo: 'under(아래) + mine(파다) = 아래를 파다 = 기초를 약화시키다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'mine', 'role': 'root', 'meaning_ko': '파다'},
    ],
    syns: [('weaken', '약화시키다'), ('sabotage', '방해하다'), ('damage', '손상시키다')],
    ants: [('support', '지지하다'), ('strengthen', '강화하다'), ('build up', '세우다')],
    ex: 'Spreading rumors can undermine trust in a team.',
    exampleKo: '소문을 퍼뜨리면 팀의 신뢰를 약화시킬 수 있다.',
  ),
  _g(
    'underweight',
    '저체중의',
    structureKo: 'under(부족하게) + weight(무게) = 무게가 부족한 = 저체중의',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'weight', 'role': 'root', 'meaning_ko': '무게'},
    ],
    syns: [('too light', '너무 가벼운'), ('thin', '마른')],
    ants: [('overweight', '과체중의'), ('heavy', '무거운')],
    ex: 'The doctor said the puppy was slightly underweight.',
    exampleKo: '수의사는 그 강아지가 약간 저체중이라고 말했다.',
  ),
  _g(
    'undervalue',
    '과소평가하다, 가치를 낮게 보다',
    structureKo: 'under(부족하게) + value(가치) = 가치를 낮게 보다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'value', 'role': 'root', 'meaning_ko': '가치'},
    ],
    syns: [('underestimate', '과소평가하다'), ('belittle', '깎아내리다')],
    ants: [('overvalue', '과대평가하다'), ('appreciate', '소중히 여기다')],
    ex: 'Do not undervalue small acts of kindness.',
    exampleKo: '작은 친절의 가치를 과소평가하지 마라.',
  ),
  _g(
    'underachieve',
    '기대에 못 미치다, 성취가 낮다',
    structureKo: 'under(부족하게) + achieve(성취하다) = 성취가 부족하다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'achieve', 'role': 'root', 'meaning_ko': '성취하다'},
    ],
    syns: [('fall short', '미치지 못하다'), ('do poorly', '실적이 낮다')],
    ants: [('overachieve', '뛰어나다'), ('excel', '뛰어나다'), ('succeed', '성공하다')],
    ex: 'He underachieved on the test despite studying hard.',
    exampleKo: '그는 열심히 공부했지만 시험에서 기대에 못 미쳤다.',
  ),
  _g(
    'underneath',
    '아래에, 밑에',
    structureKo: 'under(아래) + neath(아래) = 아래에, 밑에',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'neath', 'role': 'root', 'meaning_ko': '아래'},
    ],
    syns: [('below', '아래에'), ('beneath', '밑에')],
    ants: [('above', '위에'), ('on top', '위에')],
    ex: 'The cat hid underneath the table during the storm.',
    exampleKo: '그 고양이는 폭풍 동안 탁자 아래에 숨었다.',
  ),
  _g(
    'underpass',
    '지하도, 고가도 아래 통로',
    structureKo: 'under(아래) + pass(지나가다) = 아래로 지나가는 길 = 지하도',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'pass', 'role': 'root', 'meaning_ko': '지나가다'},
    ],
    syns: [('tunnel', '터널'), ('subway', '지하 통로')],
    ants: [('overpass', '고가도'), ('bridge', '다리')],
    ex: 'We walked through the underpass to cross the busy road.',
    exampleKo: '우리는 바쁜 도로를 건너기 위해 지하도를 걸어 갔다.',
  ),
  _g(
    'underfed',
    '영양이 부족한, 밥을 충분히 못 먹은',
    structureKo: 'under(부족하게) + fed(먹인) = 충분히 먹이지 않은',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'feed', 'role': 'root', 'meaning_ko': '먹이다'},
      {'form': 'd', 'role': 'suffix', 'meaning_ko': '과거분사'},
    ],
    syns: [('malnourished', '영양실조의'), ('hungry', '굶주린')],
    ants: [('well-fed', '잘 먹은'), ('nourished', '영양을 받은')],
    ex: 'The rescued dog looked tired and underfed.',
    exampleKo: '구조된 개는 피곤하고 영양이 부족해 보였다.',
  ),
  _g(
    'understaffed',
    '인력이 부족한',
    structureKo: 'under(부족하게) + staffed(인력이 있는) = 인력이 부족한',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'staff', 'role': 'root', 'meaning_ko': '직원, 인력'},
      {'form': 'ed', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('short-staffed', '인력 부족의'), ('undermanned', '인원이 부족한')],
    ants: [('fully staffed', '인력이 충분한'), ('overstaffed', '인력이 과한')],
    ex: 'The hospital was understaffed during the holiday.',
    exampleKo: '그 병원은 휴일 동안 인력이 부족했다.',
  ),
  _g(
    'undercharge',
    '적게 청구하다',
    structureKo: 'under(부족하게) + charge(청구하다) = 덜 청구하다',
    parts: [
      {'form': 'under', 'role': 'prefix', 'meaning_ko': '부족하게'},
      {'form': 'charge', 'role': 'root', 'meaning_ko': '청구하다'},
    ],
    syns: [('bill too little', '적게 청구하다')],
    ants: [('overcharge', '과다 청구하다'), ('overbill', '초과 청구하다')],
    ex: 'The cashier undercharged me by mistake.',
    exampleKo: '계산원이 실수로 나에게 적게 청구했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'understand': _ClozeCfg(
    blank: 'understand',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'understands', 'past': 'understood'},
  ),
  'underground': _ClozeCfg(
    blank: 'underground',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'underground'},
  ),
  'underwater': _ClozeCfg(
    blank: 'underwater',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'underwater'},
  ),
  'underestimate': _ClozeCfg(
    blank: 'underestimate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'underestimates', 'past': 'underestimated'},
  ),
  'underpay': _ClozeCfg(
    blank: 'underpaid',
    agreement: {
      'word_class': 'adjective',
      'usage': 'participle',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'underpays', 'past': 'underpaid'},
  ),
  'undercook': _ClozeCfg(
    blank: 'undercook',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'undercooks', 'past': 'undercooked'},
  ),
  'underdog': _ClozeCfg(
    blank: 'underdog',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'underdog'},
  ),
  'undergo': _ClozeCfg(
    blank: 'undergo',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'undergoes', 'past': 'underwent'},
  ),
  'underline': _ClozeCfg(
    blank: 'underline',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'underlines', 'past': 'underlined'},
  ),
  'undermine': _ClozeCfg(
    blank: 'undermine',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'undermines', 'past': 'undermined'},
  ),
  'underweight': _ClozeCfg(
    blank: 'underweight',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'underweight'},
  ),
  'undervalue': _ClozeCfg(
    blank: 'undervalue',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'undervalues', 'past': 'undervalued'},
  ),
  'underachieve': _ClozeCfg(
    blank: 'underachieved',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'underachieves', 'past': 'underachieved'},
  ),
  'underneath': _ClozeCfg(
    blank: 'underneath',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'underneath'},
  ),
  'underpass': _ClozeCfg(
    blank: 'underpass',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'underpass'},
  ),
  'underfed': _ClozeCfg(
    blank: 'underfed',
    agreement: {
      'word_class': 'adjective',
      'usage': 'participle',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'underfed'},
  ),
  'understaffed': _ClozeCfg(
    blank: 'understaffed',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'understaffed'},
  ),
  'undercharge': _ClozeCfg(
    blank: 'undercharged',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'undercharges', 'past': 'undercharged'},
  ),
};