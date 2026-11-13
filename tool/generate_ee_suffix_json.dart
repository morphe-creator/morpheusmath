// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// 중등 -ee 접미어 단어장 JSON 생성 — 접두어 시리즈 동일 형식·정책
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
    'description': '중등 -ee 접미어 — 형태(어근+접미어) 유추 학습용',
    'suffix_intro': {
      'form': '-ee',
      'meaning_ko': '~당하는 사람',
      'note_ko':
          "-ee는 '~당하는 사람, ~을 받는 사람'을 뜻합니다. "
          'employer(고용하는 사람=고용주)와 employee(고용당하는 사람=직원)처럼 '
          '-er가 행위를 하는 사람, -ee가 그 행위를 받는 사람으로 짝을 이루는 경우가 많습니다. '
          'pay→payee(돈을 받는 사람), train→trainee(훈련받는 사람)도 같은 패턴입니다.',
    },
    'themes': [
      {
        'id': 'middle_suffix_ee',
        'grade': 'middle',
        'name_ko': '-ee 접미어',
        'name_en': 'Suffix -ee',
        'quiz_type': 'cloze_handwriting',
        'default_pos': 'noun',
        'words': words,
        'groups': groups,
      },
    ],
  };

  const path = 'assets/words/middle_ee_suffix.json';
  File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  print('Wrote ${groups.length} -ee suffix groups to $path');
}

String _posFor(String en) => 'noun';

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
    'employee',
    '직원, 피고용인',
    priority: 3,
    structureKo: 'employ(고용하다) + -ee = 고용당하는 사람',
    parts: [
      {'form': 'employ', 'role': 'root', 'meaning_ko': '고용하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('worker', '근로자'), ('staffer', '직원')],
    ants: [('employer', '고용주')],
    ex: 'Every employee must wear an ID badge at work.',
    exampleKo: '모든 직원은 직장에서 신분증을 착용해야 한다.',
  ),
  _g(
    'trainee',
    '수습생, 연수생',
    priority: 3,
    structureKo: 'train(훈련하다) + -ee = 훈련받는 사람',
    parts: [
      {'form': 'train', 'role': 'root', 'meaning_ko': '훈련하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('apprentice', '견습생'), ('intern', '인턴')],
    ants: [('trainer', '훈련자')],
    ex: 'The trainee learned how to use the cash register.',
    exampleKo: '수습생은 계산대 사용법을 배웠다.',
  ),
  _g(
    'interviewee',
    '면접 대상자',
    priority: 3,
    structureKo: 'interview(면접하다) + -ee = 면접받는 사람',
    parts: [
      {'form': 'interview', 'role': 'root', 'meaning_ko': '면접하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('candidate', '지원자'), ('applicant', '응시자')],
    ants: [('interviewer', '면접관')],
    ex: 'The interviewee answered each question calmly.',
    exampleKo: '면접 대상자는 모든 질문에 침착하게 답했다.',
  ),
  _g(
    'referee',
    '심판',
    priority: 3,
    structureKo: 'refer(판정을 맡기다) + -ee = 판정을 받는 심판',
    parts: [
      {'form': 'refer', 'role': 'root', 'meaning_ko': '판정을 맡기다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('umpire', '심판'), ('judge', '심판')],
    ants: [('player', '선수')],
    ex: 'The referee stopped the game after a foul.',
    exampleKo: '심판은 파울 후 경기를 중단했다.',
  ),
  _g(
    'absentee',
    '결석자',
    priority: 3,
    structureKo: 'absent(결석한) + -ee = 결석한 사람',
    parts: [
      {'form': 'absent', 'role': 'root', 'meaning_ko': '결석한'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('no-show', '불참자'), ('truant', '무단 결석자')],
    ants: [('attendee', '참석자')],
    ex: 'An absentee must bring a note from a parent.',
    exampleKo: '결석자는 부모님 쪽지를 가져와야 한다.',
  ),
  _g(
    'attendee',
    '참석자',
    priority: 3,
    structureKo: 'attend(참석하다) + -ee = 참석하는 사람',
    parts: [
      {'form': 'attend', 'role': 'root', 'meaning_ko': '참석하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('participant', '참가자'), ('guest', '참석객')],
    ants: [('absentee', '결석자')],
    ex: 'Each attendee received a folder at the workshop.',
    exampleKo: '각 참석자는 워크숍에서 서류 봉투를 받았다.',
  ),
  _g(
    'nominee',
    '후보자',
    priority: 2,
    structureKo: 'nominate(지명하다) + -ee = 지명받은 사람',
    parts: [
      {'form': 'nominate', 'role': 'root', 'meaning_ko': '지명하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('candidate', '후보'), ('finalist', '최종 후보')],
    ants: [('nominator', '추천인')],
    ex: 'The nominee gave a short speech at the awards night.',
    exampleKo: '후보자는 시상식에서 짧은 연설을 했다.',
  ),
  _g(
    'appointee',
    '임명된 사람',
    priority: 2,
    structureKo: 'appoint(임명하다) + -ee = 임명받은 사람',
    parts: [
      {'form': 'appoint', 'role': 'root', 'meaning_ko': '임명하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('assignee', '임명자'), ('designee', '지정된 사람')],
    ants: [('appointer', '임명권자')],
    ex: 'The appointee will lead the student council next term.',
    exampleKo: '임명된 사람이 다음 학기 학생회를 이끌 것이다.',
  ),
  _g(
    'escapee',
    '탈출자, 도망자',
    priority: 2,
    structureKo: 'escape(탈출하다) + -ee = 탈출한 사람',
    parts: [
      {'form': 'escape', 'role': 'root', 'meaning_ko': '탈출하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('fugitive', '도주자'), ('runaway', '도망자')],
    ants: [('captor', '체포자')],
    ex: 'Police searched for the escapee near the river.',
    exampleKo: '경찰은 강 근처에서 탈출자를 수색했다.',
  ),
  _g(
    'returnee',
    '귀국자, 복귀자',
    priority: 2,
    structureKo: 'return(돌아오다) + -ee = 돌아온 사람',
    parts: [
      {'form': 'return', 'role': 'root', 'meaning_ko': '돌아오다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('homecomer', '귀환자'), ('repatriate', '귀국자')],
    ants: [('departee', '떠나는 사람')],
    ex: 'The returnee shared stories about life abroad.',
    exampleKo: '귀국자는 해외 생활 이야기를 나누었다.',
  ),
  _g(
    'invitee',
    '초대받은 사람',
    priority: 2,
    structureKo: 'invite(초대하다) + -ee = 초대받은 사람',
    parts: [
      {'form': 'invite', 'role': 'root', 'meaning_ko': '초대하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('guest', '초대 손님'), ('participant', '참여자')],
    ants: [('host', '주최자')],
    ex: 'Every invitee replied to the birthday invitation.',
    exampleKo: '모든 초대받은 사람이 생일 초대장에 답했다.',
  ),
  _g(
    'mentee',
    '멘티, 멘토링 받는 사람',
    priority: 2,
    structureKo: 'mentor(멘토) + -ee = 멘토링받는 사람',
    parts: [
      {'form': 'mentor', 'role': 'root', 'meaning_ko': '멘토, 지도하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('protégé', '제자'), ('learner', '학습자')],
    ants: [('mentor', '멘토')],
    ex: 'The mentee met her mentor once a week after school.',
    exampleKo: '멘티는 방과 후에 일주일에 한 번 멘토를 만났다.',
  ),
  _g(
    'payee',
    '수취인',
    priority: 1,
    structureKo: 'pay(지불하다) + -ee = 돈을 받는 사람',
    parts: [
      {'form': 'pay', 'role': 'root', 'meaning_ko': '지불하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('recipient', '수령인'), ('beneficiary', '수익자')],
    ants: [('payer', '지불자')],
    ex: 'Write the payee name clearly on the check.',
    exampleKo: '수표에 수취인 이름을 또렷하게 적어라.',
  ),
  _g(
    'vendee',
    '매수인',
    priority: 1,
    structureKo: 'vend(팔다) + -ee = 사는 사람',
    parts: [
      {'form': 'vend', 'role': 'root', 'meaning_ko': '팔다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('buyer', '구매자'), ('purchaser', '매수인')],
    ants: [('vendor', '판매자')],
    ex: 'The vendee signed the contract after reading it.',
    exampleKo: '매수인은 계약서를 읽은 뒤 서명했다.',
  ),
  _g(
    'mortgagee',
    '저당권자',
    priority: 1,
    structureKo: 'mortgage(저당) + -ee = 저당권을 가진 사람',
    parts: [
      {'form': 'mortgage', 'role': 'root', 'meaning_ko': '저당'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('lender', '대출자'), ('creditor', '채권자')],
    ants: [('mortgagor', '담보 제공자')],
    ex: 'The mortgagee holds the title until the loan is paid.',
    exampleKo: '저당권자는 대출이 갚아질 때까지 소유권을 보유한다.',
  ),
  _g(
    'honoree',
    '수상자',
    priority: 1,
    structureKo: 'honor(표창하다) + -ee = 표창받는 사람',
    parts: [
      {'form': 'honor', 'role': 'root', 'meaning_ko': '표창하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('laureate', '수상자'), ('recipient', '수여 대상자')],
    ants: [('presenter', '시상자')],
    ex: 'The honoree thanked the club for the scholarship.',
    exampleKo: '수상자는 장학금을 준 동아리에 감사를 표했다.',
  ),
  _g(
    'addressee',
    '수신인',
    priority: 1,
    structureKo: 'address(주소를 적다) + -ee = 받는 사람',
    parts: [
      {'form': 'address', 'role': 'root', 'meaning_ko': '주소를 적다, 말하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('recipient', '수신인'), ('receiver', '받는 사람')],
    ants: [('sender', '발신인')],
    ex: 'The addressee name was printed on the envelope.',
    exampleKo: '수신인 이름이 봉투에 인쇄되어 있었다.',
  ),
  _g(
    'transferee',
    '양수인',
    priority: 1,
    structureKo: 'transfer(양도하다) + -ee = 양도받는 사람',
    parts: [
      {'form': 'transfer', 'role': 'root', 'meaning_ko': '양도하다'},
      {'form': '-ee', 'role': 'suffix', 'meaning_ko': '~당하는 사람'},
    ],
    syns: [('recipient', '양수인'), ('assignee', '양수인')],
    ants: [('transferor', '양도인')],
    ex: 'The transferee received the keys to the apartment.',
    exampleKo: '양수인은 아파트 열쇠를 받았다.',
  ),
];

final _clozeFor = <String, _ClozeCfg>{
  'employee': _ClozeCfg(
    blank: 'employee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'employee'},
  ),
  'trainee': _ClozeCfg(
    blank: 'trainee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'trainee'},
  ),
  'interviewee': _ClozeCfg(
    blank: 'interviewee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'interviewee'},
  ),
  'referee': _ClozeCfg(
    blank: 'referee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'referee'},
  ),
  'absentee': _ClozeCfg(
    blank: 'absentee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'absentee'},
  ),
  'attendee': _ClozeCfg(
    blank: 'attendee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'attendee'},
  ),
  'nominee': _ClozeCfg(
    blank: 'nominee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'nominee'},
  ),
  'appointee': _ClozeCfg(
    blank: 'appointee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'future',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'appointee'},
  ),
  'escapee': _ClozeCfg(
    blank: 'escapee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'escapee'},
  ),
  'returnee': _ClozeCfg(
    blank: 'returnee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'returnee'},
  ),
  'invitee': _ClozeCfg(
    blank: 'invitee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'invitee'},
  ),
  'mentee': _ClozeCfg(
    blank: 'mentee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mentee'},
  ),
  'payee': _ClozeCfg(
    blank: 'payee',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'present',
      'person': 'second',
      'number': 'singular',
    },
    extraForms: {'past': 'payee'},
  ),
  'vendee': _ClozeCfg(
    blank: 'vendee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'vendee'},
  ),
  'mortgagee': _ClozeCfg(
    blank: 'mortgagee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'present',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'mortgagee'},
  ),
  'honoree': _ClozeCfg(
    blank: 'honoree',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'honoree'},
  ),
  'addressee': _ClozeCfg(
    blank: 'addressee',
    agreement: {
      'word_class': 'noun',
      'usage': 'attributive',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'addressee'},
  ),
  'transferee': _ClozeCfg(
    blank: 'transferee',
    agreement: {
      'word_class': 'noun',
      'usage': 'predicative',
      'tense': 'past',
      'person': 'third',
      'number': 'singular',
    },
    extraForms: {'past': 'transferee'},
  ),
};