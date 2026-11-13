// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ary/-ory 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': ess['pos'] as String,
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -ary/-ory 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ary / -ory',
      'meaning_ko': '~의, ~와 관련된, 장소·명사',
      'note_ko':
          "-ary/-ory는 '~의, ~와 관련된(of, relating to)'는 형용사나 "
          "'~하는 사람·장소'를 나타내는 명사 접미어입니다. "
          'prim→primary(주요한), necess→necessary(필요한), libr→library(도서관)처럼 '
          '어근 뒤에 붙어 성질·관계를 나타내거나, '
          'dict→dictionary(사전), terr→territory(영토)처럼 '
          '장소·모음·직책 등의 명사를 만들기도 합니다. '
          '철자는 어근에 따라 -ary와 -ory로 달라집니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ary',
        'grade': 'middle',
        'name_ko': '-ary/-ory 접미어',
        'name_en': 'Suffix -ary / -ory',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ary_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ary/-ory suffix groups to $path');
}

Map<String, dynamic> _attachCloze(Map<String, dynamic> g) {
  final ess = (g['essential'] as Map).cast<String, dynamic>();
  final en = ess['en'] as String;
  final ex = g['mainExample'] as String;
  final cfg = _clozeFor[en]!;
  final blank = cfg.blank;
  final sentence = ex.replaceAll(RegExp('\\b$blank\\b', caseSensitive: false), '_____');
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
  String pos = 'adjective',
  required String structureKo,
  required List<Map<String, String>> parts,
  required List<(String, String)> syns,
  required List<(String, String)> ants,
  required String ex,
  required String exampleKo,
}) {
  return {
    'essential': {'en': en, 'ko': ko, 'priority': priority, 'pos': pos},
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
    'primary',
    '주요한, 기본의',
    priority: 3,
    structureKo: 'prim(첫째) + -ary(~의) = 주요한',
    parts: [
      {'form': 'prim', 'role': 'root', 'meaning_ko': '첫째, 기본'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('main', '주요한'), ('chief', '주된')],
    ants: [('secondary', '부차적인'), ('minor', '사소한')],
    ex: 'Red, blue, and yellow are the three primary colors.',
    exampleKo: '빨강, 파랑, 노랑은 세 가지 원색이다.',
  ),
  _g(
    'necessary',
    '필요한',
    priority: 3,
    structureKo: 'necess(필요) + -ary(~의) = 필요한',
    parts: [
      {'form': 'necess', 'role': 'root', 'meaning_ko': '필요'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('essential', '필수적인'), ('required', '필요한')],
    ants: [('unnecessary', '불필요한'), ('optional', '선택적인')],
    ex: 'Good sleep is necessary for healthy growth.',
    exampleKo: '충분한 수면은 건강한 성장에 필요하다.',
  ),
  _g(
    'dictionary',
    '사전',
    priority: 3,
    pos: 'noun',
    structureKo: 'dict(단어) + -ary(모음·장소) = 사전',
    parts: [
      {'form': 'dict', 'role': 'root', 'meaning_ko': '말하다, 단어'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '모음·장소'},
    ],
    syns: [('wordbook', '단어장'), ('glossary', '용어집')],
    ants: [('illiteracy', '문맹'), ('ignorance', '무지')],
    ex: 'I looked up the new word in my English dictionary.',
    exampleKo: '영어 사전에서 그 새 단어를 찾아보았다.',
  ),
  _g(
    'elementary',
    '기초의, 초등의',
    priority: 3,
    structureKo: 'element(기본 요소) + -ary(~의) = 기초의',
    parts: [
      {'form': 'element', 'role': 'root', 'meaning_ko': '기본 요소'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('basic', '기초의'), ('fundamental', '기본적인')],
    ants: [('advanced', '고급의'), ('complex', '복잡한')],
    ex: 'We reviewed elementary math skills before the midterm exam.',
    exampleKo: '중간고사 전에 기초 수학 실력을 복습했다.',
  ),
  _g(
    'temporary',
    '일시적인, 임시의',
    priority: 3,
    structureKo: 'tempor(시간) + -ary(~의) = 일시적인',
    parts: [
      {'form': 'tempor', 'role': 'root', 'meaning_ko': '시간'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('brief', '잠깐의'), ('short', '짧은')],
    ants: [('permanent', '영구적인'), ('lasting', '지속적인')],
    ex: 'The school set up a temporary classroom during renovation.',
    exampleKo: '학교는 리모델링 동안 임시 교실을 마련했다.',
  ),
  _g(
    'library',
    '도서관',
    priority: 3,
    pos: 'noun',
    structureKo: 'libr(책) + -ary(장소) = 도서관',
    parts: [
      {'form': 'libr', 'role': 'root', 'meaning_ko': '책'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '장소·모음'},
    ],
    syns: [('bookroom', '책방'), ('archive', '기록 보관소')],
    ants: [('destruction', '파괴'), ('neglect', '방치')],
    ex: 'Students borrowed science books from the school library.',
    exampleKo: '학생들은 학교 도서관에서 과학 책을 빌렸다.',
  ),
  _g(
    'literary',
    '문학의',
    priority: 2,
    structureKo: 'liter(글) + -ary(~의) = 문학의',
    parts: [
      {'form': 'liter', 'role': 'root', 'meaning_ko': '글, 문학'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('written', '문장의'), ('poetic', '시적인')],
    ants: [('scientific', '과학적인'), ('technical', '기술적인')],
    ex: 'The literary club meets every Wednesday after school.',
    exampleKo: '문학 동아리는 매주 수요일 방과 후에 모인다.',
  ),
  _g(
    'military',
    '군사의',
    priority: 2,
    structureKo: 'milit(군대) + -ary(~의) = 군사의',
    parts: [
      {'form': 'milit', 'role': 'root', 'meaning_ko': '군대, 병사'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('armed', '무장한'), ('defensive', '방어의')],
    ants: [('civilian', '민간의'), ('peaceful', '평화로운')],
    ex: 'Our class visited a military museum on the field trip.',
    exampleKo: '우리 반은 현장 학습에서 군사 박물관을 방문했다.',
  ),
  _g(
    'secondary',
    '부차적인, 중등의',
    priority: 2,
    structureKo: 'second(둘째) + -ary(~의) = 부차적인',
    parts: [
      {'form': 'second', 'role': 'root', 'meaning_ko': '둘째, 다음'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('minor', '부수적인'), ('subordinate', '종속적인')],
    ants: [('primary', '주요한'), ('main', '주된')],
    ex: 'Art is a secondary subject in our weekly schedule.',
    exampleKo: '미술은 우리 주간 시간표에서 부차적 과목이다.',
  ),
  _g(
    'vocabulary',
    '어휘',
    priority: 2,
    pos: 'noun',
    structureKo: 'voc(말) + -ary(모음) = 어휘',
    parts: [
      {'form': 'voc', 'role': 'root', 'meaning_ko': '말, 소리'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '모음·장소'},
    ],
    syns: [('lexicon', '어휘집'), ('lexis', '어휘')],
    ants: [('illiteracy', '문맹'), ('ignorance', '무지')],
    ex: 'Reading novels helps students expand their vocabulary.',
    exampleKo: '소설을 읽으면 학생들의 어휘력이 늘어난다.',
  ),
  _g(
    'voluntary',
    '자발적인, 자원봉사의',
    priority: 2,
    structureKo: 'volunt(자발) + -ary(~의) = 자발적인',
    parts: [
      {'form': 'volunt', 'role': 'root', 'meaning_ko': '자발, 의지'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('optional', '선택적인'), ('willing', '자원하는')],
    ants: [('compulsory', '의무적인'), ('forced', '강제된')],
    ex: 'Joining the beach cleanup team is completely voluntary.',
    exampleKo: '해변 청소 팀 가입은 전적으로 자발적이다.',
  ),
  _g(
    'territory',
    '영토, 지역',
    priority: 2,
    pos: 'noun',
    structureKo: 'terr(땅) + -ory(장소) = 영토',
    parts: [
      {'form': 'terr', 'role': 'root', 'meaning_ko': '땅, 토지'},
      {'form': 'ory', 'role': 'suffix', 'meaning_ko': '장소·모음'},
    ],
    syns: [('region', '지역'), ('area', '구역')],
    ants: [('wilderness', '황야'), ('void', '공허')],
    ex: 'Each team defended its territory in the map quiz game.',
    exampleKo: '각 팀은 지도 퀴즈 게임에서 자기 영역을 지켰다.',
  ),
  _g(
    'customary',
    '관습적인, 관례적인',
    priority: 1,
    structureKo: 'custom(관습) + -ary(~의) = 관습적인',
    parts: [
      {'form': 'custom', 'role': 'root', 'meaning_ko': '관습, 풍습'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('traditional', '전통적인'), ('usual', '통상적인')],
    ants: [('unusual', '특이한'), ('rare', '드문')],
    ex: 'It is customary to bow when greeting teachers in Korea.',
    exampleKo: '한국에서는 선생님께 인사할 때 고개를 숙이는 것이 관습이다.',
  ),
  _g(
    'contemporary',
    '현대의, 동시대의',
    priority: 1,
    structureKo: 'con(함께) + tempor(시간) + -ary(~의) = 현대의',
    parts: [
      {'form': 'con', 'role': 'root', 'meaning_ko': '함께'},
      {'form': 'tempor', 'role': 'root', 'meaning_ko': '시간'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('modern', '현대의'), ('current', '현재의')],
    ants: [('ancient', '고대의'), ('historical', '역사적인')],
    ex: 'The art class studied contemporary Korean painters.',
    exampleKo: '미술 수업에서 현대 한국 화가들을 공부했다.',
  ),
  _g(
    'anniversary',
    '기념일',
    priority: 1,
    pos: 'noun',
    structureKo: 'ann(년) + vers(돌다) + -ary(기념) = 기념일',
    parts: [
      {'form': 'ann', 'role': 'root', 'meaning_ko': '년, 해'},
      {'form': 'vers', 'role': 'root', 'meaning_ko': '돌다'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '기념·모음'},
    ],
    syns: [('celebration', '축하'), ('milestone', '이정표')],
    ants: [('oblivion', '망각'), ('forgetfulness', '잊음')],
    ex: 'Our school celebrated its fiftieth anniversary this spring.',
    exampleKo: '우리 학교는 이번 봄 개교 50주년을 기념했다.',
  ),
  _g(
    'inventory',
    '재고, 목록',
    priority: 1,
    pos: 'noun',
    structureKo: 'invent(오다, 찾다) + -ory(모음) = 재고 목록',
    parts: [
      {'form': 'invent', 'role': 'root', 'meaning_ko': '오다, 찾다'},
      {'form': 'ory', 'role': 'suffix', 'meaning_ko': '모음·장소'},
    ],
    syns: [('stock', '재고'), ('list', '목록')],
    ants: [('shortage', '부족'), ('deficit', '결핍')],
    ex: 'The club leader checked the supply inventory before the trip.',
    exampleKo: '동아리장은 여행 전에 비품 재고를 점검했다.',
  ),
  _g(
    'secretary',
    '비서, 서기',
    priority: 1,
    pos: 'noun',
    structureKo: 'secret(비밀) + -ary(담당자) = 비서',
    parts: [
      {'form': 'secret', 'role': 'root', 'meaning_ko': '비밀'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '담당자·장소'},
    ],
    syns: [('clerk', '서기'), ('assistant', '보조')],
    ants: [('disorganization', '무질서'), ('neglect', '소홀')],
    ex: 'The class secretary recorded the meeting minutes.',
    exampleKo: '학급 서기가 회의록을 기록했다.',
  ),
  _g(
    'documentary',
    '다큐멘터리의, 기록의',
    priority: 1,
    structureKo: 'document(기록) + -ary(~의) = 기록의',
    parts: [
      {'form': 'document', 'role': 'root', 'meaning_ko': '기록, 문서'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, ~와 관련된'},
    ],
    syns: [('factual', '사실적인'), ('recorded', '기록된')],
    ants: [('fictional', '허구의'), ('imaginary', '상상의')],
    ex: 'We watched a documentary about ocean pollution in science class.',
    exampleKo: '과학 수업에서 해양 오염에 관한 다큐멘터리를 봤다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'primary': _ClozeCfg(
    blank: 'primary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'primary'},
  ),
  'necessary': _ClozeCfg(
    blank: 'necessary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'necessary'},
  ),
  'dictionary': _ClozeCfg(
    blank: 'dictionary',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'dictionary'},
  ),
  'elementary': _ClozeCfg(
    blank: 'elementary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'elementary'},
  ),
  'temporary': _ClozeCfg(
    blank: 'temporary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'temporary'},
  ),
  'library': _ClozeCfg(
    blank: 'library',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'library'},
  ),
  'literary': _ClozeCfg(
    blank: 'literary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'literary'},
  ),
  'military': _ClozeCfg(
    blank: 'military',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'military'},
  ),
  'secondary': _ClozeCfg(
    blank: 'secondary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'secondary'},
  ),
  'vocabulary': _ClozeCfg(
    blank: 'vocabulary',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'vocabulary'},
  ),
  'voluntary': _ClozeCfg(
    blank: 'voluntary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'voluntary'},
  ),
  'territory': _ClozeCfg(
    blank: 'territory',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'territory'},
  ),
  'customary': _ClozeCfg(
    blank: 'customary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'customary'},
  ),
  'contemporary': _ClozeCfg(
    blank: 'contemporary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'contemporary'},
  ),
  'anniversary': _ClozeCfg(
    blank: 'anniversary',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'anniversary'},
  ),
  'inventory': _ClozeCfg(
    blank: 'inventory',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inventory'},
  ),
  'secretary': _ClozeCfg(
    blank: 'secretary',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'secretary'},
  ),
  'documentary': _ClozeCfg(
    blank: 'documentary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'documentary'},
  ),
};