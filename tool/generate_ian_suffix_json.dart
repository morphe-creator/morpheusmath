// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ian 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ian 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ian',
      'meaning_ko': '～에 속하는 사람, 전문가',
      'note_ko':
          "-ian은 특정 분야·지역·직업과 관련된 사람을 뜻하는 접미어입니다. "
          'history→historian(역사학자), library→librarian(사서), magic→magician(마술사)처럼 '
          '「~ 분야의 사람·전문가」를 만듭니다. '
          '-ist와 비슷해 보이지만, 어근 형태가 다릅니다. '
          'history→historian(역사학자)은 -ian이, art→artist(예술가)는 -ist가 붙는 식으로 '
          '같은 뜻이라도 어근에 따라 -ian과 -ist 중 하나가 쓰입니다. '
          'civilian(민간인)처럼 「~에 속하는 사람」을 나타내기도 합니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ian',
        'grade': 'middle',
        'name_ko': '-ian 접미어',
        'name_en': 'Suffix -ian',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ian_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ian suffix groups to $path');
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
    'historian',
    '역사학자',
    priority: 3,
    structureKo: 'histor(역사) + ian(～에 속하는 사람) = 역사학자',
    parts: [
      {'form': 'histor', 'role': 'root', 'meaning_ko': '역사'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～에 속하는 사람'},
    ],
    syns: [('chronicler', '연대기 작가'), ('archivist', '기록 보관 전문가')],
    ants: [('amateur', '아마추어')],
    ex: 'The historian showed old maps from the kingdom period.',
    exampleKo: '그 역사학자는 왕국 시대의 옛 지도를 보여 주었다.',
  ),
  _g(
    'librarian',
    '사서',
    priority: 3,
    structureKo: 'librar(도서관) + ian(～에 속하는 사람) = 사서',
    parts: [
      {'form': 'librar', 'role': 'root', 'meaning_ko': '도서관'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～에 속하는 사람'},
    ],
    syns: [('cataloger', '목록 정리자'), ('archivist', '기록 관리자')],
    ants: [('borrower', '대출자')],
    ex: 'The librarian helped students find books on climate change.',
    exampleKo: '사서는 학생들이 기후 변화 관련 책을 찾도록 도왔다.',
  ),
  _g(
    'politician',
    '정치인',
    priority: 2,
    structureKo: 'polit(정치) + ian(～에 속하는 사람) = 정치인',
    parts: [
      {'form': 'polit', 'role': 'root', 'meaning_ko': '정치'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～에 속하는 사람'},
    ],
    syns: [('lawmaker', '입법자'), ('statesman', '정치 지도자')],
    ants: [('citizen', '일반 시민')],
    ex: 'The politician spoke about safer streets for young people.',
    exampleKo: '그 정치인은 청소년을 위한 더 안전한 거리에 대해 말했다.',
  ),
  _g(
    'physician',
    '의사',
    priority: 3,
    structureKo: 'physic(의학) + ian(전문가) = 의사',
    parts: [
      {'form': 'physic', 'role': 'root', 'meaning_ko': '의학'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('doctor', '의사'), ('clinician', '임상 의사')],
    ants: [('patient', '환자')],
    ex: 'A physician checked the athlete before the long race.',
    exampleKo: '한 의사가 장거리 경주 전에 선수를 진찰했다.',
  ),
  _g(
    'comedian',
    '코미디언, 희극 배우',
    priority: 3,
    structureKo: 'comed(희극) + ian(～하는 사람) = 코미디언',
    parts: [
      {'form': 'comed', 'role': 'root', 'meaning_ko': '희극, 웃음'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('comic', '코믹 배우'), ('entertainer', '연예인')],
    ants: [('orator', '연설가')],
    ex: 'The comedian made the audience laugh with simple jokes.',
    exampleKo: '그 코미디언은 간단한 농담으로 관객을 웃게 했다.',
  ),
  _g(
    'technician',
    '기술자, 기사',
    priority: 2,
    structureKo: 'techn(기술) + ian(전문가) = 기술자',
    parts: [
      {'form': 'techn', 'role': 'root', 'meaning_ko': '기술'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('specialist', '전문가'), ('engineer', '기술자')],
    ants: [('amateur', '아마추어')],
    ex: 'A technician repaired the broken projector in our classroom.',
    exampleKo: '한 기술자가 교실의 고장 난 프로젝터를 수리했다.',
  ),
  _g(
    'magician',
    '마술사',
    priority: 3,
    structureKo: 'magic(마술) + ian(～하는 사람) = 마술사',
    parts: [
      {'form': 'magic', 'role': 'root', 'meaning_ko': '마술'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('illusionist', '환술사'), ('conjurer', '마술 연출자')],
    ants: [('skeptic', '회의자')],
    ex: 'The magician pulled a ribbon from an empty hat.',
    exampleKo: '그 마술사는 빈 모자에서 리본을 꺼냈다.',
  ),
  _g(
    'electrician',
    '전기 기술자',
    priority: 3,
    structureKo: 'electric(전기) + ian(전문가) = 전기 기술자',
    parts: [
      {'form': 'electric', 'role': 'root', 'meaning_ko': '전기'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('wireman', '배선 기술자'), ('installer', '설치 기술자')],
    ants: [('homeowner', '집주인')],
    ex: 'An electrician fixed the lights in the school hallway.',
    exampleKo: '한 전기 기술자가 학교 복도의 조명을 고쳤다.',
  ),
  _g(
    'statistician',
    '통계학자',
    priority: 2,
    structureKo: 'statistic(통계) + ian(전문가) = 통계학자',
    parts: [
      {'form': 'statistic', 'role': 'root', 'meaning_ko': '통계'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('analyst', '분석가'), ('actuary', '보험 계리사')],
    ants: [('layperson', '일반인')],
    ex: 'The statistician explained how survey results were counted.',
    exampleKo: '그 통계학자는 설문 결과가 어떻게 집계되었는지 설명했다.',
  ),
  _g(
    'pediatrician',
    '소아과 의사',
    priority: 2,
    structureKo: 'pediatric(소아) + ian(전문가) = 소아과 의사',
    parts: [
      {'form': 'pediatric', 'role': 'root', 'meaning_ko': '소아'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('doctor', '의사'), ('clinician', '임상 의사')],
    ants: [('geriatrician', '노인과 의사')],
    ex: 'The pediatrician gave advice on healthy sleep for children.',
    exampleKo: '그 소아과 의사는 아이들의 건강한 수면에 대한 조언을 했다.',
  ),
  _g(
    'dietitian',
    '영양사',
    priority: 2,
    structureKo: 'diet(식이) + ian(전문가) = 영양사',
    parts: [
      {'form': 'diet', 'role': 'root', 'meaning_ko': '식이, 식단'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('nutritionist', '영양 전문가'), ('dietician', '영양사')],
    ants: [('patient', '환자')],
    ex: 'A dietitian planned balanced meals for the school cafeteria.',
    exampleKo: '한 영양사가 학교 급식소의 균형 잡힌 식단을 계획했다.',
  ),
  _g(
    'beautician',
    '미용사',
    priority: 2,
    structureKo: 'beaut(미용) + ian(전문가) = 미용사',
    parts: [
      {'form': 'beaut', 'role': 'root', 'meaning_ko': '미용'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('cosmetologist', '피부 미용 전문가'), ('hairstylist', '헤어 디자이너')],
    ants: [('customer', '고객')],
    ex: 'The beautician showed simple skin-care steps after exercise.',
    exampleKo: '그 미용사는 운동 후 간단한 피부 관리 방법을 보여 주었다.',
  ),
  _g(
    'academician',
    '학계인, 학술인',
    priority: 1,
    structureKo: 'academ(학문) + ian(～에 속하는 사람) = 학계인',
    parts: [
      {'form': 'academ', 'role': 'root', 'meaning_ko': '학문, 학계'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～에 속하는 사람'},
    ],
    syns: [('scholar', '학자'), ('professor', '교수')],
    ants: [('outsider', '외부인')],
    ex: 'The academician discussed new research on clean energy.',
    exampleKo: '그 학계인은 청정 에너지에 관한 새 연구를 논의했다.',
  ),
  _g(
    'mathematician',
    '수학자',
    priority: 1,
    structureKo: 'mathematic(수학) + ian(전문가) = 수학자',
    parts: [
      {'form': 'mathematic', 'role': 'root', 'meaning_ko': '수학'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('arithmetician', '산수 전문가'), ('geometer', '기하학자')],
    ants: [('beginner', '초보자')],
    ex: 'A mathematician solved a puzzle about number patterns.',
    exampleKo: '한 수학자가 수의 규칙에 관한 퍼즐을 풀었다.',
  ),
  _g(
    'civilian',
    '민간인',
    priority: 1,
    structureKo: 'civil(시민·민간) + ian(～에 속하는 사람) = 민간인',
    parts: [
      {'form': 'civil', 'role': 'root', 'meaning_ko': '시민, 민간'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～에 속하는 사람'},
    ],
    syns: [('noncombatant', '비전투원'), ('citizen', '시민')],
    ants: [('soldier', '군인'), ('combatant', '전투원')],
    ex: 'Each civilian received safety instructions before the drill.',
    exampleKo: '각 민간인은 훈련 전에 안전 지침을 받았다.',
  ),
  _g(
    'guardian',
    '보호자, 수호자',
    priority: 1,
    structureKo: 'guard(지키다) + ian(～하는 사람) = 보호자',
    parts: [
      {'form': 'guard', 'role': 'root', 'meaning_ko': '지키다, 보호'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '～하는 사람'},
    ],
    syns: [('protector', '보호자'), ('caretaker', '보살피는 사람')],
    ants: [('neglecter', '방치하는 사람')],
    ex: 'Her guardian signed the form for the school trip.',
    exampleKo: '그녀의 보호자가 학교 여행 서류에 서명했다.',
  ),
  _g(
    'veterinarian',
    '수의사',
    priority: 1,
    structureKo: 'veterinar(동물 의료) + ian(전문가) = 수의사',
    parts: [
      {'form': 'veterinar', 'role': 'root', 'meaning_ko': '동물 의료'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('vet', '수의사'), ('clinician', '임상 수의사')],
    ants: [('owner', '주인')],
    ex: 'The veterinarian checked the puppy after its vaccination.',
    exampleKo: '그 수의사는 예방 접종 후 강아지를 진찰했다.',
  ),
  _g(
    'mortician',
    '장의사',
    priority: 1,
    structureKo: 'mort(죽음) + ian(전문가) = 장의사',
    parts: [
      {'form': 'mort', 'role': 'root', 'meaning_ko': '죽음'},
      {'form': 'ian', 'role': 'suffix', 'meaning_ko': '전문가'},
    ],
    syns: [('undertaker', '장의사'), ('embalmer', '장의사')],
    ants: [('mourner', '조문객')],
    ex: 'The mortician prepared the ceremony hall with quiet respect.',
    exampleKo: '그 장의사는 조용한 존중으로 예식장을 준비했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'historian': _ClozeCfg(
    blank: 'historian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'historian'},
  ),
  'librarian': _ClozeCfg(
    blank: 'librarian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'librarian'},
  ),
  'politician': _ClozeCfg(
    blank: 'politician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'politician'},
  ),
  'physician': _ClozeCfg(
    blank: 'physician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'physician'},
  ),
  'comedian': _ClozeCfg(
    blank: 'comedian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'comedian'},
  ),
  'technician': _ClozeCfg(
    blank: 'technician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'technician'},
  ),
  'magician': _ClozeCfg(
    blank: 'magician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'magician'},
  ),
  'electrician': _ClozeCfg(
    blank: 'electrician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'electrician'},
  ),
  'statistician': _ClozeCfg(
    blank: 'statistician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'statistician'},
  ),
  'pediatrician': _ClozeCfg(
    blank: 'pediatrician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'pediatrician'},
  ),
  'dietitian': _ClozeCfg(
    blank: 'dietitian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'dietitian'},
  ),
  'beautician': _ClozeCfg(
    blank: 'beautician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'beautician'},
  ),
  'academician': _ClozeCfg(
    blank: 'academician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'academician'},
  ),
  'mathematician': _ClozeCfg(
    blank: 'mathematician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mathematician'},
  ),
  'civilian': _ClozeCfg(
    blank: 'civilian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'civilian'},
  ),
  'guardian': _ClozeCfg(
    blank: 'guardian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'guardian'},
  ),
  'veterinarian': _ClozeCfg(
    blank: 'veterinarian',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'veterinarian'},
  ),
  'mortician': _ClozeCfg(
    blank: 'mortician',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mortician'},
  ),
};