// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ive 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -ive 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ive',
      'meaning_ko': '~하는 성질의, ~하는 경향이 있는',
      'note_ko':
          "-ive는 '~하는 성질의', '~하는 경향이 있는' 뜻의 형용사 접미어입니다. "
          'act→active(활동적인), create→creative(창의적인), attract→attractive(매력적인)처럼 '
          '동사·명사 어근 뒤에 붙습니다. -ative, -itive 형태로 철자가 달라지는 경우도 있으나 '
          '뜻은 같습니다. -ion(명사), -ive(형용사), -ity(명사)가 함께 쓰이는 경우도 많습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ive',
        'grade': 'middle',
        'name_ko': '-ive 접미어',
        'name_en': 'Suffix -ive',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ive_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ive suffix groups to $path');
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
    'active',
    '활동적인, 적극적인',
    priority: 3,
    structureKo: 'act(행동) + -ive(~하는 성질의) = 활동적인',
    parts: [
      {'form': 'act', 'role': 'root', 'meaning_ko': '행동, 움직이다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('energetic', '활기찬'), ('lively', '생기 있는')],
    ants: [('inactive', '비활동적인'), ('lazy', '게으른')],
    ex: 'She leads an active lifestyle with daily exercise.',
    exampleKo: '그녀는 매일 운동하며 활동적인 생활 방식을 유지한다.',
  ),
  _g(
    'creative',
    '창의적인',
    priority: 3,
    structureKo: 'creat(창조) + -ive(~하는 성질의) = 창의적인',
    parts: [
      {'form': 'creat', 'role': 'root', 'meaning_ko': '창조하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('imaginative', '상상력 있는'), ('innovative', '혁신적인')],
    ants: [('uncreative', '창의적이지 않은'), ('conventional', '전통적인')],
    ex: 'The creative student designed a unique science project.',
    exampleKo: '창의적인 학생이 독특한 과학 프로젝트를 설계했다.',
  ),
  _g(
    'attractive',
    '매력적인, 끌리는',
    priority: 3,
    structureKo: 'attract(끌다) + -ive(~하는 성질의) = 매력적인',
    parts: [
      {'form': 'attract', 'role': 'root', 'meaning_ko': '끌다, 매혹하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('appealing', '매력적인'), ('charming', '매혹적인')],
    ants: [('unattractive', '매력 없는'), ('plain', '평범한')],
    ex: 'The attractive poster caught everyone\'s attention.',
    exampleKo: '매력적인 포스터가 모두의 관심을 끌었다.',
  ),
  _g(
    'expensive',
    '비싼, 값비싼',
    priority: 3,
    structureKo: 'expens(비용) + -ive(~하는 성질의) = 비용이 많이 드는',
    parts: [
      {'form': 'expens', 'role': 'root', 'meaning_ko': '비용, 지출'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('costly', '값비싼'), ('pricey', '비싼')],
    ants: [('cheap', '싼'), ('affordable', '감당할 수 있는')],
    ex: 'The expensive laptop was beyond our budget.',
    exampleKo: '비싼 노트북은 우리 예산을 넘었다.',
  ),
  _g(
    'effective',
    '효과적인',
    priority: 3,
    structureKo: 'effect(효과) + -ive(~하는 성질의) = 효과적인',
    parts: [
      {'form': 'effect', 'role': 'root', 'meaning_ko': '효과, 결과'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('efficient', '효율적인'), ('successful', '성공적인')],
    ants: [('ineffective', '효과 없는'), ('useless', '쓸모없는')],
    ex: 'Hand washing is an effective way to prevent illness.',
    exampleKo: '손 씻기는 질병을 예방하는 효과적인 방법이다.',
  ),
  _g(
    'positive',
    '긍정적인',
    priority: 3,
    structureKo: 'posit(긍정) + -ive(~하는 성질의) = 긍정적인',
    parts: [
      {'form': 'posit', 'role': 'root', 'meaning_ko': '긍정, 확정하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('optimistic', '낙관적인'), ('hopeful', '희망적인')],
    ants: [('negative', '부정적인'), ('pessimistic', '비관적인')],
    ex: 'Try to keep a positive attitude during difficult times.',
    exampleKo: '어려운 시기에 긍정적인 태도를 유지하려고 노력하세요.',
  ),
  _g(
    'sensitive',
    '민감한, 예민한',
    priority: 2,
    structureKo: 'sens(감각) + -itive(~하는 성질의) = 민감한',
    parts: [
      {'form': 'sens', 'role': 'root', 'meaning_ko': '감각, 느끼다'},
      {'form': 'itive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('delicate', '섬세한'), ('responsive', '반응하는')],
    ants: [('insensitive', '둔감한'), ('tough', '강한')],
    ex: 'She has sensitive skin that reacts to strong soap.',
    exampleKo: '그녀는 강한 비누에 반응하는 민감한 피부를 가지고 있다.',
  ),
  _g(
    'productive',
    '생산적인, 성과 있는',
    priority: 2,
    structureKo: 'product(생산) + -ive(~하는 성질의) = 생산적인',
    parts: [
      {'form': 'product', 'role': 'root', 'meaning_ko': '생산, 만들다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('fruitful', '결실 있는'), ('efficient', '효율적인')],
    ants: [('unproductive', '비생산적인'), ('wasteful', '낭비하는')],
    ex: 'We had a productive meeting and finished the plan.',
    exampleKo: '우리는 생산적인 회의를 하고 계획을 마쳤다.',
  ),
  _g(
    'protective',
    '보호하는, 보호용의',
    priority: 2,
    structureKo: 'protect(보호) + -ive(~하는 성질의) = 보호하는',
    parts: [
      {'form': 'protect', 'role': 'root', 'meaning_ko': '보호하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('defensive', '방어적인'), ('safeguarding', '보호하는')],
    ants: [('harmful', '해로운'), ('dangerous', '위험한')],
    ex: 'Wear protective gloves when handling chemicals.',
    exampleKo: '화학 물질을 다룰 때 보호용 장갑을 착용하세요.',
  ),
  _g(
    'competitive',
    '경쟁적인, 경쟁력 있는',
    priority: 2,
    structureKo: 'compet(경쟁) + -itive(~하는 성질의) = 경쟁적인',
    parts: [
      {'form': 'compet', 'role': 'root', 'meaning_ko': '경쟁하다'},
      {'form': 'itive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('ambitious', '야심 있는'), ('aggressive', '적극적인')],
    ants: [('uncompetitive', '경쟁력 없는'), ('passive', '수동적인')],
    ex: 'Our school has a competitive sports team.',
    exampleKo: '우리 학교에는 경쟁력 있는 운동팀이 있다.',
  ),
  _g(
    'informative',
    '유익한, 정보를 주는',
    priority: 2,
    structureKo: 'inform(정보) + -ative(~하는 성질의) = 정보를 주는',
    parts: [
      {'form': 'inform', 'role': 'root', 'meaning_ko': '알리다, 정보'},
      {'form': 'ative', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('educational', '교육적인'), ('enlightening', '깨우치는')],
    ants: [('uninformative', '정보가 없는'), ('misleading', '오해를 불러일으키는')],
    ex: 'The documentary was informative and easy to understand.',
    exampleKo: '그 다큐멘터리는 유익하고 이해하기 쉬웠다.',
  ),
  _g(
    'impressive',
    '인상적인',
    priority: 2,
    structureKo: 'impress(인상) + -ive(~하는 성질의) = 인상적인',
    parts: [
      {'form': 'impress', 'role': 'root', 'meaning_ko': '인상을 주다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('remarkable', '놀라운'), ('striking', '두드러진')],
    ants: [('unimpressive', '인상적이지 않은'), ('ordinary', '평범한')],
    ex: 'His impressive speech won first prize.',
    exampleKo: '그의 인상적인 연설이 일등상을 받았다.',
  ),
  _g(
    'exclusive',
    '독점적인, 배타적인',
    priority: 1,
    structureKo: 'exclus(배제) + -ive(~하는 성질의) = 배타적인',
    parts: [
      {'form': 'exclus', 'role': 'root', 'meaning_ko': '배제하다, 독점하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('private', '비공개의'), ('selective', '선별적인')],
    ants: [('inclusive', '포괄적인'), ('open', '열린')],
    ex: 'The club offers exclusive access to special events.',
    exampleKo: '그 클럽은 특별 행사에 독점적인 접근을 제공한다.',
  ),
  _g(
    'inclusive',
    '포괄적인, 모두를 포함하는',
    priority: 1,
    structureKo: 'inclus(포함) + -ive(~하는 성질의) = 포괄적인',
    parts: [
      {'form': 'inclus', 'role': 'root', 'meaning_ko': '포함하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('welcoming', '환영하는'), ('comprehensive', '포괄적인')],
    ants: [('exclusive', '배타적인'), ('excluding', '배제하는')],
    ex: 'Our school promotes an inclusive community for all students.',
    exampleKo: '우리 학교는 모든 학생을 위한 포괄적인 공동체를 장려한다.',
  ),
  _g(
    'persuasive',
    '설득력 있는',
    priority: 1,
    structureKo: 'persuas(설득) + -ive(~하는 성질의) = 설득력 있는',
    parts: [
      {'form': 'persuas', 'role': 'root', 'meaning_ko': '설득하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('convincing', '설득력 있는'), ('compelling', '강력한')],
    ants: [('unconvincing', '설득력 없는'), ('weak', '약한')],
    ex: 'She gave a persuasive argument during the debate.',
    exampleKo: '그녀는 토론 중 설득력 있는 주장을 펼쳤다.',
  ),
  _g(
    'decisive',
    '결단력 있는, 단호한',
    priority: 1,
    structureKo: 'decis(결정) + -ive(~하는 성질의) = 결단력 있는',
    parts: [
      {'form': 'decis', 'role': 'root', 'meaning_ko': '결정하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('resolute', '단호한'), ('firm', '확고한')],
    ants: [('hesitant', '주저하는'), ('indecisive', '우유부단한')],
    ex: 'The captain made a decisive move in the final minute.',
    exampleKo: '주장이 마지막 1분에 결단력 있는 수를 뒀다.',
  ),
  _g(
    'repetitive',
    '반복적인',
    priority: 1,
    structureKo: 'repet(반복) + -itive(~하는 성질의) = 반복적인',
    parts: [
      {'form': 'repet', 'role': 'root', 'meaning_ko': '반복하다'},
      {'form': 'itive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('monotonous', '단조로운'), ('recurring', '되풀이되는')],
    ants: [('varied', '다양한'), ('diverse', '다채로운')],
    ex: 'The repetitive exercises helped students memorize formulas.',
    exampleKo: '반복적인 연습이 학생들의 공식 암기를 도왔다.',
  ),
  _g(
    'destructive',
    '파괴적인',
    priority: 1,
    structureKo: 'destruct(파괴) + -ive(~하는 성질의) = 파괴적인',
    parts: [
      {'form': 'destruct', 'role': 'root', 'meaning_ko': '파괴하다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~하는 성질의'},
    ],
    syns: [('devastating', '파괴적인'), ('harmful', '해로운')],
    ants: [('constructive', '건설적인'), ('beneficial', '유익한')],
    ex: 'The destructive hurricane damaged many coastal homes.',
    exampleKo: '파괴적인 허리케인이 해안 지역의 많은 집을 손상시켰다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'active': _ClozeCfg(
    blank: 'active',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'active'},
  ),
  'creative': _ClozeCfg(
    blank: 'creative',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'creative'},
  ),
  'attractive': _ClozeCfg(
    blank: 'attractive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'attractive'},
  ),
  'expensive': _ClozeCfg(
    blank: 'expensive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'expensive'},
  ),
  'effective': _ClozeCfg(
    blank: 'effective',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'effective'},
  ),
  'positive': _ClozeCfg(
    blank: 'positive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'positive'},
  ),
  'sensitive': _ClozeCfg(
    blank: 'sensitive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sensitive'},
  ),
  'productive': _ClozeCfg(
    blank: 'productive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'productive'},
  ),
  'protective': _ClozeCfg(
    blank: 'protective',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'protective'},
  ),
  'competitive': _ClozeCfg(
    blank: 'competitive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'competitive'},
  ),
  'informative': _ClozeCfg(
    blank: 'informative',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'informative'},
  ),
  'impressive': _ClozeCfg(
    blank: 'impressive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'impressive'},
  ),
  'exclusive': _ClozeCfg(
    blank: 'exclusive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'exclusive'},
  ),
  'inclusive': _ClozeCfg(
    blank: 'inclusive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inclusive'},
  ),
  'persuasive': _ClozeCfg(
    blank: 'persuasive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'persuasive'},
  ),
  'decisive': _ClozeCfg(
    blank: 'decisive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'decisive'},
  ),
  'repetitive': _ClozeCfg(
    blank: 'repetitive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'repetitive'},
  ),
  'destructive': _ClozeCfg(
    blank: 'destructive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'destructive'},
  ),
};