import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_progress.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/achievement_star_row.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_choice_text.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class NonfictionQuizScreen extends ConsumerStatefulWidget {
  const NonfictionQuizScreen({
    super.key,
    required this.unitId,
    this.layerName,
    this.retryRecords,
  });

  final String unitId;
  final String? layerName;
  final List<NonfictionWrongRecord>? retryRecords;

  @override
  ConsumerState<NonfictionQuizScreen> createState() =>
      _NonfictionQuizScreenState();
}

/// 화면에 보일 보기 순서(`[화면 칸] = 원고 보기 번호`).
///
/// 풀 때마다 새로 섞는다. 해설 속 번호는 `{④|는}` 자리표라서
/// [nonfictionRenderChoiceRefs]가 섞인 번호로 바꿔 보여 준다.
List<int> nonfictionChoiceOrder(NonfictionQuestion question, Random random) =>
    nonfictionShuffledOrder(question.choices.length, random);

class _Item {
  _Item(this.question, Random random, {this.host, this.wrongKey})
    : order = nonfictionChoiceOrder(question, random);

  final NonfictionQuestion question;
  final NonfictionUnit? host;
  final String? wrongKey;
  final List<int> order;

  int get correctDisplay => order.indexOf(question.answerIndex);

  String get choice => question.choices[question.answerIndex];

  /// 정답 칸 번호와 보기 글. 예: 「③ 한 사람은 …」
  String get correctLabel => '${nonfictionChoiceMark(correctDisplay)} $choice';

  /// 자리표를 이 문항의 화면 번호로 바꾼다.
  String render(String text) => nonfictionRenderChoiceRefs(text, order);

  /// 화면 칸 [display]에 놓인 보기의 해설(번호 바꿈).
  String choiceExplanationAt(int display) =>
      render(question.choiceExplanation(order[display]));

  /// 아래 「전체 해설」. 정답 보기 해설과 같은 글(총괄의 정답 근거)이면 비운다.
  String get overallExplanation {
    final overall = question.explanation.trim();
    final own = question.choiceExplanation(question.answerIndex).trim();
    if (overall.isEmpty || overall == own) return '';
    return render(question.explanation);
  }
}

class _NonfictionQuizScreenState extends ConsumerState<NonfictionQuizScreen> {
  final _passageScroll = ScrollController();
  final List<_Item> _items = [];
  final List<int?> _picked = [];
  final List<bool> _answered = [];
  var _index = 0;
  String? _passageKey;
  int? _resultStars;
  var _ready = false;
  var _blocked = false;
  var _passageLocked = false;
  int? _entryCost;

  NonfictionUnit? get _unit => NonfictionCatalog.byId(widget.unitId);

  NonfictionLayer? get _layer {
    final unit = _unit;
    if (unit == null) return null;
    final named = NonfictionLayer.byName(widget.layerName);
    if (named != null && unit.questionsFor(named).isNotEmpty) return named;
    if (unit.checkQuestions.isNotEmpty) return NonfictionLayer.check;
    if (unit.passageQuestions.isNotEmpty) return NonfictionLayer.passage;
    return null;
  }

  bool get _overviewRun {
    final unit = _unit;
    return unit != null &&
        !_isRetry &&
        unit.kind == NonfictionUnitKind.overview &&
        (widget.layerName == null ||
            widget.layerName == 'all' ||
            widget.layerName == 'overview');
  }

  bool get _isRetry {
    final records = widget.retryRecords;
    return records != null && records.isNotEmpty;
  }

  List<NonfictionQuestion> get _source {
    final unit = _unit;
    if (unit == null) return const [];
    if (_overviewRun) {
      return [...unit.checkQuestions, ...unit.passageQuestions];
    }
    final layer = _layer;
    if (layer == null) return const [];
    return unit.questionsFor(layer);
  }

  @override
  void initState() {
    super.initState();
    _boot();
    _ready = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_charge());
    });
  }

  Future<void> _charge() async {
    if (!mounted) return;
    if (_isRetry) {
      setState(() => _ready = true);
      return;
    }
    final unit = _unit;
    if (unit == null || _items.isEmpty) {
      setState(() => _ready = true);
      return;
    }
    final store = ref.read(lessonMasteryStoreProvider);
    if (_layer == NonfictionLayer.passage &&
        !NonfictionProgress.passageOpen(store, unit)) {
      setState(() {
        _ready = true;
        _passageLocked = true;
      });
      return;
    }
    final wallet = ref.read(gamificationRepositoryProvider);
    final plan = NonfictionProgress.entryPlan(store, unit, _stage);
    if (plan.cost <= 0) {
      setState(() => _ready = true);
      return;
    }
    if (wallet.blueStars < plan.cost) {
      setState(() {
        _ready = true;
        _blocked = true;
      });
      return;
    }
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: NonfictionProgress.track,
      levelId: unit.id,
      stage: _stage,
      category: NonfictionProgress.ledgerCategory,
      labelKo: NonfictionProgress.ledgerLabelKo,
    );
    if (!mounted) return;
    ref.invalidate(gamificationRepositoryProvider);
    setState(() {
      _ready = true;
      _blocked = !ok;
      if (ok) _entryCost = plan.cost;
    });
  }

  void _boot() {
    // 풀 때마다 새로 섞는다. 순서는 _Item에 담겨 문항을 보는 동안 바뀌지 않는다.
    final random = Random();
    _items.clear();
    if (_isRetry) {
      for (final record in widget.retryRecords!) {
        _items.add(
          _Item(
            nonfictionQuestionFromWrong(record),
            random,
            host: NonfictionCatalog.byId(record.unitId),
            wrongKey: record.key,
          ),
        );
      }
    } else {
      _items.addAll([for (final q in _source) _Item(q, random, host: _unit)]);
    }
    _picked
      ..clear()
      ..addAll(List<int?>.filled(_items.length, null));
    _answered
      ..clear()
      ..addAll(List<bool>.filled(_items.length, false));
    _index = 0;
    _resultStars = null;
    _ready = true;
  }

  @override
  void dispose() {
    _passageScroll.dispose();
    super.dispose();
  }

  LessonStage get _stage =>
      NonfictionProgress.stageFor(overview: _overviewRun, layer: _layer);

  void _rememberPassage(NonfictionQuestion question, NonfictionUnit unit) {
    final parts = unit.passagePartsFor(question);
    final key =
        question.passageGroupId ??
        parts.map((part) => part.paragraphs.join()).join('|');
    if (key == _passageKey) return;
    _passageKey = key;
    if (_passageScroll.hasClients) {
      _passageScroll.jumpTo(0);
    }
  }

  Future<void> _lock(int displayIndex) async {
    if (_answered[_index]) return;
    setState(() {
      _picked[_index] = displayIndex;
      _answered[_index] = true;
    });
    final correct = displayIndex == _items[_index].correctDisplay;
    playQuizAnswerSound(ref, correct);
    if (!correct) return;
  }

  int get _correctCount {
    var n = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_answered[i] && _picked[i] == _items[i].correctDisplay) n++;
    }
    return n;
  }

  int get _wrongCount => _answered.where((done) => done).length - _correctCount;

  bool get _allDone => _items.isNotEmpty && _answered.every((done) => done);

  bool _savingRetry = false;

  Future<void> _finish() async {
    if (!mounted) return;
    if (!_allDone || _resultStars != null) return;
    if (_isRetry) {
      if (_savingRetry) return;
      _savingRetry = true;
      final correctKeys = <String>{};
      final stillWrong = <String, int>{};
      final stillWrongOrder = <String, List<int>>{};
      for (var i = 0; i < _items.length; i++) {
        final key = _items[i].wrongKey;
        if (key == null || key.isEmpty) continue;
        final pick = _picked[i];
        if (pick != null && pick == _items[i].correctDisplay) {
          correctKeys.add(key);
        } else if (pick != null) {
          stillWrong[key] = _items[i].order[pick];
          stillWrongOrder[key] = List<int>.of(_items[i].order);
        }
      }
      final prefs = ref.read(sharedPreferencesProvider);
      final refresh = ref.read(nonfictionWrongRefreshProvider.notifier);
      try {
        await NonfictionWrongRepository(prefs).applyRetry(
          correctKeys: correctKeys,
          stillWrongPicked: stillWrong,
          stillWrongOrder: stillWrongOrder,
        );
      } finally {
        _savingRetry = false;
      }
      if (!mounted) return;
      refresh.bump();
      setState(
        () => _resultStars = _items.isEmpty
            ? 0
            : LessonStarPolicy.starsFromAccuracy(
                correct: _correctCount,
                total: _items.length,
              ),
      );
      return;
    }
    final unit = _unit;
    if (unit == null) return;
    final stars = _overviewRun
        ? LessonStarPolicy.starsFromAccuracy(
            correct: _correctCount,
            total: _items.length,
          )
        : LessonStarPolicy.starsFromWrongs(_wrongCount);
    setState(() => _resultStars = stars);
    final store = ref.read(lessonMasteryStoreProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final refresh = ref.read(nonfictionWrongRefreshProvider.notifier);
    await store.recordBest(
      track: LessonTrack.nonfiction,
      chapterKey: unit.id,
      stage: _stage,
      stars: stars,
    );
    if (!mounted) return;
    ref.invalidate(lessonMasteryStoreProvider);

    final captured = <NonfictionWrongRecord>[];
    final now = DateTime.now().millisecondsSinceEpoch;
    final layerName = _overviewRun ? 'overview' : (_layer?.name ?? 'check');
    for (var i = 0; i < _items.length; i++) {
      final pick = _picked[i];
      if (pick == null || pick == _items[i].correctDisplay) continue;
      final original = _items[i].order[pick];
      captured.add(
        NonfictionWrongRecord(
          unitId: unit.id,
          layer: layerName,
          questionNo: _items[i].question.no,
          prompt: _items[i].question.prompt,
          choices: _items[i].question.choices,
          answerIndex: _items[i].question.answerIndex,
          pickedIndex: original,
          explanation: _items[i].question.explanation,
          savedAtMs: now,
          displayOrder: List<int>.of(_items[i].order),
        ),
      );
    }
    await NonfictionWrongRepository.applyCaptured(
      prefs: prefs,
      captured: captured,
      onChanged: () {
        if (mounted) refresh.bump();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    if (_passageLocked) {
      return Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '마지막 실전문제는 비문학 학습 자유이용권으로 풀 수 있어요.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: SocialStudyChrome.ink),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.nonfictionTraining),
                    child: const Text('비문학 훈련소로'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (!_ready || _blocked) {
      return Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    key: const ValueKey('nonfiction-quiz-gate'),
                    _blocked
                        ? '하늘 별 ${StarEconomy.bluePracticeEntryCost}개가 필요해요.\n만능별로 바꾸거나 충전한 뒤 다시 들어와 주세요.'
                        : '하늘 별을 확인하고 있어요.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w800,
                      height: 1.45,
                    ),
                  ),
                  if (_blocked) ...[
                    const SizedBox(height: 14),
                    StarRechargeEntryButton(
                      kind: StarKind.blue,
                      needed: StarEconomy.bluePracticeEntryCost,
                      color: SocialStudyChrome.seal,
                      onResolved: () async {
                        if (!mounted) return;
                        setState(() {
                          _blocked = false;
                          _ready = false;
                        });
                        await _charge();
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.nonfictionLineage),
                    child: const Text('트리로'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if ((!_isRetry && unit == null) || _items.isEmpty) {
      return Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: Center(
          child: TextButton(
            key: const ValueKey('nonfiction-quiz-missing'),
            onPressed: () => _isRetry
                ? context.go(AppRoutes.nonfictionWrongNote)
                : context.go(AppRoutes.nonfictionLineage),
            child: Text(_isRetry ? '오답노트로' : '문항을 찾을 수 없어요. 돌아가기'),
          ),
        ),
      );
    }

    if (_resultStars != null) {
      return _ResultCard(
        unit: unit,
        layer: _layer,
        overview: _overviewRun,
        retry: _isRetry,
        stars: _resultStars!,
        correct: _correctCount,
        total: _items.length,
        onRetry: () => setState(_boot),
        onTree: () => _isRetry
            ? context.go(AppRoutes.nonfictionWrongNote)
            : context.go(AppRoutes.nonfictionLineage),
        onNext: () {
          if (_isRetry) {
            context.go(AppRoutes.nonfictionWrongNote);
            return;
          }
          if (unit != null &&
              !_overviewRun &&
              _layer == NonfictionLayer.check &&
              unit.passageQuestions.isNotEmpty) {
            context.pushReplacement(
              '${AppRoutes.nonfictionQuiz}/${unit.id}?layer=passage',
            );
            return;
          }
          context.go(AppRoutes.nonfictionLineage);
        },
      );
    }

    final item = _items[_index];
    final host = item.host ?? unit;
    if (host != null) _rememberPassage(item.question, host);
    final answered = _answered[_index];
    final selected = _picked[_index];
    final title = _isRetry
        ? '오답 다시 풀기'
        : (unit == null
              ? '문제'
              : (_overviewRun
                    ? unit.title
                    : '${unit.title} · ${_layer?.labelKo ?? '문제'}'));

    return Scaffold(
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
                    key: const ValueKey('nonfiction-quiz-back'),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.nonfictionLineage);
                      }
                    },
                    icon: const Icon(Icons.arrow_back),
                    color: SocialStudyChrome.ink,
                  ),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    '${_index + 1} / ${_items.length}',
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_entryCost != null) ...[
                SocialLessonChargeNotice(cost: _entryCost!),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: host == null
                    ? _QuestionPane(
                        item: item,
                        answered: answered,
                        selected: selected,
                        onSelect: _lock,
                      )
                    : _split(host, item, answered, selected),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (_index > 0)
                    TextButton(
                      key: const ValueKey('nonfiction-quiz-prev'),
                      onPressed: () => setState(() => _index--),
                      child: const Text('이전'),
                    ),
                  const Spacer(),
                  if (answered && _index < _items.length - 1)
                    FilledButton(
                      key: const ValueKey('nonfiction-quiz-next'),
                      onPressed: () => setState(() => _index++),
                      style: FilledButton.styleFrom(
                        backgroundColor: SocialStudyChrome.seal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('다음'),
                    ),
                  if (answered && _index == _items.length - 1)
                    FilledButton(
                      key: const ValueKey('nonfiction-quiz-finish'),
                      onPressed: _finish,
                      style: FilledButton.styleFrom(
                        backgroundColor: SocialStudyChrome.peace,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('결과 보기'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _split(NonfictionUnit unit, _Item item, bool answered, int? selected) {
    final parts = unit.passagePartsFor(item.question);
    final hasPassage = unit.usesLeftPassage(item.question);
    final intro = unit.passageIntroFor(item.question);
    final questionPane = _QuestionPane(
      item: item,
      answered: answered,
      selected: selected,
      onSelect: _lock,
    );
    final reading = hasPassage
        ? _PassagePane(parts: parts, intro: intro, controller: _passageScroll)
        : _ExplainPane(
            answered: answered,
            correct: selected == item.correctDisplay,
            correctChoice: item.correctLabel,
            explanation: item.overallExplanation,
            reviewUnits: item.question.reviewUnits,
            waiting: '보기를 고르면 해설이 열려요.',
          );

    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 720;
        if (narrow) {
          return Column(
            children: [
              if (hasPassage)
                Expanded(
                  flex: 2,
                  child: _PassagePane(
                    parts: parts,
                    intro: intro,
                    controller: _passageScroll,
                  ),
                )
              else
                Expanded(flex: 2, child: reading),
              const SizedBox(height: 8),
              Expanded(
                flex: 3,
                child: hasPassage
                    ? _QuestionPane(
                        item: item,
                        answered: answered,
                        selected: selected,
                        onSelect: _lock,
                        explanationBelow: true,
                      )
                    : questionPane,
              ),
            ],
          );
        }
        if (hasPassage) {
          // 좌지문 우문항·해석
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: reading),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: _QuestionPane(
                  item: item,
                  answered: answered,
                  selected: selected,
                  onSelect: _lock,
                  explanationBelow: true,
                ),
              ),
            ],
          );
        }
        // ⑦ 확인 문제: 좌문항 우해설
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 5, child: questionPane),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: reading),
          ],
        );
      },
    );
  }
}

class _PassagePane extends StatelessWidget {
  const _PassagePane({
    required this.parts,
    required this.controller,
    this.intro = '',
  });

  final List<NonfictionPassagePart> parts;
  final ScrollController controller;
  final String intro;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('nonfiction-passage-pane'),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EBE0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '지문',
            style: TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          if (intro.trim().isNotEmpty) ...[
            Text(
              intro,
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                height: 1.45,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
          ],
          for (final part in parts) ...[
            if (part.tag.isNotEmpty) ...[
              Text(
                part.tag,
                style: const TextStyle(
                  color: SocialStudyChrome.seal,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
            ],
            for (final para in part.paragraphs) ...[
              Text(
                para,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  height: 1.55,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _ExplainPane extends StatelessWidget {
  const _ExplainPane({
    required this.answered,
    required this.correct,
    required this.correctChoice,
    required this.explanation,
    required this.reviewUnits,
    required this.waiting,
    this.embedded = false,
  });

  /// 문항 칸(스크롤) 안에 들어갈 때는 자체 스크롤 없이 높이만큼만 그린다.
  final bool embedded;
  final bool answered;
  final bool correct;
  final String correctChoice;
  final String explanation;
  final List<String> reviewUnits;
  final String waiting;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('nonfiction-explain-pane'),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EBE0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: _embeddedOrList(
        embedded: embedded,
        children: [
          const Text(
            '해설',
            style: TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answered ? (correct ? '정답이에요.' : '정답은 $correctChoice') : waiting,
            style: TextStyle(
              color: answered && correct
                  ? SocialStudyChrome.future
                  : SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          if (answered) ...[
            if (explanation.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                '전체 해설',
                style: TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                explanation,
                key: const ValueKey('nonfiction-overall-explanation'),
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  height: 1.45,
                ),
              ),
            ],
            if (reviewUnits.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '다시 볼 단원  ${reviewUnits.join(', ')}',
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// [embedded]면 바깥 스크롤 안에서 쓸 Column, 아니면 스스로 스크롤하는 ListView.
Widget _embeddedOrList({
  required bool embedded,
  required List<Widget> children,
}) {
  const padding = EdgeInsets.all(16);
  if (!embedded) return ListView(padding: padding, children: children);
  return Padding(
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    ),
  );
}

class _QuestionPane extends StatelessWidget {
  const _QuestionPane({
    required this.item,
    required this.answered,
    required this.selected,
    required this.onSelect,
    this.explanationBelow = false,
  });

  final _Item item;
  final bool answered;
  final int? selected;
  final ValueChanged<int> onSelect;
  final bool explanationBelow;

  @override
  Widget build(BuildContext context) {
    const marks = '①②③④⑤';
    return DecoratedBox(
      key: const ValueKey('nonfiction-question-pane'),
      decoration: BoxDecoration(
        color: SocialStudyChrome.paperCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SocialStudyChrome.line),
      ),
      child: ListView(
        // 문항마다 새 스크롤: 앞 문항에서 내린 위치가 남아 〈보기〉가 가려지지 않게.
        key: ObjectKey(item),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text(
                '문제 ${item.question.no}',
                style: const TextStyle(
                  color: SocialStudyChrome.seal,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (item.question.points == 3) ...[
                const SizedBox(width: 8),
                const Text(
                  '3점',
                  style: TextStyle(
                    color: SocialStudyChrome.justice,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (item.question.hasLocalPassage) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF3EBE0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SocialStudyChrome.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '지문',
                      style: TextStyle(
                        color: SocialStudyChrome.seal,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final para in item.question.passage) ...[
                      Text(
                        para,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            item.question.prompt,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              fontWeight: FontWeight.w800,
              height: 1.45,
              fontSize: 15,
            ),
          ),
          if (item.question.bogi.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF3EBE0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SocialStudyChrome.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '보기',
                      style: TextStyle(
                        color: SocialStudyChrome.seal,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.question.bogi,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (var i = 0; i < item.order.length; i++) ...[
            _ChoiceTile(
              key: ValueKey('nonfiction-choice-$i'),
              label: '${marks[i]}  ${item.question.choices[item.order[i]]}',
              selected: selected == i,
              answered: answered,
              correct: i == item.correctDisplay,
              explanation: answered ? item.choiceExplanationAt(i) : '',
              onTap: answered ? null : () => onSelect(i),
            ),
            const SizedBox(height: 8),
          ],
          if (explanationBelow && answered) ...[
            const SizedBox(height: 8),
            _ExplainPane(
              answered: true,
              correct: selected == item.correctDisplay,
              correctChoice: item.correctLabel,
              explanation: item.overallExplanation,
              reviewUnits: item.question.reviewUnits,
              waiting: '',
              embedded: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.answered,
    required this.correct,
    required this.onTap,
    this.explanation = '',
  });

  /// 답한 뒤 이 보기 아래에 여는 짧은 해설(화면 번호로 바뀐 글).
  final String explanation;
  final String label;
  final bool selected;
  final bool answered;
  final bool correct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final wrong = answered && selected && !correct;
    final showCorrect = answered && correct;
    final border = showCorrect
        ? SocialStudyChrome.future
        : wrong
        ? SocialStudyChrome.justice
        : SocialStudyChrome.line;
    final fill = showCorrect
        ? const Color(0xFFE3F2EA)
        : wrong
        ? const Color(0xFFF8E6E3)
        : selected
        ? const Color(0xFFEFE4D2)
        : SocialStudyChrome.paperCard;
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (showCorrect || wrong) ...[
                    const SizedBox(width: 8),
                    _ChoiceTag(
                      text: showCorrect ? '정답' : '내가 고른 답',
                      color: showCorrect
                          ? SocialStudyChrome.future
                          : SocialStudyChrome.justice,
                    ),
                  ],
                ],
              ),
              if (answered && explanation.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                const Divider(height: 1, color: Color(0xFFE2D4BC)),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 22),
                  child: Text(
                    explanation,
                    style: TextStyle(
                      color: showCorrect
                          ? const Color(0xFF24502C)
                          : wrong
                          ? const Color(0xFF7A3127)
                          : SocialStudyChrome.inkSoft,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceTag extends StatelessWidget {
  const _ChoiceTag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 11.5,
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.unit,
    required this.layer,
    required this.overview,
    this.retry = false,
    required this.stars,
    required this.correct,
    required this.total,
    required this.onRetry,
    required this.onTree,
    required this.onNext,
  });

  final NonfictionUnit? unit;
  final NonfictionLayer? layer;
  final bool overview;
  final bool retry;
  final int stars;
  final int correct;
  final int total;
  final VoidCallback onRetry;
  final VoidCallback onTree;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final nextLabel = retry
        ? '오답노트로'
        : (!overview &&
                  layer == NonfictionLayer.check &&
                  (unit?.passageQuestions.isNotEmpty ?? false)
              ? '비문학 실전'
              : '트리로');
    final heading = retry
        ? '오답 다시 풀기'
        : (unit == null
              ? '결과'
              : (overview
                    ? unit!.title
                    : '${unit!.title} · ${layer?.labelKo ?? '결과'}'));
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DecoratedBox(
                key: const ValueKey('nonfiction-result-card'),
                decoration: BoxDecoration(
                  color: SocialStudyChrome.paperCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: SocialStudyChrome.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        heading,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AchievementStarRow(stars: stars),
                      const SizedBox(height: 12),
                      Text(
                        '$correct / $total',
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              key: const ValueKey('nonfiction-result-next'),
                              onPressed: onNext,
                              style: FilledButton.styleFrom(
                                backgroundColor: SocialStudyChrome.seal,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(44),
                              ),
                              child: Text(nextLabel),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              key: const ValueKey('nonfiction-result-retry'),
                              onPressed: onRetry,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: SocialStudyChrome.ink,
                                minimumSize: const Size.fromHeight(44),
                              ),
                              child: const Text('다시 풀기'),
                            ),
                          ),
                          if (nextLabel != '트리로' && nextLabel != '오답노트로') ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextButton(
                                onPressed: onTree,
                                style: TextButton.styleFrom(
                                  minimumSize: const Size.fromHeight(44),
                                ),
                                child: const Text('트리로'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
