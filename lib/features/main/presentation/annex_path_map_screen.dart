import 'package:flutter/material.dart';

import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_lab_entry_screen.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/main/data/annex_path_curriculum.dart';
import 'package:morpheusmath/features/main/data/annex_path_progress.dart';
import 'package:morpheusmath/features/main/presentation/annex_level_play_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/annex_notebook_chrome.dart';
import 'package:morpheusmath/features/math_training/presentation/early_math_skip_count_screen.dart';

/// 별관 한글 길(Lv.1~10) · 숫자 길(Lv.1~7) S자 징검다리 레벨 선택 화면 (시안 2).
///
/// 노랑별 75개 열기 버튼 없이 정답률 80% 이상 통과로 다음 레벨이 열린다.
class AnnexPathMapScreen extends StatefulWidget {
  const AnnexPathMapScreen({
    super.key,
    required this.path,
  });

  final AnnexPathKind path;

  @override
  State<AnnexPathMapScreen> createState() => _AnnexPathMapScreenState();
}

class _AnnexPathMapScreenState extends State<AnnexPathMapScreen> {
  AnnexPathProgress? _progress;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final progress = await AnnexPathProgress.load();
    if (!mounted) return;
    setState(() => _progress = progress);
  }

  Future<void> _openLevel(int level) async {
    final state = _progress?.stateOf(widget.path);
    if (state != null && !state.isUnlocked(level)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lv.${level - 1}에서 80% 이상 맞히면 열려요!'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnnexLevelPlayScreen(
          path: widget.path,
          level: level,
          onSwitchOtherPath: _switchOtherPath,
        ),
      ),
    );
    await _reload();
  }

  Future<void> _openMiniBoss(int bossIndex) async {
    final state = _progress?.stateOf(widget.path);
    final requiredCleared = bossIndex == 1 ? 4 : 8;
    if (state != null && state.cleared < requiredCleared) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lv.$requiredCleared까지 통과하면 미니 보스가 열려요!'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnnexLevelPlayScreen(
          path: widget.path,
          level: requiredCleared,
          miniBossIndex: bossIndex,
          onSwitchOtherPath: _switchOtherPath,
        ),
      ),
    );
    await _reload();
  }

  void _switchOtherPath() {
    final other = widget.path == AnnexPathKind.hangul
        ? AnnexPathKind.number
        : AnnexPathKind.hangul;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => AnnexPathMapScreen(path: other)),
    );
  }

  void _openElemKo11() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ElemKoLabEntryScreen()),
    );
  }

  void _openSkipCount() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const EarlyMathSkipCountScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHangul = widget.path == AnnexPathKind.hangul;
    final title = isHangul ? '한글 길' : '숫자 길';
    final levels = AnnexPathCurriculum.levelsFor(widget.path);
    final state = _progress?.stateOf(widget.path);

    return Scaffold(
      backgroundColor: AnnexTheme.paper,
      appBar: AppBar(
        backgroundColor: AnnexTheme.paper,
        foregroundColor: AnnexTheme.ink,
        iconTheme: const IconThemeData(color: AnnexTheme.ink),
        titleTextStyle: const TextStyle(
          color: AnnexTheme.ink,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
        elevation: 0,
        centerTitle: true,
        leading: Center(
          child: AnnexBarIconButton(
            key: const Key('annex-map-back'),
            icon: Icons.chevron_left_rounded,
            tooltip: '별관 홈으로 돌아가기',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnnexBarIconButton(
              icon: Icons.volume_up_rounded,
              tooltip: '소리 설정',
              onPressed: () => showElementarySoundSettings(context),
            ),
          ),
        ],
      ),
      body: AnnexNotebookBackground(
        showBinderHoles: true,
        child: SafeArea(
          left: false,
          right: false,
          bottom: false,
          child: state == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(44, 14, 24, 24),
                  child: isHangul
                      ? _buildHangulSteppingTrail(levels, state)
                      : _buildNumberSteppingTrail(levels, state),
                ),
        ),
      ),
    );
  }

  /// 한글 길 10단계 S자 징검다리: 1→2→3→4 →(깃발1)→ 5←6←7←8 →(깃발2)→ 9→10→[1-1 표지판]
  Widget _buildHangulSteppingTrail(
    List<AnnexLevelSpec> levels,
    AnnexPathState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Row 1: 호롱이 + 1 → 2 → 3 → 4 + 미니 보스 1 깃발
        _buildTrailRow(
          leading: const Padding(
            padding: EdgeInsets.only(right: 10),
            child: AnnexHorongiOwl(size: 74),
          ),
          nodes: [levels[0], levels[1], levels[2], levels[3]],
          state: state,
          trailing: _buildBossFlag(1, unlocked: state.cleared >= 4),
        ),
        const SizedBox(height: 18),
        // Row 2 (오른쪽에서 왼쪽으로): 8 ← 7 ← 6 ← 5, 왼쪽 끝 미니 보스 2 깃발
        _buildTrailRow(
          leading: _buildBossFlag(2, unlocked: state.cleared >= 8),
          nodes: [levels[7], levels[6], levels[5], levels[4]],
          state: state,
        ),
        const SizedBox(height: 18),
        // Row 3: 9 → 10 → [📖 1-1 표지판]
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStone(levels[8], state),
            _pathConnector(),
            _buildStone(levels[9], state),
            _pathConnector(),
            _buildGrade11Signpost(highlighted: state.cleared >= 10),
          ],
        ),
      ],
    );
  }

  /// 숫자 길 7단계 S자 징검다리: 1→2→3→4 → 7←6←5 + 선택 놀이(뛰어세기)
  Widget _buildNumberSteppingTrail(
    List<AnnexLevelSpec> levels,
    AnnexPathState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTrailRow(
          leading: const Padding(
            padding: EdgeInsets.only(right: 10),
            child: AnnexHorongiOwl(size: 74),
          ),
          nodes: [levels[0], levels[1], levels[2], levels[3]],
          state: state,
        ),
        const SizedBox(height: 22),
        _buildTrailRow(
          leading: _buildOptionalSkipCountStone(),
          nodes: [levels[6], levels[5], levels[4]],
          state: state,
        ),
      ],
    );
  }

  Widget _buildTrailRow({
    Widget? leading,
    required List<AnnexLevelSpec> nodes,
    required AnnexPathState state,
    Widget? trailing,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ?leading,
          for (var i = 0; i < nodes.length; i++) ...[
            if (i > 0) _pathConnector(),
            _buildStone(nodes[i], state),
          ],
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing,
          ],
        ],
      ),
    );
  }

  Widget _pathConnector() {
    return Container(
      width: 34,
      height: 8,
      margin: const EdgeInsets.only(bottom: 24),
      color: AnnexTheme.pathLine,
    );
  }

  Widget _buildStone(AnnexLevelSpec spec, AnnexPathState state) {
    final unlocked = state.isUnlocked(spec.level);
    final cleared = state.isCleared(spec.level);
    final active = unlocked && !cleared && spec.level == state.openThrough;
    final stars = state.starsFor(spec.level);

    final fillColor = !unlocked
        ? AnnexTheme.lockedFill
        : active
        ? const Color(0xFFFFF3C4)
        : Colors.white;
    final borderColor = !unlocked
        ? const Color(0xFFB8B3A7)
        : active
        ? AnnexTheme.goldBorder
        : AnnexTheme.teal;
    final textColor = unlocked ? AnnexTheme.ink : AnnexTheme.lockedInk;

    return GestureDetector(
      key: Key('annex-path-node-${widget.path.name}-${spec.level}'),
      onTap: () => _openLevel(spec.level),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fillColor,
                  border: Border.all(color: borderColor, width: active ? 4.5 : 3.5),
                  boxShadow: active
                      ? const [
                          BoxShadow(
                            color: Color(0x55F2AA1D),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    spec.nodeLabel,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -4,
                left: -4,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: unlocked ? AnnexTheme.teal : AnnexTheme.lockedInk,
                  child: Text(
                    '${spec.level}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              if (!unlocked)
                const Positioned(
                  top: -2,
                  right: -2,
                  child: Icon(
                    Icons.lock_rounded,
                    size: 22,
                    color: Color(0xFF5D5B55),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var s = 0; s < 3; s++)
                Icon(
                  Icons.star_rounded,
                  size: 18,
                  color: s < stars ? AnnexTheme.goldStar : const Color(0xFFD6D1C5),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBossFlag(int bossIndex, {required bool unlocked}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Tooltip(
        message: '미니 보스 $bossIndex',
        child: InkWell(
          key: Key('annex-boss-flag-$bossIndex'),
          onTap: () => _openMiniBoss(bossIndex),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: unlocked ? const Color(0xFFFFF4E5) : const Color(0xFFEBE7DC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: unlocked ? const Color(0xFFD9653B) : AnnexTheme.pathLine,
                width: 2.5,
              ),
            ),
            child: Icon(
              Icons.flag_rounded,
              size: 26,
              color: unlocked ? const Color(0xFFD94A38) : AnnexTheme.lockedInk,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrade11Signpost({required bool highlighted}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Tooltip(
        message: '초등 국어학습소 1-1로 이어 가기',
        child: InkWell(
          key: const Key('annex-signpost-1-1'),
          onTap: _openElemKo11,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: highlighted ? const Color(0xFFFFF6DA) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF9E6B3B),
                width: 3,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded, size: 30, color: AnnexTheme.teal),
                SizedBox(width: 10),
                Text(
                  '1-1',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AnnexTheme.teal,
                  ),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_right_rounded, size: 30, color: Color(0xFF9E6B3B)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionalSkipCountStone() {
    return Padding(
      padding: const EdgeInsets.only(right: 14, bottom: 20),
      child: Tooltip(
        message: '선택 놀이 · 뛰어세기',
        child: InkWell(
          key: const Key('annex-optional-skip-count'),
          onTap: _openSkipCount,
          borderRadius: BorderRadius.circular(32),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EBFF),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFF8E6BD6), width: 2.5),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fast_forward_rounded, size: 20, color: Color(0xFF5D3BA8)),
                SizedBox(width: 4),
                Text(
                  '뛰어세기',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF5D3BA8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}