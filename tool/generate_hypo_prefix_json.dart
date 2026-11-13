// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 hypo- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
void main() {
  final groups = _groups.map(_attachCloze).toList();
  final words = groups
      .map((g) {
        final ess = (g['essential'] as Map).cast<String, dynamic>();
        return {
          'en': ess['en'],
          'ko': ess['ko'],
          'pos': _posFor(ess['en'] as String),
          'priority': ess['priority'],
          'example_en': g['mainExample'],
          'example_ko': g['example_ko'],
        };
      })
      .toList();

  final json = {
    'description': '중등 hypo- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'hypo-',
      'meaning_ko': '아래, 부족한, 낮은',
      'note_ko':
          "hypo-는 'under / below / deficient'의 뜻으로, hyper-(과도한)와 짝을 이룹니다. "
          'thesis→hypothesis(아래에 두는 가정), therm→hypothermia(체온이 낮음), '
          'tension→hypotension(압력이 낮음)처럼 정도가 부족하거나 아래임을 나타냅니다. '
          'hyphen(하이픈)은 hypo- 접두어와 어원이 달라 이 테마에 포함하지 않습니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_hypo',
        'grade': 'middle',
        'name_ko': 'hypo- 접두어',
        'name_en': 'Prefix hypo-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_hypo_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} hypo- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'hypothesis',
  'hypothermia',
  'hypotension',
  'hypocrite',
  'hypoglycemia',
  'hypoxia',
  'hypocenter',
  'hypochondria',
  'hypomania',
};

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
    'hypothesis',
    '가설',
    priority: 3,
    structureKo: 'hypo(아래) + thesis(놓다) = 아래에 깔아 둔 생각 = 가설',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'thesis', 'role': 'root', 'meaning_ko': '놓다, 주장'},
    ],
    syns: [('theory', '이론'), ('guess to test', '검증할 추측')],
    ants: [('proven fact', '입증된 사실'), ('conclusion', '결론')],
    ex: 'Our hypothesis was that plants grow faster with more light.',
    exampleKo: '우리의 가설은 빛이 많을수록 식물이 더 빨리 자란다는 것이었다.',
  ),
  _g(
    'hypodermic',
    '피하 주사의, 피부 아래의',
    priority: 3,
    structureKo: 'hypo(아래) + derm(피부) + ic = 피부 아래의',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'derm', 'role': 'root', 'meaning_ko': '피부'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('under-skin', '피부 아래'), ('injection needle', '주사 바늘')],
    ants: [('oral medicine', '경구 약')],
    ex: 'Nurses use a hypodermic needle for some vaccines.',
    exampleKo: '간호사는 일부 백신에 피하 주사 바늘을 사용한다.',
  ),
  _g(
    'hypothermia',
    '저체온증',
    priority: 3,
    structureKo: 'hypo(낮은) + therm(열) + ia = 체온이 너무 낮음',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은, 부족한'},
      {'form': 'therm', 'role': 'root', 'meaning_ko': '열'},
      {'form': 'ia', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('low body heat', '낮은 체온'), ('cold exposure illness', '한랭 질환')],
    ants: [('hyperthermia', '고체온증'), ('fever', '발열')],
    ex: 'Wet clothes can cause hypothermia in winter hiking.',
    exampleKo: '젖은 옷은 겨울 등산에서 저체온증을 일으킬 수 있다.',
  ),
  _g(
    'hypoallergenic',
    '저알레르기성의, 알레르기 유발이 적은',
    priority: 3,
    structureKo: 'hypo(낮은) + allergenic(알레르기 유발) = 알레르기 반응이 적은',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은, 적은'},
      {'form': 'allergenic', 'role': 'root', 'meaning_ko': '알레르기 유발의'},
    ],
    syns: [('gentle on skin', '피부에 순한'), ('low-allergy', '저알레르기')],
    ants: [('allergenic', '알레르기 유발의')],
    ex: 'She bought hypoallergenic soap for sensitive skin.',
    exampleKo: '그녀는 민감한 피부를 위해 저알레르기 비누를 샀다.',
  ),
  _g(
    'hypotension',
    '저혈압',
    priority: 3,
    structureKo: 'hypo(낮은) + tension(압력) = 혈압이 낮음',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은'},
      {'form': 'tension', 'role': 'root', 'meaning_ko': '압력, 긴장'},
    ],
    syns: [('low blood pressure', '낮은 혈압')],
    ants: [('hypertension', '고혈압')],
    ex: 'Standing up quickly sometimes causes mild hypotension.',
    exampleKo: '갑자기 일어서면 가벼운 저혈압이 생기기도 한다.',
  ),
  _g(
    'hypocrite',
    '위선자',
    priority: 3,
    structureKo: 'hypo(아래/겉) + crite(판단하다) = 겉과 다른 사람 = 위선자',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '아래, 겉'},
      {'form': 'crite', 'role': 'root', 'meaning_ko': '판단하다'},
    ],
    syns: [('pretender', '가식적인 사람'), ('faker', '사기꾼')],
    ants: [('honest person', '정직한 사람')],
    ex: 'A hypocrite says one thing but does another.',
    exampleKo: '위선자는 한 가지를 말하고 다른 행동을 한다.',
  ),
  _g(
    'hypoactive',
    '활동 저하의, 덜 활동적인',
    priority: 2,
    structureKo: 'hypo(낮은) + active(활동적인) = 활동이 낮은',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은, 부족한'},
      {'form': 'active', 'role': 'root', 'meaning_ko': '활동적인'},
    ],
    syns: [('underactive', '활동 부족의'), ('sluggish', '느린')],
    ants: [('hyperactive', '과잉 활동의'), ('energetic', '활기찬')],
    ex: 'The doctor said the hypoactive gland needed more tests.',
    exampleKo: '의사는 활동이 저하된 샘에 더 많은 검사가 필요하다고 했다.',
  ),
  _g(
    'hypocritical',
    '위선적인',
    priority: 2,
    structureKo: 'hypo(겉) + critical(비판) + al = 위선적인',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '겉, 아래'},
      {'form': 'critical', 'role': 'root', 'meaning_ko': '비판하는'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('insincere', '진심 없는'), ('two-faced', '이중적인')],
    ants: [('honest', '정직한'), ('genuine', '진실한')],
    ex: 'It is hypocritical to cheat after preaching honesty.',
    exampleKo: '정직을 설교한 뒤 부정행위를 하는 것은 위선적이다.',
  ),
  _g(
    'hypoglycemia',
    '저혈당',
    priority: 2,
    structureKo: 'hypo(낮은) + glyc(포도당) + emia = 혈당이 낮음',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은'},
      {'form': 'glyc', 'role': 'root', 'meaning_ko': '포도당'},
      {'form': 'emia', 'role': 'suffix', 'meaning_ko': '혈액 상태'},
    ],
    syns: [('low blood sugar', '낮은 혈당')],
    ants: [('hyperglycemia', '고혈당')],
    ex: 'Skipping lunch can lead to hypoglycemia and dizziness.',
    exampleKo: '점심을 거르면 저혈당과 어지러움이 올 수 있다.',
  ),
  _g(
    'hypoxia',
    '저산소증, 산소 부족',
    priority: 2,
    structureKo: 'hypo(부족한) + ox(산소) + ia = 산소가 부족함',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '부족한'},
      {'form': 'ox', 'role': 'root', 'meaning_ko': '산소'},
      {'form': 'ia', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('oxygen shortage', '산소 부족'), ('low oxygen', '저산소')],
    ants: [('normal oxygen', '정상 산소')],
    ex: 'Climbers risk hypoxia at very high altitudes.',
    exampleKo: '등반가들은 고도가 매우 높으면 저산소증 위험이 있다.',
  ),
  _g(
    'hypocenter',
    '진앙, 지진 중심(지하)',
    priority: 2,
    structureKo: 'hypo(아래) + center(중심) = 지하의 중심 = 진앙',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'center', 'role': 'root', 'meaning_ko': '중심'},
    ],
    syns: [('earthquake focus', '지진 초점'), ('underground center', '지하 중심')],
    ants: [('epicenter surface', '지표 진앙만')],
    ex: 'Scientists mapped the quake hypocenter under the bay.',
    exampleKo: '과학자들은 만 아래 지진 진앙을 표시했다.',
  ),
  _g(
    'hypothermic',
    '저체온의',
    priority: 2,
    structureKo: 'hypo(낮은) + therm(열) + ic = 체온이 낮은',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은'},
      {'form': 'therm', 'role': 'root', 'meaning_ko': '열'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('very cold body', '몸이 매우 차가운')],
    ants: [('feverish', '열이 있는')],
    ex: 'Rescuers warmed the hypothermic hiker with blankets.',
    exampleKo: '구조대는 담요로 저체온 등반가를 따뜻하게 했다.',
  ),
  _g(
    'hypochondria',
    '건강염려증, 건강 과민',
    priority: 1,
    structureKo: 'hypo(아래) + chondr(갈비뼈·장) + ia = 몸속을 과도하게 걱정',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'chondr', 'role': 'root', 'meaning_ko': '연골, 장 부위'},
      {'form': 'ia', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('health anxiety', '건강 불안'), ('illness worry', '질병 걱정')],
    ants: [('carefree health', '건강 걱정 없음')],
    ex: 'The article explained hypochondria without making fun of patients.',
    exampleKo: '그 기사는 환자를 비웃지 않고 건강염려증을 설명했다.',
  ),
  _g(
    'hypomania',
    '경조증, 가벼운 조증',
    priority: 1,
    structureKo: 'hypo(약한) + mania(광기) = 완전한 조증보다 약한 상태',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '약한, 낮은'},
      {'form': 'mania', 'role': 'root', 'meaning_ko': '광기, 흥분'},
    ],
    syns: [('mild mania', '가벼운 조증'), ('elevated mood', '들뜬 기분')],
    ants: [('depression', '우울')],
    ex: 'The textbook briefly described hypomania in psychology class.',
    exampleKo: '심리 수업 교과서는 경조증을 간략히 소개했다.',
  ),
  _g(
    'hypotonic',
    '저장성의, 삼투압이 낮은',
    priority: 1,
    structureKo: 'hypo(낮은) + ton(긴장·압) + ic = 압력이 낮은',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은'},
      {'form': 'ton', 'role': 'root', 'meaning_ko': '압력, 긴장'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('low concentration', '농도가 낮은'), ('weak saline', '약한 염수')],
    ants: [('hypertonic', '고장성의')],
    ex: 'Plant cells swell in a hypotonic solution.',
    exampleKo: '식물 세포는 저장성 용액에서 부풀어 오른다.',
  ),
  _g(
    'hypoglycemic',
    '저혈당의',
    priority: 1,
    structureKo: 'hypo(낮은) + glyc(포도당) + emic = 저혈당의',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '낮은'},
      {'form': 'glyc', 'role': 'root', 'meaning_ko': '포도당'},
      {'form': 'emic', 'role': 'suffix', 'meaning_ko': '혈액 상태의'},
    ],
    syns: [('low-sugar', '혈당 낮은')],
    ants: [('hyperglycemic', '고혈당의')],
    ex: 'The patient felt shaky during a hypoglycemic episode.',
    exampleKo: '환자는 저혈당 발작 중 몸이 떨리는 느낌을 받았다.',
  ),
  _g(
    'hypoxemic',
    '저산소혈증의',
    priority: 1,
    structureKo: 'hypo(부족) + ox(산소) + emic = 혈중 산소가 낮은',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '부족한'},
      {'form': 'ox', 'role': 'root', 'meaning_ko': '산소'},
      {'form': 'emic', 'role': 'suffix', 'meaning_ko': '혈액의'},
    ],
    syns: [('oxygen-poor blood', '산소 부족 혈액')],
    ants: [('well-oxygenated', '산소 충분한')],
    ex: 'Doctors treated the hypoxemic patient with extra oxygen.',
    exampleKo: '의사들은 저산소혈증 환자에게 추가 산소를 공급했다.',
  ),
  _g(
    'hypogeal',
    '지하의, 땅속에서 발아하는',
    priority: 1,
    structureKo: 'hypo(아래) + ge(땅) + al = 땅 아래의',
    parts: [
      {'form': 'hypo', 'role': 'prefix', 'meaning_ko': '아래'},
      {'form': 'ge', 'role': 'root', 'meaning_ko': '땅'},
      {'form': 'al', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('underground', '지하의'), ('below soil', '토양 아래')],
    ants: [('epigeal', '지상 발아의')],
    ex: 'Corn shows hypogeal germination in the soil lab demo.',
    exampleKo: '옥수수는 토양 실험에서 지하 발아를 보여 준다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'hypothesis': _ClozeCfg(
    blank: 'hypothesis',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'hypothesis'},
  ),
  'hypodermic': _ClozeCfg(
    blank: 'hypodermic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'hypodermic'},
  ),
  'hypothermia': _ClozeCfg(
    blank: 'hypothermia',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypothermia'},
  ),
  'hypoallergenic': _ClozeCfg(
    blank: 'hypoallergenic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypoallergenic'},
  ),
  'hypotension': _ClozeCfg(
    blank: 'hypotension',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypotension'},
  ),
  'hypocrite': _ClozeCfg(
    blank: 'hypocrite',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypocrite'},
  ),
  'hypoactive': _ClozeCfg(
    blank: 'hypoactive',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypoactive'},
  ),
  'hypocritical': _ClozeCfg(
    blank: 'hypocritical',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypocritical'},
  ),
  'hypoglycemia': _ClozeCfg(
    blank: 'hypoglycemia',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypoglycemia'},
  ),
  'hypoxia': _ClozeCfg(
    blank: 'hypoxia',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypoxia'},
  ),
  'hypocenter': _ClozeCfg(
    blank: 'hypocenter',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypocenter'},
  ),
  'hypothermic': _ClozeCfg(
    blank: 'hypothermic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypothermic'},
  ),
  'hypochondria': _ClozeCfg(
    blank: 'hypochondria',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypochondria'},
  ),
  'hypomania': _ClozeCfg(
    blank: 'hypomania',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypomania'},
  ),
  'hypotonic': _ClozeCfg(
    blank: 'hypotonic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypotonic'},
  ),
  'hypoglycemic': _ClozeCfg(
    blank: 'hypoglycemic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypoglycemic'},
  ),
  'hypoxemic': _ClozeCfg(
    blank: 'hypoxemic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypoxemic'},
  ),
  'hypogeal': _ClozeCfg(
    blank: 'hypogeal',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'hypogeal'},
  ),
};