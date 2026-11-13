// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ate 접미어(동사) 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ate 접미어(동사) — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ate',
      'meaning_ko': '~하게 하다, ~시키다',
      'note_ko':
          "-ate는 '~하게 하다', '~시키다'의 뜻으로 동사를 만드는 접미어입니다. "
          'creat(만들다) + ate→create(만들다), educ(배우게 하다) + ate→educate(교육하다), '
          'loc(장소) + ate→locate(위치를 찾다)처럼 라틴어 어근 뒤에 붙어 동작을 나타냅니다. '
          '같은 어근에 -ation을 붙이면 명사가 되기도 합니다(educate→education).',
    },
    'themes': [
      {
        'id': 'middle_suffix_ate',
        'grade': 'middle',
        'name_ko': '-ate 접미어 (동사)',
        'name_en': 'Suffix -ate (verbs)',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'verb',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ate_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ate suffix groups to $path');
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
    'create',
    '만들다, 창조하다',
    priority: 3,
    structureKo: 'creat(만들다) + ate(~하게 하다) = 만들다',
    parts: [
      {'form': 'creat', 'role': 'root', 'meaning_ko': '만들다, 창조하다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다, ~시키다'},
    ],
    syns: [('make', '만들다'), ('build', '짓다'), ('produce', '생산하다')],
    ants: [('destroy', '파괴하다'), ('break', '부수다')],
    ex: 'The design team creates a model for the science fair.',
    exampleKo: '디자인 팀은 과학 박람회를 위한 모형을 만든다.',
  ),
  _g(
    'celebrate',
    '축하하다, 기념하다',
    priority: 3,
    structureKo: 'celebr(축하) + ate(~하게 하다) = 축하하다',
    parts: [
      {'form': 'celebr', 'role': 'root', 'meaning_ko': '축하, 기념'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('honor', '기리다'), ('observe', '기념하다'), ('rejoice', '기뻐하다')],
    ants: [('mourn', '애도하다'), ('ignore', '무시하다')],
    ex: 'Our class celebrated the winning goal after the match.',
    exampleKo: '우리 반은 경기 후 승리 골을 축하했다.',
  ),
  _g(
    'decorate',
    '장식하다, 꾸미다',
    priority: 3,
    structureKo: 'decor(장식) + ate(~하게 하다) = 장식하다',
    parts: [
      {'form': 'decor', 'role': 'root', 'meaning_ko': '장식, 꾸밈'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('adorn', '꾸미다'), ('embellish', '장식하다'), ('trim', '다듬어 꾸미다')],
    ants: [('strip', '벗기다'), ('bare', '드러내다')],
    ex: 'They decorated the gym with lights for the winter party.',
    exampleKo: '그들은 겨울 파티를 위해 체육관을 불빛으로 장식했다.',
  ),
  _g(
    'educate',
    '교육하다, 가르치다',
    priority: 3,
    structureKo: 'educ(배우게 하다) + ate(~시키다) = 교육하다',
    parts: [
      {'form': 'educ', 'role': 'root', 'meaning_ko': '배우게 하다, 이끌다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~시키다, ~하게 하다'},
    ],
    syns: [('teach', '가르치다'), ('instruct', '지도하다'), ('train', '훈련시키다')],
    ants: [('mislead', '잘못 이끌다'), ('neglect', '소홀히 하다')],
    ex: 'Good documentaries educate viewers about climate change.',
    exampleKo: '좋은 다큐멘터리는 시청자에게 기후 변화를 교육한다.',
  ),
  _g(
    'locate',
    '위치를 찾다, 자리를 잡다',
    priority: 3,
    structureKo: 'loc(장소) + ate(~하게 하다) = 위치를 찾다',
    parts: [
      {'form': 'loc', 'role': 'root', 'meaning_ko': '장소, 위치'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('find', '찾다'), ('spot', '발견하다'), ('pinpoint', '정확히 찾다')],
    ants: [('lose', '잃어버리다'), ('misplace', '잘못 두다')],
    ex: 'The app locates the nearest recycling center on the map.',
    exampleKo: '그 앱은 지도에서 가장 가까운 재활용 센터 위치를 찾아 준다.',
  ),
  _g(
    'operate',
    '작동하다, 운영하다',
    priority: 3,
    structureKo: 'oper(일하다) + ate(~하게 하다) = 작동하다, 운영하다',
    parts: [
      {'form': 'oper', 'role': 'root', 'meaning_ko': '일하다, 작동하다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('run', '운영하다'), ('manage', '관리하다'), ('work', '작동하다')],
    ants: [('stop', '멈추다'), ('halt', '중단하다')],
    ex: 'Volunteers operate the snack booth during school games.',
    exampleKo: '자원봉사자들은 학교 경기 중 간식 부스를 운영한다.',
  ),
  _g(
    'participate',
    '참여하다, 참가하다',
    priority: 2,
    structureKo: 'particip(참여) + ate(~하게 하다) = 참여하다',
    parts: [
      {'form': 'particip', 'role': 'root', 'meaning_ko': '참여, 몫'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('join', '참가하다'), ('attend', '참석하다'), ('engage', '관여하다')],
    ants: [('withdraw', '빠지다'), ('skip', '빠뜨리다')],
    ex: 'She participates in the debate club every Thursday.',
    exampleKo: '그녀는 매주 목요일 토론 동아리에 참여한다.',
  ),
  _g(
    'appreciate',
    '감사하다, 소중히 여기다',
    priority: 2,
    structureKo: 'appreci(가치) + ate(~하게 하다) = 소중히 여기다',
    parts: [
      {'form': 'appreci', 'role': 'root', 'meaning_ko': '가치, 평가'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('value', '소중히 여기다'), ('thank', '감사하다'), ('treasure', '소중히 여기다')],
    ants: [('ignore', '무시하다'), ('disregard', '경시하다')],
    ex: 'Teachers appreciate students who ask thoughtful questions.',
    exampleKo: '선생님들은 생각 깊은 질문을 하는 학생을 소중히 여긴다.',
  ),
  _g(
    'investigate',
    '조사하다, 수사하다',
    priority: 2,
    structureKo: 'investig(조사) + ate(~하게 하다) = 조사하다',
    parts: [
      {'form': 'investig', 'role': 'root', 'meaning_ko': '조사, 추적'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('examine', '조사하다'), ('explore', '탐구하다'), ('inspect', '점검하다')],
    ants: [('ignore', '무시하다'), ('overlook', '간과하다')],
    ex: 'Reporters investigated the cause of the power outage.',
    exampleKo: '기자들은 정전의 원인을 조사했다.',
  ),
  _g(
    'demonstrate',
    '보여주다, 시연하다',
    priority: 2,
    structureKo: 'demonstr(보여주다) + ate(~하게 하다) = 보여주다, 시연하다',
    parts: [
      {'form': 'demonstr', 'role': 'root', 'meaning_ko': '보여주다, 증명하다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('show', '보여주다'), ('display', '나타내다'), ('prove', '증명하다')],
    ants: [('hide', '숨기다'), ('conceal', '감추다')],
    ex: 'The instructor demonstrates the lab procedure step by step.',
    exampleKo: '강사는 실험 절차를 단계별로 시연한다.',
  ),
  _g(
    'eliminate',
    '제거하다, 없애다',
    priority: 2,
    structureKo: 'elimin(제거) + ate(~시키다) = 제거하다',
    parts: [
      {'form': 'elimin', 'role': 'root', 'meaning_ko': '문지르다, 제거하다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~시키다'},
    ],
    syns: [('remove', '제거하다'), ('erase', '없애다'), ('delete', '삭제하다')],
    ants: [('add', '더하다'), ('keep', '유지하다')],
    ex: 'This routine eliminates most spelling errors on essays.',
    exampleKo: '이 루틴은 에세이의 대부분의 철자 오류를 없앤다.',
  ),
  _g(
    'calculate',
    '계산하다, 산출하다',
    priority: 2,
    structureKo: 'calcul(계산) + ate(~하게 하다) = 계산하다',
    parts: [
      {'form': 'calcul', 'role': 'root', 'meaning_ko': '계산, 돌다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('compute', '계산하다'), ('add', '더하다'), ('total', '합산하다')],
    ants: [('guess', '추측하다'), ('approximate', '대략 잡다')],
    ex: 'The computer calculates the average score instantly.',
    exampleKo: '컴퓨터는 평균 점수를 즉시 계산한다.',
  ),
  _g(
    'activate',
    '활성화하다, 작동시키다',
    priority: 1,
    structureKo: 'activ(활동) + ate(~시키다) = 활성화하다',
    parts: [
      {'form': 'activ', 'role': 'root', 'meaning_ko': '활동, 활성'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~시키다'},
    ],
    syns: [('start', '시작하다'), ('enable', '활성화하다'), ('trigger', '작동시키다')],
    ants: [('deactivate', '비활성화하다'), ('disable', '끄다')],
    ex: 'This switch activates the classroom projector.',
    exampleKo: '이 스위치는 교실 프로젝터를 작동시킨다.',
  ),
  _g(
    'hesitate',
    '망설이다, 주저하다',
    priority: 1,
    structureKo: 'hesit(망설임) + ate(~하게 하다) = 망설이다',
    parts: [
      {'form': 'hesit', 'role': 'root', 'meaning_ko': '망설임, 주저'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('pause', '잠시 멈추다'), ('waver', '흔들리다'), ('delay', '미루다')],
    ants: [('decide', '결정하다'), ('proceed', '진행하다')],
    ex: 'He hesitated before answering the difficult math problem.',
    exampleKo: '그는 어려운 수학 문제에 답하기 전에 망설였다.',
  ),
  _g(
    'illustrate',
    '설명하다, 삽화로 보여주다',
    priority: 1,
    structureKo: 'illustr(그림) + ate(~하게 하다) = 삽화로 보여주다, 설명하다',
    parts: [
      {'form': 'illustr', 'role': 'root', 'meaning_ko': '그림, 빛'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('explain', '설명하다'), ('show', '보여주다'), ('depict', '묘사하다')],
    ants: [('confuse', '혼란스럽게 하다'), ('obscure', '불분명하게 하다')],
    ex: 'Charts illustrate trends in the population data.',
    exampleKo: '도표는 인구 자료의 추세를 설명한다.',
  ),
  _g(
    'donate',
    '기부하다, 기증하다',
    priority: 1,
    structureKo: 'don(주다) + ate(~하게 하다) = 기부하다',
    parts: [
      {'form': 'don', 'role': 'root', 'meaning_ko': '주다, 선물하다'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('give', '주다'), ('contribute', '기여하다'), ('offer', '제공하다')],
    ants: [('keep', '가지다'), ('withhold', '주지 않다')],
    ex: 'She donated her old coat to the school charity drive.',
    exampleKo: '그녀는 학교 자선 모금 행사에 낡은 코트를 기부했다.',
  ),
  _g(
    'estimate',
    '추정하다, 어림잡다',
    priority: 1,
    structureKo: 'estim(평가) + ate(~하게 하다) = 추정하다',
    parts: [
      {'form': 'estim', 'role': 'root', 'meaning_ko': '평가, 가치'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~하게 하다'},
    ],
    syns: [('guess', '추측하다'), ('approximate', '대략 잡다'), ('judge', '판단하다')],
    ants: [('measure', '측정하다'), ('calculate', '계산하다')],
    ex: 'Engineers estimated the repair cost at two thousand dollars.',
    exampleKo: '기술자들은 수리 비용을 2천 달러로 추정했다.',
  ),
  _g(
    'validate',
    '확인하다, 검증하다',
    priority: 1,
    structureKo: 'valid(유효한) + ate(~시키다) = 검증하다',
    parts: [
      {'form': 'valid', 'role': 'root', 'meaning_ko': '유효한, 강한'},
      {'form': 'ate', 'role': 'suffix', 'meaning_ko': '~시키다'},
    ],
    syns: [('confirm', '확인하다'), ('verify', '검증하다'), ('check', '점검하다')],
    ants: [('reject', '거부하다'), ('invalidate', '무효화하다')],
    ex: 'The teacher validated our project results yesterday.',
    exampleKo: '선생님은 어제 우리 프로젝트 결과를 검증했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'create': _ClozeCfg(
    blank: 'creates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'creates', 'past': 'created'},
  ),
  'celebrate': _ClozeCfg(
    blank: 'celebrated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'celebrates', 'past': 'celebrated'},
  ),
  'decorate': _ClozeCfg(
    blank: 'decorated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'decorates', 'past': 'decorated'},
  ),
  'educate': _ClozeCfg(
    blank: 'educate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'educates', 'past': 'educated'},
  ),
  'locate': _ClozeCfg(
    blank: 'locates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'locates', 'past': 'located'},
  ),
  'operate': _ClozeCfg(
    blank: 'operate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'operates', 'past': 'operated'},
  ),
  'participate': _ClozeCfg(
    blank: 'participates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'participates', 'past': 'participated'},
  ),
  'appreciate': _ClozeCfg(
    blank: 'appreciate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'appreciates', 'past': 'appreciated'},
  ),
  'investigate': _ClozeCfg(
    blank: 'investigated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'investigates', 'past': 'investigated'},
  ),
  'demonstrate': _ClozeCfg(
    blank: 'demonstrates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'demonstrates', 'past': 'demonstrated'},
  ),
  'eliminate': _ClozeCfg(
    blank: 'eliminates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'eliminates', 'past': 'eliminated'},
  ),
  'calculate': _ClozeCfg(
    blank: 'calculates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'calculates', 'past': 'calculated'},
  ),
  'activate': _ClozeCfg(
    blank: 'activates',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'activates', 'past': 'activated'},
  ),
  'hesitate': _ClozeCfg(
    blank: 'hesitated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'hesitates', 'past': 'hesitated'},
  ),
  'illustrate': _ClozeCfg(
    blank: 'illustrate',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'illustrates', 'past': 'illustrated'},
  ),
  'donate': _ClozeCfg(
    blank: 'donated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'donates', 'past': 'donated'},
  ),
  'estimate': _ClozeCfg(
    blank: 'estimated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'third_singular': 'estimates', 'past': 'estimated'},
  ),
  'validate': _ClozeCfg(
    blank: 'validated',
    agreement: {
      'word_class': 'verb',
      'usage': 'finite',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'third_singular': 'validates', 'past': 'validated'},
  ),
};