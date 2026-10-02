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
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/data/force_mechanics_cycle2.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_pages.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/data/science_memory_packs.dart';
import 'package:morpheusmath/features/science/data/science_subject_forest.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_concept_book.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';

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

  bool get _isPractice {
    final level = PhysicsForest.byId(widget.levelId);
    return level?.isQuiz ??
        (widget.levelId.endsWith('-P') || widget.levelId.endsWith('-A'));
  }

  @override
  void initState() {
    super.initState();
    _bindLevel(widget.levelId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  Future<void> _chargeStar() async {
    if (!mounted || !_isPractice || _starCharged || _starChargeStarted) return;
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
    _practiceItems = _shuffledPracticeFor(levelId);
    _starCharged = false;
    _starChargeStarted = false;
    _starRefunded = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
  }

  List<SciencePredictItem> _shuffledPracticeFor(String levelId) {
    final random = Random();
    final items = PhysicsCurriculumPractice.forLevelId(levelId)
        .map((item) => item.shuffledChoices(random))
        .toList()
      ..shuffle(random);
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

  ScienceMemoryPack? get _memory =>
      ScienceMemoryPacks.forTopic(PhysicsForest.topicIdOf(widget.levelId));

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

  void _recordPractice(bool correct, int total) {
    _practiceResults[_practiceIndex] = correct;
    if (_practiceResults.length < total) return;
    final n = _practiceResults.values.where((v) => v).length;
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
    if (isPractice &&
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
    if (isPractice && !_starCharged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
    }

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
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
          actions: const [
            WalletStarAppBarAction(focus: StarKind.blue),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(
              scaledSpacing(
                context,
                deviceLayoutOf(context) == DeviceLayout.tablet ? 10 : 6,
              ),
            ),
            child: isPractice ? _practice() : _concept(level),
          ),
        ),
      ),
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
    );
  }

  Widget _practice() {
    final items = _practiceItems;
    final level = PhysicsForest.byId(widget.levelId);
    return SciencePracticeBook(
      title:
          '${level?.isAdvanced == true ? '심화 1' : '연습 1'} · ${level?.titleKo ?? '과학'}',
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
    );
  }
}
