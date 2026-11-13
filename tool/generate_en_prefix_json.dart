// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 en-/em- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        final en = ess['en'] as String;
        return {
          'en': en,
          'ko': ess['ko'],
          'pos': _posFor(en),
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
          'priority': ess['priority'] ?? _priorityFor(en),
        };
      })
      .toList();

  final json = {
    'description': '중등 en-/em- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'en- / em-',
      'meaning_ko': '안에 넣다, ~하게 만들다',
      'note_ko':
          "en-/em-는 'in / into / make' 뜻입니다. "
          'able→enable(가능하게 하다), rich→enrich(풍부하게 하다), '
          'power→empower(권한을 주다)처럼 어근 앞에 붙어 '
          '“~한 상태가 되게 하다 / 안으로 넣다”를 만듭니다. '
          'b·m·p 앞에서는 em-으로 바뀝니다 (empower, emphasize).',
    },
    'themes': [
      {
        'id': 'middle_prefix_en',
        'grade': 'middle',
        'name_ko': 'en-/em- 접두어',
        'name_en': 'Prefix en- / em-',
        'subtitle_ko': 'en- / em- · 안에 넣다·~하게 하다',
        'subtitle_en': 'en- / em- · in / make',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_en_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} en-/em- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  if (_adjectives.contains(en)) return 'adjective';
  return 'adjective';
}

const _verbs = {
  'enable',
  'enrich',
  'enlarge',
  'encourage',
  'engage',
  'enroll',
  'enlighten',
  'emphasize',
  'embrace',
  'empower',
};

const _nouns = {
  'encounter',
  'enclosure',
  'encouragement',
  'employment',
  'enforcement',
};

const _adjectives = {
  'enclosed',
  'enlightened',
  'engaging',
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

int _priorityFor(String en) {
  const core = {
    'enable',
    'enrich',
    'enlarge',
    'encourage',
    'engage',
    'enroll',
    'empower',
  };
  const advanced = {'enclosure', 'enforcement', 'enlightened'};
  if (core.contains(en)) return 3;
  if (advanced.contains(en)) return 1;
  return 2;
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
    'essential': {
      'en': en,
      'ko': ko,
      'priority': _priorityFor(en),
    },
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
    'enable',
    '가능하게 하다',
    structureKo: 'en(안에) + able(할 수 있는) = 할 수 있게 하다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에, ~하게'},
      {'form': 'able', 'role': 'root', 'meaning_ko': '할 수 있는'},
    ],
    syns: [('allow', '허용하다'), ('make possible', '가능하게 하다')],
    ants: [('disable', '불가능하게 하다'), ('block', '막다')],
    ex: 'Good lighting enables students to read more comfortably.',
    exampleKo: '좋은 조명은 학생들이 더 편하게 읽도록 돕는다.',
  ),
  _g(
    'enrich',
    '풍부하게 하다, 향상시키다',
    structureKo: 'en(안에) + rich(부유한) = 풍부하게 하다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에, ~하게'},
      {'form': 'rich', 'role': 'root', 'meaning_ko': '부유한, 풍부한'},
    ],
    syns: [('improve', '향상시키다'), ('enhance', '강화하다')],
    ants: [('impoverish', '가난하게 하다'), ('weaken', '약화시키다')],
    ex: 'Travel can enrich your understanding of other cultures.',
    exampleKo: '여행은 다른 문화에 대한 이해를 풍부하게 할 수 있다.',
  ),
  _g(
    'enlarge',
    '확대하다, 넓히다',
    structureKo: 'en(안에/더) + large(큰) = 더 크게 하다 = 확대하다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '더, ~하게'},
      {'form': 'large', 'role': 'root', 'meaning_ko': '큰'},
    ],
    syns: [('expand', '확장하다'), ('widen', '넓히다')],
    ants: [('shrink', '줄이다'), ('reduce', '축소하다')],
    ex: 'Click the icon to enlarge the map on the screen.',
    exampleKo: '아이콘을 클릭하면 화면에서 지도가 확대된다.',
  ),
  _g(
    'encourage',
    '격려하다, 용기를 북돋우다',
    structureKo: 'en(안에) + courage(용기) = 용기를 안에 넣다 = 격려하다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에, ~하게'},
      {'form': 'courage', 'role': 'root', 'meaning_ko': '용기'},
    ],
    syns: [('support', '지지하다'), ('inspire', '고무하다')],
    ants: [('discourage', '낙담시키다'), ('deter', '막다')],
    ex: 'Teachers encourage shy students to share their ideas.',
    exampleKo: '선생님들은 수줍은 학생들이 생각을 나누도록 격려한다.',
  ),
  _g(
    'engage',
    '참여시키다, 관여하다 / 약혼하다',
    structureKo: 'en(안에) + gage(맺다) = 마음을 끌어들이다 = 참여시키다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'gage', 'role': 'root', 'meaning_ko': '맺다, 관여하다'},
    ],
    syns: [('involve', '참여시키다'), ('attract', '끌다')],
    ants: [('bore', '지루하게 하다'), ('ignore', '무시하다')],
    ex: 'The speaker used questions to engage the audience.',
    exampleKo: '연사는 질문으로 청중의 참여를 이끌었다.',
  ),
  _g(
    'enroll',
    '등록하다, 입학·가입시키다',
    structureKo: 'en(안에) + roll(명부) = 명부에 넣다 = 등록하다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'roll', 'role': 'root', 'meaning_ko': '명부, 리스트'},
    ],
    syns: [('register', '등록하다'), ('sign up', '가입하다')],
    ants: [('withdraw', '철회하다'), ('drop out', '그만두다')],
    ex: 'Students enroll in clubs during the first week of school.',
    exampleKo: '학생들은 개학 첫주에 동아리에 등록한다.',
  ),
  _g(
    'enlighten',
    '계몽하다, 깨우치다',
    structureKo: 'en(안에) + light(빛) + en = 빛을 안에 넣다 = 깨우치다',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에, ~하게'},
      {'form': 'light', 'role': 'root', 'meaning_ko': '빛'},
    ],
    syns: [('inform', '알리다'), ('educate', '교육하다')],
    ants: [('confuse', '혼란스럽게 하다'), ('mislead', '오도하다')],
    ex: 'The documentary enlightened viewers about ocean pollution.',
    exampleKo: '그 다큐멘터리는 바다 오염에 대해 시청자를 깨우쳤다.',
  ),
  _g(
    'emphasize',
    '강조하다',
    structureKo: 'em(안에) + phas(보이다) + ize = 안에 두어 드러내다 = 강조하다',
    parts: [
      {'form': 'em', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'phas', 'role': 'root', 'meaning_ko': '보이다, 드러내다'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('stress', '강조하다'), ('highlight', '부각하다')],
    ants: [('downplay', '경시하다'), ('ignore', '무시하다')],
    ex: 'The coach will emphasize teamwork during practice.',
    exampleKo: '코치는 연습 중 팀워크를 강조할 것이다.',
  ),
  _g(
    'embrace',
    '껴안다, 받아들이다',
    structureKo: 'em(안에) + brace(팔) = 팔 안에 넣다 = 껴안다',
    parts: [
      {'form': 'em', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'brace', 'role': 'root', 'meaning_ko': '팔, 끌어안다'},
    ],
    syns: [('hug', '안기다'), ('accept', '받아들이다')],
    ants: [('reject', '거부하다'), ('push away', '밀어내다')],
    ex: 'She embraced the new challenge with confidence.',
    exampleKo: '그녀는 새 도전을 자신 있게 받아들였다.',
  ),
  _g(
    'empower',
    '권한을 주다, 힘을 실어 주다',
    structureKo: 'em(안에) + power(힘) = 힘을 안에 넣다 = 권한을 주다',
    parts: [
      {'form': 'em', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'power', 'role': 'root', 'meaning_ko': '힘, 권한'},
    ],
    syns: [('authorize', '권한을 주다'), ('strengthen', '강화하다')],
    ants: [('weaken', '약화시키다'), ('restrict', '제한하다')],
    ex: 'Education can empower young people to lead change.',
    exampleKo: '교육은 젊은이들이 변화를 이끌 힘을 줄 수 있다.',
  ),
  _g(
    'encounter',
    '만남, 조우 / 마주치다',
    structureKo: 'en(안에) + counter(맞서다) = 맞닥뜨림 = 조우',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에, 가까이'},
      {'form': 'counter', 'role': 'root', 'meaning_ko': '맞서다, 마주하다'},
    ],
    syns: [('meeting', '만남'), ('run into', '우연히 만남')],
    ants: [('avoidance', '회피'), ('miss', '놓침')],
    ex: 'Our first encounter with the new neighbors was friendly.',
    exampleKo: '새 이웃과의 첫 만남은 친근했다.',
  ),
  _g(
    'enclosure',
    '울타리, 둘러싼 공간 / 첨부물',
    structureKo: 'en(안에) + closure(닫음) = 안을 둘러싼 것 = 울타리',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'closure', 'role': 'root', 'meaning_ko': '닫음, 둘러쌈'},
    ],
    syns: [('fence', '울타리'), ('pen', '축사')],
    ants: [('open field', '열린 들'), ('gap', '틈')],
    ex: 'The zoo built a safer enclosure for the lions.',
    exampleKo: '동물원은 사자를 위한 더 안전한 울타리를 지었다.',
  ),
  _g(
    'encouragement',
    '격려, 부추김',
    structureKo: 'en(안에) + courage(용기) + ment = 용기를 주는 것 = 격려',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'courage', 'role': 'root', 'meaning_ko': '용기'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '~하는 것'},
    ],
    syns: [('support', '지지'), ('motivation', '동기 부여')],
    ants: [('discouragement', '낙담'), ('criticism', '비판')],
    ex: 'A few words of encouragement helped him try again.',
    exampleKo: '몇 마디 격려가 그가 다시 시도하도록 도왔다.',
  ),
  _g(
    'employment',
    '고용, 일자리',
    structureKo: 'em(안에) + ploy(접다, 쓰다) + ment = 사람을 쓰는 것 = 고용',
    parts: [
      {'form': 'em', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'ploy', 'role': 'root', 'meaning_ko': '쓰다, 활용하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '~하는 것'},
    ],
    syns: [('job', '일자리'), ('work', '직업')],
    ants: [('unemployment', '실업'), ('idleness', '무직')],
    ex: 'The report shows rising employment in the tech sector.',
    exampleKo: '그 보고서는 기술 분야 고용 증가를 보여 준다.',
  ),
  // emergency는 e(x)+merge 계열이라 en- 접두어 학습용으로 부적합 → enforce 계열로 교체
  _g(
    'enforcement',
    '시행, 집행, 강행',
    structureKo: 'en(하게) + force(힘) + ment = 힘을 쓰게 함 = 집행',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '~하게 하다'},
      {'form': 'force', 'role': 'root', 'meaning_ko': '힘, 강제'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '~하는 것'},
    ],
    syns: [('implementation', '시행'), ('application', '적용')],
    ants: [('neglect', '방치'), ('waiver', '유예')],
    ex: 'Strict enforcement of the rules keeps the lab safe.',
    exampleKo: '규칙의 엄격한 시행이 실험실을 안전하게 유지한다.',
  ),
  _g(
    'enclosed',
    '둘러싸인, 동봉된',
    structureKo: 'en(안에) + close(닫다) + d = 안에 닫힌 = 둘러싸인',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'close', 'role': 'root', 'meaning_ko': '닫다'},
      {'form': 'd', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('surrounded', '둘러싸인'), ('attached', '동봉된')],
    ants: [('open', '열린'), ('exposed', '노출된')],
    ex: 'Please read the enclosed instructions before assembly.',
    exampleKo: '조립 전에 동봉된 설명서를 읽으세요.',
  ),
  _g(
    'enlightened',
    '계몽된, 깨우친',
    structureKo: 'en(안에) + light(빛) + ened = 빛을 받은 = 계몽된',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'light', 'role': 'root', 'meaning_ko': '빛'},
      {'form': 'ened', 'role': 'suffix', 'meaning_ko': '~된'},
    ],
    syns: [('informed', '밝은'), ('aware', '알고 있는')],
    ants: [('ignorant', '무지한'), ('uninformed', '모르는')],
    ex: 'Enlightened citizens discuss issues with respect.',
    exampleKo: '깨우친 시민들은 서로 존중하며 문제를 논의한다.',
  ),
  _g(
    'engaging',
    '매력적인, 참여를 이끄는',
    structureKo: 'en(안에) + gage(맺다) + ing = 마음을 끄는 = 매력적인',
    parts: [
      {'form': 'en', 'role': 'prefix', 'meaning_ko': '안에'},
      {'form': 'gage', 'role': 'root', 'meaning_ko': '맺다, 끌다'},
      {'form': 'ing', 'role': 'suffix', 'meaning_ko': '~하는'},
    ],
    syns: [('interesting', '흥미로운'), ('captivating', '사로잡는')],
    ants: [('boring', '지루한'), ('dull', '재미없는')],
    ex: 'The teacher gave an engaging lesson on climate change.',
    exampleKo: '선생님은 기후 변화에 대해 참여를 이끄는 수업을 했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'enable': _ClozeCfg(
    blank: 'enables',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'enables', 'past': 'enabled'},
  ),
  'enrich': _ClozeCfg(
    blank: 'enrich',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'enriches', 'past': 'enriched'},
  ),
  'enlarge': _ClozeCfg(
    blank: 'enlarge',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'enlarges', 'past': 'enlarged'},
  ),
  'encourage': _ClozeCfg(
    blank: 'encourage',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'encourages', 'past': 'encouraged'},
  ),
  'engage': _ClozeCfg(
    // to engage (부정사) — past finite 아님
    blank: 'engage',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'engages', 'past': 'engaged'},
  ),
  'enroll': _ClozeCfg(
    blank: 'enroll',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'enrolls', 'past': 'enrolled'},
  ),
  'enlighten': _ClozeCfg(
    blank: 'enlightened',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'enlightens', 'past': 'enlightened'},
  ),
  'emphasize': _ClozeCfg(
    // will emphasize → 원형
    blank: 'emphasize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'emphasizes', 'past': 'emphasized'},
  ),
  'embrace': _ClozeCfg(
    blank: 'embraced',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'embraces', 'past': 'embraced'},
  ),
  'empower': _ClozeCfg(
    blank: 'empower',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'empowers', 'past': 'empowered'},
  ),
  'encounter': _ClozeCfg(
    blank: 'encounter',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {},
  ),
  'enclosure': _ClozeCfg(
    blank: 'enclosure',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {},
  ),
  'encouragement': _ClozeCfg(
    blank: 'encouragement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {},
  ),
  'employment': _ClozeCfg(
    blank: 'employment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {},
  ),
  'enforcement': _ClozeCfg(
    blank: 'enforcement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {},
  ),
  'enclosed': _ClozeCfg(
    blank: 'enclosed',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'enclosed'},
  ),
  'enlightened': _ClozeCfg(
    blank: 'Enlightened',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'enlightened'},
  ),
  'engaging': _ClozeCfg(
    blank: 'engaging',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'engaging'},
  ),
};