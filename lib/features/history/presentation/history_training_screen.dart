import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_map_eras.dart';
import 'package:morpheusmath/features/history/presentation/history_tree_node.dart';
import 'package:morpheusmath/features/history/presentation/history_wrong_note_screen.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_constellation.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

/// 역사학습소 맵. 중등한국사 / 고등한국사 두 트리.
class HistoryTrainingScreen extends ConsumerStatefulWidget {
  const HistoryTrainingScreen({super.key});

  @override
  ConsumerState<HistoryTrainingScreen> createState() =>
      _HistoryTrainingScreenState();
}

class _HistoryTrainingScreenState extends ConsumerState<HistoryTrainingScreen> {
  late final ScrollController _scrollController;

  static const _testerUnlockKey = 'history_tester_unlock';
  static const _eraKeyPrefix = 'history_map_era_';

  /// 노드 너비(112)보다 넉넉하게 잡아 개념·연습 노드와 단원명이 겹치지 않게 한다.
  static const double _nodeSpacing = 136;
  static const double _zoneGap = 120;
  static const double _pathAmplitude = 36;
  static const double _mapStartPadding = 76;
  static const double _mapEndPadding = 96;

  HistoryTree _tree = HistoryTree.foundation;
  HistoryMapEra? _era;

  HistoryMapEra get _currentEra => _era ?? _defaultEra(_tree);

  List<ScienceMapZone> get _zones {
    final ids = _tree.zoneIdsForMapEra(_currentEra);
    return [
      for (final zone in HistoryForest.zones)
        if (ids.contains(zone.id)) zone,
    ];
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 기록이 없으면 null.
  int? _bestStars(ScienceLevel level) {
    final store = ref.read(lessonMasteryStoreProvider);
    return store.bestStars(
      LessonTrack.history,
      lessonChapterKey(LessonTrack.history, level.id),
      level.isPractice ? LessonStage.practice : LessonStage.concept,
    );
  }

  List<ScienceLevel> get _orderedLevels => [
    for (final zone in _zones) ...zone.levels,
  ];

  bool _levelCleared(ScienceLevel level) {
    final stars = _bestStars(level);
    return stars != null && stars >= 2;
  }

  bool _isLevelUnlocked(ScienceLevel level, {required bool unlockAll}) {
    final prefs = ref.read(sharedPreferencesProvider);
    if (unlockAll ||
        ContentProgression.isDirectlyUnlocked(prefs, level.id) ||
        ref.read(lessonMasteryStoreProvider).ownsHistoryTreeForLevel(level.id)) {
      return true;
    }
    if (!level.playable) return false;
    final levels = _orderedLevels;
    final index = levels.indexWhere((item) => item.id == level.id);
    if (index <= 0) return index == 0;
    return ContentProgression.isUnlockedSkippingInactive(
      index: index,
      length: levels.length,
      unlockAll: false,
      isActive: (i) => levels[i].playable,
      isCleared: (i) => _levelCleared(levels[i]),
    );
  }

  /// 트리 순서에서 아직 기록이 없는 첫 단원.
  ScienceLevel? _nextUnfinished(HistoryTree tree) {
    final ids = tree.zoneIds;
    for (final zone in HistoryForest.zones) {
      if (!ids.contains(zone.id)) continue;
      for (final level in zone.levels) {
        if (_bestStars(level) == null) return level;
      }
    }
    return null;
  }

  /// 저장해 둔 시대 → 다음에 풀 단원의 시대 → 첫 시대.
  HistoryMapEra _defaultEra(HistoryTree tree) {
    final eras = tree.mapEras;
    final saved = ref
        .read(sharedPreferencesProvider)
        .getString('$_eraKeyPrefix${tree.name}');
    for (final era in eras) {
      if (era.name == saved) return era;
    }
    final next = _nextUnfinished(tree);
    if (next != null) {
      for (final zone in HistoryForest.zones) {
        if (zone.levels.contains(next)) {
          final era = historyMapEraOfZone(zone.id);
          if (era != null && eras.contains(era)) return era;
        }
      }
    }
    return eras.first;
  }

  bool get _passOwned =>
      ref.read(lessonMasteryStoreProvider).ownsHistoryTree(_tree);

  int get _passCost =>
      ref.read(lessonMasteryStoreProvider).historyTreeRedCost(_tree);

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _passPitch({required int cost, required int red}) {
    return '만능별 $cost개로 ${_tree.titleKo} 학습 자유이용권을 엽니다.\n'
        '이 트리의 문제를 이용할 때 하늘별이 차감되지 않습니다.\n'
        '처음 두 단원은 이용권 없이도 하늘별이 차감되지 않습니다.\n\n'
        '가지고 있는 만능별: $red개';
  }

  Future<void> _buyTree() async {
    final store = ref.read(lessonMasteryStoreProvider);
    if (store.ownsHistoryTree(_tree)) {
      _tell(
        '${_tree.titleKo} 학습 자유이용권을 이용 중이에요. '
        '문제를 이용할 때 하늘별이 차감되지 않습니다.',
      );
      return;
    }
    final cost = _passCost;
    final red = ref.read(gamificationRepositoryProvider).redStars;
    final buy = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1A140C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: LabChrome.cream.withValues(alpha: 0.35)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 440,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${_tree.titleKo} 학습 자유이용권',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      _passPitch(cost: cost, red: red),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: TextButton.styleFrom(
                          foregroundColor: LabChrome.cream,
                        ),
                        child: const Text('닫기'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('history-tree-confirm'),
                        onPressed: () => Navigator.pop(ctx, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF6D4C41),
                          foregroundColor: Colors.white,
                        ),
                        child: Text('만능별 $cost개로 열기'),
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
    if (buy != true || !mounted) return;
    var wallet = ref.read(gamificationRepositoryProvider);
    if (wallet.redStars < cost) {
      final filled = await WalletStarGate.ensureEnough(
        context: context,
        ref: ref,
        kind: StarKind.red,
        needed: cost,
      );
      if (!filled || !mounted) return;
      wallet = ref.read(gamificationRepositoryProvider);
    }
    final cloud = ref.read(cloudSyncServiceProvider);
    if (cloud.isCloudAvailable && !await cloud.isServerReachable()) {
      if (!mounted) return;
      final goOn = await _confirmOfflinePurchase();
      if (goOn != true || !mounted) return;
    }
    final ok = await store.purchaseHistoryTree(_tree, wallet);
    ref.invalidate(gamificationRepositoryProvider);
    ref.invalidate(lessonMasteryStoreProvider);
    if (ok) cloud.pushTreePasses().ignore();
    if (!mounted) return;
    setState(() {});
    _tell(
      ok
          ? '${_tree.titleKo} 학습 자유이용권을 열었어요. 문제를 이용할 때 하늘별이 차감되지 않습니다.'
          : '구매에 실패했습니다. 다시 시도해 주세요.',
    );
  }

  Future<bool?> _confirmOfflinePurchase() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1A140C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: LabChrome.cream.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '인터넷(와이파이) 연결을 확인해 주세요. 연결되지 않은 상태로 구매하면 다른 기기에서는 이용권이 보이지 않을 수 있어요.',
                key: ValueKey('history-tree-offline-warning'),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: TextButton.styleFrom(
                        foregroundColor: LabChrome.cream,
                      ),
                      child: const Text('닫기'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF6D4C41),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('이어서 구매'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<double> _zoneStarts() {
    final starts = <double>[];
    var x = _mapStartPadding;
    for (final zone in _zones) {
      starts.add(x);
      x += math.max(zone.levels.length, 1) * _nodeSpacing + _zoneGap;
    }
    return starts;
  }

  double get _mapWidth {
    final starts = _zoneStarts();
    if (starts.isEmpty) return 400;
    final last = _zones.last;
    return starts.last +
        math.max(last.levels.length - 1, 0) * _nodeSpacing +
        HistoryTreeNode.width / 2 +
        _mapEndPadding;
  }

  Offset _nodePoint(int zoneIndex, int localIndex, double height) {
    final starts = _zoneStarts();
    final x = starts[zoneIndex] + localIndex * _nodeSpacing;
    final wave = math.sin(localIndex * 0.72 + zoneIndex * 0.35 + 0.4);
    // 위쪽 영역 띠(배너)와 아래 단원명을 위해 가운데보다 조금 아래.
    final centerY = math.max(height * 0.56, 120.0);
    return Offset(x, centerY + wave * _pathAmplitude);
  }

  List<Offset> _allPoints(double height) {
    final points = <Offset>[];
    for (var z = 0; z < _zones.length; z++) {
      for (var i = 0; i < _zones[z].levels.length; i++) {
        points.add(_nodePoint(z, i, height));
      }
    }
    return points;
  }

  void _resetScroll() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _selectTree(HistoryTree tree) {
    if (_tree == tree) return;
    setState(() {
      _tree = tree;
      _era = null;
    });
    _resetScroll();
  }

  void _selectEra(HistoryMapEra era) {
    if (_currentEra == era) return;
    setState(() => _era = era);
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString('$_eraKeyPrefix${_tree.name}', era.name),
    );
    _resetScroll();
  }

  Future<void> _openLevel(ScienceLevel level) async {
    final prefs = ref.read(sharedPreferencesProvider);
    // 관리자 계정도 역사 단원의 순서를 자동으로 건너뛰지 않는다.
    // 개발자 점검이 필요할 때만 명시적인 테스트 플래그를 사용한다.
    final unlockAll = prefs.getBool(_testerUnlockKey) ?? false;
    if (!_isLevelUnlocked(level, unlockAll: unlockAll)) return;
    await context.push<void>('${AppRoutes.historyTopic}?levelId=${level.id}');
    // 단원에서 돌아오면 저장된 별을 다시 읽어 맵을 새로 그린다.
    if (!mounted) return;
    setState(() {});
  }

  void _showLevelSheet(ScienceLevel level) {
    final prefs = ref.read(sharedPreferencesProvider);
    final unlockAll = prefs.getBool(_testerUnlockKey) ?? false;
    final unlocked = _isLevelUnlocked(level, unlockAll: unlockAll);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A140C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${level.kindLabelKo} · ${level.titleKo}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                level.subtitleKo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                level.goalKo,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              if (!unlocked) ...[
                Text(
                  '이전 단원을 별 2개 이상으로 클리어하면 이 단원이 열려요.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(
                onPressed: unlocked
                    ? () {
                        Navigator.pop(ctx);
                        unawaited(_openLevel(level));
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6D4C41),
                  disabledBackgroundColor: Colors.white12,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  unlocked ? '${level.kindLabelKo} 시작' : '잠겨 있음',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(sharedPreferencesProvider);
    // 단원에서 별을 저장하면 store provider가 무효화된다. watch로 즉시 다시 그린다.
    ref.watch(lessonMasteryStoreProvider);
    final testerActive = prefs.getBool(_testerUnlockKey) ?? false;
    final unlockAll = testerActive;
    final era = _currentEra;
    final next = _nextUnfinished(_tree);
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomHistory);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF120C08),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 한국사 연표와 같은 시대 그림을 깔고, 노드·글씨가 읽히도록 어둡게 덮는다.
            Positioned.fill(
              child: Image.asset(
                era.backdropAsset,
                key: ValueKey('history-map-backdrop-${era.name}'),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    const ColoredBox(color: Color(0xFF1A140C)),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xDD120C08),
                      Color(0xA6120C08),
                      Color(0xE6120C08),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScienceMapHeader(
                    title: '역사학습소',
                    subtitle: _tree.subtitleKo,
                    totalStars: 0,
                    testerActive: unlockAll,
                    onTesterTap: () async {
                      await prefs.setBool(_testerUnlockKey, !testerActive);
                      if (!mounted) return;
                      setState(() {});
                    },
                    onBack: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.classroomHistory);
                      }
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HistoryWrongNoteHeaderButton(
                          classroom: _tree == HistoryTree.standard
                              ? HistoryWrongClassroom.standard
                              : HistoryWrongClassroom.foundation,
                          foreground: LabChrome.cream,
                          background: Colors.black.withValues(alpha: 0.35),
                          side: BorderSide(
                            color: LabChrome.cream.withValues(alpha: 0.45),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          key: const ValueKey('history-exam-open'),
                          onPressed: () => context.push(
                            '${AppRoutes.historyExam}?tree=${_tree.name}',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: LabChrome.cream,
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.35,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            side: BorderSide(
                              color: LabChrome.cream.withValues(alpha: 0.45),
                            ),
                          ),
                          child: const Text(
                            '모의시험',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          key: const ValueKey('history-tree-buy'),
                          onPressed: _buyTree,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFFFD54F),
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.35,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            side: BorderSide(
                              color: LabChrome.cream.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            _passOwned ? '이용권 이용 중' : '학습 자유이용권',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const WalletStarAppBarAction(
                          focus: StarKind.blue,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: SizedBox(
                      height: 40,
                      // 연표 · 중등/고등을 왼쪽에 두고, 같은 줄 오른쪽에 시대 탭.
                      // 좁은 화면에서는 시대 탭만 가로로 민다.
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final compact = box.maxWidth < 420;
                          // 한국사 트리와 별개인 세계사 교실 입구. 중등 세계사 지도는 교실에서 고른다.
                          // 아주 좁은 화면(<340)에서는 시대 탭 줄 끝으로 옮겨 시대 탭 자리를 지킨다.
                          final narrow = box.maxWidth < 340;
                          final worldChip = _TreeChip(
                            key: const ValueKey('history-world-classroom-chip'),
                            label: compact ? '세계사' : '세계사 교실',
                            selected: false,
                            onTap: () =>
                                context.push(AppRoutes.historyWorldClassroom),
                          );
                          return Row(
                            key: const ValueKey('history-tab-row'),
                            children: [
                              _TreeChip(
                                key: const ValueKey('history-timeline-chip'),
                                label: compact ? '연표' : '한국사 연표',
                                selected: false,
                                onTap: () =>
                                    context.push(AppRoutes.historyTimeline),
                              ),
                              for (final tree in HistoryTree.values) ...[
                                const SizedBox(width: 6),
                                _TreeChip(
                                  key: ValueKey('history-tree-${tree.name}'),
                                  label: compact
                                      ? tree.shortTitleKo
                                      : tree.titleKo,
                                  selected: _tree == tree,
                                  onTap: () => _selectTree(tree),
                                ),
                              ],
                              if (!narrow) ...[const SizedBox(width: 6), worldChip],
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                child: Container(
                                  width: 1,
                                  color: LabChrome.cream.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  key: const ValueKey('history-era-row'),
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (final e in _tree.mapEras)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          child: _EraChip(
                                            key: ValueKey(
                                              'history-era-${e.name}',
                                            ),
                                            label: e.titleKo,
                                            selected: e == era,
                                            onTap: () => _selectEra(e),
                                          ),
                                        ),
                                      if (narrow) worldChip,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final height = math.max(constraints.maxHeight, 320.0);
                        final mapWidth = _mapWidth;
                        final points = _allPoints(height);
                        final starts = _zoneStarts();
                        return PannableMapViewport(
                          horizontalKey: ValueKey(
                            'history-map-${_tree.name}-${era.name}',
                          ),
                          horizontalController: _scrollController,
                          horizontalPhysics: const BouncingScrollPhysics(),
                          child: SizedBox(
                            width: mapWidth,
                            height: height,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: Size(mapWidth, height),
                                  painter: SciencePathPainter(
                                    nodeCount: points.length,
                                    xForIndex: (i) => points[i].dx,
                                    yForIndex: (i) => points[i].dy,
                                    unlockedProgress: (points.length - 1)
                                        .toDouble(),
                                  ),
                                ),
                                for (var z = 0; z < _zones.length; z++)
                                  Positioned(
                                    left: starts[z] - HistoryTreeNode.width / 2,
                                    top: 8,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: math.max(
                                          _zones[z].levels.length *
                                                  _nodeSpacing -
                                              12,
                                          120,
                                        ),
                                      ),
                                      child: ScienceZoneBanner(
                                        title: _zones[z].titleKo,
                                        subtitle: _zones[z].subtitleKo,
                                        accent: Color(_zones[z].accentValue),
                                      ),
                                    ),
                                  ),
                                for (var z = 0; z < _zones.length; z++)
                                  for (
                                    var i = 0;
                                    i < _zones[z].levels.length;
                                    i++
                                  )
                                    Positioned(
                                      left:
                                          _nodePoint(z, i, height).dx -
                                          HistoryTreeNode.width / 2,
                                      top:
                                          _nodePoint(z, i, height).dy -
                                          HistoryTreeNode.centerOffset,
                                      child: HistoryTreeNode(
                                        level: _zones[z].levels[i],
                                        unlocked:
                                            _isLevelUnlocked(
                                              _zones[z].levels[i],
                                              unlockAll: unlockAll,
                                            ),
                                        isCurrent: _zones[z].levels[i] == next,
                                        stars: _bestStars(_zones[z].levels[i]),
                                        onTap: () => _showLevelSheet(
                                          _zones[z].levels[i],
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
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

class _TreeChip extends StatelessWidget {
  const _TreeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? LabChrome.tealFill : LabChrome.navy,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected
                  ? LabChrome.cream
                  : LabChrome.cream.withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? LabChrome.creamSoft : LabChrome.cream,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

/// 시대 탭. 트리 선택 칩보다 한 단계 작게.
class _EraChip extends StatelessWidget {
  const _EraChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? const Color(0xFF6D4C41)
          : Colors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? const Color(0xFFFFD54F)
                  : LabChrome.cream.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : LabChrome.cream,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
