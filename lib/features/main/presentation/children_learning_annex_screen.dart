import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_lab_entry_screen.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/features/main/data/annex_path_progress.dart';
import 'package:morpheusmath/features/main/presentation/annex_level_play_screen.dart';
import 'package:morpheusmath/features/main/presentation/annex_path_map_screen.dart';
import 'package:morpheusmath/features/main/presentation/toddler_play_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/annex_notebook_chrome.dart';

/// 별관 학습소 허브 (시안 1).
///
/// 일반 사용자에게는 공사중 화면을 유지하고, 기존 관리자 계정은
/// 별도 동작 없이 새 허브(오늘의 놀이 · 한글 길 · 숫자 길)를 확인한다.
class ChildrenLearningAnnexScreen extends StatefulWidget {
  const ChildrenLearningAnnexScreen({super.key});

  @override
  State<ChildrenLearningAnnexScreen> createState() =>
      _ChildrenLearningAnnexScreenState();
}

class _ChildrenLearningAnnexScreenState
    extends State<ChildrenLearningAnnexScreen> {
  // 인증 결과가 확인되기 전에도 공사중 화면을 유지한다.
  bool _isDeveloper = false;
  AnnexPathProgress? _progress;

  @override
  void initState() {
    super.initState();
    _loadDeveloperAccess();
    _loadProgress();
  }

  Future<void> _loadDeveloperAccess() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allowed = AdminConfig.isAdminFromPrefs(prefs);
      if (!mounted) return;
      setState(() => _isDeveloper = allowed);
    } catch (_) {
      // 권한을 확인할 수 없으면 일반 사용자 화면을 유지한다.
    }
  }

  Future<void> _loadProgress() async {
    try {
      final progress = await AnnexPathProgress.load();
      if (!mounted) return;
      setState(() => _progress = progress);
    } catch (_) {}
  }

  void _goMain() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(AppRoutes.main);
    }
  }

  Future<void> _openPath(AnnexPathKind path) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AnnexPathMapScreen(path: path)),
    );
    await _loadProgress();
  }

  Future<void> _openToday() async {
    final progress = _progress ?? await AnnexPathProgress.load();
    if (!mounted) return;
    final plan = progress.todayPlan();
    if (plan.allCompleted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ElemKoLabEntryScreen()),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnnexLevelPlayScreen(
          path: plan.path,
          level: plan.level,
          initialStep: plan.initialStep,
          onSwitchOtherPath: () => _openPath(
            plan.path == AnnexPathKind.hangul
                ? AnnexPathKind.number
                : AnnexPathKind.hangul,
          ),
        ),
      ),
    );
    await _loadProgress();
  }

  Future<void> _openToddler(ToddlerPlayMode mode) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ToddlerPlayScreen(initialMode: mode),
      ),
    );
    await _loadProgress();
  }

  Future<void> _openGrade12Vocab() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const KoreanVocabularyTreeScreen(
          scope: KoreanVocabularyScope.elementary,
          initialGrade12: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goMain();
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AnnexTheme.paper,
      appBar: AppBar(
        title: const Text('별관 학습소'),
        centerTitle: true,
        backgroundColor: AnnexTheme.paper,
        foregroundColor: AnnexTheme.ink,
        iconTheme: const IconThemeData(color: AnnexTheme.ink),
        titleTextStyle: const TextStyle(
          color: AnnexTheme.ink,
          fontSize: 21,
          fontWeight: FontWeight.w900,
        ),
        elevation: 0,
        leading: Center(
          child: AnnexBarIconButton(
            key: const Key('annex-home-back'),
            icon: Icons.chevron_left_rounded,
            tooltip: '메인 로비로 돌아가기',
            onPressed: _goMain,
          ),
        ),
        actions: [
          const AnnexChoiceFontControls(),
          IconButton(
            tooltip: '설정',
            onPressed: () => showElementarySoundSettings(context),
            icon: const Icon(Icons.volume_up_rounded, color: AnnexTheme.ink),
          ),
        ],
      ),
      body: _isDeveloper
          ? _buildAnnexBody(context)
          : _buildConstructionBody(context),
    );
  }

  Widget _buildConstructionBody(BuildContext context) {
    return AnnexNotebookBackground(
      child: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.construction_rounded,
                  key: Key('annex-construction-icon'),
                  size: 96,
                  color: Color(0xFFFB8C00),
                ),
                const SizedBox(height: 14),
                const Text(
                  '공사중이에요',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: AnnexTheme.ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '별관을 더 재미있게 만들고 있어요. 곧 만나요!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF455A64),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _goMain,
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('본관으로 돌아가기'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AnnexTheme.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnnexBody(BuildContext context) {
    final progress = _progress;
    final plan = progress?.todayPlan() ??
        const AnnexTodayPlan(
          path: AnnexPathKind.hangul,
          level: 1,
          initialStep: 0,
          allCompleted: false,
        );
    final hangulCleared = progress?.hangul.cleared ?? 0;
    final numberCleared = progress?.number.cleared ?? 0;

    return AnnexNotebookBackground(
      child: SafeArea(
        left: false,
        right: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 왼쪽: 오늘의 놀이 카드
              Expanded(
                flex: 28,
                child: _buildTodayColumn(plan),
              ),
              const SizedBox(width: 14),
              // 오른쪽: 한글 길 · 숫자 길 큰 카드 2장 + 아래 작은 놀이 묶음
              Expanded(
                flex: 72,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _buildHangulPathCard(hangulCleared),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildNumberPathCard(numberCleared),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildSmallPlayDock(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayColumn(AnnexTodayPlan plan) {
    final doneDots = (plan.initialStep + 1).clamp(1, 5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Material(
            color: AnnexTheme.creamBg,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              key: const Key('annex-card-today'),
              borderRadius: BorderRadius.circular(22),
              onTap: _openToday,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AnnexTheme.goldBorder, width: 3),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wb_sunny_rounded,
                        size: 38,
                        color: Color(0xFFF3B229),
                      ),
                      const SizedBox(height: 4),
                      const AnnexHorongiOwl(size: 86),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AnnexTheme.teal, width: 2.5),
                        ),
                        child: Text(
                          '${plan.level}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AnnexTheme.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < 5; i++)
                            Container(
                              width: 14,
                              height: 10,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: i < doneDots
                                    ? AnnexTheme.teal
                                    : const Color(0xFFD9D5CB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 96,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AnnexTheme.teal,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const _CardCaption(label: '오늘의 놀이', color: AnnexTheme.ink),
      ],
    );
  }

  Widget _buildHangulPathCard(int cleared) {
    final litStones = (cleared / 2).ceil().clamp(0, 5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Material(
            color: AnnexTheme.skyBg,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              key: const Key('annex-card-hangul-path'),
              borderRadius: BorderRadius.circular(22),
              onTap: () => _openPath(AnnexPathKind.hangul),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AnnexTheme.skyBorder, width: 3),
                ),
                padding: const EdgeInsets.all(12),
                child: Stack(
                  children: [
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _glyphBox('ㄱ', Colors.white, AnnexTheme.ink),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    '+',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: AnnexTheme.teal,
                                    ),
                                  ),
                                ),
                                _glyphBox('ㅏ', Colors.white, AnnexTheme.ink),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    '=',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: AnnexTheme.teal,
                                    ),
                                  ),
                                ),
                                _glyphBox(
                                  '가',
                                  const Color(0xFFFFECB3),
                                  const Color(0xFFC47A1E),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < 5; i++)
                                  Container(
                                    width: 34,
                                    height: 22,
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AnnexTheme.skyBorder,
                                        width: 2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: i < litStones
                                        ? const Icon(
                                            Icons.star_rounded,
                                            size: 16,
                                            color: AnnexTheme.goldStar,
                                          )
                                        : null,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.75),
                          border: Border.all(color: AnnexTheme.teal, width: 2.5),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '가',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AnnexTheme.teal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const _CardCaption(label: '한글 길', color: AnnexTheme.teal),
      ],
    );
  }

  Widget _buildNumberPathCard(int cleared) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Material(
            color: AnnexTheme.creamBg,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              key: const Key('annex-card-number-path'),
              borderRadius: BorderRadius.circular(22),
              onTap: () => _openPath(AnnexPathKind.number),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AnnexTheme.goldBorder, width: 3),
                ),
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < 5; i++)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3),
                                child: Icon(
                                  Icons.apple_rounded,
                                  size: 32,
                                  color: Color(0xFFDD403A),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var n = 1; n <= 5; n++)
                              Container(
                                width: 30,
                                height: 34,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFC99B42),
                                    width: 2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '$n',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF9C6615),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        AnnexTenFrame(
                          filled: cleared > 0 ? (cleared + 3).clamp(1, 10) : 7,
                          cellSize: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const _CardCaption(label: '숫자 길', color: Color(0xFF9C6615)),
      ],
    );
  }

  Widget _buildSmallPlayDock() {
    return Container(
      key: const Key('annex-small-play-dock'),
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDAD3C3), width: 2),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _dockButton(
              key: const Key('annex-btn-english'),
              tooltip: '영어 놀이',
              onTap: () => _openToddler(ToddlerPlayMode.english),
              child: const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFE53935),
                child: Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            _dockButton(
              key: const Key('annex-btn-creative'),
              tooltip: '창의 놀이',
              onTap: () => _openToddler(ToddlerPlayMode.creative),
              child: const Icon(
                Icons.palette_rounded,
                size: 32,
                color: Color(0xFFEF6C00),
              ),
            ),
            const SizedBox(width: 16),
            _dockButton(
              key: const Key('annex-btn-life'),
              tooltip: '생활습관 놀이',
              onTap: () => _openToddler(ToddlerPlayMode.life),
              child: const Icon(
                Icons.wash_rounded,
                size: 32,
                color: Color(0xFF2B8CBE),
              ),
            ),
            Container(
              width: 2,
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              color: const Color(0xFFDAD3C3),
            ),
            _dockButton(
              key: const Key('annex-btn-grade12-vocab'),
              tooltip: '1·2학년 어휘 (초등 어휘학습소)',
              externalBadge: true,
              onTap: _openGrade12Vocab,
              child: const Text(
                '나|비',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AnnexTheme.teal,
                ),
              ),
            ),
            const SizedBox(width: 16),
            _dockButton(
              key: const Key('annex-btn-review'),
              tooltip: '복습 카드',
              externalBadge: true,
              onTap: () => _openToddler(ToddlerPlayMode.review),
              child: const Icon(
                Icons.replay_circle_filled_rounded,
                size: 34,
                color: AnnexTheme.teal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dockButton({
    required Key key,
    required String tooltip,
    required VoidCallback onTap,
    required Widget child,
    bool externalBadge = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          key: key,
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: AnnexTheme.teal, width: 2.5),
                ),
                alignment: Alignment.center,
                child: child,
              ),
              if (externalBadge)
                const Positioned(
                  top: -3,
                  right: -3,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: AnnexTheme.teal,
                    child: Icon(
                      Icons.arrow_upward_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glyphBox(String text, Color bg, Color fg) {
    return Container(
      width: 54,
      height: 58,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AnnexTheme.teal, width: 2.5),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: fg,
        ),
      ),
    );
  }
}

class _CardCaption extends StatelessWidget {
  const _CardCaption({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ),
    );
  }
}