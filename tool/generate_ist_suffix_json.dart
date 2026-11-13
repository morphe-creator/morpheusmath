// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ist 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ist 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ist',
      'meaning_ko': '～하는 사람, 전문가, ~주의자',
      'note_ko':
          "-ist는 특정 분야·기술·신념과 관련된 사람을 뜻하는 접미어입니다. "
          'art→artist(예술가), science→scientist(과학자), tour→tourist(관광객)처럼 '
          '「~을 하는 사람·전문가」를 만듭니다. '
          'optimist(낙관주의자), pacifist(평화주의자)처럼 신념·사상을 나타내기도 합니다. '
          'antagonist(적대자)처럼 anti- 접두어와 겹치는 단어는 anti- 테마에서 다룹니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ist',
        'grade': 'middle',
        'name_ko': '-ist 접미어',
        'name_en': 'Suffix -ist',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ist_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ist suffix groups to $path');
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
    'artist',
    '예술가, 화가',
    priority: 3,
    structureKo: 'art(예술) + ist(～하는 사람) = 예술가',
    parts: [
      {'form': 'art', 'role': 'root', 'meaning_ko': '예술'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('painter', '화가'), ('creator', '창작자')],
    ants: [('amateur', '아마추어')],
    ex: 'The young artist displayed her paintings at the school fair.',
    exampleKo: '그 젊은 예술가는 학교 박람회에 그림을 전시했다.',
  ),
  _g(
    'scientist',
    '과학자',
    priority: 3,
    structureKo: 'scienc(과학) + ist(～하는 사람) = 과학자',
    parts: [
      {'form': 'scienc', 'role': 'root', 'meaning_ko': '과학'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('researcher', '연구자'), ('scholar', '학자')],
    ants: [('layperson', '일반인')],
    ex: 'A scientist explained how plants make food from sunlight.',
    exampleKo: '한 과학자가 식물이 햇빛으로 양분을 만드는 방법을 설명했다.',
  ),
  _g(
    'pianist',
    '피아니스트',
    priority: 3,
    structureKo: 'piano(피아노) + ist(～하는 사람) = 피아니스트',
    parts: [
      {'form': 'piano', 'role': 'root', 'meaning_ko': '피아노'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('musician', '음악가'), ('soloist', '독주자')],
    ants: [('beginner', '초보자')],
    ex: 'The pianist played a calm piece at the graduation ceremony.',
    exampleKo: '그 피아니스트는 졸업식에서 잔잔한 곡을 연주했다.',
  ),
  _g(
    'tourist',
    '관광객',
    priority: 3,
    structureKo: 'tour(여행) + ist(～하는 사람) = 관광객',
    parts: [
      {'form': 'tour', 'role': 'root', 'meaning_ko': '여행, 관광'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('traveler', '여행자'), ('visitor', '방문객')],
    ants: [('local', '현지인')],
    ex: 'Many tourists took photos in front of the old palace.',
    exampleKo: '많은 관광객이 옛 궁전 앞에서 사진을 찍었다.',
  ),
  _g(
    'dentist',
    '치과 의사',
    priority: 3,
    structureKo: 'dent(이) + ist(～하는 사람) = 치과 의사',
    parts: [
      {'form': 'dent', 'role': 'root', 'meaning_ko': '이'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('odontologist', '치과 의사'), ('surgeon', '외과 의사')],
    ants: [('patient', '환자')],
    ex: 'The dentist reminded students to brush twice a day.',
    exampleKo: '치과 의사는 학생들에게 하루 두 번 양치하라고 일렀다.',
  ),
  _g(
    'novelist',
    '소설가',
    priority: 3,
    structureKo: 'novel(소설) + ist(～하는 사람) = 소설가',
    parts: [
      {'form': 'novel', 'role': 'root', 'meaning_ko': '소설'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('writer', '작가'), ('author', '저자')],
    ants: [('reader', '독자')],
    ex: 'The novelist read a chapter from her new book.',
    exampleKo: '그 소설가는 새 책의 한 장을 낭독했다.',
  ),
  _g(
    'optimist',
    '낙관주의자',
    priority: 2,
    structureKo: 'optim(최선) + ist(～주의자) = 낙관주의자',
    parts: [
      {'form': 'optim', 'role': 'root', 'meaning_ko': '최선, 좋은 쪽'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～주의자'},
    ],
    syns: [('cheerful', '명랑한'), ('hopeful', '희망적인')],
    ants: [('pessimist', '비관주의자')],
    ex: 'As an optimist, he always looked for a bright side.',
    exampleKo: '낙관주의자로서 그는 항상 긍정적인 면을 찾았다.',
  ),
  _g(
    'specialist',
    '전문가',
    priority: 2,
    structureKo: 'special(특별한) + ist(～하는 사람) = 전문가',
    parts: [
      {'form': 'special', 'role': 'root', 'meaning_ko': '특별한, 전문의'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('expert', '전문가'), ('professional', '전문직 종사자')],
    ants: [('generalist', '다방면인 사람')],
    ex: 'A heart specialist visited our health class.',
    exampleKo: '심장 전문의가 우리 보건 수업에 방문했다.',
  ),
  _g(
    'journalist',
    '기자',
    priority: 2,
    structureKo: 'journal(일지·신문) + ist(～하는 사람) = 기자',
    parts: [
      {'form': 'journal', 'role': 'root', 'meaning_ko': '일지, 신문'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('reporter', '기자'), ('correspondent', '특파원')],
    ants: [('source', '정보 제공자')],
    ex: 'The journalist interviewed students about the science project.',
    exampleKo: '그 기자는 과학 프로젝트에 대해 학생들을 인터뷰했다.',
  ),
  _g(
    'biologist',
    '생물학자',
    priority: 2,
    structureKo: 'bio(생명) + log(학문) + ist(～하는 사람) = 생물학자',
    parts: [
      {'form': 'bio', 'role': 'root', 'meaning_ko': '생명'},
      {'form': 'log', 'role': 'root', 'meaning_ko': '학문'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('naturalist', '자연 연구자'), ('zoologist', '동물학자')],
    ants: [('nonscientist', '비과학자')],
    ex: 'The biologist showed us cells under a microscope.',
    exampleKo: '그 생물학자는 현미경으로 세포를 보여 주었다.',
  ),
  _g(
    'chemist',
    '화학자',
    priority: 2,
    structureKo: 'chem(화학) + ist(～하는 사람) = 화학자',
    parts: [
      {'form': 'chem', 'role': 'root', 'meaning_ko': '화학'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('pharmacist', '약사'), ('analyst', '분석가')],
    ants: [('student', '학생')],
    ex: 'A chemist tested the water sample for harmful metals.',
    exampleKo: '한 화학자가 수질 시료에서 유해 금속을 검사했다.',
  ),
  _g(
    'violinist',
    '바이올리니스트',
    priority: 2,
    structureKo: 'violin(바이올린) + ist(～하는 사람) = 바이올리니스트',
    parts: [
      {'form': 'violin', 'role': 'root', 'meaning_ko': '바이올린'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('soloist', '독주자'), ('musician', '음악가')],
    ants: [('nonmusician', '비음악가')],
    ex: 'The violinist tuned her instrument before the concert.',
    exampleKo: '그 바이올리니스트는 콘서트 전에 악기를 조율했다.',
  ),
  _g(
    'realist',
    '현실주의자',
    priority: 1,
    structureKo: 'real(현실) + ist(～주의자) = 현실주의자',
    parts: [
      {'form': 'real', 'role': 'root', 'meaning_ko': '현실'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～주의자'},
    ],
    syns: [('pragmatist', '실용주의자'), ('pragmatic', '실용적인')],
    ants: [('idealist', '이상주의자'), ('dreamer', '몽상가')],
    ex: 'She is a realist who plans with limited time and money.',
    exampleKo: '그녀는 시간과 돈이 한정된 상황에서 계획하는 현실주의자다.',
  ),
  _g(
    'idealist',
    '이상주의자',
    priority: 1,
    structureKo: 'ideal(이상) + ist(～주의자) = 이상주의자',
    parts: [
      {'form': 'ideal', 'role': 'root', 'meaning_ko': '이상'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～주의자'},
    ],
    syns: [('visionary', '몽상가'), ('utopian', '유토피아적 사상가')],
    ants: [('realist', '현실주의자'), ('cynic', '냉소가')],
    ex: 'The idealist believed schools could change society.',
    exampleKo: '그 이상주의자는 학교가 사회를 바꿀 수 있다고 믿었다.',
  ),
  _g(
    'feminist',
    '여성주의자',
    priority: 1,
    structureKo: 'femin(여성) + ist(～주의자) = 여성주의자',
    parts: [
      {'form': 'femin', 'role': 'root', 'meaning_ko': '여성'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～주의자'},
    ],
    syns: [('activist', '활동가'), ('advocate', '옹호자')],
    ants: [('sexist', '성차별주의자')],
    ex: 'The feminist speaker discussed fair chances for all students.',
    exampleKo: '그 여성주의 연사는 모든 학생의 공정한 기회를 이야기했다.',
  ),
  _g(
    'economist',
    '경제학자',
    priority: 1,
    structureKo: 'econom(경제) + ist(～하는 사람) = 경제학자',
    parts: [
      {'form': 'econom', 'role': 'root', 'meaning_ko': '경제'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('analyst', '분석가'), ('planner', '기획자')],
    ants: [('consumer', '소비자')],
    ex: 'An economist explained why prices rose last year.',
    exampleKo: '한 경제학자가 작년 물가가 오른 이유를 설명했다.',
  ),
  _g(
    'strategist',
    '전략가',
    priority: 1,
    structureKo: 'strateg(전략) + ist(～하는 사람) = 전략가',
    parts: [
      {'form': 'strateg', 'role': 'root', 'meaning_ko': '전략'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('planner', '기획자'), ('tactician', '전술가')],
    ants: [('improviser', '즉흥가')],
    ex: 'The team strategist drew a plan for the debate finals.',
    exampleKo: '팀 전략가는 토론 결승을 위한 계획을 그렸다.',
  ),
  _g(
    'pacifist',
    '평화주의자',
    priority: 1,
    structureKo: 'pac(평화) + ist(～주의자) = 평화주의자',
    parts: [
      {'form': 'pac', 'role': 'root', 'meaning_ko': '평화'},
      {'form': 'ist', 'role': 'suffix', 'meaning_ko': '～주의자'},
    ],
    syns: [('peacemaker', '평화 중재자'), ('mediator', '중재자')],
    ants: [('militarist', '군국주의자'), ('aggressor', '침략자')],
    ex: 'The pacifist wrote an essay against solving problems with violence.',
    exampleKo: '그 평화주의자는 폭력으로 문제를 해결하는 것에 반대하는 글을 썼다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'artist': _ClozeCfg(
    blank: 'artist',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'artist'},
  ),
  'scientist': _ClozeCfg(
    blank: 'scientist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'scientist'},
  ),
  'pianist': _ClozeCfg(
    blank: 'pianist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pianist'},
  ),
  'tourist': _ClozeCfg(
    blank: 'tourists',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'tourist'},
  ),
  'dentist': _ClozeCfg(
    blank: 'dentist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dentist'},
  ),
  'novelist': _ClozeCfg(
    blank: 'novelist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'novelist'},
  ),
  'optimist': _ClozeCfg(
    blank: 'optimist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'optimist'},
  ),
  'specialist': _ClozeCfg(
    blank: 'specialist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'specialist'},
  ),
  'journalist': _ClozeCfg(
    blank: 'journalist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'journalist'},
  ),
  'biologist': _ClozeCfg(
    blank: 'biologist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'biologist'},
  ),
  'chemist': _ClozeCfg(
    blank: 'chemist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'chemist'},
  ),
  'violinist': _ClozeCfg(
    blank: 'violinist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'violinist'},
  ),
  'realist': _ClozeCfg(
    blank: 'realist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'realist'},
  ),
  'idealist': _ClozeCfg(
    blank: 'idealist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'idealist'},
  ),
  'feminist': _ClozeCfg(
    blank: 'feminist',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'feminist'},
  ),
  'economist': _ClozeCfg(
    blank: 'economist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'economist'},
  ),
  'strategist': _ClozeCfg(
    blank: 'strategist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'strategist'},
  ),
  'pacifist': _ClozeCfg(
    blank: 'pacifist',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pacifist'},
  ),
};