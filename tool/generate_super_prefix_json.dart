// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 super- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 super- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'super-',
      'meaning_ko': '위, 넘어서 / 아주, 매우 / 뛰어난',
      'note_ko':
          "super-는 'above / beyond / very'의 뜻으로, "
          'market→supermarket(큰 시장), natural→supernatural(자연을 넘어선)처럼 '
          '크기·정도·우위가 더함을 나타냅니다. sub-의 반대 느낌으로 학습하면 좋습니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_super',
        'grade': 'middle',
        'name_ko': 'super- 접두어',
        'name_en': 'Prefix super-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_super_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} super- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'superheat',
  'supercharge',
  'superimpose',
  'supersede',
  'supersize',
};

const _nouns = {
  'supermarket',
  'superstar',
  'supervisor',
  'superpower',
  'superhero',
  'superglue',
  'superstructure',
  'superintendent',
  'supercontinent',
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
    'supermarket',
    '슈퍼마켓, 대형 마트',
    structureKo: 'super(크고) + market(시장) = 큰 시장 = 슈퍼마켓',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '크고, 뛰어난'},
      {'form': 'market', 'role': 'root', 'meaning_ko': '시장'},
    ],
    syns: [('grocery store', '식료품점'), ('mart', '마트')],
    ants: [('small shop', '작은 가게')],
    ex: 'My mother buys fresh fruit at the supermarket every week.',
    exampleKo: '어머니는 매주 슈퍼마켓에서 신선한 과일을 산다.',
  ),
  _g(
    'superstar',
    '슈퍼스타, 최고 인기 스타',
    structureKo: 'super(최고) + star(스타) = 최고의 스타 = 슈퍼스타',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '최고의'},
      {'form': 'star', 'role': 'root', 'meaning_ko': '스타'},
    ],
    syns: [('celebrity', '유명인'), ('idol', '아이돌'), ('top performer', '톱스타')],
    ants: [('unknown', '무명인'), ('amateur', '아마추어')],
    ex: 'The young singer became a superstar after her first album.',
    exampleKo: '그 젊은 가수는 첫 앨범 후 슈퍼스타가 되었다.',
  ),
  _g(
    'supernatural',
    '초자연적인',
    structureKo: 'super(넘어서) + natural(자연의) = 자연을 넘어선 = 초자연적인',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'natural', 'role': 'root', 'meaning_ko': '자연의'},
    ],
    syns: [('magical', '마법적인'), ('mysterious', '신비한'), ('paranormal', '초자연적')],
    ants: [('natural', '자연의'), ('ordinary', '평범한'), ('scientific', '과학적인')],
    ex: 'The movie is about supernatural events in an old village.',
    exampleKo: '그 영화는 오래된 마을의 초자연적 사건을 다룬다.',
  ),
  _g(
    'supervisor',
    '감독자, 관리자',
    structureKo: 'super(위) + visor(보는 사람) = 위에서 보는 사람 = 감독자',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '위, 감독'},
      {'form': 'vis', 'role': 'root', 'meaning_ko': '보다'},
      {'form': 'or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('manager', '관리자'), ('overseer', '감독관'), ('boss', '상사')],
    ants: [('worker', '근로자'), ('subordinate', '부하')],
    ex: 'Our lab supervisor checked the safety rules carefully.',
    exampleKo: '우리 실험실 감독자는 안전 규칙을 꼼꼼히 확인했다.',
  ),
  _g(
    'superior',
    '우수한, 상급의 / 상사',
    structureKo: 'super(위) + ior(비교) = 더 위의 = 우수한, 상급의',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '위, 더'},
      {'form': 'ior', 'role': 'suffix', 'meaning_ko': '비교(더 ~한)'},
    ],
    syns: [('better', '더 나은'), ('higher', '상위의'), ('excellent', '뛰어난')],
    ants: [('inferior', '열등한'), ('lower', '하위의'), ('worse', '더 나쁜')],
    ex: 'This brand is superior in quality to the cheaper one.',
    exampleKo: '이 브랜드는 값싼 것보다 품질이 우수하다.',
  ),
  _g(
    'superhuman',
    '초인적인, 인간의 힘을 넘는',
    structureKo: 'super(넘어서) + human(인간) = 인간을 넘어선 = 초인적인',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'human', 'role': 'root', 'meaning_ko': '인간'},
    ],
    syns: [('extraordinary', '비범한'), ('heroic', '영웅적인')],
    ants: [('ordinary', '평범한'), ('human', '인간적인'), ('weak', '약한')],
    ex: 'Finishing the race in that heat seemed almost superhuman.',
    exampleKo: '그 더위에서 경주를 끝낸 것은 거의 초인적으로 보였다.',
  ),
  _g(
    'superpower',
    '초강대국 / 초능력',
    structureKo: 'super(초) + power(힘, 국력) = 초(級) 힘 = 초강대국, 초능력',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '초, 넘치는'},
      {'form': 'power', 'role': 'root', 'meaning_ko': '힘, 국력'},
    ],
    syns: [('great power', '강대국'), ('special ability', '특수 능력')],
    ants: [('weak nation', '약소국'), ('ordinary ability', '평범한 능력')],
    ex: 'The comic hero used a superpower to stop the falling bridge.',
    exampleKo: '그 만화 영웅은 떨어지는 다리를 막기 위해 초능력을 사용했다.',
  ),
  _g(
    'superhero',
    '슈퍼히어로',
    structureKo: 'super(초) + hero(영웅) = 초영웅 = 슈퍼히어로',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '초, 뛰어난'},
      {'form': 'hero', 'role': 'root', 'meaning_ko': '영웅'},
    ],
    syns: [('champion', '영웅'), ('crime fighter', '범죄와 싸우는 영웅')],
    ants: [('villain', '악당'), ('ordinary person', '평범한 사람')],
    ex: 'Children dressed as superheroes for the school festival.',
    exampleKo: '아이들은 학교 축제에 슈퍼히어로 복장을 하고 왔다.',
  ),
  _g(
    'superglue',
    '강력 접착제, 순간 접착제',
    structureKo: 'super(매우) + glue(접착제) = 아주 강한 접착제',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '매우, 강한'},
      {'form': 'glue', 'role': 'root', 'meaning_ko': '접착제'},
    ],
    syns: [('strong adhesive', '강력 접착제'), ('instant glue', '순간 접착제')],
    ants: [('weak glue', '약한 접착제'), ('tape', '테이프')],
    ex: 'Be careful when you use superglue on plastic models.',
    exampleKo: '플라스틱 모형에 강력 접착제를 쓸 때는 조심하세요.',
  ),
  _g(
    'superheat',
    '과열시키다',
    structureKo: 'super(지나치게) + heat(가열하다) = 지나치게 가열하다 = 과열시키다',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '지나치게'},
      {'form': 'heat', 'role': 'root', 'meaning_ko': '가열하다'},
    ],
    syns: [('overheat', '과열시키다'), ('heat excessively', '지나치게 데우다')],
    ants: [('cool', '식히다'), ('warm gently', '살짝 데우다')],
    ex: 'Do not superheat the milk in the microwave.',
    exampleKo: '전자레인지에서 우유를 과열시키지 마세요.',
  ),
  _g(
    'supercharge',
    '강화하다, (엔진에) 과급을 걸다',
    structureKo: 'super(강하게) + charge(충전·가압) = 강하게 충전·가압 = 강화하다',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '강하게, 초'},
      {'form': 'charge', 'role': 'root', 'meaning_ko': '충전, 가압'},
    ],
    syns: [('boost', '강화하다'), ('power up', '파워를 높이다')],
    ants: [('weaken', '약화시키다'), ('drain', '방전시키다')],
    ex: 'The coach tried to supercharge the team before the final.',
    exampleKo: '코치는 결승 전에 팀의 사기를 끌어올리려 했다.',
  ),
  _g(
    'superimpose',
    '겹쳐 놓다, 덧씌우다',
    structureKo: 'super(위) + impose(놓다) = 위에 놓다 = 겹쳐 놓다',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '위에'},
      {'form': 'impose', 'role': 'root', 'meaning_ko': '놓다, 얹다'},
    ],
    syns: [('overlay', '덧씌우다'), ('place over', '위에 놓다')],
    ants: [('remove', '제거하다'), ('separate', '분리하다')],
    ex: 'You can superimpose one image on another in this app.',
    exampleKo: '이 앱에서는 한 이미지를 다른 이미지 위에 겹칠 수 있다.',
  ),
  _g(
    'superstructure',
    '상부 구조, 상층 구조',
    structureKo: 'super(위) + structure(구조) = 위쪽 구조 = 상부 구조',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '위'},
      {'form': 'structure', 'role': 'root', 'meaning_ko': '구조'},
    ],
    syns: [('upper structure', '상부 구조'), ('top part', '윗부분')],
    ants: [('foundation', '기초'), ('substructure', '하부 구조')],
    ex: 'Engineers inspected the bridge superstructure after the storm.',
    exampleKo: '기술자들은 폭풍 후 다리의 상부 구조를 점검했다.',
  ),
  _g(
    'supersede',
    '대체하다, 이어받다',
    structureKo: 'super(위) + sede(앉다) = 위 자리에 앉다 = 대체하다, 이어받다',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '위, 대신'},
      {'form': 'sede', 'role': 'root', 'meaning_ko': '앉다'},
    ],
    syns: [('replace', '대체하다'), ('take over', '이어받다'), ('supplant', '대신하다')],
    ants: [('keep', '유지하다'), ('retain', '보유하다')],
    ex: 'New safety rules will supersede the old ones next month.',
    exampleKo: '새 안전 규정이 다음 달에 기존 규정을 대체할 것이다.',
  ),
  _g(
    'superintendent',
    '관리자, 학교장(미)',
    structureKo: 'super(위) + intend(관리하다) + ent(사람) = 위에서 관리하는 사람',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '위'},
      {'form': 'intend', 'role': 'root', 'meaning_ko': '관리하다, 목적하다'},
      {'form': 'ent', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('director', '관리자'), ('principal', '교장'), ('manager', '관리자')],
    ants: [('staff', '직원'), ('student', '학생')],
    ex: 'The superintendent visited our school last spring.',
    exampleKo: '교육감이 지난봄에 우리 학교를 방문했다.',
  ),
  _g(
    'supercontinent',
    '초대륙',
    structureKo: 'super(초) + continent(대륙) = 거대한 대륙 = 초대륙',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '초, 거대한'},
      {'form': 'continent', 'role': 'root', 'meaning_ko': '대륙'},
    ],
    syns: [('giant landmass', '거대 육지'), ('Pangaea', '판게아')],
    ants: [('island', '섬'), ('small land', '작은 땅')],
    ex: 'Scientists study how a supercontinent later broke apart.',
    exampleKo: '과학자들은 초대륙이 나중에 어떻게 갈라졌는지 연구한다.',
  ),
  _g(
    'supersize',
    '특대로 하다, 크기를 키우다',
    structureKo: 'super(초) + size(크기) = 크기를 초과하게 = 특대로 하다',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '초, 매우'},
      {'form': 'size', 'role': 'root', 'meaning_ko': '크기'},
    ],
    syns: [('enlarge', '크게 하다'), ('upgrade size', '사이즈 업하다')],
    ants: [('shrink', '줄이다'), ('downsize', '축소하다')],
    ex: 'He chose to supersize his drink at the fast-food restaurant.',
    exampleKo: '그는 패스트푸드점에서 음료를 특대 사이즈로 골랐다.',
  ),
  _g(
    'superfluous',
    '불필요한, 과잉의',
    structureKo: 'super(넘침) + flu(흐르다) + ous = 넘쳐 흐르는 = 불필요한, 과잉의',
    parts: [
      {'form': 'super', 'role': 'prefix', 'meaning_ko': '넘침'},
      {'form': 'flu', 'role': 'root', 'meaning_ko': '흐르다'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('unnecessary', '불필요한'), ('extra', '여분의'), ('redundant', '중복된')],
    ants: [('necessary', '필요한'), ('essential', '필수적인')],
    ex: 'Remove superfluous words to make your essay clearer.',
    exampleKo: '에세이를 더 분명하게 하려면 불필요한 단어를 제거하세요.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'supermarket': _ClozeCfg(
    blank: 'supermarket',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'supermarket'},
  ),
  'superstar': _ClozeCfg(
    blank: 'superstar',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'superstar'},
  ),
  'supernatural': _ClozeCfg(
    blank: 'supernatural',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'supernatural'},
  ),
  'supervisor': _ClozeCfg(
    blank: 'supervisor',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'supervisor'},
  ),
  'superior': _ClozeCfg(
    blank: 'superior',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'superior'},
  ),
  'superhuman': _ClozeCfg(
    blank: 'superhuman',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'superhuman'},
  ),
  'superpower': _ClozeCfg(
    blank: 'superpower',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'superpower'},
  ),
  'superhero': _ClozeCfg(
    blank: 'superheroes',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'superhero'},
  ),
  'superglue': _ClozeCfg(
    blank: 'superglue',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'superglue'},
  ),
  'superheat': _ClozeCfg(
    blank: 'superheat',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'superheats', 'past': 'superheated'},
  ),
  'supercharge': _ClozeCfg(
    blank: 'supercharge',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'supercharges', 'past': 'supercharged'},
  ),
  'superimpose': _ClozeCfg(
    blank: 'superimpose',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'superimposes', 'past': 'superimposed'},
  ),
  'superstructure': _ClozeCfg(
    blank: 'superstructure',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'superstructure'},
  ),
  'supersede': _ClozeCfg(
    blank: 'supersede',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'supersedes', 'past': 'superseded'},
  ),
  'superintendent': _ClozeCfg(
    blank: 'superintendent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'superintendent'},
  ),
  'supercontinent': _ClozeCfg(
    blank: 'supercontinent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'supercontinent'},
  ),
  'supersize': _ClozeCfg(
    blank: 'supersize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'supersizes', 'past': 'supersized'},
  ),
  'superfluous': _ClozeCfg(
    blank: 'superfluous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'superfluous'},
  ),
};