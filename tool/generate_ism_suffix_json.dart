// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ism 접미어 단어장 JSON 생성 — 접미어 시리즈 동일 형식·정책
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
    'description': '중등 -ism 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ism',
      'meaning_ko': '~주의, ~학, 상태',
      'note_ko':
          "-ism은 명사(또는 형용사) 뒤에 붙어 '~주의', '~학', '상태·행위' 등을 나타내는 명사를 만듭니다. "
          'tour→tourism(관광), optim→optimism(낙관주의), real→realism(사실주의)처럼 '
          '사상·학문·상태를 구체적인 명사로 바꿀 때 씁니다. '
          'capitalist(자본가)처럼 -ist(～하는 사람)와 짝을 이루기도 합니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ism',
        'grade': 'middle',
        'name_ko': '-ism 접미어',
        'name_en': 'Suffix -ism',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ism_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ism suffix groups to $path');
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
    'tourism',
    '관광, 관광업',
    priority: 3,
    structureKo: 'tour(여행) + ism(활동·상태) = 관광',
    parts: [
      {'form': 'tour', 'role': 'root', 'meaning_ko': '여행'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의, 상태'},
    ],
    syns: [('travel', '여행'), ('sightseeing', '관광')],
    ants: [('isolation', '고립')],
    ex: 'Coastal tourism brings jobs to small towns every summer.',
    exampleKo: '해안 관광은 매년 여름 소도시에 일자리를 가져다 준다.',
  ),
  _g(
    'optimism',
    '낙관주의, 긍정적 태도',
    priority: 3,
    structureKo: 'optim(최선) + ism(~주의) = 낙관주의',
    parts: [
      {'form': 'optim', 'role': 'root', 'meaning_ko': '최선, 좋음'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('hopefulness', '희망'), ('confidence', '자신감')],
    ants: [('pessimism', '비관주의')],
    ex: 'Her optimism helped the team finish the difficult project.',
    exampleKo: '그녀의 낙관주의가 팀이 어려운 프로젝트를 끝내는 데 도움이 되었다.',
  ),
  _g(
    'realism',
    '사실주의, 현실성',
    priority: 3,
    structureKo: 'real(현실) + ism(~주의) = 사실주의',
    parts: [
      {'form': 'real', 'role': 'root', 'meaning_ko': '현실'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('authenticity', '진실성'), ('truthfulness', '진실함')],
    ants: [('idealism', '이상주의')],
    ex: 'The film is praised for its realism about school life.',
    exampleKo: '그 영화는 학교 생활에 대한 사실주의로 칭찬받는다.',
  ),
  _g(
    'heroism',
    '영웅적 행동, 용기',
    priority: 3,
    structureKo: 'hero(영웅) + ism(상태) = 영웅적 행동',
    parts: [
      {'form': 'hero', 'role': 'root', 'meaning_ko': '영웅'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '상태·행위'},
    ],
    syns: [('bravery', '용기'), ('courage', '용맹')],
    ants: [('cowardice', '비겁')],
    ex: 'Firefighters showed heroism during the downtown rescue.',
    exampleKo: '소방관들은 시내 구조 작업 중 영웅적 행동을 보였다.',
  ),
  _g(
    'journalism',
    '저널리즘, 언론',
    priority: 3,
    structureKo: 'journal(일지·신문) + ism(학·활동) = 저널리즘',
    parts: [
      {'form': 'journal', 'role': 'root', 'meaning_ko': '일지, 신문'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~학, 활동'},
    ],
    syns: [('reporting', '보도'), ('press', '언론')],
    ants: [('silence', '침묵')],
    ex: 'Students studied journalism by writing short news reports.',
    exampleKo: '학생들은 짧은 뉴스 기사를 써 보며 저널리즘을 공부했다.',
  ),
  _g(
    'mechanism',
    '기계 장치, 작동 원리',
    priority: 3,
    structureKo: 'mechan(기계) + ism(구조) = 기계 장치',
    parts: [
      {'form': 'mechan', 'role': 'root', 'meaning_ko': '기계'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '구조·원리'},
    ],
    syns: [('device', '장치'), ('apparatus', '기구')],
    ants: [('chaos', '혼란')],
    ex: 'The clock mechanism stopped when the spring broke.',
    exampleKo: '스프링이 부러지자 시계 기계 장치가 멈췄다.',
  ),
  _g(
    'organism',
    '생물, 유기체',
    priority: 2,
    structureKo: 'organ(기관) + ism(유기체) = 생물',
    parts: [
      {'form': 'organ', 'role': 'root', 'meaning_ko': '기관, 조직'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '유기체·상태'},
    ],
    syns: [('creature', '생물'), ('being', '존재')],
    ants: [('object', '사물')],
    ex: 'Each organism in the pond depends on clean water.',
    exampleKo: '연못의 각 생물은 깨끗한 물에 의존한다.',
  ),
  _g(
    'patriotism',
    '애국심',
    priority: 2,
    structureKo: 'patriot(애국자) + ism(~주의) = 애국심',
    parts: [
      {'form': 'patriot', 'role': 'root', 'meaning_ko': '애국자'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('loyalty', '충성'), ('devotion', '헌신')],
    ants: [('treason', '배신')],
    ex: 'The parade expressed quiet patriotism after the storm.',
    exampleKo: '퍼레이드는 폭풍 이후 조용한 애국심을 표현했다.',
  ),
  _g(
    'criticism',
    '비평, 비판',
    priority: 2,
    structureKo: 'critic(비평가) + ism(활동) = 비평',
    parts: [
      {'form': 'critic', 'role': 'root', 'meaning_ko': '비평가'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '활동·상태'},
    ],
    syns: [('review', '평가'), ('evaluation', '검토')],
    ants: [('praise', '칭찬')],
    ex: 'Constructive criticism improved her essay before submission.',
    exampleKo: '건설적인 비평이 제출 전 그녀의 에세이를 개선했다.',
  ),
  _g(
    'vandalism',
    '기물 파손, 반사회적 행위',
    priority: 2,
    structureKo: 'vandal(파괴자) + ism(행위) = 기물 파손',
    parts: [
      {'form': 'vandal', 'role': 'root', 'meaning_ko': '파괴자'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '행위·상태'},
    ],
    syns: [('destruction', '파괴'), ('damage', '손상')],
    ants: [('preservation', '보존')],
    ex: 'Graffiti vandalism damaged the walls of the subway station.',
    exampleKo: '그래피티 기물 파손이 지하철역 벽을 손상시켰다.',
  ),
  _g(
    'romanticism',
    '낭만주의',
    priority: 2,
    structureKo: 'romantic(낭만적) + ism(~주의) = 낭만주의',
    parts: [
      {'form': 'romantic', 'role': 'root', 'meaning_ko': '낭만적'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('emotion', '감정'), ('sentiment', '정서')],
    ants: [('realism', '사실주의')],
    ex: 'The poem reflects romanticism with images of moonlight.',
    exampleKo: '그 시는 달빛 이미지로 낭만주의를 반영한다.',
  ),
  _g(
    'athleticism',
    '운동 능력, 체육적 재능',
    priority: 2,
    structureKo: 'athletic(운동의) + ism(능력) = 운동 능력',
    parts: [
      {'form': 'athletic', 'role': 'root', 'meaning_ko': '운동의'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '능력·상태'},
    ],
    syns: [('fitness', '체력'), ('agility', '민첩함')],
    ants: [('weakness', '약함')],
    ex: 'His athleticism impressed coaches during spring tryouts.',
    exampleKo: '그의 운동 능력은 봄 선발 시험에서 코치들을 감동시켰다.',
  ),
  _g(
    'magnetism',
    '매력, 자석력',
    priority: 1,
    structureKo: 'magnet(자석) + ism(성질) = 매력',
    parts: [
      {'form': 'magnet', 'role': 'root', 'meaning_ko': '자석'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '성질·상태'},
    ],
    syns: [('charm', '매력'), ('attraction', '끌림')],
    ants: [('repulsion', '거부감')],
    ex: 'The speaker\'s magnetism kept the audience listening closely.',
    exampleKo: '연사의 매력이 청중이 집중해서 듣게 했다.',
  ),
  _g(
    'capitalism',
    '자본주의',
    priority: 1,
    structureKo: 'capital(자본) + ism(~주의) = 자본주의',
    parts: [
      {'form': 'capital', 'role': 'root', 'meaning_ko': '자본'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('commerce', '상업'), ('enterprise', '기업')],
    ants: [('socialism', '사회주의')],
    ex: 'The class debated how capitalism affects local shop owners.',
    exampleKo: '학급은 자본주의가 지역 상점 주인에게 어떤 영향을 미치는지 토론했다.',
  ),
  _g(
    'modernism',
    '모더니즘, 현대주의',
    priority: 1,
    structureKo: 'modern(현대) + ism(~주의) = 현대주의',
    parts: [
      {'form': 'modern', 'role': 'root', 'meaning_ko': '현대'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('innovation', '혁신'), ('progress', '진보')],
    ants: [('tradition', '전통')],
    ex: 'The gallery exhibit explained modernism in twentieth-century art.',
    exampleKo: '갤러리 전시는 20세기 예술의 현대주의를 설명했다.',
  ),
  _g(
    'antagonism',
    '적대감, 대립',
    priority: 1,
    structureKo: 'antagon(대립) + ism(상태) = 적대감',
    parts: [
      {'form': 'antagon', 'role': 'root', 'meaning_ko': '대립, 적대'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '상태'},
    ],
    syns: [('hostility', '적대'), ('rivalry', '경쟁')],
    ants: [('harmony', '조화')],
    ex: 'Long antagonism between clubs ended with a shared fundraiser.',
    exampleKo: '동아리 간 오랜 적대감은 함께하는 모금 행사로 끝났다.',
  ),
  _g(
    'individualism',
    '개인주의',
    priority: 1,
    structureKo: 'individual(개인) + ism(~주의) = 개인주의',
    parts: [
      {'form': 'individual', 'role': 'root', 'meaning_ko': '개인'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('independence', '독립'), ('selfhood', '자아')],
    ants: [('collectivism', '집단주의')],
    ex: 'The essay explores individualism in a connected digital age.',
    exampleKo: '그 에세이는 연결된 디지털 시대의 개인주의를 탐구한다.',
  ),
  _g(
    'altruism',
    '이타주의, 남을 위한 행동',
    priority: 1,
    structureKo: 'altru(타인) + ism(~주의) = 이타주의',
    parts: [
      {'form': 'altru', 'role': 'root', 'meaning_ko': '타인, 남'},
      {'form': 'ism', 'role': 'suffix', 'meaning_ko': '~주의'},
    ],
    syns: [('generosity', '관대함'), ('selflessness', '이타심')],
    ants: [('selfishness', '이기심')],
    ex: 'Her altruism showed when she tutored younger students for free.',
    exampleKo: '그녀는 어린 학생들을 무료로 가르쳐 줄 때 이타주의를 보였다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'tourism': _ClozeCfg(
    blank: 'tourism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'tourism'},
  ),
  'optimism': _ClozeCfg(
    blank: 'optimism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'optimism'},
  ),
  'realism': _ClozeCfg(
    blank: 'realism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'realism'},
  ),
  'heroism': _ClozeCfg(
    blank: 'heroism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'heroism'},
  ),
  'journalism': _ClozeCfg(
    blank: 'journalism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'plural',
    },
    extraForms: {'past': 'journalism'},
  ),
  'mechanism': _ClozeCfg(
    blank: 'mechanism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mechanism'},
  ),
  'organism': _ClozeCfg(
    blank: 'organism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'organism'},
  ),
  'patriotism': _ClozeCfg(
    blank: 'patriotism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'patriotism'},
  ),
  'criticism': _ClozeCfg(
    blank: 'criticism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'criticism'},
  ),
  'vandalism': _ClozeCfg(
    blank: 'vandalism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'vandalism'},
  ),
  'romanticism': _ClozeCfg(
    blank: 'romanticism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'romanticism'},
  ),
  'athleticism': _ClozeCfg(
    blank: 'athleticism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'athleticism'},
  ),
  'magnetism': _ClozeCfg(
    blank: 'magnetism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'magnetism'},
  ),
  'capitalism': _ClozeCfg(
    blank: 'capitalism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'capitalism'},
  ),
  'modernism': _ClozeCfg(
    blank: 'modernism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'modernism'},
  ),
  'antagonism': _ClozeCfg(
    blank: 'antagonism',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'antagonism'},
  ),
  'individualism': _ClozeCfg(
    blank: 'individualism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'individualism'},
  ),
  'altruism': _ClozeCfg(
    blank: 'altruism',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'altruism'},
  ),
};