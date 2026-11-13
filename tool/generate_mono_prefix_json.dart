// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 mono- 접두어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 mono- 접두어 — 형태(접두어+어근+접미어) 유추 학습용',
    'prefix_intro': {
      'form': 'mono-',
      'meaning_ko': '하나의, 단일의',
      'note_ko':
          "mono-는 'one / single'의 뜻으로, poly-(여러)와 대비됩니다. "
          'logue→monologue(혼자 말하기), tone→monotone(한 가지 음), '
          'rail→monorail(한 줄 선로)처럼 하나뿐임을 나타냅니다.',
    },
    'themes': [
      {
        'id': 'middle_prefix_mono',
        'grade': 'middle',
        'name_ko': 'mono- 접두어',
        'name_en': 'Prefix mono-',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'mixed',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_mono_prefix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} mono- prefix groups to $path');
}

String _posFor(String en) {
  if (_nouns.contains(en)) return 'noun';
  return 'adjective';
}

const _nouns = {
  'monopoly',
  'monologue',
  'monotone',
  'monochrome',
  'monorail',
  'monogamy',
  'monoxide',
  'monocle',
  'monosyllable',
  'monogram',
  'monotheism',
  'monolith',
  'monoculture',
  'mononucleosis',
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
    'monopoly',
    '독점, 독점권',
    priority: 3,
    structureKo: 'mono(하나) + poly(팔다) = 한 곳만 팔 수 있음 = 독점',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'poly', 'role': 'root', 'meaning_ko': '팔다'},
    ],
    syns: [('exclusive control', '배타적 지배'), ('single seller', '단일 판매자')],
    ants: [('competition', '경쟁'), ('free market', '자유 시장')],
    ex: 'The board game teaches how a monopoly controls prices.',
    exampleKo: '그 보드게임은 독점이 가격을 지배하는 방식을 가르친다.',
  ),
  _g(
    'monologue',
    '독백, 혼자 하는 말',
    priority: 3,
    structureKo: 'mono(혼자) + logue(말) = 혼자 하는 말 = 독백',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '혼자, 하나'},
      {'form': 'logue', 'role': 'root', 'meaning_ko': '말'},
    ],
    syns: [('solo speech', '혼자 연설'), ('one-person talk', '한 사람 대사')],
    ants: [('dialogue', '대화'), ('conversation', '회화')],
    ex: 'The actor began a funny monologue on stage.',
    exampleKo: '배우는 무대에서 재미있는 독백을 시작했다.',
  ),
  _g(
    'monotone',
    '단조로운 억양, 단음',
    priority: 3,
    structureKo: 'mono(하나) + tone(음) = 한 가지 음만 = 단조',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'tone', 'role': 'root', 'meaning_ko': '음, 억양'},
    ],
    syns: [('flat voice', '단조로운 목소리'), ('same pitch', '같은 음높이')],
    ants: [('variety of tone', '다양한 억양')],
    ex: 'He read the list in a boring monotone.',
    exampleKo: '그는 지루한 단조 억양으로 목록을 읽었다.',
  ),
  _g(
    'monochrome',
    '단색의, 흑백의',
    priority: 3,
    structureKo: 'mono(하나) + chrome(색) = 한 가지 색 = 단색',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'chrome', 'role': 'root', 'meaning_ko': '색'},
    ],
    syns: [('black and white', '흑백'), ('single color', '단일 색')],
    ants: [('multicolor', '다색'), ('colorful', '다채로운')],
    ex: 'The photo contest accepted monochrome images only.',
    exampleKo: '사진 공모전은 흑백 작품만 받았다.',
  ),
  _g(
    'monorail',
    '모노레일, 단일 레일 열차',
    priority: 3,
    structureKo: 'mono(하나) + rail(레일) = 레일이 하나 = 모노레일',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'rail', 'role': 'root', 'meaning_ko': '레일, 철로'},
    ],
    syns: [('single-track train', '단선 열차'), ('overhead rail', '가공 레일')],
    ants: [('subway', '지하철'), ('dual track', '복선')],
    ex: 'Tourists rode the monorail above the theme park.',
    exampleKo: '관광객들은 테마파크 위 모노레일을 탔다.',
  ),
  _g(
    'monolingual',
    '단일 언어의, 한 언어만 하는',
    priority: 3,
    structureKo: 'mono(하나) + lingual(언어의) = 한 언어의',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'lingual', 'role': 'root', 'meaning_ko': '언어의'},
    ],
    syns: [('one-language', '단일 언어'), ('non-bilingual', '이중언어 아님')],
    ants: [('bilingual', '이중언어의'), ('multilingual', '다국어의')],
    ex: 'A monolingual dictionary explains words in one language.',
    exampleKo: '단일 언어 사전은 한 언어로 단어를 설명한다.',
  ),
  _g(
    'monotonous',
    '단조로운, 지루하게 같은',
    priority: 2,
    structureKo: 'mono(하나) + ton(음) + ous = 한 가지 음만 있는 = 단조로운',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'ton', 'role': 'root', 'meaning_ko': '음'},
      {'form': 'ous', 'role': 'suffix', 'meaning_ko': '~한'},
    ],
    syns: [('boring', '지루한'), ('repetitive', '반복적인')],
    ants: [('varied', '다양한'), ('exciting', '흥미로운')],
    ex: 'The monotonous alarm beeped every ten seconds.',
    exampleKo: '단조로운 경보음이 10초마다 울렸다.',
  ),
  _g(
    'monogamy',
    '일부일처제, 한 배우자',
    priority: 2,
    structureKo: 'mono(하나) + gamy(결혼) = 한 번 결혼 = 일부일처',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'gamy', 'role': 'root', 'meaning_ko': '결혼'},
    ],
    syns: [('single partner', '한 파트너'), ('one spouse', '한 배우자')],
    ants: [('polygamy', '다혼')],
    ex: 'Swans are famous for monogamy in nature documentaries.',
    exampleKo: '백조는 자연 다큐멘터리에서 일부일처로 유명하다.',
  ),
  _g(
    'monoxide',
    '일산화물',
    priority: 2,
    structureKo: 'mono(하나) + oxide(산화물) = 산소 하나 결합 = 일산화물',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'oxide', 'role': 'root', 'meaning_ko': '산화물'},
    ],
    syns: [('single oxygen compound', '산소 1개 화합물')],
    ants: [('dioxide', '이산화물')],
    ex: 'Carbon monoxide is dangerous in closed garages.',
    exampleKo: '일산화탄소는 닫힌 차고에서 위험하다.',
  ),
  _g(
    'monocle',
    '외알 안경(한쪽 렌즈)',
    priority: 2,
    structureKo: 'mono(하나) + cle(눈) = 한쪽 눈용 렌즈 = 외알 안경',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'cle', 'role': 'root', 'meaning_ko': '눈'},
    ],
    syns: [('single lens', '단일 렌즈'), ('one-eye glass', '한쪽 안경')],
    ants: [('glasses pair', '양안 안경')],
    ex: 'The cartoon villain wore a shiny monocle.',
    exampleKo: '그 만화 악당은 반짝이는 외알 안경을 썼다.',
  ),
  _g(
    'monosyllable',
    '단음절어',
    priority: 2,
    structureKo: 'mono(하나) + syllable(음절) = 음절이 하나 = 단음절',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'syllable', 'role': 'root', 'meaning_ko': '음절'},
    ],
    syns: [('one-syllable word', '한 음절 단어')],
    ants: [('polysyllable', '다음절어')],
    ex: 'Yes and no are common monosyllables in English.',
    exampleKo: 'yes와 no는 영어에서 흔한 단음절어이다.',
  ),
  _g(
    'monogram',
    '모노그램, 이니셜 표시',
    priority: 2,
    structureKo: 'mono(하나) + gram(글자) = 글자를 하나로 합침 = 모노그램',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'gram', 'role': 'root', 'meaning_ko': '글자, 기록'},
    ],
    syns: [('initials logo', '이니셜 로고'), ('letter mark', '문자 표시')],
    ants: [('full signature', '전체 서명')],
    ex: 'Her towel had a blue monogram on the corner.',
    exampleKo: '그녀의 수건 모서리에는 파란 모노그램이 있었다.',
  ),
  _g(
    'monotheism',
    '일신교, 한 신을 믿는 신앙',
    priority: 1,
    structureKo: 'mono(하나) + theism(신앙) = 한 신만 믿음 = 일신교',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'theism', 'role': 'root', 'meaning_ko': '신앙'},
    ],
    syns: [('one-god belief', '한 신 신앙')],
    ants: [('polytheism', '다신교')],
    ex: 'The lesson compared monotheism and polytheism briefly.',
    exampleKo: '수업은 일신교와 다신교를 간략히 비교했다.',
  ),
  _g(
    'monolith',
    '거대 단일 구조물, 모노리스',
    priority: 1,
    structureKo: 'mono(하나) + lith(돌) = 한 덩어리 돌 = 거대 구조물',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'lith', 'role': 'root', 'meaning_ko': '돌'},
    ],
    syns: [('single stone block', '단일 석재'), ('huge pillar', '거대 기둥')],
    ants: [('fragments', '조각들')],
    ex: 'A black monolith stood alone in the desert scene.',
    exampleKo: '검은 모노리스가 사막 장면에 홀로 서 있었다.',
  ),
  _g(
    'monochromatic',
    '단색의, 한 파장의',
    priority: 1,
    structureKo: 'mono(하나) + chromatic(색의) = 한 가지 색의',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'chromatic', 'role': 'root', 'meaning_ko': '색의'},
    ],
    syns: [('single-color', '단일 색'), ('one hue', '한 색조')],
    ants: [('multicolored', '다색의')],
    ex: 'The laser produced a monochromatic red beam.',
    exampleKo: '레이저는 단색의 빨간 빔을 만들었다.',
  ),
  _g(
    'monoculture',
    '단작, 단일 작물 재배',
    priority: 1,
    structureKo: 'mono(하나) + culture(재배) = 한 가지 작물만 재배',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'culture', 'role': 'root', 'meaning_ko': '재배, 문화'},
    ],
    syns: [('single crop', '단일 작물'), ('one-species farm', '한 종 농장')],
    ants: [('crop diversity', '작물 다양성')],
    ex: 'Monoculture can weaken soil over many seasons.',
    exampleKo: '단작은 여러 시즌에 걸쳐 토양을 약하게 할 수 있다.',
  ),
  _g(
    'monolithic',
    '거대 단일체의, 획일적인',
    priority: 1,
    structureKo: 'mono(하나) + lith(돌) + ic = 한 덩어리 같은',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'lith', 'role': 'root', 'meaning_ko': '돌'},
      {'form': 'ic', 'role': 'suffix', 'meaning_ko': '~의'},
    ],
    syns: [('massive single block', '거대 단일 덩어리'), ('uniform', '획일적인')],
    ants: [('modular', '모듈식'), ('divided', '나뉜')],
    ex: 'Critics called the old system too monolithic to change.',
    exampleKo: '비평가들은 옛 체계가 너무 획일적이라 바꾸기 어렵다고 했다.',
  ),
  _g(
    'mononucleosis',
    '단핵구증(감염병)',
    priority: 1,
    structureKo: 'mono(하나) + nucleus(핵) + osis = 단핵구 관련 질환',
    parts: [
      {'form': 'mono', 'role': 'prefix', 'meaning_ko': '하나'},
      {'form': 'nucleus', 'role': 'root', 'meaning_ko': '핵'},
      {'form': 'osis', 'role': 'suffix', 'meaning_ko': '질환'},
    ],
    syns: [('mono illness', '단핵구병'), ('kissing disease', '키스병')],
    ants: [('healthy blood', '건강한 혈액')],
    ex: 'The nurse explained rest is key for mononucleosis recovery.',
    exampleKo: '간호사는 단핵구증 회복에 휴식이 중요하다고 설명했다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'monopoly': _ClozeCfg(
    blank: 'monopoly',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monopoly'},
  ),
  'monologue': _ClozeCfg(
    blank: 'monologue',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monologue'},
  ),
  'monotone': _ClozeCfg(
    blank: 'monotone',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monotone'},
  ),
  'monochrome': _ClozeCfg(
    blank: 'monochrome',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monochrome'},
  ),
  'monorail': _ClozeCfg(
    blank: 'monorail',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'monorail'},
  ),
  'monolingual': _ClozeCfg(
    blank: 'monolingual',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monolingual'},
  ),
  'monotonous': _ClozeCfg(
    blank: 'monotonous',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monotonous'},
  ),
  'monogamy': _ClozeCfg(
    blank: 'monogamy',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monogamy'},
  ),
  'monoxide': _ClozeCfg(
    blank: 'monoxide',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monoxide'},
  ),
  'monocle': _ClozeCfg(
    blank: 'monocle',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monocle'},
  ),
  'monosyllable': _ClozeCfg(
    blank: 'monosyllables',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'monosyllable'},
  ),
  'monogram': _ClozeCfg(
    blank: 'monogram',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monogram'},
  ),
  'monotheism': _ClozeCfg(
    blank: 'monotheism',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monotheism'},
  ),
  'monolith': _ClozeCfg(
    blank: 'monolith',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monolith'},
  ),
  'monochromatic': _ClozeCfg(
    blank: 'monochromatic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monochromatic'},
  ),
  'monoculture': _ClozeCfg(
    blank: 'Monoculture',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monoculture'},
  ),
  'monolithic': _ClozeCfg(
    blank: 'monolithic',
    agreement: {
      'word_class': 'adjective',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'monolithic'},
  ),
  'mononucleosis': _ClozeCfg(
    blank: 'mononucleosis',
    agreement: {
      'word_class': 'adjective',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mononucleosis'},
  ),
};