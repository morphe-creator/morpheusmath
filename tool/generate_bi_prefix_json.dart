// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 bi- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 bi- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'bi-',
      'meaning_ko': '둘, 두 번, 쌍',
      'note_ko':
          "bi-는 'two / twice / double'의 뜻으로, "
          'cycle→bicycle(두 바퀴), lingual→bilingual(두 언어), annual→biannual(연 2회)처럼 '
          '두 개 또는 두 번을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_bi',
        'grade': 'middle',
        'name_ko': 'bi- 접두어',
        'name_en': 'Prefix bi-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_bi_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} bi- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {'bisect', 'bifurcate'};

const _nouns = {
  'bicycle',
  'biplane',
  'biped',
  'bilingualism',
  'bicentennial',
  'binoculars',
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
    'bicycle',
    '자전거',
    structureKo: 'bi(둘) + cycle(바퀴) = 두 바퀴 = 자전거',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'cycle', 'role': 'root', 'meaning_ko': '바퀴, 돌다'},
    ],
    syns: [('bike', '자전거'), ('cycle', '자전거')],
    ants: [('tricycle', '세발자전거'), ('car', '자동차')],
    ex: 'Many students ride a bicycle to school.',
    exampleKo: '많은 학생들이 자전거를 타고 학교에 간다.',
  ),
  _g(
    'bilingual',
    '두 언어의, 이중 언어의',
    structureKo: 'bi(둘) + lingual(언어의) = 두 언어의 = 이중 언어의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'lingual', 'role': 'root', 'meaning_ko': '언어의'},
    ],
    syns: [('two-language', '두 언어'), ('dual-language', '이중 언어')],
    ants: [('monolingual', '단일 언어의')],
    ex: 'The bilingual guide explained the museum in Korean and English.',
    exampleKo: '이중 언어 가이드가 박물관을 한국어와 영어로 설명했다.',
  ),
  _g(
    'biannual',
    '연 2회의, 반년마다의',
    structureKo: 'bi(두 번) + annual(매년의) = 일 년에 두 번 = 연 2회의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '두 번'},
      {'form': 'annual', 'role': 'root', 'meaning_ko': '매년의'},
    ],
    syns: [('twice a year', '연 2회'), ('semiannual', '반기마다의')],
    ants: [('annual', '연 1회의'), ('monthly', '매월의')],
    ex: 'The club holds a biannual science fair in spring and fall.',
    exampleKo: '그 동아리는 봄과 가을에 연 2회 과학 박람회를 연다.',
  ),
  _g(
    'bilateral',
    '양쪽의, 쌍방의',
    structureKo: 'bi(둘) + lateral(옆의) = 양쪽의 = 쌍방의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'lateral', 'role': 'root', 'meaning_ko': '옆의, 측면의'},
    ],
    syns: [('two-sided', '양쪽의'), ('mutual', '상호의')],
    ants: [('one-sided', '일방적인'), ('unilateral', '일방의')],
    ex: 'The two nations signed a bilateral trade agreement.',
    exampleKo: '두 나라는 양자 무역 협정에 서명했다.',
  ),
  _g(
    'bifocal',
    '이중 초점의',
    structureKo: 'bi(둘) + focal(초점의) = 두 초점의 = 이중 초점의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'focal', 'role': 'root', 'meaning_ko': '초점의'},
    ],
    syns: [('dual-focus', '이중 초점')],
    ants: [('single-focus', '단일 초점')],
    ex: 'Grandpa wears bifocal glasses for reading and driving.',
    exampleKo: '할아버지는 독서와 운전을 위해 이중 초점 안경을 쓴다.',
  ),
  _g(
    'bicolor',
    '두 가지 색의',
    structureKo: 'bi(둘) + color(색) = 두 가지 색의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'color', 'role': 'root', 'meaning_ko': '색'},
    ],
    syns: [('two-tone', '투톤의'), ('dual-colored', '두 색의')],
    ants: [('monochrome', '단색의'), ('solid color', '단색')],
    ex: 'The bicolor flag has blue and white stripes.',
    exampleKo: '그 두색 깃발에는 파란색과 흰색 줄무늬가 있다.',
  ),
  _g(
    'bipedal',
    '두 발로 걷는',
    structureKo: 'bi(둘) + ped(발) + al = 두 발의 = 두 발로 걷는',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'ped', 'role': 'root', 'meaning_ko': '발'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('two-footed', '두 발의'), ('upright walking', '직립 보행')],
    ants: [('quadrupedal', '네 발의')],
    ex: 'Humans are bipedal animals that walk upright.',
    exampleKo: '인간은 똑바로 걷는 두 발 동물이다.',
  ),
  _g(
    'bisect',
    '이등분하다, 가운데서 나누다',
    structureKo: 'bi(둘) + sect(자르다) = 둘로 자르다 = 이등분하다',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'sect', 'role': 'root', 'meaning_ko': '자르다'},
    ],
    syns: [('divide in two', '둘로 나누다'), ('split', '가르다'), ('halve', '반으로 나누다')],
    ants: [('join', '합치다'), ('merge', '병합하다')],
    ex: 'Draw a line to bisect the triangle into equal parts.',
    exampleKo: '삼각형을 같은 부분으로 이등분하는 선을 그으세요.',
  ),
  _g(
    'biweekly',
    '격주의, 2주마다의',
    structureKo: 'bi(둘) + weekly(매주의) = 2주마다의 = 격주의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'weekly', 'role': 'root', 'meaning_ko': '매주의'},
    ],
    syns: [('every two weeks', '2주마다'), ('fortnightly', '격주의')],
    ants: [('weekly', '매주의'), ('daily', '매일의')],
    ex: 'Our team has a biweekly meeting on alternate Mondays.',
    exampleKo: '우리 팀은 격주 월요일에 회의를 한다.',
  ),
  _g(
    'bimonthly',
    '두 달마다의 / 연 6회의',
    structureKo: 'bi(둘) + monthly(매달의) = 두 달마다의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'monthly', 'role': 'root', 'meaning_ko': '매달의'},
    ],
    syns: [('every two months', '두 달마다')],
    ants: [('monthly', '매월의'), ('weekly', '매주의')],
    ex: 'The magazine publishes a bimonthly issue in even months.',
    exampleKo: '그 잡지는 짝수 달에 두 달마다 한 번씩 발행한다.',
  ),
  _g(
    'binary',
    '둘의, 이진의',
    structureKo: 'bi(둘) + ary(관련된) = 둘과 관련된 = 이진의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'ary', 'role': 'suffix', 'meaning_ko': '~의, 관련된'},
    ],
    syns: [('two-part', '두 부분의'), ('dual', '이중의')],
    ants: [('decimal', '십진의'), ('multiple', '다중의')],
    ex: 'Computers store data in binary code of zeros and ones.',
    exampleKo: '컴퓨터는 0과 1의 이진 코드로 데이터를 저장한다.',
  ),
  _g(
    'biplane',
    '복엽기(쌍날개 비행기)',
    structureKo: 'bi(둘) + plane(비행기, 날개) = 날개가 둘인 = 복엽기',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'plane', 'role': 'root', 'meaning_ko': '비행기, 날개'},
    ],
    syns: [('double-wing plane', '쌍날개 비행기')],
    ants: [('monoplane', '단엽기')],
    ex: 'The museum displays a vintage biplane from the 1920s.',
    exampleKo: '박물관에는 1920년대의 오래된 복엽기가 전시되어 있다.',
  ),
  _g(
    'binoculars',
    '쌍안경',
    structureKo: 'bi(둘) + ocular(눈의) = 두 눈으로 보는 = 쌍안경',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'ocular', 'role': 'root', 'meaning_ko': '눈의'},
    ],
    syns: [('field glasses', '쌍안경'), ('spyglass pair', '관측경')],
    ants: [('monocular', '단안경'), ('telescope', '망원경')],
    ex: 'She used binoculars to watch birds in the park.',
    exampleKo: '그녀는 공원에서 새를 관찰하기 위해 쌍안경을 사용했다.',
  ),
  _g(
    'biped',
    '두 발 동물',
    structureKo: 'bi(둘) + ped(발) = 두 발 = 두 발 동물',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'ped', 'role': 'root', 'meaning_ko': '발'},
    ],
    syns: [('two-legged creature', '두 발 생물')],
    ants: [('quadruped', '네 발 동물')],
    ex: 'A kangaroo is a biped when it hops on its hind legs.',
    exampleKo: '캥거루는 뒷다리로 뛸 때 두 발 동물이다.',
  ),
  _g(
    'bipartite',
    '두 부분의, 양당의',
    structureKo: 'bi(둘) + part(부분) + ite = 두 부분의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'part', 'role': 'root', 'meaning_ko': '부분'},
      {'form': 'ite', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('two-part', '두 부분의'), ('dual', '이중의')],
    ants: [('unified', '통합된'), ('single-part', '단일 부분')],
    ex: 'They signed a bipartite agreement between labor and management.',
    exampleKo: '그들은 노동과 경영 사이의 양당 협정에 서명했다.',
  ),
  _g(
    'bicentennial',
    '200주년의',
    structureKo: 'bi(둘) + centennial(100주년) = 200주년의',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'centennial', 'role': 'root', 'meaning_ko': '100주년'},
    ],
    syns: [('200th anniversary', '200주년')],
    ants: [('centennial', '100주년'), ('recent', '최근의')],
    ex: 'The city planned a bicentennial parade for its 200th birthday.',
    exampleKo: '그 도시는 200주년 생일을 맞아 200주년 퍼레이드를 계획했다.',
  ),
  _g(
    'bilingualism',
    '이중 언어 능력',
    structureKo: 'bi(둘) + lingual(언어) + ism = 두 언어 능력 = 이중 언어',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'lingual', 'role': 'root', 'meaning_ko': '언어의'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '상태, 능력'},
    ],
    syns: [('dual language skill', '이중 언어 능력'), ('multilingualism', '다중 언어')],
    ants: [('monolingualism', '단일 언어')],
    ex: 'Bilingualism helps students understand different cultures.',
    exampleKo: '이중 언어 능력은 학생들이 다른 문화를 이해하는 데 도움이 된다.',
  ),
  _g(
    'bifurcate',
    '두 갈래로 나누다',
    structureKo: 'bi(둘) + furc(갈래) + ate = 두 갈래로 나누다',
    parts: [
      {'form': 'bi', 'role': 'prefix', 'meaning_ko': '둘'},
      {'form': 'furc', 'role': 'root', 'meaning_ko': '갈래'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '하다'},
    ],
    syns: [('split in two', '둘로 갈라지다'), ('branch', '갈래지다'), ('divide', '나누다')],
    ants: [('merge', '합치다'), ('unite', '통합하다')],
    ex: 'The river will bifurcate into two smaller streams ahead.',
    exampleKo: '강은 앞에서 두 개의 작은 하천으로 갈라질 것이다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'bicycle': _ClozeCfg(
    blank: 'bicycle',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bicycle'},
  ),
  'bilingual': _ClozeCfg(
    blank: 'bilingual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bilingual'},
  ),
  'biannual': _ClozeCfg(
    blank: 'biannual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'biannual'},
  ),
  'bilateral': _ClozeCfg(
    blank: 'bilateral',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bilateral'},
  ),
  'bifocal': _ClozeCfg(
    blank: 'bifocal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bifocal'},
  ),
  'bicolor': _ClozeCfg(
    blank: 'bicolor',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bicolor'},
  ),
  'bipedal': _ClozeCfg(
    blank: 'bipedal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'bipedal'},
  ),
  'bisect': _ClozeCfg(
    blank: 'bisect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'bisects', 'past': 'bisected'},
  ),
  'biweekly': _ClozeCfg(
    blank: 'biweekly',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'biweekly'},
  ),
  'bimonthly': _ClozeCfg(
    blank: 'bimonthly',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bimonthly'},
  ),
  'binary': _ClozeCfg(
    blank: 'binary',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'binary'},
  ),
  'biplane': _ClozeCfg(
    blank: 'biplane',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'biplane'},
  ),
  'binoculars': _ClozeCfg(
    blank: 'binoculars',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'binoculars'},
  ),
  'biped': _ClozeCfg(
    blank: 'biped',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'biped'},
  ),
  'bipartite': _ClozeCfg(
    blank: 'bipartite',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bipartite'},
  ),
  'bicentennial': _ClozeCfg(
    blank: 'bicentennial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bicentennial'},
  ),
  'bilingualism': _ClozeCfg(
    blank: 'Bilingualism',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bilingualism'},
  ),
  'bifurcate': _ClozeCfg(
    blank: 'bifurcate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'bifurcates', 'past': 'bifurcated'},
  ),
};