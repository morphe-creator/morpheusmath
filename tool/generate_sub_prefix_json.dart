// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 sub- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 sub- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'sub-',
      'meaning_ko': '아래, 밑 / 부차적인, 하위의',
      'note_ko':
          "sub-는 라틴어 'under'에서 왔으며, "
          'marine→submarine(바다 아래), title→subtitle(부제)처럼 '
          '위치가 아래이거나 차순위·하위임을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_sub',
        'grade': 'middle',
        'name_ko': 'sub- 접두어',
        'name_en': 'Prefix sub-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_sub_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} sub- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'subtract',
  'submerge',
  'substitute',
  'subdivide',
  'subdue',
  'subcontract',
};

const _nouns = {
  'submarine',
  'subway',
  'subtitle',
  'subgroup',
  'subtopic',
  'subculture',
  'subsoil',
  'subheading',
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
    'submarine',
    '잠수함',
    structureKo: 'sub(아래) + marine(바다의) = 바다 아래 = 잠수함',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'marine', 'role': 'root', 'meaning_ko': '바다의'},
    ],
    syns: [('sub', '잠수함'), ('underwater vessel', '수중 함정')],
    ants: [('surface ship', '수상 함정')],
    ex: 'The submarine dived deep into the cold ocean.',
    exampleKo: '잠수함은 차가운 바다 깊숙이 잠수했다.',
  ),
  _g(
    'subway',
    '지하철',
    structureKo: 'sub(아래) + way(길) = 땅 아래 길 = 지하철',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'way', 'role': 'root', 'meaning_ko': '길'},
    ],
    syns: [('metro', '지하철'), ('underground', '지하철')],
    ants: [('bus', '버스'), ('taxi', '택시')],
    ex: 'We took the subway to the science museum.',
    exampleKo: '우리는 과학 박물관까지 지하철을 탔다.',
  ),
  _g(
    'subtitle',
    '자막, 부제',
    structureKo: 'sub(부차적) + title(제목) = 부가 제목 = 자막, 부제',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '부차적, 아래'},
      {'form': 'title', 'role': 'root', 'meaning_ko': '제목'},
    ],
    syns: [('caption', '자막'), ('secondary title', '부제')],
    ants: [('main title', '본제목')],
    ex: 'Turn on the subtitles if the dialogue is hard to hear.',
    exampleKo: '대사가 잘 안 들리면 자막을 켜세요.',
  ),
  _g(
    'subtract',
    '빼다',
    structureKo: 'sub(아래로) + tract(끌다) = 아래로 끌어 빼다 = 빼다',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래로, 빼다'},
      {'form': 'tract', 'role': 'root', 'meaning_ko': '끌다'},
    ],
    syns: [('take away', '빼다'), ('deduct', '공제하다'), ('minus', '빼다')],
    ants: [('add', '더하다'), ('plus', '더하다'), ('increase', '늘리다')],
    ex: 'Subtract twelve from twenty to get eight.',
    exampleKo: '이십에서 십이를 빼면 팔이 된다.',
  ),
  _g(
    'submerge',
    '잠수하다, 물에 잠기다',
    structureKo: 'sub(아래) + merge(가라앉다) = 아래로 가라앉다 = 잠수하다',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'merge', 'role': 'root', 'meaning_ko': '가라앉다, 잠기다'},
    ],
    syns: [('sink', '가라앉다'), ('dive', '잠수하다'), ('immerse', '잠기다')],
    ants: [('surface', '수면에 오르다'), ('float', '뜨다'), ('emerge', '나오다')],
    ex: 'The boat began to submerge during the storm.',
    exampleKo: '폭풍 동안 그 배는 물에 잠기기 시작했다.',
  ),
  _g(
    'substitute',
    '대체하다, 대리하다 / 대용품',
    structureKo: 'sub(대신) + stitute(놓다) = 대신 놓다 = 대체하다',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '대신, 아래'},
      {'form': 'stitute', 'role': 'root', 'meaning_ko': '놓다, 세우다'},
    ],
    syns: [('replace', '대체하다'), ('swap', '바꾸다'), ('stand in', '대리하다')],
    ants: [('keep', '유지하다'), ('retain', '보유하다')],
    ex: 'The coach asked me to substitute for the injured player.',
    exampleKo: '코치는 부상당한 선수를 대신해 나가라고 했다.',
  ),
  _g(
    'subdivide',
    '세분하다, 더 나누다',
    structureKo: 'sub(더 작게) + divide(나누다) = 더 나누다 = 세분하다',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '더 작게, 하위'},
      {'form': 'divide', 'role': 'root', 'meaning_ko': '나누다'},
    ],
    syns: [('split', '나누다'), ('break down', '분해하다'), ('section', '구획하다')],
    ants: [('combine', '합치다'), ('merge', '합병하다'), ('unite', '통합하다')],
    ex: 'The teacher asked us to subdivide the topic into three parts.',
    exampleKo: '선생님은 그 주제를 세 부분으로 나누라고 하셨다.',
  ),
  _g(
    'substandard',
    '기준 이하의, 불량의',
    structureKo: 'sub(아래) + standard(기준) = 기준 아래 = 기준 이하의',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래, 미만'},
      {'form': 'standard', 'role': 'root', 'meaning_ko': '기준'},
    ],
    syns: [('inferior', '질이 낮은'), ('poor', '나쁜'), ('below par', '기준 이하의')],
    ants: [('standard', '표준의'), ('excellent', '우수한'), ('quality', '양질의')],
    ex: 'The inspector rejected the substandard parts.',
    exampleKo: '검사관은 기준 이하의 부품을 반려했다.',
  ),
  _g(
    'subdue',
    '굴복시키다, 억제하다',
    structureKo: 'sub(아래) + due(놓이다) = 아래로 누르다 = 굴복시키다',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'due', 'role': 'root', 'meaning_ko': '놓이다'},
    ],
    syns: [('conquer', '정복하다'), ('suppress', '억제하다'), ('control', '제압하다')],
    ants: [('release', '풀어주다'), ('free', '해방하다'), ('surrender', '항복하다')],
    ex: 'Firefighters worked hard to subdue the forest fire.',
    exampleKo: '소방관들은 산불을 진압하기 위해 힘썼다.',
  ),
  _g(
    'subgroup',
    '소그룹, 하위 집단',
    structureKo: 'sub(하위) + group(집단) = 하위 집단 = 소그룹',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '하위'},
      {'form': 'group', 'role': 'root', 'meaning_ko': '집단'},
    ],
    syns: [('small group', '소그룹'), ('team', '팀'), ('division', '분과')],
    ants: [('whole group', '전체 집단'), ('main group', '주 그룹')],
    ex: 'Each subgroup presented one part of the project.',
    exampleKo: '각 소그룹은 프로젝트의 한 부분을 발표했다.',
  ),
  _g(
    'subtopic',
    '하위 주제, 소주제',
    structureKo: 'sub(하위) + topic(주제) = 하위 주제',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '하위'},
      {'form': 'topic', 'role': 'root', 'meaning_ko': '주제'},
    ],
    syns: [('section', '항목'), ('branch topic', '분기 주제')],
    ants: [('main topic', '주제'), ('theme', '큰 주제')],
    ex: 'Climate change is a subtopic in our science report.',
    exampleKo: '기후 변화는 우리 과학 보고서의 하위 주제이다.',
  ),
  _g(
    'subzero',
    '영하의, 영도 이하의',
    structureKo: 'sub(아래) + zero(영) = 영 아래 = 영하의',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'zero', 'role': 'root', 'meaning_ko': '영(0)'},
    ],
    syns: [('below freezing', '영하의'), ('freezing', '꽁꽁 언')],
    ants: [('above zero', '영상의'), ('warm', '따뜻한')],
    ex: 'Subzero temperatures froze the lake overnight.',
    exampleKo: '영하의 기온이 하룻밤 사이 호수를 얼렸다.',
  ),
  _g(
    'subculture',
    '하위 문화, 서브컬처',
    structureKo: 'sub(하위) + culture(문화) = 하위 문화',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '하위'},
      {'form': 'culture', 'role': 'root', 'meaning_ko': '문화'},
    ],
    syns: [('minor culture', '소수 문화'), ('niche culture', '틈새 문화')],
    ants: [('mainstream culture', '주류 문화')],
    ex: 'Skateboarding became a popular youth subculture.',
    exampleKo: '스케이트보드는 인기 있는 청소년 하위 문화가 되었다.',
  ),
  _g(
    'subconscious',
    '잠재의식의, 무의식의',
    structureKo: 'sub(아래) + conscious(의식의) = 의식 아래 = 잠재의식의',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'conscious', 'role': 'root', 'meaning_ko': '의식의'},
    ],
    syns: [('unconscious', '무의식의'), ('hidden', '숨은')],
    ants: [('conscious', '의식적인'), ('aware', '알고 있는')],
    ex: 'Some habits come from our subconscious mind.',
    exampleKo: '어떤 습관은 우리의 잠재의식에서 나온다.',
  ),
  _g(
    'subcontract',
    '하도급을 주다',
    structureKo: 'sub(하위) + contract(계약) = 하위 계약 = 하도급',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '하위'},
      {'form': 'contract', 'role': 'root', 'meaning_ko': '계약'},
    ],
    syns: [('outsource', '외주하다'), ('delegate', '위임하다')],
    ants: [('handle directly', '직접 맡다'), ('keep in-house', '내부 처리하다')],
    ex: 'The builder decided to subcontract the electrical work.',
    exampleKo: '건설업자는 전기 공사를 하도급 주기로 결정했다.',
  ),
  _g(
    'subsoil',
    '심토, 표토 아래의 흙',
    structureKo: 'sub(아래) + soil(흙) = 아래층 흙 = 심토',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'soil', 'role': 'root', 'meaning_ko': '흙'},
    ],
    syns: [('underlayer', '하층'), ('bedrock soil', '심층 토양')],
    ants: [('topsoil', '표토'), ('surface soil', '표층 흙')],
    ex: 'Farmers tested the subsoil before planting trees.',
    exampleKo: '농부들은 나무를 심기 전에 심토를 검사했다.',
  ),
  _g(
    'subheading',
    '소제목, 부제목',
    structureKo: 'sub(부차적) + heading(제목) = 부가 제목 = 소제목',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '부차적'},
      {'form': 'heading', 'role': 'root', 'meaning_ko': '제목'},
    ],
    syns: [('subtitle', '부제'), ('section title', '절 제목')],
    ants: [('main heading', '큰 제목'), ('title', '제목')],
    ex: 'Write a clear subheading for each section of your essay.',
    exampleKo: '에세이의 각 절에 분명한 소제목을 쓰세요.',
  ),
  _g(
    'subordinate',
    '하위의, 부속적인 / 부하',
    structureKo: 'sub(아래) + ordinate(순서를 맞추다) = 순서가 아래 = 하위의',
    parts: [
      {'form': 'sub', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'ordinate', 'role': 'root', 'meaning_ko': '순서, 놓다'},
    ],
    syns: [('junior', '하급의'), ('secondary', '부차적인'), ('lower', '하위의')],
    ants: [('superior', '상급의'), ('chief', '우두머리'), ('main', '주요한')],
    ex: 'A subordinate clause cannot stand alone as a sentence.',
    exampleKo: '종속절은 그 자체로 문장이 될 수 없다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'submarine': _ClozeCfg(
    blank: 'submarine',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'submarine'},
  ),
  'subway': _ClozeCfg(
    blank: 'subway',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'subway'},
  ),
  'subtitle': _ClozeCfg(
    blank: 'subtitles',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'subtitle'},
  ),
  'subtract': _ClozeCfg(
    blank: 'Subtract',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'subtracts', 'past': 'subtracted'},
  ),
  'submerge': _ClozeCfg(
    blank: 'submerge',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'submerges', 'past': 'submerged'},
  ),
  'substitute': _ClozeCfg(
    blank: 'substitute',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'substitutes', 'past': 'substituted'},
  ),
  'subdivide': _ClozeCfg(
    blank: 'subdivide',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'subdivides', 'past': 'subdivided'},
  ),
  'substandard': _ClozeCfg(
    blank: 'substandard',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'substandard'},
  ),
  'subdue': _ClozeCfg(
    blank: 'subdue',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'subdues', 'past': 'subdued'},
  ),
  'subgroup': _ClozeCfg(
    blank: 'subgroup',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'subgroup'},
  ),
  'subtopic': _ClozeCfg(
    blank: 'subtopic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'subtopic'},
  ),
  'subzero': _ClozeCfg(
    blank: 'Subzero',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'subzero'},
  ),
  'subculture': _ClozeCfg(
    blank: 'subculture',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'subculture'},
  ),
  'subconscious': _ClozeCfg(
    blank: 'subconscious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'subconscious'},
  ),
  'subcontract': _ClozeCfg(
    blank: 'subcontract',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'subcontracts', 'past': 'subcontracted'},
  ),
  'subsoil': _ClozeCfg(
    blank: 'subsoil',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'subsoil'},
  ),
  'subheading': _ClozeCfg(
    blank: 'subheading',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'subheading'},
  ),
  'subordinate': _ClozeCfg(
    blank: 'subordinate',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'subordinate'},
  ),
};