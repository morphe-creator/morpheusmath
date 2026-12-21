import 'package:morpheusmath/features/english_grammar/data/grammar_agreement_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_article_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_article_zero_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_noun_kinds_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_five_patterns_intro_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_prep_phrase_intro_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_qty_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_intro_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_gerund_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_modal1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_modal2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_participle_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive4_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive5_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_passive6_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_phrasal_verb_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_prep_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_tense_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_cycle3_causative_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_perception_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_eval2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_coord_conj_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_coord_conj2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_coord_conj3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_coord_conj4_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_adv_clause2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_noun_clause1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_noun_clause2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_noun_clause3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_conj_summary_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_relative1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_relative2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_relative3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_relative4_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_relative5_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_rel_adv1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_rel_adv2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_rel_summary_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_participle_clause1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_participle_clause2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_participle_clause3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_participle_summary_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_comparison1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_comparison2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_comparison3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_comparison_summary_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_conditional1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_conditional2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_conditional3_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_conditional_summary_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_inversion1_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_inversion2_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_emphasis_neg_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_inv_emph_neg_summary_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_perf_prog_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_reported_speech_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_that_roles_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_that_what_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_to_v_gerund_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_verb_vs_verbal_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_infinitive_track.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_unit1_patterns.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 기초 1단원 트리 (표시 번호는 맵 unitIndex, ID는 저장용):
/// 00~01: 핵심·수식어구 / 주어·동사
/// 01B: 주어의 수 · 동사는 핵 주어를 따른다 (관사 앞)
/// ART: 관사1 · 정해진 것(the) / 정해지지 않은 것(a·an)
/// ARTB: 관사2 · 하나 · 그것 · 없음 (무관사·물질)
/// NOUN: 명사 종류의 길 (관사2 아래 칠지도 가지 · branchFromUnitIndex 4 · unitIndex 5)
/// FIVE: 핵심문장의 5가지 (unitIndex 6) — 메인 스파인
/// PREP: 전치사구 (unitIndex 7) — 명사 가지에서 오른쪽으로 이어짐 · branchFromUnitIndex 4
/// QTY: 수량표현 (07B · unitIndex 7) — 전치사구 다음 같은 가지 · branchFromUnitIndex 4
/// B-02~B-06: 형식 5단계 (1·2 분리) · unitIndex 8~
/// B-07: 여러형식인 동사
/// B-08~B-10: 시제 현재 · 현재진행(08B) · 과거 · 미래 (형식과 무관)
/// B-10B: 시제 · 미래진행 (맵 18; Word 「17」)
/// B-11: 시제 종합 (맵 19; Word 「18」)
/// B-11B: 시제 · 현재완료 (맵 20; Word 「21」)
/// B-11C: 시제 · 과거완료 (맵 21; Word 「22」)
/// B-11D: 시제 · 미래완료 (맵 22; Word 「23」)
/// B-11E: 구동사 (맵 23; Word 「20」)
/// B-12: 전치사1 (맵 24) · 수식어구 · 의미 영역 · 동사 결합
/// B-13: 수동태1 (맵 25) · 같은 사건을 대상 쪽에서 · be+p.p. · by구
/// B-14: 수동태2 (맵 26) · be+p.p. 뒤 전치사 표현 (interested in 등)
/// B-14B: 수동태3 (맵 27) · 시간·조동사·진행·완료 층
/// B-14C: 수동태4 (맵 28) · 조동사 + be + p.p. · 자동사와 수동 구분
/// B-14D: 수동태(심화)5 (맵 29) · 자동사 + 전치사 · 전치사가 뒤에 남는 수동
/// B-14E: 수동태6 (맵 30) · 전체정리 · 관점과 구조 판단
/// B-15: 조동사1 (맵 31) · 사건 위에 태도를 얹는 말
/// B-15B: 조동사2 (맵 31-1) · 확장 의미 · had to · had better · 조동사 완료
/// B-17: 분사1 (맵 32) · B-18: 분사2 (맵 33) · B-19: 분사3 (맵 34)
/// B-20: 동명사1 (맵 35) · B-20B: 동명사2 (맵 36) · B-20C: 동명사3 (맵 37)
/// B-21: to부정사1 (맵 38) · B-21B: to부정사2 (맵 39) · B-21C: to부정사3 (맵 40)
/// B-21D: to부정사4 (맵 41) · B-21E: to부정사5 숙어 (맵 42)
/// D-46~D-48B: 사역동사1–4 (맵 43–46) · Word 40–43
/// D-49~D-49C: 지각동사1–3 (맵 47–49) · Word 44–46
/// D-50: 총괄평가1 (맵 50) · D-51: 총괄평가2 (맵 51) · Word 47–48
/// D-52~D-52I: 접속사 (맵 52–60) · Word 50–58
/// D-52J~D-52M: 관계대명사1–4 (맵 61–64) · Word 59–62
/// D-52N: 관계대명사5 what (맵 65) · Word 63
/// D-52O: 관계부사1 (맵 66) · Word 64
/// D-52P: 관계부사2 (맵 67) · Word 65
/// D-52Q: 관계대명사·관계부사 총정리 (맵 68) · Word 66
/// D-52R~D-52T: 분사구문1–3 (맵 69–71) · Word 67–69
/// D-52U: 분사구문 총정리 (맵 72) · Word 70
/// D-52V: 비교1 (맵 73) · Word 71
/// D-52W: 비교2 (맵 74) · Word 72
/// D-52X: 비교3 (맵 75) · Word 73
/// D-52Y: 비교 총정리 (맵 76) · Word 74
/// D-52Z: 가정법1 (맵 77) · Word 75
/// D-53: 가정법2 (맵 78) · Word 76
/// D-53B: 가정법3 (맵 79) · Word 77
/// D-53C: 가정법 총정리 (맵 80) · Word 78
/// D-54: 도치1 (맵 81) · Word 79
/// D-54B: 도치2 (맵 82) · Word 80
/// D-55: 강조·부정표현 (맵 83) · Word 81
/// D-56: 도치·강조·부정 총정리 (맵 84) · Word 82
/// D-57: 시제-심화1 완료진행형 (맵 85) · Word 83
/// D-57B: 화법 (맵 85-1)
/// D-58: 문장구조-심화1 that의 다양한 역할 (맵 86) · Word 84
/// D-58B: 문장구조-심화2 that vs what (맵 87) · Word 85
/// D-59: 준동사-심화1 to V vs V-ing (맵 88) · Word 86
/// D-59B: 준동사-심화2 동사인가 준동사인가 (맵 89) · Word 87
/// 구간: 핵심 0–31 · 수식어구 32–42 · 심화 43–89
/// B-Q/B-W 뱅크는 파일에 남기되 맵에서 제거 (번호가 새 단원과 겹침)
///
/// 지침: 문장 = 핵심 + 수식어구 · 형식 = 동사 관계 · 시제 = 시간 틀
///       · 주어의 수 = 핵 주어가 동사 역할에 보인다
///       · 관사 = 하나 / 그것 / 통째로(없음)
///       · 전치사 = 장면 · 수동 = 받는 쪽 관점 · 조동사 = 태도 층
///       · 분사 = 아는 동사로 명사 설명
final grammarBasicUnit1Levels = <GrammarLevel>[
  const GrammarLevel(
    id: 'E-GR-B-00-T',
    unitIndex: 0,
    kind: GrammarNodeKind.theory,
    titleKo: '00 문법이란',
    subtitleKo: '해석의 지도 · 핵심문장과 추가 정보',
    goalKo:
        '문법을 규칙 암기가 아니라, 문장의 핵심 관계와 그 위에 붙은 정보를 읽는 지도로 이해합니다. '
        '주어와 동사를 중심으로 핵심을 찾고, 시간·장소·방법 같은 말은 이미지를 더하는 추가 정보로 읽습니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-00-P',
    unitIndex: 0,
    kind: GrammarNodeKind.practice,
    titleKo: '00 연습문제',
    subtitleKo: '핵심과 추가 정보 작문',
    goalKo: '제시어를 보고 핵심과 추가 정보의 자리를 가려 짧은 문장을 세웁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-01-T',
    unitIndex: 1,
    kind: GrammarNodeKind.theory,
    titleKo: '01 문장의 핵심',
    subtitleKo: '주어와 동사',
    goalKo: '주어와 동사부터 찾고, 목적어·보어처럼 동사가 꼭 필요로 하는 말도 확인합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-01-P',
    unitIndex: 1,
    kind: GrammarNodeKind.practice,
    titleKo: '01 연습문제',
    subtitleKo: '주어·동사 찾기 · 핵심 말하기',
    goalKo: '주어·동사를 표시하고 핵심만 짧게 해석한다.',
  ),
  ...grammarAgreementLevels,
  const GrammarLevel(
    id: 'E-GR-B-ART-T',
    unitIndex: 3,
    kind: GrammarNodeKind.theory,
    titleKo: '03 관사1',
    subtitleKo: '정해진 것 · 정해지지 않은 것',
    goalKo:
        'a/an과 the의 가장 기본적인 차이를 이해합니다. 이 단원에서 ‘정해졌다’는 것은 말하는 사람과 듣는 사람이 문맥이나 상황을 통해 무엇을 가리키는지 특정할 수 있다는 뜻으로 사용합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-ART-P',
    unitIndex: 3,
    kind: GrammarNodeKind.practice,
    titleKo: '03 연습문제',
    subtitleKo: '정해진 것 · 정해지지 않은 것',
    goalKo:
        'a/an과 the의 가장 기본적인 차이를 이해합니다. 이 단원에서 ‘정해졌다’는 것은 말하는 사람과 듣는 사람이 문맥이나 상황을 통해 무엇을 가리키는지 특정할 수 있다는 뜻으로 사용합니다.',
  ),
  ...grammarArticleZeroLevels,
  ...grammarNounKindsLevels,
  ...grammarFivePatternsIntroLevels,
  ...grammarPrepPhraseIntroLevels,
  ...grammarQtyLevels,
  const GrammarLevel(
    id: 'E-GR-B-02-T',
    unitIndex: 8,
    kind: GrammarNodeKind.theory,
    titleKo: '08 1형식',
    subtitleKo: '주어와 동사만으로 완성되는 핵심문장',
    goalKo:
        '1형식의 핵심 구조가 주어(S) + 동사(V)임을 이해합니다. '
        '동사 뒤에 목적어나 보어가 없어도 핵심문장이 완성되는 모습을 익힙니다. '
        '장소·시간·방법 같은 수식어구가 붙어도 핵심 형식은 그대로임을 구분합니다. '
        '1형식으로 자주 쓰이는 동사를 뜻의 무리로 가볍게 익힙니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-02-P',
    unitIndex: 8,
    kind: GrammarNodeKind.practice,
    titleKo: '08 연습문제',
    subtitleKo: '주어와 동사만으로 완성되는 핵심문장',
    goalKo:
        '1형식(S+V)과 전치사구 수식어구를 영작한다. '
        '문항 은행 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-03-T',
    unitIndex: 9,
    kind: GrammarNodeKind.theory,
    titleKo: '09 2형식',
    subtitleKo: '주어를 설명하는 말이 있어야 완성되는 핵심문장',
    goalKo:
        '2형식의 핵심 구조가 주어(S) + 동사(V) + 주격보어(SC)임을 이해합니다. '
        '주격보어가 주어가 무엇인지, 어떤 상태인지 설명하는 자리임을 익힙니다. '
        '목적어와 보어를 “주어를 설명하는가?”라는 기준으로 가볍게 구분합니다. '
        '시간·장소 같은 수식어구가 붙어도 2형식의 핵심 구조는 그대로임을 확인합니다. '
        '2형식으로 자주 쓰이는 동사를 뜻의 무리로 가볍게 익힙니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-03-P',
    unitIndex: 9,
    kind: GrammarNodeKind.practice,
    titleKo: '09 연습문제',
    subtitleKo: '주어를 설명하는 말이 있어야 완성되는 핵심문장',
    goalKo:
        '2형식(S+V+SC) 영작을 한다. '
        '문항 은행 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-04-T',
    unitIndex: 10,
    kind: GrammarNodeKind.theory,
    titleKo: '10 3형식',
    subtitleKo: '동사가 필요로 하는 대상을 목적어로 채우는 핵심문장',
    goalKo:
        '3형식의 핵심 구조가 주어(S) + 동사(V) + 목적어(O)임을 이해합니다. '
        '목적어가 동사가 필요로 하는 대상이나 내용을 채우는 자리임을 익힙니다. '
        '2형식의 주격보어와 3형식의 목적어를 역할로 구분합니다. '
        '시간·장소 같은 수식어구가 붙어도 3형식의 핵심 구조는 그대로임을 확인합니다. '
        '3형식으로 자주 쓰이는 동사를 뜻의 무리로 가볍게 익힙니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-04-P',
    unitIndex: 10,
    kind: GrammarNodeKind.practice,
    titleKo: '10 연습문제',
    subtitleKo: '동사가 필요로 하는 대상을 목적어로 채우는 핵심문장',
    goalKo:
        '3형식(S+V+O) 영작을 한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-05-T',
    unitIndex: 11,
    kind: GrammarNodeKind.theory,
    titleKo: '11 4형식',
    subtitleKo: '동사가 “누구에게 + 무엇을” 두 자리를 채우는 핵심문장',
    goalKo:
        '4형식의 핵심 구조가 주어(S) + 동사(V) + 간접목적어(IO) + 직접목적어(DO)임을 이해합니다. '
        '두 목적어를 “누구에게?”와 “무엇을?”의 역할로 구분합니다. '
        '3형식의 목적어 하나와 4형식의 목적어 두 개를 비교합니다. '
        '4형식 문장을 to/for 전치사구가 있는 표현과 연결해 이해합니다. '
        '4형식으로 자주 쓰이는 동사를 뜻의 무리로 가볍게 익힙니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-05-P',
    unitIndex: 11,
    kind: GrammarNodeKind.practice,
    titleKo: '11 연습문제',
    subtitleKo: '동사가 “누구에게 + 무엇을” 두 자리를 채우는 핵심문장',
    goalKo:
        '4형식 영작을 한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-06-T',
    unitIndex: 12,
    kind: GrammarNodeKind.theory,
    titleKo: '12 5형식',
    subtitleKo: '목적어 뒤에 “그 목적어를 설명하는 말”이 더 필요한 핵심문장',
    goalKo:
        '5형식의 핵심 구조가 주어(S) + 동사(V) + 목적어(O) + 목적격보어(OC)임을 이해합니다. '
        '목적어(O)와 목적격보어(OC)의 관계를 이해합니다.. '
        '4형식의 두 목적어와 5형식의 목적어 + 목적격보어를 구분합니다. '
        '2형식의 주격보어와 5형식의 목적격보어를 비교합니다. '
        '5형식으로 자주 쓰이는 동사를 뜻의 무리로 가볍게 익힙니다. '
        '마지막에는 제시어를 이용해 5형식 문장을 직접 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-06-P',
    unitIndex: 12,
    kind: GrammarNodeKind.practice,
    titleKo: '12 연습문제',
    subtitleKo: '목적어 뒤에 “그 목적어를 설명하는 말”이 더 필요한 핵심문장',
    goalKo:
        '5형식 영작을 한다. '
        '문항 은행 30개(전치사구 없는 15 + 있는 15) 중 '
        '매 회 초반 5개는 전치사구 없는 쪽, 후반 5개는 전치사구 있는 쪽에서 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-07-T',
    unitIndex: 13,
    kind: GrammarNodeKind.theory,
    titleKo: '13 여러형식인 동사',
    subtitleKo: '동사보다 문장의 구조를 먼저 봐요',
    goalKo:
        '하나의 동사가 항상 하나의 형식으로만 쓰이는 것은 아니라는 점을 이해합니다. '
        '동사 이름만 보고 형식을 정하지 않고, 문장의 구조를 먼저 확인합니다. '
        '같은 동사가 구조에 따라 의미와 쓰임이 달라지는 모습을 비교하고, '
        '1~5형식에서 배운 핵심 관계를 한 번에 다시 연결합니다. '
        '마지막에는 제시어를 이용해 여러 형식의 문장을 직접 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-07-P',
    unitIndex: 13,
    kind: GrammarNodeKind.practice,
    titleKo: '13 연습문제',
    subtitleKo: '제시어로 여러 형식 문장 만들기',
    goalKo:
        '여러 형식으로 쓰이는 동사로 영작을 한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-08-T',
    unitIndex: 14,
    kind: GrammarNodeKind.theory,
    titleKo: '14 시제 · 현재',
    subtitleKo: '현재의 사실 · 습관 · 일반 사실 · 정해진 일정',
    goalKo:
        '현재시제가 단순히 “지금 이 순간”만을 나타내는 것이 아니라, '
        '현재를 기준으로 성립하는 사실·상태, 반복되는 습관, 일반 사실·진리, '
        '미리 정해진 일정 등을 나타낸다는 것을 이해합니다. '
        '또한 빈도 표현과 일정 표현을 단서로 활용하고, '
        '제시어를 이용해 현재시제 문장을 직접 만들 수 있습니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-08-P',
    unitIndex: 14,
    kind: GrammarNodeKind.practice,
    titleKo: '14 연습문제',
    subtitleKo: '현재의 사실 · 습관 · 일반 사실 · 정해진 일정',
    goalKo:
        '제시어로 현재시제 문장을 영작한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-08B-T',
    unitIndex: 15,
    kind: GrammarNodeKind.theory,
    titleKo: '15 시제 · 현재진행',
    subtitleKo: '지금 펼쳐지는 장면',
    goalKo:
        '단순현재와 현재진행이 나타내는 의미 차이를 구분합니다. '
        '현재진행의 기본 형태 am/is/are + 동사-ing를 이해합니다. '
        '바로 지금뿐 아니라 현재를 중심으로 한 일시적인 기간에도 현재진행을 쓸 수 있음을 이해합니다. '
        '지금 성립하는 상태와 지금 진행되는 동작을 구분합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-08B-P',
    unitIndex: 15,
    kind: GrammarNodeKind.practice,
    titleKo: '15 연습문제',
    subtitleKo: '지금 펼쳐지는 장면',
    goalKo:
        '제시어로 단순현재와 현재진행 문장을 영작한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-09-T',
    unitIndex: 16,
    kind: GrammarNodeKind.theory,
    titleKo: '16 시제 · 과거',
    subtitleKo: '끝난 일 · 그때 · 과거 습관',
    goalKo: '과거시제의 목적(끝난 일·그때 상태·과거 습관)과 신호로 유추하고 현재 습관과 가른다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-09-P',
    unitIndex: 16,
    kind: GrammarNodeKind.practice,
    titleKo: '16 연습문제',
    subtitleKo: '용법 · 신호 · 현재와 대조',
    goalKo: '과거 용법·신호·현재 습관 대조를 고른다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-10-T',
    unitIndex: 17,
    kind: GrammarNodeKind.theory,
    titleKo: '17 시제 · 미래',
    subtitleKo: '아직 오지 않은 일을 여러 방식으로 말하기',
    goalKo:
        '미래의 일을 말할 때 will만 사용하는 것이 아님을 이해합니다. '
        'will, be going to, be about to, be to의 대표적인 쓰임과 느낌을 구분합니다. '
        'tomorrow, next week, soon 같은 시간 표현을 미래 판단의 단서로 활용합니다. '
        '시간표·프로그램처럼 정해진 일정의 단순현재와, 의지·계획·예측으로 말하는 미래 표현을 구분합니다. '
        '문장의 의미를 먼저 보고 알맞은 미래 표현을 선택해 짧은 문장을 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-10-P',
    unitIndex: 17,
    kind: GrammarNodeKind.practice,
    titleKo: '17 연습문제',
    subtitleKo: '아직 오지 않은 일을 여러 방식으로 말하기',
    goalKo: '영작 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-10B-T',
    unitIndex: 18,
    kind: GrammarNodeKind.theory,
    titleKo: '18 시제 · 미래진행',
    subtitleKo: '미래의 특정 시각에 펼쳐져 있을 장면',
    goalKo:
        '미래의 특정 시각에 이미 진행 중일 장면을 미래진행으로 읽습니다. '
        'will + 동사원형과 will be + -ing의 차이를 상황과 의미로 구분합니다. '
        'at ten, this time tomorrow, when you arrive 같은 미래 시점 표현을 판단의 단서로 활용합니다. '
        '현재진행에서 배운 “진행 중인 장면”을 미래의 한 시각으로 옮겨 이해합니다. '
        '제시어와 상황을 보고 단순미래 또는 미래진행을 선택해 문장을 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-10B-P',
    unitIndex: 18,
    kind: GrammarNodeKind.practice,
    titleKo: '18 연습문제',
    subtitleKo: '미래의 특정 시각에 펼쳐져 있을 장면',
    goalKo:
        '제시어로 단순미래와 미래진행 문장을 영작한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11-T',
    unitIndex: 19,
    kind: GrammarNodeKind.theory,
    titleKo: '19 시제 종합',
    subtitleKo: '시간과 장면을 보고 동사 고르기',
    goalKo:
        '문장을 보고 먼저 언제의 이야기인지 찾습니다. '
        '그 시간 안에서 사실·습관·진행 중인 장면·지나간 사건·미래 계획·임박·시간표·미래 진행 중 장면을 구분합니다. '
        '시간 표현을 정답 표시가 아니라 시제를 예측하는 단서로 사용합니다. '
        '비슷해 보이는 시제 표현을 문맥과 의미로 비교해 가장 자연스러운 형태를 고릅니다. '
        '제시어를 활용해 현재·현재진행·과거·미래·미래진행 문장을 직접 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11-P',
    unitIndex: 19,
    kind: GrammarNodeKind.practice,
    titleKo: '19 연습문제',
    subtitleKo: '시간과 장면을 보고 동사 고르기',
    goalKo:
        '제시어로 현재·현재진행·과거·미래·미래진행 문장을 영작한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11B-T',
    unitIndex: 20,
    kind: GrammarNodeKind.theory,
    titleKo: '20 시제 · 현재완료',
    subtitleKo: '과거와 지금을 연결해서 보는 표현',
    goalKo:
        '현재시제·과거시제와 비교하여 현재완료가 어떤 시간의 흐름을 바라보는 표현인지 이해합니다. '
        '현재완료의 “현재”는 일이 지금 일어난다는 뜻이 아니라, 바라보는 기준점이 현재라는 뜻임을 이해합니다. '
        '현재완료를 과거의 한 시점이 아니라 과거에서 지금까지 이어지는 시간의 범위로 읽습니다. '
        '경험·완료·결과·계속을 네 개의 별도 규칙으로 외우기보다, 과거와 지금이 연결되는 대표 이미지로 이해합니다. '
        '단순과거와 현재완료를 상황·시간 표현·의미를 함께 보고 구분합니다. '
        'have/has + p.p.의 기본 형태를 익히고 제시어로 짧은 문장을 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11B-P',
    unitIndex: 20,
    kind: GrammarNodeKind.practice,
    titleKo: '20 연습문제',
    subtitleKo: '과거와 지금을 연결해서 보는 표현',
    goalKo:
        '제시어로 단순과거와 현재완료 문장을 영작한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11C-T',
    unitIndex: 21,
    kind: GrammarNodeKind.theory,
    titleKo: '21 시제 · 과거완료',
    subtitleKo: '과거의 기준점보다 먼저 있었던 일',
    goalKo:
        '현재완료에서 배운 “기준점까지의 시간 연결”을 과거의 기준점으로 옮겨 과거완료를 이해합니다. '
        '과거의 기준점이 있을 때 그보다 먼저 있었던 일이 무엇인지 시간 순서로 판단합니다. '
        '단순과거와 과거완료를 “더 옛날 과거”라는 암기보다 과거 기준점에서 뒤를 돌아보는 이미지로 구분합니다. '
        'had + p.p.의 기본 형태를 익히고, 주어와 관계없이 had를 쓴다는 점을 확인합니다. '
        'before / after / already / by the time 같은 표현은 시간 순서를 읽는 힌트로 활용하되 자동 정답 규칙으로 외우지 않습니다. '
        '제시어와 상황을 보고 단순과거 또는 과거완료를 선택해 문장을 만듭니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11C-P',
    unitIndex: 21,
    kind: GrammarNodeKind.practice,
    titleKo: '21 연습문제',
    subtitleKo: '과거의 기준점보다 먼저 있었던 일',
    goalKo:
        '제시어로 단순과거와 과거완료 문장을 영작한다. '
        '문항 은행 약 30개 중 매 회 10개를 임의로 푼다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11D-T',
    unitIndex: 22,
    kind: GrammarNodeKind.theory,
    titleKo: '22 시제 · 미래완료',
    subtitleKo: '미래의 한 시점까지 이루어져 있을 일',
    goalKo: 'will have + p.p.로 미래 기준점까지 바라보는 완료를 이해합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11D-P',
    unitIndex: 22,
    kind: GrammarNodeKind.practice,
    titleKo: '22 연습문제',
    subtitleKo: '미래완료 작문',
    goalKo: '미래 기준점을 보고 will have + p.p. 문장을 세웁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11E-T',
    unitIndex: 23,
    kind: GrammarNodeKind.theory,
    titleKo: '23 구동사',
    subtitleKo: '기본동사 + 짧은 말',
    goalKo: '구동사가 기본동사와 짧은 말이 합쳐 새 이미지와 뜻을 만듦을 이해합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-11E-P',
    unitIndex: 23,
    kind: GrammarNodeKind.practice,
    titleKo: '23 연습문제',
    subtitleKo: '구동사 작문',
    goalKo: '이미지와 문맥을 보고 알맞은 구동사로 짧은 문장을 세웁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-12-T',
    unitIndex: 24,
    kind: GrammarNodeKind.theory,
    titleKo: '24 전치사1',
    subtitleKo: '수식어구 · for 의미 영역 · 결합',
    goalKo: '전치사를 수식어구로 읽고, for 등 의미 영역을 넓히며, 기본 전치사·동사 결합을 자리 감각으로 이해한다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-12-P',
    unitIndex: 24,
    kind: GrammarNodeKind.practice,
    titleKo: '24 연습문제',
    subtitleKo: '전치사구 · for · 동사 결합',
    goalKo: '수식어구·for 의미 영역·기본 전치사·동사+전치사 결합을 고른다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-13-T',
    unitIndex: 25,
    kind: GrammarNodeKind.theory,
    titleKo: '25 수동태1',
    subtitleKo: '대상 쪽 출발 · be+p.p. · 감정동사',
    goalKo:
        '같은 사건을 대상 쪽에서 바라보는 수동태와 be + p.p.를 이해합니다. '
        '감정동사는 일으키는 쪽과 느끼는 쪽을 가리고, 느끼는 사람을 주어로 말할 때 be + p.p.를 씁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-13-P',
    unitIndex: 25,
    kind: GrammarNodeKind.practice,
    titleKo: '25 연습문제',
    subtitleKo: '대상 쪽 주어 · 감정 p.p. 작문',
    goalKo: '대상을 주어로 한 수동문과, 감정을 느끼는 쪽의 be + p.p. 문장을 세웁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-14-T',
    unitIndex: 26,
    kind: GrammarNodeKind.theory,
    titleKo: '26 수동태2',
    subtitleKo: '수동태와 함께 굳어진 전치사 표현',
    goalKo:
        'be + 과거분사 뒤의 전치사가 행위자만이 아니라 내용물·대상·분야·이유·역할 등 서로 다른 관계를 만듦을 이해합니다. '
        'known for / as / to, made of / from처럼 같은 앞부분도 전치사에 따라 가릅니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-14-P',
    unitIndex: 26,
    kind: GrammarNodeKind.practice,
    titleKo: '26 연습문제',
    subtitleKo: '전치사 표현 작문',
    goalKo: 'be + p.p. + 전치사 표현을 한 덩어리로 세웁니다.',
  ),
  ...grammarPassive3Levels,
  ...grammarPassive4Levels,
  ...grammarPassive5Levels,
  ...grammarPassive6Levels,
  const GrammarLevel(
    id: 'E-GR-B-15-T',
    unitIndex: 31,
    kind: GrammarNodeKind.theory,
    titleKo: '31 조동사1',
    subtitleKo: '원형 · 의미 · be≠조동사 · will be',
    goalKo: '조동사+원형, 의미(유/무), 수동태의 be≠조동사, will be를 이해한다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-15-P',
    unitIndex: 31,
    kind: GrammarNodeKind.practice,
    titleKo: '31 연습문제',
    subtitleKo: '형태 · 의미 · be · will be',
    goalKo: '조동사+원형, 의미, be≠조동사, will be를 고른다.',
  ),
  ...grammarModal2Levels,
  const GrammarLevel(
    id: 'E-GR-B-17-T',
    unitIndex: 32,
    kind: GrammarNodeKind.theory,
    titleKo: '32 분사1',
    subtitleKo: '현재분사 · 명사가 하는 일을 붙이다',
    goalKo:
        '현재분사(-ing)가 아는 동사로, 명사의 행동·변화가 진행되는 모습을 붙인다는 점을 이해합니다. '
        'be + -ing(진행)와 명사 옆 -ing(수식)가 하는 일을 구분합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-17-P',
    unitIndex: 32,
    kind: GrammarNodeKind.practice,
    titleKo: '32 연습문제',
    subtitleKo: '현재분사 수식 · 진행형 구분 작문',
    goalKo: '현재분사로 명사를 설명하는 문장과 진행형 문장을 가려 세웁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-18-T',
    unitIndex: 33,
    kind: GrammarNodeKind.theory,
    titleKo: '33 분사2',
    subtitleKo: '과거분사 · 받은 일과 결과 · 수동·과거형 구분',
    goalKo:
        '현재분사는 진행되는 쪽, 과거분사는 받은 일·완료된 결과 쪽임을 짝으로 읽습니다. '
        '명사 수식·수동·과거형이 하는 일을 구분합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-18-P',
    unitIndex: 33,
    kind: GrammarNodeKind.practice,
    titleKo: '33 연습문제',
    subtitleKo: '현재·과거분사 · 수동 · 과거형 작문',
    goalKo: '현재분사·과거분사·수동·과거형을 구분해 짧은 문장을 세웁니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-19-T',
    unitIndex: 34,
    kind: GrammarNodeKind.theory,
    titleKo: '34 분사3',
    subtitleKo: '3단변화 · -ed와 불규칙',
    goalKo:
        '많은 규칙동사는 -ed, 불규칙동사는 원형·과거·과거분사를 한 세트로 익힙니다. '
        'AAA·ABB 묶음과 cutted 같은 함정을 구분합니다.',
  ),
  const GrammarLevel(
    id: 'E-GR-B-19-P',
    unitIndex: 34,
    kind: GrammarNodeKind.practice,
    titleKo: '34 연습문제',
    subtitleKo: '3단변화 · 함정 피하기 작문',
    goalKo: '올바른 과거형 또는 과거분사를 넣어, cutted / goed / buyed를 피해 문장을 세웁니다.',
  ),
  ...grammarGerundLevels,
  ...grammarInfinitiveLevels,
  // 심화: 사역·지각·총괄·접속사·관계대명사·관계부사 (Word 40–65)
  ...grammarCycle3CausativeLevels,
  ...grammarPerceptionLevels,
  ...grammarEval1Levels,
  ...grammarEval2Levels,
  ...grammarCoordConjLevels,
  ...grammarCoordConj2Levels,
  ...grammarCoordConj3Levels,
  ...grammarCoordConj4Levels,
  ...grammarAdvClause2Levels,
  ...grammarNounClause1Levels,
  ...grammarNounClause2Levels,
  ...grammarNounClause3Levels,
  ...grammarConjSummaryLevels,
  ...grammarRelative1Levels,
  ...grammarRelative2Levels,
  ...grammarRelative3Levels,
  ...grammarRelative4Levels,
  ...grammarRelative5Levels,
  ...grammarRelAdv1Levels,
  ...grammarRelAdv2Levels,
  ...grammarRelSummaryLevels,
  ...grammarParticipleClause1Levels,
  ...grammarParticipleClause2Levels,
  ...grammarParticipleClause3Levels,
  ...grammarParticipleSummaryLevels,
  ...grammarComparison1Levels,
  ...grammarComparison2Levels,
  ...grammarComparison3Levels,
  ...grammarComparisonSummaryLevels,
  ...grammarConditional1Levels,
  ...grammarConditional2Levels,
  ...grammarConditional3Levels,
  ...grammarConditionalSummaryLevels,
  ...grammarInversion1Levels,
  ...grammarInversion2Levels,
  ...grammarEmphasisNegLevels,
  ...grammarInvEmphNegSummaryLevels,
  ...grammarPerfProgLevels,
  ...grammarReportedSpeechLevels,
  ...grammarThatRolesLevels,
  ...grammarThatWhatLevels,
  ...grammarToVGerundLevels,
  ...grammarVerbVsVerbalLevels,
];

List<GrammarGlossaryEntry> glossaryFor(String levelId) {
  final theoryId = levelId.endsWith('-P')
      ? '${levelId.substring(0, levelId.length - 2)}-T'
      : levelId;
  return withModifierLineSharedGlossary(theoryId, _unitGlossaryFor(theoryId));
}

List<GrammarGlossaryEntry> _unitGlossaryFor(String theoryId) {
  switch (theoryId) {
    case 'E-GR-B-01-T':
      return b01Glossary;
    case 'E-GR-B-01B-T':
      return b01bGlossary;
    case 'E-GR-B-ARTB-T':
      return bartbGlossary;
    case 'E-GR-B-NOUN-T':
      return bnounGlossary;
    case 'E-GR-B-FIVE-T':
      return bfiveGlossary;
    case 'E-GR-B-PREP-T':
      return bprepGlossary;
    case 'E-GR-B-QTY-T':
      return bqtyGlossary;
    case 'E-GR-B-02-T':
      return b02Glossary;
    case 'E-GR-B-03-T':
      return b03Glossary;
    case 'E-GR-B-04-T':
      return b04Glossary;
    case 'E-GR-B-05-T':
      return b05Glossary;
    case 'E-GR-B-06-T':
      return b06Glossary;
    case 'E-GR-B-07-T':
      return b07Glossary;
    case 'E-GR-B-08B-T':
      return b08bGlossary;
    case 'E-GR-B-10-T':
      return b10Glossary;
    case 'E-GR-B-10B-T':
      return b10bGlossary;
    case 'E-GR-B-11-T':
      return b11Glossary;
    case 'E-GR-B-11B-T':
      return b11bGlossary;
    case 'E-GR-B-11C-T':
      return b11cGlossary;
    case 'E-GR-B-11D-T':
      return b11dGlossary;
    case 'E-GR-B-11E-T':
      return b11eGlossary;
    case 'E-GR-B-00-T':
      return b00Glossary;
    case 'E-GR-B-13-T':
      return b13Glossary;
    case 'E-GR-B-14-T':
      return b14Glossary;
    case 'E-GR-B-14B-T':
      return b14bGlossary;
    case 'E-GR-B-14C-T':
      return b14cGlossary;
    case 'E-GR-B-14D-T':
      return b14dGlossary;
    case 'E-GR-B-14E-T':
      return b14eGlossary;
    case 'E-GR-B-15-T':
      return b15Glossary;
    case 'E-GR-B-15B-T':
      return b15bGlossary;
    case 'E-GR-B-17-T':
      return b17Glossary;
    case 'E-GR-B-18-T':
      return b18Glossary;
    case 'E-GR-B-19-T':
      return b19Glossary;
    case 'E-GR-B-20-T':
      return b20Glossary;
    case 'E-GR-B-20B-T':
      return b20bGlossary;
    case 'E-GR-B-20C-T':
      return b20cGlossary;
    case 'E-GR-B-21-T':
      return b21Glossary;
    case 'E-GR-B-21B-T':
      return b21bGlossary;
    case 'E-GR-B-21C-T':
      return b21cGlossary;
    case 'E-GR-B-21D-T':
      return b21dGlossary;
    case 'E-GR-B-21E-T':
      return b21eGlossary;
    case 'E-GR-D-46-T':
      return d46Glossary;
    case 'E-GR-D-47-T':
      return d47Glossary;
    case 'E-GR-D-48-T':
      return d48Glossary;
    case 'E-GR-D-48B-T':
      return d48bGlossary;
    case 'E-GR-D-49-T':
      return d49Glossary;
    case 'E-GR-D-49B-T':
      return d49bGlossary;
    case 'E-GR-D-49C-T':
      return d49cGlossary;
    case 'E-GR-D-50-T':
      return d50Glossary;
    case 'E-GR-D-51-T':
      return d51Glossary;
    case 'E-GR-D-52-T':
      return d52Glossary;
    case 'E-GR-D-52B-T':
      return d52bGlossary;
    case 'E-GR-D-52C-T':
      return d52cGlossary;
    case 'E-GR-D-52D-T':
      return d52dGlossary;
    case 'E-GR-D-52E-T':
      return d52eGlossary;
    case 'E-GR-D-52F-T':
      return d52fGlossary;
    case 'E-GR-D-52G-T':
      return d52gGlossary;
    case 'E-GR-D-52H-T':
      return d52hGlossary;
    case 'E-GR-D-52I-T':
      return d52iGlossary;
    case 'E-GR-D-52J-T':
      return d52jGlossary;
    case 'E-GR-D-52K-T':
      return d52kGlossary;
    case 'E-GR-D-52L-T':
      return d52lGlossary;
    case 'E-GR-D-52M-T':
      return d52mGlossary;
    case 'E-GR-D-52N-T':
      return d52nGlossary;
    case 'E-GR-D-52O-T':
      return d52oGlossary;
    case 'E-GR-D-52P-T':
      return d52pGlossary;
    case 'E-GR-D-52Q-T':
      return d52qGlossary;
    case 'E-GR-D-52R-T':
      return d52rGlossary;
    case 'E-GR-D-52S-T':
      return d52sGlossary;
    case 'E-GR-D-52T-T':
      return d52tGlossary;
    case 'E-GR-D-52U-T':
      return d52uGlossary;
    case 'E-GR-D-52V-T':
      return d52vGlossary;
    case 'E-GR-D-52W-T':
      return d52wGlossary;
    case 'E-GR-D-52X-T':
      return d52xGlossary;
    case 'E-GR-D-52Y-T':
      return d52yGlossary;
    case 'E-GR-D-52Z-T':
      return d52zGlossary;
    case 'E-GR-D-53-T':
      return d53Glossary;
    case 'E-GR-D-53B-T':
      return d53bGlossary;
    case 'E-GR-D-53C-T':
      return d53cGlossary;
    case 'E-GR-D-54-T':
      return d54Glossary;
    case 'E-GR-D-54B-T':
      return d54bGlossary;
    case 'E-GR-D-55-T':
      return d55Glossary;
    case 'E-GR-D-56-T':
      return d56Glossary;
    case 'E-GR-D-57-T':
      return d57Glossary;
    case 'E-GR-D-57B-T':
      return d57bGlossary;
    case 'E-GR-D-58-T':
      return d58Glossary;
    case 'E-GR-D-58B-T':
      return d58bGlossary;
    case 'E-GR-D-59-T':
      return d59Glossary;
    case 'E-GR-D-59B-T':
      return d59bGlossary;
    default:
      return const [];
  }
}

List<GrammarTheoryPage> theoryPagesFor(String levelId) {
  return balanceGrammarTheoryPagesForDisplay(_rawTheoryPagesFor(levelId));
}

/// 파일에 선언된 원문 페이지를 가져온 뒤 공개 경계에서 보기 순서를
/// 단원 문항 순번 기준으로 고르게 배치한다.
List<GrammarTheoryPage> _rawTheoryPagesFor(String levelId) {
  switch (levelId) {
    case 'E-GR-B-00-T':
      return b00Theory;
    case 'E-GR-B-01-T':
      return _b01Theory;
    case 'E-GR-B-01B-T':
      return b01bTheory;
    case 'E-GR-B-ART-T':
      return bartTheory;
    case 'E-GR-B-ARTB-T':
      return bartbTheory;
    case 'E-GR-B-NOUN-T':
      return bnounTheory;
    case 'E-GR-B-FIVE-T':
      return bfiveTheory;
    case 'E-GR-B-PREP-T':
      return bprepTheory;
    case 'E-GR-B-QTY-T':
      return bqtyTheory;
    case 'E-GR-B-02-T':
      return b02Theory;
    case 'E-GR-B-03-T':
      return b03Theory;
    case 'E-GR-B-04-T':
      return b04Theory;
    case 'E-GR-B-05-T':
      return b05Theory;
    case 'E-GR-B-06-T':
      return b06Theory;
    case 'E-GR-B-07-T':
      return b07Theory;
    case 'E-GR-B-08-T':
      return b08Theory;
    case 'E-GR-B-08B-T':
      return b08bTheory;
    case 'E-GR-B-09-T':
      return b09Theory;
    case 'E-GR-B-10-T':
      return b10Theory;
    case 'E-GR-B-10B-T':
      return b10bTheory;
    case 'E-GR-B-11-T':
      return b11Theory;
    case 'E-GR-B-11B-T':
      return b11bTheory;
    case 'E-GR-B-11C-T':
      return b11cTheory;
    case 'E-GR-B-11D-T':
      return b11dTheory;
    case 'E-GR-B-11E-T':
      return b11eTheory;
    case 'E-GR-B-12-T':
      return b12Theory;
    case 'E-GR-B-13-T':
      return b13Theory;
    case 'E-GR-B-14-T':
      return b14Theory;
    case 'E-GR-B-14B-T':
      return b14bTheory;
    case 'E-GR-B-14C-T':
      return b14cTheory;
    case 'E-GR-B-14D-T':
      return b14dTheory;
    case 'E-GR-B-14E-T':
      return b14eTheory;
    case 'E-GR-B-15-T':
      return b15Theory;
    case 'E-GR-B-15B-T':
      return b15bTheory;
    case 'E-GR-B-17-T':
      return b17Theory;
    case 'E-GR-B-18-T':
      return b18Theory;
    case 'E-GR-B-19-T':
      return b19Theory;
    case 'E-GR-B-20-T':
      return b20Theory;
    case 'E-GR-B-20B-T':
      return b20bTheory;
    case 'E-GR-B-20C-T':
      return b20cTheory;
    case 'E-GR-B-21-T':
      return b21Theory;
    case 'E-GR-B-21B-T':
      return b21bTheory;
    case 'E-GR-B-21C-T':
      return b21cTheory;
    case 'E-GR-B-21D-T':
      return b21dTheory;
    case 'E-GR-B-21E-T':
      return b21eTheory;
    case 'E-GR-D-46-T':
      return d46Theory;
    case 'E-GR-D-47-T':
      return d47Theory;
    case 'E-GR-D-48-T':
      return d48Theory;
    case 'E-GR-D-48B-T':
      return d48bTheory;
    case 'E-GR-D-49-T':
      return d49Theory;
    case 'E-GR-D-49B-T':
      return d49bTheory;
    case 'E-GR-D-49C-T':
      return d49cTheory;
    case 'E-GR-D-50-T':
      return d50Theory;
    case 'E-GR-D-51-T':
      return d51Theory;
    case 'E-GR-D-52-T':
      return d52Theory;
    case 'E-GR-D-52B-T':
      return d52bTheory;
    case 'E-GR-D-52C-T':
      return d52cTheory;
    case 'E-GR-D-52D-T':
      return d52dTheory;
    case 'E-GR-D-52E-T':
      return d52eTheory;
    case 'E-GR-D-52F-T':
      return d52fTheory;
    case 'E-GR-D-52G-T':
      return d52gTheory;
    case 'E-GR-D-52H-T':
      return d52hTheory;
    case 'E-GR-D-52I-T':
      return d52iTheory;
    case 'E-GR-D-52J-T':
      return d52jTheory;
    case 'E-GR-D-52K-T':
      return d52kTheory;
    case 'E-GR-D-52L-T':
      return d52lTheory;
    case 'E-GR-D-52M-T':
      return d52mTheory;
    case 'E-GR-D-52N-T':
      return d52nTheory;
    case 'E-GR-D-52O-T':
      return d52oTheory;
    case 'E-GR-D-52P-T':
      return d52pTheory;
    case 'E-GR-D-52Q-T':
      return d52qTheory;
    case 'E-GR-D-52R-T':
      return d52rTheory;
    case 'E-GR-D-52S-T':
      return d52sTheory;
    case 'E-GR-D-52T-T':
      return d52tTheory;
    case 'E-GR-D-52U-T':
      return d52uTheory;
    case 'E-GR-D-52V-T':
      return d52vTheory;
    case 'E-GR-D-52W-T':
      return d52wTheory;
    case 'E-GR-D-52X-T':
      return d52xTheory;
    case 'E-GR-D-52Y-T':
      return d52yTheory;
    case 'E-GR-D-52Z-T':
      return d52zTheory;
    case 'E-GR-D-53-T':
      return d53Theory;
    case 'E-GR-D-53B-T':
      return d53bTheory;
    case 'E-GR-D-53C-T':
      return d53cTheory;
    case 'E-GR-D-54-T':
      return d54Theory;
    case 'E-GR-D-54B-T':
      return d54bTheory;
    case 'E-GR-D-55-T':
      return d55Theory;
    case 'E-GR-D-56-T':
      return d56Theory;
    case 'E-GR-D-57-T':
      return d57Theory;
    case 'E-GR-D-57B-T':
      return d57bTheory;
    case 'E-GR-D-58-T':
      return d58Theory;
    case 'E-GR-D-58B-T':
      return d58bTheory;
    case 'E-GR-D-59-T':
      return d59Theory;
    case 'E-GR-D-59B-T':
      return d59bTheory;
    default:
      return const [];
  }
}

List<GrammarMcProblem> practiceProblemsFor(String levelId) {
  switch (levelId) {
    case 'E-GR-B-00-P':
      return _b00Practice;
    case 'E-GR-B-01-P':
      return _b01Practice;
    case 'E-GR-B-02-P':
      return b02Practice;
    case 'E-GR-B-03-P':
      return b03Practice;
    case 'E-GR-B-04-P':
      return b04Practice;
    case 'E-GR-B-05-P':
      return b05Practice;
    case 'E-GR-B-06-P':
      return b06Practice;
    case 'E-GR-B-07-P':
      return b07Practice;
    case 'E-GR-B-08-P':
      return b08Practice;
    case 'E-GR-B-08B-P':
      return b08bPractice;
    case 'E-GR-B-09-P':
      return b09Practice;
    case 'E-GR-B-10-P':
      return b10Practice;
    case 'E-GR-B-10B-P':
      return b10bPractice;
    case 'E-GR-B-11-P':
      return b11Practice;
    case 'E-GR-B-11B-P':
      return b11bPractice;
    case 'E-GR-B-11C-P':
      return b11cPractice;
    case 'E-GR-B-11D-P':
      return b11dPractice;
    case 'E-GR-B-11E-P':
      return b11ePractice;
    case 'E-GR-B-12-P':
      return b12Practice;
    case 'E-GR-B-13-P':
      return b13Practice;
    case 'E-GR-B-14-P':
      return b14Practice;
    case 'E-GR-B-14B-P':
      return b14bPractice;
    case 'E-GR-B-14C-P':
      return b14cPractice;
    case 'E-GR-B-14D-P':
      return b14dPractice;
    case 'E-GR-B-14E-P':
      return b14ePractice;
    case 'E-GR-B-15-P':
      return b15Practice;
    case 'E-GR-B-15B-P':
      return b15bPractice;
    case 'E-GR-B-17-P':
      return b17Practice;
    case 'E-GR-B-18-P':
      return b18Practice;
    default:
      return const [];
  }
}

// ── B-00 이론 ─────────────────────────────────────────────

// ignore: unused_element
const _b00Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '1. 영어를 읽을 때 막히는 순간',
    paragraphs: [
      '영어 문장을 보면 아는 단어도 있는데, 해석이 잘 안 될 때가 있습니다. '
          '그럴 때 우리는 보통 “단어를 더 외워야 하나?” 하고 생각합니다.',
      '그런데 막히는 이유 중 많은 부분은 단어 부족이 아니라, '
          '이 문장이 누구의 어떤 일인지 를 한눈에 못 잡아서입니다.',
      '예) morning / little / brother / cry / loud — 뜻을 알아도 이야기가 한 줄로 안 됩니다. '
          '관계가 들어가면 달라집니다.',
      'My little brother cries loudly in the morning. '
          '→ 남동생이 운다. (크게) (아침에)',
      '‘남동생이 운다’가 잡히면 loudly와 in the morning은 그 일을 어떻게·언제 말해 주는 말로 자리 잡습니다. '
          '문법은 바로 이런 자리와 연결을 표시해 주는 도구입니다. '
          '수식어구는 보통 핵심 뒤에 붙는 경우가 많습니다.',
      '기억 문장: 해석은 단어를 나열하는 일이 아니라, 문장의 핵심 관계를 읽는 일이다.',
    ],
  ),
  GrammarTheoryPage(
    title: '2. 문장의 핵심이란?',
    paragraphs: [
      '모든 이야기에는 “가장 중요한 한 줄”이 있습니다. '
          '영어 문장에도 있습니다. 그 한 줄을 우리는 문장의 핵심 이라고 부릅니다.',
      '핵심은 보통 주어(이야기의 주인공)와 동사(주인공이 하는 일 또는 상태)가 만나 만들어집니다.',
      '예) Birds fly. → 새들이 난다. (주어 Birds + 동사 fly)',
      '찾을 때 질문: (1) 이 문장의 주인공은 누구인가? '
          '(2) 그 주인공이 지금 문장이 말하는 일·상태는 무엇인가?',
    ],
  ),
  GrammarTheoryPage(
    title: '3. 수식어구 — 장면을 붙이는 말',
    paragraphs: [
      '핵심만 있으면 이야기의 뼈대는 섭니다. '
          '여기에 언제, 어디서, 누구와, 어떻게 같은 정보가 붙으면 장면이 풍부해집니다. '
          '그 부가 정보를 수식어구 라고 부릅니다.',
      '예) Birds fly in the sky. → 새들이 하늘에서 난다.',
      '· 핵심: Birds – fly (새들이 난다)\n· 수식어구: in the sky (하늘에서)',
      '수식어구가 없어도 “새들이 난다”는 이야기는 남습니다. '
          '수식어구가 있으면 그림이 더 구체적일 뿐입니다.',
      '습관: ① 먼저 핵심 ② 수식어구가 핵심에 무엇을 더하는지 ③ 자연스러운 한국어 한 줄.',
    ],
  ),
  GrammarTheoryPage(
    title: '4. 왜 핵심을 먼저 읽나',
    paragraphs: [
      '영어는 한국어와 어순이 달라, 앞에서부터 단어 뜻만 이어 붙이면 '
          '문장 끝에서야 “그래서 누가 뭘 했다고?” 하고 되묻기 쉽습니다.',
      '예) My friend talked with me about the test on the bus after school.',
      '핵심: my friend – talked → 내 친구가 이야기했다. '
          '수식어구: with me(누구와), about the test(무엇에 대해), on the bus(어디서), after school(언제).',
      '중심은 “친구가 이야기했다”이고, 나머지는 장면에 가깝습니다. '
          '수식어구는 핵심 뒤에 이어 붙는 경우가 흔합니다. '
          '문법 용어를 많이 외우기보다, 문장을 핵심과 수식어구로 나누어 읽는 습관을 만듭니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '5. 문법 이름은 별명일 뿐 · 같이 읽기',
    paragraphs: [
      '앞으로 주어, 동사, 목적어, 전치사구 같은 이름이 나옵니다. '
          '이름은 관계를 부르는 별명입니다. 지금 당장 용어 시험을 보려 하지 말고, '
          '“이 말은 핵심인가, 수식어구인가?” 만 반복하면 됩니다.',
      'A) Cats sleep. → 핵심: 고양이들이 잔다. / 수식어구 없음',
      'B) Cats sleep on the sofa. → 핵심: 고양이들이 잔다. / 수식어구: 소파 위에서',
      'C) I am talking with you. → 핵심: 나는 이야기하는 중이다. / 수식어구: 너와',
      'D) The teacher smiled at the students in the quiet room. '
          '→ 핵심: 선생님이 미소 지었다. / 수식어구: 학생들을 향해, 조용한 방에서',
      '한 줄 기억: 먼저 핵심, 그다음 수식어구.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b00-m1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'Birds fly in the sky. 에서 in the sky는 수식어구이다.',
        correctIsO: true,
        explanation: '핵심은 Birds–fly. in the sky는 어디서(장면).',
      ),
      GrammarMcProblem.ox(
        id: 'b00-m2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '해석은 단어를 앞에서부터 순서대로만 붙이면 된다.',
        correctIsO: false,
        explanation: '해석은 핵심 관계를 먼저 읽는 일이다.',
      ),
      GrammarMcProblem.ox(
        id: 'b00-m3',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '핵심은 보통 주어와 동사가 만드는 한 줄이다.',
        correctIsO: true,
        explanation: '주어(주인공)와 동사(일·상태)가 핵심입니다.',
      ),
    ],
  ),
];

// ── B-01 이론 ─────────────────────────────────────────────

const b01Glossary = <GrammarGlossaryEntry>[
  GrammarGlossaryEntry(
    term: '주어',
    definition: '일이나 상태의 주인공. 사람, 사물, 대명사 등이 이 자리에 옵니다.',
  ),
  GrammarGlossaryEntry(term: '동사', definition: '주어가 하는 일 또는 주어의 상태를 나타내는 말입니다.'),
  GrammarGlossaryEntry(
    term: '핵심문장',
    definition: '주어와 동사를 중심으로, 동사가 그 뜻으로 쓰일 때 꼭 필요한 말까지 갖춘 문장.',
  ),
  GrammarGlossaryEntry(
    term: '수식어구',
    definition: '언제·어디서·어떻게처럼 핵심에 장면을 더하는 말. 핵심이 선 뒤에 붙는 경우가 많습니다.',
  ),
];

const _b01Theory = <GrammarTheoryPage>[
  GrammarTheoryPage(
    title: '이 단원의 목표',
    paragraphs: [
      '00 문법이란에서는 영어 문장을 핵심과 수식어구로 나누어 읽는 태도를 익혔습니다. 이 단원에서는 그 핵심이 주어와 동사가 만나는 자리임을 표시하는 방법을 봅니다.',
      '먼저 주어와 동사를 찾아요. 그런 다음 그 동사가 꼭 필요로 하는 말이 더 있는지 확인해요. Birds fly.는 여기서 끝낼 수 있어요. 하지만 ‘미나가 무언가를 필요로 한다’는 뜻으로 Mina needs …라고 하면 무엇이 필요한지 기다리게 되죠. Mina needs a pencil.에서 a pencil은 꼭 필요한 말이에요.',
      '한 줄 정리 : 00은 읽는 태도, 01은 주어와 동사를 표시하는 단원입니다.',
    ],
  ),
  GrammarTheoryPage(
    title: '1. 문장이 성립하려면',
    paragraphs: [
      '언어의 목적은 누가 무엇을 하는지를 전달하는 것입니다. 영어 문장도 같습니다.',
      '누가? 주어. 뭘 하지? 동사. 이 둘이 만나야 문장의 핵심이 섭니다.',
      '<<I talk.>>\n'
          '→ 내가 말한다. [누가: I / 뭘 하지?: talk]',
      '주어만 있으면 “나…”에서 이야기가 멈추고, 동사만 있으면 “누가?”가 비어 흔들립니다.',
      '어떤 동사는 목적어가 꼭 필요하고, 어떤 동사는 목적어 없이도 뜻이 완성됩니다. '
          '동사에 따라 뒤가 달라지는 이유는 뒤에서 하나씩 봅니다.',
      '<<Mina needs a pencil today.>>\n'
          '→ 미나는 오늘 연필이 필요하다. today를 빼고 Mina needs a pencil.이라고 해도 핵심 뜻은 남아요. '
          '하지만 a pencil을 빼고 Mina needs today.라고 하면 무엇이 필요한지가 빠져 뜻이 서지 않아요. '
          'today는 더해 주는 정보이고, a pencil은 needs가 꼭 필요로 하는 말이에요.',
      '한 줄 정리: 주어와 동사부터 찾고, 그 동사가 꼭 필요로 하는 말까지 확인합니다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b01-p1-1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '영어 문장은 주어와 동사가 만나야 핵심이 선다.',
        correctIsO: true,
        explanation: '누가(주어)와 무슨 일(동사)이 만나야 한 줄 이야기가 됩니다.',
      ),
      GrammarMcProblem(
        id: 'b01-p1-2',
        prompt: 'I talk.에서 동사는?',
        sentence: 'I talk.',
        options: ['I', 'talk', 'I talk 전체', '마침표'],
        correctIndex: 1,
        explanation: 'I는 주어, talk는 동사입니다.',
      ),
      GrammarMcProblem(
        id: 'b01-p1-3',
        prompt: 'Mina needs a pencil today.에서 빼면 뜻이 서지 않는 말은?',
        sentence: 'Mina needs a pencil today.',
        options: ['today', 'a pencil', 'today와 a pencil 모두', '둘 다 빼도 된다'],
        correctIndex: 1,
        explanation: 'today는 빼도 핵심 뜻이 남지만, needs는 무엇이 필요한지를 꼭 요구하므로 a pencil은 뺄 수 없습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '2. 문장의 핵심을 표시하는 법',
    paragraphs: [
      '· 주어(S): 일이나 상태의 주인공 (사람, 사물, 대명사 등)',
      '· 동사(V): 주어가 하는 일 또는 상태',
      '<<I talk.>>\n→ 나는 말한다. (I 주어 / talk 동사)',
      '<<I like soccer.>>\n'
          '→ 나는 축구를 좋아한다. (I 주어 / like 동사 / soccer는 like가 뜻을 완성하려고 필요로 하는 말)',
      '영어 문장은 동사에 따라 뒤에 “무엇을”이 나올 때도 있고, 안 나올 때도 있습니다. '
          '같은 ‘말하다’라도 동사마다 뒤에 무엇이 이어지는지가 조금 다릅니다. 자세한 자리는 5형식에서 다시 봅니다.',
      '한 줄 정리: 핵심은 주어 + 동사. 동사에 따라 뒤가 달라질 수 있고, 그 자리는 뒤에서 하나씩 봅니다.',
    ],
    tables: [
      GrammarTheoryTable(
        caption: '비슷한 뜻, 다른 뒤',
        headers: ['동사', '먼저 오는 일', '예'],
        rows: [
          ['talk', '말하고 있다는 일', 'I talk. / I talk with my mom.'],
          ['speak', '어떻게 말하는가', 'She speaks loudly.'],
          ['say', '무슨 말을 하는가', 'He says “hello”.'],
          ['tell', '누구에게 말하는가', 'I tell him a story.'],
        ],
      ),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b01-p2-1',
        prompt: 'I like soccer.에서 주어는?',
        sentence: 'I like soccer.',
        options: ['like', 'soccer', 'I', 'I like soccer 전체'],
        correctIndex: 2,
        explanation: '주어는 I, 동사는 like입니다. soccer는 like 뒤에 이어지는 말입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b01-p2-2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '영어 동사 중에는 뒤에 ‘무엇을’ 없이도 핵심을 이루는 동사가 있다.',
        correctIsO: true,
        explanation: 'I talk.처럼 주어와 동사만으로 핵심이 서는 경우도 있습니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '3. 영어문법의 기본은 핵심문장부터 익히기',
    paragraphs: [
      '핵심문장을 설명할 때 수식어를 쓰게 됩니다. 한국어 수식어 어순은 영어와 다르므로, '
          '영어에서는 핵심을 먼저 세운 뒤 수식어구를 붙이는 순서를 익힙니다.',
      '<<My little brother cries.>>\n→ 어린 남동생이 운다. (핵심 문장)',
      '<<My little brother always cries.>>\n→ 어린 남동생이 항상 운다. (always 수식어구)',
      '<<My little brother always cries loudly.>>\n'
          '→ 어린 남동생이 항상 크게 운다. (loudly 수식어구)',
      '<<My little brother always cries loudly in the morning.>>\n'
          '→ 어린 남동생이 아침마다 항상 크게 운다. (in the morning 수식어구)',
      '핵심문장은 my little brother cries → 남동생이 운다. '
          '수식어구는 항상(always), 크게(loudly), 아침에(in the morning)입니다.',
      '수식어구는 상황에 따라 하나만 써도 되고, 여러 개를 섞어 써도 됩니다.',
      '작문할 때에는 핵심을 먼저 정하고, 수식어구를 어떤 말로 붙일지를 고릅니다.',
      '앞으로의 일은 핵심문장부터 이해하는 것입니다. '
          '핵심이 서면 수식어구를 붙여 언제·어떻게·어디서인지를 더합니다.',
      '한 줄 정리: 먼저 핵심, 그다음 수식어구.',
    ],
    steps: [
      GrammarTheorySteps(steps: ['주어·동사를 찾고 동사에 필요한 말까지 채운다', '언제·어떻게·어디서인지 필요한 추가 정보를 붙인다']),
    ],
    miniChecks: [
      GrammarMcProblem(
        id: 'b01-p3-1',
        prompt: 'My little brother always cries.에서 핵심은?',
        sentence: 'My little brother always cries.',
        options: [
          'always cries',
          'My little brother cries',
          'always',
          'My little brother always',
        ],
        correctIndex: 1,
        explanation: '핵심은 남동생이 운다입니다. always는 수식어구입니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b01-p3-2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '수식어구는 핵심 문장에 반드시 여러 개를 붙여야 한다.',
        correctIsO: false,
        explanation: '수식어구는 하나만 써도 되고, 없어도 핵심은 섭니다.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '4. 핵심어구와 수식어구 구분하기',
    paragraphs: [
      '1) <<Cats sleep.>>\n→ 고양이들이 잔다. (S: Cats / V: sleep)',
      '2) <<Time flies.>>\n→ 시간이 빨리 간다. (S: Time / V: flies)',
      '3) <<We walked after lunch.>>\n'
          '→ 우리는 점심식사 후에 걸었다.\n'
          '핵심: we walked. (after lunch는 수식어구)',
      '4) <<The teacher smiled at the students.>>\n'
          '→ 선생님이 학생들에게 웃었다.\n'
          '핵심: The teacher smiled / 수식어구: at the students',
      '한 줄 정리: 핵심을 먼저 말하고, 장면(언제·어디서)은 수식어구로 붙입니다.',
      '다음 연습에서 한글을 보고 영어 문장을 만들어 봅시다.',
    ],
    miniChecks: [
      GrammarMcProblem.ox(
        id: 'b01-m1',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'The dog barks. 의 핵심은 dog와 barks이다.',
        correctIsO: true,
        explanation: '주어 the dog, 동사 barks.',
      ),
      GrammarMcProblem.ox(
        id: 'b01-m2',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: '주어만 있어도 문장의 핵심이 성립한다.',
        correctIsO: false,
        explanation: '주어와 동사가 만나야 핵심이 섭니다.',
      ),
      GrammarMcProblem.ox(
        id: 'b01-m3',
        prompt: '이 설명이 맞으면 O, 틀리면 X',
        sentence: 'We walked after lunch. 에서 after lunch는 핵심 동사이다.',
        correctIsO: false,
        explanation: '핵심은 we–walked. after lunch는 수식어구.',
      ),
    ],
  ),
  GrammarTheoryPage(
    title: '마지막 한 줄',
    paragraphs: [
      '문장의 핵심은 주어와 동사가 만나는 자리입니다. 00에서 익힌 “핵심을 먼저 읽고 수식어구를 붙인다”는 태도를, 이 단원에서는 주어·동사 표시로 이어 갑니다.',
      '어떤 동사는 목적어가 꼭 필요하고, 어떤 동사는 목적어 없이도 뜻이 완성됩니다. 동사에 따라 뒤 자리가 달라지는 모습은 뒤에서 하나씩 봅니다.',
    ],
  ),
];

// ── B-00 연습 (4지선다 · 보기에 한국어 해석 병기) ──

const _b00Practice = <GrammarMcProblem>[
  GrammarMcProblem(
    id: 'b00-1',
    prompt: '문장의 핵심에 가장 가까운 것을 고르세요.',
    sentence: 'Birds fly in the sky.',
    options: [
      'Birds fly (새들이 난다)',
      'in the sky (하늘에서)',
      'the sky (하늘)',
      'fly in (…에서 난다)',
    ],
    correctIndex: 0,
    explanation: '핵심은 주어+동사 관계 “Birds fly”. in the sky는 수식어구(어디서).',
  ),
  GrammarMcProblem(
    id: 'b00-2',
    prompt: '문장의 핵심에 가장 가까운 것을 고르세요.',
    sentence: 'She laughed at the joke.',
    options: [
      'at the joke (농담에)',
      'She laughed (그녀가 웃었다)',
      'the joke (농담)',
      'laughed at (…에 웃었다)',
    ],
    correctIndex: 1,
    explanation: 'She – laughed 가 중심 이야기. at the joke는 장면(수식어구).',
  ),
  GrammarMcProblem(
    id: 'b00-3',
    prompt: '문장의 핵심에 가장 가까운 것을 고르세요.',
    sentence: 'We walked after dinner.',
    options: [
      'after dinner (저녁 식사 후에)',
      'We walked (우리는 걸었다)',
      'dinner (저녁 식사)',
      'walked after (…후에 걸었다)',
    ],
    correctIndex: 1,
    explanation: 'we – walked 가 핵심. after dinner는 언제(수식어구, 보통 뒤에).',
  ),
  GrammarMcProblem(
    id: 'b00-4',
    prompt: '수식어구(장면)에 해당하는 것을 고르세요.',
    sentence: 'I am talking with you.',
    options: [
      'I (나)',
      'am talking (이야기하는 중이다)',
      'with you (너와)',
      'talking with (…와 이야기함)',
    ],
    correctIndex: 2,
    explanation: 'with you는 누구와(수식어구). 핵심에 가까운 일은 am talking.',
  ),
  GrammarMcProblem(
    id: 'b00-5',
    prompt: '수식어구에 해당하는 것을 고르세요.',
    sentence: 'They play in the park.',
    options: [
      'They play (그들은 논다)',
      'in the park (공원에서)',
      'They (그들)',
      'play in (…에서 논다)',
    ],
    correctIndex: 1,
    explanation: 'in the park = 어디서(수식어구). 핵심은 They play.',
  ),
  GrammarMcProblem(
    id: 'b00-6',
    prompt: '해석 순서로 가장 알맞은 것은?',
    sentence: '해석할 때 어떤 순서가 좋을까요?',
    options: [
      '수식어구만 읽고 끝낸다.',
      '수식어구부터 읽고 핵심은 나중에 본다.',
      '핵심을 먼저 읽고, 그다음 수식어구를 붙인다.',
      '단어 뜻만 앞에서부터 이으면 충분하다.',
    ],
    correctIndex: 2,
    explanation: '핵심을 먼저, 수식어구를 나중에 붙입니다.',
  ),
  GrammarMcProblem(
    id: 'b00-7',
    prompt: '다음 설명으로 옳은 것은?',
    sentence: '“Cats sleep on the sofa.”',
    options: [
      '핵심만 살리면 “고양이들이 잔다.”에 가깝다.',
      '핵심은 on the sofa 이다.',
      'sofa 가 주어이다.',
      '수식어구가 없으면 문장이 성립하지 않는다.',
    ],
    correctIndex: 0,
    explanation: '핵심 Cats–sleep = 고양이들이 잔다. on the sofa는 수식어구.',
  ),
  GrammarMcProblem(
    id: 'b00-8',
    prompt: '구조상 가장 중심에 두는 일에 가까운 것을 고르세요.',
    sentence: 'I am talking with you. (나는 너와 이야기하는 중이다.)',
    options: [
      '상대가 누구인지가 문장의 전부이다.',
      '주어가 이야기하고 있다는 일이 중심에 가깝다.',
      'with 가 동사보다 중요하다.',
      'you 가 주어이다.',
    ],
    correctIndex: 1,
    explanation: '일의 중심은 “내가 말하는 중”. with you는 장면을 더합니다.',
  ),
  GrammarMcProblem(
    id: 'b00-9',
    prompt: '수식어구가 없는 문장을 고르세요.',
    sentence: '다음 중 하나를 고르세요.',
    options: [
      'Time flies. (시간이 간다)',
      'Time flies so fast. (시간이 매우 빨리 간다)',
      'Time flies in winter. (겨울에는 시간이 간다)',
      'Time flies in the morning. (아침에 시간이 간다)',
    ],
    correctIndex: 0,
    explanation: 'Time flies. 는 주어+동사만 있는 핵심 문장에 가깝습니다.',
  ),
  GrammarMcProblem(
    id: 'b00-10',
    prompt: '핵심과 수식어구를 바르게 짝지은 것은?',
    sentence: 'The birds sing in the morning. (새들이 아침에 노래한다.)',
    options: [
      '핵심: in the morning (아침에) / 수식어구: the birds sing (새들이 노래한다)',
      '핵심: the birds – sing (새들이 노래한다) / 수식어구: in the morning (아침에)',
      '핵심: the birds (새들) / 수식어구: sing (노래한다)',
      '핵심: morning – sing / 수식어구: the birds',
    ],
    correctIndex: 1,
    explanation:
        '핵심 the birds–sing, 수식어구 in the morning(언제). 수식어구는 문장 뒤에 둔 형태가 흔합니다.',
  ),
];

// ── B-01 연습 (4지선다) ───────────────────────────────────

const _b01Practice = <GrammarMcProblem>[
  GrammarMcProblem(
    id: 'b01-1',
    prompt: '주어(주인공)를 고르세요.',
    sentence: 'Dogs run.',
    options: ['Dogs', 'run', 'Dogs run', '없음'],
    correctIndex: 0,
    explanation: '주어 Dogs, 동사 run. 핵심: 개들이 달린다.',
  ),
  GrammarMcProblem(
    id: 'b01-2',
    prompt: '동사(일·상태)를 고르세요.',
    sentence: 'The baby cries.',
    options: ['The baby', 'cries', 'The', 'baby cries'],
    correctIndex: 1,
    explanation: '동사 cries. 주어 The baby.',
  ),
  GrammarMcProblem(
    id: 'b01-3',
    prompt: '핵심 “누가 – 무엇을”로 가장 알맞은 것은?',
    sentence: 'We walked after lunch.',
    options: [
      'after – lunch',
      'we – walked',
      'lunch – walked',
      'walked – after',
    ],
    correctIndex: 1,
    explanation: '핵심 we–walked. after lunch는 수식어구(문장 뒤).',
  ),
  GrammarMcProblem(
    id: 'b01-4',
    prompt: '주어를 고르세요.',
    sentence: 'Time flies.',
    options: ['Time', 'flies', 'Time flies', '없음'],
    correctIndex: 0,
    explanation: '주어 Time, 동사 flies.',
  ),
  GrammarMcProblem(
    id: 'b01-5',
    prompt: '동사를 고르세요.',
    sentence: 'My friends smile.',
    options: ['My', 'friends', 'smile', 'My friends'],
    correctIndex: 2,
    explanation: '주어 My friends, 동사 smile.',
  ),
  GrammarMcProblem(
    id: 'b01-6',
    prompt: '이 문장의 핵심만 살린 해석에 가장 가까운 것은?',
    sentence: 'The teacher smiled at the students in the quiet room.',
    options: ['조용한 방에서', '선생님이 미소 지었다.', '학생들을 향해', '조용한 방의 학생들'],
    correctIndex: 1,
    explanation:
        '핵심 the teacher – smiled. at the students, in the quiet room은 수식어구.',
  ),
  GrammarMcProblem(
    id: 'b01-7',
    prompt: '주어+동사 표시로 알맞은 것은?',
    sentence: 'Cats sleep on the sofa.',
    options: [
      'S: on the sofa / V: sleep',
      'S: Cats / V: sleep',
      'S: Cats / V: on the sofa',
      'S: sleep / V: Cats',
    ],
    correctIndex: 1,
    explanation: 'S Cats, V sleep. on the sofa는 수식어구.',
  ),
  GrammarMcProblem(
    id: 'b01-8',
    prompt: '주어(주인공)를 고르세요.',
    sentence: 'Birds fly.',
    options: ['Birds', 'fly', '없음', 'Birds fly'],
    correctIndex: 0,
    explanation: '주어 Birds, 동사 fly. 짧은 문장도 주어+동사 핵심이 있습니다.',
  ),
  GrammarMcProblem(
    id: 'b01-9',
    prompt: '핵심 “누가 – 무엇을”로 가장 알맞은 것은?',
    sentence: 'The lights went out suddenly.',
    options: [
      'suddenly – the lights',
      'the lights – went out',
      'went – out',
      'lights – suddenly',
    ],
    correctIndex: 1,
    explanation: '핵심 the lights – went out. suddenly는 수식어구(어떻게 느낌).',
  ),
  GrammarMcProblem(
    id: 'b01-10',
    prompt: '이 문장의 핵심만 살린 해석에 가장 가까운 것은?',
    sentence: 'She runs in the park every morning.',
    options: ['매일 아침', '그녀가 달린다.', '공원에서', '매일 아침 공원'],
    correctIndex: 1,
    explanation: '핵심 she – runs. in the park, every morning은 수식어구(문장 뒤).',
  ),
];
