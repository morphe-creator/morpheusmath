/// 「능력치 강화」 전용 페이지(예전 이름 「타일 강화」, 가로 화면 · 게임풍 다크 인디고/네온).
///
/// - 탭 1 「능력치 강화」: 점수 배율 · 콤보 효과 강화 · 호롱 등불 확률 · 장애물 저항 ·
///   손패 교체권 · 스킬 게이지 충전 6종을 2열×3행 카드로(Lv.x / 5, MAX 배지, 5칸 게이지,
///   현재 → 다음 수치, 별빛 파편 버튼). 상단에 보유 별빛 파편 · 강화 합계 · 별빛 결정.
/// - 탭 2 「스킬」: 장착 슬롯 3개 + 스킬 8종 카드(해금 · Lv1→5 강화 · 장착/해제).
///
/// 재화: 능력치 강화·스킬 해금·스킬 강화는 **별빛 파편**(기본 문제를 풀면 랜덤 획득 · 좋은 등급일수록 잘 나옴)으로 올린다.
/// 호롱의 구슬은 플레이 입장 전용이라 이 화면에서는 쓰지 않고 배지도 보이지 않는다.
/// 고레벨 강화(Lv 3→4, Lv 4→5)는 별빛 파편 + 별빛 결정(1개 · 2개)이 함께 든다.
/// 개발자 계정([horongOrbAdminBypassProvider])은 모두 무료로 강화·해금한다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_safe_viewport.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_bgm_scope.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_effects.dart';

/// 「능력치 강화」 페이지를 연다. [initialTab] 0 = 능력치 강화, 1 = 스킬.
Future<void> openLoungeTileUpgradeScreen(
  BuildContext context, {
  int initialTab = 0,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const ViewportRouteSettings(backgroundColor: LoungeNeon.bg),
      builder: (_) => LoungeTileUpgradeScreen(initialTab: initialTab),
    ),
  );
}

/// 네온 팔레트.
abstract final class LoungeNeon {
  static const bg = Color(0xFF0B0920);
  static const bg2 = Color(0xFF16113A);
  static const card = Color(0xFF1A1540);
  static const cardDeep = Color(0xFF110D2B);
  static const line = Color(0xFF3A3470);
  static const cyan = Color(0xFF7CE7FF);
  static const violet = Color(0xFFB98BFF);
  static const gold = Color(0xFFFFD25A);
  static const ink = Color(0xFFF2EEFF);
  static const soft = Color(0xFFADA6D6);
}

class LoungeTileUpgradeScreen extends ConsumerStatefulWidget {
  const LoungeTileUpgradeScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<LoungeTileUpgradeScreen> createState() =>
      _LoungeTileUpgradeScreenState();
}

class _LoungeTileUpgradeScreenState
    extends ConsumerState<LoungeTileUpgradeScreen> {
  late int _tab = widget.initialTab.clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    return LoungeBlockBgmScope(
      child: Scaffold(
        key: const ValueKey('lounge-tile-upgrade-screen'),
        backgroundColor: LoungeNeon.bg,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.7, -0.9),
              radius: 1.6,
              colors: [LoungeNeon.bg2, LoungeNeon.bg],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _NeonTab(
                        keyName: 'lounge-tile-tab-upgrades',
                        icon: Icons.grid_view_rounded,
                        label: '능력치 강화',
                        selected: _tab == 0,
                        color: LoungeNeon.cyan,
                        onTap: () => setState(() => _tab = 0),
                      ),
                      const SizedBox(width: 8),
                      _NeonTab(
                        keyName: 'lounge-tile-tab-skills',
                        icon: Icons.auto_awesome_rounded,
                        label: '스킬 해금·강화·장착',
                        selected: _tab == 1,
                        color: LoungeNeon.violet,
                        onTap: () => setState(() => _tab = 1),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _tab == 0
                              ? '기본 문제에서 높은 등급을 받을수록 별빛 파편이 더 잘 나와요.'
                              : '스킬은 최대 3개까지 장착해서 들고 가요. 게이지는 직접 깬 블록으로만 차요.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: LoungeNeon.soft,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _tab == 0
                          ? const _UpgradeTab(
                              key: ValueKey('lounge-tile-upgrade-tab'),
                            )
                          : const _SkillTab(
                              key: ValueKey('lounge-tile-skill-tab'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        IconButton(
          key: const ValueKey('lounge-tile-upgrade-back'),
          tooltip: '뒤로',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, color: LoungeNeon.ink),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.diamond_rounded, color: LoungeNeon.cyan, size: 22),
        const SizedBox(width: 8),
        const Text(
          '능력치 강화',
          style: TextStyle(
            color: LoungeNeon.ink,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            shadows: [Shadow(color: LoungeNeon.cyan, blurRadius: 14)],
          ),
        ),
        const SizedBox(width: 8),
        // 글자를 키우거나 화면이 좁으면 배지 줄이 통째로 조금 작아져 넘치지 않는다.
        const Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NeonShardBadge(),
                  SizedBox(width: 8),
                  _NeonTotalBadge(),
                  SizedBox(width: 8),
                  _NeonCrystalBadge(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 보유 별빛 파편(능력치 강화의 주 재료) 배지.
class _NeonShardBadge extends ConsumerWidget {
  const _NeonShardBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(starlightShardControllerProvider).balance;
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    return Tooltip(
      message: '기본 문제를 풀면 랜덤으로 나와요. 높은 등급을 받을수록 더 잘 나와요.',
      child: Container(
        key: const ValueKey('lounge-tile-shard-badge'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: LoungeNeon.cardDeep,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: LoungeNeon.cyan.withValues(alpha: 0.8),
            width: 1.4,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x557CE7FF), blurRadius: 12),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _ShardGem(size: 16),
            const SizedBox(width: 6),
            Text(
              '별빛 파편 $balance',
              key: const ValueKey('lounge-tile-shard-balance'),
              style: const TextStyle(
                color: LoungeNeon.ink,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
            if (adminFree) ...[
              const SizedBox(width: 8),
              Container(
                key: const ValueKey('lounge-tile-admin-free'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: LoungeNeon.gold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: LoungeNeon.gold),
                ),
                child: const Text(
                  '개발자 무료',
                  style: TextStyle(
                    color: LoungeNeon.gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShardGem extends StatelessWidget {
  const _ShardGem({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome_rounded,
      size: size + 2,
      color: LoungeNeon.cyan,
      shadows: const [Shadow(color: Color(0xCC7CE7FF), blurRadius: 8)],
    );
  }
}

/// 별빛 파편이 모자랄 때.
Future<void> showLoungeShardShortDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('lounge-shard-short-dialog'),
      backgroundColor: LoungeNeon.card,
      title: const Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: LoungeNeon.cyan),
          SizedBox(width: 8),
          Text(
            '별빛 파편이 부족해요',
            style: TextStyle(
              color: LoungeNeon.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      content: Text(
        '능력치 강화에는 별빛 파편이 필요해요.\n'
        '각 과목의 기본 문제를 풀면 랜덤으로 나오고, 높은 등급을 받을수록 더 잘 나와요.\n'
        '(${StarlightShardRewards.chanceSummary()})',
        style: const TextStyle(color: LoungeNeon.soft, height: 1.4),
      ),
      actions: [
        TextButton(
          key: const ValueKey('lounge-shard-short-ok'),
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}

/// 6종 능력치 단계의 합(예: 7 / 30).
class _NeonTotalBadge extends ConsumerWidget {
  const _NeonTotalBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final levels = ref.watch(loungeBlockUpgradeControllerProvider);
    final total = LoungeBlockUpgrade.values.fold(0, (a, u) => a + levels.of(u));
    const maxTotal = LoungeBlockUpgradeRules.maxLevel * 6; // 능력치 6종 × 최고 5단계
    return Container(
      key: const ValueKey('lounge-tile-total-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: LoungeNeon.cardDeep,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: LoungeNeon.gold.withValues(alpha: 0.85),
          width: 1.4,
        ),
        boxShadow: const [BoxShadow(color: Color(0x55FFD25A), blurRadius: 12)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.trending_up_rounded,
            size: 16,
            color: LoungeNeon.gold,
          ),
          const SizedBox(width: 6),
          Text(
            '강화 합계 Lv.$total / $maxTotal',
            key: const ValueKey('lounge-tile-total-text'),
            style: const TextStyle(
              color: LoungeNeon.ink,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// 보유 별빛 결정 배지.
class _NeonCrystalBadge extends ConsumerWidget {
  const _NeonCrystalBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(starlightCrystalControllerProvider).balance;
    return Tooltip(
      message: '심화 Lv 3~4를 처음 클리어하면 받아요. Lv 4~5 고레벨 강화에 써요.',
      child: Container(
        key: const ValueKey('lounge-tile-crystal-badge'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: LoungeNeon.cardDeep,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: LoungeNeon.violet.withValues(alpha: 0.9),
            width: 1.4,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x55B18CFF), blurRadius: 12),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _CrystalGem(size: 16),
            const SizedBox(width: 6),
            Text(
              '별빛 결정 $balance',
              key: const ValueKey('lounge-tile-crystal-balance'),
              style: const TextStyle(
                color: LoungeNeon.ink,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CrystalGem extends StatelessWidget {
  const _CrystalGem({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.diamond_rounded,
      size: size + 2,
      color: const Color(0xFFD7C4FF),
      shadows: const [Shadow(color: Color(0xCCB18CFF), blurRadius: 8)],
    );
  }
}

/// 고레벨 강화에 필요한 별빛 결정 안내 한 줄. 모자라면 모으는 방법을 알려 준다.
Widget _crystalNeedLine({
  required String keyName,
  required int need,
  required int balance,
  required bool adminFree,
}) {
  final short = !adminFree && balance < need;
  return Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Icon(
          Icons.diamond_rounded,
          size: 13,
          color: short ? const Color(0xFFFF9EB5) : const Color(0xFFD7C4FF),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            short
                ? '별빛 결정 $need개 필요 · ${StarlightCrystalCosts.shortHint}'
                : '고레벨 강화 · 별빛 결정 $need개 필요${adminFree ? ' (개발자 무료)' : ''}',
            key: ValueKey(keyName),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: short ? const Color(0xFFFF9EB5) : const Color(0xFFD7C4FF),
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ),
      ],
    ),
  );
}

/// 별빛 결정이 모자랄 때.
Future<void> showLoungeCrystalShortDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('lounge-crystal-short-dialog'),
      backgroundColor: LoungeNeon.card,
      title: const Row(
        children: [
          Icon(Icons.diamond_rounded, color: Color(0xFFD7C4FF)),
          SizedBox(width: 8),
          Text(
            '별빛 결정이 부족해요',
            style: TextStyle(
              color: LoungeNeon.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      content: const Text(
        'Lv 4~5 고레벨 강화에는 별빛 파편과 함께 별빛 결정이 필요해요.\n'
        '초등 수학 소단원의 심화 Lv 3(+1) · Lv 4(+2)를 처음 클리어하면 별빛 결정을 받을 수 있어요.',
        style: TextStyle(color: LoungeNeon.soft, height: 1.4),
      ),
      actions: [
        TextButton(
          key: const ValueKey('lounge-crystal-short-ok'),
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('확인'),
        ),
      ],
    ),
  );
}

class _NeonTab extends StatelessWidget {
  const _NeonTab({
    required this.keyName,
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String keyName;
  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey(keyName),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : LoungeNeon.cardDeep,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : LoungeNeon.line,
            width: selected ? 1.8 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? color : LoungeNeon.soft),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? LoungeNeon.ink : LoungeNeon.soft,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lv 세그먼트 진행 바(5칸).
class _SegmentBar extends StatelessWidget {
  const _SegmentBar({required this.level, required this.color, this.max = 5});

  final int level;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < max; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              height: 8,
              decoration: BoxDecoration(
                color: i < level ? color : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(4),
                boxShadow: i < level
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.6),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({
    required this.keyName,
    required this.text,
    required this.color,
  });

  final String keyName;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.9)),
      ),
      child: Text(
        text,
        key: ValueKey(keyName),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}

BoxDecoration _neonCard(Color accent, {bool lit = false, bool dim = false}) =>
    BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(LoungeNeon.card, accent, dim ? 0.02 : 0.1)!,
          LoungeNeon.cardDeep,
        ],
      ),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: accent.withValues(alpha: dim ? 0.25 : (lit ? 1 : 0.55)),
        width: lit ? 1.8 : 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: accent.withValues(alpha: dim ? 0.05 : (lit ? 0.4 : 0.18)),
          blurRadius: lit ? 16 : 10,
        ),
      ],
    );

Widget _orbButton({
  required String keyName,
  required String label,
  required Color color,
  required VoidCallback? onPressed,
  Widget? leading,
}) {
  return SizedBox(
    height: 36,
    child: FilledButton(
      key: ValueKey(keyName),
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: LoungeNeon.bg,
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
        disabledForegroundColor: LoungeNeon.soft,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 6)],
            Text(label),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 탭 1 — 능력치 강화
// ---------------------------------------------------------------------------

extension _UpgradeLook on LoungeBlockUpgrade {
  IconData get icon => switch (this) {
    LoungeBlockUpgrade.comboBoost => Icons.local_fire_department_rounded,
    LoungeBlockUpgrade.comboGauge => Icons.whatshot_rounded,
    LoungeBlockUpgrade.lantern => Icons.emoji_objects_rounded,
    LoungeBlockUpgrade.stoneDelay => Icons.shield_rounded,
    LoungeBlockUpgrade.helper => Icons.style_rounded,
    LoungeBlockUpgrade.gaugeCharge => Icons.bolt_rounded,
  };

  Color get color => switch (this) {
    LoungeBlockUpgrade.comboBoost => const Color(0xFFFF7A59),
    LoungeBlockUpgrade.comboGauge => const Color(0xFFFFC44D),
    LoungeBlockUpgrade.lantern => LoungeNeon.gold,
    LoungeBlockUpgrade.stoneDelay => const Color(0xFF9FB8CC),
    LoungeBlockUpgrade.helper => const Color(0xFF6EF0B4),
    LoungeBlockUpgrade.gaugeCharge => LoungeNeon.cyan,
  };
}

/// 「능력치 강화」 탭(개편): 왼쪽에는 강화 6종을 한 줄씩 목록으로(아이콘 · 이름 · 단계 게이지 · Lv),
/// 오른쪽에는 고른 강화 하나의 자세한 내용(설명 · 현재 → 다음 · 비용 · 강화 버튼)만 크게 보여 준다.
/// 강화 수치·비용 계산은 그대로 [_UpgradeCard]가 맡는다.
class _UpgradeTab extends ConsumerStatefulWidget {
  const _UpgradeTab({super.key});

  @override
  ConsumerState<_UpgradeTab> createState() => _UpgradeTabState();
}

class _UpgradeTabState extends ConsumerState<_UpgradeTab> {
  LoungeBlockUpgrade _selected = LoungeBlockUpgrade.values.first;

  @override
  Widget build(BuildContext context) {
    final levels = ref.watch(loungeBlockUpgradeControllerProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: ListView.separated(
            key: const ValueKey('lounge-upgrade-grid'),
            itemCount: LoungeBlockUpgrade.values.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final u = LoungeBlockUpgrade.values[i];
              return _UpgradeListTile(
                upgrade: u,
                level: levels.of(u),
                selected: u == _selected,
                onTap: () => setState(() => _selected = u),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: _UpgradeCard(
            key: ValueKey('lounge-upgrade-detail-${_selected.id}'),
            upgrade: _selected,
            level: levels.of(_selected),
            detail: true,
          ),
        ),
      ],
    );
  }
}

/// 왼쪽 목록의 강화 한 줄.
class _UpgradeListTile extends StatelessWidget {
  const _UpgradeListTile({
    required this.upgrade,
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final LoungeBlockUpgrade upgrade;
  final int level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const maxLv = LoungeBlockUpgradeRules.maxLevel;
    final max = level >= maxLv;
    final color = upgrade.color;
    return Semantics(
      button: true,
      selected: selected,
      label: '${upgrade.title} Lv.$level / $maxLv',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('lounge-upgrade-card-${upgrade.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: selected
                  ? color.withValues(alpha: 0.16)
                  : LoungeNeon.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? color : LoungeNeon.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        color.withValues(alpha: 0.9),
                        color.withValues(alpha: 0.15),
                      ],
                    ),
                  ),
                  child: Icon(upgrade.icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              upgrade.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: LoungeNeon.ink,
                                fontWeight: FontWeight.w900,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          if (max)
                            Container(
                              key: ValueKey('lounge-upgrade-max-${upgrade.id}'),
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFE08A), Color(0xFFFFB63D)],
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'MAX',
                                style: TextStyle(
                                  color: Color(0xFF3A2400),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 10.5,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      _SegmentBar(level: level, max: maxLv, color: color),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _LevelBadge(
                  keyName: 'lounge-upgrade-level-${upgrade.id}',
                  text: 'Lv.$level / $maxLv',
                  color: color,
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: selected ? color : LoungeNeon.soft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpgradeCard extends ConsumerWidget {
  const _UpgradeCard({
    super.key,
    required this.upgrade,
    required this.level,
    this.detail = false,
  });

  final LoungeBlockUpgrade upgrade;
  final int level;

  /// 오른쪽 상세 패널로 쓸 때 true: 목록 줄에 이미 있는 단계·MAX 표시는 빼고 크게 보여 준다.
  final bool detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const maxLv = LoungeBlockUpgradeRules.maxLevel;
    final max = level >= maxLv;
    final cost = LoungeBlockUpgradeRules.costFor(level);
    final crystalCost = max ? 0 : LoungeBlockUpgradeRules.crystalCostFor(level);
    final crystals = ref.watch(starlightCrystalControllerProvider).balance;
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    final color = upgrade.color;
    final card = Container(
      key: detail ? null : ValueKey('lounge-upgrade-card-${upgrade.id}'),
      decoration: _neonCard(color, lit: max),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: detail ? 56 : 40,
                height: detail ? 56 : 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.9),
                      color.withValues(alpha: 0.15),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Icon(
                  upgrade.icon,
                  color: Colors.white,
                  size: detail ? 30 : 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      upgrade.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LoungeNeon.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: detail ? 21 : 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      upgrade.description,
                      maxLines: detail ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: LoungeNeon.soft,
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              if (!detail) const SizedBox(width: 6),
              if (!detail)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _LevelBadge(
                    keyName: 'lounge-upgrade-level-${upgrade.id}',
                    text: 'Lv.$level / $maxLv',
                    color: color,
                  ),
                  if (max) ...[
                    const SizedBox(height: 3),
                    Container(
                      key: ValueKey('lounge-upgrade-max-${upgrade.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFE08A), Color(0xFFFFB63D)],
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [
                          BoxShadow(color: Color(0x88FFD25A), blurRadius: 8),
                        ],
                      ),
                      child: const Text(
                        'MAX',
                        style: TextStyle(
                          color: Color(0xFF3A2400),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          SizedBox(height: detail ? 14 : 8),
          if (detail)
            Row(
              children: [
                Text(
                  '단계',
                  style: TextStyle(
                    color: LoungeNeon.soft,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SegmentBar(level: level, max: maxLv, color: color),
                ),
                const SizedBox(width: 10),
                Text(
                  'Lv.$level / $maxLv',
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            )
          else
            _SegmentBar(level: level, max: maxLv, color: color),
          SizedBox(height: detail ? 14 : 8),
          Row(
            children: [
              Expanded(
                child: _ValueBox(
                  label: '현재',
                  value: upgrade.effectLabel(level),
                  color: LoungeNeon.soft,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: max ? LoungeNeon.soft : color,
                  size: 20,
                ),
              ),
              Expanded(
                child: _ValueBox(
                  keyName: 'lounge-upgrade-next-${upgrade.id}',
                  label: '다음',
                  value: max ? '최고 단계' : upgrade.effectLabel(level + 1),
                  color: color,
                  highlight: !max,
                ),
              ),
            ],
          ),
          if (detail)
            const SizedBox(height: 12)
          else
            const Spacer(),
          if (crystalCost > 0)
            _crystalNeedLine(
              keyName: 'lounge-upgrade-crystal-${upgrade.id}',
              need: crystalCost,
              balance: crystals,
              adminFree: adminFree,
            ),
          _orbButton(
            keyName: 'lounge-upgrade-buy-${upgrade.id}',
            label: max
                ? '최고'
                : (adminFree
                      ? '개발자 무료'
                      : (crystalCost > 0
                            ? '별빛 파편 $cost개 + 별빛 결정 $crystalCost개'
                            : '별빛 파편 $cost개')),
            color: color,
            leading: max || adminFree ? null : const _ShardGem(size: 12),
            onPressed: max
                ? null
                : () async {
                    final out = await ref
                        .read(loungeBlockUpgradeControllerProvider.notifier)
                        .upgrade(upgrade);
                    if (!context.mounted) return;
                    if (out == LoungeBlockUpgradeOutcome.notEnoughShards) {
                      await showLoungeShardShortDialog(context);
                    } else if (out ==
                        LoungeBlockUpgradeOutcome.notEnoughCrystals) {
                      await showLoungeCrystalShortDialog(context);
                    }
                  },
          ),
        ],
      ),
    );
    if (!detail) return card;
    // 낮은 화면·큰 글자에서는 상세 내용이 잘리지 않도록 스크롤로 넘긴다.
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: IntrinsicHeight(child: card),
        ),
      ),
    );
  }
}

class _ValueBox extends StatelessWidget {
  const _ValueBox({
    required this.label,
    required this.value,
    required this.color,
    this.highlight = false,
    this.keyName,
  });

  final String label;
  final String value;
  final Color color;
  final bool highlight;
  final String? keyName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: highlight
            ? color.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight ? color.withValues(alpha: 0.7) : LoungeNeon.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: LoungeNeon.soft, fontSize: 10.5),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              key: keyName == null ? null : ValueKey<String>(keyName!),
              style: TextStyle(
                color: highlight ? color : LoungeNeon.ink,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 탭 2 — 스킬 해금·강화·장착
// ---------------------------------------------------------------------------

String _targetingLabel(LoungeSkillTargeting t) => switch (t) {
  LoungeSkillTargeting.cell => '칸 지정',
  LoungeSkillTargeting.instant => '즉시 발동',
  LoungeSkillTargeting.cellAndDirection => '칸 + 방향',
};

Future<void> _handleSkillOutcome(
  BuildContext context,
  LoungeSkillOutcome out,
) async {
  if (!context.mounted) return;
  switch (out) {
    case LoungeSkillOutcome.notEnoughShards:
      await showLoungeShardShortDialog(context);
    case LoungeSkillOutcome.notEnoughOrbs:
      await showLoungeShardShortDialog(context);
    case LoungeSkillOutcome.notEnoughCrystals:
      await showLoungeCrystalShortDialog(context);
    case LoungeSkillOutcome.slotsFull:
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          key: ValueKey('lounge-skill-slots-full'),
          content: Text('장착 슬롯은 3개까지예요. 먼저 하나를 해제해 주세요.'),
        ),
      );
    default:
      break;
  }
}

class _SkillTab extends ConsumerWidget {
  const _SkillTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loadout = ref.watch(loungeSkillControllerProvider);
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 1080 ? 4 : (c.maxWidth >= 760 ? 3 : 2);
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _EquipSlots(loadout: loadout)),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 290,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _SkillCard(
                  kind: LoungeSkillKind.values[i],
                  loadout: loadout,
                ),
                childCount: LoungeSkillKind.values.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
          ],
        );
      },
    );
  }
}

class _EquipSlots extends ConsumerWidget {
  const _EquipSlots({required this.loadout});

  final LoungeSkillLoadout loadout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: _neonCard(LoungeNeon.violet),
      child: Row(
        children: [
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '장착 스킬',
                style: TextStyle(
                  color: LoungeNeon.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '게임 오른쪽 패널에\n3개까지 들고 가요',
                style: TextStyle(
                  color: LoungeNeon.soft,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          for (var i = 0; i < LoungeSkillRules.maxEquipped; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: _slot(context, ref, i)),
          ],
        ],
      ),
    );
  }

  Widget _slot(BuildContext context, WidgetRef ref, int i) {
    final has = i < loadout.equipped.length;
    if (!has) {
      return Container(
        key: ValueKey('lounge-skill-slot-$i'),
        height: 58,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LoungeNeon.line),
        ),
        child: const Center(
          child: Text(
            '빈 슬롯',
            style: TextStyle(
              color: LoungeNeon.soft,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    final k = loadout.equipped[i];
    final color = LoungeSkillVisuals.colorOf(k);
    return InkWell(
      key: ValueKey('lounge-skill-slot-$i'),
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final out = await ref
            .read(loungeSkillControllerProvider.notifier)
            .toggleEquip(k);
        if (context.mounted) await _handleSkillOutcome(context, out);
      },
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.6),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            _SkillOrb(kind: k, size: 36, locked: false),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    k.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: LoungeNeon.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    'Lv.${loadout.levelOf(k)} · 눌러서 해제',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillOrb extends StatelessWidget {
  const _SkillOrb({
    required this.kind,
    required this.size,
    required this.locked,
  });

  final LoungeSkillKind kind;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = LoungeSkillVisuals.colorOf(kind);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withValues(alpha: locked ? 0.25 : 0.95),
            color.withValues(alpha: locked ? 0.3 : 1),
            color.withValues(alpha: 0.05),
          ],
          stops: const [0, 0.45, 1],
        ),
        boxShadow: locked
            ? null
            : [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 12)],
      ),
      child: Icon(
        locked ? Icons.lock_rounded : LoungeSkillVisuals.iconOf(kind),
        size: size * 0.55,
        color: locked
            ? Colors.white70
            : (kind == LoungeSkillKind.whiteHole
                  ? const Color(0xFF3A4A7A)
                  : Colors.white),
      ),
    );
  }
}

class _SkillCard extends ConsumerWidget {
  const _SkillCard({required this.kind, required this.loadout});

  final LoungeSkillKind kind;
  final LoungeSkillLoadout loadout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const maxLv = LoungeSkillRules.maxLevel;
    final adminFree = ref.watch(horongOrbAdminBypassProvider);
    final color = LoungeSkillVisuals.colorOf(kind);
    final unlocked = loadout.isUnlocked(kind);
    final level = loadout.levelOf(kind);
    final max = level >= maxLv;
    final crystalCost = (!unlocked || max)
        ? 0
        : LoungeSkillRules.levelUpCrystalCost(level);
    final crystals = ref.watch(starlightCrystalControllerProvider).balance;
    final equipped = loadout.isEquipped(kind);
    final ctl = ref.read(loungeSkillControllerProvider.notifier);
    return Container(
      key: ValueKey('lounge-skill-card-${kind.id}'),
      decoration: _neonCard(color, lit: equipped, dim: !unlocked),
      child: Stack(
        children: [
          // 색상 오라.
          Positioned(
            left: -30,
            top: -30,
            width: 140,
            height: 140,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: unlocked ? 0.35 : 0.1),
                      color.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _SkillOrb(kind: kind, size: 42, locked: !unlocked),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kind.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: LoungeNeon.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${kind.colorName} · ${_targetingLabel(kind.targeting)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: color.withValues(
                                alpha: unlocked ? 1 : 0.6,
                              ),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _LevelBadge(
                      keyName: 'lounge-skill-level-${kind.id}',
                      text: unlocked ? 'Lv.$level / $maxLv' : '잠김',
                      color: unlocked ? color : LoungeNeon.soft,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  kind.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: LoungeNeon.soft,
                    fontSize: 11,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                _SegmentBar(level: level, max: maxLv, color: color),
                const SizedBox(height: 6),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: LoungeNeon.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          unlocked
                              ? '지금 Lv.$level (1/2/3단계)'
                              : '해금하면 Lv.1 (1/2/3단계)',
                          style: const TextStyle(
                            color: LoungeNeon.soft,
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          kind.levelSummary(unlocked ? level : 1),
                          key: ValueKey('lounge-skill-effect-${kind.id}'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: LoungeNeon.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        if (unlocked && !max) ...[
                          const SizedBox(height: 2),
                          Flexible(
                            child: Text(
                              '다음 Lv.${level + 1}: ${kind.levelSummary(level + 1)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: color,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (crystalCost > 0)
                  _crystalNeedLine(
                    keyName: 'lounge-skill-crystal-${kind.id}',
                    need: crystalCost,
                    balance: crystals,
                    adminFree: adminFree,
                  ),
                if (!unlocked)
                  _orbButton(
                    keyName: 'lounge-skill-unlock-${kind.id}',
                    label: adminFree
                        ? '해금 · 개발자 무료'
                        : '해금 · 별빛 파편 ${LoungeSkillRules.unlockCost(kind)}개',
                    color: color,
                    leading: adminFree ? null : const _ShardGem(size: 12),
                    onPressed: () async {
                      final out = await ctl.unlock(kind);
                      if (context.mounted)
                        await _handleSkillOutcome(context, out);
                    },
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: _orbButton(
                          keyName: 'lounge-skill-levelup-${kind.id}',
                          label: max
                              ? '최고 레벨'
                              : (adminFree
                                    ? '강화 · 개발자 무료'
                                    : (crystalCost > 0
                                          ? '강화 · 별빛 파편 ${LoungeSkillRules.levelUpCost(level)}개 + 결정 $crystalCost개'
                                          : '강화 · 별빛 파편 ${LoungeSkillRules.levelUpCost(level)}개')),
                          color: color,
                          leading: max || adminFree
                              ? null
                              : const _ShardGem(size: 12),
                          onPressed: max
                              ? null
                              : () async {
                                  final out = await ctl.levelUp(kind);
                                  if (context.mounted)
                                    await _handleSkillOutcome(context, out);
                                },
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          key: ValueKey('lounge-skill-equip-${kind.id}'),
                          onPressed: () async {
                            final out = await ctl.toggleEquip(kind);
                            if (context.mounted)
                              await _handleSkillOutcome(context, out);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: equipped
                                ? LoungeNeon.bg
                                : LoungeNeon.ink,
                            backgroundColor: equipped
                                ? LoungeNeon.ink
                                : Colors.transparent,
                            side: BorderSide(
                              color: equipped ? LoungeNeon.ink : color,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                          child: Text(equipped ? '해제' : '장착'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (equipped)
            Positioned(
              right: 10,
              top: -1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(6),
                  ),
                ),
                child: Text(
                  '장착 중',
                  key: ValueKey('lounge-skill-equipped-${kind.id}'),
                  style: TextStyle(
                    color: kind == LoungeSkillKind.whiteHole
                        ? LoungeNeon.bg
                        : Colors.black,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
