// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ous 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -ous 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ous',
      'meaning_ko': '~의 성질을 가진, ~한',
      'note_ko':
          "-ous는 '~의 성질을 가진(having the quality of)'는 뜻의 형용사 접미어입니다. "
          'danger→dangerous(위험한), fame→famous(유명한), nerve→nervous(불안한)처럼 '
          '명사·라틴어 어근 뒤에 붙어 성질이나 상태를 나타냅니다. '
          '연속·종교·야망처럼 -ous로 끝나는 단어는 -ous를 떼고 어근을 보면 뜻을 유추하기 쉽습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ous',
        'grade': 'middle',
        'name_ko': '-ous 접미어',
        'name_en': 'Suffix -ous',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ous_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ous suffix groups to $path');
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
    'dangerous',
    '위험한',
    priority: 3,
    structureKo: 'danger(위험) + -ous(~의 성질을 가진) = 위험한',
    parts: [
      {'form': 'danger', 'role': 'root', 'meaning_ko': '위험'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('risky', '위험한'), ('hazardous', '위험한')],
    ants: [('safe', '안전한'), ('harmless', '해가 없는')],
    ex: 'Swimming in the river is dangerous after heavy rain.',
    exampleKo: '폭우 뒤 강에서 수영하는 것은 위험하다.',
  ),
  _g(
    'famous',
    '유명한',
    priority: 3,
    structureKo: 'fame(명성) + -ous(~의 성질을 가진) = 유명한',
    parts: [
      {'form': 'fame', 'role': 'root', 'meaning_ko': '명성, 이름'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('well-known', '잘 알려진'), ('renowned', '저명한')],
    ants: [('unknown', '알려지지 않은'), ('obscure', '무명한')],
    ex: 'The famous singer gave a concert in our city.',
    exampleKo: '유명한 가수가 우리 도시에서 콘서트를 열었다.',
  ),
  _g(
    'generous',
    '관대한, 너그러운',
    priority: 3,
    structureKo: 'gener(품격) + -ous(~의 성질을 가진) = 관대한',
    parts: [
      {'form': 'gener', 'role': 'root', 'meaning_ko': '품격, 태생'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('kind', '친절한'), ('giving', '베푸는')],
    ants: [('stingy', '인색한'), ('selfish', '이기적인')],
    ex: 'My generous neighbor shared fruit from her garden.',
    exampleKo: '관대한 이웃이 정원의 과일을 나누어 주었다.',
  ),
  _g(
    'nervous',
    '불안한, 초조한',
    priority: 3,
    structureKo: 'nerv(신경) + -ous(~의 성질을 가진) = 불안한',
    parts: [
      {'form': 'nerv', 'role': 'root', 'meaning_ko': '신경'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('anxious', '불안한'), ('worried', '걱정하는')],
    ants: [('calm', '차분한'), ('relaxed', '편안한')],
    ex: 'She felt nervous before her first speech.',
    exampleKo: '그녀는 첫 연설 전에 불안함을 느꼈다.',
  ),
  _g(
    'curious',
    '호기심 많은, 궁금한',
    priority: 3,
    structureKo: 'curi(호기심) + -ous(~의 성질을 가진) = 호기심 많은',
    parts: [
      {'form': 'curi', 'role': 'root', 'meaning_ko': '호기심, 돌봄'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('inquisitive', '호기심 많은'), ('eager', '열망하는')],
    ants: [('indifferent', '무관심한'), ('apathetic', '냉담한')],
    ex: 'The curious students asked many questions.',
    exampleKo: '호기심 많은 학생들이 많은 질문을 했다.',
  ),
  _g(
    'serious',
    '진지한, 심각한',
    priority: 3,
    structureKo: 'seri(진지함) + -ous(~의 성질을 가진) = 진지한',
    parts: [
      {'form': 'seri', 'role': 'root', 'meaning_ko': '진지함, 엄숙함'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('grave', '심각한'), ('earnest', '진지한')],
    ants: [('trivial', '사소한'), ('playful', '장난스러운')],
    ex: 'The doctor said it was a serious problem.',
    exampleKo: '의사는 그것이 심각한 문제라고 말했다.',
  ),
  _g(
    'enormous',
    '거대한, 막대한',
    priority: 2,
    structureKo: 'enorm(거대함) + -ous(~의 성질을 가진) = 거대한',
    parts: [
      {'form': 'enorm', 'role': 'root', 'meaning_ko': '거대함, 이례적'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('huge', '거대한'), ('immense', '막대한')],
    ants: [('tiny', '아주 작은'), ('small', '작은')],
    ex: 'An enormous whale appeared near the coast.',
    exampleKo: '거대한 고래가 해안 근처에 나타났다.',
  ),
  _g(
    'fabulous',
    '환상적인, 굉장한',
    priority: 2,
    structureKo: 'fabul(신화, 이야기) + -ous(~의 성질을 가진) = 환상적인',
    parts: [
      {'form': 'fabul', 'role': 'root', 'meaning_ko': '신화, 이야기'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('wonderful', '훌륭한'), ('marvelous', '기막힌')],
    ants: [('awful', '지독한'), ('terrible', '끔찍한')],
    ex: 'We had a fabulous vacation on Jeju Island.',
    exampleKo: '우리는 제주도에서 환상적인 휴가를 보냈다.',
  ),
  _g(
    'poisonous',
    '독이 있는, 유독한',
    priority: 2,
    structureKo: 'poison(독) + -ous(~의 성질을 가진) = 독이 있는',
    parts: [
      {'form': 'poison', 'role': 'root', 'meaning_ko': '독'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('toxic', '유독한'), ('venomous', '독이 있는')],
    ants: [('harmless', '해가 없는'), ('safe', '안전한')],
    ex: 'Some mushrooms are poisonous, so do not pick them.',
    exampleKo: '어떤 버섯은 독이 있으니 따지 마세요.',
  ),
  _g(
    'obvious',
    '명백한, 뻔한',
    priority: 2,
    structureKo: 'obvi(길, 방해) + -ous(~의 성질을 가진) = 명백한',
    parts: [
      {'form': 'obvi', 'role': 'root', 'meaning_ko': '길, 방해, 눈앞'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('clear', '분명한'), ('evident', '명백한')],
    ants: [('unclear', '불분명한'), ('hidden', '숨겨진')],
    ex: 'It was obvious that he had studied hard.',
    exampleKo: '그가 열심히 공부했다는 것은 명백했다.',
  ),
  _g(
    'religious',
    '종교적인, 신앙심 깊은',
    priority: 2,
    structureKo: 'religi(종교) + -ous(~의 성질을 가진) = 종교적인',
    parts: [
      {'form': 'religi', 'role': 'root', 'meaning_ko': '종교, 신앙'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('devout', '독실한'), ('spiritual', '영적인')],
    ants: [('secular', '세속적인'), ('irreligious', '종교 없는')],
    ex: 'They visited a religious temple during the trip.',
    exampleKo: '그들은 여행 중 종교적인 사원을 방문했다.',
  ),
  _g(
    'continuous',
    '연속적인, 끊임없는',
    priority: 2,
    structureKo: 'continu(연속) + -ous(~의 성질을 가진) = 연속적인',
    parts: [
      {'form': 'continu', 'role': 'root', 'meaning_ko': '연속, 이어짐'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('constant', '끊임없는'), ('uninterrupted', '끊기지 않는')],
    ants: [('intermittent', '간헐적인'), ('sporadic', '산발적인')],
    ex: 'The continuous rain flooded the streets.',
    exampleKo: '끊임없는 비가 거리를 침수시켰다.',
  ),
  _g(
    'ambitious',
    '야심 찬, 포부 있는',
    priority: 1,
    structureKo: 'ambit(야망) + -ous(~의 성질을 가진) = 야심 찬',
    parts: [
      {'form': 'ambit', 'role': 'root', 'meaning_ko': '야망, 돌림'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('driven', '의욕 있는'), ('determined', '결단력 있는')],
    ants: [('unambitious', '야망 없는'), ('lazy', '게으른')],
    ex: 'The ambitious student planned to become a scientist.',
    exampleKo: '야심 찬 학생은 과학자가 되기로 계획했다.',
  ),
  _g(
    'cautious',
    '조심스러운, 신중한',
    priority: 1,
    structureKo: 'caut(조심) + -ous(~의 성질을 가진) = 조심스러운',
    parts: [
      {'form': 'caut', 'role': 'root', 'meaning_ko': '조심, 경계'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('careful', '조심하는'), ('wary', '경계하는')],
    ants: [('careless', '부주의한'), ('reckless', '무모한')],
    ex: 'Be cautious when you walk on icy roads.',
    exampleKo: '얼음길을 걸을 때는 조심하세요.',
  ),
  _g(
    'glorious',
    '영광스러운, 찬란한',
    priority: 1,
    structureKo: 'glor(영광) + -ous(~의 성질을 가진) = 영광스러운',
    parts: [
      {'form': 'glor', 'role': 'root', 'meaning_ko': '영광, 찬란함'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('splendid', '찬란한'), ('magnificent', '웅장한')],
    ants: [('shameful', '수치스러운'), ('dull', '칙칙한')],
    ex: 'The team won a glorious victory in the final.',
    exampleKo: '그 팀은 결승전에서 영광스러운 승리를 거두었다.',
  ),
  _g(
    'victorious',
    '승리한, 이긴',
    priority: 1,
    structureKo: 'victor(승리) + -ious(~의 성질을 가진) = 승리한',
    parts: [
      {'form': 'victor', 'role': 'root', 'meaning_ko': '승리'},
      {'form': 'ious', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('triumphant', '의기양양한'), ('winning', '이기는')],
    ants: [('defeated', '패배한'), ('losing', '지는')],
    ex: 'The victorious team waved to the cheering crowd.',
    exampleKo: '승리한 팀이 환호하는 관중에게 손을 흔들었다.',
  ),
  _g(
    'mysterious',
    '신비로운, 불가사의한',
    priority: 1,
    structureKo: 'myster(신비) + -ous(~의 성질을 가진) = 신비로운',
    parts: [
      {'form': 'myster', 'role': 'root', 'meaning_ko': '신비, 비밀'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('puzzling', '수수께끼 같은'), ('strange', '이상한')],
    ants: [('clear', '분명한'), ('obvious', '명백한')],
    ex: 'A mysterious light appeared over the mountain.',
    exampleKo: '산 위에 신비로운 빛이 나타났다.',
  ),
  _g(
    'nutritious',
    '영양가 있는, 유익한',
    priority: 1,
    structureKo: 'nutrit(영양) + -ous(~의 성질을 가진) = 영양가 있는',
    parts: [
      {'form': 'nutrit', 'role': 'root', 'meaning_ko': '영양, 양육'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~의 성질을 가진'},
    ],
    syns: [('healthy', '건강한'), ('nourishing', '영양을 주는')],
    ants: [('unhealthy', '건강에 해로운'), ('unwholesome', '영양가 없는')],
    ex: 'A nutritious breakfast helps students focus in class.',
    exampleKo: '영양가 있는 아침 식사는 학생들이 수업에 집중하도록 돕는다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'dangerous': _ClozeCfg(
    blank: 'dangerous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dangerous'},
  ),
  'famous': _ClozeCfg(
    blank: 'famous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'famous'},
  ),
  'generous': _ClozeCfg(
    blank: 'generous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'generous'},
  ),
  'nervous': _ClozeCfg(
    blank: 'nervous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nervous'},
  ),
  'curious': _ClozeCfg(
    blank: 'curious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'curious'},
  ),
  'serious': _ClozeCfg(
    blank: 'serious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'serious'},
  ),
  'enormous': _ClozeCfg(
    blank: 'enormous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'enormous'},
  ),
  'fabulous': _ClozeCfg(
    blank: 'fabulous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'fabulous'},
  ),
  'poisonous': _ClozeCfg(
    blank: 'poisonous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'poisonous'},
  ),
  'obvious': _ClozeCfg(
    blank: 'obvious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'obvious'},
  ),
  'religious': _ClozeCfg(
    blank: 'religious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'religious'},
  ),
  'continuous': _ClozeCfg(
    blank: 'continuous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'continuous'},
  ),
  'ambitious': _ClozeCfg(
    blank: 'ambitious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'ambitious'},
  ),
  'cautious': _ClozeCfg(
    blank: 'cautious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'cautious'},
  ),
  'glorious': _ClozeCfg(
    blank: 'glorious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'glorious'},
  ),
  'victorious': _ClozeCfg(
    blank: 'victorious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'victorious'},
  ),
  'mysterious': _ClozeCfg(
    blank: 'mysterious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mysterious'},
  ),
  'nutritious': _ClozeCfg(
    blank: 'nutritious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nutritious'},
  ),
};