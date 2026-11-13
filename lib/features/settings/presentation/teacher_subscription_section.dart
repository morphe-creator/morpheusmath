import 'package:morpheusmath/core/services/network_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/iap_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/iap_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';

/// 설정·매점 공용 「선생님 구독」 패널.
/// 구독하면 숙제 전송 때 노란별이 빠지지 않는다.
class TeacherSubscriptionSection extends ConsumerStatefulWidget {
  const TeacherSubscriptionSection({
    super.key,
    this.compact = false,
    this.onChanged,
  });

  final bool compact;
  final VoidCallback? onChanged;

  @override
  ConsumerState<TeacherSubscriptionSection> createState() =>
      _TeacherSubscriptionSectionState();
}

class _TeacherSubscriptionSectionState
    extends ConsumerState<TeacherSubscriptionSection> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final iap = ref.read(iapServiceProvider);
      await iap.initialize();
      if (mounted) setState(() {});
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(teacherToolsUnlockedProvider);
    ref.invalidate(teacherExtraSeatPacksProvider);
    widget.onChanged?.call();
    if (mounted) setState(() {});
  }

  Future<void> _subscribe() async {
    if (_busy) return;
    if (!await NetworkCheck.ensureOnlineOrNotify(
      context,
      message: NetworkCheck.purchaseMessage,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    final iap = ref.read(iapServiceProvider);
    final outcome = await iap.buyTeacherSubscription();
    if (!mounted) return;
    setState(() => _busy = false);
    await _refresh();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (outcome.status) {
      case IapPurchaseStatus.success:
        messenger.showSnackBar(
          const SnackBar(content: Text('선생님 구독이 활성화되었습니다.')),
        );
      case IapPurchaseStatus.canceled:
        messenger.showSnackBar(
          const SnackBar(content: Text('구독이 취소되었습니다.')),
        );
      case IapPurchaseStatus.productNotFound:
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              '상품(${IapConfig.teacherMonthlyProductId})을 스토어에서 찾지 못했습니다. '
              'Play Console에 구독을 등록해 주세요.',
            ),
          ),
        );
      case IapPurchaseStatus.storeUnavailable:
        messenger.showSnackBar(
          const SnackBar(content: Text('스토어를 사용할 수 없습니다.')),
        );
      case IapPurchaseStatus.failed:
        messenger.showSnackBar(
          SnackBar(content: Text(outcome.message ?? '구독 결제 실패')),
        );
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final iap = ref.read(iapServiceProvider);
    await iap.restorePurchases();
    if (!mounted) return;
    setState(() => _busy = false);
    await _refresh();
    if (!mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final email = ref.read(googleAccountProvider)?.email;
    final ok = TeacherEntitlement.canUseTeacherTools(email, prefs);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? '구독이 복원되었습니다.' : '복원할 활성 구독이 없습니다.',
        ),
      ),
    );
  }

  Future<void> _toggleTest(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await TeacherEntitlement.setTestOverride(prefs, active: value);
    await _refresh();
  }

  Future<void> _addTestSeatPack() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final cur = TeacherEntitlement.extraSeatPacks(prefs);
    await TeacherEntitlement.setTestSeatPacks(prefs, cur + 1);
    await _refresh();
  }

  Future<void> _clearTestSeatPacks() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await TeacherEntitlement.setTestSeatPacks(prefs, null);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(sharedPreferencesProvider);
    final account = ref.watch(googleAccountProvider);
    final email = account?.email;
    final iap = ref.watch(iapServiceProvider);
    ref.watch(teacherExtraSeatPacksProvider);
    final price = iap.storePriceLabel(IapConfig.teacherMonthlyProductId) ??
        IapConfig.teacherMonthlyFallbackPriceLabel;
    final status = TeacherEntitlement.statusLabelKo(email: email, prefs: prefs);
    final unlocked = TeacherEntitlement.canUseTeacherTools(email, prefs);
    final isAdmin = AdminConfig.isAdminEmail(email);
    final testOn = TeacherEntitlement.isTestOverrideActive(prefs);
    final packs = TeacherEntitlement.extraSeatPacks(prefs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '선생님 구독',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.95),
            fontSize: widget.compact ? 14 : 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '상태: $status\n'
          '가격: $price\n'
          '구독하면 숙제를 보낼 때 노란별이 빠지지 않습니다.\n'
          '구독이 없으면 학생 1명당 노란별 1개입니다.\n'
          '연결할 수 있는 학생 수에는 제한이 없습니다.\n'
          '로그인하면 구독은 그 계정에 붙습니다.'
          '${isAdmin ? '\n관리자 계정은 구독 없이 숙제를 보내도 노란별이 빠지지 않습니다.' : ''}',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (!isAdmin && !unlocked)
              FilledButton(
                onPressed: _busy ? null : _subscribe,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2A9D8F),
                  foregroundColor: Colors.black87,
                ),
                child: Text(_busy ? '처리 중…' : '구독하기'),
              ),
            OutlinedButton(
              onPressed: _busy ? null : _restore,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
              ),
              child: const Text('구매 복원'),
            ),
          ],
        ),
        if (IapConfig.showTestStarCharge && !isAdmin) ...[
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text(
              '테스트 선생 등록',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            subtitle: const Text(
              '스토어 상품 없이 로컬 권한만 켜기 (출시 빌드에서는 숨김 권장)',
              style: TextStyle(color: Colors.white38, fontSize: 11),
            ),
            value: testOn,
            activeThumbColor: const Color(0xFF2A9D8F),
            onChanged: _busy ? null : _toggleTest,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed: _busy ? null : _addTestSeatPack,
                child: Text('테스트 좌석 팩 +1 (현재 $packs)'),
              ),
              if (TeacherEntitlement.hasTestSeatPacksOverride(prefs))
                TextButton(
                  onPressed: _busy ? null : _clearTestSeatPacks,
                  child: const Text(
                    '테스트 좌석 초기화',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
