import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/guest_iap_vault.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/services/purchase_recorder.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:shared_preferences/shared_preferences.dart';

final iapServiceProvider = ChangeNotifierProvider<IapService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return IapService(prefs);
});

/// Google Play / App Store 인앱 결제
/// - 소모성 별 패키지
/// - 선생님 월간 구독 ([IapConfig.teacherMonthlyProductId])
/// - 학생 좌석 +10 팩 ([IapConfig.teacherSeats10ProductId])
class IapService extends ChangeNotifier {
  IapService(this._prefs);

  static const _purchaseWaitTimeout = Duration(seconds: 45);

  final SharedPreferences _prefs;
  late final InAppPurchase _iap = InAppPurchase.instance;
  late final PurchaseRecorder _recorder = PurchaseRecorder(_prefs);
  bool _closed = false;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, ProductDetails> _products = {};
  final Set<String> _processedPurchaseIds = {};

  bool _initialized = false;
  bool _available = false;
  final Set<String> _missingProductIds = {};

  /// restorePurchases 진행 중 — 스트림에서 teacher_monthly / seats 를 봤는지
  bool _restoring = false;
  bool _sawTeacherSubDuringRestore = false;
  bool _sawSeatPackDuringRestore = false;

  /// productId → 대기 중 구매 Completer
  final Map<String, Completer<IapPurchaseOutcome>> _pendingBuys = {};

  /// 서버가 확정한 만능별 잔액 반영 콜백 (ShopService 가 등록)
  /// null 이면 서버에 아직 만능 잔액이 없다(시드 전). 기기에 [starsGranted] 만큼 더한다.
  Future<void> Function(int? serverRedBalance, int starsGranted)? onServerStarsBalance;

  /// 선생님 구독 entitlement 변경 시 (UI invalidate 용)
  void Function()? onTeacherEntitlementChanged;

  bool get isAvailable => _available;

  bool get isInitialized => _initialized;

  Set<String> get missingProductIds => Set.unmodifiable(_missingProductIds);

  /// 학습실 잠금에 쓰는 상품만. 좌석 팩이 없어도 교실은 연다.
  Set<String> get missingLearningProductIds => _missingProductIds
      .where(IapConfig.learningGateProductIds.contains)
      .toSet();

  /// 스토어가 응답했는데 별 상품이나 선생님 구독이 등록되어 있지 않다.
  bool get blocksLearning =>
      IapConfig.isStorePlatform &&
      _initialized &&
      _available &&
      missingLearningProductIds.isNotEmpty;

  bool get isTeacherSubActiveLocally =>
      TeacherEntitlement.isLocalSubActive(_prefs);

  Map<String, ProductDetails> get products =>
      Map.unmodifiable(_products);

  ProductDetails? productFor(String productId) => _products[productId];

  String? storePriceLabel(String productId) {
    final p = _products[productId];
    return p?.price;
  }

  Future<void> initialize() async {
    if (!FamilyAccessPolicy.commerceAndAdsAllowed) return;
    if (_initialized) return;
    if (!IapConfig.isStorePlatform) {
      _available = false;
      _initialized = true;
      debugPrint('IapService: not a store platform — IAP disabled');
      return;
    }

    try {
      _available = await _iap.isAvailable();
      if (!_available) {
        _initialized = true;
        debugPrint('IapService: store not available');
        return;
      }

      _subscription = _iap.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object e, StackTrace st) {
          debugPrint('IapService.purchaseStream error: $e\n$st');
        },
      );

      await queryProducts();
      // restore 전에 초기화 완료로 표시해 re-entry 방지
      _initialized = true;
      _notify();
      // 실행 시 구독 복원 (만료 시 entitlement 해제 best-effort)
      await restorePurchases();
      await _recorder.flush();
      debugPrint(
        'IapService ready: ${_products.length} products '
        '(${_products.keys.join(', ')}) '
        'teacherSub=${TeacherEntitlement.isLocalSubActive(_prefs)}',
      );
    } catch (e, st) {
      debugPrint('IapService.initialize failed: $e\n$st');
      _available = false;
      _initialized = true;
    }
  }

  Future<void> queryProducts() async {
    if (!FamilyAccessPolicy.commerceAndAdsAllowed) return;
    if (!_available && IapConfig.isStorePlatform) {
      _available = await _iap.isAvailable();
    }
    if (!_available) return;

    final response = await _iap.queryProductDetails(IapConfig.productIds);
    if (response.error != null) {
      debugPrint(
        'IapService.queryProductDetails error: '
        '${response.error!.code} ${response.error!.message}',
      );
      // 네트워크·스토어 일시 오류를 '상품 미등록'으로 해석하면
      // Wi‑Fi가 꺼진 상태에서 학습실 전체가 잠기는 문제가 생긴다.
      // 실제 notFoundIDs는 정상 응답일 때만 상품 미등록으로 반영한다.
      _missingProductIds.clear();
      _products.clear();
      _notify();
      return;
    }
    // Play 결제는 오프라인(NETWORK_ERROR 등)일 때 error 없이 상품 0개를 돌려주고
    // 모든 ID를 notFoundIDs 에 넣는다. 그대로 믿으면 Wi‑Fi 없이 교실이 잠긴다.
    // 상품이 하나도 안 왔고 인터넷도 없으면 일시 오류로 보고 잠그지 않는다.
    if (response.productDetails.isEmpty &&
        response.notFoundIDs.isNotEmpty &&
        !await NetworkCheck.isOnline()) {
      debugPrint('IapService.queryProducts: offline — skip missing-product gate');
      _missingProductIds.clear();
      _products.clear();
      _notify();
      return;
    }
    _missingProductIds
      ..clear()
      ..addAll(response.notFoundIDs);
    if (_missingProductIds.isNotEmpty) {
      debugPrint(
        'IapService: products not found in store: $_missingProductIds',
      );
    }
    _products
      ..clear()
      ..addEntries(
        response.productDetails.map((p) => MapEntry(p.id, p)),
      );
    _notify();
  }

  /// 스토어에 활성 구매 복원. 구독이 없으면 로컬 store entitlement 해제.
  Future<void> restorePurchases() async {
    if (!FamilyAccessPolicy.commerceAndAdsAllowed) return;
    if (!_initialized && IapConfig.isStorePlatform) {
      // initialize 내부에서 호출될 때는 이미 리스너가 붙어 있음
    }
    if (!_available) {
      if (IapConfig.isStorePlatform) {
        _available = await _iap.isAvailable();
      }
      if (!_available) return;
    }

    _restoring = true;
    _sawTeacherSubDuringRestore = false;
    _sawSeatPackDuringRestore = false;
    var restoreOk = false;
    try {
      await _iap.restorePurchases();
      // purchaseStream 이벤트 수신 여유
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      restoreOk = true;
    } catch (e, st) {
      debugPrint('IapService.restorePurchases: $e\n$st');
    } finally {
      _restoring = false;
      if (!_sawTeacherSubDuringRestore) {
        // 테스트 토글은 유지. 스토어 권한만 해제.
        final hadStore = _prefs.getBool(StorageKeys.teacherSubActive) == true;
        if (hadStore) {
          await TeacherEntitlement.setStoreEntitlement(_prefs, active: false);
          onTeacherEntitlementChanged?.call();
          debugPrint('IapService: teacher sub not in restore — cleared store entitlement');
        }
      }
      // 좌석 팩: 복원이 정상 완료됐는데 teacher_seats_10 이 없으면 해지된 것으로 보고 0으로.
      // (복원 호출 자체가 실패하면 오프라인일 수 있으므로 유지)
      if (restoreOk &&
          !_sawSeatPackDuringRestore &&
          (_prefs.getInt(StorageKeys.teacherSeatPacks) ?? 0) > 0) {
        await TeacherEntitlement.setStoreSeatPacks(_prefs, 0);
        onTeacherEntitlementChanged?.call();
        debugPrint('IapService: seat pack not in restore — cleared');
      }
      debugPrint(
        'IapService restore: seatPackSeen=$_sawSeatPackDuringRestore '
        'packs=${TeacherEntitlement.extraSeatPacks(_prefs)}',
      );
    }
  }

  /// 스토어 결제 시작. 완료·취소·실패까지 대기.
  Future<IapPurchaseOutcome> buyStarPack(StarPack pack) async {
    if (!FamilyAccessPolicy.commerceAndAdsAllowed) return const IapPurchaseOutcome(status: IapPurchaseStatus.storeUnavailable);
    if (!_initialized) await initialize();

    if (!_available) {
      return const IapPurchaseOutcome(
        status: IapPurchaseStatus.storeUnavailable,
      );
    }

    var product = _products[pack.id];
    if (product == null) {
      await queryProducts();
      product = _products[pack.id];
    }
    if (product == null) {
      return IapPurchaseOutcome(
        status: IapPurchaseStatus.productNotFound,
        productId: pack.id,
      );
    }

    final existing = _pendingBuys[pack.id];
    if (existing != null && !existing.isCompleted) {
      return existing.future;
    }

    final completer = Completer<IapPurchaseOutcome>();
    _pendingBuys[pack.id] = completer;

    final param = PurchaseParam(productDetails: product);
    try {
      final started = await _iap.buyConsumable(
        purchaseParam: param,
      );
      if (!started) {
        _completePending(
          pack.id,
          const IapPurchaseOutcome(status: IapPurchaseStatus.failed),
        );
      }
    } catch (e, st) {
      debugPrint('IapService.buyConsumable: $e\n$st');
      _completePending(
        pack.id,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: pack.id,
          message: e.toString(),
        ),
      );
    }

    return completer.future.timeout(
      _purchaseWaitTimeout,
      onTimeout: () {
        final outcome = IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: pack.id,
          message: 'timeout',
        );
        _completePending(pack.id, outcome);
        return outcome;
      },
    );
  }

  /// 선생님 월간 구독 구매 (Android/iOS: buyNonConsumable).
  Future<IapPurchaseOutcome> buyTeacherSubscription() async {
    if (!FamilyAccessPolicy.commerceAndAdsAllowed) return const IapPurchaseOutcome(status: IapPurchaseStatus.storeUnavailable);
    if (!_initialized) await initialize();

    if (!_available) {
      return const IapPurchaseOutcome(
        status: IapPurchaseStatus.storeUnavailable,
      );
    }

    const productId = IapConfig.teacherMonthlyProductId;
    var product = _products[productId];
    if (product == null) {
      await queryProducts();
      product = _products[productId];
    }
    if (product == null) {
      return const IapPurchaseOutcome(
        status: IapPurchaseStatus.productNotFound,
        productId: productId,
      );
    }

    final existing = _pendingBuys[productId];
    if (existing != null && !existing.isCompleted) {
      return existing.future;
    }

    final completer = Completer<IapPurchaseOutcome>();
    _pendingBuys[productId] = completer;

    final param = PurchaseParam(productDetails: product);
    try {
      // 구독·비소모성: buyNonConsumable (Play Billing 구독 포함)
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _completePending(
          productId,
          const IapPurchaseOutcome(status: IapPurchaseStatus.failed),
        );
      }
    } catch (e, st) {
      debugPrint('IapService.buyNonConsumable(teacher): $e\n$st');
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: productId,
          message: e.toString(),
        ),
      );
    }

    return completer.future.timeout(
      _purchaseWaitTimeout,
      onTimeout: () {
        final outcome = IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: productId,
          message: 'timeout',
        );
        _completePending(productId, outcome);
        return outcome;
      },
    );
  }

  /// 학생 좌석 +10 팩 구매 (구독, buyNonConsumable). 선생님당 최대 1개.
  Future<IapPurchaseOutcome> buyTeacherSeatPack() async {
    if (!FamilyAccessPolicy.commerceAndAdsAllowed) return const IapPurchaseOutcome(status: IapPurchaseStatus.storeUnavailable);
    if (!_initialized) await initialize();

    if (!TeacherEntitlement.canBuySeatPack(_prefs)) {
      return const IapPurchaseOutcome(
        status: IapPurchaseStatus.failed,
        productId: IapConfig.teacherSeats10ProductId,
        message: '좌석 팩은 1개까지 구매할 수 있습니다. '
            '(학생 최대 ${IapConfig.teacherMaxSeatCount}명)',
      );
    }

    if (!_available) {
      return const IapPurchaseOutcome(
        status: IapPurchaseStatus.storeUnavailable,
      );
    }

    const productId = IapConfig.teacherSeats10ProductId;
    var product = _products[productId];
    if (product == null) {
      await queryProducts();
      product = _products[productId];
    }
    if (product == null) {
      return const IapPurchaseOutcome(
        status: IapPurchaseStatus.productNotFound,
        productId: productId,
      );
    }

    final existing = _pendingBuys[productId];
    if (existing != null && !existing.isCompleted) {
      return existing.future;
    }

    final completer = Completer<IapPurchaseOutcome>();
    _pendingBuys[productId] = completer;

    final param = PurchaseParam(productDetails: product);
    try {
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _completePending(
          productId,
          const IapPurchaseOutcome(status: IapPurchaseStatus.failed),
        );
      }
    } catch (e, st) {
      debugPrint('IapService.buyNonConsumable(seats): $e\n$st');
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: productId,
          message: e.toString(),
        ),
      );
    }

    return completer.future.timeout(
      _purchaseWaitTimeout,
      onTimeout: () {
        final outcome = IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: productId,
          message: 'timeout',
        );
        _completePending(productId, outcome);
        return outcome;
      },
    );
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      await _handlePurchase(purchase);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    final productId = purchase.productID;
    debugPrint(
      'IapService purchase: $productId status=${purchase.status} '
      'id=${purchase.purchaseID}',
    );

    switch (purchase.status) {
      case PurchaseStatus.pending:
        return;

      case PurchaseStatus.canceled:
        if (IapConfig.isTeacherSubscriptionProduct(productId)) {
          // 구독 취소 시그널 — 로컬 store entitlement 해제 (best-effort)
          await TeacherEntitlement.setStoreEntitlement(_prefs, active: false);
          onTeacherEntitlementChanged?.call();
        }
        _completePending(
          productId,
          IapPurchaseOutcome(
            status: IapPurchaseStatus.canceled,
            productId: productId,
          ),
        );
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        return;

      case PurchaseStatus.error:
        _completePending(
          productId,
          IapPurchaseOutcome(
            status: IapPurchaseStatus.failed,
            productId: productId,
            message: purchase.error?.message,
          ),
        );
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        return;

      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        if (IapConfig.isTeacherSubscriptionProduct(productId)) {
          await _handleTeacherSubscriptionPurchase(purchase);
          return;
        }
        if (IapConfig.isTeacherSeatPackProduct(productId)) {
          await _handleTeacherSeatPackPurchase(purchase);
          return;
        }

        final purchaseKey =
            purchase.purchaseID ?? '${productId}_${purchase.transactionDate}';
        if (_processedPurchaseIds.contains(purchaseKey)) {
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          return;
        }

        final pack = ShopCatalog.packById(productId);
        final stars = pack?.starAmount ?? 0;
        if (stars <= 0) {
          debugPrint('IapService: unknown product $productId — skip grant');
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          _completePending(
            productId,
            IapPurchaseOutcome(
              status: IapPurchaseStatus.failed,
              productId: productId,
              message: 'unknown product',
            ),
          );
          return;
        }

        try {
          final token = purchase.verificationData.serverVerificationData.trim();
          if (token.isEmpty) return;
          final vault = GuestIapVault(_prefs);
          if (vault.isTokenProcessed(token) || vault.hasRecord(token)) {
            if (purchase.pendingCompletePurchase) {
              await _iap.completePurchase(purchase);
            }
            _processedPurchaseIds.add(purchaseKey);
            _completePending(
              productId,
              IapPurchaseOutcome(
                status: IapPurchaseStatus.success,
                productId: productId,
                starsGranted: 0,
              ),
            );
            return;
          }
          final signedIn = FirebaseBootstrap.isReady &&
              FirebaseAuth.instance.currentUser != null;
          if (!signedIn) {
            final recorded = await vault.recordGuestGrant(
              GuestIapRecord(
                productId: productId,
                purchaseToken: token,
                stars: stars,
                orderId: purchase.purchaseID,
              ),
            );
            if (recorded) {
              await _deliverStars(null, stars);
            }
            _processedPurchaseIds.add(purchaseKey);
            if (purchase.pendingCompletePurchase) {
              await _iap.completePurchase(purchase);
            }
            _completePending(
              productId,
              IapPurchaseOutcome(
                status: IapPurchaseStatus.success,
                productId: productId,
                starsGranted: recorded ? stars : 0,
              ),
            );
            return;
          }
          final serverBalance = await _recorder.grantStarsForPurchase(
            productId: productId,
            purchaseToken: token,
            orderId: purchase.purchaseID,
          );
          await _deliverStars(serverBalance, stars);
          await vault.markTokenProcessed(token);
          _processedPurchaseIds.add(purchaseKey);
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          _completePending(
            productId,
            IapPurchaseOutcome(
              status: IapPurchaseStatus.success,
              productId: productId,
              starsGranted: stars,
            ),
          );
        } catch (e, st) {
          debugPrint('IapService deliver failed: $e\n$st');
          _completePending(
            productId,
            IapPurchaseOutcome(
              status: IapPurchaseStatus.failed,
              productId: productId,
              message: e.toString(),
            ),
          );
        }
    }
  }

  Future<void> _handleTeacherSubscriptionPurchase(
    PurchaseDetails purchase,
  ) async {
    final productId = purchase.productID;
    if (_restoring) {
      _sawTeacherSubDuringRestore = true;
    }

    final purchaseKey =
        purchase.purchaseID ?? '${productId}_${purchase.transactionDate}';
    final already = _processedPurchaseIds.contains(purchaseKey);

    try {
      await TeacherEntitlement.setStoreEntitlement(
        _prefs,
        active: true,
        productId: productId,
      );
      onTeacherEntitlementChanged?.call();
      if (!already) {
        _processedPurchaseIds.add(purchaseKey);
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
      await _rememberPurchase(purchase);
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.success,
          productId: productId,
        ),
      );
      debugPrint('IapService: teacher subscription active ($productId)');
    } catch (e, st) {
      debugPrint('IapService teacher entitlement failed: $e\n$st');
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: productId,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _handleTeacherSeatPackPurchase(
    PurchaseDetails purchase,
  ) async {
    final productId = purchase.productID;
    if (_restoring) {
      _sawSeatPackDuringRestore = true;
    }

    final purchaseKey =
        purchase.purchaseID ?? '${productId}_${purchase.transactionDate}';
    final already = _processedPurchaseIds.contains(purchaseKey);

    try {
      if (purchase.status == PurchaseStatus.restored || _restoring) {
        // restore: 최소 1팩 보장 (로컬 누적이 더 크면 유지)
        await TeacherEntitlement.ensureAtLeastOneSeatPack(_prefs);
      } else if (!already) {
        await TeacherEntitlement.incrementSeatPacks(_prefs);
      }
      onTeacherEntitlementChanged?.call();
      if (!already) {
        _processedPurchaseIds.add(purchaseKey);
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
      await _rememberPurchase(purchase);
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.success,
          productId: productId,
        ),
      );
      debugPrint(
        'IapService: teacher seat pack ok ($productId) '
        'packs=${TeacherEntitlement.extraSeatPacks(_prefs)}',
      );
    } catch (e, st) {
      debugPrint('IapService seat pack entitlement failed: $e\n$st');
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.failed,
          productId: productId,
          message: e.toString(),
        ),
      );
    }
  }


  Future<void> _deliverStars(int? serverBalance, int starsGranted) async {
    final deliver = onServerStarsBalance;
    if (deliver != null) {
      await deliver(serverBalance, starsGranted);
      return;
    }
    final repo = GamificationRepository(_prefs);
    if (serverBalance == null) {
      await repo.addPurchasedStars(starsGranted);
    } else {
      await repo.applyServerBalances(red: serverBalance);
    }
  }
  void _completePending(String productId, IapPurchaseOutcome outcome) {
    final c = _pendingBuys.remove(productId);
    if (c != null && !c.isCompleted) {
      c.complete(outcome);
    }
  }

  /// 결제 화면을 닫고 앱 화면을 이탈한 경우, UI 대기 Future만 정리한다.
  /// 스토어에서 늦게 도착하는 구매 이벤트 자체는 계속 처리한다.
  void abandonPendingPurchaseRequests() {
    final productIds = _pendingBuys.keys.toList();
    for (final productId in productIds) {
      _completePending(
        productId,
        IapPurchaseOutcome(
          status: IapPurchaseStatus.canceled,
          productId: productId,
          message: 'purchase screen closed',
        ),
      );
    }
  }

  Future<void> _rememberPurchase(PurchaseDetails purchase) async {
    final token = purchase.verificationData.serverVerificationData.trim();
    if (token.isEmpty) return;
    try {
      await _recorder.enqueueAndFlush(
        productId: purchase.productID,
        purchaseToken: token,
        orderId: purchase.purchaseID,
      );
    } catch (e, st) {
      debugPrint('IapService._rememberPurchase: $e\n$st');
    }
  }

  void _notify() {
    if (_closed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    _subscription?.cancel();
    _subscription = null;
    for (final c in _pendingBuys.values) {
      if (!c.isCompleted) {
        c.complete(
          const IapPurchaseOutcome(status: IapPurchaseStatus.canceled),
        );
      }
    }
    _pendingBuys.clear();
    super.dispose();
  }
}

enum IapPurchaseStatus {
  success,
  canceled,
  failed,
  storeUnavailable,
  productNotFound,
}

class IapPurchaseOutcome {
  const IapPurchaseOutcome({
    required this.status,
    this.productId,
    this.starsGranted = 0,
    this.message,
  });

  final IapPurchaseStatus status;
  final String? productId;
  final int starsGranted;
  final String? message;

  bool get success => status == IapPurchaseStatus.success;
}
