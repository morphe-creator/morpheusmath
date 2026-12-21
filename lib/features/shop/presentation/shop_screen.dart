import 'dart:async';
import 'dart:math' as math;

import 'package:morpheusmath/core/services/network_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/iap_service.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/shop/data/kiosk_clerk_lines.dart';
import 'package:morpheusmath/features/shop/data/shop_ad_orb_quota.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';
import 'package:morpheusmath/features/settings/presentation/teacher_subscription_section.dart';
import 'package:morpheusmath/features/shop/presentation/widgets/shop_display_panel.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 학교 매점 — 하나 대화 + 탭 진열(별 충전 / 별 교환 / 구독).
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  bool _busy = false;
  String? _busyMessage;
  KioskClerkMood _clerkMood = KioskClerkMood.idle;
  String _clerkLine = '';
  Timer? _idleTimer;
  // dispose() 에서는 ref 를 쓸 수 없어 미리 잡아 둔다.
  IapService? _iap;

  ShopShelfTab _tab = ShopShelfTab.charge;
  StarKind _exTarget = StarKind.blue;
  int _exAmount = 5;

  static const _cream = Color(0xFFFFF8E8);
  static const _ink = Color(0xFF4B271B);
  static const _teal = Color(0xFF2A9D8F);

  @override
  void initState() {
    super.initState();
    // 이전 화면에서 결제창을 닫고 뒤로 나온 뒤 남은 UI 대기를 제거한다.
    final iap = ref.read(iapServiceProvider);
    _iap = iap;
    iap.abandonPendingPurchaseRequests();
    final g0 = ref.read(gamificationRepositoryProvider);
    if (g0.blueStars == 0 && g0.redStars == 0) {
      _clerkMood = KioskClerkMood.lowStars;
    }
    _clerkLine = KioskClerk.pick(_clerkMood);
    _syncIdleTimer();
    Future.microtask(() async {
      await ref.read(shopServiceProvider).ensureIapReady();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _iap?.abandonPendingPurchaseRequests();
    super.dispose();
  }

  void _syncIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer.periodic(const Duration(seconds: 14), (_) {
      if (!mounted) return;
      setState(() {
        _clerkLine = KioskClerk.pick(_clerkMood, previous: _clerkLine);
      });
    });
  }

  void _setClerk(KioskClerkMood mood) {
    _clerkMood = mood;
    _clerkLine = KioskClerk.pick(mood, previous: _clerkLine);
    _syncIdleTimer();
  }

  void _onTabChanged(ShopShelfTab tab) {
    setState(() {
      _tab = tab;
      _clerkLine = switch (tab) {
        ShopShelfTab.charge => '만능 팩이랑 광고가 이쪽이야. 필요한 만큼 골라 봐.',
        ShopShelfTab.exchange =>
          '만능 1개면 하늘 ${StarEconomy.redToBlueRate}개야. 몇 개 바꿀까?',
        ShopShelfTab.subscription => '선생님 월정액이야. 숙제·학생 관리가 열려.',
      };
    });
  }

  Future<void> _refreshGamification() async {
    ref.invalidate(gamificationRepositoryProvider);
    ref.invalidate(shopServiceProvider);
    if (mounted) setState(() {});
  }

  Future<void> _purchase(StarPack pack) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final shop = ref.read(shopServiceProvider);
    await shop.ensureIapReady();
    if (!mounted) return;
    final storePrice = shop.storePriceFor(pack) ?? pack.formattedPrice;

    final loggedOut = ref.read(googleAccountProvider) == null;
    const guestWarning = '앱을 삭제하면 이 별은 되찾기 어려워요(스토어 복원 불가).';
    final confirmBody = loggedOut
        ? '${l10n.shopPurchaseConfirmBody(pack.starAmount, storePrice)}\n\n$guestWarning'
        : l10n.shopPurchaseConfirmBody(pack.starAmount, storePrice);
    final confirmed = await showCosmicAlert<bool>(
      context: context,
      title: l10n.shopPurchaseConfirmTitle,
      message: confirmBody,
      barrierDismissible: false,
      actions: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          style: CosmicDialogShell.cancelButtonStyle,
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: CosmicDialogShell.primaryButtonStyle(const Color(0xFF7DD3FC)),
          child: Text(l10n.confirm),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    if (!await NetworkCheck.ensureOnlineOrNotify(
      context,
      message: NetworkCheck.purchaseMessage,
    )) {
      return;
    }
    if (!mounted) return;

    setState(() {
      _busy = true;
      _busyMessage = l10n.shopIapProcessing;
    });
    ShopPurchaseResult result;
    try {
      result = await shop.purchaseStarPack(pack);
    } catch (e, st) {
      debugPrint('ShopScreen._purchase failed: $e\n$st');
      result = const ShopPurchaseResult(
        success: false,
        failure: ShopPurchaseFailure.failed,
        source: ShopPurchaseSource.iap,
      );
    }
    try {
      await _refreshGamification();
    } catch (e, st) {
      debugPrint('ShopScreen._refreshGamification failed: $e\n$st');
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
      if (result.success) {
        _setClerk(KioskClerkMood.afterPurchase);
      }
    });

    final messenger = ScaffoldMessenger.of(context);
    if (result.success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.shopPurchaseSuccess(result.starsGranted, result.newBalance),
          ),
          backgroundColor: Colors.green.shade700,
        ),
      );
      return;
    }
    final err = switch (result.failure) {
      ShopPurchaseFailure.canceled => l10n.shopIapCanceled,
      ShopPurchaseFailure.storeUnavailable => l10n.shopIapUnavailable,
      ShopPurchaseFailure.productNotFound => l10n.shopIapProductNotFound,
      ShopPurchaseFailure.testDisabled => l10n.shopTestChargeDisabled,
      ShopPurchaseFailure.failed || null => l10n.shopIapFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(err)));
  }

  Future<void> _confirmThenExchange(StarKind target, int redAmount) async {
    if (_busy || redAmount <= 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '교환 확인',
        accentColor: target.color,
        maxWidth: 400,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: CosmicDialogShell.cancelButtonStyle,
            child: const Text('아니오'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: CosmicDialogShell.primaryButtonStyle(target.color),
            child: const Text('확인'),
          ),
        ],
        child: Text(
          StarEconomy.exchangeConfirmBody(target, redAmount),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    await _exchange(target, redAmount);
  }

  Future<void> _exchange(StarKind target, int redAmount) async {
    if (_busy || redAmount <= 0) return;
    final shop = ref.read(shopServiceProvider);
    // 노랑 교환은 서버 확인 뒤에 생긴다. 오프라인이면 Wi‑Fi 안내.
    if (target == StarKind.yellow &&
        !await NetworkCheck.ensureOnlineOrNotify(context)) {
      return;
    }
    final ok = target == StarKind.blue
        ? await shop.exchangeToBlue(redAmount)
        : await shop.exchangeToYellow(redAmount);
    if (ok && target == StarKind.yellow) {
      await ref.read(cloudSyncServiceProvider).flushPendingStarSpends();
    }
    await _refreshGamification();
    if (!mounted) return;
    if (ok) await NetworkCheck.noticeQueuedIfOffline(context);
    if (!mounted) return;
    final got = StarEconomy.redExchangeYield(target, redAmount);
    if (ok) {
      setState(() {
        _setClerk(KioskClerkMood.afterExchange);
      });
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? '만능 $redAmount개 → ${target.labelKo} $got개' : '만능 별이 부족합니다',
        ),
        backgroundColor: ok ? Colors.green.shade700 : Colors.red.shade700,
      ),
    );
  }

  Future<void> _testGrant(int amount) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _busyMessage = l10n.shopTestChargeLoading;
    });
    final result = await ref.read(shopServiceProvider).grantTestStars(amount);
    await _refreshGamification();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
      if (result.success) {
        _setClerk(KioskClerkMood.afterPurchase);
      }
    });
    final messenger = ScaffoldMessenger.of(context);
    if (result.success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.shopTestChargeSuccess(result.starsGranted, result.newBalance),
          ),
          backgroundColor: Colors.orange.shade800,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.shopTestChargeDisabled)),
      );
    }
  }

  Future<void> _signInGoogle() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _busyMessage = l10n.googleSignInLoading;
    });
    final result = await ref.read(shopServiceProvider).signInWithGoogle();
    if (result.success) {
      // 직접 로그인한 기기이므로 이 설치를 계정의 활성 기기로 선점한다.
      try {
        await ref.read(cloudSyncServiceProvider).onSignedIn(claimDevice: true);
      } catch (e, st) {
        debugPrint('ShopScreen.signIn onSignedIn: $e\n$st');
      }
    }
    await _refreshGamification();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
    });
    if (result.success) {
      // 계정 진도를 불러온 뒤, 구독 안내·기기 구매 별 이전만 띄운다.
      await resolveProgressOwnerConflictIfNeeded(context, ref);
      if (!mounted) return;
      await _refreshGamification();
      if (!mounted) return;
    }
    final messenger = ScaffoldMessenger.of(context);
    if (result.success) {
      final name = result.account?.displayName ?? result.account?.email ?? '';
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.googleSignInSuccess(name)),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } else if (!result.canceled) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.googleSignInFailed)));
    }
  }

  /// 한 번에 이어서 볼 광고 편수 선택지.
  static const _adChoices = [1, 3, 5, 10];

  /// 리워드 광고 연속 시청: 편수를 고른 뒤 시작 → 한 편을 끝까지 보면 서버 확인을 거쳐
  /// 바로 지급하고, 다음 광고는 안내 창에서 [이어서 보기]를 눌렀을 때만 불러와 재생한다
  /// (AdMob이 자동 연속 재생을 막는 경우가 있어서). 그만 보거나 광고를 닫아도
  /// 이미 받은 별은 그대로 둔다(불이익 없음). 서버 기준 하루 50회까지만 보상한다.
  Future<void> _watchAd() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final shop = ref.read(shopServiceProvider);
    if (!await NetworkCheck.ensureOnlineOrNotify(context)) return;
    if (!mounted) return;
    final count = await _pickAdCount();
    if (count == null || !mounted) return;

    var watched = 0;
    var earned = 0;
    var stoppedByUser = false;
    AdRewardFailure? stopReason;
    for (var i = 0; i < count; i++) {
      setState(() {
        _busy = true;
        _busyMessage = '광고 ${i + 1}/$count 불러오는 중…';
      });
      final result = await shop.watchRewardedAd();
      await _refreshGamification();
      if (!mounted) return;
      if (!result.success) {
        stopReason = result.reason;
        break;
      }
      watched++;
      earned += result.starsGranted;
      final left = result.remaining;
      if (left != null && left <= 0) {
        // 오늘 보상받을 수 있는 광고를 모두 봤다. 더 보면 보상 없이 광고만 보게 되므로 멈춘다.
        stopReason = AdRewardFailure.dailyLimitReached;
        break;
      }
      if (i + 1 < count) {
        // 다음 광고는 사용자가 누를 때만 시작한다. (다음 광고 미리 불러오기는 광고 서비스가
        // 한 편이 끝나는 즉시 시작하므로 이 창이 열려 있는 동안 준비된다.)
        setState(() {
          _busy = false;
          _busyMessage = null;
        });
        final goOn = await _askContinueAd(
          done: watched,
          total: count,
          perAd: result.starsGranted,
          earned: earned,
        );
        if (!mounted) return;
        if (goOn != true) {
          stoppedByUser = true;
          break;
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
      if (watched > 0) {
        _setClerk(KioskClerkMood.afterAd);
      }
    });
    // 그만 보기: 직전 안내 창에서 이미 받은 별을 알려 줬으므로 요약 창은 생략한다.
    if (stoppedByUser) return;
    if (watched == 0) {
      final msg = switch (stopReason) {
        AdRewardFailure.dailyLimitReached => _adDailyLimitMessage,
        AdRewardFailure.dismissedWithoutReward => l10n.shopAdDismissed,
        AdRewardFailure.adFailed => l10n.shopAdLoadFailed,
        AdRewardFailure.notSupported => l10n.shopAdNotSupported,
        null => l10n.shopAdLoadFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    await _showAdSummary(
      watched: watched,
      requested: count,
      earned: earned,
      reason: stopReason,
    );
  }

  static const _adDailyLimitMessage = '오늘 볼 수 있는 광고를 모두 봤어요.';
  static const _adAccent = Color(0xFFFBBF24);
  static const _adChipBg = Color(0xFF141B34);
  static const _adRowText = Color(0xFFE2E8F0);
  static const _adSubText = Color(0xFFCBD5E1);

  /// 한 편이 끝날 때마다 띄우는 안내. true=이어서 보기, 그 밖(그만 보기·뒤로가기)은 멈춤.
  Future<bool?> _askContinueAd({
    required int done,
    required int total,
    required int perAd,
    required int earned,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CosmicDialogShell(
        title: '광고 $done/$total편 완료!',
        accentColor: _adAccent,
        maxWidth: 360,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: _adRowText,
              side: const BorderSide(color: _adSubText, width: 0.8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('그만 보기'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: CosmicDialogShell.primaryButtonStyle(_adAccent),
            child: const Text(
              '이어서 보기',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '만능별 +$perAd개가 지급됐어요.',
              style: const TextStyle(
                color: _adAccent,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '지금까지 받은 만능별 $earned개',
              style: const TextStyle(color: _adRowText, height: 1.45),
            ),
            const SizedBox(height: 10),
            const Text(
              '다음 광고를 이어서 볼 수 있어요.\n'
              '그만 봐도 받은 별은 그대로예요.',
              style: TextStyle(color: _adSubText, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  /// 시작 전 고지: '광고 N편 보고 만능별 M개'. 시작 버튼을 눌러야만 재생한다.
  Future<int?> _pickAdCount() {
    var selected = _adChoices.first;
    return showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => CosmicDialogShell(
          title: '광고 보고 만능별 받기',
          accentColor: _adAccent,
          maxWidth: 380,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: CosmicDialogShell.cancelButtonStyle,
              child: const Text('닫기'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected),
              child: const Text('시작'),
            ),
          ],
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '몇 편 이어서 볼까요?',
                  style: TextStyle(
                    color: _adRowText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final n in _adChoices)
                      ChoiceChip(
                        label: Text('$n편'),
                        selected: selected == n,
                        onSelected: (_) => setLocal(() => selected = n),
                        selectedColor: _adAccent,
                        backgroundColor: _adChipBg,
                        side: const BorderSide(color: _adSubText, width: 0.6),
                        labelStyle: TextStyle(
                          color: selected == n ? _adChipBg : _adRowText,
                          fontWeight: FontWeight.w700,
                        ),
                        showCheckmark: false,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '광고 $selected편 보고 만능별 '
                  '${selected * ShopCatalog.adRewardStars}개',
                  style: const TextStyle(
                    color: _adAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '광고를 끝까지 보면 한 편마다 만능별 '
                  '${ShopCatalog.adRewardStars}개를 바로 받아요.\n'
                  '한 편이 끝나면 이어서 볼지 물어봐요.\n'
                  '광고를 닫거나 그만 보면 거기서 멈추고, 받은 별은 그대로예요.',
                  style: const TextStyle(color: _adSubText, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAdSummary({
    required int watched,
    required int requested,
    required int earned,
    AdRewardFailure? reason,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final note = switch (reason) {
      null => watched >= requested ? '모두 봤어요.' : '',
      AdRewardFailure.dismissedWithoutReward => '중간에 멈췄어요. 받은 별은 그대로예요.',
      AdRewardFailure.adFailed => '다음 광고가 없어요. 받은 별은 그대로예요.',
      AdRewardFailure.dailyLimitReached => _adDailyLimitMessage,
      AdRewardFailure.notSupported => l10n.shopAdNotSupported,
    };
    return showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '만능별 +$earned개',
        accentColor: _adAccent,
        maxWidth: 360,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
        child: Text(
          '광고 $watched편을 봤어요.'
          '${note.isEmpty ? '' : '\n$note'}',
          style: const TextStyle(color: _adRowText, height: 1.45),
        ),
      ),
    );
  }

  Future<void> _watchOrbAd() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final wallet = ref.read(horongOrbControllerProvider);
    if (ShopAdOrbQuota.isExhausted(wallet)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(ShopAdOrbQuota.exhaustedMessage)),
      );
      return;
    }
    if (!await NetworkCheck.ensureOnlineOrNotify(context)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _busyMessage = '광고 불러오는 중…';
    });
    final result = await ref.read(shopServiceProvider).watchRewardedAdForOrb(
      wallet: wallet,
      grant: ref.read(horongOrbControllerProvider.notifier).earn,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
      if (result.success) {
        _setClerk(KioskClerkMood.afterOrbAd);
      }
    });
    if (!result.success) {
      final msg = switch (result.reason) {
        AdRewardFailure.dailyLimitReached => ShopAdOrbQuota.exhaustedMessage,
        AdRewardFailure.dismissedWithoutReward => l10n.shopAdDismissed,
        AdRewardFailure.adFailed => l10n.shopAdLoadFailed,
        AdRewardFailure.notSupported => l10n.shopAdNotSupported,
        null => l10n.shopAdLoadFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    final left = result.remaining;
    final note = left > 0
        ? '오늘 $left/${ShopAdOrbQuota.dailyLimit} 남음'
        : ShopAdOrbQuota.exhaustedMessage;
    await showDialog<void>(
      context: context,
      builder: (ctx) => CosmicDialogShell(
        title: '호롱의 구슬 +${result.orbsGranted}개',
        accentColor: _adAccent,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: CosmicDialogShell.primaryButtonStyle(_adAccent),
            child: const Text('확인'),
          ),
        ],
        child: Text(
          '광고를 보고 호롱의 구슬 ${result.orbsGranted}개를 받았어요.\n$note',
          style: const TextStyle(color: _adRowText, height: 1.45),
        ),
      ),
    );
  }

  bool _isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  List<ShopPackOffer> _packOffers(ShopService shop) {
    return [
      for (final p in ShopCatalog.starPacks)
        ShopPackOffer(
          pack: p,
          priceLabel: shop.storePriceFor(p) ?? p.formattedPrice,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(googleAccountProvider);
    final shop = ref.watch(shopServiceProvider);
    final g = ref.watch(gamificationRepositoryProvider);
    final orbWallet = ref.watch(horongOrbControllerProvider);
    final landscape = _isLandscape(context);
    final account = shop.googleAccount;
    final adSubtitle = '한 편당 만능 ${ShopCatalog.adRewardStars}개';
    final orbAdSubtitle = ShopAdOrbQuota.subtitle(orbWallet);
    final orbAdEnabled = !ShopAdOrbQuota.isExhausted(orbWallet);
    final canExchange = _exAmount > 0 && g.redStars >= _exAmount;

    final panel = ShopDisplayPanel(
      tab: _tab,
      onTabChanged: _onTabChanged,
      redStars: g.redStars,
      blueStars: g.blueStars,
      yellowStars: g.yellowStars,
      packs: _packOffers(shop),
      onBuyPack: _purchase,
      onWatchAd: _watchAd,
      adSubtitle: adSubtitle,
      onWatchOrbAd: _watchOrbAd,
      orbAdSubtitle: orbAdSubtitle,
      orbAdEnabled: orbAdEnabled,
      exchangeTarget: _exTarget,
      exchangeAmount: _exAmount,
      onExchangeTarget: (k) => setState(() => _exTarget = k),
      onExchangeAmount: (n) => setState(() => _exAmount = n < 1 ? 1 : n),
      onExchange: canExchange
          ? () => _confirmThenExchange(_exTarget, _exAmount)
          : null,
      subscription: TeacherSubscriptionSection(
        compact: false,
        onChanged: () {
          if (mounted) setState(() {});
        },
      ),
      testCharge: shop.showTestStarCharge
          ? ShopTestChargeRow(
              amounts: IapConfig.testChargeAmounts,
              onGrant: _testGrant,
            )
          : null,
      footer: account == null
          ? Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('shop-google-auth'),
                onPressed: _signInGoogle,
                child: Text(
                  'Google 연동',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            )
          : null,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF120B09),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B3358).withValues(alpha: 0.82),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('매점', style: TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.intro),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/image/intro/school_kiosk.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(0.55, 0),
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Color(0xFF120B09)),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF3B2117).withValues(alpha: 0.18),
                  const Color(0xFF120B09).withValues(alpha: 0.55),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(landscape ? 12 : 14),
              child: landscape
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 42, child: _buildConversation()),
                        SizedBox(width: scaledSpacing(context, 10)),
                        Expanded(flex: 58, child: panel),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(flex: 38, child: _buildConversation()),
                        const SizedBox(height: 8),
                        Expanded(flex: 62, child: panel),
                      ],
                    ),
            ),
          ),
          if (_busy)
            ColoredBox(
              color: Colors.black.withValues(alpha: 0.45),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.amber),
                    if (_busyMessage != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _busyMessage!,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildConversation() {
    return LayoutBuilder(
      builder: (context, box) {
        final clerkH = (box.maxHeight * 0.92).clamp(128.0, 340.0);
        final clerkW = clerkH * 0.46;
        final clerkTop = (box.maxHeight - clerkH).clamp(0.0, box.maxHeight);
        final headTop = clerkTop + clerkH * 0.06;
        final bubbleLeft = math.min(clerkW * 0.72, box.maxWidth * 0.32);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              bottom: 0,
              height: clerkH,
              width: clerkW,
              child: Image.asset(
                KioskClerk.sd,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned(
              left: bubbleLeft,
              right: 0,
              top: headTop,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(96.0, box.maxHeight * 0.52),
                ),
                child: _DialogueCard(
                  title: KioskClerk.name,
                  message: _clerkLine,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DialogueCard extends StatelessWidget {
  const _DialogueCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
            color: _ShopScreenState._cream.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _ShopScreenState._teal, width: 1.6),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ShopScreenState._ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF563326),
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 2,
          top: 18,
          child: Transform.rotate(
            angle: -math.pi / 4,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: _ShopScreenState._cream,
                border: Border(
                  top: BorderSide(color: _ShopScreenState._teal, width: 1.4),
                  left: BorderSide(color: _ShopScreenState._teal, width: 1.4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
