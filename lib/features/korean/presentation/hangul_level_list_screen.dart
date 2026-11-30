import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

/// 단계 목록의 한 칸.
class HangulLevelSpec {
  const HangulLevelSpec({
    required this.title,
    required this.subtitle,
    this.label,
  });

  final String title;
  final String subtitle;

  /// 카드에 보일 단계 이름(예: '2-1'). 없으면 목록 번호를 쓴다.
  final String? label;
}

/// 단계와 상관없이 늘 열 수 있는 보조 활동(자유 연습 등).
class HangulLevelExtra {
  const HangulLevelExtra({
    required this.label,
    required this.icon,
    required this.onTap,
    this.extraKey,
  });

  final String label;
  final IconData icon;
  final Future<void> Function() onTap;
  final Key? extraKey;
}

/// 한글학습소 활동의 단계 목록. 모든 활동이 이 화면을 함께 쓴다.
///
/// 1단계는 늘 열려 있고, 앞 단계를 80% 이상 맞히면 다음 단계가 열린다.
/// 가로 화면과 태블릿에서는 왼쪽에 설명, 오른쪽에 단계 카드를 둔다.
class HangulLevelListScreen extends ConsumerStatefulWidget {
  const HangulLevelListScreen({
    super.key,
    required this.activityId,
    required this.title,
    required this.description,
    required this.icon,
    required this.levels,
    required this.onOpenLevel,
    this.extras = const [],
    this.footer,
  });

  final String activityId;
  final String title;
  final String description;
  final IconData icon;
  final List<HangulLevelSpec> levels;

  /// 단계를 열고, 그 단계 화면이 닫힐 때까지(결과 저장 포함) 기다린다.
  final Future<void> Function(int level) onOpenLevel;
  final List<HangulLevelExtra> extras;

  /// 단계 목록 아래에 둘 짧은 안내(출처 등).
  final String? footer;

  @override
  ConsumerState<HangulLevelListScreen> createState() =>
      _HangulLevelListScreenState();
}

class _HangulLevelListScreenState extends ConsumerState<HangulLevelListScreen> {
  KoreanHangulLevelProgress? _progress;
  var _cleared = 0;
  var _openThrough = 0;
  var _unlocking = false;

  static const _paidUnlockCost = 75;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final progress = _progress ?? await KoreanHangulLevelProgress.load();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _cleared = progress
          .clearedLevel(widget.activityId)
          .clamp(0, widget.levels.length);
      _openThrough = progress
          .openThrough(widget.activityId)
          .clamp(0, widget.levels.length);
    });
  }

  bool _unlocked(int level) => level <= _openThrough;

  /// 목록 번호 [level]의 단계 이름. 작은 단계가 있으면 '2-1'처럼 보인다.
  String _labelOf(int level) {
    if (level >= 1 && level <= widget.levels.length) {
      final label = widget.levels[level - 1].label;
      if (label != null && label.isNotEmpty) return label;
    }
    return '$level';
  }

  bool get _canUnlockNext => !_unlocking && _openThrough < widget.levels.length;

  Future<void> _unlockNextLevel() async {
    if (!_canUnlockNext) return;
    final messenger = ScaffoldMessenger.of(context);
    final target = _openThrough + 1;
    final stars = ref.read(gamificationRepositoryProvider);
    // await 뒤에 화면이 닫혀도 업로드가 되도록 미리 잡아 둔다.
    final sync = ref.read(cloudSyncServiceProvider);
    if (stars.yellowStars < _paidUnlockCost) {
      messenger.hideCurrentSnackBar();
      final filled = await WalletStarGate.ensureEnough(
        context: context,
        ref: ref,
        kind: StarKind.yellow,
        needed: _paidUnlockCost,
      );
      if (!filled || !mounted) return;
    }

    setState(() => _unlocking = true);
    final starsReady = ref.read(gamificationRepositoryProvider);
    final spent = await starsReady.spendStars(
      StarKind.yellow,
      _paidUnlockCost,
      category: StarLedgerCategory.other,
      labelKo: '한글 레벨 열기',
      contentId: '${widget.activityId}:$target',
    );
    if (!spent) {
      if (mounted) setState(() => _unlocking = false);
      return;
    }

    final progress = _progress ?? await KoreanHangulLevelProgress.load();
    final opened = await progress.unlockWithStars(
      activity: widget.activityId,
      level: target,
    );
    if (opened) sync.pushTreePasses().ignore();
    if (!opened) {
      await stars.addStars(
        StarKind.yellow,
        _paidUnlockCost,
        category: StarLedgerCategory.refund,
        labelKo: '한글 레벨 열기 실패 환급',
        contentId: '${widget.activityId}:$target',
      );
    }
    if (!mounted) return;
    setState(() {
      _unlocking = false;
      if (opened) _openThrough = target;
    });
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          opened
              ? '${_labelOf(target)}단계를 열었어요. 노랑별 $_paidUnlockCost개를 사용했어요.'
              : '이미 열려 있거나 열 수 없는 단계예요. 별은 돌려드렸어요.',
        ),
      ),
    );
  }

  Future<void> _open(int level) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_unlocked(level)) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('${_labelOf(level - 1)}단계를 먼저 80% 이상 맞혀야 열려요.')),
      );
      return;
    }
    final before = _cleared;
    await widget.onOpenLevel(level);
    if (!mounted) return;
    await _reload();
    if (!mounted || _cleared <= before) return;
    final last = _cleared >= widget.levels.length;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          last
              ? '${_labelOf(_cleared)}단계 통과! 모든 단계를 마쳤어요.'
              : '${_labelOf(_cleared)}단계 통과! ${_labelOf(_cleared + 1)}단계가 열렸어요.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBFE8FF),
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          TextButton.icon(
            key: Key('hangul-unlock-next-${widget.activityId}'),
            onPressed: _canUnlockNext ? _unlockNextLevel : null,
            icon: const Icon(Icons.star_rounded, size: 18),
            label: const Text('모든 레벨 열기'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFB77900),
              disabledForegroundColor: const Color(0xFF9AAAB8),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
        backgroundColor: const Color(0xFFEAF8FF),
        elevation: 0,
        foregroundColor: const Color(0xFF12345B),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF75D1F5), Color(0xFFFFEBC8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: _progress == null
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(builder: _layout),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints constraints) {
    final wide = useSideBySideLearningLayout(context, constraints.maxWidth);
    if (wide) {
      final gridWidth = constraints.maxWidth * 0.68;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 32, child: _info(compact: false)),
          const SizedBox(width: 12),
          Expanded(flex: 68, child: _grid(gridWidth >= 860 ? 3 : 2)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _info(compact: true),
        const SizedBox(height: 8),
        Expanded(child: _grid(constraints.maxWidth >= 480 ? 2 : 1)),
      ],
    );
  }

  Widget _info({required bool compact}) {
    final total = widget.levels.length;
    final progressText = '$_cleared/$total단계 통과';
    final extras = [
      for (final extra in widget.extras)
        OutlinedButton.icon(
          key: extra.extraKey,
          onPressed: () async {
            await extra.onTap();
            if (mounted) await _reload();
          },
          icon: Icon(extra.icon, size: 18),
          label: Text(
            extra.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF173D67),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFF9ED7F2), width: 2),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
    ];
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: total == 0 ? 0 : _cleared / total,
        minHeight: 8,
        backgroundColor: const Color(0xFFDDF3FF),
        color: const Color(0xFF2FA36B),
      ),
    );
    final decoration = BoxDecoration(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white),
    );
    if (compact) {
      return DecoratedBox(
        decoration: decoration,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(widget.icon, color: const Color(0xFF287BC1)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF294966),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    progressText,
                    style: const TextStyle(
                      color: Color(0xFF12345B),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              bar,
              if (extras.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 6, children: extras),
              ],
              if (widget.footer != null &&
                  widget.footer!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.footer!,
                  style: const TextStyle(
                    color: Color(0xFF6E8494),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: decoration,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(widget.icon, color: const Color(0xFF287BC1), size: 34),
            const SizedBox(height: 6),
            Text(
              widget.title,
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.description,
              style: const TextStyle(color: Color(0xFF294966), height: 1.35),
            ),
            const SizedBox(height: 12),
            Text(
              progressText,
              style: const TextStyle(
                color: Color(0xFF12345B),
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            bar,
            const SizedBox(height: 10),
            const Text(
              '한 단계를 80% 이상 맞히면 다음 단계가 열려요. 통과한 단계는 다시 풀 수 있어요.',
              style: TextStyle(color: Color(0xFF52708C), height: 1.35),
            ),
            for (final extra in extras) ...[const SizedBox(height: 8), extra],
            if (widget.footer != null && widget.footer!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                widget.footer!,
                style: const TextStyle(
                  color: Color(0xFF6E8494),
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _grid(int columns) {
    return GridView.builder(
      key: Key('hangul-level-grid-${widget.activityId}'),
      itemCount: widget.levels.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 104,
      ),
      itemBuilder: (context, index) {
        final level = index + 1;
        return _LevelCard(
          key: Key('hangul-level-${widget.activityId}-$level'),
          level: level,
          label: _labelOf(level),
          spec: widget.levels[index],
          cleared: level <= _cleared,
          unlocked: _unlocked(level),
          onTap: () => _open(level),
        );
      },
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    super.key,
    required this.level,
    required this.label,
    required this.spec,
    required this.cleared,
    required this.unlocked,
    required this.onTap,
  });

  final int level;
  final String label;
  final HangulLevelSpec spec;
  final bool cleared;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = unlocked && !cleared;
    final accent = cleared
        ? const Color(0xFF2FA36B)
        : current
        ? const Color(0xFF287BC1)
        : const Color(0xFF9AAAB8);
    final status = cleared
        ? '통과'
        : current
        ? '도전'
        : '잠김';
    return Opacity(
      opacity: unlocked ? 1 : 0.6,
      child: Material(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: current ? accent : const Color(0xFFC8E6F7),
                width: current ? 3 : 2,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: accent,
                  child: unlocked
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: label.length > 2 ? 16 : 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        )
                      : const Icon(Icons.lock_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$label단계 · ${spec.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF12345B),
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        spec.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF294966),
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      cleared
                          ? Icons.check_circle_rounded
                          : current
                          ? Icons.play_circle_fill_rounded
                          : Icons.lock_outline_rounded,
                      color: accent,
                    ),
                    Text(
                      status,
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
