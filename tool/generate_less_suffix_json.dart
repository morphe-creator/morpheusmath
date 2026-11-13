// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -less 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -less 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-less',
      'meaning_ko': '~이 없는, ~이 결여된',
      'note_ko':
          "-less는 '~이 없다(without)'는 뜻의 형용사 접미어입니다. "
          'home→homeless(집 없는), harm→harmless(해가 없는), '
          'use→useless(쓸모 없는)처럼 명사·동사 어근 뒤에 붙습니다. '
          '-ful(가득한)과 짝을 이루어 반대 뜻이 되는 경우가 많습니다: '
          'careful(조심하는)↔careless(부주의한), helpful(도움이 되는)↔helpless(무력한).',
    },
    'themes': [
      {
        'id': 'middle_suffix_less',
        'grade': 'middle',
        'name_ko': '-less 접미어',
        'name_en': 'Suffix -less',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_less_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -less suffix groups to $path');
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
    'careless',
    '부주의한, 조심성 없는',
    priority: 3,
    structureKo: 'care(조심) + -less(~이 없는) = 조심이 없는',
    parts: [
      {'form': 'care', 'role': 'root', 'meaning_ko': '조심, 돌봄'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('negligent', '부주의한'), ('reckless', '무모한')],
    ants: [('careful', '조심하는'), ('cautious', '신중한')],
    ex: 'A careless mistake cost the team the game.',
    exampleKo: '부주의한 실수가 팀의 경기 패배를 초래했다.',
  ),
  _g(
    'homeless',
    '집 없는, 노숙하는',
    priority: 3,
    structureKo: 'home(집) + -less(~이 없는) = 집이 없는',
    parts: [
      {'form': 'home', 'role': 'root', 'meaning_ko': '집'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('unhoused', '주거 없는'), ('shelterless', '거처 없는')],
    ants: [('housed', '집 있는'), ('settled', '정착한')],
    ex: 'The charity helps homeless people find warm shelter.',
    exampleKo: '그 자선단체는 노숙인들이 따뜻한 쉼터를 찾도록 돕는다.',
  ),
  _g(
    'harmless',
    '해가 없는, 무해한',
    priority: 3,
    structureKo: 'harm(해) + -less(~이 없는) = 해가 없는',
    parts: [
      {'form': 'harm', 'role': 'root', 'meaning_ko': '해, 손해'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('safe', '안전한'), ('innocuous', '무해한')],
    ants: [('harmful', '해로운'), ('dangerous', '위험한')],
    ex: 'The spider in the corner is harmless, so do not worry.',
    exampleKo: '구석의 거미는 해가 없으니 걱정하지 마라.',
  ),
  _g(
    'endless',
    '끝없는, 무한한',
    priority: 3,
    structureKo: 'end(끝) + -less(~이 없는) = 끝이 없는',
    parts: [
      {'form': 'end', 'role': 'root', 'meaning_ko': '끝'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('infinite', '무한한'), ('never-ending', '끝나지 않는')],
    ants: [('finite', '한정된'), ('limited', '제한된')],
    ex: 'The students faced endless homework during exam week.',
    exampleKo: '학생들은 시험 주간에 끝없는 숙제에 직면했다.',
  ),
  _g(
    'useless',
    '쓸모없는, 소용없는',
    priority: 3,
    structureKo: 'use(쓰다) + -less(~이 없는) = 쓸모가 없는',
    parts: [
      {'form': 'use', 'role': 'root', 'meaning_ko': '쓰다, 사용'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('worthless', '쓸모없는'), ('pointless', '무의미한')],
    ants: [('useful', '유용한'), ('helpful', '도움이 되는')],
    ex: 'The broken pen was useless for the writing test.',
    exampleKo: '고장 난 펜은 쓰기 시험에 쓸모없었다.',
  ),
  _g(
    'toothless',
    '이빨 없는',
    priority: 3,
    structureKo: 'tooth(이) + -less(~이 없는) = 이빨이 없는',
    parts: [
      {'form': 'tooth', 'role': 'root', 'meaning_ko': '이'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('edentulous', '이빨 없는')],
    ants: [('toothy', '이빨 드러낸'), ('dentate', '이빨 있는')],
    ex: 'The old dog smiled with a toothless grin.',
    exampleKo: '늙은 개가 이빨 없는 미소로 웃었다.',
  ),
  _g(
    'fearless',
    '겁 없는, 대담한',
    priority: 2,
    structureKo: 'fear(두려움) + -less(~이 없는) = 두려움이 없는',
    parts: [
      {'form': 'fear', 'role': 'root', 'meaning_ko': '두려움, 겁'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('brave', '용감한'), ('bold', '대담한')],
    ants: [('fearful', '두려운'), ('timid', '소심한')],
    ex: 'The fearless firefighter ran into the burning building.',
    exampleKo: '겁 없는 소방관이 불타는 건물 안으로 달려 들어갔다.',
  ),
  _g(
    'hopeless',
    '희망 없는, 가망 없는',
    priority: 2,
    structureKo: 'hope(희망) + -less(~이 없는) = 희망이 없는',
    parts: [
      {'form': 'hope', 'role': 'root', 'meaning_ko': '희망'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('desperate', '절망적인'), ('despairing', '낙담한')],
    ants: [('hopeful', '희망적인'), ('optimistic', '낙관적인')],
    ex: 'The team felt hopeless after losing three games in a row.',
    exampleKo: '팀은 연속 세 경기를 진 뒤 희망이 없다고 느꼈다.',
  ),
  _g(
    'restless',
    '안절부절못하는, 불안한',
    priority: 2,
    structureKo: 'rest(쉼) + -less(~이 없는) = 쉼이 없는',
    parts: [
      {'form': 'rest', 'role': 'root', 'meaning_ko': '쉼, 휴식'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('uneasy', '불안한'), ('fidgety', '안절부절한')],
    ants: [('calm', '차분한'), ('peaceful', '평온한')],
    ex: 'The restless child could not sit still during the movie.',
    exampleKo: '안절부절못하는 아이는 영화 내내 가만히 앉아 있지 못했다.',
  ),
  _g(
    'meaningless',
    '의미 없는, 무가치한',
    priority: 2,
    structureKo: 'meaning(의미) + -less(~이 없는) = 의미가 없는',
    parts: [
      {'form': 'meaning', 'role': 'root', 'meaning_ko': '의미'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('pointless', '무의미한'), ('empty', '공허한')],
    ants: [('meaningful', '의미 있는'), ('significant', '중요한')],
    ex: 'Copying answers makes the test feel meaningless.',
    exampleKo: '답을 베끼면 시험이 의미 없게 느껴진다.',
  ),
  _g(
    'helpless',
    '무력한, 도울 수 없는',
    priority: 2,
    structureKo: 'help(도움) + -less(~이 없는) = 도움이 없는',
    parts: [
      {'form': 'help', 'role': 'root', 'meaning_ko': '도움, 돕다'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('powerless', '무력한'), ('defenseless', '무방비한')],
    ants: [('helpful', '도움이 되는'), ('capable', '능력 있는')],
    ex: 'The kitten looked helpless in the cold rain.',
    exampleKo: '새끼 고양이는 차가운 비 속에서 무력해 보였다.',
  ),
  _g(
    'breathless',
    '숨이 찬, 숨 막히는',
    priority: 2,
    structureKo: 'breath(숨) + -less(~이 없는) = 숨이 거의 없는',
    parts: [
      {'form': 'breath', 'role': 'root', 'meaning_ko': '숨, 호흡'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('panting', '헐떡이는'), ('gasping', '숨 가쁜')],
    ants: [('calm', '차분한'), ('relaxed', '편안한')],
    ex: 'We were breathless after running up the steep hill.',
    exampleKo: '우리는 가파른 언덕을 뛰어 올라 숨이 찼다.',
  ),
  _g(
    'reckless',
    '무모한, 난폭한',
    priority: 1,
    structureKo: 'reck(조심) + -less(~이 없는) = 조심이 없는',
    parts: [
      {'form': 'reck', 'role': 'root', 'meaning_ko': '조심, 돌봄'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('rash', '성급한'), ('careless', '부주의한')],
    ants: [('cautious', '신중한'), ('careful', '조심하는')],
    ex: 'Reckless driving on icy roads is very dangerous.',
    exampleKo: '얼음길에서 무모하게 운전하는 것은 매우 위험하다.',
  ),
  _g(
    'fruitless',
    '열매 없는, 소용없는',
    priority: 1,
    structureKo: 'fruit(열매) + -less(~이 없는) = 열매가 없는',
    parts: [
      {'form': 'fruit', 'role': 'root', 'meaning_ko': '열매, 성과'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('futile', '헛된'), ('unproductive', '성과 없는')],
    ants: [('fruitful', '결실 있는'), ('productive', '생산적인')],
    ex: 'Their fruitless search ended when a friend found the keys.',
    exampleKo: '친구가 열쇠를 찾아 주자 소용없던 수색이 끝났다.',
  ),
  _g(
    'tireless',
    '지치지 않는, 끊임없는',
    priority: 1,
    structureKo: 'tire(지치다) + -less(~이 없는) = 지침이 없는',
    parts: [
      {'form': 'tire', 'role': 'root', 'meaning_ko': '지치다'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('energetic', '활기찬'), ('untiring', '지치지 않는')],
    ants: [('lazy', '게으른'), ('exhausted', '지친')],
    ex: 'The tireless coach practiced with the team every evening.',
    exampleKo: '지치지 않는 코치는 매일 저녁 팀과 연습했다.',
  ),
  _g(
    'priceless',
    '값을 매길 수 없는, 귀중한',
    priority: 1,
    structureKo: 'price(값) + -less(~이 없는) = 값을 매길 수 없는',
    parts: [
      {'form': 'price', 'role': 'root', 'meaning_ko': '값, 가격'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('invaluable', '귀중한'), ('precious', '소중한')],
    ants: [('worthless', '쓸모없는'), ('cheap', '값싼')],
    ex: 'The old photo album is priceless to our family.',
    exampleKo: '오래된 사진 앨범은 우리 가족에게 값을 매길 수 없다.',
  ),
  _g(
    'penniless',
    '한 푼 없는, 무일톤의',
    priority: 1,
    structureKo: 'penny(동전) + -less(~이 없는) = 돈이 없는',
    parts: [
      {'form': 'penny', 'role': 'root', 'meaning_ko': '동전, 돈'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('broke', '무일톤의'), ('poor', '가난한')],
    ants: [('wealthy', '부유한'), ('rich', '부자인')],
    ex: 'After losing his wallet, he was completely penniless.',
    exampleKo: '지갑을 잃은 뒤 그는 완전히 한 푼 없었다.',
  ),
  _g(
    'motionless',
    '움직이지 않는, 정지한',
    priority: 1,
    structureKo: 'motion(움직임) + -less(~이 없는) = 움직임이 없는',
    parts: [
      {'form': 'motion', 'role': 'root', 'meaning_ko': '움직임'},
      {'form': 'less', 'role': 'suffix', 'meaning_ko': '~이 없는'},
    ],
    syns: [('still', '가만히 있는'), ('stationary', '정지한')],
    ants: [('moving', '움직이는'), ('active', '활동적인')],
    ex: 'The deer stood motionless when it heard our footsteps.',
    exampleKo: '사슴은 우리 발소리를 듣고 움직이지 않고 서 있었다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'careless': _ClozeCfg(
    blank: 'careless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'careless'},
  ),
  'homeless': _ClozeCfg(
    blank: 'homeless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'homeless'},
  ),
  'harmless': _ClozeCfg(
    blank: 'harmless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'harmless'},
  ),
  'endless': _ClozeCfg(
    blank: 'endless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'endless'},
  ),
  'useless': _ClozeCfg(
    blank: 'useless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'useless'},
  ),
  'toothless': _ClozeCfg(
    blank: 'toothless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'toothless'},
  ),
  'fearless': _ClozeCfg(
    blank: 'fearless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fearless'},
  ),
  'hopeless': _ClozeCfg(
    blank: 'hopeless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hopeless'},
  ),
  'restless': _ClozeCfg(
    blank: 'restless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'restless'},
  ),
  'meaningless': _ClozeCfg(
    blank: 'meaningless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'meaningless'},
  ),
  'helpless': _ClozeCfg(
    blank: 'helpless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'helpless'},
  ),
  'breathless': _ClozeCfg(
    blank: 'breathless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'breathless'},
  ),
  'reckless': _ClozeCfg(
    blank: 'reckless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'reckless'},
  ),
  'fruitless': _ClozeCfg(
    blank: 'fruitless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'fruitless'},
  ),
  'tireless': _ClozeCfg(
    blank: 'tireless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'tireless'},
  ),
  'priceless': _ClozeCfg(
    blank: 'priceless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'priceless'},
  ),
  'penniless': _ClozeCfg(
    blank: 'penniless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'penniless'},
  ),
  'motionless': _ClozeCfg(
    blank: 'motionless',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'motionless'},
  ),
};