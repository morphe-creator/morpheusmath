// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 pro- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 pro- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'pro-',
      'meaning_ko': '앞으로, 앞에 / 찬성, 대신',
      'note_ko':
          "pro-는 'forward / for / in favor of'의 뜻으로, "
          'gress→progress(앞으로 가다), mote→promote(앞으로 올리다), tect→protect(앞에서 막다)처럼 '
          '앞으로 나아가거나 지지·보호하는 것을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_pro',
        'grade': 'middle',
        'name_ko': 'pro- 접두어',
        'name_en': 'Prefix pro-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_pro_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} pro- prefix groups to $path');
}

String _posFor(String en) {
  if (_verbs.contains(en)) return 'verb';
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _verbs = {
  'promote',
  'protect',
  'produce',
  'proclaim',
  'propose',
  'provide',
  'prolong',
  'propel',
};

const _nouns = {'progress', 'pronoun', 'prologue', 'professor', 'prototype'};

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
    'progress',
    '진보, 진행 / 진행하다',
    structureKo: 'pro(앞으로) + gress(가다) = 앞으로 가다 = 진보, 진행',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'gress', 'role': 'root', 'meaning_ko': '가다'},
    ],
    syns: [('advance', '전진'), ('development', '발전'), ('improvement', '개선')],
    ants: [('regress', '퇴보'), ('decline', '쇠퇴')],
    ex: 'Steady practice leads to real progress in English.',
    exampleKo: '꾸준한 연습은 영어 실력의 실질적 진전으로 이어진다.',
  ),
  _g(
    'promote',
    '촉진하다, 승진시키다, 홍보하다',
    structureKo: 'pro(앞으로) + mote(움직이다) = 앞으로 올리다 = 촉진하다, 승진시키다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'mote', 'role': 'root', 'meaning_ko': '움직이다'},
    ],
    syns: [('advance', '진급시키다'), ('encourage', '촉진하다'), ('advertise', '홍보하다')],
    ants: [('demote', '강등하다'), ('hinder', '방해하다')],
    ex: 'Good coaches promote teamwork among players.',
    exampleKo: '좋은 코치는 선수들 사이의 팀워크를 촉진한다.',
  ),
  _g(
    'protect',
    '보호하다, 지키다',
    structureKo: 'pro(앞에서) + tect(덮다) = 앞에서 덮어 막다 = 보호하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞에서'},
      {'form': 'tect', 'role': 'root', 'meaning_ko': '덮다, 막다'},
    ],
    syns: [('guard', '지키다'), ('defend', '방어하다'), ('shield', '보호하다')],
    ants: [('attack', '공격하다'), ('harm', '해치다'), ('expose', '노출시키다')],
    ex: 'Sunscreen helps protect your skin from UV rays.',
    exampleKo: '선크림은 피부를 자외선으로부터 보호하는 데 도움이 된다.',
  ),
  _g(
    'produce',
    '생산하다, 만들어 내다',
    structureKo: 'pro(앞으로) + duce(이끌다) = 앞으로 이끌어 내다 = 생산하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'duce', 'role': 'root', 'meaning_ko': '이끌다'},
    ],
    syns: [('make', '만들다'), ('create', '생성하다'), ('manufacture', '제조하다')],
    ants: [('consume', '소비하다'), ('destroy', '파괴하다')],
    ex: 'Local farms produce fresh vegetables every season.',
    exampleKo: '지역 농장은 매 시즌 신선한 채소를 생산한다.',
  ),
  _g(
    'proclaim',
    '선포하다, 공표하다',
    structureKo: 'pro(앞으로) + claim(외치다) = 앞에 외치다 = 선포하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로, 공개적으로'},
      {'form': 'claim', 'role': 'root', 'meaning_ko': '외치다, 주장하다'},
    ],
    syns: [('announce', '발표하다'), ('declare', '선언하다')],
    ants: [('hide', '숨기다'), ('conceal', '감추다')],
    ex: 'The mayor will proclaim the start of the festival.',
    exampleKo: '시장이 축제의 시작을 선포할 것이다.',
  ),
  _g(
    'propose',
    '제안하다, 청혼하다',
    structureKo: 'pro(앞으로) + pose(놓다) = 앞에 내놓다 = 제안하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'pose', 'role': 'root', 'meaning_ko': '놓다'},
    ],
    syns: [('suggest', '제안하다'), ('offer', '제시하다'), ('present', '제출하다')],
    ants: [('reject', '거절하다'), ('withdraw', '철회하다')],
    ex: 'Students propose ideas for the school science fair.',
    exampleKo: '학생들은 학교 과학 박람회 아이디어를 제안한다.',
  ),
  _g(
    'provide',
    '제공하다, 공급하다',
    structureKo: 'pro(앞으로) + vide(보다, 준비하다) = 앞서 마련하다 = 제공하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞서'},
      {'form': 'vide', 'role': 'root', 'meaning_ko': '보다, 준비하다'},
    ],
    syns: [('supply', '공급하다'), ('give', '주다'), ('offer', '제공하다')],
    ants: [('withhold', '주지 않다'), ('deny', '거부하다')],
    ex: 'The library will provide free study guides online.',
    exampleKo: '도서관은 무료 학습 안내서를 온라인으로 제공할 것이다.',
  ),
  _g(
    'prolong',
    '연장하다, 길게 하다',
    structureKo: 'pro(앞으로) + long(길다) = 더 길게 하다 = 연장하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로, 더'},
      {'form': 'long', 'role': 'root', 'meaning_ko': '길다'},
    ],
    syns: [('extend', '연장하다'), ('lengthen', '길게 하다')],
    ants: [('shorten', '줄이다'), ('cut', '단축하다')],
    ex: 'Do not prolong the meeting past the scheduled time.',
    exampleKo: '회의를 예정된 시간 넘어서 연장하지 마세요.',
  ),
  _g(
    'propel',
    '추진하다, 밀어 나가다',
    structureKo: 'pro(앞으로) + pel(밀다) = 앞으로 밀다 = 추진하다',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'pel', 'role': 'root', 'meaning_ko': '밀다'},
    ],
    syns: [('push', '밀다'), ('drive', '구동하다'), ('thrust', '밀어 올리다')],
    ants: [('hold back', '막다'), ('stop', '멈추다')],
    ex: 'Strong winds propelled the sailboat across the lake.',
    exampleKo: '강한 바람이 돛단배를 호수 건너편으로 추진했다.',
  ),
  _g(
    'pronoun',
    '대명사',
    structureKo: 'pro(대신) + noun(명사) = 명사 대신 = 대명사',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '대신'},
      {'form': 'noun', 'role': 'root', 'meaning_ko': '명사'},
    ],
    syns: [('substitute word', '대용어')],
    ants: [('noun', '명사'), ('proper noun', '고유명사')],
    ex: 'Replace the repeated noun with a clear pronoun.',
    exampleKo: '반복되는 명사를 분명한 대명사로 바꾸세요.',
  ),
  _g(
    'prologue',
    '서문, 머리말',
    structureKo: 'pro(앞) + logue(말하다) = 앞에서 말하는 글 = 서문',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞'},
      {'form': 'logue', 'role': 'root', 'meaning_ko': '말하다'},
    ],
    syns: [('introduction', '도입'), ('preface', '서문')],
    ants: [('epilogue', '에필로그'), ('ending', '결말')],
    ex: 'The novel opens with a short prologue about the town.',
    exampleKo: '그 소설은 마을에 관한 짧은 서문으로 시작한다.',
  ),
  _g(
    'professor',
    '교수',
    structureKo: 'pro(앞서) + fess(말하다) + or = 앞서 가르치는 사람 = 교수',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞서, 공개적으로'},
      {'form': 'fess', 'role': 'root', 'meaning_ko': '말하다, 가르치다'},
      {'form': 'or', 'role': 'suffix', 'meaning_ko': '~하는 사람'},
    ],
    syns: [('lecturer', '강사'), ('instructor', '지도자'), ('scholar', '학자')],
    ants: [('student', '학생'), ('novice', '초심자')],
    ex: 'The professor explained climate data with simple charts.',
    exampleKo: '교수는 간단한 도표로 기후 데이터를 설명했다.',
  ),
  _g(
    'prototype',
    '원형, 시제품',
    structureKo: 'pro(앞) + totype(형) = 앞에 나오는 형 = 원형, 시제품',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞, 최초'},
      {'form': 'totype', 'role': 'root', 'meaning_ko': '형, 모형'},
    ],
    syns: [('model', '모형'), ('first version', '초기 버전'), ('sample', '견본')],
    ants: [('final product', '완성품'), ('copy', '복제품')],
    ex: 'Engineers tested a prototype of the new robot.',
    exampleKo: '엔지니어들은 새 로봇의 시제품을 테스트했다.',
  ),
  _g(
    'progressive',
    '진보적인, 점진적인',
    structureKo: 'pro(앞으로) + gress(가다) + ive = 앞으로 가는 = 진보적인',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'gress', 'role': 'root', 'meaning_ko': '가다'},
      {'form': 'ive', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('forward-looking', '미래 지향적인'), ('gradual', '점진적인')],
    ants: [('conservative', '보수적인'), ('regressive', '퇴보적인')],
    ex: 'The school uses progressive methods in science class.',
    exampleKo: '그 학교는 과학 수업에서 진보적인 방법을 사용한다.',
  ),
  _g(
    'proactive',
    '선제적인, 적극적인',
    structureKo: 'pro(앞서) + active(행동하는) = 앞서 행동하는 = 선제적인',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞서'},
      {'form': 'active', 'role': 'root', 'meaning_ko': '행동하는'},
    ],
    syns: [('initiative', '주도적인'), ('preventive', '예방적인')],
    ants: [('reactive', '반응적인'), ('passive', '수동적인')],
    ex: 'Be proactive about fixing small bugs before they spread.',
    exampleKo: '작은 버그가 퍼지기 전에 선제적으로 고치세요.',
  ),
  _g(
    'professional',
    '전문적인, 프로의',
    structureKo: 'pro(앞서) + fess(말하다) + ional = 전문적으로 하는 = 전문적인',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞서, 전문적으로'},
      {'form': 'fess', 'role': 'root', 'meaning_ko': '말하다, 숙달하다'},
      {'form': 'ional', 'role': 'suffix', 'meaning_ko': '~적인'},
    ],
    syns: [('skilled', '숙련된'), ('expert', '전문가의'), ('qualified', '자격 있는')],
    ants: [('amateur', '아마추어의'), ('unskilled', '미숙련의')],
    ex: 'She gave a professional presentation at the conference.',
    exampleKo: '그녀는 학술대회에서 전문적인 발표를 했다.',
  ),
  _g(
    'prosperous',
    '번영하는, 번창하는',
    structureKo: 'pro(앞으로) + sper(희망) + ous = 잘 되어가는 = 번영하는',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로, 잘'},
      {'form': 'sper', 'role': 'root', 'meaning_ko': '희망, 번영'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('thriving', '번창하는'), ('successful', '성공한'), ('wealthy', '부유한')],
    ants: [('poor', '가난한'), ('struggling', '어려운')],
    ex: 'The once quiet port became a prosperous trade hub.',
    exampleKo: '한때 조용한 항구는 번영하는 무역 중심지가 되었다.',
  ),
  _g(
    'procedural',
    '절차적인, 절차상의',
    structureKo: 'pro(앞으로) + ced(가다) + ural = 절차를 따라가는 = 절차적인',
    parts: [
      {'form': 'pro', 'role': 'prefix', 'meaning_ko': '앞으로'},
      {'form': 'ced', 'role': 'root', 'meaning_ko': '가다, 진행'},
      {'form': 'ural', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('step-by-step', '단계별'), ('process-related', '절차 관련')],
    ants: [('substantive', '실질적인'), ('random', '무작위의')],
    ex: 'Follow procedural rules during the student council election.',
    exampleKo: '학생회 선거 중에는 절차적 규칙을 따르세요.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'progress': _ClozeCfg(
    blank: 'progress',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'progress'},
  ),
  'promote': _ClozeCfg(
    blank: 'promote',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'promotes', 'past': 'promoted'},
  ),
  'protect': _ClozeCfg(
    blank: 'protect',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'protects', 'past': 'protected'},
  ),
  'produce': _ClozeCfg(
    blank: 'produce',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'produces', 'past': 'produced'},
  ),
  'proclaim': _ClozeCfg(
    blank: 'proclaim',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'proclaims', 'past': 'proclaimed'},
  ),
  'propose': _ClozeCfg(
    blank: 'propose',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'proposes', 'past': 'proposed'},
  ),
  'provide': _ClozeCfg(
    blank: 'provide',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'provides', 'past': 'provided'},
  ),
  'prolong': _ClozeCfg(
    blank: 'prolong',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'prolongs', 'past': 'prolonged'},
  ),
  'propel': _ClozeCfg(
    blank: 'propelled',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'propels', 'past': 'propelled'},
  ),
  'pronoun': _ClozeCfg(
    blank: 'pronoun',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'pronoun'},
  ),
  'prologue': _ClozeCfg(
    blank: 'prologue',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'prologue'},
  ),
  'professor': _ClozeCfg(
    blank: 'professor',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'professor'},
  ),
  'prototype': _ClozeCfg(
    blank: 'prototype',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'prototype'},
  ),
  'progressive': _ClozeCfg(
    blank: 'progressive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'progressive'},
  ),
  'proactive': _ClozeCfg(
    blank: 'proactive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'proactive'},
  ),
  'professional': _ClozeCfg(
    blank: 'professional',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'professional'},
  ),
  'prosperous': _ClozeCfg(
    blank: 'prosperous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'prosperous'},
  ),
  'procedural': _ClozeCfg(
    blank: 'procedural',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'procedural'},
  ),
};