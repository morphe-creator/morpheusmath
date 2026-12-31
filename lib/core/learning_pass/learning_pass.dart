/// 「학습 자유이용권」 공용 규격 (2026-12-04 사용자 확정, 2026-12-05 가격 개정).
///
/// - 2026-12-05: 수학 · 과학 · 사회 대단원 이용권은 만능별 초등 150 · 중등 180 ([LearningPassSubject.universal]).
///   그 밖의 과목은 아래 옛 하늘별 가격 그대로.
/// - 단원별 구매: 초등 60 · 중등 80 · 고등 100 (하늘별/파란별)
/// - 전단원(전학년) 학습 자유이용권: `(전체 단원 수 − 1) × 단원가` (1단원 값 할인)
/// - 이미 산 단원이 있으면 `max(0, 전단원가 − 이미 산 단원가 합)` 으로 차액만 받는다.
///
/// 저장은 기존 직접 해금 목록([StorageKeys.directContentUnlocksV1])에 `learningPass:` 로
/// 시작하는 id를 더하는 방식이다. 그래서 따로 손대지 않아도
/// - 계정(users/{uid}.directUnlocks)에 arrayUnion 으로 올라가고 ([CloudSyncService.pushTreePasses])
/// - 로그인하면 복원되고, 계정을 바꾸면 계정별로 격리된다 ([AccountEntitlementGuard]).
///
/// 기존 트리 이용권(통합사회 500 · 고등한국사 700 · 영문법 · 국어 어휘 · 수학 소단원 등)은
/// 저장 키 · 서버 필드 · 만능별 가격을 그대로 둔다. 화면 이름만 「학습 자유이용권」으로 부른다.
///
/// 새 학습소는 [LearningPassSubject] 하나(과목 id + 단원 id 목록 + 학교급)만 만들어
/// [LearningPassCatalog.register] 하거나 바로 넘기면 구매 창 · 잠금 · 동기화가 같이 동작한다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 화면에 쓰는 이름.
abstract final class LearningPassLabels {
  static const name = '학습 자유이용권';
  static const unitPurchase = '단원별 구매';
  static const fullPurchase = '전단원 학습 자유이용권';
  static const using = '학습 자유이용권 이용 중';
}

/// 학교급별 단원 가격(하늘별).
enum LearningPassTier {
  elementary('초등', 60, 150),
  middle('중등', 80, 180),
  high('고등', 100, 200);

  const LearningPassTier(this.labelKo, this.unitBlueCost, this.unitUniversalCost);

  final String labelKo;

  /// 옛 가격: 단원 1개(하늘별). 만능별 가격으로 옮기지 않은 과목이 쓴다.
  final int unitBlueCost;

  /// 새 가격: 대단원 1개(만능별). 초등 150 · 중등 180 · 고등 200(고등은 아직 적용 안 함).
  final int unitUniversalCost;
}

/// 순수 가격 계산. 화면 · 저장소와 무관하다.
abstract final class LearningPassPricing {
  /// 학습 자유이용권은 하늘(파란)별로 산다.
  static const StarKind starKind = StarKind.blue;

  /// 수학 · 과학 · 사회 대단원 이용권은 만능별(빨강)로 산다.
  static const StarKind universalStarKind = StarKind.red;

  /// 전체 구매 할인: 단원 N개 값을 깎는다(미결정 — 여기 한 곳만 고치면 된다).
  static const int fullPassDiscountUnits = 1;

  static int unitPrice(LearningPassTier tier) => tier.unitBlueCost;

  /// 전단원 정가: (단원 수 − 1) × 단원가. 단원이 1개뿐이면 단원가 그대로.
  static int fullPassListPrice({required int unitCount, required int unitPrice}) {
    if (unitCount <= 0 || unitPrice <= 0) return 0;
    if (unitCount <= fullPassDiscountUnits) return unitCount * unitPrice;
    return (unitCount - fullPassDiscountUnits) * unitPrice;
  }

  /// 이미 산 단원 값을 뺀 실제 결제 금액. 0 아래로 내려가지 않는다.
  static int fullPassPrice({
    required int unitCount,
    required int unitPrice,
    required int ownedUnitCount,
  }) {
    final list = fullPassListPrice(unitCount: unitCount, unitPrice: unitPrice);
    final credit = math.max(0, ownedUnitCount) * unitPrice;
    return math.max(0, list - credit);
  }

  /// 기구매 공제액(정가를 넘지 않는다).
  static int ownedCredit({
    required int unitCount,
    required int unitPrice,
    required int ownedUnitCount,
  }) {
    final list = fullPassListPrice(unitCount: unitCount, unitPrice: unitPrice);
    return math.min(list, math.max(0, ownedUnitCount) * unitPrice);
  }
}

/// 한 과목(또는 학년 묶음)의 학습 자유이용권 정의.
class LearningPassSubject {
  const LearningPassSubject({
    required this.id,
    required this.title,
    required this.tier,
    required this.unitIds,
    this.unitTitles = const <String, String>{},
    this.freeUnitCount = 1,
    this.ledgerCategory = StarLedgerCategory.other,
    this.legacyFullPassStorageKey,
    this.universal = false,
    this.supportsWorksheet = false,
    this.unitPriceOverride,
    this.excludeFreeUnitsFromFullPrice = false,
  });

  /// 저장 id에 쓰는 과목 키. 예: `high_soc_v2.tongsa`, `elem_sci_g3`.
  final String id;

  /// 화면 이름. 예: `통합사회`, `초3 과학`.
  final String title;
  final LearningPassTier tier;

  /// 단원 순서대로의 단원 id.
  final List<String> unitIds;

  /// 단원 id → 화면 이름(없으면 id를 쓴다).
  final Map<String, String> unitTitles;

  /// 앞에서부터 이 개수만큼은 이용권 없이 연다(맛보기). 기본 1단원.
  final int freeUnitCount;

  /// 별 원장 분류.
  final StarLedgerCategory ledgerCategory;

  /// 예전 bool 트리 이용권 키가 있으면 그 값도 전단원 이용권으로 본다(호환).
  final String? legacyFullPassStorageKey;

  /// true면 만능별 대단원 가격(초등 150 · 중등 180), false면 옛 하늘별 가격.
  /// 이미 하늘별로 산 이용권은 id만 저장돼 있어서 그대로 유지된다.
  final bool universal;

  /// 공용 문제 생성과 학습지 내보내기가 실제 연결된 과목.
  final bool supportsWorksheet;
  final int? unitPriceOverride;
  final bool excludeFreeUnitsFromFullPrice;

  StarKind get starKind =>
      universal ? LearningPassPricing.universalStarKind : LearningPassPricing.starKind;

  int get unitCount => unitIds.length;
  int get unitPrice => unitPriceOverride ??
      (universal ? tier.unitUniversalCost : LearningPassPricing.unitPrice(tier));
  int get pricedUnitCount => excludeFreeUnitsFromFullPrice
      ? math.max(0, unitCount - freeUnitCount)
      : unitCount;
  int get fullPassListPrice => LearningPassPricing.fullPassListPrice(
    unitCount: pricedUnitCount,
    unitPrice: unitPrice,
  );

  /// 전단원 정가에서 할인된 금액(1단원 값).
  int get fullPassDiscount => pricedUnitCount * unitPrice - fullPassListPrice;

  int indexOfUnit(String unitId) => unitIds.indexOf(unitId);

  bool containsUnit(String unitId) => unitIds.contains(unitId);

  bool isFreeUnit(String unitId) {
    final i = indexOfUnit(unitId);
    return i >= 0 && i < freeUnitCount;
  }

  String unitTitleOf(String unitId) => unitTitles[unitId] ?? unitId;
}

/// 직접 해금 목록에 넣는 id 규칙.
abstract final class LearningPassIds {
  static const prefix = 'learningPass:';

  static String full(String subjectId) => '$prefix$subjectId:all';

  static String unit(String subjectId, String unitId) =>
      '$prefix$subjectId:unit:$unitId';

  static bool isLearningPassId(String id) => id.startsWith(prefix);
}

/// 단원을 여는 이유.
enum LearningPassAccess {
  /// 맛보기 단원.
  free,

  /// 단원을 샀다.
  unitOwned,

  /// 전단원 학습 자유이용권.
  fullPass,

  /// 관리자 · 선생님 도구.
  staff,

  /// 이용권 도입 전에 이미 시작한 단원(진행 중 학생 보호).
  started,

  /// 잠김. 구매가 필요하다.
  locked;

  bool get canOpen => this != LearningPassAccess.locked;
}

/// 구매 결과.
enum LearningPassPurchaseResult { purchased, alreadyOwned, notEnoughStars, failed }

/// 기기에 저장된 학습 자유이용권을 읽고 쓴다.
class LearningPassStore {
  LearningPassStore(this._prefs);

  final SharedPreferences _prefs;

  Set<String> get _ids => ContentProgression.directUnlockIds(_prefs);

  /// 관리자 · 선생님 구독은 모든 단원을 연다(기존 학습소와 같다).
  bool get staffBypass =>
      ContentProgression.unlockAll(_prefs) ||
      TeacherEntitlement.canUseTeacherTools(
        AdminConfig.emailFromPrefs(_prefs),
        _prefs,
      );

  bool hasFullPass(LearningPassSubject s) {
    final legacy = s.legacyFullPassStorageKey;
    if (legacy != null && (_prefs.getBool(legacy) ?? false)) return true;
    return _ids.contains(LearningPassIds.full(s.id));
  }

  /// 단원을 따로 샀는지(전단원 이용권은 포함하지 않는다).
  bool boughtUnit(LearningPassSubject s, String unitId) =>
      _ids.contains(LearningPassIds.unit(s.id, unitId));

  /// 단원을 이용권으로 가졌는지(단원 구매 또는 전단원).
  bool ownsUnit(LearningPassSubject s, String unitId) =>
      hasFullPass(s) || boughtUnit(s, unitId);

  /// 이 과목에서 따로 산 단원 수(맛보기 단원은 사지 않으므로 빠진다).
  int ownedUnitCount(LearningPassSubject s) => <String>{
    for (final u in s.unitIds)
      if (boughtUnit(s, u) && (!s.excludeFreeUnitsFromFullPrice || !s.isFreeUnit(u))) u,
  }.length;

  int fullPassPrice(LearningPassSubject s) => LearningPassPricing.fullPassPrice(
    unitCount: s.pricedUnitCount,
    unitPrice: s.unitPrice,
    ownedUnitCount: ownedUnitCount(s),
  );

  int ownedCredit(LearningPassSubject s) => LearningPassPricing.ownedCredit(
    unitCount: s.pricedUnitCount,
    unitPrice: s.unitPrice,
    ownedUnitCount: ownedUnitCount(s),
  );

  LearningPassAccess access(
    LearningPassSubject s,
    String unitId, {
    bool started = false,
  }) {
    if (!s.containsUnit(unitId)) return LearningPassAccess.locked;
    if (hasFullPass(s)) return LearningPassAccess.fullPass;
    if (s.isFreeUnit(unitId)) return LearningPassAccess.free;
    if (boughtUnit(s, unitId)) return LearningPassAccess.unitOwned;
    if (staffBypass) return LearningPassAccess.staff;
    if (started) return LearningPassAccess.started;
    return LearningPassAccess.locked;
  }

  bool canOpen(LearningPassSubject s, String unitId, {bool started = false}) =>
      access(s, unitId, started: started).canOpen;

  /// 별은 쓰지 않고 단원 이용권만 기록한다(결제는 화면에서 끝낸 뒤).
  Future<void> grantUnit(LearningPassSubject s, String unitId) =>
      ContentProgression.addDirectUnlock(_prefs, LearningPassIds.unit(s.id, unitId));

  /// 별은 쓰지 않고 전단원 이용권만 기록한다.
  Future<void> grantFull(LearningPassSubject s) =>
      ContentProgression.addDirectUnlock(_prefs, LearningPassIds.full(s.id));

  /// 단원 1개를 하늘별로 산다.
  Future<LearningPassPurchaseResult> buyUnit(
    LearningPassSubject s,
    String unitId,
    GamificationRepository wallet,
  ) async {
    if (!s.containsUnit(unitId)) return LearningPassPurchaseResult.failed;
    if (s.isFreeUnit(unitId) || ownsUnit(s, unitId)) {
      return LearningPassPurchaseResult.alreadyOwned;
    }
    final cost = s.unitPrice;
    if (wallet.starsOf(s.starKind) < cost) {
      return LearningPassPurchaseResult.notEnoughStars;
    }
    final ok = await wallet.spendStars(
      s.starKind,
      cost,
      category: s.ledgerCategory,
      labelKo: '${s.title} ${s.unitTitleOf(unitId)} ${LearningPassLabels.name}',
      contentId: LearningPassIds.unit(s.id, unitId),
    );
    if (!ok) return LearningPassPurchaseResult.failed;
    await grantUnit(s, unitId);
    return LearningPassPurchaseResult.purchased;
  }

  /// 전단원 이용권을 산다. 이미 산 단원 값은 빼고 받는다(0이면 별 없이 연다).
  Future<LearningPassPurchaseResult> buyFull(
    LearningPassSubject s,
    GamificationRepository wallet,
  ) async {
    if (hasFullPass(s)) return LearningPassPurchaseResult.alreadyOwned;
    final cost = fullPassPrice(s);
    if (cost > 0) {
      if (wallet.starsOf(s.starKind) < cost) {
        return LearningPassPurchaseResult.notEnoughStars;
      }
      final ok = await wallet.spendStars(
        s.starKind,
        cost,
        category: s.ledgerCategory,
        labelKo: '${s.title} ${LearningPassLabels.fullPurchase}',
        contentId: LearningPassIds.full(s.id),
      );
      if (!ok) return LearningPassPurchaseResult.failed;
    }
    await grantFull(s);
    return LearningPassPurchaseResult.purchased;
  }
}

/// 등록된 학습 자유이용권 과목 목록. 새 학습소는 [register] 한 줄로 붙인다.
abstract final class LearningPassCatalog {
  static final Map<String, LearningPassSubject> _subjects =
      <String, LearningPassSubject>{};

  static void register(LearningPassSubject subject) {
    _subjects[subject.id] = subject;
  }

  static void registerAll(Iterable<LearningPassSubject> subjects) {
    for (final s in subjects) {
      register(s);
    }
  }

  static LearningPassSubject? byId(String id) => _subjects[id];

  static List<LearningPassSubject> get all =>
      List<LearningPassSubject>.unmodifiable(_subjects.values);

  /// 단원 id로 과목 찾기(처음 맞는 과목).
  static LearningPassSubject? subjectOfUnit(String unitId) {
    for (final s in _subjects.values) {
      if (s.containsUnit(unitId)) return s;
    }
    return null;
  }
}
