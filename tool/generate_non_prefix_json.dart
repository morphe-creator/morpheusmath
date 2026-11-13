// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 non- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 non- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'non-',
      'meaning_ko': '아닌, 없는 / 부정',
      'note_ko':
          "non-는 'not / without'의 뜻으로, "
          'fiction→nonfiction(허구가 아닌), stop→nonstop(멈추지 않는), sense→nonsense(말이 안 되는)처럼 '
          '뒤에 오는 말을 부정하거나 그 반대를 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_non',
        'grade': 'middle',
        'name_ko': 'non- 접두어',
        'name_en': 'Prefix non-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_non_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} non- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {'nonfiction', 'nonsense', 'nonconformist', 'nonstarter', 'nonmetal'};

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
    'nonfiction',
    '논픽션, 사실에 기반한 글',
    structureKo: 'non(아닌) + fiction(허구) = 허구가 아닌 = 논픽션',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'fiction', 'role': 'root', 'meaning_ko': '허구, 소설'},
    ],
    syns: [('fact-based writing', '사실 기반 글'), ('true story', '실화')],
    ants: [('fiction', '소설'), ('novel', '허구 소설')],
    ex: 'The library has a large nonfiction section on science.',
    exampleKo: '도서관에는 과학 논픽션 구역이 크다.',
  ),
  _g(
    'nonstop',
    '쉬지 않는, 직항의',
    structureKo: 'non(없는) + stop(멈춤) = 멈춤이 없는 = 쉬지 않는',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '없는'},
      {'form': 'stop', 'role': 'root', 'meaning_ko': '멈추다'},
    ],
    syns: [('continuous', '연속적인'), ('direct', '직항의'), ('unbroken', '끊김 없는')],
    ants: [('interrupted', '중단된'), ('stopover', '경유')],
    ex: 'We took a nonstop flight to Jeju Island.',
    exampleKo: '우리는 제주도로 가는 직항 비행기를 탔다.',
  ),
  _g(
    'nonsense',
    '터무니없는 말, 헛소리',
    structureKo: 'non(없는) + sense(의미) = 의미가 없는 = 헛소리',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '없는'},
      {'form': 'sense', 'role': 'root', 'meaning_ko': '의미, 감각'},
    ],
    syns: [('rubbish', '헛소리'), ('foolish talk', '어리석은 말'), ('absurdity', '터무니없음')],
    ants: [('sense', '의미'), ('truth', '진실'), ('wisdom', '지혜')],
    ex: 'Ignore nonsense rumors on social media.',
    exampleKo: '소셜 미디어의 터무니없는 소문은 무시하세요.',
  ),
  _g(
    'nonviolent',
    '비폭력적인',
    structureKo: 'non(아닌) + violent(폭력적인) = 폭력이 아닌 = 비폭력적인',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'violent', 'role': 'root', 'meaning_ko': '폭력적인'},
    ],
    syns: [('peaceful', '평화로운'), ('gentle', '온화한')],
    ants: [('violent', '폭력적인'), ('aggressive', '공격적인')],
    ex: 'They held a nonviolent protest in the city square.',
    exampleKo: '그들은 도시 광장에서 비폭력 시위를 열었다.',
  ),
  _g(
    'nonprofit',
    '비영리의',
    structureKo: 'non(아닌) + profit(이익) = 이익이 아닌 = 비영리의',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'profit', 'role': 'root', 'meaning_ko': '이익'},
    ],
    syns: [('not-for-profit', '비영리'), ('charitable', '자선의')],
    ants: [('for-profit', '영리의'), ('commercial', '상업적인')],
    ex: 'She volunteers at a nonprofit animal shelter.',
    exampleKo: '그녀는 비영리 동물 보호소에서 봉사한다.',
  ),
  _g(
    'nonfat',
    '무지방의',
    structureKo: 'non(없는) + fat(지방) = 지방이 없는 = 무지방의',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '없는'},
      {'form': 'fat', 'role': 'root', 'meaning_ko': '지방'},
    ],
    syns: [('fat-free', '무지방'), ('skim', '저지방')],
    ants: [('full-fat', '지방 있는'), ('fatty', '기름진')],
    ex: 'He ordered nonfat milk with his breakfast.',
    exampleKo: '그는 아침 식사에 무지방 우유를 주문했다.',
  ),
  _g(
    'nonverbal',
    '비언어의, 말이 아닌',
    structureKo: 'non(아닌) + verbal(말의) = 말이 아닌 = 비언어의',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'verbal', 'role': 'root', 'meaning_ko': '말의'},
    ],
    syns: [('unspoken', '말하지 않은'), ('body-language', '몸짓 언어')],
    ants: [('verbal', '언어의'), ('spoken', '말로 한')],
    ex: 'A smile is a common form of nonverbal communication.',
    exampleKo: '미소는 흔한 비언어적 의사소통 형태이다.',
  ),
  _g(
    'nontoxic',
    '무독성의, 해가 없는',
    structureKo: 'non(아닌) + toxic(독성의) = 독이 아닌 = 무독성의',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'toxic', 'role': 'root', 'meaning_ko': '독성의'},
    ],
    syns: [('harmless', '해가 없는'), ('safe', '안전한')],
    ants: [('toxic', '독성의'), ('poisonous', '유독한')],
    ex: 'Use nontoxic paint for the classroom mural.',
    exampleKo: '교실 벽화에는 무독성 페인트를 사용하세요.',
  ),
  _g(
    'nonrenewable',
    '재생 불가능한',
    structureKo: 'non(아닌) + renewable(재생 가능한) = 재생되지 않는',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'renewable', 'role': 'root', 'meaning_ko': '재생 가능한'},
    ],
    syns: [('finite', '한정된'), ('exhaustible', '고갈 가능한')],
    ants: [('renewable', '재생 가능한'), ('sustainable', '지속 가능한')],
    ex: 'Coal is a nonrenewable energy source.',
    exampleKo: '석탄은 재생 불가능한 에너지원이다.',
  ),
  _g(
    'nonessential',
    '필수가 아닌',
    structureKo: 'non(아닌) + essential(필수의) = 필수가 아닌',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'essential', 'role': 'root', 'meaning_ko': '필수의'},
    ],
    syns: [('optional', '선택의'), ('unnecessary', '불필요한')],
    ants: [('essential', '필수의'), ('necessary', '필요한'), ('vital', '핵심적인')],
    ex: 'Pack light and leave nonessential items at home.',
    exampleKo: '가볍게 짐 싸고 필수가 아닌 물건은 집에 두세요.',
  ),
  _g(
    'nonexistent',
    '존재하지 않는',
    structureKo: 'non(아닌) + existent(존재하는) = 존재하지 않는',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'existent', 'role': 'root', 'meaning_ko': '존재하는'},
    ],
    syns: [('imaginary', '상상의'), ('missing', '없는'), ('absent', '부재한')],
    ants: [('existent', '존재하는'), ('real', '실재하는'), ('present', '있는')],
    ex: 'The shortcut on the map turned out to be nonexistent.',
    exampleKo: '지도에 있는 지름길은 존재하지 않는 것으로 밝혀졌다.',
  ),
  _g(
    'nonflammable',
    '불에 타지 않는, 불연성의',
    structureKo: 'non(아닌) + flammable(불타는) = 불타지 않는 = 불연성의',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'flammable', 'role': 'root', 'meaning_ko': '불타는'},
    ],
    syns: [('fireproof', '방화의'), ('noncombustible', '불연성의')],
    ants: [('flammable', '가연성의'), ('combustible', '연소성의')],
    ex: 'Store chemicals in nonflammable containers.',
    exampleKo: '화학물질은 불연성 용기에 보관하세요.',
  ),
  _g(
    'nonhuman',
    '인간이 아닌',
    structureKo: 'non(아닌) + human(인간) = 인간이 아닌',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'human', 'role': 'root', 'meaning_ko': '인간'},
    ],
    syns: [('animal', '동물의'), ('creature', '생물의')],
    ants: [('human', '인간의'), ('humanoid', '인간형의')],
    ex: 'The robot showed nonhuman precision in the task.',
    exampleKo: '그 로봇은 작업에서 인간이 아닌 정밀함을 보였다.',
  ),
  _g(
    'nonnative',
    '비원어민의, 토착이 아닌',
    structureKo: 'non(아닌) + native(토착의) = 원주민·원어가 아닌',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'native', 'role': 'root', 'meaning_ko': '토착의, 원어민의'},
    ],
    syns: [('foreign', '외국의'), ('introduced', '들여온')],
    ants: [('native', '토착의'), ('indigenous', '원주민의')],
    ex: 'Nonnative plants can upset local ecosystems.',
    exampleKo: '비토착 식물은 지역 생태계를 흐트러뜨릴 수 있다.',
  ),
  _g(
    'nonaligned',
    '불가담의, 중립의',
    structureKo: 'non(아닌) + aligned(뜻을 맞춘) = 편을 들지 않은 = 불가담의',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'aligned', 'role': 'root', 'meaning_ko': '뜻을 맞춘, 동맹한'},
    ],
    syns: [('neutral', '중립의'), ('unaffiliated', '소속 없는')],
    ants: [('aligned', '동맹한'), ('allied', '동맹의')],
    ex: 'Several nations remained nonaligned during the conflict.',
    exampleKo: '여러 나라가 분쟁 동안 불가담을 유지했다.',
  ),
  _g(
    'nonmetal',
    '비금속',
    structureKo: 'non(아닌) + metal(금속) = 금속이 아닌 = 비금속',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'metal', 'role': 'root', 'meaning_ko': '금속'},
    ],
    syns: [('insulator', '절연체'), ('nonmetallic element', '비금속 원소')],
    ants: [('metal', '금속'), ('conductor', '도체')],
    ex: 'Sulfur is a common nonmetal on the periodic table.',
    exampleKo: '황은 주기율표에서 흔한 비금속이다.',
  ),
  _g(
    'nonconformist',
    '비순응주의자, 독자적인 사람',
    structureKo: 'non(아닌) + conform(따르다) + ist = 따르지 않는 사람',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'conform', 'role': 'root', 'meaning_ko': '따르다'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('rebel', '반항아'), ('individualist', '개인주의자'), ('maverick', '독불장군')],
    ants: [('conformist', '순응주의자'), ('follower', '추종자')],
    ex: 'The artist was known as a cheerful nonconformist.',
    exampleKo: '그 예술가는 명랑한 비순응주의자로 알려져 있었다.',
  ),
  _g(
    'nonstarter',
    '출발 불가, 처음부터 안 되는 것',
    structureKo: 'non(아닌) + starter(시작) = 시작이 안 되는 = 실패 요인',
    parts: [
      {'form': 'non', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'starter', 'role': 'root', 'meaning_ko': '시작, 출발'},
    ],
    syns: [('dead end', '막다른 길'), ('no hope', '가망 없음'), ('failure', '실패')],
    ants: [('good idea', '좋은 생각'), ('starter', '출발점')],
    ex: 'A plan without a budget is a nonstarter.',
    exampleKo: '예산이 없는 계획은 처음부터 안 되는 것이다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'nonfiction': _ClozeCfg(
    blank: 'nonfiction',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonfiction'},
  ),
  'nonstop': _ClozeCfg(
    blank: 'nonstop',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'nonstop'},
  ),
  'nonsense': _ClozeCfg(
    blank: 'nonsense',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'nonsense'},
  ),
  'nonviolent': _ClozeCfg(
    blank: 'nonviolent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'nonviolent'},
  ),
  'nonprofit': _ClozeCfg(
    blank: 'nonprofit',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonprofit'},
  ),
  'nonfat': _ClozeCfg(
    blank: 'nonfat',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonfat'},
  ),
  'nonverbal': _ClozeCfg(
    blank: 'nonverbal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonverbal'},
  ),
  'nontoxic': _ClozeCfg(
    blank: 'nontoxic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'nontoxic'},
  ),
  'nonrenewable': _ClozeCfg(
    blank: 'nonrenewable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonrenewable'},
  ),
  'nonessential': _ClozeCfg(
    blank: 'nonessential',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'nonessential'},
  ),
  'nonexistent': _ClozeCfg(
    blank: 'nonexistent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonexistent'},
  ),
  'nonflammable': _ClozeCfg(
    blank: 'nonflammable',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'nonflammable'},
  ),
  'nonhuman': _ClozeCfg(
    blank: 'nonhuman',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonhuman'},
  ),
  'nonnative': _ClozeCfg(
    blank: 'Nonnative',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'nonnative'},
  ),
  'nonaligned': _ClozeCfg(
    blank: 'nonaligned',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'nonaligned'},
  ),
  'nonmetal': _ClozeCfg(
    blank: 'nonmetal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonmetal'},
  ),
  'nonconformist': _ClozeCfg(
    blank: 'nonconformist',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonconformist'},
  ),
  'nonstarter': _ClozeCfg(
    blank: 'nonstarter',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nonstarter'},
  ),
};