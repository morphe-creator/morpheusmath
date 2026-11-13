// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -dom 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'noun',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -dom 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-dom',
      'meaning_ko': '상태, 영역, 신분',
      'note_ko':
          "-dom은 명사·형용사 어근 뒤에 붙어 '상태·영역·신분'을 나타내는 명사를 만듭니다. "
          'king→kingdom(왕국), free→freedom(자유), wise→wisdom(지혜)처럼 '
          '지위·통치 영역·추상적 상태를 구체적인 명사로 바꿀 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_dom',
        'grade': 'middle',
        'name_ko': '-dom 접미어',
        'name_en': 'Suffix -dom',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_dom_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -dom suffix groups to $path');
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
    'kingdom',
    '왕국',
    priority: 3,
    structureKo: 'king(왕) + dom(영역) = 왕국',
    parts: [
      {'form': 'king', 'role': 'root', 'meaning_ko': '왕'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('realm', '왕국'), ('monarchy', '군주국')],
    ants: [('anarchy', '무정부')],
    ex: 'The ancient kingdom built temples near the wide river.',
    exampleKo: '고대 왕국은 넓은 강 근처에 사원을 지었다.',
  ),
  _g(
    'freedom',
    '자유',
    priority: 3,
    structureKo: 'free(자유로운) + dom(상태) = 자유',
    parts: [
      {'form': 'free', 'role': 'root', 'meaning_ko': '자유로운'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '상태·영역'},
    ],
    syns: [('liberty', '자유'), ('independence', '독립')],
    ants: [('slavery', '노예제')],
    ex: 'Students discussed freedom and responsibility in civics class.',
    exampleKo: '학생들은 시민 교육 시간에 자유와 책임에 대해 토론했다.',
  ),
  _g(
    'wisdom',
    '지혜',
    priority: 3,
    structureKo: 'wise(지혜로운) + dom(상태) = 지혜',
    parts: [
      {'form': 'wise', 'role': 'root', 'meaning_ko': '지혜로운'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '상태·신분'},
    ],
    syns: [('insight', '통찰'), ('knowledge', '지식')],
    ants: [('folly', '어리석음')],
    ex: 'Grandparents often share wisdom through stories at family dinners.',
    exampleKo: '조부모는 가족 저녁 식사 때 이야기로 지혜를 나누는 경우가 많다.',
  ),
  _g(
    'boredom',
    '지루함',
    priority: 3,
    structureKo: 'bore(지루하게 하다) + dom(상태) = 지루함',
    parts: [
      {'form': 'bore', 'role': 'root', 'meaning_ko': '지루하게 하다'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('tedium', '지루함'), ('monotony', '단조로움')],
    ants: [('excitement', '흥분')],
    ex: 'Rainy boredom faded when friends started a board game.',
    exampleKo: '친구들이 보드게임을 시작하자 비 오는 날의 지루함이 사라졌다.',
  ),
  _g(
    'stardom',
    '스타 신분, 유명세',
    priority: 3,
    structureKo: 'star(스타) + dom(신분) = 스타 신분',
    parts: [
      {'form': 'star', 'role': 'root', 'meaning_ko': '스타'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '신분·상태'},
    ],
    syns: [('fame', '명성'), ('celebrity', '유명세')],
    ants: [('obscurity', '무명')],
    ex: 'The singer handled stardom without forgetting old neighborhood friends.',
    exampleKo: '그 가수는 옛 이웃 친구들을 잊지 않으며 스타 신분을 잘 견뎌냈다.',
  ),
  _g(
    'officialdom',
    '관료층',
    priority: 3,
    structureKo: 'official(관료) + dom(집단) = 관료층',
    parts: [
      {'form': 'official', 'role': 'root', 'meaning_ko': '관료'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '집단·신분'},
    ],
    syns: [('bureaucracy', '관료제'), ('administration', '행정')],
    ants: [('populace', '대중')],
    ex: 'Local officialdom reviewed plans for the new community center.',
    exampleKo: '지역 관료층이 새 커뮤니티 센터 계획을 검토했다.',
  ),
  _g(
    'fandom',
    '팬덤',
    priority: 2,
    structureKo: 'fan(팬) + dom(집단) = 팬덤',
    parts: [
      {'form': 'fan', 'role': 'root', 'meaning_ko': '팬'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '집단·영역'},
    ],
    syns: [('following', '추종자'), ('supporters', '지지자')],
    ants: [('critic', '비평가')],
    ex: 'The band thanked its fandom for support during the tour.',
    exampleKo: '그 밴드는 투어 기간 동안의 지원에 팬덤에게 감사했다.',
  ),
  _g(
    'serfdom',
    '농노 제도',
    priority: 2,
    structureKo: 'serf(농노) + dom(신분) = 농노 제도',
    parts: [
      {'form': 'serf', 'role': 'root', 'meaning_ko': '농노'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '신분·상태'},
    ],
    syns: [('bondage', '속박'), ('servitude', '예속')],
    ants: [('freedom', '자유')],
    ex: 'History class compared serfdom with later labor reforms in Europe.',
    exampleKo: '역사 수업에서 유럽의 농노 제도를 이후 노동 개혁과 비교했다.',
  ),
  _g(
    'martyrdom',
    '순교',
    priority: 2,
    structureKo: 'martyr(순교자) + dom(상태) = 순교',
    parts: [
      {'form': 'martyr', 'role': 'root', 'meaning_ko': '순교자'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '상태·신분'},
    ],
    syns: [('sacrifice', '희생'), ('death', '죽음')],
    ants: [('survival', '생존')],
    ex: 'The novel describes martyrdom as courage under political pressure.',
    exampleKo: '그 소설은 순교를 정치적 압력 속 용기로 묘사한다.',
  ),
  _g(
    'dukedom',
    '공작령',
    priority: 2,
    structureKo: 'duke(공작) + dom(영역) = 공작령',
    parts: [
      {'form': 'duke', 'role': 'root', 'meaning_ko': '공작'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('duchy', '공작령'), ('territory', '영토')],
    ants: [('republic', '공화국')],
    ex: 'The dukedom controlled trade routes along the northern coast.',
    exampleKo: '공작령은 북부 해안 무역로를 통제했다.',
  ),
  _g(
    'chiefdom',
    '족장 정치',
    priority: 2,
    structureKo: 'chief(족장) + dom(영역) = 족장 정치',
    parts: [
      {'form': 'chief', 'role': 'root', 'meaning_ko': '족장'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('tribe', '부족'), ('clan', '씨족')],
    ants: [('nation', '국가')],
    ex: 'The chiefdom governed several villages before national unification.',
    exampleKo: '족장 정치는 국가 통일 전에 여러 마을을 다스렸다.',
  ),
  _g(
    'princedom',
    '왕자령',
    priority: 2,
    structureKo: 'prince(왕자) + dom(영역) = 왕자령',
    parts: [
      {'form': 'prince', 'role': 'root', 'meaning_ko': '왕자'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('principality', '왕자령'), ('realm', '영역')],
    ants: [('republic', '공화국')],
    ex: 'The princedom lasted until the kingdom united the region.',
    exampleKo: '왕자령은 왕국이 그 지역을 통일할 때까지 지속되었다.',
  ),
  _g(
    'earldom',
    '백작령',
    priority: 1,
    structureKo: 'earl(백작) + dom(영역) = 백작령',
    parts: [
      {'form': 'earl', 'role': 'root', 'meaning_ko': '백작'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('county', '백작령'), ('shire', '주')],
    ants: [('republic', '공화국')],
    ex: 'The earldom collected taxes from farms across the valley.',
    exampleKo: '백작령은 계곡 전역의 농장에서 세금을 거두었다.',
  ),
  _g(
    'popedom',
    '교황권',
    priority: 1,
    structureKo: 'pope(교황) + dom(신분) = 교황권',
    parts: [
      {'form': 'pope', 'role': 'root', 'meaning_ko': '교황'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '신분·영역'},
    ],
    syns: [('papacy', '교황직'), ('clergy', '성직')],
    ants: [('laity', '평신도')],
    ex: 'Medieval writers described the popedom as a spiritual authority.',
    exampleKo: '중세 작가들은 교황권을 영적 권위로 묘사했다.',
  ),
  _g(
    'Christendom',
    '기독교 세계',
    priority: 1,
    structureKo: 'Christ(그리스도) + dom(영역) = 기독교 세계',
    parts: [
      {'form': 'Christ', 'role': 'root', 'meaning_ko': '그리스도'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·집단'},
    ],
    syns: [('Christianity', '기독교'), ('church', '교회')],
    ants: [('paganism', '이교')],
    ex: 'Maps showed Christendom expanding through trade and learning.',
    exampleKo: '지도는 무역과 학문을 통해 기독교 세계가 확장되는 모습을 보여 주었다.',
  ),
  _g(
    'fiefdom',
    '봉토 영지',
    priority: 1,
    structureKo: 'fief(봉토) + dom(영역) = 봉토 영지',
    parts: [
      {'form': 'fief', 'role': 'root', 'meaning_ko': '봉토'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('estate', '영지'), ('domain', '영역')],
    ants: [('republic', '공화국')],
    ex: 'The lord ruled his fiefdom from a stone castle on the hill.',
    exampleKo: '영주는 언덕 위 돌 성에서 자신의 봉토 영지를 다스렸다.',
  ),
  _g(
    'queendom',
    '여왕국',
    priority: 1,
    structureKo: 'queen(여왕) + dom(영역) = 여왕국',
    parts: [
      {'form': 'queen', 'role': 'root', 'meaning_ko': '여왕'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('kingdom', '왕국'), ('realm', '영역')],
    ants: [('patriarchy', '가부장제')],
    ex: 'The story imagines a peaceful queendom led by a wise ruler.',
    exampleKo: '그 이야기는 현명한 통치자가 이끄는 평화로운 여왕국을 상상한다.',
  ),
  _g(
    'tsardom',
    '차르 정권',
    priority: 1,
    structureKo: 'tsar(차르) + dom(영역) = 차르 정권',
    parts: [
      {'form': 'tsar', 'role': 'root', 'meaning_ko': '차르'},
      {'form': 'dom', 'role': 'suffix', 'meaning_ko': '영역·신분'},
    ],
    syns: [('empire', '제국'), ('monarchy', '군주국')],
    ants: [('republic', '공화국')],
    ex: 'Textbooks explain how the tsardom changed Russian society over centuries.',
    exampleKo: '교과서는 차르 정권이 수세기에 걸쳐 러시아 사회를 어떻게 바꾸었는지 설명한다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'kingdom': _ClozeCfg(
    blank: 'kingdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'kingdom'},
  ),
  'freedom': _ClozeCfg(
    blank: 'freedom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'freedom'},
  ),
  'wisdom': _ClozeCfg(
    blank: 'wisdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'wisdom'},
  ),
  'boredom': _ClozeCfg(
    blank: 'boredom',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'boredom'},
  ),
  'stardom': _ClozeCfg(
    blank: 'stardom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'stardom'},
  ),
  'officialdom': _ClozeCfg(
    blank: 'officialdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'officialdom'},
  ),
  'fandom': _ClozeCfg(
    blank: 'fandom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fandom'},
  ),
  'serfdom': _ClozeCfg(
    blank: 'serfdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'serfdom'},
  ),
  'martyrdom': _ClozeCfg(
    blank: 'martyrdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'martyrdom'},
  ),
  'dukedom': _ClozeCfg(
    blank: 'dukedom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dukedom'},
  ),
  'chiefdom': _ClozeCfg(
    blank: 'chiefdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'chiefdom'},
  ),
  'princedom': _ClozeCfg(
    blank: 'princedom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'princedom'},
  ),
  'earldom': _ClozeCfg(
    blank: 'earldom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'earldom'},
  ),
  'popedom': _ClozeCfg(
    blank: 'popedom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'popedom'},
  ),
  'Christendom': _ClozeCfg(
    blank: 'Christendom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'Christendom'},
  ),
  'fiefdom': _ClozeCfg(
    blank: 'fiefdom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fiefdom'},
  ),
  'queendom': _ClozeCfg(
    blank: 'queendom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'queendom'},
  ),
  'tsardom': _ClozeCfg(
    blank: 'tsardom',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'tsardom'},
  ),
};