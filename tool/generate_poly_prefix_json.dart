// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 poly- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 poly- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'poly-',
      'meaning_ko': '많은, 여러의',
      'note_ko':
          "poly-는 'many / several'의 뜻으로, mono-(하나)와 짝을 이룹니다. "
          'gon→polygon(여러 각),glot→polyglot(여러 언어), '
          'theism→polytheism(여러 신)처럼 수가 많음을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_poly',
        'grade': 'middle',
        'name_ko': 'poly- 접두어',
        'name_en': 'Prefix poly-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_poly_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} poly- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'polygon',
  'polyglot',
  'polymer',
  'polygamy',
  'polytheism',
  'polysyllable',
  'polygraph',
  'polyester',
  'polytechnic',
  'polyhedron',
  'polyphony',
  'polynomial',
  'polymath',
  'polyglotism',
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
    'polygon',
    '다각형',
    priority: 3,
    structureKo: 'poly(여러) + gon(각) = 여러 각 = 다각형',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'gon', 'role': 'root', 'meaning_ko': '각'},
    ],
    syns: [('many-sided shape', '여러 변 도형'), ('triangle plus', '삼각형 이상')],
    ants: [('circle', '원'), ('line', '직선')],
    ex: 'A stop sign is an eight-sided polygon.',
    exampleKo: '정지 표지판은 팔각형 다각형이다.',
  ),
  _g(
    'polyglot',
    '다국어 사용자, 여러 언어를 하는',
    priority: 3,
    structureKo: 'poly(여러) + glot(혀·언어) = 여러 언어 = 다국어 사용자',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'glot', 'role': 'root', 'meaning_ko': '혀, 언어'},
    ],
    syns: [('multilingual person', '다국어 사용자')],
    ants: [('monolingual', '단일 언어 사용자')],
    ex: 'Our guide is a polyglot who speaks four languages.',
    exampleKo: '우리 가이드는 네 언어를 하는 다국어 사용자이다.',
  ),
  _g(
    'polymer',
    '고분자, 중합체',
    priority: 3,
    structureKo: 'poly(여러) + mer(부분) = 여러 부분이 합쳐진 = 고분자',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'mer', 'role': 'root', 'meaning_ko': '부분'},
    ],
    syns: [('plastic material', '플라스틱 재료'), ('chain molecule', '사슬 분자')],
    ants: [('monomer', '단량체')],
    ex: 'Plastic bottles are made from a common polymer.',
    exampleKo: '플라스틱 병은 흔한 고분자로 만들어진다.',
  ),
  _g(
    'polysyllable',
    '다음절어',
    priority: 3,
    structureKo: 'poly(여러) + syllable(음절) = 음절이 여럿 = 다음절어',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'syllable', 'role': 'root', 'meaning_ko': '음절'},
    ],
    syns: [('long word', '긴 단어'), ('multi-syllable word', '여러 음절 단어')],
    ants: [('monosyllable', '단음절어')],
    ex: 'Elephant is a polysyllable with three syllables.',
    exampleKo: 'elephant는 세 음절의 다음절어이다.',
  ),
  _g(
    'polychrome',
    '다색의, 여러 색의',
    priority: 3,
    structureKo: 'poly(여러) + chrome(색) = 여러 색의',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'chrome', 'role': 'root', 'meaning_ko': '색'},
    ],
    syns: [('multicolor', '다색'), ('colorful', '다채로운')],
    ants: [('monochrome', '단색의')],
    ex: 'The temple roof has polychrome tiles in bright colors.',
    exampleKo: '사원 지붕에는 밝은 색의 다색 타일이 있다.',
  ),
  _g(
    'polyester',
    '폴리에스터',
    priority: 3,
    structureKo: 'poly(여러) + ester(에스터) = 중합 에스터 = 폴리에스터',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'ester', 'role': 'root', 'meaning_ko': '에스터'},
    ],
    syns: [('synthetic fabric', '합성 섬유'), ('plastic fiber', '플라스틱 섬유')],
    ants: [('cotton', '면'), ('wool', '양모')],
    ex: 'My jacket is light because it uses polyester fabric.',
    exampleKo: '내 재킷은 폴리에스터 원단이라 가볍다.',
  ),
  _g(
    'polygamy',
    '다혼제, 여러 배우자',
    priority: 2,
    structureKo: 'poly(여러) + gamy(결혼) = 여러 번 결혼 = 다혼',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'gamy', 'role': 'root', 'meaning_ko': '결혼'},
    ],
    syns: [('multiple spouses', '여러 배우자')],
    ants: [('monogamy', '일부일처제')],
    ex: 'The history unit explained polygamy in ancient societies.',
    exampleKo: '역사 단원은 고대 사회의 다혼제를 설명했다.',
  ),
  _g(
    'polytheism',
    '다신교',
    priority: 2,
    structureKo: 'poly(여러) + theism(신앙) = 여러 신을 믿음 = 다신교',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'theism', 'role': 'root', 'meaning_ko': '신앙'},
    ],
    syns: [('many-god belief', '여러 신 신앙')],
    ants: [('monotheism', '일신교')],
    ex: 'Greek myths reflect polytheism with many gods.',
    exampleKo: '그리스 신화는 여러 신이 있는 다신교를 반영한다.',
  ),
  _g(
    'polygraph',
    '거짓말 탐지기, 폴리그래프',
    priority: 2,
    structureKo: 'poly(여러) + graph(기록) = 여러 반응을 기록 = 거짓말 탐지기',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'graph', 'role': 'root', 'meaning_ko': '기록'},
    ],
    syns: [('lie detector', '거짓말 탐지기')],
    ants: [('honest answer', '정직한 답')],
    ex: 'The detective story mentioned a polygraph test.',
    exampleKo: '탐정 소설에는 거짓말 탐지기 검사가 언급된다.',
  ),
  _g(
    'polytechnic',
    '공과 대학, 다기술 학교',
    priority: 2,
    structureKo: 'poly(여러) + technic(기술) = 여러 기술을 가르치는 학교',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'technic', 'role': 'root', 'meaning_ko': '기술'},
    ],
    syns: [('tech institute', '기술 대학'), ('engineering school', '공학 학교')],
    ants: [('liberal arts college', '인문대학')],
    ex: 'She studies robotics at a local polytechnic.',
    exampleKo: '그녀는 지역 공과 대학에서 로봇공학을 공부한다.',
  ),
  _g(
    'polyphonic',
    '다성의, 여러 성부의',
    priority: 2,
    structureKo: 'poly(여러) + phon(소리) + ic = 여러 소리의 = 다성의',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'phon', 'role': 'root', 'meaning_ko': '소리'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('many-voice music', '여러 성부 음악')],
    ants: [('monophonic', '단성의')],
    ex: 'The choir sang a rich polyphonic hymn.',
    exampleKo: '합창단은 풍부한 다성 찬송가를 불렀다.',
  ),
  _g(
    'polymath',
    '박학다식한 사람, 다방면의 학자',
    priority: 2,
    structureKo: 'poly(여러) + math(배움) = 여러 분야를 배운 사람',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'math', 'role': 'root', 'meaning_ko': '배움'},
    ],
    syns: [('all-round scholar', '다재다능 학자'), ('renaissance mind', '르네상스형 인재')],
    ants: [('specialist only', '한 분야 전문가만')],
    ex: 'Leonardo da Vinci is often called a polymath.',
    exampleKo: '레오나르도 다 빈치는 흔히 박학다식한 인물로 불린다.',
  ),
  _g(
    'polyhedron',
    '다면체',
    priority: 1,
    structureKo: 'poly(여러) + hedron(면) = 여러 면 = 다면체',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'hedron', 'role': 'root', 'meaning_ko': '면, 면체'},
    ],
    syns: [('3D many-faced solid', '여러 면 입체')],
    ants: [('plane shape', '평면 도형')],
    ex: 'A dice is a polyhedron with six flat faces.',
    exampleKo: '주사위는 여섯 면을 가진 다면체이다.',
  ),
  _g(
    'polyphony',
    '다성음악, 여러 성부',
    priority: 1,
    structureKo: 'poly(여러) + phon(소리) + y = 여러 소리 = 다성음악',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'phon', 'role': 'root', 'meaning_ko': '소리'},
      {'form': 'y', 'role': 'suffix', 'meaning_ko': '~음악, 상태'},
    ],
    syns: [('multi-part music', '여러 파트 음악')],
    ants: [('solo melody', '독주 멜로디')],
    ex: 'Music class introduced Renaissance polyphony.',
    exampleKo: '음악 수업에서 르네상스 다성음악을 소개했다.',
  ),
  _g(
    'polynomial',
    '다항식',
    priority: 1,
    structureKo: 'poly(여러) + nomial(항) = 여러 항 = 다항식',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'nomial', 'role': 'root', 'meaning_ko': '항'},
    ],
    syns: [('multi-term expression', '여러 항 식')],
    ants: [('monomial', '단항식')],
    ex: 'We graphed a simple polynomial in algebra class.',
    exampleKo: '대수 수업에서 간단한 다항식을 그래프로 그렸다.',
  ),
  _g(
    'polycentric',
    '다중 중심의',
    priority: 1,
    structureKo: 'poly(여러) + centric(중심의) = 중심이 여럿',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'centric', 'role': 'root', 'meaning_ko': '중심의'},
    ],
    syns: [('many centers', '여러 중심'), ('decentralized', '분권화된')],
    ants: [('monocentric', '단일 중심의')],
    ex: 'The city grew into a polycentric network of towns.',
    exampleKo: '그 도시는 여러 중심을 가진 도시망으로 성장했다.',
  ),
  _g(
    'polyunsaturated',
    '다불포화의',
    priority: 1,
    structureKo: 'poly(여러) + unsaturated(불포화) = 여러 이중결합 = 다불포화',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'unsaturated', 'role': 'root', 'meaning_ko': '불포화의'},
    ],
    syns: [('healthy fat type', '건강한 지방 종류')],
    ants: [('saturated fat', '포화지방')],
    ex: 'Olive oil contains polyunsaturated fats.',
    exampleKo: '올리브 오일에는 다불포화 지방이 들어 있다.',
  ),
  _g(
    'polyglotism',
    '다국어 능력, 여러 언어 구사',
    priority: 1,
    structureKo: 'poly(여러) + glot(언어) + ism = 여러 언어 능력',
    parts: [
      {'form': 'poly', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'glot', 'role': 'root', 'meaning_ko': '언어'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~능력, 상태'},
    ],
    syns: [('multilingual skill', '다국어 실력')],
    ants: [('monolingualism', '단일 언어')],
    ex: 'Travel rewards polyglotism in international teams.',
    exampleKo: '여행은 국제 팀에서 다국어 능력을 돕는다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'polygon': _ClozeCfg(
    blank: 'polygon',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polygon'},
  ),
  'polyglot': _ClozeCfg(
    blank: 'polyglot',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polyglot'},
  ),
  'polymer': _ClozeCfg(
    blank: 'polymer',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polymer'},
  ),
  'polysyllable': _ClozeCfg(
    blank: 'polysyllable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polysyllable'},
  ),
  'polychrome': _ClozeCfg(
    blank: 'polychrome',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'polychrome'},
  ),
  'polyester': _ClozeCfg(
    blank: 'polyester',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polyester'},
  ),
  'polygamy': _ClozeCfg(
    blank: 'polygamy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polygamy'},
  ),
  'polytheism': _ClozeCfg(
    blank: 'polytheism',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polytheism'},
  ),
  'polygraph': _ClozeCfg(
    blank: 'polygraph',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polygraph'},
  ),
  'polytechnic': _ClozeCfg(
    blank: 'polytechnic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polytechnic'},
  ),
  'polyphonic': _ClozeCfg(
    blank: 'polyphonic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polyphonic'},
  ),
  'polymath': _ClozeCfg(
    blank: 'polymath',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polymath'},
  ),
  'polyhedron': _ClozeCfg(
    blank: 'polyhedron',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polyhedron'},
  ),
  'polyphony': _ClozeCfg(
    blank: 'polyphony',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'polyphony'},
  ),
  'polynomial': _ClozeCfg(
    blank: 'polynomial',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'polynomial'},
  ),
  'polycentric': _ClozeCfg(
    blank: 'polycentric',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polycentric'},
  ),
  'polyunsaturated': _ClozeCfg(
    blank: 'polyunsaturated',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'polyunsaturated'},
  ),
  'polyglotism': _ClozeCfg(
    blank: 'polyglotism',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'polyglotism'},
  ),
};