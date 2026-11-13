// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ic/-ical 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -ic/-ical 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ic / -ical',
      'meaning_ko': '~의, ~적인, ~와 관련된',
      'note_ko':
          "-ic, -ical은 '~의, ~적인(of, relating to)'는 뜻의 형용사 접미어입니다. "
          'atom→atomic(원자의), music→musical(음악의), history→historic(역사적인)처럼 '
          '명사·그리스어·라틴어 어근 뒤에 붙어 \'~에 관한, ~와 관련된\' 성질을 나타냅니다. '
          'hero→heroic(영웅적인), drama→dramatic(극적인)처럼 '
          '사물·사건의 특성을 형용사로 만듭니다. '
          '-ic과 -ical은 뜻이 비슷하며, -ical은 종종 -ic보다 좀 더 \'~와 관련된\' 느낌을 줍니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ic',
        'grade': 'middle',
        'name_ko': '-ic/-ical 접미어',
        'name_en': 'Suffix -ic / -ical',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ic_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ic/-ical suffix groups to $path');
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
    'classic',
    '고전의, 클래식한',
    priority: 3,
    structureKo: 'class(등급, 유형) + -ic(~의) = 고전의',
    parts: [
      {'form': 'class', 'role': 'root', 'meaning_ko': '등급, 유형'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('traditional', '전통적인'), ('timeless', '변치 않는')],
    ants: [('modern', '현대의'), ('contemporary', '현대적인')],
    ex: 'We listened to classic music during art class.',
    exampleKo: '미술 시간에 클래식 음악을 들었다.',
  ),
  _g(
    'magic',
    '마법의, 신기한',
    priority: 3,
    structureKo: 'mag(마법) + -ic(~의) = 마법의',
    parts: [
      {'form': 'mag', 'role': 'root', 'meaning_ko': '마법'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('magical', '마법 같은'), ('enchanting', '매혹적인')],
    ants: [('ordinary', '평범한'), ('mundane', '일상적인')],
    ex: 'The magic trick amazed everyone at the school festival.',
    exampleKo: '마법 트릭이 학교 축제에서 모두를 놀라게 했다.',
  ),
  _g(
    'electric',
    '전기의',
    priority: 3,
    structureKo: 'electr(전기) + -ic(~의) = 전기의',
    parts: [
      {'form': 'electr', 'role': 'root', 'meaning_ko': '전기'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('electrical', '전기의'), ('powered', '동력의')],
    ants: [('manual', '수동의'), ('gas', '가스의')],
    ex: 'Please unplug the electric fan before cleaning it.',
    exampleKo: '청소하기 전에 전기 선풍기 플러그를 뽑으세요.',
  ),
  _g(
    'specific',
    '구체적인, 특정한',
    priority: 3,
    structureKo: 'specif(특별히 정하다) + -ic(~적인) = 구체적인',
    parts: [
      {'form': 'specif', 'role': 'root', 'meaning_ko': '특별히 정하다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('particular', '특정한'), ('precise', '정확한')],
    ants: [('general', '일반적인'), ('vague', '모호한')],
    ex: 'Give specific examples when you write your essay.',
    exampleKo: '에세이를 쓸 때 구체적인 예를 들어 주세요.',
  ),
  _g(
    'basic',
    '기본의, 기초적인',
    priority: 3,
    structureKo: 'bas(기초) + -ic(~의) = 기본의',
    parts: [
      {'form': 'bas', 'role': 'root', 'meaning_ko': '기초, 바닥'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('fundamental', '기본적인'), ('essential', '필수적인')],
    ants: [('advanced', '고급의'), ('complex', '복잡한')],
    ex: 'Students learned basic math skills in the first unit.',
    exampleKo: '학생들은 첫 단원에서 기본 수학 능력을 배웠다.',
  ),
  _g(
    'plastic',
    '플라스틱의, 가소성 있는',
    priority: 3,
    structureKo: 'plast(성형하다) + -ic(~의) = 플라스틱의',
    parts: [
      {'form': 'plast', 'role': 'root', 'meaning_ko': '성형하다, 빚다'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('synthetic', '합성의'), ('flexible', '유연한')],
    ants: [('metal', '금속의'), ('rigid', '단단한')],
    ex: 'We recycle plastic bottles at our school.',
    exampleKo: '우리 학교에서는 플라스틱 병을 재활용한다.',
  ),
  _g(
    'historic',
    '역사적인, 유서 깊은',
    priority: 2,
    structureKo: 'histor(역사) + -ic(~적인) = 역사적인',
    parts: [
      {'form': 'histor', 'role': 'root', 'meaning_ko': '역사'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('significant', '중요한'), ('landmark', '획기적인')],
    ants: [('insignificant', '중요하지 않은'), ('ordinary', '평범한')],
    ex: 'Our class visited a historic palace downtown.',
    exampleKo: '우리 반은 시내의 역사적인 궁궐을 방문했다.',
  ),
  _g(
    'academic',
    '학업의, 학문적인',
    priority: 2,
    structureKo: 'academ(학문) + -ic(~의) = 학업의',
    parts: [
      {'form': 'academ', 'role': 'root', 'meaning_ko': '학문, 학원'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('scholarly', '학문적인'), ('educational', '교육의')],
    ants: [('practical', '실용적인'), ('nonacademic', '비학문적인')],
    ex: 'Good academic habits help you succeed in exams.',
    exampleKo: '좋은 학업 습관은 시험에서 성공하는 데 도움이 된다.',
  ),
  _g(
    'dramatic',
    '극적인, 연극의',
    priority: 2,
    structureKo: 'dramat(연극) + -ic(~적인) = 극적인',
    parts: [
      {'form': 'dramat', 'role': 'root', 'meaning_ko': '연극, 드라마'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('theatrical', '연극적인'), ('striking', '눈에 띄는')],
    ants: [('subtle', '미묘한'), ('understated', '절제된')],
    ex: 'The dramatic ending surprised everyone in the audience.',
    exampleKo: '극적인 결말이 관객 모두를 놀라게 했다.',
  ),
  _g(
    'economic',
    '경제의, 경제적인',
    priority: 2,
    structureKo: 'econom(경제) + -ic(~의) = 경제의',
    parts: [
      {'form': 'econom', 'role': 'root', 'meaning_ko': '경제, 절약'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('financial', '재정의'), ('monetary', '화폐의')],
    ants: [('political', '정치의'), ('personal', '개인의')],
    ex: 'We discussed economic issues in social studies class.',
    exampleKo: '사회 수업에서 경제 문제를 토론했다.',
  ),
  _g(
    'romantic',
    '로맨틱한, 낭만적인',
    priority: 2,
    structureKo: 'romant(로맨스) + -ic(~적인) = 낭만적인',
    parts: [
      {'form': 'romant', 'role': 'root', 'meaning_ko': '로맨스, 낭만'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('loving', '사랑스러운'), ('sentimental', '감상적인')],
    ants: [('unromantic', '비낭만적인'), ('practical', '현실적인')],
    ex: 'The romantic movie was popular among our friends.',
    exampleKo: '그 로맨틱 영화는 우리 친구들 사이에서 인기가 있었다.',
  ),
  _g(
    'athletic',
    '운동의, 체육의',
    priority: 2,
    structureKo: 'athlet(운동) + -ic(~의) = 운동의',
    parts: [
      {'form': 'athlet', 'role': 'root', 'meaning_ko': '운동, 경기'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('sporty', '스포츠적인'), ('physical', '신체의')],
    ants: [('unathletic', '운동을 못하는'), ('sedentary', '앉아 있는')],
    ex: 'He joined the athletic club to improve his running.',
    exampleKo: '그는 달리기 실력을 키우려고 운동 동아리에 가입했다.',
  ),
  _g(
    'terrific',
    '굉장한, 대단한',
    priority: 1,
    structureKo: 'terrif(강렬함) + -ic(~적인) = 굉장한',
    parts: [
      {'form': 'terrif', 'role': 'root', 'meaning_ko': '강렬함, 두려움'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('wonderful', '훌륭한'), ('amazing', '놀라운')],
    ants: [('terrible', '끔찍한'), ('awful', '지독한')],
    ex: 'You did a terrific job on your science presentation.',
    exampleKo: '과학 발표를 정말 잘했어요.',
  ),
  _g(
    'domestic',
    '국내의, 가정의',
    priority: 1,
    structureKo: 'domest(집) + -ic(~의) = 국내의, 가정의',
    parts: [
      {'form': 'domest', 'role': 'root', 'meaning_ko': '집, 가정'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('household', '가정의'), ('home', '가정의')],
    ants: [('foreign', '외국의'), ('international', '국제적인')],
    ex: 'The news reported on domestic travel during the holiday.',
    exampleKo: '뉴스는 휴일 동안의 국내 여행 소식을 보도했다.',
  ),
  _g(
    'symbolic',
    '상징적인',
    priority: 1,
    structureKo: 'symbol(상징) + -ic(~적인) = 상징적인',
    parts: [
      {'form': 'symbol', 'role': 'root', 'meaning_ko': '상징'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('representative', '대표적인'), ('emblematic', '상징적인')],
    ants: [('literal', '문자 그대로의'), ('actual', '실제의')],
    ex: 'The dove is symbolic of peace in many cultures.',
    exampleKo: '비둘기는 많은 문화에서 평화를 상징한다.',
  ),
  _g(
    'characteristic',
    '특징적인, 전형적인',
    priority: 1,
    structureKo: 'character(특징) + -istic(~적인) = 특징적인',
    parts: [
      {'form': 'character', 'role': 'root', 'meaning_ko': '특징, 성격'},
      {'form': 'istic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('typical', '전형적인'), ('distinctive', '독특한')],
    ants: [('uncharacteristic', '전형적이지 않은'), ('atypical', '비전형적인')],
    ex: 'Curiosity is characteristic of a good scientist.',
    exampleKo: '호기심은 좋은 과학자의 특징이다.',
  ),
  _g(
    'photographic',
    '사진의, 사진 같은',
    priority: 1,
    structureKo: 'photograph(사진) + -ic(~의) = 사진의',
    parts: [
      {'form': 'photograph', 'role': 'root', 'meaning_ko': '사진'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('pictorial', '그림 같은'), ('visual', '시각적인')],
    ants: [('blurry', '흐릿한'), ('indistinct', '불분명한')],
    ex: 'She has a photographic memory for historical dates.',
    exampleKo: '그녀는 역사 날짜를 사진처럼 기억하는 기억력이 있다.',
  ),
  _g(
    'exotic',
    '이국적인, 특이한',
    priority: 1,
    structureKo: 'exot(외국) + -ic(~적인) = 이국적인',
    parts: [
      {'form': 'exot', 'role': 'root', 'meaning_ko': '외국, 밖'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('foreign', '외국의'), ('unusual', '특이한')],
    ants: [('familiar', '익숙한'), ('common', '흔한')],
    ex: 'The cafeteria served exotic fruit from Southeast Asia.',
    exampleKo: '급식실에서 동남아시아의 이국적인 과일을 제공했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'classic': _ClozeCfg(
    blank: 'classic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'classic'},
  ),
  'magic': _ClozeCfg(
    blank: 'magic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'magic'},
  ),
  'electric': _ClozeCfg(
    blank: 'electric',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'electric'},
  ),
  'specific': _ClozeCfg(
    blank: 'specific',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'specific'},
  ),
  'basic': _ClozeCfg(
    blank: 'basic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'basic'},
  ),
  'plastic': _ClozeCfg(
    blank: 'plastic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'plastic'},
  ),
  'historic': _ClozeCfg(
    blank: 'historic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'historic'},
  ),
  'academic': _ClozeCfg(
    blank: 'academic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'academic'},
  ),
  'dramatic': _ClozeCfg(
    blank: 'dramatic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dramatic'},
  ),
  'economic': _ClozeCfg(
    blank: 'economic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'economic'},
  ),
  'romantic': _ClozeCfg(
    blank: 'romantic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'romantic'},
  ),
  'athletic': _ClozeCfg(
    blank: 'athletic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'athletic'},
  ),
  'terrific': _ClozeCfg(
    blank: 'terrific',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'terrific'},
  ),
  'domestic': _ClozeCfg(
    blank: 'domestic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'domestic'},
  ),
  'symbolic': _ClozeCfg(
    blank: 'symbolic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'symbolic'},
  ),
  'characteristic': _ClozeCfg(
    blank: 'characteristic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'characteristic'},
  ),
  'photographic': _ClozeCfg(
    blank: 'photographic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'photographic'},
  ),
  'exotic': _ClozeCfg(
    blank: 'exotic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'exotic'},
  ),
};