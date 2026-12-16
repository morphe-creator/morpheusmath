import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_letter_grade.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/history/data/history_world_exam.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/social/data/social_assessment.dart';
import 'package:morpheusmath/features/social/data/social_integrated_books.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_glossary_dialog.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/data/school_record_repository.dart';

/// 연습문제에서 한 번에 고를 수 있는 최소 문항 수.
const socialPracticeMinSession = 20;

/// 연습문제에서 한 화면에 무작위로 뽑는 문항 수.
const socialPracticeRoundSize = 10;

/// 20문항부터 10문항씩, 문제 수를 넘지 않는 선택지.
List<int> socialPracticeSessionSizes(int bankSize) {
  if (bankSize < socialPracticeMinSession) return const [];
  return [
    for (
      var count = socialPracticeMinSession;
      count <= bankSize;
      count += socialPracticeRoundSize
    )
      count,
  ];
}

/// 문제 은행에서 [count]개를 중복 없이 섞어 뽑는다.
List<SocialQuestion> socialPracticeQueue(
  List<SocialQuestion> bank,
  int count,
  Random random,
) {
  final pool = [...bank]..shuffle(random);
  return pool.take(count).toList(growable: false);
}

/// 뽑힌 문항을 10개씩 자른 한 묶음.
List<SocialQuestion> socialPracticeRound(
  List<SocialQuestion> queue,
  int cursor,
) {
  final end = min(cursor + socialPracticeRoundSize, queue.length);
  if (cursor >= queue.length || cursor < 0) return const [];
  return queue.sublist(cursor, end);
}

/// 통합사회2 개념문제·연습문제·실전문제. 자료와 보기를 종이 위에 둔다.
class SocialIntegratedQuizScreen extends StatefulWidget {
  const SocialIntegratedQuizScreen({
    super.key,
    required this.unitId,
    required this.layerName,
    this.homeworkMode = false,
    this.assignmentId,
    this.assessmentId,
    this.assessmentUnits = '',
    this.assessmentCount = 0,
  });

  final String unitId;
  final String layerName;
  final bool homeworkMode;
  final String? assignmentId;
  final String? assessmentId;
  final String assessmentUnits;
  final int assessmentCount;

  @override
  State<SocialIntegratedQuizScreen> createState() =>
      _SocialIntegratedQuizScreenState();
}

class _SocialIntegratedQuizScreenState
    extends State<SocialIntegratedQuizScreen> {
  List<_FacingQuestion> _items = const [];
  List<SocialQuestion> _practiceQueue = const [];
  var _practiceCursor = 0;
  int? _practiceTotal;
  var _index = 0;
  int? _selected;
  var _answered = false;
  final List<bool> _marks = [];
  int? _resultStars;
  var _payReady = true;
  var _payBlocked = false;
  int? _entryCost;
  var _homeworkCompleted = false;
  // Star saves run in order; leaving / moving on waits for this chain.
  Future<void> _starSave = Future<void>.value();

  SocialIntegratedUnit? get _unit => socialIntegratedById(widget.unitId);

  LessonTrack get _track => socialTrackOf(widget.unitId);

  SocialProblemLayer? get _layer => SocialProblemLayer.byName(widget.layerName);

  SocialAssessmentKind? get _assessment =>
      SocialAssessmentKind.byId(widget.assessmentId);

  SocialBook? get _assessmentBook {
    for (final raw in widget.assessmentUnits.split(',')) {
      final id = raw.trim();
      if (id.startsWith('INT1-')) return SocialBook.int1;
      if (id.startsWith('INT2-')) return SocialBook.int2;
    }
    return null;
  }

  bool get _needsPracticePicker {
    final unit = _unit;
    final layer = _layer;
    if (unit == null || layer != SocialProblemLayer.practice) return false;
    if (_practiceTotal != null) return false;
    return socialPracticeSessionSizes(unit.practiceQuestions.length).isNotEmpty;
  }

  bool get _hasNextPracticeRound =>
      _practiceTotal != null &&
      _practiceCursor + _items.length < _practiceQueue.length;

  String get _progressLabel {
    if (_practiceTotal == null) return '${_index + 1}/${_items.length}';
    final start = _practiceCursor + 1;
    final end = _practiceCursor + _items.length;
    return '${_index + 1}/${_items.length} · $start-$end/$_practiceTotal';
  }

  @override
  void initState() {
    super.initState();
    final assessment = _assessment;
    if (assessment != null) {
      if (assessment.blueCost > 0 && !widget.homeworkMode) {
        _payReady = false;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _chargeAssessment(),
        );
      } else {
        _items = _assessmentItems();
      }
      return;
    }
    final unit = _unit;
    final layer = _layer;
    if (!widget.homeworkMode &&
        layer == SocialProblemLayer.practice &&
        unit != null &&
        unit.number > StarEconomy.freeLessonChapterCount) {
      _payReady = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargePractice());
    }
    if (unit == null || layer == null || _needsPracticePicker) return;
    _items = _face(
      unit.questionsFor(layer),
      Random(unit.id.hashCode ^ layer.index),
    );
  }

  List<_FacingQuestion> _face(List<SocialQuestion> questions, Random random) {
    return [
      for (final question in questions) _FacingQuestion(question, random),
    ];
  }

  void _beginPractice(int count) {
    final bank = _unit?.practiceQuestions ?? const <SocialQuestion>[];
    final random = Random();
    final queue = socialPracticeQueue(bank, count, random);
    setState(() {
      _practiceQueue = queue;
      _practiceTotal = count;
      _practiceCursor = 0;
      _items = _face(socialPracticeRound(queue, 0), random);
      _index = 0;
      _selected = null;
      _answered = false;
      _marks.clear();
      _resultStars = null;
    });
  }

  Future<void> _chargePractice() async {
    if (widget.homeworkMode) {
      if (mounted) setState(() => _payReady = true);
      return;
    }
    final container = lessonContainerOf(context);
    if (!mounted) return;
    if (container == null) {
      setState(() => _payReady = true);
      return;
    }
    final store = container.read(lessonMasteryStoreProvider);
    final wallet = container.read(gamificationRepositoryProvider);
    final plan = lessonEntryPlan(
      store: store,
      track: _track,
      levelId: widget.unitId,
      stage: LessonStage.practice,
    );
    if (plan.cost <= 0) {
      setState(() => _payReady = true);
      return;
    }
    if (wallet.blueStars < plan.cost) {
      setState(() {
        _payReady = true;
        _payBlocked = true;
      });
      return;
    }
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: _track,
      levelId: widget.unitId,
      stage: LessonStage.practice,
      category: socialLedgerCategoryOf(widget.unitId),
      labelKo: isHistoryWorldUnitId(widget.unitId) ? '세계사 연습문제' : '사회 연습문제',
    );
    if (ok) container.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    setState(() {
      _payReady = true;
      _payBlocked = !ok;
      if (ok) _entryCost = plan.cost;
    });
  }

  /// 중간·기말은 이용권과 상관없이 들어올 때마다 하늘별을 뺀다.
  /// 고른 문항 수보다 문제가 적으면 빼지 않는다.
  Future<void> _chargeAssessment() async {
    final kind = _assessment;
    final cost = kind?.blueCost ?? 0;
    final items = _assessmentItems();
    if (kind == null || items.length != widget.assessmentCount) {
      if (!mounted) return;
      setState(() {
        _payReady = true;
        _items = const [];
      });
      return;
    }
    if (cost <= 0) {
      if (!mounted) return;
      setState(() {
        _payReady = true;
        _items = items;
      });
      return;
    }
    final container = lessonContainerOf(context);
    if (!mounted) return;
    if (container == null) {
      setState(() {
        _payReady = true;
        _items = items;
      });
      return;
    }
    final wallet = container.read(gamificationRepositoryProvider);
    if (wallet.blueStars < cost) {
      setState(() {
        _payReady = true;
        _payBlocked = true;
      });
      return;
    }
    final ok = await wallet.spendStars(
      StarKind.blue,
      cost,
      category: StarLedgerCategory.socialLesson,
      labelKo: kind.labelKo,
      contentId:
          '${_assessmentBook == SocialBook.int2 ? 'INT2' : 'INT1'}-${kind.id}',
    );
    if (ok) container.invalidate(gamificationRepositoryProvider);
    if (!mounted) return;
    setState(() {
      _payReady = true;
      _payBlocked = !ok;
      if (ok) {
        _entryCost = cost;
        _items = items;
      }
    });
  }

  List<_FacingQuestion> _assessmentItems() {
    final layer = _layer;
    final kind = _assessment;
    final book = _assessmentBook;
    final count = widget.assessmentCount;
    if (layer == null ||
        kind == null ||
        book == null ||
        !socialAssessmentCounts.contains(count)) {
      return const [];
    }
    final allowed = {
      for (final unit in socialAssessmentUnits(kind, book)) unit.id,
    };
    final units = <SocialIntegratedUnit>[];
    for (final id in widget.assessmentUnits.split(',')) {
      final trimmed = id.trim();
      if (trimmed.isEmpty || !allowed.contains(trimmed)) continue;
      final unit = socialIntegratedById(trimmed);
      if (unit != null) units.add(unit);
    }
    final pool = socialAssessmentPool(units, layer);
    if (pool.length < count) return const [];
    final random = Random();
    final drawn = socialAssessmentDraw(pool, count, random);
    if (drawn.length != count) return const [];
    if (layer != SocialProblemLayer.exam) return _face(drawn, random);
    final items = <_FacingQuestion>[];
    int? previousCorrect;
    for (final question in drawn) {
      final face = _FacingQuestion(
        question,
        random,
        avoidCorrectDisplay: previousCorrect,
      );
      items.add(face);
      previousCorrect = face.correctDisplay;
    }
    return items;
  }

  List<Widget> _assessmentSpentLine() {
    final cost = _entryCost;
    if (cost == null || cost <= 0) return const [];
    return [
      Text(
        '하늘별 $cost개를 사용했습니다.',
        key: const ValueKey('social-assess-spent'),
        style: const TextStyle(
          color: SocialStudyChrome.inkSoft,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _entryBanner() {
    final cost = _entryCost;
    if (cost == null) return const [];
    return [SocialLessonChargeNotice(cost: cost), const SizedBox(height: 8)];
  }

  LessonStage? get _stage => switch (_layer) {
    SocialProblemLayer.concept => LessonStage.concept,
    SocialProblemLayer.practice => LessonStage.practice,
    SocialProblemLayer.exam => LessonStage.exam,
    null => null,
  };

  LessonMasteryStore? get _storeOrNull {
    final container = lessonContainerOf(context);
    if (container == null) return null;
    try {
      return container.read(lessonMasteryStoreProvider);
    } on Object {
      return null;
    }
  }

  int? _storedStars(LessonStage stage) {
    final unit = _unit;
    final store = _storeOrNull;
    if (unit == null || store == null) return null;
    return store.bestStars(_track, unit.id, stage);
  }

  bool get _treeOwned => socialTreeOwned(_storeOrNull, widget.unitId);

  int _starsFor(List<bool> marks) {
    final correct = marks.where((mark) => mark).length;
    if (_layer == SocialProblemLayer.practice) {
      return LessonStarPolicy.starsFromAccuracy(
        correct: correct,
        total: marks.length,
      );
    }
    return LessonStarPolicy.starsFromWrongs(marks.length - correct);
  }

  String? _sessionGrade() {
    if (_marks.isEmpty) return null;
    final correct = _marks.where((mark) => mark).length;
    return LessonLetterGrade.fromScore(correct: correct, total: _marks.length);
  }

  Widget _gradeLine({Key? key}) {
    final grade = _sessionGrade();
    if (grade == null) return const SizedBox.shrink();
    final correct = _marks.where((mark) => mark).length;
    return Text(
      '등급 $grade · $correct/${_marks.length}',
      key: key ?? const ValueKey('social-result-grade'),
      textAlign: TextAlign.right,
      style: const TextStyle(
        color: SocialStudyChrome.ink,
        fontWeight: FontWeight.w900,
        height: 1.35,
      ),
    );
  }

  int? get _titleStars {
    final stage = _stage;
    if (stage == null) return null;
    if (_resultStars != null) return _resultStars;
    return _storedStars(stage);
  }

  int _gateStars(LessonStage stage) {
    final stored = _storedStars(stage) ?? 0;
    final now = _stage == stage ? (_resultStars ?? 0) : 0;
    return stored > now ? stored : now;
  }

  void _nextPracticeRound() {
    final next = _practiceCursor + socialPracticeRoundSize;
    setState(() {
      _practiceCursor = next;
      _items = _face(socialPracticeRound(_practiceQueue, next), Random());
      _index = 0;
      _selected = null;
      _answered = false;
    });
  }

  Future<void> _flushStarSave() async {
    try {
      await _starSave;
    } catch (e) {
      debugPrint('social star save wait: $e');
    }
  }

  Future<void> _leave() async {
    await _flushStarSave();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(socialRouteBaseOf(widget.unitId));
    }
  }

  void _confirmAnswer() {
    final correct = _selected == _items[_index].correctDisplay;
    if (isHistoryWorldUnitId(widget.unitId) &&
        _layer == SocialProblemLayer.practice) {
      final facing = _items[_index];
      final picked = _selected;
      unawaited(
        HistoryWrongRepository.applyCaptured(
          classroom: HistoryWrongClassroom.world,
          item: HistoryWorldExam.facedPredictItem(
            facing.question,
            facing.order,
          ),
          pickedIndex: picked,
          correct: correct,
          levelId: widget.unitId,
          labels: HistoryWorldExam.labelsForUnit(widget.unitId),
        ),
      );
    }

    final last = _index >= _items.length - 1;
    final done = last && !_hasNextPracticeRound;
    setState(() {
      _answered = true;
      _marks.add(correct);
      if (done) _resultStars = _starsFor(_marks);
    });
    if (done && _assessment == null) {
      final stage = _stage;
      final container = lessonContainerOf(context);
      final stars = _resultStars;
      if (container != null && stage != null && stars != null) {
        final store = container.read(lessonMasteryStoreProvider);
        final track = _track;
        final unitId = widget.unitId;
        _starSave = _starSave.then((_) async {
          try {
            await store.recordBest(
              track: track,
              chapterKey: unitId,
              stage: stage,
              stars: stars,
            );
          } catch (e) {
            debugPrint('social star save: $e');
          }
          // Invalidate only after the write finished so readers see the new best.
          try {
            container.invalidate(lessonMasteryStoreProvider);
          } catch (_) {}
        });
      }
      _completeHomeworkIfNeeded();
      _recordSchoolLesson();
    }
    final soundScope = lessonContainerOf(context);
    if (soundScope != null) {
      playQuizAnswerSoundIn(soundScope, correct);
    }
  }

  /// 친구·선생님 진도 요약에 사회 기록을 남긴다 (국어·역사와 같은 저장소).
  Future<void> _recordSchoolLesson() async {
    if (_marks.isEmpty) return;
    // 세계사(HST3-)는 아직 학교 기록(subject) 요약에 연결하지 않는다.
    if (isHistoryWorldUnitId(widget.unitId)) return;
    final container = lessonContainerOf(context);
    if (container == null) return;
    try {
      final score = (_marks.where((mark) => mark).length * 100 / _marks.length)
          .round();
      await SchoolRecordRepository(
        container.read(sharedPreferencesProvider),
      ).save(subject: 'social', stageId: widget.unitId, score: score);
      container.read(cloudSyncServiceProvider).schedulePush();
    } catch (e) {
      debugPrint('social school record: $e');
    }
  }

  Future<void> _completeHomeworkIfNeeded() async {
    if (!widget.homeworkMode || _homeworkCompleted) return;
    final id = widget.assignmentId ?? HomeworkPlaySession.assignmentId;
    if (id == null || id.isEmpty || _marks.isEmpty) return;
    _homeworkCompleted = true;
    final score = ((_marks.where((mark) => mark).length / _marks.length) * 100)
        .round();
    try {
      final container = lessonContainerOf(context);
      if (container != null) {
        await container
            .read(assignmentRepositoryProvider)
            .markComplete(id, score: score);
      }
    } finally {
      HomeworkPlaySession.clear();
    }
  }

  Widget _finishButton(SocialIntegratedUnit unit, SocialProblemLayer layer) {
    final owned = _treeOwned;
    final next = socialIntegratedNext(unit.id);
    final practiceOk =
        owned ||
        LessonStarPolicy.canEnterPractice(_gateStars(LessonStage.concept));
    final examOk =
        owned ||
        LessonStarPolicy.canEnterExam(_gateStars(LessonStage.practice));
    final nextOk =
        owned ||
        LessonStarPolicy.canEnterNextConcept(_gateStars(LessonStage.exam));
    if (layer == SocialProblemLayer.concept) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _gradeLine(),
          const SizedBox(height: 6),
          if (!practiceOk) ...[
            const Text(
              '별 2개 이상이 되면 연습문제로 갈 수 있어요.',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: SocialStudyChrome.inkSoft,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                key: const ValueKey('social-concept-leave'),
                onPressed: _leave,
                style: OutlinedButton.styleFrom(
                  foregroundColor: SocialStudyChrome.seal,
                  side: const BorderSide(color: SocialStudyChrome.seal),
                ),
                child: const Text('나가기'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('social-next-practice'),
                onPressed: practiceOk
                    ? () async {
                        await _flushStarSave();
                        if (!mounted) return;
                        context.push(
                          '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=practice',
                        );
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: SocialStudyChrome.seal,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: SocialStudyChrome.paperDeep,
                  disabledForegroundColor: SocialStudyChrome.inkSoft,
                ),
                child: const Text('연습문제로'),
              ),
            ],
          ),
        ],
      );
    }
    if (layer == SocialProblemLayer.practice && examOk) {
      return _withGrade(
        _nextFilled(
          key: const ValueKey('social-next-exam'),
          label: '실전문제로',
          onPressed: () async {
            await _flushStarSave();
            if (!mounted) return;
            context.push(
              '${socialRouteBaseOf(unit.id)}/quiz?unit=${unit.id}&layer=exam',
            );
          },
        ),
      );
    }
    if (layer == SocialProblemLayer.exam &&
        nextOk &&
        next != null &&
        next.hasNotes) {
      return _withGrade(
        _nextFilled(
          key: const ValueKey('social-next-concept'),
          label: '다음 개념',
          onPressed: () async {
            await _flushStarSave();
            if (!mounted) return;
            context.push('${socialRouteBaseOf(next.id)}/notes?unit=${next.id}');
          },
        ),
      );
    }
    final hint = switch (layer) {
      SocialProblemLayer.concept => '별 2개 이상이 되면 연습문제로 갈 수 있어요.',
      SocialProblemLayer.practice => '정답률 90% 이상이 되면 실전문제로 갈 수 있어요.',
      SocialProblemLayer.exam =>
        next == null || !next.hasNotes
            ? '다음 단원의 개념 정리는 아직 없어요.'
            : '별 2개 이상이 되면 다음 개념으로 갈 수 있어요.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _gradeLine(),
        const SizedBox(height: 6),
        Text(
          hint,
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: SocialStudyChrome.inkSoft,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 6),
        OutlinedButton(
          onPressed: _leave,
          style: OutlinedButton.styleFrom(
            foregroundColor: SocialStudyChrome.seal,
            side: const BorderSide(color: SocialStudyChrome.seal),
          ),
          child: const Text('목록으로'),
        ),
      ],
    );
  }

  Widget _withGrade(Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [_gradeLine(), const SizedBox(height: 6), child],
    );
  }

  Widget _nextFilled({
    required Key key,
    required String label,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      key: key,
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: SocialStudyChrome.seal,
        foregroundColor: Colors.white,
      ),
      child: Text(label),
    );
  }

  Widget _buildAssessment(SocialAssessmentKind kind) {
    final layer = _layer;
    final title = layer == null
        ? kind.labelKo
        : '${kind.labelKo} · ${layer.labelKo}';
    if (!_payReady || _payBlocked || _items.isEmpty) {
      final message = _payBlocked
          ? '하늘 별 ${StarEconomy.socialAssessmentBlueCost}개가 필요해요.\n충전한 뒤 다시 들어와 주세요.'
          : !_payReady
          ? '하늘 별을 확인하고 있어요.'
          : '문제를 고르지 못했습니다.';
      return _QuizFrame(
        title: title,
        onBack: _leave,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                  ),
                ),
                if (_payBlocked) ...[
                  const SizedBox(height: 14),
                  StarRechargeEntryButton(
                    kind: StarKind.blue,
                    needed: StarEconomy.socialAssessmentBlueCost,
                    color: SocialStudyChrome.seal,
                    onResolved: () async {
                      if (!mounted) return;
                      setState(() {
                        _payBlocked = false;
                        _payReady = false;
                      });
                      await _chargeAssessment();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    final item = _items[_index];
    final last = _index >= _items.length - 1;
    final correctCount = _marks.where((mark) => mark).length;
    return _QuizFrame(
      title: title,
      onBack: _leave,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._assessmentSpentLine(),
          Row(
            children: [
              Expanded(
                child: Text(
                  kind.labelKo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                _progressLabel,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: _quizSplit(item, layer)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: _answered && last
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${LessonLetterGrade.fromScore(correct: correctCount, total: _items.length)}등급 · $correctCount/${_items.length}문항을 맞혔어요.',
                        key: const ValueKey('social-assess-score'),
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        key: const ValueKey('social-assess-leave'),
                        onPressed: _leave,
                        style: FilledButton.styleFrom(
                          backgroundColor: SocialStudyChrome.seal,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('나가기'),
                      ),
                    ],
                  )
                : FilledButton(
                    onPressed: _answered
                        ? () {
                            setState(() {
                              _index += 1;
                              _selected = null;
                              _answered = false;
                            });
                          }
                        : (_selected == null ? null : _confirmAnswer),
                    style: FilledButton.styleFrom(
                      backgroundColor: SocialStudyChrome.seal,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: SocialStudyChrome.paperDeep,
                      disabledForegroundColor: SocialStudyChrome.inkSoft,
                    ),
                    child: Text(_answered ? '다음 문제' : '확인'),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assessment = _assessment;
    if (assessment != null) return _buildAssessment(assessment);
    final unit = _unit;
    final layer = _layer;
    if (!_payReady || _payBlocked) {
      return _QuizFrame(
        title: unit == null
            ? (isHistoryWorldUnitId(widget.unitId) ? '역사학습소' : '사회학습소')
            : '${unit.number}단원 · ${layer?.labelKo ?? '문제'}',
        onBack: _leave,
        unit: unit,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _payBlocked
                      ? '하늘 별 ${StarEconomy.bluePracticeEntryCost}개가 필요해요.\n만능별로 바꾸거나 충전한 뒤 다시 들어와 주세요.'
                      : '하늘 별을 확인하고 있어요.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                    height: 1.45,
                  ),
                ),
                if (_payBlocked) ...[
                  const SizedBox(height: 14),
                  StarRechargeEntryButton(
                    kind: StarKind.blue,
                    needed: StarEconomy.bluePracticeEntryCost,
                    color: SocialStudyChrome.seal,
                    onResolved: () async {
                      if (!mounted) return;
                      setState(() {
                        _payBlocked = false;
                        _payReady = false;
                      });
                      await _chargePractice();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    if (unit != null && layer != null && _needsPracticePicker) {
      final sizes = socialPracticeSessionSizes(unit.practiceQuestions.length);
      return _QuizFrame(
        title: '${unit.number}단원 · ${layer.labelKo}',
        onBack: _leave,
        unit: unit,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ..._entryBanner(),
            Expanded(
              child: _PracticeSizePicker(
                bankSize: unit.practiceQuestions.length,
                sizes: sizes,
                onPick: _beginPractice,
              ),
            ),
          ],
        ),
      );
    }
    if (unit == null || layer == null || _items.isEmpty) {
      return _QuizFrame(
        title: isHistoryWorldUnitId(widget.unitId) ? '역사학습소' : '사회학습소',
        onBack: _leave,
        unit: unit,
        body: const Center(
          child: Text(
            '이 단원의 문제를 넣고 있어요.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }
    final item = _items[_index];
    final last = _index >= _items.length - 1;
    return _QuizFrame(
      title: '${unit.number}단원 · ${layer.labelKo}',
      titleStars: _titleStars,
      onBack: _leave,
      unit: unit,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._entryBanner(),
          Row(
            children: [
              Expanded(
                child: Text(
                  unit.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                _progressLabel,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: _quizSplit(item, layer)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: _answered && last && _hasNextPracticeRound
                ? FilledButton(
                    onPressed: _nextPracticeRound,
                    style: FilledButton.styleFrom(
                      backgroundColor: SocialStudyChrome.seal,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('다음 10문항'),
                  )
                : _answered && last
                ? _finishButton(unit, layer)
                : FilledButton(
                    onPressed: _answered
                        ? () {
                            setState(() {
                              _index += 1;
                              _selected = null;
                              _answered = false;
                            });
                          }
                        : (_selected == null ? null : _confirmAnswer),
                    style: FilledButton.styleFrom(
                      backgroundColor: SocialStudyChrome.seal,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: SocialStudyChrome.paperDeep,
                      disabledForegroundColor: SocialStudyChrome.inkSoft,
                    ),
                    child: Text(_answered ? '다음 문제' : '확인'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _quizSplit(_FacingQuestion item, SocialProblemLayer? layer) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: _QuestionCard(
            item: item,
            selected: _selected,
            answered: _answered,
            onSelect: (index) {
              setState(() {
                if (_answered) return;
                _selected = index;
              });
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: _ReadingCard(
            exam: layer == SocialProblemLayer.exam,
            answered: _answered,
            correct: _selected == item.correctDisplay,
            correctChoice: item.question.choices[item.question.answerIndex],
            why: item.question.explanation,
          ),
        ),
      ],
    );
  }
}

class _QuizFrame extends StatelessWidget {
  const _QuizFrame({
    required this.title,
    required this.onBack,
    required this.body,
    this.unit,
    this.titleStars,
  });

  final String title;
  final VoidCallback onBack;
  final Widget body;
  final SocialIntegratedUnit? unit;
  final int? titleStars;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(socialRouteBaseOf(unit?.id));
      },
      child: Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: '단원 맵',
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: SocialStudyChrome.ink,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (titleStars != null)
                            AchievementStarRow(stars: titleStars!),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SocialStudyChrome.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SocialReferenceButtons(unit: unit),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.item,
    required this.selected,
    required this.answered,
    required this.onSelect,
  });

  final _FacingQuestion item;
  final int? selected;
  final bool answered;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('social-question-card'),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        children: [
          if (!item.question.hasSourceTable)
            Text(item.stem, style: _questionTextStyle)
          else ...[
            if (item.question.group.trim().isNotEmpty) ...[
              Text(item.question.group.trim(), style: _questionTextStyle),
              const SizedBox(height: 10),
            ],
            if (item.question.source?.trim().isNotEmpty == true) ...[
              Text(item.question.source!.trim(), style: _questionTextStyle),
              const SizedBox(height: 10),
            ],
            SocialQuestionSourceTable(rows: item.question.sourceTable),
            const SizedBox(height: 12),
            Text(item.question.prompt.trim(), style: _questionTextStyle),
          ],
          const SizedBox(height: 14),
          for (var i = 0; i < item.question.choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ChoiceTile(
                label: item.question.choices[item.order[i]],
                number: i + 1,
                selected: selected == i,
                correct: answered && i == item.correctDisplay,
                wrong: answered && selected == i && i != item.correctDisplay,
                onTap: answered ? null : () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }

  static const _questionTextStyle = TextStyle(
    color: SocialStudyChrome.ink,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.45,
  );
}

class SocialQuestionSourceTable extends StatelessWidget {
  const SocialQuestionSourceTable({super.key, required this.rows});

  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final columnCount = rows.fold<int>(
      0,
      (count, row) => max(count, row.length),
    );
    if (columnCount == 0) return const SizedBox.shrink();
    final width = 72.0 + max(0, columnCount - 1) * 88.0;
    return SingleChildScrollView(
      key: const ValueKey('social-question-source-table'),
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: width,
        child: Table(
          border: TableBorder.all(color: SocialStudyChrome.line),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: {
            0: const FixedColumnWidth(72),
            for (var i = 1; i < columnCount; i++) i: const FixedColumnWidth(88),
          },
          children: [
            for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
              TableRow(
                decoration: BoxDecoration(
                  color: rowIndex == 0
                      ? const Color(0xFFE5DDD0)
                      : SocialStudyChrome.paper,
                ),
                children: [
                  for (
                    var columnIndex = 0;
                    columnIndex < columnCount;
                    columnIndex++
                  )
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 9,
                      ),
                      child: Text(
                        columnIndex < rows[rowIndex].length
                            ? rows[rowIndex][columnIndex]
                            : '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          fontSize: 13,
                          fontWeight: rowIndex == 0 || columnIndex == 0
                              ? FontWeight.w900
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.number,
    required this.selected,
    required this.correct,
    required this.wrong,
    required this.onTap,
  });

  final String label;
  final int number;
  final bool selected;
  final bool correct;
  final bool wrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? const Color(0xFFE5F4EC)
        : wrong
        ? const Color(0xFFF8E4DC)
        : selected
        ? const Color(0xFFE4F0F2)
        : SocialStudyChrome.paper;
    final border = correct
        ? const Color(0xFF2F6B3A)
        : wrong
        ? SocialStudyChrome.justice
        : selected
        ? SocialStudyChrome.seal
        : SocialStudyChrome.line;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: border,
              width: selected || correct ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(
                '$number',
                style: const TextStyle(
                  color: SocialStudyChrome.seal,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    height: 1.35,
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

class _PracticeSizePicker extends StatelessWidget {
  const _PracticeSizePicker({
    required this.bankSize,
    required this.sizes,
    required this.onPick,
  });

  final int bankSize;
  final List<int> sizes;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        children: [
          Text(
            '$bankSize문항 중에서 학습할 수를 고르세요.',
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '20문항부터 10문항씩 고를 수 있습니다. 고른 문항은 무작위로 10개씩 나옵니다.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontWeight: FontWeight.w700,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final size in sizes)
                FilledButton(
                  key: ValueKey('social-practice-count-$size'),
                  onPressed: () => onPick(size),
                  style: FilledButton.styleFrom(
                    backgroundColor: SocialStudyChrome.peace,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: Text(
                    '$size문항',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({
    required this.exam,
    required this.answered,
    required this.correct,
    required this.correctChoice,
    required this.why,
  });

  final bool exam;
  final bool answered;
  final bool correct;
  final String correctChoice;
  final String why;

  @override
  Widget build(BuildContext context) {
    final title = exam ? '해설란' : '자료 읽기';
    final waiting = exam ? '정답을 골라주세요.' : '보기를 고르면, 자료가 어떤 개념과 닿는지 적어 둡니다.';
    return DecoratedBox(
      key: const ValueKey('social-reading-card'),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EBE0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            title,
            style: const TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answered
                ? (correct ? '자료와 개념이 맞습니다.' : '정답은 $correctChoice입니다.')
                : waiting,
            style: TextStyle(
              color: answered && correct
                  ? SocialStudyChrome.future
                  : SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          if (answered) ...[
            const SizedBox(height: 10),
            Text(
              why,
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FacingQuestion {
  _FacingQuestion(this.question, Random random, {int? avoidCorrectDisplay})
    : order = socialChoiceOrder(
        question,
        random,
        avoidCorrectDisplay: avoidCorrectDisplay,
      );

  final SocialQuestion question;
  final List<int> order;

  int get correctDisplay => order.indexOf(question.answerIndex);

  String get stem {
    final source = question.source?.trim();
    return [
      if (question.group.trim().isNotEmpty) question.group.trim(),
      if (source != null && source.isNotEmpty) source,
      question.prompt.trim(),
    ].join('\n\n');
  }
}
