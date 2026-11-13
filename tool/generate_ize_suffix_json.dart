// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ize/-ise 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'verb',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -ize/-ise 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ize / -ise',
      'meaning_ko': '~하게 만들다, ~화하다',
      'note_ko':
          "-ize/-ise는 '~하게 만들다', '~화하다'의 뜻으로 동사를 만드는 접미어입니다. "
          'organ(조직) + ize→organize(조직하다), real(실제) + ize→realize(깨닫다), '
          'modern(현대적인) + ize→modernize(현대화하다)처럼 명사·형용사 어근 뒤에 붙습니다. '
          '미국식 철자는 -ize, 영국식은 -ise로 쓰이기도 하며 뜻은 같습니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ize',
        'grade': 'middle',
        'name_ko': '-ize/-ise 접미어',
        'name_en': 'Suffix -ize/-ise',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'verb',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ize_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ize/-ise suffix groups to $path');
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
    'organize',
    '조직하다, 정리하다',
    priority: 3,
    structureKo: 'organ(조직) + ize(~하게 만들다) = 조직하다',
    parts: [
      {'form': 'organ', 'role': 'root', 'meaning_ko': '조직, 기관'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다, ~화하다'},
    ],
    syns: [('arrange', '정리하다'), ('sort', '분류하다'), ('plan', '계획하다')],
    ants: [('disorganize', '어지럽히다'), ('scatter', '흩뜨리다')],
    ex: 'Students organize their notebooks before the science test.',
    exampleKo: '학생들은 과학 시험 전에 공책을 정리한다.',
  ),
  _g(
    'realize',
    '깨닫다, 실현하다',
    priority: 3,
    structureKo: 'real(실제의) + ize(~하게 만들다) = 깨닫다, 실현하다',
    parts: [
      {'form': 'real', 'role': 'root', 'meaning_ko': '실제의, 진짜의'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('understand', '이해하다'), ('recognize', '알아차리다'), ('achieve', '이루다')],
    ants: [('ignore', '무시하다'), ('miss', '놓치다')],
    ex: 'I realize the answer after reading the hint twice.',
    exampleKo: '힌트를 두 번 읽은 뒤에야 답을 깨닫는다.',
  ),
  _g(
    'recognize',
    '알아보다, 인식하다',
    priority: 3,
    structureKo: 'recogn(알다) + ize(~하게 만들다) = 알아보다',
    parts: [
      {'form': 'recogn', 'role': 'root', 'meaning_ko': '알다, 인지하다'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('identify', '식별하다'), ('notice', '알아차리다'), ('know', '알다')],
    ants: [('overlook', '간과하다'), ('ignore', '무시하다')],
    ex: 'We recognize the logo on the school banner.',
    exampleKo: '우리는 학교 현수막에 있는 로고를 알아본다.',
  ),
  _g(
    'apologize',
    '사과하다',
    priority: 3,
    structureKo: 'apolog(사과) + ize(~하게 만들다) = 사과하다',
    parts: [
      {'form': 'apolog', 'role': 'root', 'meaning_ko': '사과, 변명'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('regret', '후회하다'), ('repent', '뉘우치다')],
    ants: [('blame', '비난하다'), ('deny', '부인하다')],
    ex: 'Please apologize to your teammate after the argument.',
    exampleKo: '다툰 뒤에는 팀 동료에게 사과해 주세요.',
  ),
  _g(
    'analyze',
    '분석하다',
    priority: 3,
    structureKo: 'analys(분해·분석) + ize(~하게 만들다) = 분석하다',
    parts: [
      {'form': 'analys', 'role': 'root', 'meaning_ko': '분해하다, 분석하다'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('examine', '조사하다'), ('study', '연구하다'), ('dissect', '분해하다')],
    ants: [('guess', '추측하다'), ('ignore', '무시하다')],
    ex: 'Scientists analyze the water samples in the lab.',
    exampleKo: '과학자들은 실험실에서 물 샘플을 분석한다.',
  ),
  _g(
    'modernize',
    '현대화하다',
    priority: 3,
    structureKo: 'modern(현대적인) + ize(~하게 만들다) = 현대화하다',
    parts: [
      {'form': 'modern', 'role': 'root', 'meaning_ko': '현대적인'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~화하다'},
    ],
    syns: [('update', '현대화하다'), ('upgrade', '개선하다'), ('renovate', '혁신하다')],
    ants: [('preserve', '보존하다'), ('outdate', '구식으로 만들다')],
    ex: 'Schools modernize classrooms with digital boards.',
    exampleKo: '학교들은 디지털 칠판으로 교실을 현대화한다.',
  ),
  _g(
    'summarize',
    '요약하다',
    priority: 2,
    structureKo: 'summar(요약) + ize(~하게 만들다) = 요약하다',
    parts: [
      {'form': 'summar', 'role': 'root', 'meaning_ko': '요약, 대략'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('outline', '개요를 말하다'), ('condense', '압축하다'), ('recap', '요약하다')],
    ants: [('expand', '확장하다'), ('detail', '자세히 설명하다')],
    ex: 'Writers summarize the article in three sentences.',
    exampleKo: '작가들은 그 기사를 세 문장으로 요약한다.',
  ),
  _g(
    'criticize',
    '비판하다',
    priority: 2,
    structureKo: 'critic(비평) + ize(~하게 만들다) = 비판하다',
    parts: [
      {'form': 'critic', 'role': 'root', 'meaning_ko': '비평, 비판'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('blame', '비난하다'), ('judge', '판단하다'), ('disapprove', '못마땅해하다')],
    ants: [('praise', '칭찬하다'), ('support', '지지하다')],
    ex: 'Reviewers criticize the movie for its weak ending.',
    exampleKo: '평론가들은 약한 결말 때문에 그 영화를 비판한다.',
  ),
  _g(
    'specialize',
    '전문화하다, 전공하다',
    priority: 2,
    structureKo: 'special(특별한) + ize(~하게 만들다) = 전문화하다',
    parts: [
      {'form': 'special', 'role': 'root', 'meaning_ko': '특별한, 특수한'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~화하다'},
    ],
    syns: [('focus', '집중하다'), ('concentrate', '전념하다'), ('dedicate', '전념하다')],
    ants: [('generalize', '일반화하다'), ('dabble', '대충 하다')],
    ex: 'Doctors specialize in fields like cardiology or pediatrics.',
    exampleKo: '의사들은 심장학이나 소아과 같은 분야를 전공한다.',
  ),
  _g(
    'finalize',
    '마무리하다, 확정하다',
    priority: 2,
    structureKo: 'final(마지막) + ize(~하게 만들다) = 확정하다',
    parts: [
      {'form': 'final', 'role': 'root', 'meaning_ko': '마지막의, 최종의'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('complete', '완료하다'), ('confirm', '확정하다'), ('settle', '결정하다')],
    ants: [('delay', '미루다'), ('cancel', '취소하다')],
    ex: 'Teams finalize the project plan before the deadline.',
    exampleKo: '팀들은 마감 전에 프로젝트 계획을 확정한다.',
  ),
  _g(
    'socialize',
    '사교하다, 어울리다',
    priority: 2,
    structureKo: 'social(사회의) + ize(~하게 만들다) = 사교하다',
    parts: [
      {'form': 'social', 'role': 'root', 'meaning_ko': '사회의, 사교의'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('mingle', '어울리다'), ('mix', '섞이다'), ('network', '교류하다')],
    ants: [('isolate', '고립시키다'), ('withdraw', '물러나다')],
    ex: 'Friends socialize at the club picnic after the game.',
    exampleKo: '친구들은 경기 후 동아리 소풍에서 어울린다.',
  ),
  _g(
    'visualize',
    '마음속에 그리다, 시각화하다',
    priority: 2,
    structureKo: 'visu(보다) + al + ize = 마음속에 그리다',
    parts: [
      {'form': 'visu', 'role': 'root', 'meaning_ko': '보다, 시각'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('imagine', '상상하다'), ('picture', '그려 보다'), ('envision', '상상하다')],
    ants: [('ignore', '무시하다'), ('forget', '잊다')],
    ex: 'Artists visualize the scene before they start painting.',
    exampleKo: '예술가들은 그리기 전에 장면을 마음속에 그린다.',
  ),
  _g(
    'harmonize',
    '조화시키다',
    priority: 1,
    structureKo: 'harmon(조화) + ize(~하게 만들다) = 조화시키다',
    parts: [
      {'form': 'harmon', 'role': 'root', 'meaning_ko': '조화, 화합'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~시키다'},
    ],
    syns: [('balance', '균형을 맞추다'), ('blend', '어울리게 하다'), ('coordinate', '조정하다')],
    ants: [('clash', '충돌하다'), ('conflict', '갈등하다')],
    ex: 'Musicians harmonize their voices during the chorus.',
    exampleKo: '음악가들은 후렴구에서 목소리를 조화시킨다.',
  ),
  _g(
    'memorize',
    '암기하다',
    priority: 1,
    structureKo: 'memor(기억) + ize(~하게 만들다) = 암기하다',
    parts: [
      {'form': 'memor', 'role': 'root', 'meaning_ko': '기억, 메모'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('retain', '기억하다'), ('remember', '기억하다'), ('recite', '암송하다')],
    ants: [('forget', '잊다'), ('ignore', '무시하다')],
    ex: 'Students memorize key formulas before the math exam.',
    exampleKo: '학생들은 수학 시험 전에 핵심 공식을 암기한다.',
  ),
  _g(
    'authorize',
    '승인하다, 권한을 주다',
    priority: 1,
    structureKo: 'author(권한) + ize(~하게 만들다) = 승인하다',
    parts: [
      {'form': 'author', 'role': 'root', 'meaning_ko': '권한, 저자'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('approve', '승인하다'), ('permit', '허가하다'), ('allow', '허락하다')],
    ants: [('forbid', '금지하다'), ('deny', '거부하다')],
    ex: 'Managers authorize the budget for the new lab equipment.',
    exampleKo: '관리자들은 새 실험 장비 예산을 승인한다.',
  ),
  _g(
    'prioritize',
    '우선순위를 정하다',
    priority: 1,
    structureKo: 'prior(앞서는) + it + ize = 우선순위를 정하다',
    parts: [
      {'form': 'prior', 'role': 'root', 'meaning_ko': '앞서는, 우선의'},
      {'form': 'it', 'role': 'suffix', 'meaning_ko': '~하는 것'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('rank', '순위를 매기다'), ('emphasize', '우선하다'), ('stress', '강조하다')],
    ants: [('neglect', '소홀히 하다'), ('postpone', '미루다')],
    ex: 'Leaders prioritize safety during the school trip.',
    exampleKo: '지도자들은 학교 여행 중 안전을 우선한다.',
  ),
  _g(
    'stabilize',
    '안정시키다',
    priority: 1,
    structureKo: 'stabil(안정) + ize(~하게 만들다) = 안정시키다',
    parts: [
      {'form': 'stabil', 'role': 'root', 'meaning_ko': '안정, 견고함'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~시키다'},
    ],
    syns: [('steady', '안정시키다'), ('balance', '균형을 잡다'), ('secure', '고정하다')],
    ants: [('shake', '흔들다'), ('destabilize', '불안정하게 하다')],
    ex: 'Engineers stabilize the bridge after the storm.',
    exampleKo: '기술자들은 폭풍 뒤에 다리를 안정시킨다.',
  ),
  _g(
    'symbolize',
    '상징하다',
    priority: 1,
    structureKo: 'symbol(상징) + ize(~하게 만들다) = 상징하다',
    parts: [
      {'form': 'symbol', 'role': 'root', 'meaning_ko': '상징, 기호'},
      {'form': 'ize', 'role': 'suffix', 'meaning_ko': '~하게 만들다'},
    ],
    syns: [('represent', '나타내다'), ('signify', '상징하다'), ('mean', '의미하다')],
    ants: [('contradict', '모순되다'), ('misrepresent', '잘못 나타내다')],
    ex: 'Poets symbolize hope with images of sunrise.',
    exampleKo: '시인들은 일출의 이미지로 희망을 상징한다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'organize': _ClozeCfg(
    blank: 'organize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'organizes', 'past': 'organized'},
  ),
  'realize': _ClozeCfg(
    blank: 'realize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'realizes', 'past': 'realized'},
  ),
  'recognize': _ClozeCfg(
    blank: 'recognize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'recognizes', 'past': 'recognized'},
  ),
  'apologize': _ClozeCfg(
    blank: 'apologize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'apologizes', 'past': 'apologized'},
  ),
  'analyze': _ClozeCfg(
    blank: 'analyze',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'analyzes', 'past': 'analyzed'},
  ),
  'modernize': _ClozeCfg(
    blank: 'modernize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'modernizes', 'past': 'modernized'},
  ),
  'summarize': _ClozeCfg(
    blank: 'summarize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'summarizes', 'past': 'summarized'},
  ),
  'criticize': _ClozeCfg(
    blank: 'criticize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'criticizes', 'past': 'criticized'},
  ),
  'specialize': _ClozeCfg(
    blank: 'specialize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'specializes', 'past': 'specialized'},
  ),
  'finalize': _ClozeCfg(
    blank: 'finalize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'finalizes', 'past': 'finalized'},
  ),
  'socialize': _ClozeCfg(
    blank: 'socialize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'socializes', 'past': 'socialized'},
  ),
  'visualize': _ClozeCfg(
    blank: 'visualize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'visualizes', 'past': 'visualized'},
  ),
  'harmonize': _ClozeCfg(
    blank: 'harmonize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'harmonizes', 'past': 'harmonized'},
  ),
  'memorize': _ClozeCfg(
    blank: 'memorize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'memorizes', 'past': 'memorized'},
  ),
  'authorize': _ClozeCfg(
    blank: 'authorize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'authorizes', 'past': 'authorized'},
  ),
  'prioritize': _ClozeCfg(
    blank: 'prioritize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'prioritizes', 'past': 'prioritized'},
  ),
  'stabilize': _ClozeCfg(
    blank: 'stabilize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'stabilizes', 'past': 'stabilized'},
  ),
  'symbolize': _ClozeCfg(
    blank: 'symbolize',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'symbolizes', 'past': 'symbolized'},
  ),
};