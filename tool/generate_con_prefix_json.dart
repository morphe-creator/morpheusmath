// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 con- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 con- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'con-',
      'meaning_ko': '함께, 같이 / 완전히, 강하게',
      'note_ko':
          "con-는 com-과 같이 'together / with' 또는 'thoroughly'의 뜻으로, "
          'struct→construct(함께 쌓다), firm→confirm(완전히 굳히다), sider→consider(함께 생각하다)처럼 '
          '함께 하거나 완전히 이루는 동작을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_con',
        'grade': 'middle',
        'name_ko': 'con- 접두어',
        'name_en': 'Prefix con-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_con_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} con- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'construct',
  'confirm',
  'control',
  'convince',
  'conduct',
  'consider',
  'continue',
  'concentrate',
  'conclude',
  'confess',
};

const _nouns = {'conflict', 'contact', 'contract', 'conference', 'concept'};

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
    'construct',
    '건설하다, 짓다',
    structureKo: 'con(함께) + struct(쌓다) = 함께 쌓다 = 건설하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'struct', 'role': 'root', 'meaning_ko': '쌓다'},
    ],
    syns: [('build', '짓다'), ('create', '만들다'), ('assemble', '조립하다')],
    ants: [('destroy', '파괴하다'), ('demolish', '철거하다')],
    ex: 'Workers construct a new bridge over the river.',
    exampleKo: '노동자들이 강 위에 새 다리를 건설한다.',
  ),
  _g(
    'confirm',
    '확인하다, 확증하다',
    structureKo: 'con(완전히) + firm(굳히다) = 완전히 굳히다 = 확인하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'firm', 'role': 'root', 'meaning_ko': '굳히다'},
    ],
    syns: [('verify', '확인하다'), ('prove', '증명하다'), ('check', '점검하다')],
    ants: [('deny', '부인하다'), ('doubt', '의심하다')],
    ex: 'Please confirm your email address in the app.',
    exampleKo: '앱에서 이메일 주소를 확인해 주세요.',
  ),
  _g(
    'control',
    '통제하다, 조절하다',
    structureKo: 'con(완전히) + trol(굴리다) = 완전히 굴리다 = 통제하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'trol', 'role': 'root', 'meaning_ko': '굴리다, 다루다'},
    ],
    syns: [('manage', '관리하다'), ('regulate', '조절하다'), ('direct', '지휘하다')],
    ants: [('lose control', '통제 잃다'), ('release', '풀어주다')],
    ex: 'Use this knob to control the volume.',
    exampleKo: '이 손잡이로 음량을 조절하세요.',
  ),
  _g(
    'convince',
    '설득하다',
    structureKo: 'con(완전히) + vince(이기다) = 완전히 이기다 = 설득하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'vince', 'role': 'root', 'meaning_ko': '이기다'},
    ],
    syns: [('persuade', '설득하다'), ('sway', '움직이다'), ('win over', '마음을 얻다')],
    ants: [('dissuade', '만류하다'), ('discourage', '의욕 꺾다')],
    ex: 'Facts convinced the jury of his innocence.',
    exampleKo: '사실들이 배심원을 그의 무죄로 설득했다.',
  ),
  _g(
    'conduct',
    '수행하다, 지휘하다 / 행동',
    structureKo: 'con(함께) + duct(이끌다) = 함께 이끌다 = 수행하다, 지휘하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'duct', 'role': 'root', 'meaning_ko': '이끌다'},
    ],
    syns: [('lead', '이끌다'), ('carry out', '수행하다'), ('guide', '안내하다')],
    ants: [('follow', '따르다'), ('misconduct', '비행')],
    ex: 'The teacher will conduct the science experiment today.',
    exampleKo: '선생님이 오늘 과학 실험을 진행할 것이다.',
  ),
  _g(
    'consider',
    '고려하다, 생각하다',
    structureKo: 'con(함께) + sider(별) = 별들과 함께 생각하다 = 고려하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께, 깊이'},
      {'form': 'sider', 'role': 'root', 'meaning_ko': '별, 생각하다'},
    ],
    syns: [('think about', '생각하다'), ('ponder', '숙고하다'), ('weigh', '저울질하다')],
    ants: [('ignore', '무시하다'), ('dismiss', '일축하다')],
    ex: 'Consider all options before you decide.',
    exampleKo: '결정하기 전에 모든 선택지를 고려하세요.',
  ),
  _g(
    'continue',
    '계속하다',
    structureKo: 'con(함께) + tin(잡다) + ue = 계속 잡아가다 = 계속하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께, 계속'},
      {'form': 'tin', 'role': 'root', 'meaning_ko': '잡다, 유지하다'},
      {'form': 'ue', 'role': 'suffix', 'meaning_ko': '하다'},
    ],
    syns: [('keep going', '계속 가다'), ('proceed', '진행하다'), ('resume', '재개하다')],
    ants: [('stop', '멈추다'), ('quit', '그만두다'), ('pause', '멈추다')],
    ex: 'Rain did not stop the runners; they continued the race.',
    exampleKo: '비가 내리지만 주자들은 경주를 계속했다.',
  ),
  _g(
    'concentrate',
    '집중하다',
    structureKo: 'con(함께) + centr(중심) + ate = 중심으로 모으다 = 집중하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께, 한곳으로'},
      {'form': 'centr', 'role': 'root', 'meaning_ko': '중심'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '하다'},
    ],
    syns: [('focus', '집중하다'), ('pay attention', '주의하다')],
    ants: [('distract', '산만하게 하다'), ('wander', '멍하니 있다')],
    ex: 'Please concentrate during the listening test.',
    exampleKo: '듣기 시험 중에는 집중해 주세요.',
  ),
  _g(
    'conclude',
    '결론짓다, 끝내다',
    structureKo: 'con(완전히) + clude(닫다) = 완전히 닫다 = 결론짓다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'clude', 'role': 'root', 'meaning_ko': '닫다'},
    ],
    syns: [('finish', '끝내다'), ('decide', '결정하다'), ('end', '마치다')],
    ants: [('begin', '시작하다'), ('open', '열다')],
    ex: 'The report concludes that exercise improves sleep.',
    exampleKo: '그 보고서는 운동이 수면을 개선한다고 결론짓는다.',
  ),
  _g(
    'confess',
    '고백하다, 인정하다',
    structureKo: 'con(완전히) + fess(말하다) = 완전히 말하다 = 고백하다',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'fess', 'role': 'root', 'meaning_ko': '말하다'},
    ],
    syns: [('admit', '인정하다'), ('acknowledge', '시인하다'), ('reveal', '드러내다')],
    ants: [('deny', '부인하다'), ('hide', '숨기다')],
    ex: 'He confessed that he forgot to submit the homework.',
    exampleKo: '그는 숙제 제출을 잊었다고 고백했다.',
  ),
  _g(
    'conflict',
    '갈등, 충돌',
    structureKo: 'con(함께) + flict(치다) = 함께 부딪치다 = 갈등',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'flict', 'role': 'root', 'meaning_ko': '치다, 부딪치다'},
    ],
    syns: [('clash', '충돌'), ('dispute', '분쟁'), ('fight', '싸움')],
    ants: [('harmony', '조화'), ('peace', '평화'), ('agreement', '합의')],
    ex: 'The two friends resolved their conflict quickly.',
    exampleKo: '두 친구는 갈등을 빠르게 해결했다.',
  ),
  _g(
    'contact',
    '연락, 접촉',
    structureKo: 'con(함께) + tact(닿다) = 함께 닿다 = 연락, 접촉',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'tact', 'role': 'root', 'meaning_ko': '닿다'},
    ],
    syns: [('touch', '접촉'), ('connection', '연결'), ('reach', '연락')],
    ants: [('distance', '거리'), ('separation', '분리')],
    ex: 'Contact the office if you have any questions.',
    exampleKo: '질문이 있으면 사무실에 연락하세요.',
  ),
  _g(
    'contract',
    '계약 / 수축하다',
    structureKo: 'con(함께) + tract(끌다) = 함께 끌어 맺다 = 계약',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'tract', 'role': 'root', 'meaning_ko': '끌다'},
    ],
    syns: [('agreement', '합의'), ('deal', '거래'), ('pact', '협약')],
    ants: [('disagreement', '불일치'), ('break contract', '계약 파기')],
    ex: 'She signed a one-year contract with the company.',
    exampleKo: '그녀는 회사와 1년 계약을 체결했다.',
  ),
  _g(
    'conference',
    '회의, 학술대회',
    structureKo: 'con(함께) + fer(나르다) + ence = 함께 모여 나누다 = 회의',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께'},
      {'form': 'fer', 'role': 'root', 'meaning_ko': '나르다, 전달하다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '행위, 모임'},
    ],
    syns: [('meeting', '회의'), ('summit', '정상 회담'), ('forum', '포럼')],
    ants: [('solitude', '고독'), ('private talk', '개인 대화')],
    ex: 'Our school hosted an environmental conference last month.',
    exampleKo: '우리 학교는 지난달 환경 학술대회를 개최했다.',
  ),
  _g(
    'concept',
    '개념, 생각',
    structureKo: 'con(함께) + cept(잡다) = 마음에 함께 잡힌 것 = 개념',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께, 마음속'},
      {'form': 'cept', 'role': 'root', 'meaning_ko': '잡다'},
    ],
    syns: [('idea', '아이디어'), ('notion', '개념'), ('thought', '생각')],
    ants: [('misconception', '오개념'), ('confusion', '혼란')],
    ex: 'The concept of gravity is easy to demonstrate.',
    exampleKo: '중력의 개념은 시연하기 쉽다.',
  ),
  _g(
    'confident',
    '자신 있는',
    structureKo: 'con(완전히) + fid(믿다) + ent = 완전히 믿는 = 자신 있는',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '완전히'},
      {'form': 'fid', 'role': 'root', 'meaning_ko': '믿다'},
      {'form': 'ent', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('sure', '확신하는'), ('self-assured', '자신감 있는'), ('bold', '대담한')],
    ants: [('uncertain', '불확실한'), ('shy', '수줍은'), ('doubtful', '의심하는')],
    ex: 'She felt confident before the presentation.',
    exampleKo: '그녀는 발표 전에 자신감을 느꼈다.',
  ),
  _g(
    'conscious',
    '의식하는, 깨어 있는',
    structureKo: 'con(함께) + sci(알다) + ous = 함께 알고 있는 = 의식하는',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께, 완전히'},
      {'form': 'sci', 'role': 'root', 'meaning_ko': '알다'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('aware', '알고 있는'), ('mindful', '의식하는'), ('alert', '깨어 있는')],
    ants: [('unconscious', '무의식의'), ('unaware', '모르는')],
    ex: 'Be conscious of how much water you drink each day.',
    exampleKo: '하루에 물을 얼마나 마시는지 의식하세요.',
  ),
  _g(
    'constant',
    '끊임없는, 일정한',
    structureKo: 'con(함께) + st(서다) + ant = 함께 굳게 서 있는 = 일정한',
    parts: [
      {'form': 'con', 'role': 'prefix', 'meaning_ko': '함께, 완전히'},
      {'form': 'st', 'role': 'root', 'meaning_ko': '서다'},
      {'form': 'ant', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('steady', '꾸준한'), ('continuous', '연속적인'), ('unchanging', '변하지 않는')],
    ants: [('changing', '변하는'), ('irregular', '불규칙한'), ('temporary', '일시적인')],
    ex: 'Practice requires constant effort over many weeks.',
    exampleKo: '연습에는 여러 주에 걸친 꾸준한 노력이 필요하다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'construct': _ClozeCfg(
    blank: 'construct',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'constructs', 'past': 'constructed'},
  ),
  'confirm': _ClozeCfg(
    blank: 'confirm',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'confirms', 'past': 'confirmed'},
  ),
  'control': _ClozeCfg(
    blank: 'control',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'controls', 'past': 'controlled'},
  ),
  'convince': _ClozeCfg(
    blank: 'convinced',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'convinces', 'past': 'convinced'},
  ),
  'conduct': _ClozeCfg(
    blank: 'conduct',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'conducts', 'past': 'conducted'},
  ),
  'consider': _ClozeCfg(
    blank: 'Consider',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'considers', 'past': 'considered'},
  ),
  'continue': _ClozeCfg(
    blank: 'continued',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'continues', 'past': 'continued'},
  ),
  'concentrate': _ClozeCfg(
    blank: 'concentrate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'concentrates', 'past': 'concentrated'},
  ),
  'conclude': _ClozeCfg(
    blank: 'concludes',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'concludes', 'past': 'concluded'},
  ),
  'confess': _ClozeCfg(
    blank: 'confessed',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'confesses', 'past': 'confessed'},
  ),
  'conflict': _ClozeCfg(
    blank: 'conflict',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'conflict'},
  ),
  'contact': _ClozeCfg(
    blank: 'Contact',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'contact'},
  ),
  'contract': _ClozeCfg(
    blank: 'contract',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'contract'},
  ),
  'conference': _ClozeCfg(
    blank: 'conference',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'conference'},
  ),
  'concept': _ClozeCfg(
    blank: 'concept',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'concept'},
  ),
  'confident': _ClozeCfg(
    blank: 'confident',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'confident'},
  ),
  'conscious': _ClozeCfg(
    blank: 'conscious',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'conscious'},
  ),
  'constant': _ClozeCfg(
    blank: 'constant',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'constant'},
  ),
};