// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ful 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -ful 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ful',
      'meaning_ko': '~이 가득한, ~이 많은',
      'note_ko':
          "-ful은 '~이 가득하다(full of)'는 뜻의 형용사 접미어입니다. "
          'care→careful(조심이 가득한), beauty→beautiful(아름다움이 가득한), '
          'help→helpful(도움이 가득한)처럼 명사·동사 어근 뒤에 붙습니다. '
          '같은 어근에 -less를 붙이면 반대 뜻이 되는 경우가 많습니다(careful↔careless).',
    },
    'themes': [
      {
        'id': 'middle_suffix_ful',
        'grade': 'middle',
        'name_ko': '-ful 접미어',
        'name_en': 'Suffix -ful',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'adjective',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ful_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ful suffix groups to $path');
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
    'beautiful',
    '아름다운',
    priority: 3,
    structureKo: 'beaut(아름다움) + -ful(~이 가득한) = 아름다움이 가득한',
    parts: [
      {'form': 'beaut', 'role': 'root', 'meaning_ko': '아름다움'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('pretty', '예쁜'), ('lovely', '사랑스러운')],
    ants: [('ugly', '못생긴'), ('plain', '평범한')],
    ex: 'The beautiful night view of Seoul fascinated the tourists.',
    exampleKo: '서울의 아름다운 야경이 관광객들을 매료시켰다.',
  ),
  _g(
    'careful',
    '조심스러운, 신중한',
    priority: 3,
    structureKo: 'care(조심) + -ful(~이 가득한) = 조심이 가득한',
    parts: [
      {'form': 'care', 'role': 'root', 'meaning_ko': '조심, 돌봄'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('cautious', '신중한'), ('attentive', '주의 깊은')],
    ants: [('careless', '부주의한'), ('reckless', '무모한')],
    ex: 'Be careful when you cross the busy street.',
    exampleKo: '붐비는 길을 건널 때 조심하세요.',
  ),
  _g(
    'helpful',
    '도움이 되는, 유용한',
    priority: 3,
    structureKo: 'help(도움) + -ful(~이 가득한) = 도움이 가득한',
    parts: [
      {'form': 'help', 'role': 'root', 'meaning_ko': '도움, 돕다'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('useful', '유용한'), ('supportive', '도움이 되는')],
    ants: [('helpless', '무력한'), ('unhelpful', '도움이 안 되는')],
    ex: 'The librarian gave us helpful advice on research.',
    exampleKo: '사서는 연구에 도움이 되는 조언을 해 주었다.',
  ),
  _g(
    'wonderful',
    '훌륭한, 멋진',
    priority: 3,
    structureKo: 'wonder(경이) + -ful(~이 가득한) = 경이로움이 가득한',
    parts: [
      {'form': 'wonder', 'role': 'root', 'meaning_ko': '경이, 놀라움'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('marvelous', '기막힌'), ('fantastic', '환상적인')],
    ants: [('terrible', '끔찍한'), ('awful', '지독한')],
    ex: 'We had a wonderful time at the school festival.',
    exampleKo: '우리는 학교 축제에서 멋진 시간을 보냈다.',
  ),
  _g(
    'painful',
    '아픈, 고통스러운',
    priority: 3,
    structureKo: 'pain(고통) + -ful(~이 가득한) = 고통이 가득한',
    parts: [
      {'form': 'pain', 'role': 'root', 'meaning_ko': '고통, 아픔'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('sore', '아픈'), ('hurtful', '상처 주는')],
    ants: [('painless', '아프지 않은'), ('pleasant', '유쾌한')],
    ex: 'The painful cut on his knee needed a bandage.',
    exampleKo: '무릎의 아픈 상처에는 붕대가 필요했다.',
  ),
  _g(
    'colorful',
    '다채로운, 색이 풍부한',
    priority: 3,
    structureKo: 'color(색) + -ful(~이 가득한) = 색이 가득한',
    parts: [
      {'form': 'color', 'role': 'root', 'meaning_ko': '색'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('vivid', '선명한'), ('bright', '밝은')],
    ants: [('colorless', '무색의'), ('dull', '칙칙한')],
    ex: 'Colorful balloons decorated the gym for the party.',
    exampleKo: '다채로운 풍선이 파티를 위해 체육관을 장식했다.',
  ),
  _g(
    'meaningful',
    '의미 있는, 뜻 깊은',
    priority: 2,
    structureKo: 'meaning(의미) + -ful(~이 가득한) = 의미가 가득한',
    parts: [
      {'form': 'meaning', 'role': 'root', 'meaning_ko': '의미'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('significant', '중요한'), ('purposeful', '목적 있는')],
    ants: [('meaningless', '무의미한'), ('empty', '공허한')],
    ex: 'Volunteering can be a meaningful way to spend summer.',
    exampleKo: '봉사 활동은 여름을 보내는 의미 있는 방법이 될 수 있다.',
  ),
  _g(
    'peaceful',
    '평화로운, 고요한',
    priority: 2,
    structureKo: 'peace(평화) + -ful(~이 가득한) = 평화가 가득한',
    parts: [
      {'form': 'peace', 'role': 'root', 'meaning_ko': '평화'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('calm', '차분한'), ('quiet', '조용한')],
    ants: [('noisy', '시끄러운'), ('violent', '폭력적인')],
    ex: 'We walked through the peaceful park after school.',
    exampleKo: '우리는 방과 후 평화로운 공원을 걸었다.',
  ),
  _g(
    'powerful',
    '강력한, 힘센',
    priority: 2,
    structureKo: 'power(힘) + -ful(~이 가득한) = 힘이 가득한',
    parts: [
      {'form': 'power', 'role': 'root', 'meaning_ko': '힘, 권력'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('strong', '강한'), ('mighty', '위대한')],
    ants: [('weak', '약한'), ('powerless', '무력한')],
    ex: 'The powerful storm knocked down several trees.',
    exampleKo: '강력한 폭풍이 여러 나무를 쓰러뜨렸다.',
  ),
  _g(
    'thoughtful',
    '사려 깊은, 배려하는',
    priority: 2,
    structureKo: 'thought(생각) + -ful(~이 가득한) = 생각이 가득한',
    parts: [
      {'form': 'thought', 'role': 'root', 'meaning_ko': '생각'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('considerate', '배려하는'), ('kind', '친절한')],
    ants: [('thoughtless', '생각 없는'), ('rude', '무례한')],
    ex: 'She wrote a thoughtful thank-you note to her teacher.',
    exampleKo: '그녀는 선생님께 사려 깊은 감사 편지를 썼다.',
  ),
  _g(
    'grateful',
    '감사하는, 고마워하는',
    priority: 2,
    structureKo: 'grate(감사) + -ful(~이 가득한) = 감사가 가득한',
    parts: [
      {'form': 'grate', 'role': 'root', 'meaning_ko': '감사하다'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('thankful', '고마운'), ('appreciative', '감사하는')],
    ants: [('ungrateful', '배은망덕한'), ('unthankful', '고마워하지 않는')],
    ex: 'I am grateful for my friends\' support during exams.',
    exampleKo: '나는 시험 기간 동안 친구들의 도움에 감사한다.',
  ),
  _g(
    'skillful',
    '솜씨 좋은, 능숙한',
    priority: 2,
    structureKo: 'skill(기술) + -ful(~이 가득한) = 기술이 가득한',
    parts: [
      {'form': 'skill', 'role': 'root', 'meaning_ko': '기술, 솜씨'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('adept', '능숙한'), ('talented', '재능 있는')],
    ants: [('clumsy', '서투른'), ('unskilled', '미숙한')],
    ex: 'The skillful chef cut the vegetables in seconds.',
    exampleKo: '솜씨 좋은 요리사가 몇 초 만에 채소를 썰었다.',
  ),
  _g(
    'merciful',
    '자비로운, 관대한',
    priority: 1,
    structureKo: 'mercy(자비) + -ful(~이 가득한) = 자비가 가득한',
    parts: [
      {'form': 'mercy', 'role': 'root', 'meaning_ko': '자비'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('compassionate', '자비로운'), ('lenient', '관대한')],
    ants: [('cruel', '잔인한'), ('harsh', '가혹한')],
    ex: 'The judge was merciful and gave a lighter sentence.',
    exampleKo: '판사는 자비로워서 더 가벼운 형을 선고했다.',
  ),
  _g(
    'pitiful',
    '불쌍한, 가엾은',
    priority: 1,
    structureKo: 'pity(동정) + -ful(~이 가득한) = 동정이 가득한',
    parts: [
      {'form': 'pity', 'role': 'root', 'meaning_ko': '동정, 불쌍함'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('pathetic', '불쌍한'), ('sad', '슬픈')],
    ants: [('admirable', '존경할 만한'), ('impressive', '인상적인')],
    ex: 'The pitiful puppy waited alone in the rain.',
    exampleKo: '불쌍한 강아지가 비 오는 날 홀로 기다렸다.',
  ),
  _g(
    'plentiful',
    '풍부한, 많은',
    priority: 1,
    structureKo: 'plenty(풍부) + -ful(~이 가득한) = 풍부함이 가득한',
    parts: [
      {'form': 'plenty', 'role': 'root', 'meaning_ko': '풍부, 많음'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('abundant', '풍부한'), ('ample', '충분한')],
    ants: [('scarce', '부족한'), ('sparse', '드문')],
    ex: 'Fresh fruit was plentiful at the farmers market.',
    exampleKo: '농산물 시장에는 신선한 과일이 풍부했다.',
  ),
  _g(
    'fanciful',
    '공상적인, 기발한',
    priority: 1,
    structureKo: 'fancy(상상) + -ful(~이 가득한) = 상상이 가득한',
    parts: [
      {'form': 'fancy', 'role': 'root', 'meaning_ko': '상상, 공상'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('imaginative', '상상력 있는'), ('whimsical', '기발한')],
    ants: [('realistic', '현실적인'), ('plain', '단순한')],
    ex: 'The child drew a fanciful castle in the clouds.',
    exampleKo: '아이는 구름 위의 공상적인 성을 그렸다.',
  ),
  _g(
    'forgetful',
    '건망증 있는, 자주 잊는',
    priority: 1,
    structureKo: 'forget(잊다) + -ful(~이 가득한) = 잊음이 가득한',
    parts: [
      {'form': 'forget', 'role': 'root', 'meaning_ko': '잊다'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('absent-minded', '건망증 있는'), ('inattentive', '부주의한')],
    ants: [('mindful', '주의 깊은'), ('attentive', '기억 잘 하는')],
    ex: 'My forgetful brother left his lunch at home again.',
    exampleKo: '건망증 있는 남동생이 또 도시락을 집에 두고 왔다.',
  ),
  _g(
    'wrathful',
    '분노에 찬, 노여운',
    priority: 1,
    structureKo: 'wrath(분노) + -ful(~이 가득한) = 분노가 가득한',
    parts: [
      {'form': 'wrath', 'role': 'root', 'meaning_ko': '분노'},
      {'form': 'ful', 'role': 'suffix', 'meaning_ko': '~이 가득한'},
    ],
    syns: [('furious', '몹시 화난'), ('angry', '화난')],
    ants: [('calm', '차분한'), ('peaceful', '평화로운')],
    ex: 'The wrathful king shouted at the careless guard.',
    exampleKo: '분노에 찬 왕이 부주의한 경비병에게 소리쳤다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'beautiful': _ClozeCfg(
    blank: 'beautiful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'beautiful'},
  ),
  'careful': _ClozeCfg(
    blank: 'careful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'careful'},
  ),
  'helpful': _ClozeCfg(
    blank: 'helpful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'helpful'},
  ),
  'wonderful': _ClozeCfg(
    blank: 'wonderful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'wonderful'},
  ),
  'painful': _ClozeCfg(
    blank: 'painful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'painful'},
  ),
  'colorful': _ClozeCfg(
    blank: 'colorful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'colorful'},
  ),
  'meaningful': _ClozeCfg(
    blank: 'meaningful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'meaningful'},
  ),
  'peaceful': _ClozeCfg(
    blank: 'peaceful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'peaceful'},
  ),
  'powerful': _ClozeCfg(
    blank: 'powerful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'powerful'},
  ),
  'thoughtful': _ClozeCfg(
    blank: 'thoughtful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'thoughtful'},
  ),
  'grateful': _ClozeCfg(
    blank: 'grateful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'grateful'},
  ),
  'skillful': _ClozeCfg(
    blank: 'skillful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'skillful'},
  ),
  'merciful': _ClozeCfg(
    blank: 'merciful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'merciful'},
  ),
  'pitiful': _ClozeCfg(
    blank: 'pitiful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pitiful'},
  ),
  'plentiful': _ClozeCfg(
    blank: 'plentiful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'plentiful'},
  ),
  'fanciful': _ClozeCfg(
    blank: 'fanciful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'fanciful'},
  ),
  'forgetful': _ClozeCfg(
    blank: 'forgetful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'forgetful'},
  ),
  'wrathful': _ClozeCfg(
    blank: 'wrathful',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'wrathful'},
  ),
};