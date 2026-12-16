import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/star_shortage_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_layout.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/english_grammar/presentation/grammar_word_export.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 문법학습소 레벨 맵 — 잉크·노트·영문법 아카데미 미학.
/// 가로 스크롤 · 카드/잉크스탬프 노드 · 3탭 구간 · 순차 해금 · 관리자 전체 해금 · 별 표시.
/// (게임플레이·해금·별·이론/연습 라우팅·Word보내기 훅은 유지, 비주얼 크롬만 교체)
class GrammarTrainingScreen extends ConsumerStatefulWidget {
  const GrammarTrainingScreen({super.key});

  @override
  ConsumerState<GrammarTrainingScreen> createState() =>
      _GrammarTrainingScreenState();
}

class _GrammarTrainingScreenState extends ConsumerState<GrammarTrainingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _paperPulseController;
  late final AnimationController _pathRevealController;
  late final AnimationController _nodePopController;
  late final ScrollController _scrollController;

  var _pathUnlockedFloor = 0;
  var _pathSegmentT = 1.0;
  int? _poppingIndex;
  var _scoresReady = false;
  var _unlockAnimRunning = false;
  var _prevFrontier = 0;
  String? _lastLevelId;
  GrammarMapTab _tab = GrammarMapTab.sentenceCore;

  List<GrammarLevel> get _allLevels => grammarBasicUnit1Levels;

  List<GrammarLevel> get _levels => _tab.slice(_allLevels);

  GrammarMapLayout get _geom => GrammarMapLayout(_levels);

  List<GrammarLevel> get _mainLevels => _levels
      .where((l) => l.branchFromUnitIndex == null)
      .toList(growable: false);

  int _mainOrderOf(GrammarLevel level) =>
      _mainLevels.indexWhere((l) => l.id == level.id);

  int _fullIndexOf(GrammarLevel level) =>
      _levels.indexWhere((l) => l.id == level.id);

  int _mainOrderFromFrontierFull(int fullIndex) {
    if (_mainLevels.isEmpty) return 0;
    final tabStart = _tab.startIndex(_allLevels);
    final tabEnd = _tab.endIndexInclusive(_allLevels);
    if (fullIndex > tabEnd) {
      return _mainLevels.length - 1;
    }
    if (fullIndex < tabStart) return 0;
    if (fullIndex < 0 || fullIndex >= _allLevels.length) return 0;
    final level = _allLevels[fullIndex];
    if (level.branchFromUnitIndex != null) {
      // 가지 노드 프론티어면 앵커 이후 메인 진행은 유지 — 탭 내 해금 바닥은 메인 기준
      return _pathUnlockedFloor;
    }
    final mo = _mainOrderOf(level);
    return mo < 0 ? 0 : mo;
  }

  int _fullIndexForMainOrder(int mainOrder) {
    if (_mainLevels.isEmpty) return 0;
    final mo = mainOrder.clamp(0, _mainLevels.length - 1);
    return _fullIndexOf(_mainLevels[mo]);
  }

  @override
  void initState() {
    super.initState();
    _paperPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _pathRevealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );
    _nodePopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _pathRevealController.addListener(() {
      if (!mounted || !_unlockAnimRunning) return;
      setState(() {
        _pathSegmentT = Curves.easeInOutCubic.transform(
          _pathRevealController.value,
        );
      });
    });
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshProgress());
  }

  @override
  void dispose() {
    _paperPulseController.dispose();
    _pathRevealController.dispose();
    _nodePopController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshProgress({bool playUnlock = true}) async {
    final repo = ref.read(grammarScoreRepositoryProvider);
    final frontierFull = repo.frontierIndex();
    final frontierMain = _mainOrderFromFrontierFull(frontierFull);
    final lastId = repo.lastLevelId();
    if (!_scoresReady) {
      setState(() {
        _scoresReady = true;
        _pathUnlockedFloor = frontierMain;
        _pathSegmentT = 1.0;
        _prevFrontier = frontierMain;
        _poppingIndex = null;
        _lastLevelId = lastId;
      });
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToIndex(_resumeIndex),
      );
      return;
    }

    if (playUnlock && frontierMain > _prevFrontier && !_unlockAnimRunning) {
      setState(() => _lastLevelId = lastId);
      await _playUnlockSequence(_prevFrontier, frontierMain);
    } else {
      setState(() {
        _pathUnlockedFloor = frontierMain;
        _pathSegmentT = 1.0;
        _poppingIndex = null;
        _prevFrontier = frontierMain;
        _lastLevelId = lastId;
      });
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToIndex(_resumeIndex),
      );
    }
  }

  Future<void> _playUnlockSequence(int fromMain, int toMain) async {
    if (_unlockAnimRunning) return;
    _unlockAnimRunning = true;
    setState(() {
      _pathUnlockedFloor = fromMain;
      _pathSegmentT = 0;
      _poppingIndex = null;
    });

    for (var next = fromMain + 1; next <= toMain; next++) {
      if (!mounted) break;
      final nextFull = _fullIndexForMainOrder(next);
      setState(() {
        _pathUnlockedFloor = next - 1;
        _pathSegmentT = 0;
        _poppingIndex = nextFull;
      });
      _scrollToIndex(nextFull, animate: true);
      _pathRevealController.reset();
      await _pathRevealController.forward();
      if (!mounted) break;
      setState(() {
        _pathUnlockedFloor = next;
        _pathSegmentT = 1.0;
      });
      _nodePopController.reset();
      await _nodePopController.forward();
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }

    if (mounted) {
      setState(() {
        _poppingIndex = null;
        _unlockAnimRunning = false;
        _prevFrontier = toMain;
      });
    } else {
      _unlockAnimRunning = false;
    }
  }

  /// 이 탭의 트리 이용권(통합사회와 같은 구조): 모든 단원이 순서 없이 열린다.
  bool get _passOwned =>
      ref.read(lessonMasteryStoreProvider).ownsEnglishTree(_tab);

  double get _pathUnlockedVisual {
    final maxI = (_mainLevels.length - 1).toDouble().clamp(0.0, 99.0);
    if (_passOwned) return maxI;
    if (_pathSegmentT >= 1.0 || _pathUnlockedFloor >= _mainLevels.length - 1) {
      return _pathUnlockedFloor.toDouble().clamp(0.0, maxI);
    }
    return (_pathUnlockedFloor + _pathSegmentT).clamp(0.0, maxI);
  }

  int _fullIndexOfTabIndex(int index) {
    if (index < 0 || index >= _levels.length) return -1;
    return _allLevels.indexWhere((l) => l.id == _levels[index].id);
  }

  bool _isUnlocked(int index) {
    final repo = ref.read(grammarScoreRepositoryProvider);
    final full = _fullIndexOfTabIndex(index);
    if (full < 0) return false;
    if (_passOwned) return true;
    if (_unlockAnimRunning) {
      if (index == _poppingIndex && _pathSegmentT >= 0.88) return true;
      final level = _levels[index];
      if (level.branchFromUnitIndex != null) {
        return repo.isLevelUnlocked(full);
      }
      final mainOrder = _mainOrderOf(level);
      if (mainOrder >= 0 && mainOrder <= _pathUnlockedFloor) {
        return repo.isLevelUnlocked(full);
      }
      return false;
    }
    return repo.isLevelUnlocked(full);
  }

  int get _resumeIndex {
    final last = _lastLevelId;
    if (last != null) {
      final i = _levels.indexWhere((l) => l.id == last);
      if (i >= 0) return i;
    }
    final full = ref.read(grammarScoreRepositoryProvider).frontierIndex();
    if (full >= 0 && full < _allLevels.length) {
      final i = _levels.indexWhere((l) => l.id == _allLevels[full].id);
      if (i >= 0) return i;
    }
    for (var i = _levels.length - 1; i >= 0; i--) {
      if (_isUnlocked(i)) return i;
    }
    return 0;
  }

  GrammarLevel? get _resumeLevel {
    if (_levels.isEmpty) return null;
    final i = _resumeIndex.clamp(0, _levels.length - 1);
    return _levels[i];
  }

  void _scrollToIndex(int index, {bool animate = false, int attempt = 0}) {
    if (!mounted) return;
    if (!_scrollController.hasClients) {
      if (attempt < 8) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToIndex(index, animate: animate, attempt: attempt + 1),
        );
      }
      return;
    }
    final x = _geom.nodeCenter(index, 400).dx;
    final viewport = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final desired = x - viewport * 0.42;
    if (desired > 4 && maxScroll < 4 && attempt < 8) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToIndex(index, animate: animate, attempt: attempt + 1),
      );
      return;
    }
    final targetOffset = desired.clamp(0.0, maxScroll);
    if (animate) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(targetOffset);
    }
  }

  double _nodeXForMainIndex(int mainIndex) => _geom.mainX(mainIndex);

  double _nodeYForMainIndex(int mainIndex, double height) =>
      _geom.spineY(height);

  double _nodeXForIndex(int index, double height) =>
      _geom.nodeCenter(index, height).dx;

  double _nodeYForIndex(int index, double height) =>
      _geom.nodeCenter(index, height).dy;

  double get _mapWidth => _geom.mapWidth;

  List<List<Offset>> _spurPaths(double height) => _geom.spurPaths(height);

  List<bool> _spurUnlockedFlags() {
    final byAnchor = <int, List<int>>{};
    for (var i = 0; i < _levels.length; i++) {
      final b = _levels[i].branchFromUnitIndex;
      if (b == null) continue;
      byAnchor.putIfAbsent(b, () => <int>[]).add(i);
    }
    return byAnchor.values
        .map((idxs) => idxs.isNotEmpty && _isUnlocked(idxs.first))
        .toList(growable: false);
  }

  Future<void> _openLevel(int index) async {
    if (!_isUnlocked(index)) return;
    final level = _levels[index];
    await ref.read(grammarScoreRepositoryProvider).setLastLevelId(level.id);
    if (!mounted) return;
    setState(() => _lastLevelId = level.id);
    final path = level.isTheory
        ? '${AppRoutes.grammarTraining}/theory?levelId=${level.id}'
        : '${AppRoutes.grammarTraining}/practice?levelId=${level.id}';
    await context.push(path);
    if (mounted) await _refreshProgress(playUnlock: true);
  }

  Future<void> _showLevelPopup(int index) async {
    final level = _levels[index];
    final unlocked = _isUnlocked(index);
    final repo = ref.read(grammarScoreRepositoryProvider);
    final stars = repo.starsForLevel(level.id);
    final score = repo.getAllBestRecords()[level.id];

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '레벨 입장',
      barrierColor: const Color(0xFF1A2744).withValues(alpha: 0.42),
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
          child: _GrammarLevelEntryCard(
            level: level,
            unlocked: unlocked,
            stars: stars,
            score: score,
            onWord: () =>
                showGrammarUnitWordDialog(ctx, ref: ref, levelId: level.id),
            onStart: unlocked
                ? () {
                    Navigator.pop(ctx);
                    _openLevel(index);
                  }
                : null,
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final pop = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.82, end: 1.0).animate(pop),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _buySelectedTree() async {
    final store = ref.read(lessonMasteryStoreProvider);
    final tab = _tab;
    final cost = tab.treePassRedCost;
    if (store.ownsEnglishTree(tab)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${tab.labelKo} 학습 자유이용권을 이용 중입니다.')),
        );
      }
      return;
    }
    // await 뒤에 화면이 닫혀도 업로드가 되도록 미리 잡아 둔다.
    final sync = ref.read(cloudSyncServiceProvider);
    final red = ref.read(gamificationRepositoryProvider).redStars;
    var wantsRecharge = false;
    final buy = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${tab.labelKo} 학습 자유이용권'),
        content: Text(
          '만능별 $cost개로 이 트리의 이용권을 엽니다.\n'
          '처음 2개 단원은 무료이며, 이용권을 열면 이 트리의 모든 단원이 순서 없이 열리고 '
          '개념·연습 입장 비용도 면제됩니다.\n\n'
          '현재 만능별: $red개',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('취소'),
          ),
          if (red < cost)
            TextButton(
              key: const ValueKey('grammar-tree-recharge'),
              onPressed: () {
                wantsRecharge = true;
                Navigator.pop(ctx, false);
              },
              child: const Text('만능별 충전 · 교환'),
            ),
          FilledButton(
            onPressed: red >= cost ? () => Navigator.pop(ctx, true) : null,
            child: Text('만능별 $cost개로 열기'),
          ),
        ],
      ),
    );
    if (wantsRecharge && mounted) {
      final filled = await showStarShortageSheet(
        context: context,
        ref: ref,
        kind: StarKind.red,
        needed: cost,
      );
      if (filled && mounted) await _buySelectedTree();
      return;
    }
    if (buy != true || !mounted) return;
    final ok = await store.purchaseEnglishTree(
      tab,
      ref.read(gamificationRepositoryProvider),
    );
    if (ok) sync.pushTreePasses().ignore();
    if (!mounted) return;
    ref.invalidate(gamificationRepositoryProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? '${tab.labelKo} 학습 자유이용권을 열었습니다.' : '만능별이 부족합니다.'),
      ),
    );
    if (ok) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(grammarScoreRepositoryProvider);
    final totalStars = repo.totalStars();
    final frontier = repo.frontierIndex();

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomEnglish);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F1E5),
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _paperPulseController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _NotebookMapBackdropPainter(
                    progress: _paperPulseController.value,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GrammarMapHeader(
                    title: l10n.mainGrammar,
                    totalStars: totalStars,
                    onBack: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.classroomEnglish);
                      }
                    },
                    onWordTap: () =>
                        showGrammarMapWordPicker(context, ref: ref),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Builder(
                          builder: (context) {
                            final owned = ref
                                .watch(lessonMasteryStoreProvider)
                                .ownsEnglishTree(_tab);
                            return TextButton(
                              key: const ValueKey('english-grammar-tree-buy'),
                              onPressed: _buySelectedTree,
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF2F3A6A),
                                backgroundColor: const Color(0xFFF0E6D4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 7,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                owned ? '이용권 이용 중' : '학습 자유이용권',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 6),
                        const WalletStarAppBarAction(),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final tab in GrammarMapTab.values) ...[
                              if (tab != GrammarMapTab.values.first)
                                const SizedBox(width: 6),
                              _GrammarTabChip(
                                label: tab.labelKo,
                                selected: _tab == tab,
                                onTap: () {
                                  if (_tab == tab) return;
                                  setState(() => _tab = tab);
                                  final fm = _mainOrderFromFrontierFull(
                                    repo.frontierIndex(),
                                  );
                                  setState(() {
                                    _pathUnlockedFloor = fm;
                                    _pathSegmentT = 1.0;
                                    _unlockAnimRunning = false;
                                    _prevFrontier = fm;
                                  });
                                  WidgetsBinding.instance.addPostFrameCallback(
                                    (_) => _scrollToIndex(_resumeIndex),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_scoresReady && _resumeLevel != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 12, 2),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _LastStudyChip(
                          caption: _lastLevelId != null ? '이어서' : '다음',
                          title: _resumeLevel!.titleKo,
                          onTap: () => _scrollToIndex(_resumeIndex),
                        ),
                      ),
                    ),
                  Expanded(
                    child: !_scoresReady
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF64B5F6),
                            ),
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final height = math.max(
                                constraints.maxHeight,
                                320.0,
                              );
                              final lastIndex = _resumeIndex;
                              return AnimatedBuilder(
                                animation: Listenable.merge([
                                  _pathRevealController,
                                  _nodePopController,
                                  _paperPulseController,
                                ]),
                                builder: (context, _) {
                                  return PannableMapViewport(
                                    horizontalController: _scrollController,
                                    horizontalPhysics: _unlockAnimRunning
                                        ? const NeverScrollableScrollPhysics()
                                        : const BouncingScrollPhysics(),
                                    child: SizedBox(
                                      width: _mapWidth,
                                      height: height,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          CustomPaint(
                                            size: Size(_mapWidth, height),
                                            painter: _GrammarPathPainter(
                                              nodeCount: _mainLevels.length,
                                              xForIndex: _nodeXForMainIndex,
                                              yForIndex: (i) =>
                                                  _nodeYForMainIndex(i, height),
                                              unlockedProgress:
                                                  _pathUnlockedVisual,
                                              spurPaths: _spurPaths(height),
                                              spurUnlocked:
                                                  _spurUnlockedFlags(),
                                              sparklePhase:
                                                  _pathRevealController.value,
                                              showSparkleHead:
                                                  _unlockAnimRunning &&
                                                  _pathSegmentT < 0.98,
                                            ),
                                          ),
                                          for (
                                            var i = 0;
                                            i < _levels.length;
                                            i++
                                          )
                                            Positioned(
                                              left:
                                                  _nodeXForIndex(i, height) -
                                                  GrammarMapLayout.nodeW / 2,
                                              top:
                                                  _nodeYForIndex(i, height) -
                                                  GrammarMapLayout.nodeH / 2,
                                              child: _GrammarLevelNode(
                                                index: i,
                                                level: _levels[i],
                                                title: _geom.unitNameInside(
                                                  _levels[i],
                                                ),
                                                unlocked: _isUnlocked(i),
                                                isCurrent:
                                                    _fullIndexOfTabIndex(i) ==
                                                    frontier,
                                                isResume: i == lastIndex,
                                                stars: repo.starsForLevel(
                                                  _levels[i].id,
                                                ),
                                                popProgress: i == _poppingIndex
                                                    ? Curves.elasticOut
                                                          .transform(
                                                            _nodePopController
                                                                .value,
                                                          )
                                                    : null,
                                                onTap: () => _showLevelPopup(i),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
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

class _GrammarLevelEntryCard extends StatelessWidget {
  const _GrammarLevelEntryCard({
    required this.level,
    required this.unlocked,
    required this.stars,
    required this.score,
    required this.onWord,
    required this.onStart,
  });

  final GrammarLevel level;
  final bool unlocked;
  final int stars;
  final GrammarBestRecord? score;
  final VoidCallback onWord;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxW = math.min(400.0, size.width - 44);
    final maxH = size.height * 0.78;
    final accent = level.isTheory
        ? const Color(0xFF2F3A6A)
        : const Color(0xFFC47A2C);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW, maxHeight: maxH),
      child: Material(
        color: const Color(0xFFFFF8EE),
        elevation: 10,
        shadowColor: accent.withValues(alpha: 0.28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: accent.withValues(alpha: 0.55), width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    level.isTheory ? Icons.menu_book_rounded : Icons.edit_note,
                    color: accent,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      level.titleKo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1A2744),
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  GrammarWordSaveButton(compact: true, onPressed: onWord),
                  if (!unlocked)
                    const Padding(
                      padding: EdgeInsets.only(left: 4, right: 6),
                      child: Icon(
                        Icons.lock_rounded,
                        color: Color(0x661A2744),
                        size: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: (maxH - 156).clamp(96.0, maxH),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        level.subtitleKo,
                        style: TextStyle(
                          color: const Color(
                            0xFF1A2744,
                          ).withValues(alpha: 0.62),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        level.goalKo,
                        style: TextStyle(
                          color: const Color(
                            0xFF1A2744,
                          ).withValues(alpha: 0.78),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      if (level.isPractice && score != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          '최고 ${score!.score}점 · ${score!.correct}/${score!.total}',
                          style: const TextStyle(
                            color: Color(0xFFFFD54F),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      if (stars > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (var i = 0; i < 3; i++)
                              Icon(
                                i < stars
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: i < stars
                                    ? const Color(0xFFFFD54F)
                                    : const Color(0x442C2416),
                                size: 20,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilledButton(
                  onPressed: onStart,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2F3A6A),
                    disabledBackgroundColor: const Color(0x332F3A6A),
                    foregroundColor: const Color(0xFFFFF8EE),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    minimumSize: const Size.fromHeight(58),
                  ),
                  child: Text(
                    unlocked
                        ? (level.isTheory ? '내용 학습 시작' : '연습 시작')
                        : '이전 단계를 먼저 클리어하세요.',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrammarMapHeader extends StatelessWidget {
  const _GrammarMapHeader({
    required this.title,
    required this.totalStars,
    required this.onBack,
    required this.onWordTap,
    this.trailing,
  });

  final String title;
  final int totalStars;
  final VoidCallback onBack;
  final VoidCallback onWordTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1A2744);
    const cream = Color(0xFFFFF8EE);
    const amber = Color(0xFFC47A2C);
    const indigo = Color(0xFF2F3A6A);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: indigo.withValues(alpha: 0.55), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: ink.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 8, 2),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                color: ink,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF0E6D4),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      'English Grammar Academy · 노트',
                      style: TextStyle(
                        color: ink.withValues(alpha: 0.55),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '워드 받기',
                onPressed: onWordTap,
                icon: const Icon(Icons.description_outlined),
                color: indigo,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF0E6D4),
                ),
              ),
              const SizedBox(width: 6),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D6),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: amber.withValues(alpha: 0.65)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 16, color: amber),
                      const SizedBox(width: 4),
                      Text(
                        '$totalStars',
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 6), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class _GrammarTabChip extends StatelessWidget {
  const _GrammarTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF1A2744);
    const indigo = Color(0xFF2F3A6A);
    return Material(
      color: selected ? const Color(0xFFE8E0CF) : const Color(0xFFFFF8EE),
      borderRadius: BorderRadius.circular(10),
      elevation: selected ? 1.5 : 0,
      shadowColor: ink.withValues(alpha: 0.18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? indigo : ink.withValues(alpha: 0.35),
              width: selected ? 1.6 : 1.1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? indigo : ink.withValues(alpha: 0.78),
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _LastStudyChip extends StatelessWidget {
  const _LastStudyChip({
    required this.caption,
    required this.title,
    required this.onTap,
  });

  final String caption;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8EE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF2F3A6A).withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A2744).withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bookmark_rounded,
                  color: Color(0xFFC47A2C),
                  size: 15,
                ),
                const SizedBox(width: 5),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 128),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        caption,
                        style: const TextStyle(
                          color: Color(0xFFC47A2C),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF1A2744),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ],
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

class _GrammarLevelNode extends StatelessWidget {
  const _GrammarLevelNode({
    required this.index,
    required this.level,
    required this.title,
    required this.unlocked,
    required this.isCurrent,
    required this.isResume,
    required this.stars,
    required this.onTap,
    this.popProgress,
  });

  final int index;
  final GrammarLevel level;
  final String title;
  final bool unlocked;
  final bool isCurrent;
  final bool isResume;
  final int stars;
  final VoidCallback onTap;
  final double? popProgress;

  @override
  Widget build(BuildContext context) {
    final isTheory = level.isTheory;
    final seal = isTheory
        ? const Color(0xFF2F3A6A) // indigo ink
        : const Color(0xFFC47A2C); // amber wax
    final accent = !unlocked ? const Color(0xFF9A9184) : seal;
    final pop = popProgress;
    final scale = pop == null ? 1.0 : (0.35 + 0.65 * pop).clamp(0.35, 1.15);
    const w = GrammarMapLayout.nodeW;
    const h = GrammarMapLayout.nodeH;
    final radius = BorderRadius.circular(14);
    final borderColor = isCurrent || (pop != null && pop > 0.5)
        ? const Color(0xFFC47A2C)
        : isResume
        ? const Color(0xFF2F3A6A)
        : accent.withValues(alpha: unlocked ? 0.95 : 0.45);

    return SizedBox(
      width: w,
      height: h + GrammarMapLayout.starsBelow,
      child: Column(
        children: [
          Transform.scale(
            scale: scale,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: w,
                  height: h,
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: unlocked
                        ? (stars > 0
                              ? const Color(0xFFFFF1D6) // amber seal cleared
                              : const Color(0xFFFFF8EE))
                        : const Color(0xFFE8E2D6), // muted gray paper
                    border: Border.all(
                      color: borderColor,
                      width: isCurrent || isResume || (pop != null && pop > 0.5)
                          ? 2.2
                          : 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: seal.withValues(alpha: unlocked ? 0.16 : 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                      if (isCurrent || (pop != null && pop > 0.4))
                        BoxShadow(
                          color: const Color(
                            0xFFC47A2C,
                          ).withValues(alpha: 0.28 + 0.18 * (pop ?? 1)),
                          blurRadius: 12,
                          spreadRadius: 0.5,
                        ),
                    ],
                  ),
                  child: unlocked
                      ? Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isTheory
                                      ? Icons.menu_book_rounded
                                      : Icons.edit_note_rounded,
                                  color: seal.withValues(alpha: 0.95),
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isTheory ? '내용' : '연습',
                                  style: TextStyle(
                                    color: seal.withValues(alpha: 0.92),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    height: 1,
                                  ),
                                ),
                                const Spacer(),
                                if (pop != null && pop > 0.55)
                                  Opacity(
                                    opacity: ((pop - 0.55) / 0.45).clamp(
                                      0.0,
                                      1.0,
                                    ),
                                    child: const Icon(
                                      Icons.auto_awesome,
                                      color: Color(0xFFC47A2C),
                                      size: 13,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: GrammarMapLayout.nodeW - 20,
                                    ),
                                    child: Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFF1A2744),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Center(
                          child: Icon(
                            Icons.lock_rounded,
                            color: Color(0x669A9184),
                            size: 22,
                          ),
                        ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: GrammarMapLayout.starsBelow,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                    color: i < stars
                        ? const Color(0xFFC47A2C)
                        : const Color(0xFF1A2744).withValues(alpha: 0.22),
                    size: 12,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GrammarPathPainter extends CustomPainter {
  _GrammarPathPainter({
    required this.nodeCount,
    required this.xForIndex,
    required this.yForIndex,
    required this.unlockedProgress,
    this.spurPaths = const [],
    this.spurUnlocked = const [],
    this.sparklePhase = 0,
    this.showSparkleHead = false,
  });

  final int nodeCount;
  final double Function(int index) xForIndex;
  final double Function(int index) yForIndex;
  final double unlockedProgress;
  final List<List<Offset>> spurPaths;
  final List<bool> spurUnlocked;
  final double sparklePhase;
  final bool showSparkleHead;

  Offset _point(int i) => Offset(xForIndex(i), yForIndex(i));

  Path _polylinePath(List<Offset> pts) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    return path;
  }

  Path _buildUnlockedPath() {
    if (nodeCount <= 0) return Path();
    final maxI = (nodeCount - 1).toDouble();
    final progress = unlockedProgress.clamp(0.0, maxI);
    final full = progress.floor().clamp(0, nodeCount - 1);
    final frac = (progress - full).clamp(0.0, 1.0);
    final path = Path();
    for (var i = 0; i <= full; i++) {
      final point = _point(i);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    if (full < nodeCount - 1 && frac > 0) {
      final previous = _point(full);
      final next = _point(full + 1);
      path.lineTo(
        previous.dx + (next.dx - previous.dx) * frac,
        previous.dy + (next.dy - previous.dy) * frac,
      );
    }
    return path;
  }

  Offset? _headPosition() {
    if (nodeCount <= 0) return null;
    final maxI = (nodeCount - 1).toDouble();
    final progress = unlockedProgress.clamp(0.0, maxI);
    final full = progress.floor().clamp(0, nodeCount - 1);
    final frac = (progress - full).clamp(0.0, 1.0);
    if (full >= nodeCount - 1 || frac <= 0) return _point(full);
    final previous = _point(full);
    final next = _point(full + 1);
    return Offset(
      previous.dx + (next.dx - previous.dx) * frac,
      previous.dy + (next.dy - previous.dy) * frac,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCount <= 0) return;

    final fullPath = Path();
    for (var i = 0; i < nodeCount; i++) {
      final point = _point(i);
      if (i == 0) {
        fullPath.moveTo(point.dx, point.dy);
      } else {
        fullPath.lineTo(point.dx, point.dy);
      }
    }

    // Locked trail: light gray ink wash.
    canvas.drawPath(
      fullPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF9A9184).withValues(alpha: 0.28),
    );
    canvas.drawPath(
      fullPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF6E665A).withValues(alpha: 0.22),
    );

    // Fountain-pen ink stroke with slight pressure (outer soft + core).
    final unlockedPath = _buildUnlockedPath();
    canvas.drawPath(
      unlockedPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF2F3A6A).withValues(alpha: 0.22),
    );
    canvas.drawPath(
      unlockedPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF1A2744), Color(0xFF2F3A6A), Color(0xFF3F4F8A)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    // Thin amber highlight along the nib trail.
    canvas.drawPath(
      unlockedPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFC47A2C).withValues(alpha: 0.55),
    );

    // Ink blot at path tip (replaces sword blade).
    if (nodeCount > 0) {
      final tip = _point(nodeCount - 1);
      canvas.drawOval(
        Rect.fromCenter(center: tip.translate(14, 0), width: 18, height: 11),
        Paint()..color = const Color(0xFF2F3A6A).withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        tip.translate(20, -1),
        3.2,
        Paint()..color = const Color(0xFF1A2744).withValues(alpha: 0.55),
      );
    }

    // Spurs: thinner ink branches.
    for (var s = 0; s < spurPaths.length; s++) {
      final pts = spurPaths[s];
      if (pts.length < 2) continue;
      final unlocked = s < spurUnlocked.length && spurUnlocked[s];
      final spurPath = _polylinePath(pts);
      canvas.drawPath(
        spurPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF9A9184).withValues(alpha: 0.3),
      );
      canvas.drawPath(
        spurPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = unlocked
              ? const Color(0xFF2F3A6A).withValues(alpha: 0.85)
              : const Color(0xFF9A9184).withValues(alpha: 0.4),
      );
    }

    if (showSparkleHead) {
      final head = _headPosition();
      if (head != null) {
        final pulse = 0.55 + 0.45 * math.sin(sparklePhase * math.pi * 2);
        canvas.drawCircle(
          head,
          7 + pulse * 4,
          Paint()
            ..color = const Color(0xFFC47A2C).withValues(alpha: 0.28 * pulse),
        );
        canvas.drawCircle(
          head,
          3.2,
          Paint()..color = const Color(0xFF2F3A6A).withValues(alpha: 0.92),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GrammarPathPainter oldDelegate) {
    return oldDelegate.unlockedProgress != unlockedProgress ||
        oldDelegate.nodeCount != nodeCount ||
        oldDelegate.sparklePhase != sparklePhase ||
        oldDelegate.showSparkleHead != showSparkleHead ||
        oldDelegate.spurPaths != spurPaths ||
        oldDelegate.spurUnlocked != spurUnlocked;
  }
}

class _NotebookMapBackdropPainter extends CustomPainter {
  _NotebookMapBackdropPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Parchment / cream paper base.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFFFFF8EE),
            Color(0xFFF7F1E5),
            Color(0xFFF0E6D4),
          ],
        ).createShader(rect),
    );

    // Soft ruled notebook lines.
    final rulePaint = Paint()
      ..color = const Color(0xFF2F3A6A).withValues(alpha: 0.07)
      ..strokeWidth = 1;
    const spacing = 28.0;
    final y0 = 18.0 + math.sin(progress * math.pi * 2) * 0.6;
    for (var y = y0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
    }
    // Left margin guide (faint red-sepia).
    canvas.drawLine(
      Offset(size.width * 0.06, 0),
      Offset(size.width * 0.06, size.height),
      Paint()
        ..color = const Color(0xFFC47A2C).withValues(alpha: 0.12)
        ..strokeWidth = 1.2,
    );

    // Soft vignette.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.15,
          colors: [
            const Color(0x00F7F1E5),
            const Color(0xFF1A2744).withValues(alpha: 0.07),
          ],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );

    // Faint ink blot accents (slow pulse).
    final blot = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    final pulse = 0.85 + 0.15 * math.sin(progress * math.pi * 2);
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.22),
      38 * pulse,
      blot..color = const Color(0xFF2F3A6A).withValues(alpha: 0.05),
    );
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.72),
      26,
      blot..color = const Color(0xFFC47A2C).withValues(alpha: 0.045),
    );

    // Subtle paper grain (seeded speckles).
    final random = math.Random(37);
    for (var i = 0; i < 90; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(
        Offset(x, y),
        0.4 + random.nextDouble() * 0.9,
        Paint()
          ..color = const Color(
            0xFF1A2744,
          ).withValues(alpha: 0.03 + random.nextDouble() * 0.04),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NotebookMapBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
