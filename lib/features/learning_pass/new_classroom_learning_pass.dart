/// 새로 추가된 학습소의 학습 자유이용권 과목 (2026-12-26, 기존 학습소 가격 기준에 맞춤).
///
/// 가격 기준([LearningPassTier]):
/// - 초등: 하늘별 60 / 단원 — 수학·과학·사회가 아닌 초등 과목과 같다.
///   (만능별 150은 초등 과학·사회에만 적용. 기존 가격 테스트가 그 밖의 과목은 하늘별인지 확인한다.)
/// - 중등: 하늘별 80 / 단원 — 수학·과학·사회가 아닌 과목(중등 국어문법 등)과 같다.
/// - 고등: 하늘별 100 / 단원 — 통합과학·고등 선택과학·사회 선택과목과 같다
///   (만능별 200은 [LearningPassTier.high] 주석대로 아직 적용하지 않은 가격).
/// - 전단원 = (단원 수 − 1) × 단원가.
/// - 맛보기: 초등 과정은 앞 2단원, 중·고등은 앞 1단원(기본값).
///
/// 앱 시작 때 [LearningPassSubjects.registerAll]에 함께 등록된다.
/// 일본어·한자는 단원 목록이 JSON 목록에서 정해지므로 허브가 목록을 읽은 뒤 [japanesePasses]로 등록한다.
library;

import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';

/// 초등 과정의 맛보기 단원 수(1·2단원 무료, [StarEconomy.freeLessonChapterCount]와 같다).
const int kElementaryFreeUnits = 2;

LearningPassSubject _subject({
  required String id,
  required String title,
  required LearningPassTier tier,
  required List<String> unitIds,
  Map<String, String> unitTitles = const {},
  int freeUnitCount = 1,
  StarLedgerCategory category = StarLedgerCategory.other,
}) => LearningPassSubject(
  id: id,
  title: title,
  tier: tier,
  unitIds: List.unmodifiable(unitIds),
  unitTitles: Map.unmodifiable(unitTitles),
  freeUnitCount: freeUnitCount,
  universal: false,
  ledgerCategory: category,
);

// ───────── 기술·가정 ─────────

const techHomeMiddlePassId = 'tech_home_middle';
const techHomeHighPassId = 'tech_home_high';

/// 중학교 기술·가정: 중등 하늘별 80 / 차시, 1차시 맛보기.
LearningPassSubject techHomeMiddlePass(Map<String, String> titles) => _subject(
  id: techHomeMiddlePassId,
  title: '중학교 기술·가정',
  tier: LearningPassTier.middle,
  unitIds: titles.keys.toList(),
  unitTitles: titles,
);

/// 고등학교 기술·가정: 고등 하늘별 100 / 차시, 1차시 맛보기.
LearningPassSubject techHomeHighPass(Map<String, String> titles) => _subject(
  id: techHomeHighPassId,
  title: '고등학교 기술·가정',
  tier: LearningPassTier.high,
  unitIds: titles.keys.toList(),
  unitTitles: titles,
);

/// 목록을 읽기 전 등록용(차시 수는 catalog.json 기준: 중 31 · 고 17).
LearningPassSubject techHomeMiddlePassDefault() => techHomeMiddlePass({
  for (var i = 1; i <= 31; i++) 'THM-${i.toString().padLeft(2, '0')}': '$i차시',
});

LearningPassSubject techHomeHighPassDefault() => techHomeHighPass({
  for (var i = 1; i <= 17; i++) 'THH-${i.toString().padLeft(2, '0')}': '$i차시',
});

// ───────── 정보 · 인공지능 기초 ─────────

const informaticsPassId = 'informatics_high';
const aiBasicsPassId = 'ai_basics_high';

/// 정보(고1): 고등 하늘별 100 / 단원, 1단원 맛보기.
LearningPassSubject informaticsPass(
  List<String> unitIds, [
  Map<String, String> titles = const {},
]) => _subject(
  id: informaticsPassId,
  title: '정보',
  tier: LearningPassTier.high,
  unitIds: unitIds,
  unitTitles: titles,
);

/// 인공지능 기초(고등): 고등 하늘별 100 / 단원, 1단원 맛보기.
LearningPassSubject aiBasicsPass(
  List<String> unitIds, [
  Map<String, String> titles = const {},
]) => _subject(
  id: aiBasicsPassId,
  title: '인공지능 기초',
  tier: LearningPassTier.high,
  unitIds: unitIds,
  unitTitles: titles,
);

LearningPassSubject informaticsPassDefault() => informaticsPass([
  for (var i = 2; i <= 30; i++) 'INF-${i.toString().padLeft(2, '0')}',
]);

LearningPassSubject aiBasicsPassDefault() => aiBasicsPass([
  for (var i = 1; i <= 19; i++) 'AIB22-${i.toString().padLeft(2, '0')}',
]);

// ───────── 일본어 · 한자 ─────────

const japaneseIntroPassId = 'japanese_intro';
const japaneseSchoolPassId = 'japanese_school';
const japaneseKanjiPassId = 'japanese_kanji';
const japaneseJlptPassId = 'japanese_jlpt';

/// 일본어·한자 네 갈래. 중등 하늘별 80 / 단원.
/// 입문(가나·기초 어휘)은 앞 2단원, 나머지는 앞 1단원 맛보기.
List<LearningPassSubject> japanesePasses({
  required Map<String, String> intro,
  required Map<String, String> school,
  required Map<String, String> kanji,
  required Map<String, String> jlpt,
}) => [
  _subject(
    id: japaneseIntroPassId,
    title: '일본어 입문',
    tier: LearningPassTier.middle,
    unitIds: intro.keys.toList(),
    unitTitles: intro,
    freeUnitCount: 2,
  ),
  _subject(
    id: japaneseSchoolPassId,
    title: '일본어 교과서 문형',
    tier: LearningPassTier.middle,
    unitIds: school.keys.toList(),
    unitTitles: school,
  ),
  _subject(
    id: japaneseKanjiPassId,
    title: '한자 학습소',
    tier: LearningPassTier.middle,
    unitIds: kanji.keys.toList(),
    unitTitles: kanji,
  ),
  _subject(
    id: japaneseJlptPassId,
    title: 'JLPT 대비',
    tier: LearningPassTier.middle,
    unitIds: jlpt.keys.toList(),
    unitTitles: jlpt,
  ),
];

// ───────── 시뮬레이션룸 ─────────

const sailSimPassId = 'sim_sail';
const castawaySimPassId = 'sim_castaway';

/// 대항해 모페 거상: Lv.1 무료, Lv.2부터 레벨마다 중등 하늘별 80.
final LearningPassSubject sailSimPass = _subject(
  id: sailSimPassId,
  title: '대항해 모페 거상',
  tier: LearningPassTier.middle,
  unitIds: const ['sail_lv1', 'sail_lv2', 'sail_lv3', 'sail_lv4'],
  unitTitles: const {
    'sail_lv1': 'Lv.1',
    'sail_lv2': 'Lv.2',
    'sail_lv3': 'Lv.3',
    'sail_lv4': 'Lv.4',
  },
  category: StarLedgerCategory.socialLesson,
);

String sailSimLevelUnit(int level) => 'sail_lv${level.clamp(1, 4)}';

/// 엘리아 표류기: 1화 무료, 2화부터 중등 하늘별 80. (2화는 아직 준비 중)
final LearningPassSubject castawaySimPass = _subject(
  id: castawaySimPassId,
  title: '엘리아 표류기',
  tier: LearningPassTier.middle,
  unitIds: const ['castaway_ep1', 'castaway_ep2'],
  unitTitles: const {'castaway_ep1': '1화', 'castaway_ep2': '2화'},
  category: StarLedgerCategory.scienceLesson,
);

// ───────── 초등 영어 독해 ─────────

const elementaryEnglishReadingPassId = 'elem_english_reading';

/// 초등 영어 독해 훈련소: 하늘별 2개 / 편, 앞 2편 무료.
LearningPassSubject elementaryEnglishReadingPass(
  List<String> lessonIds, [
  Map<String, String> titles = const {},
]) => LearningPassSubject(
  id: elementaryEnglishReadingPassId,
  title: '초등 영어 독해',
  tier: LearningPassTier.elementary,
  unitIds: List.unmodifiable(lessonIds),
  unitTitles: Map.unmodifiable(titles),
  freeUnitCount: kElementaryFreeUnits,
  unitPriceOverride: 2,
  excludeFreeUnitsFromFullPrice: true,
);

LearningPassSubject elementaryEnglishReadingPassDefault() =>
    elementaryEnglishReadingPass(const [
      'E1-01', 'E1-02', 'E1-03',
      'E2-01', 'E2-02', 'E2-06',
      'E3-01', 'E3-02', 'E3-05',
      'E4-01', 'E4-02', 'E4-05',
      'E5-01', 'E5-02', 'E5-05',
      'E6-01', 'E6-02', 'E6-03',
    ]);

// ───────── 별관 한글 길 · 초등 국어 ─────────

const annexHangulPassId = 'annex_hangul_path';

/// 별관 한글 길(Lv.1~10): 초등 만능별 150 / 레벨, Lv.1·2 맛보기.
/// 숫자 길과 유아 놀이는 무료라 이용권을 두지 않는다.
final LearningPassSubject annexHangulPass = _subject(
  id: annexHangulPassId,
  title: '별관 한글 길',
  tier: LearningPassTier.elementary,
  unitIds: [for (var i = 1; i <= 10; i++) 'hangul_lv$i'],
  unitTitles: {for (var i = 1; i <= 10; i++) 'hangul_lv$i': 'Lv.$i'},
  freeUnitCount: kElementaryFreeUnits,
);

String annexHangulLevelUnit(int level) => 'hangul_lv$level';

const elemKorean12PassId = 'elem_korean_12';
const elemKorean34PassId = 'elem_korean_34';
const elemKorean56PassId = 'elem_korean_56';

/// 초등 국어학습소 학년군별 이용권: 초등 만능별 150 / 단원, 앞 2단원 맛보기.
LearningPassSubject elemKoreanPass(int band, List<String> unitIds) => _subject(
  id: switch (band) {
    0 => elemKorean12PassId,
    1 => elemKorean34PassId,
    _ => elemKorean56PassId,
  },
  title: switch (band) {
    0 => '초등 국어 1·2학년',
    1 => '초등 국어 3·4학년',
    _ => '초등 국어 5·6학년',
  },
  tier: LearningPassTier.elementary,
  unitIds: unitIds,
  freeUnitCount: kElementaryFreeUnits,
);

/// 목록을 읽기 전 등록용 자리(단원 id는 화면이 목록을 읽을 때 실제 id로 다시 등록한다).
List<LearningPassSubject> newClassroomPassSubjects() => [
  techHomeMiddlePassDefault(),
  techHomeHighPassDefault(),
  informaticsPassDefault(),
  aiBasicsPassDefault(),
  sailSimPass,
  castawaySimPass,
  elementaryEnglishReadingPassDefault(),
  annexHangulPass,
];
