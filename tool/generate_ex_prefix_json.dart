// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 ex- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 ex- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'ex-',
      'meaning_ko': '밖으로, 밖에서 / 완전히, 철저히',
      'note_ko':
          "ex-는 'out / from / away' 또는 'thoroughly'의 뜻으로, "
          'port→export(밖으로 나르다), plain→explain(뜻을 펼치다)처럼 '
          '밖으로 나가거나 밖에서 오는 것, 또는 꼼꼼히 해내는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_ex',
        'grade': 'middle',
        'name_ko': 'ex- 접두어',
        'name_en': 'Prefix ex-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ex_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} ex- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'export',
  'extract',
  'explain',
  'explore',
  'express',
  'exclude',
  'exceed',
  'exchange',
  'excite',
  'examine',
};

const _nouns = {'example', 'exception', 'experience', 'experiment', 'expert'};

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
    'export',
    '수출하다',
    structureKo: 'ex(밖으로) + port(나르다) = 밖으로 나르다 = 수출하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'port', 'role': 'root', 'meaning_ko': '나르다'},
    ],
    syns: [('ship', '배송하다'), ('send abroad', '해외로 보내다')],
    ants: [('import', '수입하다'), ('keep', '보관하다')],
    ex: 'Korea exports smartphones to many countries.',
    exampleKo: '한국은 스마트폰을 여러 나라에 수출한다.',
  ),
  _g(
    'extract',
    '추출하다, 뽑아내다',
    structureKo: 'ex(밖으로) + tract(끌다) = 밖으로 끌어내다 = 추출하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'tract', 'role': 'root', 'meaning_ko': '끌다'},
    ],
    syns: [('pull out', '뽑다'), ('remove', '제거하다'), ('draw out', '끌어내다')],
    ants: [('insert', '넣다'), ('add', '더하다')],
    ex: 'We extract juice from fresh oranges.',
    exampleKo: '우리는 신선한 오렌지에서 주스를 추출한다.',
  ),
  _g(
    'explain',
    '설명하다',
    structureKo: 'ex(밖으로) + plain(펼치다) = (뜻을) 펼쳐 말하다 = 설명하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'plain', 'role': 'root', 'meaning_ko': '펼치다, 분명히 하다'},
    ],
    syns: [('describe', '설명하다'), ('clarify', '분명히 하다'), ('tell', '말하다')],
    ants: [('confuse', '혼란스럽게 하다'), ('hide', '숨기다')],
    ex: 'The teacher will explain the math problem clearly.',
    exampleKo: '선생님은 수학 문제를 분명하게 설명할 것이다.',
  ),
  _g(
    'explore',
    '탐험하다, 탐구하다',
    structureKo: 'ex(밖으로) + plore(울다, 탐색하다) = 밖으로 나가 탐색하다 = 탐험하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'plore', 'role': 'root', 'meaning_ko': '탐색하다'},
    ],
    syns: [('investigate', '조사하다'), ('discover', '발견하다'), ('search', '찾다')],
    ants: [('ignore', '무시하다'), ('avoid', '피하다')],
    ex: 'Students explore the science museum on Friday.',
    exampleKo: '학생들은 금요일에 과학 박물관을 탐험한다.',
  ),
  _g(
    'express',
    '표현하다',
    structureKo: 'ex(밖으로) + press(누르다) = 밖으로 눌러 내다 = 표현하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'press', 'role': 'root', 'meaning_ko': '누르다'},
    ],
    syns: [('show', '보이다'), ('state', '말하다'), ('communicate', '전달하다')],
    ants: [('suppress', '억누르다'), ('hide', '숨기다')],
    ex: 'She expressed her feelings in a letter.',
    exampleKo: '그녀는 편지로 자신의 감정을 표현했다.',
  ),
  _g(
    'exclude',
    '제외하다',
    structureKo: 'ex(밖으로) + clude(닫다) = 밖으로 닫아내다 = 제외하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'clude', 'role': 'root', 'meaning_ko': '닫다'},
    ],
    syns: [('leave out', '빼다'), ('remove', '제거하다'), ('ban', '금지하다')],
    ants: [('include', '포함하다'), ('welcome', '환영하다')],
    ex: 'The club excludes members who break the rules.',
    exampleKo: '그 동아리는 규칙을 어기는 회원을 제외한다.',
  ),
  _g(
    'exceed',
    '초과하다, 넘어서다',
    structureKo: 'ex(넘어서) + ceed(가다) = 넘어서 가다 = 초과하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'ceed', 'role': 'root', 'meaning_ko': '가다'},
    ],
    syns: [('surpass', '뛰어넘다'), ('go beyond', '넘어서다'), ('outdo', '능가하다')],
    ants: [('fall short', '미치지 못하다'), ('limit', '제한하다')],
    ex: 'Sales exceeded our target this quarter.',
    exampleKo: '이번 분기 매출이 우리 목표를 초과했다.',
  ),
  _g(
    'exchange',
    '교환하다',
    structureKo: 'ex(서로) + change(바꾸다) = 서로 바꾸다 = 교환하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '서로, 밖으로'},
      {'form': 'change', 'role': 'root', 'meaning_ko': '바꾸다'},
    ],
    syns: [('swap', '바꾸다'), ('trade', '거래하다'), ('switch', '교체하다')],
    ants: [('keep', '유지하다'), ('hold', '보유하다')],
    ex: 'We exchange gifts on New Year\'s Day.',
    exampleKo: '우리는 새해 첫날에 선물을 교환한다.',
  ),
  _g(
    'excite',
    '흥분시키다, 들뜨게 하다',
    structureKo: 'ex(밖으로) + cite(일으키다) = (감정을) 밖으로 일으키다 = 흥분시키다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'cite', 'role': 'root', 'meaning_ko': '일으키다, 부르다'},
    ],
    syns: [('thrill', '짜릿하게 하다'), ('stir up', '들끓게 하다'), ('energize', '활기를 주다')],
    ants: [('bore', '지루하게 하다'), ('calm', '진정시키다')],
    ex: 'The surprise party excited the birthday girl.',
    exampleKo: '깜짝 파티가 생일 소녀를 흥분시켰다.',
  ),
  _g(
    'examine',
    '검사하다, 조사하다',
    structureKo: 'ex(꼼꼼히) + amine(검토하다) = 꼼꼼히 살피다 = 검사하다',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '꼼꼼히'},
      {'form': 'amine', 'role': 'root', 'meaning_ko': '검토하다'},
    ],
    syns: [('inspect', '점검하다'), ('check', '확인하다'), ('study', '연구하다')],
    ants: [('ignore', '무시하다'), ('overlook', '간과하다')],
    ex: 'Doctors examine patients before giving advice.',
    exampleKo: '의사들은 조언하기 전에 환자를 검사한다.',
  ),
  _g(
    'example',
    '예, 본보기',
    structureKo: 'ex(밖으로) + ample(채우다) = 밖으로 보여주는 것 = 예, 본보기',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'ample', 'role': 'root', 'meaning_ko': '채우다, 보여주다'},
    ],
    syns: [('model', '모범'), ('sample', '견본'), ('instance', '사례')],
    ants: [('exception', '예외'), ('counterexample', '반례')],
    ex: 'Follow this example when you write your essay.',
    exampleKo: '에세이를 쓸 때 이 예를 따라 하세요.',
  ),
  _g(
    'exception',
    '예외',
    structureKo: 'ex(밖으로) + cept(잡다) + ion = 밖으로 잡아낸 것 = 예외',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖으로'},
      {'form': 'cept', 'role': 'root', 'meaning_ko': '잡다'},
      {'form': 'ion', 'role': 'suffix', 'meaning_ko': '상태, 결과'},
    ],
    syns: [('special case', '특별한 경우'), ('anomaly', '이례')],
    ants: [('rule', '규칙'), ('norm', '규범')],
    ex: 'Sunday is an exception to our usual study schedule.',
    exampleKo: '일요일은 우리 평소 공부 일정의 예외이다.',
  ),
  _g(
    'experience',
    '경험',
    structureKo: 'ex(통해) + peri(시도하다) + ence = 겪어 본 것 = 경험',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '통해, 완전히'},
      {'form': 'peri', 'role': 'root', 'meaning_ko': '시도하다, 겪다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태, 결과'},
    ],
    syns: [('practice', '실천'), ('knowledge', '지식'), ('background', '배경')],
    ants: [('inexperience', '경험 부족'), ('ignorance', '무지')],
    ex: 'Travel gives you new experiences.',
    exampleKo: '여행은 새로운 경험을 준다.',
  ),
  _g(
    'experiment',
    '실험',
    structureKo: 'ex(꼼꼼히) + peri(시도하다) + ment = 시도해 보는 것 = 실험',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '꼼꼼히'},
      {'form': 'peri', 'role': 'root', 'meaning_ko': '시도하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '행위, 결과'},
    ],
    syns: [('test', '시험'), ('trial', '시도'), ('study', '연구')],
    ants: [('theory only', '이론만'), ('guess', '추측')],
    ex: 'Our class did a simple chemistry experiment.',
    exampleKo: '우리 반은 간단한 화학 실험을 했다.',
  ),
  _g(
    'expert',
    '전문가',
    structureKo: 'ex(완전히) + pert(시도하다) = 충분히 해본 사람 = 전문가',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'pert', 'role': 'root', 'meaning_ko': '시도하다'},
    ],
    syns: [('specialist', '전문가'), ('professional', '전문가'), ('master', '달인')],
    ants: [('beginner', '초보자'), ('novice', '초심자')],
    ex: 'An expert answered our questions about climate change.',
    exampleKo: '전문가가 기후 변화에 관한 우리 질문에 답했다.',
  ),
  _g(
    'external',
    '외부의, 바깥의',
    structureKo: 'ex(밖) + tern(바깥) + al = 바깥의 = 외부의',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '밖'},
      {'form': 'tern', 'role': 'root', 'meaning_ko': '바깥'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('outer', '바깥의'), ('outside', '외부의')],
    ants: [('internal', '내부의'), ('inner', '안쪽의')],
    ex: 'Check the external hard drive for backups.',
    exampleKo: '백업을 위해 외부 하드 드라이브를 확인하세요.',
  ),
  _g(
    'extreme',
    '극단적인, 지나친',
    structureKo: 'ex(넘어) + trem(가장자리) = 가장자리 너머 = 극단적인',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '넘어'},
      {'form': 'trem', 'role': 'root', 'meaning_ko': '가장자리, 떨다'},
    ],
    syns: [('severe', '극심한'), ('intense', '강렬한'), ('radical', '급진적인')],
    ants: [('mild', '온건한'), ('moderate', '적당한')],
    ex: 'Avoid extreme sports without proper safety gear.',
    exampleKo: '적절한 안전 장비 없이 극한 스포츠는 피하세요.',
  ),
  _g(
    'excellent',
    '훌륭한, 뛰어난',
    structureKo: 'ex(넘어서) + cell(오르다) + ent = 남보다 뛰어난 = 훌륭한',
    parts: [
      {'form': 'ex', 'role': 'prefix', 'meaning_ko': '넘어서'},
      {'form': 'cell', 'role': 'root', 'meaning_ko': '오르다, 뛰어나다'},
      {'form': 'ent', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('outstanding', '뛰어난'), ('superb', '최고의'), ('great', '훌륭한')],
    ants: [('poor', '형편없는'), ('bad', '나쁜'), ('terrible', '끔찍한')],
    ex: 'She received an excellent score on the test.',
    exampleKo: '그녀는 시험에서 훌륭한 점수를 받았다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'export': _ClozeCfg(
    blank: 'exports',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'exports', 'past': 'exported'},
  ),
  'extract': _ClozeCfg(
    blank: 'extract',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'extracts', 'past': 'extracted'},
  ),
  'explain': _ClozeCfg(
    blank: 'explain',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'explains', 'past': 'explained'},
  ),
  'explore': _ClozeCfg(
    blank: 'explore',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'explores', 'past': 'explored'},
  ),
  'express': _ClozeCfg(
    blank: 'expressed',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'expresses', 'past': 'expressed'},
  ),
  'exclude': _ClozeCfg(
    blank: 'excludes',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'excludes', 'past': 'excluded'},
  ),
  'exceed': _ClozeCfg(
    blank: 'exceeded',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'exceeds', 'past': 'exceeded'},
  ),
  'exchange': _ClozeCfg(
    blank: 'exchange',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'exchanges', 'past': 'exchanged'},
  ),
  'excite': _ClozeCfg(
    blank: 'excited',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'excites', 'past': 'excited'},
  ),
  'examine': _ClozeCfg(
    blank: 'examine',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'examines', 'past': 'examined'},
  ),
  'example': _ClozeCfg(
    blank: 'example',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'example'},
  ),
  'exception': _ClozeCfg(
    blank: 'exception',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'exception'},
  ),
  'experience': _ClozeCfg(
    blank: 'experiences',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'experience'},
  ),
  'experiment': _ClozeCfg(
    blank: 'experiment',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'experiment'},
  ),
  'expert': _ClozeCfg(
    blank: 'expert',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'expert'},
  ),
  'external': _ClozeCfg(
    blank: 'external',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'external'},
  ),
  'extreme': _ClozeCfg(
    blank: 'extreme',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'extreme'},
  ),
  'excellent': _ClozeCfg(
    blank: 'excellent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'excellent'},
  ),
};