// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ity/-ty 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ity/-ty 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ity / -ty',
      'meaning_ko': '성질·상태 명사',
      'note_ko':
          "-ity/-ty는 형용사·동사 어간 뒤에 붙어 '그 성질·상태'를 나타내는 명사를 만듭니다. "
          'active→activity(활동), able→ability(능력), popular→popularity(인기), liber→liberty(자유)처럼 '
          '추상적인 성질·상태를 명사로 바꿀 때 쓰이며, 철자는 -ity와 -ty 두 가지로 나뉩니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ity',
        'grade': 'middle',
        'name_ko': '-ity/-ty 접미어',
        'name_en': 'Suffix -ity/-ty',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ity_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ity/-ty suffix groups to $path');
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
    'activity',
    '활동',
    priority: 3,
    structureKo: 'active(활동적인) + ity(상태) = 활동',
    parts: [
      {'form': 'activ', 'role': 'root', 'meaning_ko': '활동적인'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('action', '행동'), ('event', '행사')],
    ants: [('inactivity', '무활동')],
    ex: 'After-school activity clubs meet every Tuesday afternoon.',
    exampleKo: '방과 후 활동 동아리는 매주 화요일 오후에 모인다.',
  ),
  _g(
    'ability',
    '능력',
    priority: 3,
    structureKo: 'able(할 수 있는) + ity(상태) = 능력',
    parts: [
      {'form': 'abil', 'role': 'root', 'meaning_ko': '할 수 있는'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('skill', '기술'), ('talent', '재능')],
    ants: [('inability', '무능력')],
    ex: 'Her ability to solve puzzles impressed the whole class.',
    exampleKo: '퍼즐을 푸는 그녀의 능력은 반 전체를 놀라게 했다.',
  ),
  _g(
    'quality',
    '질, 품질',
    priority: 3,
    structureKo: 'qual(질) + ity(상태) = 품질',
    parts: [
      {'form': 'qual', 'role': 'root', 'meaning_ko': '질'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('standard', '기준'), ('excellence', '우수함')],
    ants: [('inferiority', '열등')],
    ex: 'Teachers check the quality of each science project before grading.',
    exampleKo: '선생님들은 채점 전에 각 과학 프로젝트의 품질을 확인한다.',
  ),
  _g(
    'reality',
    '현실',
    priority: 3,
    structureKo: 'real(실제의) + ity(상태) = 현실',
    parts: [
      {'form': 'real', 'role': 'root', 'meaning_ko': '실제의'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('truth', '진실'), ('fact', '사실')],
    ants: [('fantasy', '환상')],
    ex: 'The documentary showed the harsh reality of life in the desert.',
    exampleKo: '그 다큐멘터리는 사막에서의 삶의 가혹한 현실을 보여 주었다.',
  ),
  _g(
    'possibility',
    '가능성',
    priority: 3,
    structureKo: 'possible(가능한) + ity(상태) = 가능성',
    parts: [
      {'form': 'possibil', 'role': 'root', 'meaning_ko': '가능한'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('chance', '기회'), ('option', '선택')],
    ants: [('impossibility', '불가능')],
    ex: 'There is a real possibility that our team will reach the finals.',
    exampleKo: '우리 팀이 결승에 갈 가능성은 충분히 있다.',
  ),
  _g(
    'popularity',
    '인기',
    priority: 3,
    structureKo: 'popular(인기 있는) + ity(상태) = 인기',
    parts: [
      {'form': 'popular', 'role': 'root', 'meaning_ko': '인기 있는'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('fame', '명성'), ('appeal', '매력')],
    ants: [('unpopularity', '인기 없음')],
    ex: 'The singer gained popularity after her song went viral online.',
    exampleKo: '그 가수는 노래가 온라인에서 퍼진 뒤 인기를 얻었다.',
  ),
  _g(
    'creativity',
    '창의성',
    priority: 2,
    structureKo: 'creative(창의적인) + ity(상태) = 창의성',
    parts: [
      {'form': 'creativ', 'role': 'root', 'meaning_ko': '창의적인'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('imagination', '상상력'), ('originality', '독창성')],
    ants: [('conventionality', '전통적임')],
    ex: 'The art teacher praised the creativity shown in every poster.',
    exampleKo: '미술 선생님은 모든 포스터에 드러난 창의성을 칭찬했다.',
  ),
  _g(
    'responsibility',
    '책임',
    priority: 2,
    structureKo: 'responsible(책임 있는) + ity(상태) = 책임',
    parts: [
      {'form': 'responsibil', 'role': 'root', 'meaning_ko': '책임 있는'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('duty', '의무'), ('obligation', '의무')],
    ants: [('irresponsibility', '무책임')],
    ex: 'Taking care of the class pet is a big responsibility for one student.',
    exampleKo: '반 애완동물을 돌보는 것은 한 학생에게 큰 책임이다.',
  ),
  _g(
    'curiosity',
    '호기심',
    priority: 2,
    structureKo: 'curious(호기심 많은) + ity(상태) = 호기심',
    parts: [
      {'form': 'curios', 'role': 'root', 'meaning_ko': '호기심 많은'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('interest', '흥미'), ('inquisitiveness', '탐구심')],
    ants: [('apathy', '무관심')],
    ex: 'His curiosity about space led him to join the astronomy club.',
    exampleKo: '우주에 대한 그의 호기심은 천문 동아리 가입으로 이어졌다.',
  ),
  _g(
    'productivity',
    '생산성',
    priority: 2,
    structureKo: 'productive(생산적인) + ity(상태) = 생산성',
    parts: [
      {'form': 'productiv', 'role': 'root', 'meaning_ko': '생산적인'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('efficiency', '효율'), ('output', '산출')],
    ants: [('unproductivity', '비생산')],
    ex: 'A quiet study room improved the productivity of our group work.',
    exampleKo: '조용한 스터디룸이 우리 모둠 과제의 생산성을 높였다.',
  ),
  _g(
    'liberty',
    '자유',
    priority: 2,
    structureKo: 'liber(자유로운) + ty(상태) = 자유',
    parts: [
      {'form': 'liber', 'role': 'root', 'meaning_ko': '자유로운'},
      {'form': 'ty', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('freedom', '자유'), ('independence', '독립')],
    ants: [('captivity', '억류')],
    ex: 'The statue in the park stands for liberty and justice.',
    exampleKo: '공원의 그 조각상은 자유와 정의를 상징한다.',
  ),
  _g(
    'equality',
    '평등',
    priority: 2,
    structureKo: 'equal(같은) + ity(상태) = 평등',
    parts: [
      {'form': 'equal', 'role': 'root', 'meaning_ko': '같은'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('fairness', '공정'), ('parity', '동등')],
    ants: [('inequality', '불평등')],
    ex: 'Students debated equality in school rules during civics class.',
    exampleKo: '학생들은 시민 수업 시간에 학교 규칙의 평등에 대해 토론했다.',
  ),
  _g(
    'complexity',
    '복잡성',
    priority: 1,
    structureKo: 'complex(복잡한) + ity(상태) = 복잡성',
    parts: [
      {'form': 'complex', 'role': 'root', 'meaning_ko': '복잡한'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('intricacy', '난해함'), ('complication', '복잡함')],
    ants: [('simplicity', '단순함')],
    ex: 'The complexity of the math problem made several students ask for help.',
    exampleKo: '그 수학 문제의 복잡성 때문에 여러 학생이 도움을 요청했다.',
  ),
  _g(
    'diversity',
    '다양성',
    priority: 1,
    structureKo: 'diverse(다양한) + ity(상태) = 다양성',
    parts: [
      {'form': 'divers', 'role': 'root', 'meaning_ko': '다양한'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('variety', '다양함'), ('range', '범위')],
    ants: [('uniformity', '균일함')],
    ex: 'Our school celebrates diversity through a cultural food festival.',
    exampleKo: '우리 학교는 문화 음식 축제를 통해 다양성을 기린다.',
  ),
  _g(
    'sensitivity',
    '민감성, 감수성',
    priority: 1,
    structureKo: 'sensitive(민감한) + ity(상태) = 민감성',
    parts: [
      {'form': 'sensitiv', 'role': 'root', 'meaning_ko': '민감한'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('awareness', '인식'), ('responsiveness', '반응성')],
    ants: [('insensitivity', '둔감함')],
    ex: 'She showed sensitivity when her friend talked about a hard day.',
    exampleKo: '친구가 힘든 하루에 대해 말할 때 그녀는 감수성을 보였다.',
  ),
  _g(
    'mobility',
    '이동성, 기동성',
    priority: 1,
    structureKo: 'mobile(이동 가능한) + ity(상태) = 이동성',
    parts: [
      {'form': 'mobil', 'role': 'root', 'meaning_ko': '이동 가능한'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('movement', '이동'), ('flexibility', '유연성')],
    ants: [('immobility', '부동')],
    ex: 'The ramp gave wheelchair users better mobility around campus.',
    exampleKo: '경사로는 휠체어 사용자가 캠퍼스를 더 잘 이동할 수 있게 했다.',
  ),
  _g(
    'reliability',
    '신뢰성',
    priority: 1,
    structureKo: 'reliable(믿을 수 있는) + ity(상태) = 신뢰성',
    parts: [
      {'form': 'reliabil', 'role': 'root', 'meaning_ko': '믿을 수 있는'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('dependability', '믿음직함'), ('trustworthiness', '신뢰할 수 있음')],
    ants: [('unreliability', '불안정')],
    ex: 'We tested the reliability of the weather app before our field trip.',
    exampleKo: '현장 학습 전에 우리는 날씨 앱의 신뢰성을 검사했다.',
  ),
  _g(
    'authority',
    '권위, 권한',
    priority: 1,
    structureKo: 'author(권위자) + ity(상태) = 권한',
    parts: [
      {'form': 'author', 'role': 'root', 'meaning_ko': '권위자'},
      {'form': 'ity', 'role': 'suffix', 'meaning_ko': '상태·성질'},
    ],
    syns: [('power', '권력'), ('command', '지휘')],
    ants: [('submission', '복종')],
    ex: 'Only staff with authority may approve late passes to class.',
    exampleKo: '권한이 있는 직원만 수업 지각 허가를 승인할 수 있다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'activity': _ClozeCfg(
    blank: 'activity',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'activity'},
  ),
  'ability': _ClozeCfg(
    blank: 'ability',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'ability'},
  ),
  'quality': _ClozeCfg(
    blank: 'quality',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'quality'},
  ),
  'reality': _ClozeCfg(
    blank: 'reality',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'reality'},
  ),
  'possibility': _ClozeCfg(
    blank: 'possibility',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'possibility'},
  ),
  'popularity': _ClozeCfg(
    blank: 'popularity',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'popularity'},
  ),
  'creativity': _ClozeCfg(
    blank: 'creativity',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'creativity'},
  ),
  'responsibility': _ClozeCfg(
    blank: 'responsibility',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'responsibility'},
  ),
  'curiosity': _ClozeCfg(
    blank: 'curiosity',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'curiosity'},
  ),
  'productivity': _ClozeCfg(
    blank: 'productivity',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'productivity'},
  ),
  'liberty': _ClozeCfg(
    blank: 'liberty',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'liberty'},
  ),
  'equality': _ClozeCfg(
    blank: 'equality',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'equality'},
  ),
  'complexity': _ClozeCfg(
    blank: 'complexity',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'complexity'},
  ),
  'diversity': _ClozeCfg(
    blank: 'diversity',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'diversity'},
  ),
  'sensitivity': _ClozeCfg(
    blank: 'sensitivity',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'sensitivity'},
  ),
  'mobility': _ClozeCfg(
    blank: 'mobility',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mobility'},
  ),
  'reliability': _ClozeCfg(
    blank: 'reliability',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'reliability'},
  ),
  'authority': _ClozeCfg(
    blank: 'authority',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'authority'},
  ),
};