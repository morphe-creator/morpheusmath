import 'package:morpheusmath/features/social/data/school_record_service.dart';
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_favorite_record.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/data/science_subject_forest.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/data/science_star_ad_refill.dart';
import 'package:morpheusmath/features/science/data/science_star_flow.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_star_settlement.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_stage_result.dart';

bool scienceLevelUsesStageTabs(String levelId) =>
    ScienceHigh1Json.isHigh1Level(levelId) ||
    ScienceMiddle1Json.isMiddle1Level(levelId);

/// 힘의 종류 별 — 개념 또는 연습. 실험 칸은 만들지 않는다.
class ScienceTopicScreen extends ConsumerStatefulWidget {
  const ScienceTopicScreen({super.key, required this.levelId});

  final String levelId;

  @override
  ConsumerState<ScienceTopicScreen> createState() => _ScienceTopicScreenState();
}

class _ScienceTopicScreenState extends ConsumerState<ScienceTopicScreen> {
  var _pageIndex = 0;
  var _practiceIndex = 0;
  int? _practiceSelected;
  var _practiceAnswered = false;
  var _starCharged = false;
  var _starChargeStarted = false;
  var _starRefunded = false;
  String? _boundLevelId;
  final Map<int, bool> _quizResults = {};
  final Map<int, bool> _practiceResults = {};
  List<SciencePredictItem> _practiceItems = const [];
  Map<String, SciencePredictItem>? _checkPool;

  /// 새 별 흐름(개념 선소모·합산 정산)을 쓰는 단원 id. 시범 단원이 아니거나 과제로 들어왔으면 null.
  String? _pilotTopic;
  var _pilotReady = false;
  var _pilotBlocked = false;
  var _pilotEntering = false;
  var _settleStarted = false;
  var _adBusy = false;
  ScienceStarOutcome? _outcome;
  var _showResult = false;

  /// 오답 다시 풀기: 기록·별·소모를 바꾸지 않는 재풀이.
  List<SciencePredictItem>? _retryItems;
  var _retryIndex = 0;
  int? _retrySelected;
  var _retryAnswered = false;
  final Map<int, bool> _retryResults = {};
  int? _retryCorrect;
  int? _retryTotal;
  var _high1Loading = false;
  Object? _high1Error;

  bool get _isPractice {
    final level = PhysicsForest.byId(widget.levelId);
    return level?.isQuiz ??
        (widget.levelId.endsWith('-P') ||
            widget.levelId.endsWith('-X') ||
            widget.levelId.endsWith('-A'));
  }

  @override
  void initState() {
    super.initState();
    _bindLevel(widget.levelId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  Future<void> _chargeStar() async {
    if (!mounted ||
        _high1Loading ||
        !_isPractice ||
        _starCharged ||
        _starChargeStarted) {
      return;
    }
    if (_pilotTopic != null) return;
    final stars = ref.read(gamificationRepositoryProvider).blueStars;
    if (stars < StarEconomy.lessonAttemptCost) return;
    _starChargeStarted = true;
    final ok = await WalletStarGate.spendForBlueLesson(
      ref,
      category: StarLedgerCategory.scienceLesson,
      labelKo: '과학 연습',
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _starCharged = true);
    } else {
      _starChargeStarted = false;
    }
  }

  Future<void> _refundStarIfHigh(int correct, int total) async {
    if (!_starCharged || _starRefunded) return;
    if (!WalletStarGate.isHighGradeAccuracy(correct: correct, total: total)) {
      return;
    }
    _starRefunded = true;
    await WalletStarGate.refundBlueLessonOnHighGrade(
      ref,
      labelKo: '과학 학습 A/S 환급',
    );
  }

  @override
  void didUpdateWidget(covariant ScienceTopicScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bindLevel(widget.levelId);
  }

  void _bindLevel(String levelId) {
    if (_boundLevelId == levelId) return;
    _boundLevelId = levelId;
    _pageIndex = 0;
    _practiceIndex = 0;
    _practiceSelected = null;
    _practiceAnswered = false;
    _quizResults.clear();
    _practiceResults.clear();
    _high1Loading =
        ScienceHigh1Json.isHigh1Level(levelId) ||
        ScienceMiddle1Json.isMiddle1Level(levelId);
    _high1Error = null;
    _practiceItems = _high1Loading ? const [] : _shuffledPracticeFor(levelId);
    _checkPool = null;
    _starCharged = false;
    _starChargeStarted = false;
    _starRefunded = false;
    _pilotTopic = _pilotTopicFor(levelId);
    _pilotReady = false;
    _pilotBlocked = false;
    _pilotEntering = false;
    _settleStarted = false;
    _outcome = null;
    _showResult = false;
    _retryItems = null;
    _retryIndex = 0;
    _retrySelected = null;
    _retryAnswered = false;
    _retryResults.clear();
    _retryCorrect = null;
    _retryTotal = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chargeStar();
      _enterPilot();
    });
    if (_high1Loading) unawaited(_loadHigh1(levelId));
  }

  Future<void> _loadHigh1(String levelId) async {
    try {
      if (ScienceHigh1Json.isHigh1Level(levelId)) {
        await ScienceHigh1Json.loadForLevel(levelId);
      } else {
        await ScienceMiddle1Json.loadForLevel(levelId);
      }
      if (!mounted || widget.levelId != levelId) return;
      setState(() {
        _high1Loading = false;
        _practiceItems = _shuffledPracticeFor(levelId);
      });
      unawaited(_chargeStar());
    } catch (error) {
      if (!mounted || widget.levelId != levelId) return;
      setState(() {
        _high1Loading = false;
        _high1Error = error;
      });
    }
  }

  /// 과제로 들어온 경우는 지금까지의 흐름을 그대로 쓴다.
  static String? _pilotTopicFor(String levelId) {
    if (HomeworkPlaySession.allowsStage(levelId)) return null;
    // 중1 JSON으로 옮겨 간 단원(부력 P-FL-03 등)에는 개념 문제(-K-)가 없다. 개념 선소모 3개를
    // 받고도 풀 문제가 없으므로 시범 별 흐름에서 빼고 일반 연습 흐름(1개 선소모·높은 정답률 환급)을 쓴다.
    if (ScienceMiddle1Json.isMiddle1Level(levelId)) return null;
    return ScienceConceptChecks.pilotTopicOf(levelId);
  }

  ScienceStarFlow get _starFlow => ScienceStarFlow(
    ref.read(scienceStarSessionRepositoryProvider),
    spend: (cost, label) => WalletStarGate.spendForBlueLesson(
      ref,
      category: StarLedgerCategory.scienceLesson,
      labelKo: label,
      cost: cost,
    ),
    refund: (amount, label) => WalletStarGate.refundBlueLessonOnHighGrade(
      ref,
      labelKo: label,
      amount: amount,
    ),
  );

  /// 이번 입장에 필요한 하늘별(개념 노드 3개, 연습 노드 1개).
  int get _pilotNeeded =>
      ScienceConceptChecks.isPilotConceptLevel(widget.levelId)
      ? StarEconomy.conceptLessonCost
      : StarEconomy.lessonAttemptCost;

  /// 별이 채워졌을 때(광고·교환) 부족 안내를 닫고 다시 입장한다.
  void _unblockPilot() {
    if (!mounted || !_pilotBlocked || _pilotEntering) return;
    setState(() => _pilotBlocked = false);
    _enterPilot();
  }

  /// 광고를 이어서 보고 필요한 하늘별을 채운 뒤 바로 입장한다(매점의 광고 시청·교환 재사용).
  /// 광고가 실패하거나 닫히면 입장하지 않고 하늘별도 그대로다.
  Future<void> _watchAdsToEnter() async {
    if (_adBusy || !_pilotBlocked) return;
    setState(() => _adBusy = true);
    ScienceAdRefillResult result;
    try {
      result = await ScienceStarAdRefill(
        ref.read(scienceStarAdSourceProvider),
      ).fill(_pilotNeeded);
    } catch (_) {
      result = const ScienceAdRefillResult(
        status: ScienceAdRefillStatus.adFailed,
      );
    }
    ref.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    setState(() => _adBusy = false);
    if (result.canEnter) {
      _unblockPilot();
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(result.message)));
  }

  /// 시범 단원 입장: 개념 노드는 하늘별 3개, 연습 노드는 1개를 미리 쓰고 세션을 잇는다.
  Future<void> _enterPilot() async {
    final topic = _pilotTopic;
    if (topic == null || _pilotReady || _pilotBlocked || _pilotEntering) return;
    if (!mounted) return;
    _pilotEntering = true;
    final bound = widget.levelId;
    final concept = ScienceConceptChecks.isPilotConceptLevel(bound);
    final flow = _starFlow;
    final result = concept
        ? await flow.enterConcept(topic)
        : await flow.enterPractice(topic);
    if (!mounted || bound != widget.levelId) return;
    _pilotEntering = false;
    if (result == ScienceStarEntryResult.insufficient) {
      setState(() => _pilotBlocked = true);
      return;
    }
    if (concept && result == ScienceStarEntryResult.charged) {
      ScienceConceptChecks.registry.startNewSession();
    }
    setState(() => _pilotReady = true);
  }

  List<SciencePredictItem> _shuffledPracticeFor(String levelId) {
    final random = Random();
    final items = PhysicsCurriculumPractice.forLevelId(
      levelId,
    ).map((item) => item.shuffledChoices(random)).toList()..shuffle(random);
    return items;
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.scienceTraining);
    }
  }

  String? get _nextLevelId => PhysicsForest.nextPlayableId(widget.levelId);

  void _goNextUnit() {
    final nextId = _nextLevelId;
    if (nextId == null) {
      _leave();
      return;
    }
    context.go(_pathFor(nextId));
  }

  static String _pathFor(String levelId) {
    final level = PhysicsForest.byId(levelId);
    if (level != null && level.isLab) {
      if (levelId == ForceMechanicsCycle2.labId) {
        return '${AppRoutes.scienceCartLab}?pane=experiment';
      }
      if (levelId == PhysicsForest.boatLabId) return AppRoutes.scienceBoatLab;
      if (levelId == PhysicsForest.fallLabId) return AppRoutes.scienceFallLab;
      if (levelId == PhysicsForest.pileLabId) return AppRoutes.sciencePileLab;
      if (levelId == PhysicsForest.gasLabId) return AppRoutes.scienceGasLab;
      if (levelId == PhysicsForest.mirrorLabId) {
        return AppRoutes.scienceMirrorLab;
      }
      if (levelId == PhysicsForest.lensLabId) return AppRoutes.scienceLensLab;
      if (levelId == ScienceSubjectForest.neutralizationLabId) {
        return AppRoutes.scienceTitrationLab;
      }
      if (levelId == ScienceSubjectForest.redoxLabId) {
        return AppRoutes.scienceRedoxLab;
      }
      if (levelId == ScienceSubjectForest.flameLabId) {
        return AppRoutes.scienceFlameLab;
      }
      if (levelId == PhysicsForest.heatLabId) {
        return '${AppRoutes.scienceHeatLab}?mode=paths';
      }
      if (levelId == PhysicsForest.expandLabId) {
        return '${AppRoutes.scienceHeatLab}?mode=expand';
      }
      if (levelId == PhysicsForest.pressureLabId) {
        return AppRoutes.sciencePressureLab;
      }
      if (levelId == PhysicsForest.chargeLabId) {
        return '${AppRoutes.scienceElectricLab}?mode=charge';
      }
      if (levelId == PhysicsForest.circuitLabId) {
        return '${AppRoutes.scienceElectricLab}?mode=circuit';
      }
      if (levelId == PhysicsForest.magnetLabId) {
        return '${AppRoutes.scienceElectricLab}?mode=magnet';
      }
      if (levelId == PhysicsForest.projectileLabId) {
        return AppRoutes.scienceProjectileLab;
      }
    }
    return '${AppRoutes.scienceTopic}?levelId=$levelId';
  }

  void _playAnswerSound(bool correct) {
    final effectsEnabled = ref.read(soundEffectsEnabledProvider);
    if (!effectsEnabled) return;
    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      unawaited(sound.playCorrect());
    } else {
      unawaited(sound.playWrong());
    }
  }

  /// 개념 쪽에 이어 붙는 개념 문제 문항. 개념 문제 전용 문항(`-K-`)은 따로 만든 등록부에서,
  /// 그 밖의 id는 연습 문항을 id로 찾아 재사용한다.
  SciencePredictItem? _checkItemFor(String id) {
    if (ScienceConceptChecks.isCheckId(id)) {
      return ScienceConceptChecks.itemFor(id);
    }
    final pool = _checkPool ??= {
      for (final item in PhysicsCurriculumPractice.forTopic(
        PhysicsForest.topicIdOf(widget.levelId),
      ))
        item.id: item,
    };
    return pool[id];
  }

  ScienceMemoryPack? get _memory {
    final topic = PhysicsForest.topicIdOf(widget.levelId);
    if (ScienceHigh1Json.isHigh1Topic(topic) ||
        ScienceMiddle1Json.isMiddle1Topic(topic)) {
      return null;
    }
    return ScienceMemoryPacks.forTopic(topic);
  }

  int? get _quizIndex {
    final memory = _memory;
    if (memory == null) return null;
    if (memory.isEmpty && memory.quizzes.isEmpty) return null;
    final qi =
        _pageIndex -
        PhysicsCurriculumPages.forLevelId(widget.levelId).length -
        1;
    if (qi < 0 || qi >= memory.quizzes.length) return null;
    return qi;
  }

  void _onQuizResult(bool correct) {
    _playAnswerSound(correct);
    final qi = _quizIndex;
    final memory = _memory;
    if (qi == null || memory == null) return;
    _quizResults[qi] = correct;
    final n = _quizResults.values.where((v) => v).length;
    if (_quizResults.length == memory.quizzes.length) {
      unawaited(
        recordSchoolLesson(
          ref,
          subject: 'science',
          stageId: widget.levelId,
          correct: n,
          total: memory.quizzes.length,
        ),
      );
    }
    unawaited(
      ref
          .read(scienceScoreRepositoryProvider)
          .saveTheoryBest(
            levelId: widget.levelId,
            correct: n,
            total: memory.quizzes.length,
          ),
    );
  }

  /// 마지막 연습 문제를 확인한 시점에 한 번 정산한다(개념 + 연습 합산, 별 3개면 환급).
  Future<void> _settlePilot(int correct, int total) async {
    final topic = _pilotTopic;
    if (topic == null || _settleStarted) return;
    _settleStarted = true;
    var outcome = await _starFlow.settle(
      topic,
      conceptIds: ScienceConceptChecks.idsOfTopic(topic),
      practiceCorrect: correct,
      practiceTotal: total,
    );
    outcome ??= ScienceStarOutcome(
      conceptTotal: 0,
      conceptCorrect: 0,
      practiceTotal: total,
      practiceCorrect: correct,
      conceptSpent: 0,
      practiceSpent: 0,
    );
    if (!mounted) return;
    // 지도 별·학교 기록에는 개념 + 연습 합산 점수만 남긴다(연습 단독 점수는 저장하지 않는다).
    unawaited(
      recordSchoolLesson(
        ref,
        subject: 'science',
        stageId: widget.levelId,
        correct: outcome.correct,
        total: outcome.total,
      ),
    );
    // 합산 점수를 연습 노드 기록에 남긴다(기존 최고 기록보다 높을 때만 바뀐다).
    await ref
        .read(scienceScoreRepositoryProvider)
        .savePracticeBest(
          levelId: widget.levelId,
          correct: outcome.correct,
          total: outcome.total,
        );
    if (!mounted) return;
    setState(() => _outcome = outcome);
  }

  /// 개념 문제를 확인할 때: 새 별 흐름의 단원이면 결과를 남긴다(첫 시도만).
  void _onCheckAnswered(String id, bool correct) {
    final topic = _pilotTopic;
    if (topic == null || !_pilotReady) return;
    unawaited(_starFlow.recordConcept(topic, id, correct));
  }

  void _recordPractice(bool correct, int total) {
    if (_pilotTopic != null) {
      // 새 별 흐름에서는 첫 시도만 센다(이전으로 돌아가 다시 답해도 바뀌지 않는다).
      _practiceResults.putIfAbsent(_practiceIndex, () => correct);
    } else {
      _practiceResults[_practiceIndex] = correct;
    }
    if (_practiceResults.length < total) return;
    final n = _practiceResults.values.where((v) => v).length;
    if (_pilotTopic != null) {
      // 새 별 흐름(파일럿 단원): 연습 단독 점수는 저장하지 않고 합산 점수만 정산한다.
      if (_pilotReady) unawaited(_settlePilot(n, total));
      return;
    }
    unawaited(_refundStarIfHigh(n, total));
    unawaited(
      recordSchoolLesson(
        ref,
        subject: 'science',
        stageId: widget.levelId,
        correct: n,
        total: total,
      ),
    );
    unawaited(
      ref
          .read(scienceScoreRepositoryProvider)
          .savePracticeBest(levelId: widget.levelId, correct: n, total: total),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = PhysicsForest.byId(widget.levelId);
    final title = level == null
        ? '과학'
        : '${level.kindLabelKo} · ${level.titleKo}';
    final isPractice = _isPractice;
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    if (_high1Loading || _high1Error != null) {
      return StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: _topicAppBar(level, title),
          body: Center(
            child: _high1Error == null
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      '과학 콘텐츠를 불러오지 못했어요.\n$_high1Error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
          ),
        ),
      );
    }
    if (_pilotTopic != null) {
      if (_pilotBlocked) {
        if (!_adBusy && blueStars >= _pilotNeeded) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _unblockPilot());
        }
        return StarryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              children: [
                BlueStarDepletedPanel(
                  homeRoute: AppRoutes.classroomScience,
                  leaveRoute: AppRoutes.scienceTraining,
                  title: '하늘 별이 부족해요',
                  message:
                      '이 학습에는 하늘 별 $_pilotNeeded개가 필요해요.\n'
                      '광고를 보거나 만능별로 바꿀 수 있어요.',
                  onWatchAd: _watchAdsToEnter,
                ),
                if (_adBusy)
                  const Positioned.fill(
                    child: AbsorbPointer(
                      child: ColoredBox(
                        color: Color(0xAA000000),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 12),
                              Text(
                                '광고를 불러오는 중이에요',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
      if (!_pilotReady) {
        return const StarryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      }
    }
    if (isPractice &&
        _pilotTopic == null &&
        !_starCharged &&
        blueStars < StarEconomy.lessonAttemptCost) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlueStarDepletedPanel(
            homeRoute: AppRoutes.classroomScience,
            leaveRoute: AppRoutes.scienceTraining,
          ),
        ),
      );
    }
    if (isPractice && !_starCharged && _pilotTopic == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
    }

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _topicAppBar(level, title),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(
              scaledSpacing(
                context,
                deviceLayoutOf(context) == DeviceLayout.tablet ? 10 : 6,
              ),
            ),
            child: isPractice
                ? (_retryItems != null
                      ? _retryBook()
                      : (_showResult && _pilotTopic != null
                            ? _result()
                            : _practice()))
                : _concept(level),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _topicAppBar(ScienceLevel? level, String title) {
    final structured = scienceLevelUsesStageTabs(widget.levelId);
    final topic = PhysicsForest.topicIdOf(widget.levelId);
    return AppBar(
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.appBarTitle(context),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _leave,
      ),
      actions: [
        if (structured)
          IconButton(
            tooltip: 'O/X 지문 DB',
            onPressed: () =>
                context.push('${AppRoutes.scienceStatements}?topicId=$topic'),
            icon: const Icon(Icons.rule_rounded),
          ),
        const WalletStarAppBarAction(focus: StarKind.blue),
      ],
      // 휴대폰(짧은 변 600dp 미만)은 화면이 좁아 개념/연습/실전/심화 탭을 두지 않는다.
      // 학습 선택 화면에서 각 단계로 들어올 수 있다. 태블릿에서만 탭을 보인다.
      bottom: structured && deviceLayoutOf(context) == DeviceLayout.tablet
          ? PreferredSize(
              preferredSize: const Size.fromHeight(44),
              child: _ScienceLevelTabs(
                levelId: widget.levelId,
                onSelect: (id) => context.go(_pathFor(id)),
              ),
            )
          : null,
    );
  }

  Widget _concept(ScienceLevel? level) {
    return ScienceConceptBook(
      pages: PhysicsCurriculumPages.forLevelId(widget.levelId),
      pageIndex: _pageIndex,
      onPageChanged: (i) => setState(() => _pageIndex = i),
      header: level?.subtitleKo ?? '과학',
      onFinished: _leave,
      onBackToList: _leave,
      onNextUnit: _goNextUnit,
      hasNextUnit: _nextLevelId != null,
      nextUnitLabel: PhysicsForest.nextCtaLabel(widget.levelId),
      memory: _memory,
      onQuizResult: _onQuizResult,
      checkResolver: _checkItemFor,
      onCheckResult: _playAnswerSound,
      onCheckAnswered: _onCheckAnswered,
      onShortCheckReviewed: (check, review) {
        if (!review) return;
        unawaited(
          ref
              .read(scienceFavoriteRecordProvider)
              .add(check.id, type: ScienceFavoriteType.shortCheck),
        );
      },
    );
  }

  Widget _practice() {
    final items = _practiceItems;
    final level = PhysicsForest.byId(widget.levelId);
    final item = items.isEmpty
        ? null
        : items[_practiceIndex.clamp(0, items.length - 1)];
    final favorites = ref.read(scienceFavoriteRecordProvider);
    final canFavorite = level?.isExam == true && item != null;
    return SciencePracticeBook(
      title: '${level?.kindLabelKo ?? '연습'} · ${level?.titleKo ?? '과학'}',
      items: items,
      itemIndex: _practiceIndex,
      selected: _practiceSelected,
      answered: _practiceAnswered,
      onSelect: (i) {
        setState(() {
          if (_practiceAnswered) return;
          _practiceSelected = i;
        });
      },
      onPrev: () {
        setState(() {
          _practiceIndex = (_practiceIndex - 1).clamp(0, items.length - 1);
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
      onNext: () {
        setState(() {
          if (!_practiceAnswered) {
            _practiceAnswered = true;
            if (items.isNotEmpty) {
              final item = items[_practiceIndex.clamp(0, items.length - 1)];
              final correct = _practiceSelected == item.correctIndex;
              _playAnswerSound(correct);
              _recordPractice(correct, items.length);
            }
            return;
          }
          if (_practiceIndex >= items.length - 1) {
            return;
          }
          _practiceIndex += 1;
          _practiceSelected = null;
          _practiceAnswered = false;
        });
      },
      onBackToList: _leave,
      onNextUnit: _goNextUnit,
      hasNextUnit: _nextLevelId != null,
      nextUnitLabel: PhysicsForest.nextCtaLabel(widget.levelId),
      onShowResult: _pilotTopic != null && _pilotReady
          ? () => setState(() => _showResult = true)
          : null,
      favorite: canFavorite && favorites.isFavorite(item.id),
      onToggleFavorite: canFavorite
          ? () {
              unawaited(
                favorites.toggle(item.id, type: ScienceFavoriteType.exam).then((
                  _,
                ) {
                  if (mounted) setState(() {});
                }),
              );
            }
          : null,
    );
  }

  Widget _result() {
    final outcome = _outcome;
    if (outcome == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final level = PhysicsForest.byId(widget.levelId);
    return ScienceStageResult(
      title: '연습 1 · ${level?.titleKo ?? '과학'}',
      outcome: outcome,
      onNextUnit: _goNextUnit,
      hasNextUnit: _nextLevelId != null,
      nextUnitLabel: PhysicsForest.nextCtaLabel(widget.levelId),
      onBackToList: _leave,
      onRetryWrong: outcome.wrong > 0 ? _startRetry : null,
      retryCorrect: _retryCorrect,
      retryTotal: _retryTotal,
    );
  }

  /// 틀린 문제(개념 → 연습 순)를 다시 모은다. 개념은 저장된 첫 시도 결과가 맞지 않은 것.
  List<SciencePredictItem> _wrongItems() {
    final topic = _pilotTopic;
    final outcome = _outcome;
    if (topic == null || outcome == null) return const [];
    final random = Random();
    final out = <SciencePredictItem>[];
    if (outcome.conceptTotal > 0) {
      final saved = ref
          .read(scienceStarSessionRepositoryProvider)
          .conceptResults(topic);
      for (final id in ScienceConceptChecks.idsOfTopic(topic)) {
        if (saved[id] == true) continue;
        final item = ScienceConceptChecks.itemFor(id);
        if (item != null) out.add(item.shuffledChoices(random));
      }
    }
    for (var i = 0; i < _practiceItems.length; i++) {
      if (_practiceResults[i] == false) {
        out.add(_practiceItems[i].shuffledChoices(random));
      }
    }
    return out;
  }

  void _startRetry() {
    final items = _wrongItems();
    if (items.isEmpty) return;
    setState(() {
      _retryItems = items;
      _retryIndex = 0;
      _retrySelected = null;
      _retryAnswered = false;
      _retryResults.clear();
    });
  }

  Widget _retryBook() {
    final items = _retryItems ?? const <SciencePredictItem>[];
    final level = PhysicsForest.byId(widget.levelId);
    return SciencePracticeBook(
      title: '오답 다시 풀기 · ${level?.titleKo ?? '과학'}',
      items: items,
      itemIndex: _retryIndex,
      selected: _retrySelected,
      answered: _retryAnswered,
      onSelect: (i) {
        setState(() {
          if (_retryAnswered) return;
          _retrySelected = i;
        });
      },
      onPrev: () {
        setState(() {
          _retryIndex = (_retryIndex - 1).clamp(0, items.length - 1);
          _retrySelected = null;
          _retryAnswered = false;
        });
      },
      onNext: () {
        setState(() {
          if (!_retryAnswered) {
            _retryAnswered = true;
            final item = items[_retryIndex.clamp(0, items.length - 1)];
            final correct = _retrySelected == item.correctIndex;
            _playAnswerSound(correct);
            _retryResults.putIfAbsent(_retryIndex, () => correct);
            return;
          }
          if (_retryIndex >= items.length - 1) return;
          _retryIndex += 1;
          _retrySelected = null;
          _retryAnswered = false;
        });
      },
      onBackToList: _leave,
      onShowResult: () => setState(() {
        _retryCorrect = _retryResults.values.where((v) => v).length;
        _retryTotal = items.length;
        _retryItems = null;
        _showResult = true;
      }),
    );
  }
}

class _ScienceLevelTabs extends StatelessWidget {
  const _ScienceLevelTabs({required this.levelId, required this.onSelect});

  final String levelId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final topic = PhysicsForest.topicIdOf(levelId);
    const tabs = [('T', '개념'), ('P', '연습'), ('X', '실전'), ('A', '심화')];
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          for (final tab in tabs)
            if (PhysicsForest.byId('$topic-${tab.$1}') != null)
              Expanded(
                child: TextButton(
                  onPressed: levelId == '$topic-${tab.$1}'
                      ? null
                      : () => onSelect('$topic-${tab.$1}'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    disabledForegroundColor: const Color(0xFFFFF59D),
                    shape: const RoundedRectangleBorder(),
                  ),
                  child: Text(
                    tab.$2,
                    style: TextStyle(
                      fontWeight: levelId == '$topic-${tab.$1}'
                          ? FontWeight.w900
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
