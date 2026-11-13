// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -age 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -age 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-age',
      'meaning_ko': '행위·결과·모음·비용',
      'note_ko':
          "-age는 동사·명사 어근 뒤에 붙어 '행위·결과·모음·비용'을 나타내는 명사를 만듭니다. "
          'pack→package(소포), store→storage(저장), marry→marriage(결혼), herit→heritage(유산)처럼 '
          '행위의 결과, 물건의 모음, 장소·비용·비율을 구체적인 명사로 바꿀 때 씁니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_age',
        'grade': 'middle',
        'name_ko': '-age 접미어',
        'name_en': 'Suffix -age',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_age_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -age suffix groups to $path');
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
    'package',
    '소포, 꾸러미',
    priority: 3,
    structureKo: 'pack(싸다) + age(결과) = 소포',
    parts: [
      {'form': 'pack', 'role': 'root', 'meaning_ko': '싸다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '결과·모음'},
    ],
    syns: [('parcel', '소포'), ('bundle', '묶음')],
    ants: [('contents', '내용물')],
    ex: 'The mail carrier left a package on our front porch.',
    exampleKo: '우편 배달원이 우리 현관 앞에 소포를 놓고 갔다.',
  ),
  _g(
    'village',
    '마을',
    priority: 3,
    structureKo: 'vill(촌락) + age(집합) = 마을',
    parts: [
      {'form': 'vill', 'role': 'root', 'meaning_ko': '촌락'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '집합·장소'},
    ],
    syns: [('hamlet', '작은마을'), ('town', '읍내')],
    ants: [('metropolis', '대도시')],
    ex: 'The small village holds a harvest festival each autumn.',
    exampleKo: '작은 마을은 매년 가을 수확 축제를 연다.',
  ),
  _g(
    'damage',
    '손해, 피해',
    priority: 3,
    structureKo: 'dam(해를 입히다) + age(결과) = 손해',
    parts: [
      {'form': 'dam', 'role': 'root', 'meaning_ko': '해를 입히다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '결과·비용'},
    ],
    syns: [('harm', '해'), ('injury', '손상')],
    ants: [('benefit', '이익')],
    ex: 'Flood damage forced the school to close for repairs.',
    exampleKo: '홍수 피해로 학교가 수리를 위해 문을 닫아야 했다.',
  ),
  _g(
    'storage',
    '저장, 보관',
    priority: 3,
    structureKo: 'store(보관하다) + age(장소) = 저장',
    parts: [
      {'form': 'store', 'role': 'root', 'meaning_ko': '보관하다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '장소·행위'},
    ],
    syns: [('warehouse', '창고'), ('depot', '저장소')],
    ants: [('disposal', '처분')],
    ex: 'Cold storage keeps fresh fruit safe before market day.',
    exampleKo: '냉장 보관이 시장 날 전까지 신선한 과일을 안전하게 보관한다.',
  ),
  _g(
    'marriage',
    '결혼',
    priority: 3,
    structureKo: 'marry(결혼하다) + age(행위) = 결혼',
    parts: [
      {'form': 'marry', 'role': 'root', 'meaning_ko': '결혼하다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '행위·상태'},
    ],
    syns: [('wedding', '결혼식'), ('union', '결합')],
    ants: [('divorce', '이혼')],
    ex: 'Their marriage was celebrated with a simple garden ceremony.',
    exampleKo: '그들의 결혼은 소박한 정원 예식으로 축하되었다.',
  ),
  _g(
    'language',
    '언어',
    priority: 3,
    structureKo: 'langu(말) + age(체계) = 언어',
    parts: [
      {'form': 'langu', 'role': 'root', 'meaning_ko': '말'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '체계·모음'},
    ],
    syns: [('speech', '말'), ('tongue', '언어')],
    ants: [('silence', '침묵')],
    ex: 'English language class begins with ten minutes of reading.',
    exampleKo: '영어 수업은 십 분간 읽기로 시작한다.',
  ),
  _g(
    'shortage',
    '부족, 결핍',
    priority: 2,
    structureKo: 'short(부족한) + age(상태) = 부족',
    parts: [
      {'form': 'short', 'role': 'root', 'meaning_ko': '부족한'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '상태·결과'},
    ],
    syns: [('scarcity', '부족'), ('lack', '결핍')],
    ants: [('surplus', '잉여')],
    ex: 'A water shortage made everyone save every drop carefully.',
    exampleKo: '물 부족으로 모두가 물 한 방울도 아껴 썼다.',
  ),
  _g(
    'passage',
    '통로, 통과',
    priority: 2,
    structureKo: 'pass(지나가다) + age(통로) = 통로',
    parts: [
      {'form': 'pass', 'role': 'root', 'meaning_ko': '지나가다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '통로·행위'},
    ],
    syns: [('corridor', '복도'), ('hallway', '통로')],
    ants: [('blockage', '막힘')],
    ex: 'The underground passage connects the library to the metro.',
    exampleKo: '지하 통로가 도서관과 지하철을 연결한다.',
  ),
  _g(
    'mileage',
    '주행거리',
    priority: 2,
    structureKo: 'mile(마일) + age(거리) = 주행거리',
    parts: [
      {'form': 'mile', 'role': 'root', 'meaning_ko': '마일'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '거리·비용'},
    ],
    syns: [('distance', '거리'), ('travel', '이동')],
    ants: [('stillness', '정지')],
    ex: 'The car mileage shows we drove two hundred miles this week.',
    exampleKo: '자동차 주행거리를 보면 이번 주에 이백 마일을 운전했다.',
  ),
  _g(
    'heritage',
    '유산, 전통',
    priority: 2,
    structureKo: 'herit(물려받다) + age(모음) = 유산',
    parts: [
      {'form': 'herit', 'role': 'root', 'meaning_ko': '물려받다, 유산'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '모음·상태'},
    ],
    syns: [('legacy', '유산'), ('tradition', '전통')],
    ants: [('novelty', '새로움')],
    ex: 'Local heritage includes old buildings and traditional crafts in our town.',
    exampleKo: '지역 유산에는 우리 마을의 오래된 건물과 전통 공예가 포함된다.',
  ),
  _g(
    'garbage',
    '쓰레기',
    priority: 2,
    structureKo: 'garb(쓰레기) + age(모음) = 쓰레기',
    parts: [
      {'form': 'garb', 'role': 'root', 'meaning_ko': '쓰레기'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '모음·결과'},
    ],
    syns: [('trash', '쓰레기'), ('waste', '폐기물')],
    ants: [('treasure', '보물')],
    ex: 'City workers collect garbage from streets early every morning.',
    exampleKo: '시청 직원들은 매일 이른 아침 거리에서 쓰레기를 수거한다.',
  ),
  _g(
    'carriage',
    '마차',
    priority: 2,
    structureKo: 'carry(나르다) + age(수단) = 마차',
    parts: [
      {'form': 'carry', 'role': 'root', 'meaning_ko': '나르다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '수단·장소'},
    ],
    syns: [('wagon', '마차'), ('coach', '객차')],
    ants: [('sedan', '승용차')],
    ex: 'The horse carriage rolled slowly through the historic town square.',
    exampleKo: '마차가 역사적인 마을 광장을 천천히 지나갔다.',
  ),
  _g(
    'coverage',
    '보도, 보장범위',
    priority: 1,
    structureKo: 'cover(덮다) + age(범위) = 보도',
    parts: [
      {'form': 'cover', 'role': 'root', 'meaning_ko': '덮다'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '범위·결과'},
    ],
    syns: [('reporting', '보도'), ('scope', '범위')],
    ants: [('omission', '누락')],
    ex: 'News coverage of the science fair reached the local paper.',
    exampleKo: '과학 박람회 뉴스 보도가 지역 신문에 실렸다.',
  ),
  _g(
    'percentage',
    '백분율',
    priority: 1,
    structureKo: 'percent(백분율) + age(비율) = 백분율',
    parts: [
      {'form': 'percent', 'role': 'root', 'meaning_ko': '백분율'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '비율·모음'},
    ],
    syns: [('ratio', '비율'), ('proportion', '비례')],
    ants: [('entirety', '전체')],
    ex: 'A high percentage of students passed the math quiz.',
    exampleKo: '높은 비율의 학생들이 수학 퀴즈를 통과했다.',
  ),
  _g(
    'footage',
    '영상, 길이',
    priority: 1,
    structureKo: 'foot(피트) + age(길이) = 영상',
    parts: [
      {'form': 'foot', 'role': 'root', 'meaning_ko': '피트'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '길이·기록'},
    ],
    syns: [('recording', '녹화'), ('clip', '클립')],
    ants: [('snapshot', '사진')],
    ex: 'Security footage showed who returned the lost wallet.',
    exampleKo: '보안 영상이 분실된 지갑을 돌려준 사람을 보여 주었다.',
  ),
  _g(
    'bondage',
    '속박, 노예 상태',
    priority: 1,
    structureKo: 'bond(속박) + age(상태) = 속박',
    parts: [
      {'form': 'bond', 'role': 'root', 'meaning_ko': '속박'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '상태·결과'},
    ],
    syns: [('slavery', '노예제'), ('captivity', '억류')],
    ants: [('freedom', '자유')],
    ex: 'History books describe bondage as part of a painful past era.',
    exampleKo: '역사책은 속박을 고통스러운 과거 시대의 일부로 설명한다.',
  ),
  _g(
    'mortgage',
    '주택담보대출',
    priority: 1,
    structureKo: 'mort(담보) + age(비용) = 주택담보대출',
    parts: [
      {'form': 'mort', 'role': 'root', 'meaning_ko': '담보'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '비용·계약'},
    ],
    syns: [('loan', '대출'), ('debt', '부채')],
    ants: [('ownership', '소유')],
    ex: 'Her parents signed a mortgage to buy their first house.',
    exampleKo: '그녀의 부모는 첫 집을 사기 위해 주택담보대출 계약에 서명했다.',
  ),
  _g(
    'anchorage',
    '정박지',
    priority: 1,
    structureKo: 'anchor(닻) + age(장소) = 정박지',
    parts: [
      {'form': 'anchor', 'role': 'root', 'meaning_ko': '닻'},
      {'form': 'age', 'role': 'suffix', 'meaning_ko': '장소·상태'},
    ],
    syns: [('harbor', '항구'), ('port', '항만')],
    ants: [('departure', '출항')],
    ex: 'The ship found safe anchorage in the quiet northern bay.',
    exampleKo: '그 배는 조용한 북부 만에서 안전한 정박지를 찾았다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'package': _ClozeCfg(
    blank: 'package',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'package'},
  ),
  'village': _ClozeCfg(
    blank: 'village',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'village'},
  ),
  'damage': _ClozeCfg(
    blank: 'damage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'damage'},
  ),
  'storage': _ClozeCfg(
    blank: 'storage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'storage'},
  ),
  'marriage': _ClozeCfg(
    blank: 'marriage',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'marriage'},
  ),
  'language': _ClozeCfg(
    blank: 'language',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'language'},
  ),
  'shortage': _ClozeCfg(
    blank: 'shortage',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'shortage'},
  ),
  'passage': _ClozeCfg(
    blank: 'passage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'passage'},
  ),
  'mileage': _ClozeCfg(
    blank: 'mileage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'mileage'},
  ),
  'heritage': _ClozeCfg(
    blank: 'heritage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'heritage'},
  ),
  'garbage': _ClozeCfg(
    blank: 'garbage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'garbage'},
  ),
  'carriage': _ClozeCfg(
    blank: 'carriage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'carriage'},
  ),
  'coverage': _ClozeCfg(
    blank: 'coverage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'coverage'},
  ),
  'percentage': _ClozeCfg(
    blank: 'percentage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'percentage'},
  ),
  'footage': _ClozeCfg(
    blank: 'footage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'footage'},
  ),
  'bondage': _ClozeCfg(
    blank: 'bondage',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'bondage'},
  ),
  'mortgage': _ClozeCfg(
    blank: 'mortgage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mortgage'},
  ),
  'anchorage': _ClozeCfg(
    blank: 'anchorage',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'anchorage'},
  ),
};