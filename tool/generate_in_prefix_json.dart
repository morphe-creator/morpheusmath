// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 in-/im-/il-/ir- 접두어(부정) 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 in- 접두어(부정) — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'in- / im- / il- / ir-',
      'meaning_ko': '아닌, 없는 / 부정',
      'note_ko':
          "in-(부정)은 'not / without'의 뜻으로, possible→impossible(불가능한), "
          'legal→illegal(불법의), regular→irregular(불규칙한)처럼 뒤 단어를 부정합니다. '
          'm, l, r 앞에서는 im-, il-, ir-로 형태가 바뀝니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_in',
        'grade': 'middle',
        'name_ko': 'in- 접두어 (부정)',
        'name_en': 'Prefix in- (not)',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_in_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} in- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {'imbalance'};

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
    'impossible',
    '불가능한',
    structureKo: 'im(아닌) + possible(가능한) = 불가능한',
    parts: [
      {'form': 'im', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'possible', 'role': 'root', 'meaning_ko': '가능한'},
    ],
    syns: [('unachievable', '달성 불가능한'), ('cannot be done', '할 수 없는')],
    ants: [('possible', '가능한'), ('feasible', '실현 가능한')],
    ex: 'It is impossible to finish the project in one hour.',
    exampleKo: '한 시간 안에 그 프로젝트를 끝내는 것은 불가능하다.',
  ),
  _g(
    'incorrect',
    '틀린, 부정확한',
    structureKo: 'in(아닌) + correct(맞는) = 틀린',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'correct', 'role': 'root', 'meaning_ko': '맞는'},
    ],
    syns: [('wrong', '틀린'), ('inaccurate', '부정확한')],
    ants: [('correct', '맞는'), ('right', '옳은'), ('accurate', '정확한')],
    ex: 'Three students gave incorrect answers on the quiz.',
    exampleKo: '세 학생이 퀴즈에서 틀린 답을 냈다.',
  ),
  _g(
    'incomplete',
    '불완전한, 미완성의',
    structureKo: 'in(아닌) + complete(완전한) = 불완전한',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'complete', 'role': 'root', 'meaning_ko': '완전한'},
    ],
    syns: [('unfinished', '미완성의'), ('partial', '부분적인')],
    ants: [('complete', '완전한'), ('finished', '완성된')],
    ex: 'Submitting incomplete homework may lower your grade.',
    exampleKo: '미완성 숙제를 제출하면 성적이 낮아질 수 있다.',
  ),
  _g(
    'independent',
    '독립적인',
    structureKo: 'in(아닌) + dependent(의존하는) = 독립적인',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'dependent', 'role': 'root', 'meaning_ko': '의존하는'},
    ],
    syns: [('self-reliant', '자립하는'), ('free', '자유로운'), ('autonomous', '자율적인')],
    ants: [('dependent', '의존하는'), ('reliant', '의지하는')],
    ex: 'Teenagers learn to make independent decisions.',
    exampleKo: '청소년들은 독립적인 결정을 내는 법을 배운다.',
  ),
  _g(
    'invisible',
    '보이지 않는',
    structureKo: 'in(아닌) + visible(보이는) = 보이지 않는',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'visible', 'role': 'root', 'meaning_ko': '보이는'},
    ],
    syns: [('unseen', '보이지 않는'), ('hidden', '숨겨진')],
    ants: [('visible', '보이는'), ('clear', '뚜렷한')],
    ex: 'Dust mites are nearly invisible to the naked eye.',
    exampleKo: '집먼지진드기는 육안으로 거의 보이지 않는다.',
  ),
  _g(
    'informal',
    '비공식의, 격식 없는',
    structureKo: 'in(아닌) + formal(공식의) = 비공식의',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'formal', 'role': 'root', 'meaning_ko': '공식의'},
    ],
    syns: [('casual', '격식 없는'), ('relaxed', '편안한')],
    ants: [('formal', '공식의'), ('official', '공식적인')],
    ex: 'Friday is an informal dress day at our school.',
    exampleKo: '금요일은 우리 학교의 비공식 복장 날이다.',
  ),
  _g(
    'inactive',
    '비활성의, 활동하지 않는',
    structureKo: 'in(아닌) + active(활동하는) = 비활성의',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'active', 'role': 'root', 'meaning_ko': '활동하는'},
    ],
    syns: [('idle', '유휴의'), ('dormant', '휴면의')],
    ants: [('active', '활동적인'), ('busy', '바쁜')],
    ex: 'The app deletes inactive accounts after six months.',
    exampleKo: '그 앱은 6개월 동안 비활성 계정을 삭제한다.',
  ),
  _g(
    'inaccurate',
    '부정확한',
    structureKo: 'in(아닌) + accurate(정확한) = 부정확한',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'accurate', 'role': 'root', 'meaning_ko': '정확한'},
    ],
    syns: [('wrong', '틀린'), ('incorrect', '부정확한')],
    ants: [('accurate', '정확한'), ('precise', '정밀한')],
    ex: 'Inaccurate weather data can mislead travelers.',
    exampleKo: '부정확한 기상 데이터는 여행자를 오도할 수 있다.',
  ),
  _g(
    'illegal',
    '불법의',
    structureKo: 'il(아닌) + legal(합법의) = 불법의',
    parts: [
      {'form': 'il', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'legal', 'role': 'root', 'meaning_ko': '합법의'},
    ],
    syns: [('unlawful', '불법의'), ('against the law', '법에 어긋나는')],
    ants: [('legal', '합법의'), ('lawful', '법적인')],
    ex: 'It is illegal to cross the street on a red light.',
    exampleKo: '빨간 불에 길을 건너는 것은 불법이다.',
  ),
  _g(
    'irregular',
    '불규칙한',
    structureKo: 'ir(아닌) + regular(규칙적인) = 불규칙한',
    parts: [
      {'form': 'ir', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'regular', 'role': 'root', 'meaning_ko': '규칙적인'},
    ],
    syns: [('uneven', '고르지 않은'), ('unpredictable', '예측 불가한')],
    ants: [('regular', '규칙적인'), ('steady', '꾸준한')],
    ex: 'His irregular sleep schedule made him tired in class.',
    exampleKo: '불규칙한 수면 일정 때문에 수업 시간에 피곤했다.',
  ),
  _g(
    'immature',
    '미성숙한',
    structureKo: 'im(아닌) + mature(성숙한) = 미성숙한',
    parts: [
      {'form': 'im', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'mature', 'role': 'root', 'meaning_ko': '성숙한'},
    ],
    syns: [('childish', '유치한'), ('undeveloped', '미발달한')],
    ants: [('mature', '성숙한'), ('grown-up', '어른스러운')],
    ex: 'Laughing at others is an immature response.',
    exampleKo: '다른 사람을 비웃는 것은 미성숙한 반응이다.',
  ),
  _g(
    'impatient',
    '참을성 없는',
    structureKo: 'im(아닌) + patient(참을성 있는) = 참을성 없는',
    parts: [
      {'form': 'im', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'patient', 'role': 'root', 'meaning_ko': '참을성 있는'},
    ],
    syns: [('restless', '조급한'), ('eager', '성급한')],
    ants: [('patient', '참을성 있는'), ('calm', '차분한')],
    ex: 'Impatient drivers honked in the traffic jam.',
    exampleKo: '참을성 없는 운전자들이 교통 체증에서 경적을 울렸다.',
  ),
  _g(
    'impolite',
    '무례한',
    structureKo: 'im(아닌) + polite(예의 바른) = 무례한',
    parts: [
      {'form': 'im', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'polite', 'role': 'root', 'meaning_ko': '예의 바른'},
    ],
    syns: [('rude', '무례한'), ('discourteous', '예의 없는')],
    ants: [('polite', '예의 바른'), ('courteous', '공손한')],
    ex: 'It is impolite to interrupt someone while they speak.',
    exampleKo: '누군가 말하는 중에 끼어드는 것은 무례하다.',
  ),
  _g(
    'imbalance',
    '불균형',
    structureKo: 'im(아닌) + balance(균형) = 불균형',
    parts: [
      {'form': 'im', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'balance', 'role': 'root', 'meaning_ko': '균형'},
    ],
    syns: [('unevenness', '불균형'), ('instability', '불안정')],
    ants: [('balance', '균형'), ('harmony', '조화')],
    ex: 'Too much screen time can cause an imbalance in daily habits.',
    exampleKo: '과도한 스크린 타임은 일상 습관의 불균형을 일으킬 수 있다.',
  ),
  _g(
    'inexpensive',
    '저렴한',
    structureKo: 'in(아닌) + expensive(비싼) = 비싸지 않은 = 저렴한',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'expensive', 'role': 'root', 'meaning_ko': '비싼'},
    ],
    syns: [('cheap', '저렴한'), ('affordable', '감당 가능한')],
    ants: [('expensive', '비싼'), ('costly', '값비싼')],
    ex: 'We found an inexpensive cafe near the library.',
    exampleKo: '우리는 도서관 근처에서 저렴한 카페를 찾았다.',
  ),
  _g(
    'inconvenient',
    '불편한',
    structureKo: 'in(아닌) + convenient(편리한) = 불편한',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'convenient', 'role': 'root', 'meaning_ko': '편리한'},
    ],
    syns: [('awkward', '곤란한'), ('troublesome', '번거로운')],
    ants: [('convenient', '편리한'), ('handy', '간편한')],
    ex: 'The meeting time was inconvenient for many students.',
    exampleKo: '회의 시간이 많은 학생들에게 불편했다.',
  ),
  _g(
    'indefinite',
    '무기한의, 불명확한',
    structureKo: 'in(아닌) + definite(명확한) = 불명확한, 무기한의',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'definite', 'role': 'root', 'meaning_ko': '명확한'},
    ],
    syns: [('unclear', '불분명한'), ('open-ended', '기한 없는')],
    ants: [('definite', '명확한'), ('fixed', '정해진')],
    ex: 'The team faced an indefinite delay due to heavy snow.',
    exampleKo: '팀은 폭설로 무기한 지연에 직면했다.',
  ),
  _g(
    'insignificant',
    '중요하지 않은, 하찮은',
    structureKo: 'in(아닌) + significant(중요한) = 중요하지 않은',
    parts: [
      {'form': 'in', 'role': 'prefix', 'meaning_ko': '아닌'},
      {'form': 'significant', 'role': 'root', 'meaning_ko': '중요한'},
    ],
    syns: [('unimportant', '중요하지 않은'), ('minor', '사소한'), ('trivial', '하찮은')],
    ants: [('significant', '중요한'), ('major', '주요한'), ('important', '중요한')],
    ex: 'Do not worry about insignificant spelling mistakes in drafts.',
    exampleKo: '초안의 사소한 철자 실수는 걱정하지 마세요.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'impossible': _ClozeCfg(
    blank: 'impossible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'impossible'},
  ),
  'incorrect': _ClozeCfg(
    blank: 'incorrect',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'incorrect'},
  ),
  'incomplete': _ClozeCfg(
    blank: 'incomplete',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'incomplete'},
  ),
  'independent': _ClozeCfg(
    blank: 'independent',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'independent'},
  ),
  'invisible': _ClozeCfg(
    blank: 'invisible',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'invisible'},
  ),
  'informal': _ClozeCfg(
    blank: 'informal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'informal'},
  ),
  'inactive': _ClozeCfg(
    blank: 'inactive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'inactive'},
  ),
  'inaccurate': _ClozeCfg(
    blank: 'Inaccurate',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inaccurate'},
  ),
  'illegal': _ClozeCfg(
    blank: 'illegal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'illegal'},
  ),
  'irregular': _ClozeCfg(
    blank: 'irregular',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'irregular'},
  ),
  'immature': _ClozeCfg(
    blank: 'immature',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'immature'},
  ),
  'impatient': _ClozeCfg(
    blank: 'Impatient',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'impatient'},
  ),
  'impolite': _ClozeCfg(
    blank: 'impolite',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'impolite'},
  ),
  'imbalance': _ClozeCfg(
    blank: 'imbalance',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'imbalance'},
  ),
  'inexpensive': _ClozeCfg(
    blank: 'inexpensive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'inexpensive'},
  ),
  'inconvenient': _ClozeCfg(
    blank: 'inconvenient',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'inconvenient'},
  ),
  'indefinite': _ClozeCfg(
    blank: 'indefinite',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'indefinite'},
  ),
  'insignificant': _ClozeCfg(
    blank: 'insignificant',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'insignificant'},
  ),
};