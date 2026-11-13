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
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/shop/data/kiosk_clerk_lines.dart';
import 'package:morpheusmath/features/shop/data/shop_catalog.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/presentation/progress_owner_dialog.dart';
import 'package:morpheusmath/features/settings/presentation/teacher_subscription_section.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 학교 매점 — 선반 진열 + 계산대 대화 (루미 상점과 같은 흐름).
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

enum _ShelfKind {
  pack,
  teacherSub,
  ad,
  exchangeBlue,
  exchangeYellow,
  testCharge,
}

class _ShelfItem {
  const _ShelfItem({
    required this.kind,
    required this.name,
    required this.trailing,
    this.pack,
  });

  final _ShelfKind kind;
  final String name;
  final String trailing;
  final StarPack? pack;
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  bool _busy = false;
  String? _busyMessage;
  KioskClerkMood _clerkMood = KioskClerkMood.idle;
  int? _selectedIndex;
  String _clerkLine = '';
  Timer? _idleTimer;
  // dispose() 에서는 ref 를 쓸 수 없어 미리 잡아 둔다.
  IapService? _iap;

  static const _wood = Color(0xFF1B100C);
  static const _woodRow = Color(0xFF3A241A);
  static const _woodSelected = Color(0xFF1F6F66);
  static const _cream = Color(0xFFFFF8E8);
  static const _ink = Color(0xFF4B271B);
  static const _gold = Color(0xFFFFE082);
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
    if (_selectedIndex != null) return;
    _idleTimer = Timer.periodic(const Duration(seconds: 14), (_) {
      if (!mounted || _selectedIndex != null) return;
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

  List<_ShelfItem> _shelf(ShopService shop, {required bool teacherUnlocked}) {
    final packs = ShopCatalog.starPacks
        .map(
          (p) => _ShelfItem(
            kind: _ShelfKind.pack,
            name: '만능 별 ${p.starAmount}',
            trailing: shop.storePriceFor(p) ?? p.formattedPrice,
            pack: p,
          ),
        )
        .toList();
    final teacherTrailing = teacherUnlocked ? '구독중' : '월정액';
    return [
      ...packs,
      _ShelfItem(
        kind: _ShelfKind.teacherSub,
        name: '선생님 구독',
        trailing: teacherTrailing,
      ),
      _ShelfItem(
        kind: _ShelfKind.ad,
        name: '광고로 만능 받기',
        trailing: '광고 보기',
      ),
      _ShelfItem(
        kind: _ShelfKind.exchangeBlue,
        name: '만능 → 하늘 별',
        trailing: '1→${StarEconomy.redToBlueRate}',
      ),
      _ShelfItem(
        kind: _ShelfKind.exchangeYellow,
        name: '만능 → 노랑 별',
        trailing: '1→${StarEconomy.redToYellowRate}',
      ),
      if (shop.showTestStarCharge)
        const _ShelfItem(
          kind: _ShelfKind.testCharge,
          name: '테스트 충전',
          trailing: '개발',
        ),
    ];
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
    const guestWarning =
        '앱을 삭제하면 이 별은 되찾기 어려워요(스토어 복원 불가).';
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
        _selectedIndex = null;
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
        _selectedIndex = null;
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
        _selectedIndex = null;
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

  Future<void> _signOutGoogle() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    await ref.read(shopServiceProvider).signOutGoogle();
    await _refreshGamification();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.googleSignOutSuccess)));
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
        _selectedIndex = null;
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
        child: Text(
          '광고 $watched편을 봤어요.'
          '${note.isEmpty ? '' : '\n$note'}',
          style: const TextStyle(color: _adRowText, height: 1.45),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _select(int index, List<_ShelfItem> items) {
    final item = items[index];
    setState(() {
      _selectedIndex = index;
      _idleTimer?.cancel();
      _clerkLine = switch (item.kind) {
        _ShelfKind.pack =>
          '만능 ${item.pack!.starAmount}개, ${item.trailing}. 살까?',
        _ShelfKind.teacherSub =>
          '선생님 월정액이야. 숙제·학생 관리 도구가 열리고, '
              '구독하면 기본 학생 10명을 연결할 수 있어. 더 필요하면 +10명 좌석 팩을 추가할 수 있어. '
              '이미 결제했다면 복원도 여기서 해 줘.',
        _ShelfKind.ad =>
          item.trailing == '한도'
              ? '오늘은 광고 한도가 끝났어.'
              : '광고 보면 만능 ${ShopCatalog.adRewardStars}개.',
        _ShelfKind.exchangeBlue =>
          '만능 1·5·10·100. ${StarEconomy.exchangeRatioShort(StarKind.blue, 1)}. 비율을 눌러 봐.',
        _ShelfKind.exchangeYellow =>
          '만능 1·5·10·100. ${StarEconomy.exchangeRatioShort(StarKind.yellow, 1)}. 비율을 눌러 봐.',
        _ShelfKind.testCharge => '결제 없이 만능만 넣어. 몇 개?',
      };
    });
  }

  Future<void> _confirmSelected(List<_ShelfItem> items) async {
    final i = _selectedIndex;
    if (i == null) return;
    final item = items[i];
    switch (item.kind) {
      case _ShelfKind.pack:
        await _purchase(item.pack!);
      case _ShelfKind.ad:
        await _watchAd();
      case _ShelfKind.teacherSub:
      case _ShelfKind.exchangeBlue:
      case _ShelfKind.exchangeYellow:
      case _ShelfKind.testCharge:
        break;
    }
  }

  bool _isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  @override
  Widget build(BuildContext context) {
    ref.watch(googleAccountProvider);
    final shop = ref.watch(shopServiceProvider);
    final g = ref.watch(gamificationRepositoryProvider);
    final teacherUnlocked = ref.watch(teacherToolsUnlockedProvider);
    final items = _shelf(shop, teacherUnlocked: teacherUnlocked);
    final selected = _selectedIndex == null || _selectedIndex! >= items.length
        ? null
        : items[_selectedIndex!];
    final landscape = _isLandscape(context);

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
                  ? _buildLandscape(items, selected, g, shop)
                  : _buildPortrait(items, selected, g, shop),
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

  Widget _buildPortrait(
    List<_ShelfItem> items,
    _ShelfItem? selected,
    GamificationRepository g,
    ShopService shop,
  ) {
    return Column(
      children: [
        Expanded(flex: 46, child: _buildConversation(selected, g)),
        const SizedBox(height: 8),
        Expanded(flex: 54, child: _buildProductPanel(items, g, shop)),
      ],
    );
  }

  Widget _buildLandscape(
    List<_ShelfItem> items,
    _ShelfItem? selected,
    GamificationRepository g,
    ShopService shop,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 56, child: _buildConversation(selected, g)),
        SizedBox(width: scaledSpacing(context, 10)),
        Expanded(flex: 44, child: _buildProductPanel(items, g, shop)),
      ],
    );
  }

  Widget _buildConversation(_ShelfItem? selected, GamificationRepository g) {
    final title = selected?.name ?? KioskClerk.name;
    final item = selected;
    final showYesNo =
        item != null &&
        (item.kind == _ShelfKind.pack ||
            (item.kind == _ShelfKind.ad && item.trailing != '한도'));
    final showExchange =
        item != null &&
        (item.kind == _ShelfKind.exchangeBlue ||
            item.kind == _ShelfKind.exchangeYellow);
    final showTest = item?.kind == _ShelfKind.testCharge;
    final showTeacherSub = item?.kind == _ShelfKind.teacherSub;

    Widget? extra;
    if (item != null && showExchange) {
      final target = item.kind == _ShelfKind.exchangeBlue
          ? StarKind.blue
          : StarKind.yellow;
      extra = _AmountRow(
        amounts: StarEconomy.exchangeRedAmounts,
        enabled: g.redStars,
        label: (n) => '만능 $n',
        sub: (n) =>
            '→${target.shortKo} ${StarEconomy.redExchangeYield(target, n)}',
        color: target.color,
        onTap: (n) => _confirmThenExchange(target, n),
      );
    } else if (showTest) {
      extra = _AmountRow(
        amounts: IapConfig.testChargeAmounts,
        enabled: 999999,
        label: (n) => '+$n',
        sub: (_) => '만능',
        color: Colors.orangeAccent,
        onTap: _testGrant,
      );
    } else if (showTeacherSub) {
      // 진열 대신 하나 대화쪽에 구독·좌석·복원 버튼
      extra = Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: BoxDecoration(
          color: const Color(0xFF243028).withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF2A9D8F).withValues(alpha: 0.55),
          ),
        ),
        child: TeacherSubscriptionSection(
          compact: true,
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
      );
    }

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
                  title: title,
                  message: _clerkLine,
                  leadingIcon: item == null ? null : _previewIcon(item),
                  actionLabel: showExchange ? '교환하기' : (showTest ? '충전' : null),
                  extra: extra,
                  showQuestion: showYesNo,
                  onNo: () => setState(() {
                    _selectedIndex = null;
                    _setClerk(KioskClerkMood.idle);
                  }),
                  onYes: () {
                    final shop = ref.read(shopServiceProvider);
                    final unlocked = ref.read(teacherToolsUnlockedProvider);
                    _confirmSelected(_shelf(shop, teacherUnlocked: unlocked));
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _previewIcon(_ShelfItem item) {
    final color = switch (item.kind) {
      _ShelfKind.pack => const Color(0xFFE11D48),
      _ShelfKind.teacherSub => const Color(0xFF2A9D8F),
      _ShelfKind.ad => const Color(0xFF7C4DFF),
      _ShelfKind.exchangeBlue => StarKind.blue.color,
      _ShelfKind.exchangeYellow => StarKind.yellow.color,
      _ShelfKind.testCharge => Colors.orangeAccent,
    };
    if (item.kind == _ShelfKind.pack) {
      return const RainbowStarIcon(size: 18);
    }
    return Icon(
      switch (item.kind) {
        _ShelfKind.ad => Icons.ondemand_video_rounded,
        _ShelfKind.teacherSub => Icons.school_outlined,
        _ShelfKind.exchangeBlue ||
        _ShelfKind.exchangeYellow => Icons.swap_horiz_rounded,
        _ShelfKind.testCharge => Icons.science_outlined,
        _ShelfKind.pack => Icons.star_rounded,
      },
      color: color,
      size: 20,
    );
  }

  Widget _buildProductPanel(
    List<_ShelfItem> items,
    GamificationRepository g,
    ShopService shop,
  ) {
    final account = shop.googleAccount;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _wood.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gold.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '진열',
                    style: TextStyle(
                      color: Color(0xFFFFE5B3),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                _WalletPills(
                  red: g.redStars,
                  blue: g.blueStars,
                  yellow: g.yellowStars,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 6),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 7),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = _selectedIndex == index;
                  return Material(
                    color: selected
                        ? _woodSelected.withValues(alpha: 0.94)
                        : _woodRow.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _select(index, items),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.chat_bubble_rounded
                                  : Icons.chevron_left_rounded,
                              size: 18,
                              color: _gold,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              item.trailing,
                              style: const TextStyle(
                                color: _gold,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: account == null ? _signInGoogle : _signOutGoogle,
                child: Text(
                  account == null
                      ? 'Google 연동'
                      : (account.displayName.isNotEmpty
                            ? account.displayName
                            : '연동 해제'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogueCard extends StatelessWidget {
  const _DialogueCard({
    required this.title,
    required this.message,
    required this.showQuestion,
    required this.onNo,
    required this.onYes,
    this.leadingIcon,
    this.actionLabel,
    this.extra,
  });

  final String title;
  final String message;
  final bool showQuestion;
  final VoidCallback onNo;
  final VoidCallback onYes;
  final Widget? leadingIcon;
  final String? actionLabel;
  final Widget? extra;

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
                if (extra != null || showQuestion) ...[
                  const SizedBox(height: 10),
                  if (extra != null &&
                      !showQuestion &&
                      actionLabel == null) ...[
                    if (leadingIcon != null) ...[
                      Row(children: [leadingIcon!]),
                      const SizedBox(height: 8),
                    ],
                    extra!,
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (leadingIcon != null) ...[
                          leadingIcon!,
                          const SizedBox(width: 6),
                        ],
                        if (actionLabel != null) ...[
                          Text(
                            actionLabel!,
                            style: const TextStyle(
                              color: _ShopScreenState._ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (extra != null)
                          Expanded(child: extra!)
                        else ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: onNo,
                              child: const Text('아니오'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: onYes,
                              style: FilledButton.styleFrom(
                                backgroundColor: _ShopScreenState._teal,
                              ),
                              child: const Text('예'),
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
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

class _WalletPills extends StatelessWidget {
  const _WalletPills({
    required this.red,
    required this.blue,
    required this.yellow,
  });

  final int red;
  final int blue;
  final int yellow;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _pill(RainbowStarIcon(size: 13), '$red', StarKind.red.color),
          const SizedBox(width: 5),
          _pill(
            Icon(Icons.star_rounded, size: 14, color: StarKind.blue.color),
            '$blue',
            StarKind.blue.color,
          ),
          const SizedBox(width: 5),
          _pill(
            Icon(Icons.star_rounded, size: 14, color: StarKind.yellow.color),
            '$yellow',
            StarKind.yellow.color,
          ),
        ],
      ),
    );
  }

  Widget _pill(Widget leading, String text, Color border) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF4A3218).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 3),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFFFFE2A3),
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.amounts,
    required this.enabled,
    required this.label,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  final List<int> amounts;
  final int enabled;
  final String Function(int) label;
  final String Function(int) sub;
  final Color color;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final n in amounts)
          Material(
            color: color.withValues(alpha: enabled >= n ? 0.18 : 0.06),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: enabled >= n ? () => onTap(n) : null,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: color.withValues(alpha: enabled >= n ? 0.65 : 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      label(n),
                      style: TextStyle(
                        color: enabled >= n
                            ? _ShopScreenState._ink
                            : Colors.black38,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                    Text(
                      sub(n),
                      style: TextStyle(
                        color: enabled >= n ? color : Colors.black26,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
