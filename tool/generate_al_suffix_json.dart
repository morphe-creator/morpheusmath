// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -al 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -al 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-al',
      'meaning_ko': '~의, ~적인',
      'note_ko':
          "-al은 '~의, ~적인(of, relating to)'는 뜻의 형용사 접미어입니다. "
          'nature→natural(자연의), nation→national(국가의), music→musical(음악의)처럼 '
          '명사·라틴어 어근 뒤에 붙어 \'~에 관한, ~와 관련된\' 성질을 나타냅니다. '
          'person→personal(개인의), emotion→emotional(감정적인)처럼 '
          '사람·사물의 특성을 형용사로 만듭니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_al',
        'grade': 'middle',
        'name_ko': '-al 접미어',
        'name_en': 'Suffix -al',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_al_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -al suffix groups to $path');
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
    'personal',
    '개인적인, 사적인',
    priority: 3,
    structureKo: 'person(사람) + -al(~의) = 개인의',
    parts: [
      {'form': 'person', 'role': 'root', 'meaning_ko': '사람'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('private', '사적인'), ('individual', '개인의')],
    ants: [('public', '공적인'), ('general', '일반적인')],
    ex: 'Please keep your personal information safe online.',
    exampleKo: '온라인에서 개인 정보를 안전하게 지키세요.',
  ),
  _g(
    'natural',
    '자연의, 자연스러운',
    priority: 3,
    structureKo: 'nature(자연) + -al(~의) = 자연의',
    parts: [
      {'form': 'nature', 'role': 'root', 'meaning_ko': '자연'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('organic', '자연의'), ('innate', '타고난')],
    ants: [('artificial', '인공의'), ('unnatural', '부자연스러운')],
    ex: 'We visited a natural park during our field trip.',
    exampleKo: '현장 학습 중에 자연 공원을 방문했다.',
  ),
  _g(
    'national',
    '국가의, 전국적인',
    priority: 3,
    structureKo: 'nation(국가) + -al(~의) = 국가의',
    parts: [
      {'form': 'nation', 'role': 'root', 'meaning_ko': '국가'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('nationwide', '전국적인'), ('federal', '연방의')],
    ants: [('local', '지역의'), ('international', '국제적인')],
    ex: 'The national anthem played before the game started.',
    exampleKo: '경기가 시작되기 전에 국가가 연주되었다.',
  ),
  _g(
    'normal',
    '정상적인, 보통의',
    priority: 3,
    structureKo: 'norm(규범) + -al(~적인) = 정상적인',
    parts: [
      {'form': 'norm', 'role': 'root', 'meaning_ko': '규범, 기준'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('usual', '보통의'), ('typical', '전형적인')],
    ants: [('abnormal', '비정상적인'), ('unusual', '특이한')],
    ex: 'It is normal to feel nervous on the first day of school.',
    exampleKo: '학교 첫날 긴장하는 것은 정상이다.',
  ),
  _g(
    'final',
    '마지막의, 최종의',
    priority: 3,
    structureKo: 'fin(끝) + -al(~의) = 마지막의',
    parts: [
      {'form': 'fin', 'role': 'root', 'meaning_ko': '끝'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('last', '마지막의'), ('ultimate', '최종의')],
    ants: [('first', '첫 번째의'), ('initial', '초기의')],
    ex: 'The final exam will cover all chapters we studied.',
    exampleKo: '기말 시험은 우리가 공부한 모든 단원을 다룬다.',
  ),
  _g(
    'special',
    '특별한',
    priority: 3,
    structureKo: 'speci(특별) + -al(~한) = 특별한',
    parts: [
      {'form': 'speci', 'role': 'root', 'meaning_ko': '특별'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('unique', '특별한'), ('particular', '특정한')],
    ants: [('ordinary', '평범한'), ('common', '흔한')],
    ex: 'Our class prepared a special performance for parents day.',
    exampleKo: '우리 반은 학부모 날을 위해 특별한 공연을 준비했다.',
  ),
  _g(
    'practical',
    '실용적인, 실제적인',
    priority: 2,
    structureKo: 'pract(실천) + -al(~적인) = 실용적인',
    parts: [
      {'form': 'pract', 'role': 'root', 'meaning_ko': '실천, 행동'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('useful', '유용한'), ('realistic', '현실적인')],
    ants: [('impractical', '비현실적인'), ('theoretical', '이론적인')],
    ex: 'The teacher gave us practical tips for note-taking.',
    exampleKo: '선생님이 필기에 대한 실용적인 팁을 주셨다.',
  ),
  _g(
    'medical',
    '의학의, 의료의',
    priority: 2,
    structureKo: 'medic(의학) + -al(~의) = 의학의',
    parts: [
      {'form': 'medic', 'role': 'root', 'meaning_ko': '의학, 치료'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('clinical', '임상의'), ('therapeutic', '치료의')],
    ants: [('nonmedical', '비의학적인')],
    ex: 'Students learned basic medical vocabulary in health class.',
    exampleKo: '학생들은 보건 수업에서 기본 의료 어휘를 배웠다.',
  ),
  _g(
    'cultural',
    '문화의',
    priority: 2,
    structureKo: 'culture(문화) + -al(~의) = 문화의',
    parts: [
      {'form': 'culture', 'role': 'root', 'meaning_ko': '문화'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('traditional', '전통적인'), ('artistic', '예술적인')],
    ants: [('modern', '현대적인'), ('foreign', '외국의')],
    ex: 'The festival showed many cultural traditions from Asia.',
    exampleKo: '축제는 아시아의 여러 문화 전통을 보여 주었다.',
  ),
  _g(
    'musical',
    '음악의',
    priority: 2,
    structureKo: 'music(음악) + -al(~의) = 음악의',
    parts: [
      {'form': 'music', 'role': 'root', 'meaning_ko': '음악'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('melodic', '멜로디 있는'), ('tuneful', '음악적인')],
    ants: [('unmusical', '음악적이지 않은'), ('toneless', '음정 없는')],
    ex: 'She joined the musical club to practice the piano.',
    exampleKo: '그녀는 피아노 연습을 위해 음악 동아리에 가입했다.',
  ),
  _g(
    'regional',
    '지역의',
    priority: 2,
    structureKo: 'region(지역) + -al(~의) = 지역의',
    parts: [
      {'form': 'region', 'role': 'root', 'meaning_ko': '지역'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('local', '지역의'), ('territorial', '영토의')],
    ants: [('national', '국가의'), ('global', '세계적인')],
    ex: 'Each regional team brought food from its hometown.',
    exampleKo: '각 지역 팀이 고향 음식을 가져왔다.',
  ),
  _g(
    'seasonal',
    '계절의, 제철의',
    priority: 2,
    structureKo: 'season(계절) + -al(~의) = 계절의',
    parts: [
      {'form': 'season', 'role': 'root', 'meaning_ko': '계절'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('periodic', '주기적인'), ('cyclical', '순환하는')],
    ants: [('continuous', '연중무휴의'), ('perpetual', '영구적인')],
    ex: 'The menu changes with seasonal vegetables from local farms.',
    exampleKo: '메뉴는 지역 농장의 제철 채소에 따라 바뀐다.',
  ),
  _g(
    'historical',
    '역사적인',
    priority: 1,
    structureKo: 'history(역사) + -al(~적인) = 역사적인',
    parts: [
      {'form': 'history', 'role': 'root', 'meaning_ko': '역사'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('past', '과거의'), ('ancient', '고대의')],
    ants: [('contemporary', '현대의'), ('current', '현재의')],
    ex: 'We read a historical novel about the Korean War.',
    exampleKo: '우리는 한국 전쟁에 관한 역사 소설을 읽었다.',
  ),
  _g(
    'emotional',
    '감정적인',
    priority: 1,
    structureKo: 'emotion(감정) + -al(~적인) = 감정적인',
    parts: [
      {'form': 'emotion', 'role': 'root', 'meaning_ko': '감정'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('feeling', '감정적인'), ('sensitive', '민감한')],
    ants: [('unemotional', '감정 없는'), ('stoic', '냉정한')],
    ex: 'The graduation speech was emotional for everyone.',
    exampleKo: '졸업 연설은 모두에게 감동적이었다.',
  ),
  _g(
    'additional',
    '추가의',
    priority: 1,
    structureKo: 'addition(추가) + -al(~의) = 추가의',
    parts: [
      {'form': 'addition', 'role': 'root', 'meaning_ko': '추가'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('extra', '추가의'), ('further', '더 많은')],
    ants: [('basic', '기본의'), ('essential', '필수의')],
    ex: 'The teacher assigned additional homework over the weekend.',
    exampleKo: '선생님이 주말 동안 추가 숙제를 내 주셨다.',
  ),
  _g(
    'original',
    '원래의, 독창적인',
    priority: 1,
    structureKo: 'origin(기원) + -al(~의) = 원래의',
    parts: [
      {'form': 'origin', 'role': 'root', 'meaning_ko': '기원, 출발'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('initial', '원래의'), ('creative', '창의적인')],
    ants: [('copied', '복사된'), ('derivative', '파생적인')],
    ex: 'Please submit your original ideas for the science project.',
    exampleKo: '과학 프로젝트를 위한 독창적인 아이디어를 제출하세요.',
  ),
  _g(
    'critical',
    '비판적인, 중요한',
    priority: 1,
    structureKo: 'critic(비판) + -al(~적인) = 비판적인',
    parts: [
      {'form': 'critic', 'role': 'root', 'meaning_ko': '비판, 판단'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('crucial', '중요한'), ('vital', '필수적인')],
    ants: [('unimportant', '중요하지 않은'), ('trivial', '사소한')],
    ex: 'Clean water is critical for health in our community.',
    exampleKo: '깨끗한 물은 우리 지역 사회의 건강에 매우 중요하다.',
  ),
  _g(
    'legal',
    '법적인, 합법적인',
    priority: 1,
    structureKo: 'leg(법) + -al(~의) = 법적인',
    parts: [
      {'form': 'leg', 'role': 'root', 'meaning_ko': '법'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('lawful', '합법적인'), ('valid', '유효한')],
    ants: [('illegal', '불법의'), ('unlawful', '위법의')],
    ex: 'Students discussed legal rights in civics class.',
    exampleKo: '학생들은 시민 수업에서 법적 권리에 대해 토론했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'personal': _ClozeCfg(
    blank: 'personal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'personal'},
  ),
  'natural': _ClozeCfg(
    blank: 'natural',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'natural'},
  ),
  'national': _ClozeCfg(
    blank: 'national',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'national'},
  ),
  'normal': _ClozeCfg(
    blank: 'normal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'normal'},
  ),
  'final': _ClozeCfg(
    blank: 'final',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'final'},
  ),
  'special': _ClozeCfg(
    blank: 'special',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'special'},
  ),
  'practical': _ClozeCfg(
    blank: 'practical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'practical'},
  ),
  'medical': _ClozeCfg(
    blank: 'medical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'medical'},
  ),
  'cultural': _ClozeCfg(
    blank: 'cultural',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'cultural'},
  ),
  'musical': _ClozeCfg(
    blank: 'musical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'musical'},
  ),
  'regional': _ClozeCfg(
    blank: 'regional',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'regional'},
  ),
  'seasonal': _ClozeCfg(
    blank: 'seasonal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'seasonal'},
  ),
  'historical': _ClozeCfg(
    blank: 'historical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'historical'},
  ),
  'emotional': _ClozeCfg(
    blank: 'emotional',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'emotional'},
  ),
  'additional': _ClozeCfg(
    blank: 'additional',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'additional'},
  ),
  'original': _ClozeCfg(
    blank: 'original',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'original'},
  ),
  'critical': _ClozeCfg(
    blank: 'critical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'critical'},
  ),
  'legal': _ClozeCfg(
    blank: 'legal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'legal'},
  ),
};