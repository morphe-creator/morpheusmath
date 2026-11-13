// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -en 접미어(형용사→동사) 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'verb',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -en 접미어(형용사→동사) — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-en',
      'meaning_ko': '~하게 하다, ~해지다 (동사형)',
      'note_ko':
          "-en은 형용사에 붙어 '~하게 하다', '~해지다'의 뜻을 나타내는 동사 접미어입니다. "
          'wide(넓은) + en→widen(넓히다), soft(부드러운) + en→soften(부드럽게 하다), '
          'short(짧은) + en→shorten(짧게 하다)처럼 상태·정도를 바꾸는 동작을 나타냅니다. '
          'en- 접두어(enter, enable)와 달리, 이 -en은 어근 뒤에 붙는 접미어입니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_en',
        'grade': 'middle',
        'name_ko': '-en 접미어 (동사)',
        'name_en': 'Suffix -en (verbs)',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'verb',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_en_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -en suffix groups to $path');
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
    'widen',
    '넓히다, 넓어지다',
    priority: 3,
    structureKo: 'wide(넓은) + en(~하게 하다) = 넓히다',
    parts: [
      {'form': 'wide', 'role': 'root', 'meaning_ko': '넓은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('broaden', '넓히다'), ('expand', '확장하다'), ('stretch', '늘리다')],
    ants: [('narrow', '좁히다'), ('shrink', '줄이다')],
    ex: 'Workers widen the road before the festival.',
    exampleKo: '노동자들은 축제 전에 도로를 넓힌다.',
  ),
  _g(
    'deepen',
    '깊게 하다, 깊어지다',
    priority: 3,
    structureKo: 'deep(깊은) + en(~하게 하다) = 깊게 하다',
    parts: [
      {'form': 'deep', 'role': 'root', 'meaning_ko': '깊은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('intensify', '심화시키다'), ('strengthen', '강화하다')],
    ants: [('shallow', '얕게 하다'), ('lessen', '줄이다')],
    ex: 'Rain deepens the stream overnight.',
    exampleKo: '비는 밤새 시내를 더 깊게 만든다.',
  ),
  _g(
    'soften',
    '부드럽게 하다, 부드러워지다',
    priority: 3,
    structureKo: 'soft(부드러운) + en(~하게 하다) = 부드럽게 하다',
    parts: [
      {'form': 'soft', 'role': 'root', 'meaning_ko': '부드러운'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('mellow', '부드럽게 하다'), ('ease', '완화하다')],
    ants: [('harden', '딱딱하게 하다'), ('stiffen', '굳게 하다')],
    ex: 'Heat softens the butter in minutes.',
    exampleKo: '열은 몇 분 만에 버터를 부드럽게 한다.',
  ),
  _g(
    'strengthen',
    '강화하다, 강해지다',
    priority: 3,
    structureKo: 'strong(강한) + en(~하게 하다) = 강화하다',
    parts: [
      {'form': 'strong', 'role': 'root', 'meaning_ko': '강한'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('reinforce', '강화하다'), ('fortify', '견고하게 하다')],
    ants: [('weaken', '약화하다'), ('undermine', '약화시키다')],
    ex: 'Exercise strengthens your muscles.',
    exampleKo: '운동은 근육을 강화한다.',
  ),
  _g(
    'shorten',
    '짧게 하다, 짧아지다',
    priority: 3,
    structureKo: 'short(짧은) + en(~하게 하다) = 짧게 하다',
    parts: [
      {'form': 'short', 'role': 'root', 'meaning_ko': '짧은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('cut', '줄이다'), ('reduce', '단축하다'), ('trim', '다듬다')],
    ants: [('lengthen', '길게 하다'), ('extend', '늘리다')],
    ex: 'Editors shorten the article for the magazine.',
    exampleKo: '편집자들은 잡지를 위해 기사를 짧게 한다.',
  ),
  _g(
    'sharpen',
    '날카롭게 하다, 예리해지다',
    priority: 3,
    structureKo: 'sharp(날카로운) + en(~하게 하다) = 날카롭게 하다',
    parts: [
      {'form': 'sharp', 'role': 'root', 'meaning_ko': '날카로운'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('hone', '갈다'), ('grind', '갈다')],
    ants: [('dull', '무디게 하다'), ('blunt', '무디게 하다')],
    ex: 'Students sharpen their pencils before class.',
    exampleKo: '학생들은 수업 전에 연필을 날카롭게 한다.',
  ),
  _g(
    'brighten',
    '밝게 하다, 밝아지다',
    priority: 2,
    structureKo: 'bright(밝은) + en(~하게 하다) = 밝게 하다',
    parts: [
      {'form': 'bright', 'role': 'root', 'meaning_ko': '밝은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('lighten', '밝게 하다'), ('gladden', '기쁘게 하다')],
    ants: [('darken', '어둡게 하다'), ('dim', '흐리게 하다')],
    ex: 'Sunshine brightens the classroom each morning.',
    exampleKo: '햇빛은 매일 아침 교실을 밝게 한다.',
  ),
  _g(
    'darken',
    '어둡게 하다, 어두워지다',
    priority: 2,
    structureKo: 'dark(어두운) + en(~하게 하다) = 어둡게 하다',
    parts: [
      {'form': 'dark', 'role': 'root', 'meaning_ko': '어두운'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('dim', '흐리게 하다'), ('blacken', '검게 하다')],
    ants: [('brighten', '밝게 하다'), ('lighten', '밝게 하다')],
    ex: 'Clouds darken the sky before the storm.',
    exampleKo: '구름은 폭풍 전에 하늘을 어둡게 한다.',
  ),
  _g(
    'lighten',
    '가볍게 하다, 밝게 하다',
    priority: 2,
    structureKo: 'light(가벼운·밝은) + en(~하게 하다) = 가볍게·밝게 하다',
    parts: [
      {'form': 'light', 'role': 'root', 'meaning_ko': '가벼운, 밝은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('brighten', '밝게 하다'), ('ease', '완화하다')],
    ants: [('darken', '어둡게 하다'), ('burden', '무겁게 하다')],
    ex: 'Fresh paint lightens the old hallway.',
    exampleKo: '새 페인트는 낡은 복도를 밝게 한다.',
  ),
  _g(
    'thicken',
    '두껍게 하다, 걸쭉해지다',
    priority: 2,
    structureKo: 'thick(두꺼운) + en(~하게 하다) = 두껍게 하다',
    parts: [
      {'form': 'thick', 'role': 'root', 'meaning_ko': '두꺼운'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('solidify', '굳게 하다'), ('concentrate', '농축하다')],
    ants: [('thin', '묽게 하다'), ('dilute', '묽게 하다')],
    ex: 'Cold air thickens the fog near the river.',
    exampleKo: '찬 공기는 강가 근처 안개를 더 짙게 만든다.',
  ),
  _g(
    'loosen',
    '느슨하게 하다, 풀리다',
    priority: 2,
    structureKo: 'loose(헐거운) + en(~하게 하다) = 느슨하게 하다',
    parts: [
      {'form': 'loose', 'role': 'root', 'meaning_ko': '헐거운, 느슨한'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('relax', '풀다'), ('untie', '풀다')],
    ants: [('tighten', '조이다'), ('fasten', '고정하다')],
    ex: 'Workers loosen the bolts before loading the truck.',
    exampleKo: '노동자들은 트럭에 싣기 전에 볼트를 푼다.',
  ),
  _g(
    'tighten',
    '단단히 조이다, 조여지다',
    priority: 2,
    structureKo: 'tight(단단한) + en(~하게 하다) = 단단히 조이다',
    parts: [
      {'form': 'tight', 'role': 'root', 'meaning_ko': '단단한, 꽉 조인'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('fasten', '조이다'), ('secure', '고정하다')],
    ants: [('loosen', '느슨하게 하다'), ('relax', '풀다')],
    ex: 'Runners tighten their shoelaces before the race.',
    exampleKo: '달리기 선수들은 경주 전에 신발 끈을 조인다.',
  ),
  _g(
    'weaken',
    '약하게 하다, 약해지다',
    priority: 1,
    structureKo: 'weak(약한) + en(~하게 하다) = 약하게 하다',
    parts: [
      {'form': 'weak', 'role': 'root', 'meaning_ko': '약한'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('reduce', '약화시키다'), ('undermine', '약화시키다')],
    ants: [('strengthen', '강화하다'), ('fortify', '견고하게 하다')],
    ex: 'Illness weakens the patient for several days.',
    exampleKo: '병은 환자를 며칠 동안 약하게 만든다.',
  ),
  _g(
    'ripen',
    '익다, 익히다',
    priority: 1,
    structureKo: 'ripe(익은) + en(~하게 하다) = 익다',
    parts: [
      {'form': 'ripe', 'role': 'root', 'meaning_ko': '익은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('mature', '숙성되다'), ('mellow', '숙성되다')],
    ants: [('spoil', '상하다'), ('rot', '썩다')],
    ex: 'Tomatoes ripen faster in warm sunlight.',
    exampleKo: '토마토는 따뜻한 햇빛에서 더 빨리 익는다.',
  ),
  _g(
    'flatten',
    '평평하게 하다, 납작해지다',
    priority: 1,
    structureKo: 'flat(평평한) + en(~하게 하다) = 평평하게 하다',
    parts: [
      {'form': 'flat', 'role': 'root', 'meaning_ko': '평평한'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('level', '평평하게 하다'), ('smooth', '평탄하게 하다')],
    ants: [('raise', '올리다'), ('bulge', '부풀다')],
    ex: 'Rollers flatten the dough on the counter.',
    exampleKo: '롤러는 조리대 위 반죽을 평평하게 한다.',
  ),
  _g(
    'broaden',
    '넓히다, 넓어지다',
    priority: 1,
    structureKo: 'broad(넓은) + en(~하게 하다) = 넓히다',
    parts: [
      {'form': 'broad', 'role': 'root', 'meaning_ko': '넓은'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('widen', '넓히다'), ('expand', '확장하다')],
    ants: [('narrow', '좁히다'), ('limit', '제한하다')],
    ex: 'Travel broadens your view of the world.',
    exampleKo: '여행은 세상에 대한 시야를 넓힌다.',
  ),
  _g(
    'lengthen',
    '길게 하다, 길어지다',
    priority: 1,
    structureKo: 'long(긴) + en(~하게 하다) = 길게 하다',
    parts: [
      {'form': 'long', 'role': 'root', 'meaning_ko': '긴'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~해지다'},
    ],
    syns: [('extend', '늘리다'), ('prolong', '연장하다')],
    ants: [('shorten', '짧게 하다'), ('cut', '줄이다')],
    ex: 'Dancers lengthen their steps during practice.',
    exampleKo: '무용수들은 연습 중에 걸음을 길게 한다.',
  ),
  _g(
    'hasten',
    '서두르다, 재촉하다',
    priority: 1,
    structureKo: 'haste(서두름) + en(~하게 하다) = 서두르다',
    parts: [
      {'form': 'haste', 'role': 'root', 'meaning_ko': '서두름, 급함'},
      {'form': 'en', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('hurry', '서두르다'), ('rush', '재촉하다'), ('accelerate', '빠르게 하다')],
    ants: [('delay', '지연시키다'), ('slow', '늦추다')],
    ex: 'Urgent news hastens their decision.',
    exampleKo: '긴급한 소식은 그들의 결정을 재촉한다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'widen': _ClozeCfg(
    blank: 'widen',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'widens', 'past': 'widened'},
  ),
  'deepen': _ClozeCfg(
    blank: 'deepens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'deepens', 'past': 'deepened'},
  ),
  'soften': _ClozeCfg(
    blank: 'softens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'softens', 'past': 'softened'},
  ),
  'strengthen': _ClozeCfg(
    blank: 'strengthens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'strengthens', 'past': 'strengthened'},
  ),
  'shorten': _ClozeCfg(
    blank: 'shorten',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'shortens', 'past': 'shortened'},
  ),
  'sharpen': _ClozeCfg(
    blank: 'sharpen',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'sharpens', 'past': 'sharpened'},
  ),
  'brighten': _ClozeCfg(
    blank: 'brightens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'brightens', 'past': 'brightened'},
  ),
  'darken': _ClozeCfg(
    blank: 'darken',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'darkens', 'past': 'darkened'},
  ),
  'lighten': _ClozeCfg(
    blank: 'lightens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'lightens', 'past': 'lightened'},
  ),
  'thicken': _ClozeCfg(
    blank: 'thickens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'thickens', 'past': 'thickened'},
  ),
  'loosen': _ClozeCfg(
    blank: 'loosen',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'loosens', 'past': 'loosened'},
  ),
  'tighten': _ClozeCfg(
    blank: 'tighten',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'tightens', 'past': 'tightened'},
  ),
  'weaken': _ClozeCfg(
    blank: 'weakens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'weakens', 'past': 'weakened'},
  ),
  'ripen': _ClozeCfg(
    blank: 'ripen',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'ripens', 'past': 'ripened'},
  ),
  'flatten': _ClozeCfg(
    blank: 'flatten',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'flattens', 'past': 'flattened'},
  ),
  'broaden': _ClozeCfg(
    blank: 'broadens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'broadens', 'past': 'broadened'},
  ),
  'lengthen': _ClozeCfg(
    blank: 'lengthen',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'lengthens', 'past': 'lengthened'},
  ),
  'hasten': _ClozeCfg(
    blank: 'hastens',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'hastens', 'past': 'hastened'},
  ),
};