// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ment 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': 'noun',
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 -ment 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ment',
      'meaning_ko': '결과·행위 명사',
      'note_ko':
          "-ment는 동사 어간 뒤에 붙어 행위의 결과나 그 행위 자체를 나타내는 명사를 만듭니다. "
          'move→movement(움직임), agree→agreement(합의), pay→payment(지불)처럼 '
          '동사에서 구체적인 결과·행위 명사를 만들 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ment',
        'grade': 'middle',
        'name_ko': '-ment 접미어',
        'name_en': 'Suffix -ment',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ment_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ment suffix groups to $path');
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
    'movement',
    '움직임',
    priority: 3,
    structureKo: 'move(움직이다) + ment(결과) = 움직임',
    parts: [
      {'form': 'move', 'role': 'root', 'meaning_ko': '움직이다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('motion', '운동'), ('shift', '이동')],
    ants: [('stillness', '정지')],
    ex: 'The slow movement of the glacier shaped the valley.',
    exampleKo: '빙하의 느린 움직임이 계곡을 만들었다.',
  ),
  _g(
    'treatment',
    '치료, 대우',
    priority: 3,
    structureKo: 'treat(다루다) + ment(결과) = 치료·대우',
    parts: [
      {'form': 'treat', 'role': 'root', 'meaning_ko': '다루다, 치료하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('care', '치료'), ('therapy', '요법')],
    ants: [('neglect', '방치')],
    ex: 'Warm treatment helped the sprained ankle heal faster.',
    exampleKo: '따뜻한 치료가 삔 발목이 더 빨리 낫는 데 도움이 되었다.',
  ),
  _g(
    'agreement',
    '합의',
    priority: 3,
    structureKo: 'agree(동의하다) + ment(결과) = 합의',
    parts: [
      {'form': 'agree', 'role': 'root', 'meaning_ko': '동의하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('deal', '합의'), ('consensus', '합의')],
    ants: [('disagreement', '불일치')],
    ex: 'Both sides signed an agreement to share the equipment.',
    exampleKo: '양측은 장비를 공유하기로 하는 합의에 서명했다.',
  ),
  _g(
    'statement',
    '진술, 성명',
    priority: 3,
    structureKo: 'state(말하다) + ment(결과) = 진술',
    parts: [
      {'form': 'state', 'role': 'root', 'meaning_ko': '말하다, 진술하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('declaration', '선언'), ('remark', '발언')],
    ants: [('silence', '침묵')],
    ex: 'The mayor released a statement about the new park project.',
    exampleKo: '시장은 새 공원 사업에 대한 성명을 발표했다.',
  ),
  _g(
    'shipment',
    '배송, 선적',
    priority: 3,
    structureKo: 'ship(보내다) + ment(결과) = 배송',
    parts: [
      {'form': 'ship', 'role': 'root', 'meaning_ko': '보내다, 운송하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('delivery', '배달'), ('freight', '화물')],
    ants: [('return', '반송')],
    ex: 'Our shipment of books arrived two days early.',
    exampleKo: '우리 책 배송이 이틀 일찍 도착했다.',
  ),
  _g(
    'payment',
    '지불, 결제',
    priority: 3,
    structureKo: 'pay(지불하다) + ment(결과) = 지불',
    parts: [
      {'form': 'pay', 'role': 'root', 'meaning_ko': '지불하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('fee', '요금'), ('settlement', '결제')],
    ants: [('debt', '빚')],
    ex: 'Online payment made buying tickets much easier.',
    exampleKo: '온라인 결제 덕분에 표 구매가 훨씬 쉬워졌다.',
  ),
  _g(
    'excitement',
    '흥분, 설렘',
    priority: 2,
    structureKo: 'excite(흥분시키다) + ment(결과) = 흥분·설렘',
    parts: [
      {'form': 'excite', 'role': 'root', 'meaning_ko': '흥분시키다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('thrill', '스릴'), ('enthusiasm', '열정')],
    ants: [('boredom', '지루함'), ('calm', '평온')],
    ex: 'The team felt excitement before the championship game.',
    exampleKo: '팀은 챔피언십 경기 전에 설렘을 느꼈다.',
  ),
  _g(
    'announcement',
    '발표, 공고',
    priority: 2,
    structureKo: 'announce(발표하다) + ment(결과) = 발표',
    parts: [
      {'form': 'announce', 'role': 'root', 'meaning_ko': '발표하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('notice', '공지'), ('declaration', '선언')],
    ants: [('secrecy', '비밀')],
    ex: 'The principal made an announcement about the school festival.',
    exampleKo: '교장은 학교 축제에 대한 발표를 했다.',
  ),
  _g(
    'achievement',
    '성취, 업적',
    priority: 2,
    structureKo: 'achieve(성취하다) + ment(결과) = 성취',
    parts: [
      {'form': 'achieve', 'role': 'root', 'meaning_ko': '성취하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('accomplishment', '성과'), ('success', '성공')],
    ants: [('failure', '실패')],
    ex: 'Winning the science fair was her proudest achievement.',
    exampleKo: '과학 박람회 우승이 그녀의 가장 자랑스러운 성취였다.',
  ),
  _g(
    'arrangement',
    '준비, 배치, 합의',
    priority: 2,
    structureKo: 'arrange(배치하다) + ment(결과) = 준비·배치',
    parts: [
      {'form': 'arrange', 'role': 'root', 'meaning_ko': '배치하다, 준비하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('plan', '계획'), ('setup', '배치')],
    ants: [('disorder', '무질서')],
    ex: 'The flower arrangement brightened the whole classroom.',
    exampleKo: '꽃 배치가 교실 전체를 밝게 만들었다.',
  ),
  _g(
    'management',
    '경영, 관리',
    priority: 2,
    structureKo: 'manage(관리하다) + ment(결과) = 관리',
    parts: [
      {'form': 'manage', 'role': 'root', 'meaning_ko': '관리하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('administration', '운영'), ('control', '통제')],
    ants: [('mismanagement', '부실 관리')],
    ex: 'Good time management helped him finish the project on schedule.',
    exampleKo: '좋은 시간 관리가 그가 프로젝트를 일정에 맞게 끝내는 데 도움이 되었다.',
  ),
  _g(
    'punishment',
    '처벌',
    priority: 2,
    structureKo: 'punish(처벌하다) + ment(결과) = 처벌',
    parts: [
      {'form': 'punish', 'role': 'root', 'meaning_ko': '처벌하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('penalty', '벌칙'), ('discipline', '징계')],
    ants: [('reward', '보상')],
    ex: 'The punishment for cheating was a zero on the test.',
    exampleKo: '부정행위에 대한 처벌은 시험 0점이었다.',
  ),
  _g(
    'accomplishment',
    '성과, 완수',
    priority: 1,
    structureKo: 'accomplish(완수하다) + ment(결과) = 성과',
    parts: [
      {'form': 'accomplish', 'role': 'root', 'meaning_ko': '완수하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('achievement', '성취'), ('feat', '위업')],
    ants: [('setback', '좌절')],
    ex: 'Climbing the mountain was a major accomplishment for the team.',
    exampleKo: '산을 오른 것은 팀에게 큰 성과였다.',
  ),
  _g(
    'establishment',
    '설립, 기관',
    priority: 1,
    structureKo: 'establish(설립하다) + ment(결과) = 설립',
    parts: [
      {'form': 'establish', 'role': 'root', 'meaning_ko': '설립하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('founding', '창립'), ('institution', '기관')],
    ants: [('closure', '폐쇄')],
    ex: 'The establishment of the club took two months of planning.',
    exampleKo: '동아리 설립에는 두 달간의 계획이 필요했다.',
  ),
  _g(
    'endorsement',
    '지지, 승인',
    priority: 1,
    structureKo: 'endorse(지지하다) + ment(결과) = 지지',
    parts: [
      {'form': 'endorse', 'role': 'root', 'meaning_ko': '지지하다, 승인하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('approval', '승인'), ('support', '지지')],
    ants: [('opposition', '반대')],
    ex: 'The coach gave his endorsement to the new training plan.',
    exampleKo: '코치는 새 훈련 계획에 대한 지지를 표명했다.',
  ),
  _g(
    'entertainment',
    '오락, 즐거움',
    priority: 1,
    structureKo: 'entertain(즐겁게 하다) + ment(결과) = 오락',
    parts: [
      {'form': 'entertain', 'role': 'root', 'meaning_ko': '즐겁게 하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('amusement', '유희'), ('fun', '재미')],
    ants: [('boredom', '지루함')],
    ex: 'Live music provided entertainment at the school dance.',
    exampleKo: '라이브 음악이 학교 댄스 파티의 오락을 담당했다.',
  ),
  _g(
    'commitment',
    '헌신, 약속',
    priority: 1,
    structureKo: 'commit(맡기다) + ment(결과) = 헌신·약속',
    parts: [
      {'form': 'commit', 'role': 'root', 'meaning_ko': '맡기다, 전념하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('dedication', '헌신'), ('pledge', '서약')],
    ants: [('indifference', '무관심')],
    ex: 'Her commitment to practice earned her a spot on the team.',
    exampleKo: '연습에 대한 그녀의 헌신이 팀 선발 자리를 얻게 했다.',
  ),
  _g(
    'astonishment',
    '놀람',
    priority: 1,
    structureKo: 'astonish(놀라게 하다) + ment(결과) = 놀람',
    parts: [
      {'form': 'astonish', 'role': 'root', 'meaning_ko': '놀라게 하다'},
      {'form': 'ment', 'role': 'suffix', 'meaning_ko': '결과·행위'},
    ],
    syns: [('amazement', '경이'), ('surprise', '놀람')],
    ants: [('calm', '평온')],
    ex: 'To our astonishment, the quiet student won the speech contest.',
    exampleKo: '놀랍게도 조용한 학생이 연설 대회에서 우승했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'movement': _ClozeCfg(
    blank: 'movement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'movement'},
  ),
  'treatment': _ClozeCfg(
    blank: 'treatment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'treatment'},
  ),
  'agreement': _ClozeCfg(
    blank: 'agreement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'agreement'},
  ),
  'statement': _ClozeCfg(
    blank: 'statement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'statement'},
  ),
  'shipment': _ClozeCfg(
    blank: 'shipment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'shipment'},
  ),
  'payment': _ClozeCfg(
    blank: 'payment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'payment'},
  ),
  'excitement': _ClozeCfg(
    blank: 'excitement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'excitement'},
  ),
  'announcement': _ClozeCfg(
    blank: 'announcement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'announcement'},
  ),
  'achievement': _ClozeCfg(
    blank: 'achievement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'achievement'},
  ),
  'arrangement': _ClozeCfg(
    blank: 'arrangement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'arrangement'},
  ),
  'management': _ClozeCfg(
    blank: 'management',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'management'},
  ),
  'punishment': _ClozeCfg(
    blank: 'punishment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'punishment'},
  ),
  'accomplishment': _ClozeCfg(
    blank: 'accomplishment',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'accomplishment'},
  ),
  'establishment': _ClozeCfg(
    blank: 'establishment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'establishment'},
  ),
  'endorsement': _ClozeCfg(
    blank: 'endorsement',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'endorsement'},
  ),
  'entertainment': _ClozeCfg(
    blank: 'entertainment',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'entertainment'},
  ),
  'commitment': _ClozeCfg(
    blank: 'commitment',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'commitment'},
  ),
  'astonishment': _ClozeCfg(
    blank: 'astonishment',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'astonishment'},
  ),
};