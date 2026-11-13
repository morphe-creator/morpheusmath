// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 un- 접두어 단어장 JSON 생성 — re- 접두어와 동일 형식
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
    'description': '중등 un- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'un-',
      'meaning_ko': '아니다, 부정, 반대 / (동작을) 되돌림',
      'note_ko':
          "un-는 'not'의 뜻으로 형용사·명사 앞에 붙어 부정을 나타내거나, "
          '동사 앞에 붙어 pack→unpack처럼 행동을 거꾸로 되돌리는 뜻이 됩니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_un',
        'grade': 'middle',
        'name_ko': 'un- 접두어',
        'name_en': 'Prefix un-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_un_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} un- prefix groups to $path');
}

String _posFor(String en) {
  const verbs = {
    'unlock',
    'unpack',
    'untie',
    'unwrap',
    'unload',
    'uncover',
  };
  return verbs.contains(en) ? 'verb' : 'adjective';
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
    'unhappy',
    '불행한, 슬픈',
    structureKo: 'un(부정) + happy(행복한) = 행복하지 않은 = 불행한, 슬픈',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정, 아니다'},
      {'form': 'happy', 'role': 'root', 'meaning_ko': '행복한'},
    ],
    syns: [('sad', '슬픈'), ('miserable', '비참한'), ('gloomy', '우울한')],
    ants: [('happy', '행복한'), ('cheerful', '쾌활한'), ('joyful', '즐거운')],
    ex: 'He looked unhappy after hearing the bad news.',
    exampleKo: '그는 나쁜 소식을 듣고 슬퍼 보였다.',
  ),
  _g(
    'unfair',
    '불공정한',
    structureKo: 'un(부정) + fair(공정한) = 공정하지 않은 = 불공정한',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'fair', 'role': 'root', 'meaning_ko': '공정한'},
    ],
    syns: [('unjust', '부당한'), ('biased', '편파적인'), ('wrong', '잘못된')],
    ants: [('fair', '공정한'), ('just', '정의로운'), ('equal', '평등한')],
    ex: 'It is unfair to blame only one student for the mistake.',
    exampleKo: '실수에 대해 한 학생만 탓하는 것은 불공정하다.',
  ),
  _g(
    'unable',
    '할 수 없는',
    structureKo: 'un(부정) + able(할 수 있는) = 할 수 없는',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'able', 'role': 'root', 'meaning_ko': '할 수 있는'},
    ],
    syns: [('incapable', '능력 없는'), ('powerless', '무력한')],
    ants: [('able', '할 수 있는'), ('capable', '유능한')],
    ex: 'I was unable to finish the homework on time.',
    exampleKo: '나는 숙제를 제시간에 끝낼 수 없었다.',
  ),
  _g(
    'unknown',
    '알려지지 않은',
    structureKo: 'un(부정) + known(알려진) = 알려지지 않은',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'know', 'role': 'root', 'meaning_ko': '알다'},
      {'form': 'n', 'role': 'suffix', 'meaning_ko': '과거분사/형용사'},
    ],
    syns: [('unfamiliar', '낯선'), ('mysterious', '신비한')],
    ants: [('known', '알려진'), ('familiar', '익숙한'), ('famous', '유명한')],
    ex: 'The cause of the problem is still unknown.',
    exampleKo: '그 문제의 원인은 아직 알려지지 않았다.',
  ),
  _g(
    'unusual',
    '특이한, 드문',
    structureKo: 'un(부정) + usual(보통의) = 보통이 아닌 = 특이한, 드문',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'usual', 'role': 'root', 'meaning_ko': '보통의'},
    ],
    syns: [('rare', '드문'), ('strange', '이상한'), ('uncommon', '흔하지 않은')],
    ants: [('usual', '보통의'), ('common', '흔한'), ('normal', '정상적인')],
    ex: 'We had unusual weather this spring.',
    exampleKo: '우리는 이번 봄에 특이한 날씨를 겪었다.',
  ),
  _g(
    'uncomfortable',
    '불편한',
    structureKo: 'un(부정) + comfortable(편안한) = 편하지 않은 = 불편한',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'comfort', 'role': 'root', 'meaning_ko': '편안함'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '할 수 있는/~한'},
    ],
    syns: [('uneasy', '불안한'), ('awkward', '어색한'), ('painful', '아픈')],
    ants: [('comfortable', '편안한'), ('cozy', '아늑한'), ('relaxed', '편안한')],
    ex: 'These shoes feel uncomfortable after a long walk.',
    exampleKo: '오래 걸은 뒤 이 신발은 불편하게 느껴진다.',
  ),
  _g(
    'unhealthy',
    '건강하지 않은',
    structureKo: 'un(부정) + healthy(건강한) = 건강하지 않은',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'health', 'role': 'root', 'meaning_ko': '건강'},
      {'form': 'y', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('harmful', '해로운'), ('bad', '나쁜')],
    ants: [('healthy', '건강한'), ('nutritious', '영양 있는')],
    ex: 'Eating too much candy is unhealthy.',
    exampleKo: '사탕을 너무 많이 먹는 것은 건강에 좋지 않다.',
  ),
  _g(
    'unfriendly',
    '불친절한',
    structureKo: 'un(부정) + friendly(친절한) = 친절하지 않은 = 불친절한',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'friend', 'role': 'root', 'meaning_ko': '친구'},
      {'form': 'ly', 'role': 'suffix', 'meaning_ko': '~하게/~한'},
    ],
    syns: [('cold', '차가운'), ('rude', '무례한'), ('hostile', '적대적인')],
    ants: [('friendly', '친절한'), ('kind', '친절한'), ('welcoming', '환영하는')],
    ex: 'The clerk was unfriendly to the customers.',
    exampleKo: '그 점원은 고객들에게 불친절했다.',
  ),
  _g(
    'uncertain',
    '확실하지 않은',
    structureKo: 'un(부정) + certain(확실한) = 확실하지 않은',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'certain', 'role': 'root', 'meaning_ko': '확실한'},
    ],
    syns: [('unsure', '확신 없는'), ('doubtful', '의심스러운'), ('unclear', '불분명한')],
    ants: [('certain', '확실한'), ('sure', '확신하는'), ('confident', '자신 있는')],
    ex: 'I am uncertain about the answer to this question.',
    exampleKo: '나는 이 문제의 답이 확실하지 않다.',
  ),
  _g(
    'unnecessary',
    '불필요한',
    structureKo: 'un(부정) + necessary(필요한) = 필요하지 않은 = 불필요한',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'necessary', 'role': 'root', 'meaning_ko': '필요한'},
    ],
    syns: [('needless', '불필요한'), ('extra', '여분의'), ('redundant', '중복된')],
    ants: [('necessary', '필요한'), ('essential', '필수적인'), ('required', '요구되는')],
    ex: 'Please remove unnecessary details from your report.',
    exampleKo: '보고서에서 불필요한 내용을 삭제해 주세요.',
  ),
  _g(
    'unbelievable',
    '믿을 수 없는',
    structureKo: 'un(부정) + believe(믿다) + able(할 만한) = 믿을 수 없는',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'believe', 'role': 'root', 'meaning_ko': '믿다'},
      {'form': 'able', 'role': 'suffix', 'meaning_ko': '할 만한'},
    ],
    syns: [('incredible', '믿기 어려운'), ('amazing', '놀라운'), ('astonishing', '깜짝 놀라게 하는')],
    ants: [('believable', '믿을 만한'), ('plausible', '그럴듯한'), ('ordinary', '평범한')],
    ex: 'The magician performed an unbelievable trick.',
    exampleKo: '그 마술사는 믿을 수 없는 마술을 보여 주었다.',
  ),
  _g(
    'unlucky',
    '운이 없는',
    structureKo: 'un(부정) + lucky(운이 좋은) = 운이 좋지 않은 = 운이 없는',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '부정'},
      {'form': 'luck', 'role': 'root', 'meaning_ko': '운'},
      {'form': 'y', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('unfortunate', '불운한'), ('hapless', '불행한')],
    ants: [('lucky', '운이 좋은'), ('fortunate', '운이 좋은')],
    ex: 'He was unlucky to miss the school bus this morning.',
    exampleKo: '그는 오늘 아침 학교 버스를 놓쳐 운이 없었다.',
  ),
  _g(
    'unlock',
    '잠금을 풀다',
    structureKo: 'un(되돌림) + lock(잠그다) = 잠금을 거꾸로 풀다 = 잠금을 풀다',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '되돌림, 반대'},
      {'form': 'lock', 'role': 'root', 'meaning_ko': '잠그다'},
    ],
    syns: [('open', '열다'), ('unbolt', '빗장을 풀다')],
    ants: [('lock', '잠그다'), ('shut', '닫다'), ('secure', '고정하다')],
    ex: 'She unlocked the door with a small key.',
    exampleKo: '그녀는 작은 열쇠로 문 잠금을 풀었다.',
  ),
  _g(
    'unpack',
    '(짐을) 풀다',
    structureKo: 'un(되돌림) + pack(싸다) = 싼 것을 거꾸로 풀다 = 짐을 풀다',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '되돌림'},
      {'form': 'pack', 'role': 'root', 'meaning_ko': '싸다, 짐을 싸다'},
    ],
    syns: [('open', '열다'), ('unload', '내리다')],
    ants: [('pack', '싸다'), ('wrap', '싸다'), ('store', '보관하다')],
    ex: 'We unpacked our bags after arriving at the hotel.',
    exampleKo: '우리는 호텔에 도착한 뒤 가방을 풀었다.',
  ),
  _g(
    'untie',
    '(끈을) 풀다',
    structureKo: 'un(되돌림) + tie(묶다) = 묶은 것을 거꾸로 풀다 = 끈을 풀다',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '되돌림'},
      {'form': 'tie', 'role': 'root', 'meaning_ko': '묶다'},
    ],
    syns: [('loosen', '느슨하게 하다'), ('unfasten', '풀다')],
    ants: [('tie', '묶다'), ('fasten', '고정하다'), ('bind', '묶다')],
    ex: 'He untied his shoelaces before taking off his shoes.',
    exampleKo: '그는 신발을 벗기 전에 신발끈을 풀었다.',
  ),
  _g(
    'unwrap',
    '(포장을) 풀다',
    structureKo: 'un(되돌림) + wrap(싸다) = 싼 것을 거꾸로 풀다 = 포장을 풀다',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '되돌림'},
      {'form': 'wrap', 'role': 'root', 'meaning_ko': '싸다'},
    ],
    syns: [('open', '열다'), ('uncover', '덮개를 벗기다')],
    ants: [('wrap', '싸다'), ('cover', '덮다'), ('pack', '싸다')],
    ex: 'The children unwrapped their gifts eagerly.',
    exampleKo: '아이들은 선물 포장을 기대에 차서 풀었다.',
  ),
  _g(
    'unload',
    '(짐을) 내리다',
    structureKo: 'un(되돌림) + load(싣다) = 싣은 것을 거꾸로 내리다 = 짐을 내리다',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '되돌림'},
      {'form': 'load', 'role': 'root', 'meaning_ko': '싣다'},
    ],
    syns: [('remove', '제거하다'), ('take off', '내리다')],
    ants: [('load', '싣다'), ('pack', '싸다'), ('fill', '채우다')],
    ex: 'Workers unloaded boxes from the truck.',
    exampleKo: '일꾼들은 트럭에서 상자를 내렸다.',
  ),
  _g(
    'uncover',
    '덮개를 벗기다, 발견하다',
    structureKo: 'un(되돌림) + cover(덮다) = 덮은 것을 거꾸로 벗기다 = 발견하다',
    parts: [
      {'form': 'un', 'role': 'prefix', 'meaning_ko': '되돌림'},
      {'form': 'cover', 'role': 'root', 'meaning_ko': '덮다'},
    ],
    syns: [('reveal', '드러내다'), ('discover', '발견하다'), ('expose', '노출시키다')],
    ants: [('cover', '덮다'), ('hide', '숨기다'), ('conceal', '감추다')],
    ex: 'Scientists uncovered a new species in the forest.',
    exampleKo: '과학자들은 숲에서 새로운 종을 발견했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'unhappy': _ClozeCfg(
    blank: 'unhappy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unhappy'},
  ),
  'unfair': _ClozeCfg(
    blank: 'unfair',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unfair'},
  ),
  'unable': _ClozeCfg(
    blank: 'unable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'unable'},
  ),
  'unknown': _ClozeCfg(
    blank: 'unknown',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unknown'},
  ),
  'unusual': _ClozeCfg(
    blank: 'unusual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unusual'},
  ),
  'uncomfortable': _ClozeCfg(
    blank: 'uncomfortable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'uncomfortable'},
  ),
  'unhealthy': _ClozeCfg(
    blank: 'unhealthy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unhealthy'},
  ),
  'unfriendly': _ClozeCfg(
    blank: 'unfriendly',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unfriendly'},
  ),
  'uncertain': _ClozeCfg(
    blank: 'uncertain',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'uncertain'},
  ),
  'unnecessary': _ClozeCfg(
    blank: 'unnecessary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'unnecessary'},
  ),
  'unbelievable': _ClozeCfg(
    blank: 'unbelievable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unbelievable'},
  ),
  'unlucky': _ClozeCfg(
    blank: 'unlucky',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'unlucky'},
  ),
  'unlock': _ClozeCfg(
    blank: 'unlocked',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'unlocks', 'past': 'unlocked'},
  ),
  'unpack': _ClozeCfg(
    blank: 'unpacked',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'unpacks', 'past': 'unpacked'},
  ),
  'untie': _ClozeCfg(
    blank: 'untied',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'unties', 'past': 'untied'},
  ),
  'unwrap': _ClozeCfg(
    blank: 'unwrapped',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'unwraps', 'past': 'unwrapped'},
  ),
  'unload': _ClozeCfg(
    blank: 'unloaded',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'unloads', 'past': 'unloaded'},
  ),
  'uncover': _ClozeCfg(
    blank: 'uncovered',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'uncovers', 'past': 'uncovered'},
  ),
};