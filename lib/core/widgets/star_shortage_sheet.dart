import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/google_sign_in_flow.dart';
import 'package:morpheusmath/core/services/network_check.dart';
import 'package:morpheusmath/core/services/star_shortage_plan.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/shop/data/shop_service.dart';
import 'package:morpheusmath/features/shop/domain/star_pack.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 별이 모자랄 때 교환·구매·광고로 채우는 공통 팝업.
///
/// 해결되면 true. 취소하거나 매점으로 나가면 false.
/// [onResolved]는 잔액이 충분해진 뒤에만 호출한다(원래 동작 재실행용).
Future<bool> showStarShortageSheet({
  required BuildContext context,
  required WidgetRef ref,
  required StarKind kind,
  required int needed,
  Future<void> Function()? onResolved,
  bool showAdButton = true,
}) async {
  final resolved = await showCosmicDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StarShortageSheet(
      kind: kind,
      needed: needed,
      showAdButton: showAdButton,
    ),
  );
  if (resolved == true) {
    if (onResolved != null) {
      await onResolved();
    }
    return true;
  }
  return false;
}

class StarShortageSheet extends ConsumerStatefulWidget {
  const StarShortageSheet({
    super.key,
    required this.kind,
    required this.needed,
    this.showAdButton = true,
  });

  final StarKind kind;
  final int needed;
  final bool showAdButton;

  @override
  ConsumerState<StarShortageSheet> createState() => _StarShortageSheetState();
}

class _StarShortageSheetState extends ConsumerState<StarShortageSheet> {
  var _busy = false;
  String? _busyMessage;

  StarShortagePlan _plan() {
    final g = ref.read(gamificationRepositoryProvider);
    return planStarShortage(
      kind: widget.kind,
      needed: widget.needed,
      owned: g.starsOf(widget.kind),
      redOwned: g.redStars,
    );
  }

  bool get _signedIn => ref.read(googleAuthServiceProvider).isSignedIn;

  void _snack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refresh() async {
    ref.invalidate(gamificationRepositoryProvider);
    ref.invalidate(shopServiceProvider);
    if (mounted) setState(() {});
  }

  Future<bool> _signInFirst() async {
    if (_signedIn) return true;
    setState(() {
      _busy = true;
      _busyMessage = '구글 로그인 중…';
    });
    final result = await startAppGoogleSignIn(ref: ref, context: context);
    if (!mounted) return false;
    await _refresh();
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _busyMessage = null;
    });
    if (result.success) return true;
    if (!result.canceled) {
      _snack(result.errorMessage ?? '구글 로그인에 실패했어요.');
    }
    return false;
  }

  Future<void> _exchangeNow(StarShortagePlan plan) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _busyMessage = '별을 바꾸는 중…';
    });
    final ok = await _exchangeIfNeeded();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
    });
    if (!ok) {
      _snack('교환에 실패했어요. 다시 시도해 주세요.');
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<bool> _exchangeIfNeeded() async {
    final g = ref.read(gamificationRepositoryProvider);
    final plan = planStarShortage(
      kind: widget.kind,
      needed: widget.needed,
      owned: g.starsOf(widget.kind),
      redOwned: g.redStars,
    );
    if (plan.shortfall <= 0 || plan.kind == StarKind.red) return true;
    if (!plan.canExchangeNow) return false;
    if (plan.kind == StarKind.yellow &&
        !await NetworkCheck.ensureOnlineOrNotify(context)) {
      return false;
    }
    final shop = ref.read(shopServiceProvider);
    final ok = plan.kind == StarKind.yellow
        ? await shop.exchangeToYellow(plan.redNeeded)
        : await shop.exchangeToBlue(plan.redNeeded);
    if (ok && plan.kind == StarKind.yellow) {
      await ref.read(cloudSyncServiceProvider).flushPendingStarSpends();
    }
    await _refresh();
    if (!ok) return false;
    if (!mounted) return false;
    await NetworkCheck.noticeQueuedIfOffline(context);
    final latest = ref.read(gamificationRepositoryProvider);
    return latest.starsOf(widget.kind) >= widget.needed;
  }

  Future<void> _buyRecommended(StarShortagePlan plan) async {
    if (_busy) return;
    final pack = plan.recommendedPack;
    if (pack == null) return;
    if (!_signedIn) {
      // 결제는 로그인 뒤에, 그리고 사용자가 다시 눌렀을 때만 시작한다.
      await _signInFirst();
      return;
    }
    if (!context.mounted) return;
    final shop = ref.read(shopServiceProvider);
    await shop.ensureIapReady();
    if (!mounted) return;
    final price = shop.storePriceFor(pack) ?? pack.formattedPrice;
    final confirmed = await showCosmicAlert<bool>(
      context: context,
      title: '만능 별 구매',
      message: '만능 별 ${pack.starAmount}개를 $price에 살까요?',
      barrierDismissible: false,
      actions: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          style: CosmicDialogShell.cancelButtonStyle,
          child: const Text('취소'),
        ),
        FilledButton(
          key: const ValueKey('star-shortage-buy-confirm'),
          onPressed: () => Navigator.pop(ctx, true),
          style: CosmicDialogShell.primaryButtonStyle(const Color(0xFFA855F7)),
          child: const Text('구매하기'),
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
      _busyMessage = '결제하는 중…';
    });
    ShopPurchaseResult result;
    try {
      result = await shop.purchaseStarPack(pack);
    } catch (e, st) {
      debugPrint('StarShortageSheet.purchase failed: $e\n$st');
      result = const ShopPurchaseResult(
        success: false,
        failure: ShopPurchaseFailure.failed,
        source: ShopPurchaseSource.iap,
      );
    }
    await _refresh();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
    });
    if (!result.success) {
      if (result.failure != ShopPurchaseFailure.canceled) {
        _snack('결제에 실패했어요. 다시 시도해 주세요.');
      }
      return;
    }
    final enough = await _finishAfterRedGain();
    if (!mounted) return;
    if (enough) Navigator.of(context).pop(true);
  }

  Future<void> _watchAd() async {
    if (_busy) return;
    if (!_signedIn) {
      await _signInFirst();
      return;
    }
    if (!await NetworkCheck.ensureOnlineOrNotify(context)) return;
    if (!mounted) return;
    setState(() {
      _busy = true;
      _busyMessage = '광고를 불러오는 중…';
    });
    final result = await ref.read(shopServiceProvider).watchRewardedAd();
    await _refresh();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _busyMessage = null;
    });
    if (!result.success) {
      final msg = switch (result.reason) {
        AdRewardFailure.dailyLimitReached => '오늘 볼 수 있는 광고를 모두 봤어요.',
        AdRewardFailure.dismissedWithoutReward => '광고를 끝까지 봐야 별을 받을 수 있어요.',
        AdRewardFailure.notSupported => '이 기기에서는 광고 보상을 받을 수 없어요.',
        AdRewardFailure.adFailed || null => '광고를 불러오지 못했어요.',
      };
      _snack(msg);
      return;
    }
    _snack('만능 별 ${result.starsGranted}개를 받았어요.');
    final enough = await _finishAfterRedGain();
    if (!mounted) return;
    if (enough) Navigator.of(context).pop(true);
  }

  /// 만능이 늘어난 뒤, 필요하면 필요한 만큼만 자동 교환하고 잔액이 충분한지 본다.
  Future<bool> _finishAfterRedGain() async {
    final g = ref.read(gamificationRepositoryProvider);
    final plan = planStarShortage(
      kind: widget.kind,
      needed: widget.needed,
      owned: g.starsOf(widget.kind),
      redOwned: g.redStars,
    );
    if (plan.shortfall <= 0) return true;
    if (!plan.canExchangeNow) return false;
    return _exchangeIfNeeded();
  }

  void _openShop() {
    if (_busy) return;
    Navigator.of(context).pop(false);
    context.push(AppRoutes.shop);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(gamificationRepositoryProvider);
    ref.watch(googleAccountProvider);
    final plan = _plan();
    final signedIn = _signedIn;
    return CosmicDialogShell(
      title: '${widget.kind.labelKo}이 부족해요',
      accentColor: widget.kind.color,
      maxWidth: 460,
      actions: starShortageActions(
        plan: plan,
        signedIn: signedIn,
        busy: _busy,
        showAdButton: widget.showAdButton,
        onCancel: _busy ? null : () => Navigator.of(context).pop(false),
        onShop: _busy ? null : _openShop,
        onAd: _busy ? null : () => _watchAd(),
        onExchange: _busy ? null : () => _exchangeNow(plan),
        onBuy: _busy ? null : () => _buyRecommended(plan),
        onLogin: _busy ? null : () => _signInFirst(),
      ),
      child: StarShortageBody(
        plan: plan,
        signedIn: signedIn,
        busy: _busy,
        busyMessage: _busyMessage,
      ),
    );
  }
}

/// 필요·보유·부족과 안내 문구. 테스트에서 단독으로 띄울 수 있다.
class StarShortageBody extends StatelessWidget {
  const StarShortageBody({
    super.key,
    required this.plan,
    required this.signedIn,
    this.busy = false,
    this.busyMessage,
  });

  final StarShortagePlan plan;
  final bool signedIn;
  final bool busy;
  final String? busyMessage;

  @override
  Widget build(BuildContext context) {
    final kind = plan.kind;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${kind.labelKo} ${plan.needed}개가 필요해요.',
          style: CosmicDialogShell.bodyStyle,
        ),
        const SizedBox(height: 12),
        _BalanceTable(plan: plan),
        const SizedBox(height: 12),
        _HintText(plan: plan, signedIn: signedIn),
        if (busy) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  busyMessage ?? '잠시만 기다려 주세요…',
                  style: CosmicDialogShell.bodyStyle,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BalanceTable extends StatelessWidget {
  const _BalanceTable({required this.plan});

  final StarShortagePlan plan;

  @override
  Widget build(BuildContext context) {
    final kind = plan.kind;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kind.color.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          _row('필요', '${plan.needed}개', kind.color),
          _row('보유', '${plan.owned}개', Colors.white70),
          _row('부족', '${plan.shortfall}개', const Color(0xFFFB7185)),
          const Divider(height: 16, color: Colors.white12),
          Row(
            children: [
              const RainbowStarIcon(size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  '만능 별 보유',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              Text(
                '${plan.redOwned}개',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText({required this.plan, required this.signedIn});

  final StarShortagePlan plan;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final text = () {
      if (plan.shortfall <= 0) {
        return '이제 별이 충분해요.';
      }
      if (plan.canExchangeNow) {
        return '만능 ${plan.redNeeded}개를 ${plan.kind.shortKo} ${plan.exchangeYield}개로 바꿔서 바로 쓸 수 있어요.';
      }
      if (!signedIn && plan.needsPurchase) {
        return '별을 사거나 광고로 받으려면 먼저 구글 로그인이 필요해요.';
      }
      if (plan.needsPurchase) {
        final pack = plan.recommendedPack!;
        return '만능 별이 ${plan.redStillShort}개 더 필요해요. '
            '만능 별 ${pack.starAmount}개(${pack.formattedPrice})로 채울 수 있어요.';
      }
      return '매점에서 별을 충전하거나 바꿔 주세요.';
    }();
    return Text(text, style: CosmicDialogShell.bodyStyle);
  }
}

/// 팝업 하단 버튼. 항상 가로 한 행이다.
List<Widget> starShortageActions({
  required StarShortagePlan plan,
  required bool signedIn,
  required bool busy,
  bool showAdButton = true,
  VoidCallback? onCancel,
  VoidCallback? onShop,
  VoidCallback? onAd,
  VoidCallback? onExchange,
  VoidCallback? onBuy,
  VoidCallback? onLogin,
}) {
  final kindColor = plan.kind.color;
  final needLogin = !signedIn && plan.needsPurchase;
  final showAd = showAdButton && !plan.canExchangeNow && plan.shortfall > 0;
  final showBuy = signedIn && plan.needsPurchase;
  final showExchange = plan.canExchangeNow;

  ButtonStyle compact(ButtonStyle base) => base.copyWith(
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      );

  Widget btn({
    required Key key,
    required String label,
    required VoidCallback? onPressed,
    required bool primary,
    Color? color,
  }) {
    final child = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (primary) {
      return Flexible(
        flex: 2,
        child: FilledButton(
          key: key,
          onPressed: busy ? null : onPressed,
          style: compact(CosmicDialogShell.primaryButtonStyle(color ?? kindColor)),
          child: child,
        ),
      );
    }
    return Flexible(
      child: TextButton(
        key: key,
        onPressed: busy ? null : onPressed,
        style: compact(CosmicDialogShell.cancelButtonStyle),
        child: child,
      ),
    );
  }

  return [
    btn(
      key: const ValueKey('star-shortage-cancel'),
      label: '취소',
      onPressed: onCancel,
      primary: false,
    ),
    btn(
      key: const ValueKey('star-shortage-shop'),
      label: '매점',
      onPressed: onShop,
      primary: false,
    ),
    if (needLogin)
      btn(
        key: const ValueKey('star-shortage-login'),
        label: '로그인하기',
        onPressed: onLogin,
        primary: true,
        color: const Color(0xFFFBBF24),
      )
    else ...[
      if (showAd)
        btn(
          key: const ValueKey('star-shortage-ad'),
          label: '광고 보기',
          onPressed: onAd,
          primary: false,
        ),
      if (showExchange)
        btn(
          key: const ValueKey('star-shortage-exchange'),
          label: '만능으로 바로 쓰기',
          onPressed: onExchange,
          primary: true,
        ),
      if (showBuy)
        btn(
          key: const ValueKey('star-shortage-buy'),
          label: _buyLabel(plan.recommendedPack),
          onPressed: onBuy,
          primary: true,
          color: const Color(0xFFA855F7),
        ),
    ],
  ];
}

String _buyLabel(StarPack? pack) {
  if (pack == null) return '구매하기';
  return '만능 ${pack.starAmount}개 구매';
}
