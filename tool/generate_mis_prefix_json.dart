// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 mis- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 mis- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'mis-',
      'meaning_ko': '잘못, 틀리게, 나쁘게',
      'note_ko':
          "mis-는 'wrongly / badly'의 뜻으로, "
          '행동·판단·사용이 잘못되었음을 나타냅니다. '
          'spell→misspell, understand→misunderstand처럼 쓰입니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_mis',
        'grade': 'middle',
        'name_ko': 'mis- 접두어',
        'name_en': 'Prefix mis-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_mis_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} mis- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'misunderstand',
  'misbehave',
  'mislead',
  'misplace',
  'misspell',
  'misjudge',
  'misinform',
  'misread',
  'mishear',
  'misuse',
  'mistrust',
  'misguide',
  'miscount',
};

const _nouns = {
  'mistake',
  'misfortune',
  'mischief',
  'misprint',
  'misstep',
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
    'mistake',
    '실수, 잘못',
    structureKo: 'mis(잘못) + take(잡다, 받다) = 잘못 잡음 = 실수',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'take', 'role': 'root', 'meaning_ko': '잡다, 받다'},
    ],
    syns: [('error', '오류'), ('fault', '잘못'), ('slip', '실수')],
    ants: [('success', '성공'), ('accuracy', '정확함'), ('correctness', '옳음')],
    ex: 'Everyone makes a mistake from time to time.',
    exampleKo: '누구나 때때로 실수를 한다.',
  ),
  _g(
    'misunderstand',
    '오해하다',
    structureKo: 'mis(잘못) + understand(이해하다) = 잘못 이해하다 = 오해하다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'understand', 'role': 'root', 'meaning_ko': '이해하다'},
    ],
    syns: [('misinterpret', '잘못 해석하다'), ('confuse', '혼동하다')],
    ants: [('understand', '이해하다'), ('grasp', '파악하다'), ('comprehend', '이해하다')],
    ex: 'I misunderstood the homework instructions.',
    exampleKo: '나는 숙제 지시 사항을 오해했다.',
  ),
  _g(
    'misbehave',
    '버르장머리 없이 행동하다',
    structureKo: 'mis(잘못) + behave(행동하다) = 잘못 행동하다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'behave', 'role': 'root', 'meaning_ko': '행동하다'},
    ],
    syns: [('act up', '말썽을 부리다'), ('cause trouble', '문제를 일으키다')],
    ants: [('behave', '행동하다'), ('obey', '복종하다'), ('cooperate', '협력하다')],
    ex: 'The children misbehaved during the long assembly.',
    exampleKo: '아이들은 긴 집회 시간 동안 버르장머리 없이 행동했다.',
  ),
  _g(
    'mislead',
    '잘못 인도하다, 속이다',
    structureKo: 'mis(잘못) + lead(이끌다) = 잘못 이끌다 = 속이다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'lead', 'role': 'root', 'meaning_ko': '이끌다'},
    ],
    syns: [('deceive', '속이다'), ('trick', '속이다'), ('fool', '바보로 만들다')],
    ants: [('guide', '안내하다'), ('inform', '알리다'), ('clarify', '분명히 하다')],
    ex: 'The false headline misled many readers online.',
    exampleKo: '그 거짓 헤드라인은 온라인에서 많은 독자들을 속였다.',
  ),
  _g(
    'misplace',
    '잘못 두다, 잃어버리다',
    structureKo: 'mis(잘못) + place(놓다) = 잘못 놓다 = 잃어버리다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'place', 'role': 'root', 'meaning_ko': '놓다, 자리'},
    ],
    syns: [('lose', '잃다'), ('mislay', '잘못 두다')],
    ants: [('find', '찾다'), ('keep', '보관하다'), ('organize', '정리하다')],
    ex: 'I misplaced my student ID card yesterday.',
    exampleKo: '나는 어제 학생증을 어디에 뒀는지 잊어버렸다.',
  ),
  _g(
    'misspell',
    '철자를 틀리다',
    structureKo: 'mis(잘못) + spell(철자를 쓰다) = 철자를 틀리다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'spell', 'role': 'root', 'meaning_ko': '철자를 쓰다'},
    ],
    syns: [('spell wrong', '철자를 틀리다'), ('err', '실수하다')],
    ants: [('spell correctly', '올바르게 쓰다'), ('proofread', '교정하다')],
    ex: 'Please check the word so you do not misspell it.',
    exampleKo: '철자를 틀리지 않도록 그 단어를 확인하세요.',
  ),
  _g(
    'misjudge',
    '잘못 판단하다',
    structureKo: 'mis(잘못) + judge(판단하다) = 잘못 판단하다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'judge', 'role': 'root', 'meaning_ko': '판단하다'},
    ],
    syns: [('underestimate', '과소평가하다'), ('miscalculate', '잘못 계산하다')],
    ants: [('judge fairly', '공정히 판단하다'), ('assess', '평가하다')],
    ex: 'Do not misjudge a book by its cover.',
    exampleKo: '겉모습만 보고 책을 잘못 판단하지 마라.',
  ),
  _g(
    'misfortune',
    '불운, 불행',
    structureKo: 'mis(잘못) + fortune(운, 행운) = 행운이 없음 = 불운',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못, 나쁜'},
      {'form': 'fortune', 'role': 'root', 'meaning_ko': '운, 행운'},
    ],
    syns: [('bad luck', '불운'), ('trouble', '곤란'), ('hardship', '고난')],
    ants: [('fortune', '행운'), ('luck', '운'), ('blessing', '축복')],
    ex: 'He had the misfortune to lose his wallet on the bus.',
    exampleKo: '그는 버스에서 지갑을 잃는 불운을 겪었다.',
  ),
  _g(
    'mischief',
    '장난, 해롭게 굴기',
    structureKo: 'mis(나쁜) + chief(일, 결과) = 나쁜 일 = 장난, 해악',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '나쁜, 잘못된'},
      {'form': 'chief', 'role': 'root', 'meaning_ko': '일, 결과'},
    ],
    syns: [('trouble', '문제'), ('prank', '장난'), ('naughtiness', '말썽')],
    ants: [('good behavior', '바른 행동'), ('obedience', '순종')],
    ex: 'The puppy got into mischief while we were away.',
    exampleKo: '우리가 없는 사이 그 강아지는 장난을 쳤다.',
  ),
  _g(
    'misinform',
    '잘못된 정보를 주다',
    structureKo: 'mis(잘못) + inform(알리다) = 잘못 알리다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'inform', 'role': 'root', 'meaning_ko': '알리다'},
    ],
    syns: [('mislead', '속이다'), ('deceive', '속이다')],
    ants: [('inform', '알리다'), ('educate', '교육하다'), ('clarify', '분명히 하다')],
    ex: 'False rumors can misinform the public.',
    exampleKo: '거짓 소문은 대중에게 잘못된 정보를 줄 수 있다.',
  ),
  _g(
    'misread',
    '잘못 읽다',
    structureKo: 'mis(잘못) + read(읽다) = 잘못 읽다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'read', 'role': 'root', 'meaning_ko': '읽다'},
    ],
    syns: [('misinterpret', '잘못 해석하다'), ('skim wrongly', '잘못 훑어보다')],
    ants: [('read carefully', '주의 깊게 읽다'), ('comprehend', '이해하다')],
    ex: 'I misread the schedule and arrived too early.',
    exampleKo: '나는 일정을 잘못 읽고 너무 일찍 도착했다.',
  ),
  _g(
    'mishear',
    '잘못 듣다',
    structureKo: 'mis(잘못) + hear(듣다) = 잘못 듣다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'hear', 'role': 'root', 'meaning_ko': '듣다'},
    ],
    syns: [('hear wrong', '잘못 듣다'), ('misunderstand', '오해하다')],
    ants: [('hear clearly', '똑똑히 듣다'), ('listen', '경청하다')],
    ex: 'Sorry, I misheard your question in the noisy hallway.',
    exampleKo: '미안해요, 시끄러운 복도에서 질문을 잘못 들었어요.',
  ),
  _g(
    'misuse',
    '오용하다, 잘못 사용하다',
    structureKo: 'mis(잘못) + use(사용하다) = 잘못 사용하다 = 오용하다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'use', 'role': 'root', 'meaning_ko': '사용하다'},
    ],
    syns: [('abuse', '남용하다'), ('waste', '낭비하다')],
    ants: [('use properly', '올바르게 사용하다'), ('apply', '적용하다')],
    ex: 'Do not misuse school computers for games.',
    exampleKo: '학교 컴퓨터를 게임용으로 오용하지 마라.',
  ),
  _g(
    'mistrust',
    '불신하다, 의심하다',
    structureKo: 'mis(잘못) + trust(믿다) = 잘못 믿다 = 불신하다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못, 나쁘게'},
      {'form': 'trust', 'role': 'root', 'meaning_ko': '믿다, 신뢰'},
    ],
    syns: [('distrust', '불신하다'), ('doubt', '의심하다'), ('suspect', '의심하다')],
    ants: [('trust', '믿다'), ('believe', '믿다'), ('rely on', '의지하다')],
    ex: 'She began to mistrust the strange email message.',
    exampleKo: '그녀는 그 이상한 이메일을 불신하기 시작했다.',
  ),
  _g(
    'misprint',
    '인쇄 오류, 오자',
    structureKo: 'mis(잘못) + print(인쇄하다) = 잘못 인쇄함 = 오자',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'print', 'role': 'root', 'meaning_ko': '인쇄하다'},
    ],
    syns: [('typo', '오타'), ('error', '오류'), ('mistake', '실수')],
    ants: [('correction', '정정'), ('accuracy', '정확함')],
    ex: 'There was a misprint in the math textbook.',
    exampleKo: '수학 교과서에 인쇄 오류가 있었다.',
  ),
  _g(
    'misstep',
    '실수, 헛발질',
    structureKo: 'mis(잘못) + step(걸음) = 잘못된 걸음 = 실수, 헛발질',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'step', 'role': 'root', 'meaning_ko': '걸음'},
    ],
    syns: [('mistake', '실수'), ('slip', '실수'), ('blunder', '큰 실수')],
    ants: [('success', '성공'), ('correct move', '올바른 행동')],
    ex: 'One misstep can ruin a careful science experiment.',
    exampleKo: '한 번의 실수가 신중한 과학 실험을 망칠 수 있다.',
  ),
  _g(
    'misguide',
    '잘못 안내하다',
    structureKo: 'mis(잘못) + guide(안내하다) = 잘못 안내하다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'guide', 'role': 'root', 'meaning_ko': '안내하다'},
    ],
    syns: [('mislead', '속이다'), ('confuse', '혼란스럽게 하다')],
    ants: [('guide', '안내하다'), ('direct', '지도하다'), ('lead', '이끌다')],
    ex: 'Wrong map data can misguide travelers.',
    exampleKo: '잘못된 지도 정보는 여행자를 잘못 안내할 수 있다.',
  ),
  _g(
    'miscount',
    '잘못 세다',
    structureKo: 'mis(잘못) + count(세다) = 잘못 세다',
    parts: [
      {'form': 'mis', 'role': 'prefix', 'meaning_ko': '잘못'},
      {'form': 'count', 'role': 'root', 'meaning_ko': '세다'},
    ],
    syns: [('count wrong', '잘못 세다'), ('miscalculate', '잘못 계산하다')],
    ants: [('count correctly', '정확히 세다'), ('tally', '집계하다')],
    ex: 'The clerk miscounted the coins in the cash box.',
    exampleKo: '점원은 금고 안의 동전을 잘못 세었다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'mistake': _ClozeCfg(
    blank: 'mistake',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mistake'},
  ),
  'misunderstand': _ClozeCfg(
    blank: 'misunderstood',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misunderstands', 'past': 'misunderstood'},
  ),
  'misbehave': _ClozeCfg(
    blank: 'misbehaved',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'misbehaves', 'past': 'misbehaved'},
  ),
  'mislead': _ClozeCfg(
    blank: 'misled',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misleads', 'past': 'misled'},
  ),
  'misplace': _ClozeCfg(
    blank: 'misplaced',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misplaces', 'past': 'misplaced'},
  ),
  'misspell': _ClozeCfg(
    blank: 'misspell',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misspells', 'past': 'misspelled'},
  ),
  'misjudge': _ClozeCfg(
    blank: 'misjudge',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misjudges', 'past': 'misjudged'},
  ),
  'misfortune': _ClozeCfg(
    blank: 'misfortune',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'misfortune'},
  ),
  'mischief': _ClozeCfg(
    blank: 'mischief',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mischief'},
  ),
  'misinform': _ClozeCfg(
    blank: 'misinform',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misinforms', 'past': 'misinformed'},
  ),
  'misread': _ClozeCfg(
    blank: 'misread',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misreads', 'past': 'misread'},
  ),
  'mishear': _ClozeCfg(
    blank: 'misheard',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'mishears', 'past': 'misheard'},
  ),
  'misuse': _ClozeCfg(
    blank: 'misuse',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misuses', 'past': 'misused'},
  ),
  'mistrust': _ClozeCfg(
    blank: 'mistrust',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'mistrusts', 'past': 'mistrusted'},
  ),
  'misprint': _ClozeCfg(
    blank: 'misprint',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'misprint'},
  ),
  'misstep': _ClozeCfg(
    blank: 'misstep',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'misstep'},
  ),
  'misguide': _ClozeCfg(
    blank: 'misguide',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'misguides', 'past': 'misguided'},
  ),
  'miscount': _ClozeCfg(
    blank: 'miscounted',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'miscounts', 'past': 'miscounted'},
  ),
};