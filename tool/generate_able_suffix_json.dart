// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -able/-ible 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'adjective',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -able/-ible 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-able / -ible',
      'meaning_ko': '~할 수 있는, ~하기 쉬운',
      'note_ko':
          "-able/-ible은 '~할 수 있다(can be ~ed)' 또는 '~하기 쉽다'는 뜻의 형용사 접미어입니다. "
          'read→readable(읽을 수 있는), break→breakable(깨지기 쉬운), '
          'vis→visible(볼 수 있는)처럼 동사·명사 어근 뒤에 붙습니다. '
          '철자는 -able과 -ible 두 가지가 있으나 뜻은 같습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_able',
        'grade': 'middle',
        'name_ko': '-able/-ible 접미어',
        'name_en': 'Suffix -able / -ible',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_able_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -able/-ible suffix groups to $path');
}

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
  required int priority,
  required String structureKo,
  required List<Map<String, String>> parts,
  required List<(String, String)> syns,
  required List<(String, String)> ants,
  required String ex,
  required String exampleKo,
}) {
  return {
    'essential': {'en': en, 'ko': ko, 'priority': priority},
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
    'valuable',
    '가치 있는, 귀중한',
    priority: 3,
    structureKo: 'value(가치) + -able(~할 수 있는) = 가치를 지닐 수 있는',
    parts: [
      {'form': 'value', 'role': 'root', 'meaning_ko': '가치'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('precious', '귀중한'), ('useful', '유용한')],
    ants: [('worthless', '쓸모없는'), ('cheap', '값싼')],
    ex: 'Volunteer work can be a valuable learning experience.',
    exampleKo: '봉사 활동은 가치 있는 학습 경험이 될 수 있다.',
  ),
  _g(
    'readable',
    '읽기 쉬운, 읽을 만한',
    priority: 3,
    structureKo: 'read(읽다) + -able(~할 수 있는) = 읽을 수 있는',
    parts: [
      {'form': 'read', 'role': 'root', 'meaning_ko': '읽다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('legible', '읽기 쉬운'), ('clear', '명료한')],
    ants: [('illegible', '읽기 어려운'), ('confusing', '혼란스러운')],
    ex: 'The teacher chose a readable book for beginners.',
    exampleKo: '선생님은 초보자를 위해 읽기 쉬운 책을 골랐다.',
  ),
  _g(
    'washable',
    '세탁 가능한',
    priority: 3,
    structureKo: 'wash(씻다) + -able(~할 수 있는) = 세탁할 수 있는',
    parts: [
      {'form': 'wash', 'role': 'root', 'meaning_ko': '씻다, 세탁하다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('cleanable', '세척 가능한')],
    ants: [('delicate', '섬세한')],
    ex: 'This washable jacket is perfect for messy art class.',
    exampleKo: '이 세탁 가능한 재킷은 지저분한 미술 수업에 딱이다.',
  ),
  _g(
    'breakable',
    '깨지기 쉬운',
    priority: 3,
    structureKo: 'break(깨다) + -able(~하기 쉬운) = 깨지기 쉬운',
    parts: [
      {'form': 'break', 'role': 'root', 'meaning_ko': '깨다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~하기 쉬운'},
    ],
    syns: [('fragile', '깨지기 쉬운'), ('delicate', '연약한')],
    ants: [('durable', '내구성 있는'), ('unbreakable', '깨지지 않는')],
    ex: 'Pack the breakable dishes with extra paper.',
    exampleKo: '깨지기 쉬운 접시는 종이를 더 넣어 포장하라.',
  ),
  _g(
    'likable',
    '호감이 가는, 좋아할 만한',
    priority: 3,
    structureKo: 'like(좋아하다) + -able(~할 수 있는) = 좋아할 수 있는',
    parts: [
      {'form': 'like', 'role': 'root', 'meaning_ko': '좋아하다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('pleasant', '유쾌한'), ('friendly', '친근한')],
    ants: [('unpleasant', '불쾌한'), ('disagreeable', '싫은')],
    ex: 'The new student is likable and easy to talk to.',
    exampleKo: '새 전학생은 호감이 가고 대화하기 쉽다.',
  ),
  _g(
    'enjoyable',
    '즐거운, 재미있는',
    priority: 3,
    structureKo: 'enjoy(즐기다) + -able(~할 수 있는) = 즐길 수 있는',
    parts: [
      {'form': 'enjoy', 'role': 'root', 'meaning_ko': '즐기다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('fun', '재미있는'), ('pleasant', '유쾌한')],
    ants: [('boring', '지루한'), ('unpleasant', '불쾌한')],
    ex: 'The school trip was an enjoyable experience for everyone.',
    exampleKo: '수학여행은 모두에게 즐거운 경험이었다.',
  ),
  _g(
    'portable',
    '휴대 가능한, 이동식의',
    priority: 2,
    structureKo: 'port(나르다) + -able(~할 수 있는) = 옮길 수 있는',
    parts: [
      {'form': 'port', 'role': 'root', 'meaning_ko': '나르다, 옮기다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('movable', '이동 가능한'), ('handy', '휴대용의')],
    ants: [('fixed', '고정된'), ('immovable', '움직일 수 없는')],
    ex: 'She brought a portable speaker to the picnic.',
    exampleKo: '그녀는 소풍에 휴대용 스피커를 가져왔다.',
  ),
  _g(
    'flexible',
    '유연한, 융통성 있는',
    priority: 2,
    structureKo: 'flex(구부리다) + -ible(~할 수 있는) = 구부릴 수 있는',
    parts: [
      {'form': 'flex', 'role': 'root', 'meaning_ko': '구부리다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('adaptable', '적응력 있는'), ('bendable', '구부릴 수 있는')],
    ants: [('rigid', '경직된'), ('inflexible', '융통성 없는')],
    ex: 'Yoga helps you stay flexible and healthy.',
    exampleKo: '요가는 유연하고 건강하게 지내는 데 도움이 된다.',
  ),
  _g(
    'visible',
    '보이는, 눈에 띄는',
    priority: 2,
    structureKo: 'vis(보다) + -ible(~할 수 있는) = 볼 수 있는',
    parts: [
      {'form': 'vis', 'role': 'root', 'meaning_ko': '보다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('noticeable', '눈에 띄는'), ('clear', '뚜렷한')],
    ants: [('invisible', '보이지 않는'), ('hidden', '숨겨진')],
    ex: 'The moon was clearly visible through the window.',
    exampleKo: '달이 창문 너머로 선명하게 보였다.',
  ),
  _g(
    'credible',
    '믿을 만한, 신뢰할 수 있는',
    priority: 2,
    structureKo: 'cred(믿다) + -ible(~할 수 있는) = 믿을 수 있는',
    parts: [
      {'form': 'cred', 'role': 'root', 'meaning_ko': '믿다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('believable', '믿을 만한'), ('trustworthy', '신뢰할 만한')],
    ants: [('incredible', '믿기 어려운'), ('doubtful', '의심스러운')],
    ex: 'The witness gave a credible account of the accident.',
    exampleKo: '목격자는 사고에 대한 믿을 만한 설명을 했다.',
  ),
  _g(
    'sensible',
    '분별 있는, 합리적인',
    priority: 2,
    structureKo: 'sens(느끼다) + -ible(~할 수 있는) = 분별력 있는',
    parts: [
      {'form': 'sens', 'role': 'root', 'meaning_ko': '느끼다, 감각'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('reasonable', '합리적인'), ('practical', '실용적인')],
    ants: [('foolish', '어리석은'), ('irrational', '비합리적인')],
    ex: 'Wearing a coat in winter is a sensible choice.',
    exampleKo: '겨울에 코트를 입는 것은 합리적인 선택이다.',
  ),
  _g(
    'affordable',
    '감당할 수 있는, 저렴한',
    priority: 2,
    structureKo: 'afford(감당하다) + -able(~할 수 있는) = 살 수 있는',
    parts: [
      {'form': 'afford', 'role': 'root', 'meaning_ko': '감당하다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('inexpensive', '저렴한'), ('reasonable', '합리적인')],
    ants: [('expensive', '비싼'), ('costly', '값비싼')],
    ex: 'The cafe serves affordable meals for students.',
    exampleKo: '그 카페는 학생들을 위한 저렴한 식사를 제공한다.',
  ),
  _g(
    'convertible',
    '전환 가능한, 개폐식의',
    priority: 1,
    structureKo: 'convert(바꾸다) + -ible(~할 수 있는) = 바꿀 수 있는',
    parts: [
      {'form': 'convert', 'role': 'root', 'meaning_ko': '바꾸다, 전환하다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('changeable', '변경 가능한'), ('adaptable', '전환 가능한')],
    ants: [('fixed', '고정된'), ('permanent', '영구적인')],
    ex: 'The convertible sofa turns into a bed at night.',
    exampleKo: '개폐식 소파는 밤에 침대로 바뀐다.',
  ),
  _g(
    'perceptible',
    '감지할 수 있는, 느낄 수 있는',
    priority: 1,
    structureKo: 'percept(느끼다) + -ible(~할 수 있는) = 감지할 수 있는',
    parts: [
      {'form': 'percept', 'role': 'root', 'meaning_ko': '느끼다, 인지하다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('noticeable', '눈에 띄는'), ('detectable', '감지 가능한')],
    ants: [('imperceptible', '감지할 수 없는'), ('invisible', '보이지 않는')],
    ex: 'There was a perceptible change in her attitude.',
    exampleKo: '그녀의 태도에 눈에 띄는 변화가 있었다.',
  ),
  _g(
    'susceptible',
    '~하기 쉬운, 영향받기 쉬운',
    priority: 1,
    structureKo: 'suscept(받다) + -ible(~하기 쉬운) = 영향받기 쉬운',
    parts: [
      {'form': 'suscept', 'role': 'root', 'meaning_ko': '받다, 받아들이다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~하기 쉬운'},
    ],
    syns: [('vulnerable', '취약한'), ('prone', '~하기 쉬운')],
    ants: [('resistant', '저항하는'), ('immune', '면역의')],
    ex: 'Young children are susceptible to colds in winter.',
    exampleKo: '어린 아이들은 겨울에 감기에 걸리기 쉽다.',
  ),
  _g(
    'comprehensible',
    '이해할 수 있는',
    priority: 1,
    structureKo: 'comprehens(이해하다) + -ible(~할 수 있는) = 이해할 수 있는',
    parts: [
      {'form': 'comprehens', 'role': 'root', 'meaning_ko': '이해하다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('understandable', '이해할 만한'), ('clear', '명확한')],
    ants: [('incomprehensible', '이해할 수 없는'), ('confusing', '혼란스러운')],
    ex: 'The teacher explained the rule in comprehensible English.',
    exampleKo: '선생님은 이해할 수 있는 영어로 규칙을 설명했다.',
  ),
  _g(
    'tangible',
    '만질 수 있는, 실질적인',
    priority: 1,
    structureKo: 'tang(만지다) + -ible(~할 수 있는) = 만질 수 있는',
    parts: [
      {'form': 'tang', 'role': 'root', 'meaning_ko': '만지다'},
      {'form': 'ible', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('touchable', '만질 수 있는'), ('concrete', '구체적인')],
    ants: [('intangible', '무형의'), ('abstract', '추상적인')],
    ex: 'Hard work brought tangible results by the end of term.',
    exampleKo: '열심히 일한 결과 학기 말에 실질적인 성과가 나타났다.',
  ),
  _g(
    'indispensable',
    '없어서는 안 될, 필수적인',
    priority: 1,
    structureKo: 'indispens(없앨 수 없다) + -able(~할 수 있는) = 없어서는 안 될',
    parts: [
      {'form': 'indispens', 'role': 'root', 'meaning_ko': '없앨 수 없다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '~할 수 있는'},
    ],
    syns: [('essential', '필수적인'), ('vital', '매우 중요한')],
    ants: [('unnecessary', '불필요한'), ('optional', '선택적인')],
    ex: 'A good dictionary is indispensable for language study.',
    exampleKo: '좋은 사전은 언어 공부에 없어서는 안 될 것이다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'valuable': _ClozeCfg(
    blank: 'valuable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'valuable'},
  ),
  'readable': _ClozeCfg(
    blank: 'readable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'readable'},
  ),
  'washable': _ClozeCfg(
    blank: 'washable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'washable'},
  ),
  'breakable': _ClozeCfg(
    blank: 'breakable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'breakable'},
  ),
  'likable': _ClozeCfg(
    blank: 'likable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'likable'},
  ),
  'enjoyable': _ClozeCfg(
    blank: 'enjoyable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'enjoyable'},
  ),
  'portable': _ClozeCfg(
    blank: 'portable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'portable'},
  ),
  'flexible': _ClozeCfg(
    blank: 'flexible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'flexible'},
  ),
  'visible': _ClozeCfg(
    blank: 'visible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'visible'},
  ),
  'credible': _ClozeCfg(
    blank: 'credible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'credible'},
  ),
  'sensible': _ClozeCfg(
    blank: 'sensible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sensible'},
  ),
  'affordable': _ClozeCfg(
    blank: 'affordable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'affordable'},
  ),
  'convertible': _ClozeCfg(
    blank: 'convertible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'convertible'},
  ),
  'perceptible': _ClozeCfg(
    blank: 'perceptible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'perceptible'},
  ),
  'susceptible': _ClozeCfg(
    blank: 'susceptible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'susceptible'},
  ),
  'comprehensible': _ClozeCfg(
    blank: 'comprehensible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'comprehensible'},
  ),
  'tangible': _ClozeCfg(
    blank: 'tangible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'tangible'},
  ),
  'indispensable': _ClozeCfg(
    blank: 'indispensable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'indispensable'},
  ),
};