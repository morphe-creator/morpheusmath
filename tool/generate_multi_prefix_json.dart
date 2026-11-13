// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 multi- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 multi- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'multi-',
      'meaning_ko': '많은, 여러',
      'note_ko':
          "multi-는 'many / more than one'의 뜻으로, "
          'media→multimedia(여러 매체), lingual→multilingual(여러 언어), '
          'purpose→multipurpose(여러 목적)처럼 수나 종류가 여럿임을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_multi',
        'grade': 'middle',
        'name_ko': 'multi- 접두어',
        'name_en': 'Prefix multi-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_multi_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} multi- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'multimedia',
  'multivitamin',
  'multiplier',
  'multimeter',
  'multiverse',
  'multiculturalism',
  'multitasking',
  'multimillionaire',
  'multiplex',
  'multichannel',
  'multitrack',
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
    'multimedia',
    '멀티미디어',
    structureKo: 'multi(여러) + media(매체) = 여러 매체 = 멀티미디어',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'media', 'role': 'root', 'meaning_ko': '매체'},
    ],
    syns: [('mixed media', '혼합 매체'), ('digital content', '디지털 콘텐츠')],
    ants: [('single medium', '단일 매체'), ('text only', '텍스트만')],
    ex: 'The project uses multimedia with video, audio, and images.',
    exampleKo: '그 프로젝트는 영상·음성·이미지가 있는 멀티미디어를 사용한다.',
  ),
  _g(
    'multivitamin',
    '종합 비타민',
    structureKo: 'multi(여러) + vitamin(비타민) = 여러 비타민 = 종합 비타민',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'vitamin', 'role': 'root', 'meaning_ko': '비타민'},
    ],
    syns: [('vitamin supplement', '비타민 보충제'), ('daily vitamins', '일일 비타민')],
    ants: [('single vitamin', '단일 비타민')],
    ex: 'She takes a multivitamin every morning after breakfast.',
    exampleKo: '그녀는 아침 식사 후 매일 종합 비타민을 복용한다.',
  ),
  _g(
    'multiplier',
    '배수, 승수',
    structureKo: 'multi(여러 번) + plier(곱하다) = 여러 번 곱하는 수 = 배수',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러 번'},
      {'form': 'plier', 'role': 'root', 'meaning_ko': '곱하다'},
    ],
    syns: [('factor', '인수'), ('amplifier', '증폭기')],
    ants: [('divisor', '나누는 수'), ('reducer', '감소 장치')],
    ex: 'In math, a multiplier of 3 triples the original number.',
    exampleKo: '수학에서 배수 3은 원래 수를 세 배로 만든다.',
  ),
  _g(
    'multimeter',
    '멀티미터, 만능 측정기',
    structureKo: 'multi(여러) + meter(측정) = 여러 값을 재는 기구 = 멀티미터',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'meter', 'role': 'root', 'meaning_ko': '측정하다'},
    ],
    syns: [('test meter', '시험용 계기'), ('volt-ohm meter', '전압·저항 계기')],
    ants: [('single-purpose gauge', '단일 용도 계기')],
    ex: 'Use a multimeter to check the battery voltage safely.',
    exampleKo: '멀티미터로 배터리 전압을 안전하게 확인하세요.',
  ),
  _g(
    'multiverse',
    '멀티버스, 다중 우주',
    structureKo: 'multi(여러) + verse(우주) = 여러 우주 = 멀티버스',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'verse', 'role': 'root', 'meaning_ko': '우주, 전환'},
    ],
    syns: [('parallel worlds', '평행 세계'), ('many universes', '다중 우주')],
    ants: [('single universe', '단일 우주')],
    ex: 'The science fiction story explores a vast multiverse.',
    exampleKo: '그 SF 소설은 거대한 멀티버스를 탐험한다.',
  ),
  _g(
    'multiculturalism',
    '다문화주의',
    structureKo: 'multi(여러) + cultural(문화의) + ism(주의) = 여러 문화를 인정하는 사상',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'cultural', 'role': 'root', 'meaning_ko': '문화의'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('cultural diversity', '문화 다양성'), ('pluralism', '다원주의')],
    ants: [('monoculturalism', '단일 문화주의')],
    ex: 'Our school celebrates multiculturalism through global food day.',
    exampleKo: '우리 학교는 세계 음식의 날로 다문화주의를 기린다.',
  ),
  _g(
    'multitasking',
    '멀티태스킹, 동시에 여러 일 하기',
    structureKo: 'multi(여러) + tasking(일) = 여러 일을 동시에 하는 것',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'tasking', 'role': 'root', 'meaning_ko': '일, 과업'},
    ],
    syns: [('doing many tasks', '여러 일 동시에'), ('parallel work', '병행 작업')],
    ants: [('single focus', '한 가지에 집중'), ('monotasking', '단일 작업')],
    ex: 'Multitasking while studying often lowers your focus.',
    exampleKo: '공부하면서 멀티태스킹을 하면 집중력이 떨어지기 쉽다.',
  ),
  _g(
    'multimillionaire',
    '수백만 장자',
    structureKo: 'multi(여러) + million(백만) + aire(소유자) = 수백만을 가진 사람',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'million', 'role': 'root', 'meaning_ko': '백만'},
      {'form': 'aire', 'role': 'suffix', 'meaning_ko': '~을 가진 사람'},
    ],
    syns: [('very wealthy person', '매우 부유한 사람'), ('rich investor', '부유한 투자자')],
    ants: [('pauper', '거지'), ('ordinary worker', '평범한 근로자')],
    ex: 'The startup founder became a multimillionaire in five years.',
    exampleKo: '그 스타트업 창업자는 5년 만에 수백만 장자가 되었다.',
  ),
  _g(
    'multiplex',
    '멀티플렉스, 복합 영화관',
    structureKo: 'multi(여러) + plex(겹치다) = 여러 개가 겹친 = 복합 영화관',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'plex', 'role': 'root', 'meaning_ko': '겹치다, 접다'},
    ],
    syns: [('cinema complex', '복합 영화관'), ('movie theater chain', '영화관 체인')],
    ants: [('single-screen theater', '단관 극장')],
    ex: 'We bought tickets at the downtown multiplex on Saturday.',
    exampleKo: '우리는 토요일에 시내 멀티플렉스에서 표를 샀다.',
  ),
  _g(
    'multichannel',
    '다채널',
    structureKo: 'multi(여러) + channel(채널) = 여러 채널',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'channel', 'role': 'root', 'meaning_ko': '채널, 통로'},
    ],
    syns: [('many channels', '여러 채널'), ('broadcast network', '방송망')],
    ants: [('single channel', '단일 채널')],
    ex: 'The store uses a multichannel strategy online and in shops.',
    exampleKo: '그 가게는 온라인과 매장을 함께 쓰는 다채널 전략을 쓴다.',
  ),
  _g(
    'multitrack',
    '다중 트랙, 여러 선로',
    structureKo: 'multi(여러) + track(선로·트랙) = 여러 트랙',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'track', 'role': 'root', 'meaning_ko': '선로, 트랙'},
    ],
    syns: [('several lanes', '여러 차선'), ('multi-lane path', '다차선 경로')],
    ants: [('single track', '단일 선로')],
    ex: 'The band recorded vocals on a separate multitrack layer.',
    exampleKo: '그 밴드는 보컬을 별도의 다중 트랙 레이어에 녹음했다.',
  ),
  _g(
    'multicultural',
    '다문화의',
    structureKo: 'multi(여러) + cultural(문화의) = 여러 문화의',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'cultural', 'role': 'root', 'meaning_ko': '문화의'},
    ],
    syns: [('diverse', '다양한'), ('cross-cultural', '문화 간의')],
    ants: [('monocultural', '단일 문화의'), ('homogeneous', '동질적인')],
    ex: 'We live in a multicultural city with many languages.',
    exampleKo: '우리는 여러 언어가 쓰이는 다문화 도시에 산다.',
  ),
  _g(
    'multilingual',
    '다국어의, 여러 언어를 하는',
    structureKo: 'multi(여러) + lingual(언어의) = 여러 언어의',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'lingual', 'role': 'root', 'meaning_ko': '언어의'},
    ],
    syns: [('polyglot', '다국어 사용자'), ('bilingual plus', '두 언어 이상')],
    ants: [('monolingual', '단일 언어의')],
    ex: 'The multilingual guide helped tourists from three countries.',
    exampleKo: '다국어 가이드가 세 나라 관광객을 도왔다.',
  ),
  _g(
    'multipurpose',
    '다목적의',
    structureKo: 'multi(여러) + purpose(목적) = 여러 목적의',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'purpose', 'role': 'root', 'meaning_ko': '목적'},
    ],
    syns: [('versatile', '다용도의'), ('all-purpose', '만능의')],
    ants: [('single-purpose', '단일 목적의'), ('specialized', '전문적인')],
    ex: 'This multipurpose hall hosts concerts and school events.',
    exampleKo: '이 다목적 홀에서는 콘서트와 학교 행사가 열린다.',
  ),
  _g(
    'multicolor',
    '여러 색의, 다색의',
    structureKo: 'multi(여러) + color(색) = 여러 색의',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'color', 'role': 'root', 'meaning_ko': '색'},
    ],
    syns: [('colorful', '다채로운'), ('polychrome', '다색의')],
    ants: [('monochrome', '단색의'), ('colorless', '무색의')],
    ex: 'Children drew a multicolor rainbow across the sky.',
    exampleKo: '아이들은 하늘에 여러 색 무지개를 그렸다.',
  ),
  _g(
    'multilateral',
    '다자간의, 여러 당사자의',
    structureKo: 'multi(여러) + lateral(측면의) = 여러 쪽이 관여하는 = 다자간의',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'lateral', 'role': 'root', 'meaning_ko': '측면의, 측의'},
    ],
    syns: [('many-sided', '여러 방면의'), ('international joint', '국제 공동의')],
    ants: [('bilateral', '양자간의'), ('unilateral', '일방적인')],
    ex: 'Nations signed a multilateral agreement on climate action.',
    exampleKo: '여러 나라가 기후 대응 다자간 협정에 서명했다.',
  ),
  _g(
    'multinational',
    '다국적의',
    structureKo: 'multi(여러) + national(국가의) = 여러 국가에 걸친',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'national', 'role': 'root', 'meaning_ko': '국가의'},
    ],
    syns: [('global company', '글로벌 기업'), ('international', '국제적인')],
    ants: [('local', '지역의'), ('domestic', '국내의')],
    ex: 'The multinational firm has offices in twelve countries.',
    exampleKo: '그 다국적 기업은 12개국에 사무소가 있다.',
  ),
  _g(
    'multigrain',
    '여러 곡물의, 잡곡의',
    structureKo: 'multi(여러) + grain(곡물) = 여러 곡물의',
    parts: [
      {'form': 'multi', 'role': 'prefix', 'meaning_ko': '여러'},
      {'form': 'grain', 'role': 'root', 'meaning_ko': '곡물'},
    ],
    syns: [('mixed grain', '혼합 곡물'), ('whole-grain blend', '통곡물 혼합')],
    ants: [('single grain', '단일 곡물'), ('refined flour', '정제 밀가루')],
    ex: 'She bought multigrain bread for a healthier breakfast.',
    exampleKo: '그녀는 더 건강한 아침을 위해 잡곡 빵을 샀다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'multimedia': _ClozeCfg(
    blank: 'multimedia',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multimedia'},
  ),
  'multivitamin': _ClozeCfg(
    blank: 'multivitamin',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multivitamin'},
  ),
  'multiplier': _ClozeCfg(
    blank: 'multiplier',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multiplier'},
  ),
  'multimeter': _ClozeCfg(
    blank: 'multimeter',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'multimeter'},
  ),
  'multiverse': _ClozeCfg(
    blank: 'multiverse',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multiverse'},
  ),
  'multiculturalism': _ClozeCfg(
    blank: 'multiculturalism',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'multiculturalism'},
  ),
  'multitasking': _ClozeCfg(
    blank: 'Multitasking',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multitasking'},
  ),
  'multimillionaire': _ClozeCfg(
    blank: 'multimillionaire',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multimillionaire'},
  ),
  'multiplex': _ClozeCfg(
    blank: 'multiplex',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'multiplex'},
  ),
  'multichannel': _ClozeCfg(
    blank: 'multichannel',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multichannel'},
  ),
  'multitrack': _ClozeCfg(
    blank: 'multitrack',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multitrack'},
  ),
  'multicultural': _ClozeCfg(
    blank: 'multicultural',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'first',
      'number': 'plural',
    },
    extraForms: {'past': 'multicultural'},
  ),
  'multilingual': _ClozeCfg(
    blank: 'multilingual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multilingual'},
  ),
  'multipurpose': _ClozeCfg(
    blank: 'multipurpose',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multipurpose'},
  ),
  'multicolor': _ClozeCfg(
    blank: 'multicolor',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'multicolor'},
  ),
  'multilateral': _ClozeCfg(
    blank: 'multilateral',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'multilateral'},
  ),
  'multinational': _ClozeCfg(
    blank: 'multinational',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multinational'},
  ),
  'multigrain': _ClozeCfg(
    blank: 'multigrain',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'multigrain'},
  ),
};