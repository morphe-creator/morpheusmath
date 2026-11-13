// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 macro- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': _posFor(ess['en'] as String),
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 macro- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'macro-',
      'meaning_ko': '크게, 전체의, 거시적인',
      'note_ko':
          "macro-는 'large / overall'의 뜻으로, micro-(작은)와 짝을 이룹니다. "
          'scopic→macroscopic(크게 보는), climate→macroclimate(큰 범위 기후), '
          'nutrient→macronutrient(많이 필요한 영양소)처럼 크기·범위가 큰 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_macro',
        'grade': 'middle',
        'name_ko': 'macro- 접두어',
        'name_en': 'Prefix macro-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_macro_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} macro- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'macroeconomics',
  'macronutrient',
  'macromolecule',
  'macroclimate',
  'macrostructure',
  'macrofossil',
  'macrofauna',
  'macroeconomy',
  'macrocosm',
  'macrophage',
  'macroevolution',
  'macroaggregate',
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
    'macroscopic',
    '육안으로 보이는, 거시적인',
    priority: 3,
    structureKo: 'macro(큰) + scopic(보는) = 크게 보이는 = 거시적인',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'scopic', 'role': 'root', 'meaning_ko': '보는'},
    ],
    syns: [('visible', '보이는'), ('large-scale', '대규모의')],
    ants: [('microscopic', '현미경의'), ('invisible', '보이지 않는')],
    ex: 'Macroscopic cracks in the wall were easy to spot.',
    exampleKo: '벽의 거시적 균열은 쉽게 발견할 수 있었다.',
  ),
  _g(
    'macroclimate',
    '대규모 기후, 거시 기후',
    priority: 3,
    structureKo: 'macro(큰) + climate(기후) = 넓은 지역의 기후',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'climate', 'role': 'root', 'meaning_ko': '기후'},
    ],
    syns: [('regional climate', '지역 기후'), ('broad weather pattern', '넓은 기후 패턴')],
    ants: [('microclimate', '국지 기후')],
    ex: 'Deserts have a dry macroclimate across large regions.',
    exampleKo: '사막은 넓은 지역에 걸쳐 건조한 거시 기후를 갖는다.',
  ),
  _g(
    'macronutrient',
    '다량 영양소',
    priority: 3,
    structureKo: 'macro(많은) + nutrient(영양소) = 많이 필요한 영양소',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '많은, 큰'},
      {'form': 'nutrient', 'role': 'root', 'meaning_ko': '영양소'},
    ],
    syns: [('major nutrient', '주요 영양소'), ('essential nutrient', '필수 영양소')],
    ants: [('micronutrient', '미량 영양소')],
    ex: 'Protein is a macronutrient that builds strong muscles.',
    exampleKo: '단백질은 강한 근육을 만드는 다량 영양소이다.',
  ),
  _g(
    'macroscale',
    '대규모의, 거시 규모의',
    priority: 3,
    structureKo: 'macro(큰) + scale(규모) = 큰 규모의',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'scale', 'role': 'root', 'meaning_ko': '규모'},
    ],
    syns: [('large scale', '대규모'), ('big-picture level', '큰 그림 수준')],
    ants: [('microscale', '미세 규모'), ('small scale', '소규모')],
    ex: 'Engineers study river flow at the macroscale.',
    exampleKo: '엔지니어들은 거시 규모에서 강 흐름을 연구한다.',
  ),
  _g(
    'macroeconomic',
    '거시경제의',
    priority: 3,
    structureKo: 'macro(전체) + economic(경제의) = 전체 경제의 = 거시경제의',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '전체, 큰'},
      {'form': 'economic', 'role': 'root', 'meaning_ko': '경제의'},
    ],
    syns: [('national economy', '국가 경제'), ('economy-wide', '경제 전반')],
    ants: [('microeconomic', '미시경제의')],
    ex: 'Our class discussed macroeconomic trends after the news.',
    exampleKo: '우리 반은 뉴스 후 거시경제 동향을 논의했다.',
  ),
  _g(
    'macrostructure',
    '거시 구조, 큰 구조',
    priority: 3,
    structureKo: 'macro(큰) + structure(구조) = 큰 구조',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'structure', 'role': 'root', 'meaning_ko': '구조'},
    ],
    syns: [('overall structure', '전체 구조'), ('large framework', '큰 틀')],
    ants: [('microstructure', '미세 구조')],
    ex: 'The bridge macrostructure supports heavy trucks safely.',
    exampleKo: '그 다리의 거시 구조는 무거운 트럭을 안전하게 지탱한다.',
  ),
  _g(
    'macroeconomics',
    '거시경제학',
    priority: 2,
    structureKo: 'macro(전체) + economics(경제학) = 전체 경제를 다루는 학문',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '전체'},
      {'form': 'economics', 'role': 'root', 'meaning_ko': '경제학'},
    ],
    syns: [('national economy study', '국가 경제 연구')],
    ants: [('microeconomics', '미시경제학')],
    ex: 'Macroeconomics explains inflation and unemployment rates.',
    exampleKo: '거시경제학은 인플레이션과 실업률을 설명한다.',
  ),
  _g(
    'macromolecule',
    '고분자, 거대 분자',
    priority: 2,
    structureKo: 'macro(큰) + molecule(분자) = 아주 큰 분자 = 고분자',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'molecule', 'role': 'root', 'meaning_ko': '분자'},
    ],
    syns: [('polymer', '고분자'), ('large molecule', '큰 분자')],
    ants: [('small molecule', '소분자')],
    ex: 'DNA is a macromolecule that stores genetic information.',
    exampleKo: 'DNA는 유전 정보를 저장하는 고분자이다.',
  ),
  _g(
    'macrofossil',
    '대화석',
    priority: 2,
    structureKo: 'macro(큰) + fossil(화석) = 크게 보이는 화석',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'fossil', 'role': 'root', 'meaning_ko': '화석'},
    ],
    syns: [('large fossil', '큰 화석'), ('visible fossil', '눈에 보이는 화석')],
    ants: [('microfossil', '미화석')],
    ex: 'Students found a macrofossil shell on the cliff trail.',
    exampleKo: '학생들은 절벽 길에서 대화석 조개를 발견했다.',
  ),
  _g(
    'macrofauna',
    '대형 동물군',
    priority: 2,
    structureKo: 'macro(큰) + fauna(동물군) = 크게 보이는 동물들',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'fauna', 'role': 'root', 'meaning_ko': '동물군'},
    ],
    syns: [('large animals', '큰 동물들'), ('visible wildlife', '눈에 보이는 야생동물')],
    ants: [('microfauna', '미소동물군')],
    ex: 'Reef macrofauna includes fish and sea turtles.',
    exampleKo: '산호초 대형 동물군에는 물고기와 바다거북이 포함된다.',
  ),
  _g(
    'macroeconomy',
    '거시 경제',
    priority: 2,
    structureKo: 'macro(전체) + economy(경제) = 국가·전체 규모 경제',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '전체'},
      {'form': 'economy', 'role': 'root', 'meaning_ko': '경제'},
    ],
    syns: [('national economy', '국가 경제'), ('overall economy', '전체 경제')],
    ants: [('local economy', '지역 경제')],
    ex: 'Tourism growth helped the national macroeconomy recover.',
    exampleKo: '관광 성장이 국가 거시 경제 회복을 도왔다.',
  ),
  _g(
    'macrocosm',
    '대우주, 거시 세계',
    priority: 2,
    structureKo: 'macro(큰) + cosm(우주) = 큰 우주 = 대우주',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'cosm', 'role': 'root', 'meaning_ko': '우주, 세계'},
    ],
    syns: [('universe', '우주'), ('large world', '큰 세계')],
    ants: [('microcosm', '소우주')],
    ex: 'Ancient thinkers compared society to the macrocosm.',
    exampleKo: '고대 사상가들은 사회를 대우주에 비유했다.',
  ),
  _g(
    'macrophage',
    '대식세포',
    priority: 1,
    structureKo: 'macro(큰) + phage(먹다) = 크게 먹는 세포 = 대식세포',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'phage', 'role': 'root', 'meaning_ko': '먹다'},
    ],
    syns: [('immune cell', '면역 세포'), ('germ eater', '균을 잡아먹는 세포')],
    ants: [('pathogen', '병원체')],
    ex: 'Macrophages swallow harmful bacteria in the blood.',
    exampleKo: '대식세포는 혈액 속 해로운 세균을 삼킨다.',
  ),
  _g(
    'macromolecular',
    '거대 분자의, 고분자의',
    priority: 1,
    structureKo: 'macro(큰) + molecular(분자의) = 큰 분자의',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'molecular', 'role': 'root', 'meaning_ko': '분자의'},
    ],
    syns: [('polymer-based', '고분자 기반'), ('large-molecule', '대분자')],
    ants: [('atomic', '원자의')],
    ex: 'The lab studies macromolecular chains in rubber.',
    exampleKo: '그 연구실은 고무 속 고분자 사슬을 연구한다.',
  ),
  _g(
    'macrostructural',
    '거시 구조의',
    priority: 1,
    structureKo: 'macro(큰) + structural(구조의) = 큰 구조의',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'structural', 'role': 'root', 'meaning_ko': '구조의'},
    ],
    syns: [('large-frame', '큰 골격의'), ('overall structural', '전체 구조의')],
    ants: [('microstructural', '미세 구조의')],
    ex: 'Macrostructural damage closed the highway for repairs.',
    exampleKo: '거시 구조 손상으로 고속도로가 수리를 위해 통제됐다.',
  ),
  _g(
    'macrobiotic',
    '장수 식품의, 자연식의',
    priority: 1,
    structureKo: 'macro(긴) + biotic(생명의) = 생명을 길게 하는 = 장수 식품의',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '긴, 큰'},
      {'form': 'biotic', 'role': 'root', 'meaning_ko': '생명의'},
    ],
    syns: [('whole-food diet', '자연식'), ('long-life food', '장수 음식')],
    ants: [('processed food', '가공식품')],
    ex: 'She cooks macrobiotic meals with grains and vegetables.',
    exampleKo: '그녀는 곡물과 채소로 장수 식단을 요리한다.',
  ),
  _g(
    'macroaggregate',
    '거시 집합체(경제·토양)',
    priority: 1,
    structureKo: 'macro(큰) + aggregate(모은 것) = 큰 단위로 모인 것',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'aggregate', 'role': 'root', 'meaning_ko': '모은 것, 집합'},
    ],
    syns: [('large cluster', '큰 덩어리'), ('combined mass', '합쳐진 덩어리')],
    ants: [('single unit', '단일 단위')],
    ex: 'Soil macroaggregates help roots get air and water.',
    exampleKo: '토양 거시 집합체는 뿌리가 공기와 물을 얻도록 돕는다.',
  ),
  _g(
    'macroevolution',
    '거시 진화',
    priority: 1,
    structureKo: 'macro(큰) + evolution(진화) = 큰 규모의 진화',
    parts: [
      {'form': 'macro', 'role': 'prefix', 'meaning_ko': '큰'},
      {'form': 'evolution', 'role': 'root', 'meaning_ko': '진화'},
    ],
    syns: [('large-scale evolution', '대규모 진화'), ('species-level change', '종 수준 변화')],
    ants: [('microevolution', '미세 진화')],
    ex: 'The museum exhibit explains macroevolution over millions of years.',
    exampleKo: '박물관 전시는 수백만 년에 걸친 거시 진화를 설명한다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'macroscopic': _ClozeCfg(
    blank: 'Macroscopic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'macroscopic'},
  ),
  'macroclimate': _ClozeCfg(
    blank: 'macroclimate',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macroclimate'},
  ),
  'macronutrient': _ClozeCfg(
    blank: 'macronutrient',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macronutrient'},
  ),
  'macroscale': _ClozeCfg(
    blank: 'macroscale',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macroscale'},
  ),
  'macroeconomic': _ClozeCfg(
    blank: 'macroeconomic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'macroeconomic'},
  ),
  'macrostructure': _ClozeCfg(
    blank: 'macrostructure',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macrostructure'},
  ),
  'macroeconomics': _ClozeCfg(
    blank: 'Macroeconomics',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macroeconomics'},
  ),
  'macromolecule': _ClozeCfg(
    blank: 'macromolecule',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macromolecule'},
  ),
  'macrofossil': _ClozeCfg(
    blank: 'macrofossil',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macrofossil'},
  ),
  'macrofauna': _ClozeCfg(
    blank: 'macrofauna',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macrofauna'},
  ),
  'macroeconomy': _ClozeCfg(
    blank: 'macroeconomy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macroeconomy'},
  ),
  'macrocosm': _ClozeCfg(
    blank: 'macrocosm',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macrocosm'},
  ),
  'macrophage': _ClozeCfg(
    blank: 'Macrophages',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'macrophage'},
  ),
  'macromolecular': _ClozeCfg(
    blank: 'macromolecular',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'macromolecular'},
  ),
  'macrostructural': _ClozeCfg(
    blank: 'Macrostructural',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macrostructural'},
  ),
  'macrobiotic': _ClozeCfg(
    blank: 'macrobiotic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macrobiotic'},
  ),
  'macroaggregate': _ClozeCfg(
    blank: 'macroaggregates',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'macroaggregate'},
  ),
  'macroevolution': _ClozeCfg(
    blank: 'macroevolution',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'macroevolution'},
  ),
};