// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ance/-ence 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ance/-ence 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ance / -ence',
      'meaning_ko': '상태·성질·행위 명사',
      'note_ko':
          "-ance/-ence는 형용사·동사 어간 뒤에 붙어 상태·성질·행위를 나타내는 명사를 만듭니다. "
          'important→importance(중요함), differ→difference(차이), exist→existence(존재)처럼 '
          '추상적인 개념을 명사로 바꿀 때 쓰이며, 철자는 -ance와 -ence 두 가지로 나뉩니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ance',
        'grade': 'middle',
        'name_ko': '-ance/-ence 접미어',
        'name_en': 'Suffix -ance/-ence',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ance_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ance/-ence suffix groups to $path');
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
    'importance',
    '중요함',
    priority: 3,
    structureKo: 'important(중요한) + ance(상태) = 중요함',
    parts: [
      {'form': 'important', 'role': 'root', 'meaning_ko': '중요한'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('significance', '중요성'), ('value', '가치')],
    ants: [('triviality', '사소함')],
    ex: 'Teachers explained the importance of reading every day.',
    exampleKo: '선생님들은 매일 읽기의 중요함을 설명했다.',
  ),
  _g(
    'difference',
    '차이',
    priority: 3,
    structureKo: 'differ(다르다) + ence(상태) = 차이',
    parts: [
      {'form': 'differ', 'role': 'root', 'meaning_ko': '다르다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('distinction', '차별'), ('gap', '격차')],
    ants: [('similarity', '유사함')],
    ex: 'Can you tell the difference between these two pictures?',
    exampleKo: '이 두 그림의 차이를 알 수 있니?',
  ),
  _g(
    'confidence',
    '자신감',
    priority: 3,
    structureKo: 'confident(자신 있는) + ence(상태) = 자신감',
    parts: [
      {'form': 'confident', 'role': 'root', 'meaning_ko': '자신 있는'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('self-assurance', '자신'), ('trust', '신뢰')],
    ants: [('doubt', '의심')],
    ex: 'Hard work slowly built her confidence before the exam.',
    exampleKo: '노력이 시험 전 그녀의 자신감을 천천히 키웠다.',
  ),
  _g(
    'distance',
    '거리',
    priority: 3,
    structureKo: 'distant(먼) + ance(상태) = 거리',
    parts: [
      {'form': 'distant', 'role': 'root', 'meaning_ko': '먼'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('length', '길이'), ('span', '간격')],
    ants: [('closeness', '가까움')],
    ex: 'We measured the distance from home to school on the map.',
    exampleKo: '우리는 지도에서 집에서 학교까지의 거리를 재었다.',
  ),
  _g(
    'balance',
    '균형',
    priority: 3,
    structureKo: 'balanc(균형) + ance(상태) = 균형',
    parts: [
      {'form': 'balanc', 'role': 'root', 'meaning_ko': '균형'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('stability', '안정'), ('equilibrium', '평형')],
    ants: [('imbalance', '불균형')],
    ex: 'Good balance helps you ride a bike without falling.',
    exampleKo: '좋은 균형이 자전거를 넘어지지 않고 탈 수 있게 해 준다.',
  ),
  _g(
    'performance',
    '수행, 공연',
    priority: 3,
    structureKo: 'perform(수행하다) + ance(행위) = 수행·공연',
    parts: [
      {'form': 'perform', 'role': 'root', 'meaning_ko': '수행하다'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('show', '공연'), ('execution', '실행')],
    ants: [('failure', '실패')],
    ex: 'The band gave an amazing performance at the school festival.',
    exampleKo: '밴드는 학교 축제에서 놀라운 공연을 선보였다.',
  ),
  _g(
    'existence',
    '존재',
    priority: 2,
    structureKo: 'exist(존재하다) + ence(상태) = 존재',
    parts: [
      {'form': 'exist', 'role': 'root', 'meaning_ko': '존재하다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('being', '존재'), ('presence', '있음')],
    ants: [('nonexistence', '부재')],
    ex: 'Scientists debate the existence of life on other planets.',
    exampleKo: '과학자들은 다른 행성에 생명체의 존재를 논쟁한다.',
  ),
  _g(
    'patience',
    '인내',
    priority: 2,
    structureKo: 'patient(참을성 있는) + ence(상태) = 인내',
    parts: [
      {'form': 'patient', 'role': 'root', 'meaning_ko': '참을성 있는'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('endurance', '인내'), ('forbearance', '참음')],
    ants: [('impatience', '조급함')],
    ex: 'Fishing requires a lot of patience on quiet afternoons.',
    exampleKo: '낚시는 조용한 오후에 많은 인내를 필요로 한다.',
  ),
  _g(
    'evidence',
    '증거',
    priority: 2,
    structureKo: 'evident(명백한) + ence(상태) = 증거',
    parts: [
      {'form': 'evident', 'role': 'root', 'meaning_ko': '명백한'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('proof', '증명'), ('testimony', '증언')],
    ants: [('speculation', '추측')],
    ex: 'The detective gathered evidence from the crime scene.',
    exampleKo: '형사는 범죄 현장에서 증거를 수집했다.',
  ),
  _g(
    'tolerance',
    '관용, 허용',
    priority: 2,
    structureKo: 'toler(참다) + ance(성질) = 관용',
    parts: [
      {'form': 'toler', 'role': 'root', 'meaning_ko': '참다'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('acceptance', '수용'), ('open-mindedness', '개방성')],
    ants: [('intolerance', '편협함')],
    ex: 'Our class learned about tolerance for different opinions.',
    exampleKo: '우리 반은 다른 의견에 대한 관용을 배웠다.',
  ),
  _g(
    'independence',
    '독립',
    priority: 2,
    structureKo: 'independ(독립적인) + ence(상태) = 독립',
    parts: [
      {'form': 'independ', 'role': 'root', 'meaning_ko': '독립적인'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('freedom', '자유'), ('autonomy', '자율')],
    ants: [('dependence', '의존')],
    ex: 'Financial independence is a goal for many young adults.',
    exampleKo: '경제적 독립은 많은 청년들의 목표이다.',
  ),
  _g(
    'reference',
    '참고, 언급',
    priority: 2,
    structureKo: 'refer(가리키다) + ence(행위) = 참고',
    parts: [
      {'form': 'refer', 'role': 'root', 'meaning_ko': '가리키다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('citation', '인용'), ('mention', '언급')],
    ants: [('omission', '생략')],
    ex: 'Please include a reference to the source in your essay.',
    exampleKo: '에세이에 출처에 대한 참고를 포함해 주세요.',
  ),
  _g(
    'maintenance',
    '유지, 정비',
    priority: 1,
    structureKo: 'maintain(유지하다) + ance(행위) = 유지·정비',
    parts: [
      {'form': 'maintain', 'role': 'root', 'meaning_ko': '유지하다'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('upkeep', '유지'), ('care', '관리')],
    ants: [('neglect', '방치')],
    ex: 'Regular maintenance keeps the old bicycle running safely.',
    exampleKo: '정기적인 정비가 낡은 자전거를 안전하게 달리게 한다.',
  ),
  _g(
    'attendance',
    '출석',
    priority: 1,
    structureKo: 'attend(참석하다) + ance(행위) = 출석',
    parts: [
      {'form': 'attend', 'role': 'root', 'meaning_ko': '참석하다'},
      {'form': 'ance', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('presence', '참석'), ('participation', '참여')],
    ants: [('absence', '결석')],
    ex: 'Perfect attendance earned him a certificate at graduation.',
    exampleKo: '완벽한 출석이 그에게 졸업식에서 상장을 안겨 주었다.',
  ),
  _g(
    'consequence',
    '결과',
    priority: 1,
    structureKo: 'consequ(뒤따르는) + ence(결과) = 결과',
    parts: [
      {'form': 'consequ', 'role': 'root', 'meaning_ko': '뒤따르는'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·결과'},
    ],
    syns: [('result', '결과'), ('outcome', '성과')],
    ants: [('cause', '원인')],
    ex: 'Breaking the rules had a serious consequence for the team.',
    exampleKo: '규칙을 어긴 것은 팀에게 심각한 결과를 가져왔다.',
  ),
  _g(
    'interference',
    '간섭',
    priority: 1,
    structureKo: 'interfer(방해하다) + ence(행위) = 간섭',
    parts: [
      {'form': 'interfer', 'role': 'root', 'meaning_ko': '방해하다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '행위·결과'},
    ],
    syns: [('meddling', '참견'), ('obstruction', '방해')],
    ants: [('assistance', '도움')],
    ex: 'Phone interference disrupted the radio broadcast.',
    exampleKo: '전화 간섭이 라디오 방송을 방해했다.',
  ),
  _g(
    'absence',
    '부재, 결석',
    priority: 1,
    structureKo: 'abs(없는) + ence(상태) = 부재',
    parts: [
      {'form': 'abs', 'role': 'root', 'meaning_ko': '없는'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('lack', '부족'), ('nonattendance', '불참')],
    ants: [('presence', '존재')],
    ex: 'His absence from class was explained by a doctor\'s note.',
    exampleKo: '그의 수업 결석은 의사 소견서로 설명되었다.',
  ),
  _g(
    'preference',
    '선호',
    priority: 1,
    structureKo: 'prefer(선호하다) + ence(상태) = 선호',
    parts: [
      {'form': 'prefer', 'role': 'root', 'meaning_ko': '선호하다'},
      {'form': 'ence', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('choice', '선택'), ('liking', '호감')],
    ants: [('aversion', '혐오')],
    ex: 'She stated her preference for tea over coffee.',
    exampleKo: '그녀는 커피보다 차를 선호한다고 말했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'importance': _ClozeCfg(
    blank: 'importance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'importance'},
  ),
  'difference': _ClozeCfg(
    blank: 'difference',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'difference'},
  ),
  'confidence': _ClozeCfg(
    blank: 'confidence',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'confidence'},
  ),
  'distance': _ClozeCfg(
    blank: 'distance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'distance'},
  ),
  'balance': _ClozeCfg(
    blank: 'balance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'balance'},
  ),
  'performance': _ClozeCfg(
    blank: 'performance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'performance'},
  ),
  'existence': _ClozeCfg(
    blank: 'existence',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'existence'},
  ),
  'patience': _ClozeCfg(
    blank: 'patience',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'patience'},
  ),
  'evidence': _ClozeCfg(
    blank: 'evidence',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'evidence'},
  ),
  'tolerance': _ClozeCfg(
    blank: 'tolerance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'singular',
    },
    extraForms: {'past': 'tolerance'},
  ),
  'independence': _ClozeCfg(
    blank: 'independence',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'independence'},
  ),
  'reference': _ClozeCfg(
    blank: 'reference',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'reference'},
  ),
  'maintenance': _ClozeCfg(
    blank: 'maintenance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'maintenance'},
  ),
  'attendance': _ClozeCfg(
    blank: 'attendance',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'attendance'},
  ),
  'consequence': _ClozeCfg(
    blank: 'consequence',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'consequence'},
  ),
  'interference': _ClozeCfg(
    blank: 'interference',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'interference'},
  ),
  'absence': _ClozeCfg(
    blank: 'absence',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'absence'},
  ),
  'preference': _ClozeCfg(
    blank: 'preference',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'preference'},
  ),
};