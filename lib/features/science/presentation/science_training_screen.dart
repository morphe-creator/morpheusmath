import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/pannable_map_viewport.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/science/data/science_exam.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/data/physics_domains.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_lab_forest.dart';
import 'package:morpheusmath/features/science/data/science_middle1.dart';
import 'package:morpheusmath/features/science/data/science_subject_forest.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/science_infographic_gallery_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_constellation.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

enum ScienceCampus { learning, lab }

enum ScienceGradeFilter { all, middle1, middle2, high1IntegratedScience2 }

enum ScienceBrowseMode { concept, grade }

/// 과학학습소는 경로를 순차로 열고, 과학실험소는 무료로 전면 개방한다.
class ScienceTrainingScreen extends ConsumerStatefulWidget {
  const ScienceTrainingScreen({
    super.key,
    this.campus = ScienceCampus.learning,
  });

  final ScienceCampus campus;

  @override
  ConsumerState<ScienceTrainingScreen> createState() =>
      _ScienceTrainingScreenState();
}

class _ScienceTrainingScreenState extends ConsumerState<ScienceTrainingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkleController;
  late final ScrollController _scrollController;

  static const _testerUnlockKey = 'science_tester_unlock';

  static const double _nodeSpacing = 118;
  static const double _zoneGap = 150;
  static const double _pathAmplitude = 48;
  static const double _mapStartPadding = 88;
  static const double _mapEndPadding = 220;

  PhysicsDomain _domain = PhysicsDomain.general;
  PhysicsDomain _labDomain = PhysicsDomain.physics;
  ScienceGradeFilter _gradeFilter = ScienceGradeFilter.all;
  ScienceBrowseMode _browseMode = ScienceBrowseMode.concept;
  bool _showAllConcepts = true;

  bool get _isLabCampus => widget.campus == ScienceCampus.lab;

  Color get _mapAccent =>
      _isLabCampus ? _labDomain.mapAccent : _domain.mapAccent;

  static const _middle2TopicIds = {
    'C-PROP-01',
    'C-ATOM-01',
    'C-RXN-01',
    'B-PLANT-01',
    'B-ANIMAL-01',
    'B-NERVE-01',
    'B-GENE-01',
    'E-GEO-01',
    'E-STAR-01',
    'E-WEATHER-01',
    'E-OCEAN-01',
  };

  bool _matchesGrade(ScienceLevel level) {
    if (_gradeFilter == ScienceGradeFilter.all) return true;
    if (_gradeFilter == ScienceGradeFilter.high1IntegratedScience2) {
      return level.isIntegratedScience2;
    }
    final middle1 = ScienceMiddle1.ofLevel(level);
    if (_gradeFilter == ScienceGradeFilter.middle1) return middle1;
    final topic = PhysicsForest.topicIdOf(level.id);
    return !middle1 &&
        (_middle2TopicIds.contains(topic) ||
            topic.startsWith('P-EM-') ||
            topic.startsWith('P-WV-'));
  }

  List<ScienceMapZone> get _zones {
    if (_isLabCampus) return ScienceLabForest.zonesFor(_labDomain);
    if (_browseMode == ScienceBrowseMode.grade || _showAllConcepts) {
      return [
        for (final zone in PhysicsForest.learningZones)
          if (zone.levels.any(_matchesGrade))
            ScienceMapZone(
              id: zone.id,
              titleKo: zone.titleKo,
              subtitleKo: zone.subtitleKo,
              accentValue: zone.accentValue,
              levels: [
                for (final level in zone.levels)
                  if (_matchesGrade(level)) level,
              ],
            ),
      ];
    }
    final byId = {
      for (final zone in PhysicsForest.learningZones) zone.id: zone,
    };
    return [
      for (final id in _domain.zoneIds)
        if (byId[id] != null && byId[id]!.levels.any(_matchesGrade))
          ScienceMapZone(
            id: byId[id]!.id,
            titleKo: byId[id]!.titleKo,
            subtitleKo: byId[id]!.subtitleKo,
            accentValue: byId[id]!.accentValue,
            levels: [
              for (final level in byId[id]!.levels)
                if (_matchesGrade(level)) level,
            ],
          ),
    ];
  }

  void _selectDomain(PhysicsDomain domain) {
    if (_isLabCampus) {
      if (_labDomain == domain) return;
      setState(() => _labDomain = domain);
    } else {
      if (_domain == domain && !_showAllConcepts) return;
      setState(() {
        _domain = domain;
        _showAllConcepts = false;
      });
    }
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _selectGrade(ScienceGradeFilter grade) {
    if (_gradeFilter == grade) return;
    setState(() => _gradeFilter = grade);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _selectBrowseMode(ScienceBrowseMode mode) {
    if (_browseMode == mode) return;
    setState(() {
      _browseMode = mode;
      if (mode == ScienceBrowseMode.grade) {
        _gradeFilter = ScienceGradeFilter.all;
      } else {
        _showAllConcepts = true;
      }
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _selectAllConcepts() {
    if (_showAllConcepts) return;
    setState(() => _showAllConcepts = true);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  void initState() {
    super.initState();
    _twinkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _twinkleController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<double> _zoneStarts(double scale) {
    final starts = <double>[];
    var x = _mapStartPadding * scale;
    for (final zone in _zones) {
      starts.add(x);
      x +=
          math.max(zone.levels.length, 1) * _nodeSpacing * scale +
          _zoneGap * scale;
    }
    return starts;
  }

  double _mapWidth(double scale) {
    final starts = _zoneStarts(scale);
    if (starts.isEmpty) return 400;
    final last = _zones.last;
    return starts.last +
        math.max(last.levels.length, 1) * _nodeSpacing * scale +
        _mapEndPadding * scale;
  }

  Offset _nodePoint(
    int zoneIndex,
    int localIndex,
    double height,
    double scale,
  ) {
    final starts = _zoneStarts(scale);
    final x = starts[zoneIndex] + localIndex * _nodeSpacing * scale;
    final wave = math.sin(localIndex * 0.72 + zoneIndex * 0.35 + 0.4);
    return Offset(x, height * 0.50 + wave * _pathAmplitude * scale);
  }

  List<Offset> _allPoints(double height, double scale) {
    final points = <Offset>[];
    for (var z = 0; z < _zones.length; z++) {
      for (var i = 0; i < _zones[z].levels.length; i++) {
        points.add(_nodePoint(z, i, height, scale));
      }
    }
    return points;
  }

  List<ScienceLevel> get _flatLevels => [
    for (final zone in _zones) ...zone.levels,
  ];

  bool _unlocked(
    ScienceLevel level,
    bool unlockAll,
    ScienceScoreRepository scores,
    Set<String> directUnlocks,
  ) {
    // 과학실험소는 성적·진도·별과 관계없이 처음부터 모두 이용한다.
    if (_isLabCampus || level.isLab) return level.playable;
    if (unlockAll) return true;
    if (directUnlocks.contains(level.id)) return true;
    if (!level.playable) return false;
    final levels = _flatLevels;
    final index = levels.indexWhere((l) => l.id == level.id);
    if (index <= 0) return true;
    if (HomeworkPlaySession.allowsStage(levels[index].id)) return true;
    return ContentProgression.isUnlockedSkippingInactive(
      index: index,
      length: levels.length,
      unlockAll: false,
      isActive: (i) => levels[i].playable,
      isCleared: (i) => scores.bestFor(levels[i].id) != null,
    );
  }

  Future<void> _onLevelTap(
    ScienceLevel level,
    bool unlockAll,
    ScienceScoreRepository scores,
    Set<String> directUnlocks,
  ) async {
    if (!level.playable) return;
    if (_isLabCampus || level.isLab) {
      _showLevelSheet(level);
      return;
    }
    if (!_unlocked(level, unlockAll, scores, directUnlocks)) {
      final prefs = ref.read(sharedPreferencesProvider);
      final wallet = ref.read(gamificationRepositoryProvider);
      final cost = ContentProgression.directUnlockCost(
        wholeTreeCost: StarEconomy.curriculumTreePassRedCost,
        activeContentCount: _flatLevels.where((item) => item.playable).length,
      );
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('과학 레벨 바로 열기'),
          content: Text(
            '순서대로 학습하지 않아도 이 레벨을 바로 열 수 있어요.\n\n'
            '만능별 $cost개를 사용할까요?\n'
            '현재 보유: 만능별 ${wallet.redStars}개',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: wallet.redStars < cost
                  ? null
                  : () => Navigator.of(dialogContext).pop(true),
              child: Text('만능별 $cost개로 열기'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final spent = await wallet.spendStars(
        StarKind.red,
        cost,
        category: StarLedgerCategory.scienceLesson,
        labelKo: '과학 레벨 바로 해금',
        contentId: level.id,
      );
      if (!spent) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('만능별이 부족해요.')));
        }
        return;
      }
      await ContentProgression.addDirectUnlock(prefs, level.id);
      ref.read(cloudSyncServiceProvider).pushTreePasses().ignore();
      if (mounted) setState(() {});
      return;
    }
    _showLevelSheet(level);
  }

  Future<void> _openLevel(ScienceLevel level) async {
    if (!level.playable) return;
    final String path;
    if (level.isLab) {
      if (level.id == ForceMechanicsCycle2.labId) {
        path = '${AppRoutes.scienceCartLab}?pane=experiment';
      } else if (level.id == PhysicsForest.boatLabId) {
        path = AppRoutes.scienceBoatLab;
      } else if (level.id == PhysicsForest.fallLabId) {
        path = AppRoutes.scienceFallLab;
      } else if (level.id == PhysicsForest.pileLabId) {
        path = AppRoutes.sciencePileLab;
      } else if (level.id == PhysicsForest.gasLabId) {
        path = AppRoutes.scienceGasLab;
      } else if (level.id == PhysicsForest.mirrorLabId) {
        path = AppRoutes.scienceMirrorLab;
      } else if (level.id == PhysicsForest.lensLabId) {
        path = AppRoutes.scienceLensLab;
      } else if (level.id == ScienceSubjectForest.neutralizationLabId) {
        path = AppRoutes.scienceTitrationLab;
      } else if (level.id == ScienceSubjectForest.redoxLabId) {
        path = AppRoutes.scienceRedoxLab;
      } else if (level.id == ScienceSubjectForest.flameLabId) {
        path = AppRoutes.scienceFlameLab;
      } else if (level.id == PhysicsForest.heatLabId) {
        path = '${AppRoutes.scienceHeatLab}?mode=paths';
      } else if (level.id == PhysicsForest.expandLabId) {
        path = '${AppRoutes.scienceHeatLab}?mode=expand';
      } else if (level.id == PhysicsForest.pressureLabId) {
        path = AppRoutes.sciencePressureLab;
      } else if (level.id == PhysicsForest.chargeLabId) {
        path = '${AppRoutes.scienceElectricLab}?mode=charge';
      } else if (level.id == PhysicsForest.circuitLabId) {
        path = '${AppRoutes.scienceElectricLab}?mode=circuit';
      } else if (level.id == PhysicsForest.magnetLabId) {
        path = '${AppRoutes.scienceElectricLab}?mode=magnet';
      } else if (level.id == PhysicsForest.projectileLabId) {
        path = AppRoutes.scienceProjectileLab;
      } else {
        return;
      }
    } else {
      path = '${AppRoutes.scienceTopic}?levelId=${level.id}';
    }
    await context.push(path);
    if (mounted) setState(() {});
  }

  void _showLevelSheet(ScienceLevel level) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF12182C),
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
              if (level.isLab) ...[
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(
                      Icons.lock_open_rounded,
                      color: Color(0xFF80CBC4),
                      size: 18,
                    ),
                    SizedBox(width: 7),
                    Text(
                      '무료 콘텐츠 · 별 소모 없음',
                      style: TextStyle(
                        color: Color(0xFFB2DFDB),
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: level.playable
                    ? () {
                        Navigator.pop(ctx);
                        _openLevel(level);
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5C6BC0),
                  disabledBackgroundColor: Colors.white12,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  level.playable ? '${level.kindLabelKo} 시작' : '준비 중',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _labChips() => [
    for (final domain in const [PhysicsDomain.physics, PhysicsDomain.chemistry])
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _DomainChip(
          label: domain.titleKo,
          selected: _labDomain == domain,
          onTap: () => _selectDomain(domain),
        ),
      ),
  ];

  List<Widget> _conceptChips() => [
    Padding(
      padding: const EdgeInsets.only(right: 8),
      child: _DomainChip(
        label: '전체 개념',
        selected: _showAllConcepts,
        onTap: _selectAllConcepts,
      ),
    ),
    for (final domain in PhysicsDomain.values)
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _DomainChip(
          label: domain.titleKo,
          selected: !_showAllConcepts && _domain == domain,
          onTap: () => _selectDomain(domain),
        ),
      ),
  ];

  List<Widget> _gradeChips() => [
    for (final grade in ScienceGradeFilter.values)
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _DomainChip(
          label: switch (grade) {
            ScienceGradeFilter.all => '전체 학년',
            ScienceGradeFilter.middle1 => '중1',
            ScienceGradeFilter.middle2 => '중2',
            ScienceGradeFilter.high1IntegratedScience2 => '고1 통합과학',
          },
          selected: _gradeFilter == grade,
          onTap: () => _selectGrade(grade),
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(sharedPreferencesProvider);
    final testerActive = prefs.getBool(_testerUnlockKey) ?? false;
    final unlockAll = testerActive || ContentProgression.unlockAll(prefs);
    final directUnlocks = ContentProgression.directUnlockIds(prefs);
    final scores = ref.watch(scienceScoreRepositoryProvider);
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomScience);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF040610),
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _twinkleController,
              builder: (context, _) {
                return CustomPaint(
                  painter: CosmicMapBackdropPainter(
                    progress: _twinkleController.value,
                    accent: _mapAccent,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ScienceMapHeader(
                    title: _isLabCampus ? '과학실험소' : '과학학습소',
                    subtitle: _isLabCampus
                        ? (_labDomain == PhysicsDomain.chemistry
                              ? '모든 실험 무료 · 중화점·자리바꿈·불꽃색'
                              : '모든 실험 무료 · 수레·낙하·열·전기·기체·광학')
                        : (_showAllConcepts
                              ? '물리·화학·생명·지구과학 전체 개념'
                              : _domain.subtitleKo),
                    totalStars: scores.totalStars(),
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
                        context.go(AppRoutes.classroomScience);
                      }
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_isLabCampus) ...[
                          TextButton(
                            key: const ValueKey('science-exam-open'),
                            onPressed: () => context.push(
                              AppRoutes.curriculumExam,
                              extra: ScienceExam.setupArgs(
                                zones: _zones,
                                accent: _mapAccent,
                              ),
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
                        ],
                        const WalletStarAppBarAction(
                          focus: StarKind.blue,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                    child: SizedBox(
                      height: 34,
                      child: Row(
                        children: [
                          Expanded(
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: _isLabCampus
                                  ? _labChips()
                                  : (_browseMode == ScienceBrowseMode.concept
                                        ? _conceptChips()
                                        : _gradeChips()),
                            ),
                          ),
                          if (!_isLabCampus) ...[
                            const SizedBox(width: 8),
                            ScienceBrowseModeToggle(
                              mode: _browseMode,
                              onChanged: _selectBrowseMode,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final height = math.max(constraints.maxHeight, 320.0);
                        final mapScale = responsiveValue(
                          context: context,
                          phone: 1.0,
                          tablet: 1.18,
                        );
                        final mapWidth = _mapWidth(mapScale);
                        final points = _allPoints(height, mapScale);
                        return PannableMapViewport(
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
                                    left:
                                        _zoneStarts(mapScale)[z] -
                                        20 * mapScale,
                                    top: 10,
                                    child: ScienceZoneBanner(
                                      title: _zones[z].titleKo,
                                      subtitle: _zones[z].subtitleKo,
                                      accent: Color(_zones[z].accentValue),
                                      actionLabel:
                                          ScienceInfographicGalleryTarget.fromZoneId(
                                                _zones[z].id,
                                              ) ==
                                              null
                                          ? null
                                          : '인포그래픽 모아보기',
                                      onAction: () =>
                                          openScienceInfographicGallery(
                                            context,
                                            zoneId: _zones[z].id,
                                            zoneTitle: _zones[z].titleKo,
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
                                          _nodePoint(
                                            z,
                                            i,
                                            height,
                                            mapScale,
                                          ).dx -
                                          40 * mapScale,
                                      top:
                                          _nodePoint(
                                            z,
                                            i,
                                            height,
                                            mapScale,
                                          ).dy -
                                          40 * mapScale,
                                      child: ScienceLevelNode(
                                        level: _zones[z].levels[i],
                                        unlocked: _unlocked(
                                          _zones[z].levels[i],
                                          unlockAll,
                                          scores,
                                          directUnlocks,
                                        ),
                                        isCurrent: z == 0 && i == 0,
                                        stars: scores.starsForLevel(
                                          _zones[z].levels[i],
                                        ),
                                        letterGrade: scores.letterGradeForLevel(
                                          _zones[z].levels[i],
                                        ),
                                        scale: mapScale,
                                        onTap: () {
                                          unawaited(
                                            _onLevelTap(
                                              _zones[z].levels[i],
                                              unlockAll,
                                              scores,
                                              directUnlocks,
                                            ),
                                          );
                                        },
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

class _DomainChip extends StatelessWidget {
  const _DomainChip({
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
      color: selected ? LabChrome.teal : LabChrome.navy,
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

/// 개념별/학년별 보기 전환. 칩 줄 오른쪽에 붙는 작은 두 칸 버튼(칩과 다른 주황 계열).
class ScienceBrowseModeToggle extends StatelessWidget {
  const ScienceBrowseModeToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ScienceBrowseMode mode;
  final ValueChanged<ScienceBrowseMode> onChanged;

  static const _accent = Color(0xFFFFB74D);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _accent.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('개념별', '개념별 보기', ScienceBrowseMode.concept),
          _segment('학년별', '학년별 보기', ScienceBrowseMode.grade),
        ],
      ),
    );
  }

  Widget _segment(String label, String semantics, ScienceBrowseMode value) {
    final selected = mode == value;
    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? _accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: selected ? const Color(0xFF2B1B00) : _accent,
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
