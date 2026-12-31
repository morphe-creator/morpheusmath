import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_live_worksheet.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/blue_star_depleted_panel.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/science_score_repository.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_quiz_view.dart';
import 'package:morpheusmath/features/social/data/school_record_service.dart';

/// 역학과 에너지 개념(-T)·기본 연습(-B)·유형 연습(-P)·통합 모의 화면.
/// 종이 노트 바탕, 가로 화면 기준.
///
/// 별·기록 규칙은 기존 과학학습소와 같다: 개념은 별 없이 열고 개념 문제
/// 결과를 개념 기록으로 남긴다. 연습은 하늘별 1개를 쓰고, 정답률 90% 이상이면
/// 돌려준다. 통합 모의는 모의시험 기준(문항 2개당 노랑별 1개)으로 확인 후 쓴다.
/// 기록 키는 `levelId`다.
class EyTopicScreen extends ConsumerStatefulWidget {
  const EyTopicScreen({
    super.key,
    required this.levelId,
    this.fromClassroom = false,
  });

  final String levelId;
  final bool fromClassroom;

  @override
  ConsumerState<EyTopicScreen> createState() => _EyTopicScreenState();
}

enum _Stage { reading, quiz, result }

class _EyTopicScreenState extends ConsumerState<EyTopicScreen> {
  String? _bound;
  EyUnit? _unit;
  var _stage = _Stage.reading;
  var _section = 0;
  var _beat = 0;
  var _qIndex = 0;
  int? _selected;
  var _answered = false;
  final Map<int, bool> _results = {};
  var _starCharged = false;
  var _starChargeStarted = false;
  var _starRefunded = false;
  var _recorded = false;
  EyNodeKind? _kind;
  List<EyItem> _paper = const [];
  var _mockPaid = false;
  var _mockAsked = false;
  var _mockDeclined = false;

  bool get _isPractice => _kind == EyNodeKind.basic || _kind == EyNodeKind.type;

  bool get _isMock => _kind == EyNodeKind.mock;

  /// 문제를 바로 푸는 노드(개념 노드는 읽기부터).
  bool get _isQuizNode => _isPractice || _isMock;

  /// 이번에 푸는 문항. 그래프 보기 문항은 풀 때마다 보기(그림) 순서를 섞는다.
  List<EyItem> _shown = const [];

  List<EyItem> get _items => _shown;

  List<EyItem> get _baseItems {
    final u = _unit;
    if (u == null) return const [];
    return switch (_kind) {
      EyNodeKind.basic => u.basicItems,
      EyNodeKind.type => u.typeItems,
      EyNodeKind.mock => _paper,
      _ => u.conceptItems,
    };
  }

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(covariant EyTopicScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bind();
  }

  void _bind() {
    if (_bound == widget.levelId) return;
    _bound = widget.levelId;
    _passChecked = false;
    _passAllowed = true;
    _practiceWaived = false;
    _kind = MechEnergyCatalog.kindOf(widget.levelId);
    final mock = MechEnergyCatalog.mockFor(widget.levelId);
    _unit = mock?.asUnit ?? MechEnergyCatalog.unitFor(widget.levelId);
    final rnd = Random();
    _paper = mock == null ? const [] : mock.paper((_, n) => rnd.nextInt(n));
    _mockPaid = false;
    _mockAsked = false;
    _mockDeclined = false;
    _stage = _isQuizNode ? _Stage.quiz : _Stage.reading;
    _section = 0;
    _beat = 0;
    _resetQuiz();
    _starCharged = false;
    _starChargeStarted = false;
    _starRefunded = false;
    if (_isPractice) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargeStar());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _gatePass());
    if (_isMock) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _payMock());
    }
  }

  /// 통합 모의: 과학 모의시험과 같은 기준(문항 2개당 노랑별 1개)으로 확인 후 쓴다.
  Future<void> _payMock() async {
    if (!mounted || !_isMock || _mockPaid || _mockAsked) return;
    _mockAsked = true;
    final ok = await WalletStarGate.trySpend(
      context: context,
      ref: ref,
      cost: StarEconomy.rangeExamYellowCost(_paper.length),
      actionLabel: '역학과 에너지 통합 모의',
      kind: StarKind.yellow,
      requireConfirm: true,
      category: StarLedgerCategory.scienceLesson,
      contentId: widget.levelId,
    );
    if (!mounted) return;
    setState(() {
      _mockPaid = ok;
      _mockDeclined = !ok;
    });
  }

  void _resetQuiz() {
    final rnd = Random();
    _shown = [
      for (final i in _baseItems)
        i.hasChoiceFigures ? i.shuffledChoices(rnd) : i,
    ];
    _qIndex = 0;
    _selected = null;
    _answered = false;
    _results.clear();
    _recorded = false;
  }

  var _passChecked = false;
  var _passAllowed = true;
  var _practiceWaived = false;

  /// 이 노드가 속한 대단원 이용권(또는 전단원)을 가졌는지.
  bool _ownsGroupPass() {
    final group = MechEnergyCatalog.groupOf(widget.levelId);
    if (group == null) return false;
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      return LearningPassStore(prefs).ownsUnit(eyLearningPassSubject, group.zoneId);
    } catch (_) {
      return false;
    }
  }

  /// 지도 말고 경로·「다음」으로 들어와도 대단원 이용권을 확인한다.
  /// 대단원 Ⅰ은 맛보기라 바로 열린다.
  Future<void> _gatePass() async {
    if (!mounted || _passChecked) return;
    _passChecked = true;
    final group = MechEnergyCatalog.groupOf(widget.levelId);
    if (group == null) return;
    final waived = _ownsGroupPass();
    if (waived && mounted) setState(() => _practiceWaived = true);
    final ok = await ensureLearningPassUnit(
      context,
      subject: eyLearningPassSubject,
      unitId: group.zoneId,
      started: MechEnergyCatalog.levelsOf(group).any(
        (l) => ref
            .read(scienceScoreRepositoryProvider)
            .getAllBestRecords()
            .containsKey(l.id),
      ),
      accent: const Color(MechEnergyCatalog.zoneAccent),
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _passAllowed = false);
      _leave();
      return;
    }
    if (_ownsGroupPass() && !_practiceWaived) {
      setState(() => _practiceWaived = true);
    }
  }

  Future<void> _chargeStar() async {
    if (!mounted || !_isPractice || _starCharged || _starChargeStarted) return;
    if (_practiceWaived || _ownsGroupPass()) {
      setState(() {
        _practiceWaived = true;
        _starCharged = true;
      });
      return;
    }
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

  void _leave() {
    if (widget.fromClassroom) {
      Navigator.of(context).maybePop();
      return;
    }
    // 라우터 없이 띄운 화면(테스트 등)에서도 오류 없이 닫는다.
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      Navigator.of(context).maybePop();
    } else if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.scienceTraining);
    }
  }

  String? get _nextLevelId {
    final ids = MechEnergyCatalog.levelIdsWith(widget.levelId);
    final i = ids.indexOf(widget.levelId);
    if (i < 0 || i + 1 >= ids.length) return null;
    return ids[i + 1];
  }

  String get _nextLabel {
    final next = _nextLevelId;
    if (next == null) return '다음';
    return switch (MechEnergyCatalog.kindOf(next)) {
      EyNodeKind.basic => '기본 연습',
      EyNodeKind.type => '유형 연습',
      EyNodeKind.mock => '통합 모의',
      _ => '다음 개념',
    };
  }

  void _goNext() {
    final next = _nextLevelId;
    if (next == null) {
      _leave();
      return;
    }
    if (widget.fromClassroom) {
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => EyTopicScreen(levelId: next, fromClassroom: true),
        ),
      );
      return;
    }
    context.go('${AppRoutes.scienceTopic}?levelId=$next');
  }

  /// 기존 과학학습소와 같은 정답음·오답음(설정에서 효과음을 끄면 울리지 않음).
  void _playAnswerSound(bool correct) {
    if (!ref.read(soundEffectsEnabledProvider)) return;
    final sound = ref.read(quizSoundServiceProvider);
    if (correct) {
      unawaited(sound.playCorrect());
    } else {
      unawaited(sound.playWrong());
    }
  }

  Future<void> _saveWrong(EyItem item) async {
    final unit = _unit;
    final figures = unit?.figures;
    try {
      final store = await StudyWrongNoteStore.open();
      final asset = figures?[item.figureId]?.asset;
      final choiceAssets = [
        for (final id in item.choiceFigureIds) figures?[id]?.asset,
      ];
      await store.wrong('science_live.ey', {
        'id': '${unit?.topicId ?? widget.levelId}|${item.id}',
        'unit': unit?.title ?? '역학과 에너지',
        'prompt': item.stem,
        'options': item.choices,
        'answer': item.correctIndex,
        'math': true,
        'explanation': [item.solution, item.note].where((line) => line.isNotEmpty).join('\n'),
        'assets': [if (asset != null) asset],
        'choiceAssets': choiceAssets,
        'needsMaterial': (item.figureId != null && asset == null) ||
            (choiceAssets.isNotEmpty && choiceAssets.every((asset) => asset == null)),
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  void _onPrimary() {
    final items = _items;
    if (items.isEmpty) return;
    if (!_answered) {
      if (_selected == null) return;
      final item = items[_qIndex];
      final correct = _selected == item.correctIndex;
      setState(() {
        _answered = true;
        _results.putIfAbsent(_qIndex, () => correct);
      });
      _playAnswerSound(correct);
      if (!correct) unawaited(_saveWrong(item));
      if (_results.length == items.length) _record();
      return;
    }
    if (_qIndex >= items.length - 1) {
      setState(() => _stage = _Stage.result);
      return;
    }
    setState(() {
      _qIndex += 1;
      _selected = null;
      _answered = false;
    });
  }

  Future<void> _record() async {
    if (_recorded) return;
    _recorded = true;
    final total = _items.length;
    final correct = _results.values.where((v) => v).length;
    final scores = ref.read(scienceScoreRepositoryProvider);
    unawaited(
      recordSchoolLesson(
        ref,
        subject: 'science',
        stageId: widget.levelId,
        correct: correct,
        total: total,
      ),
    );
    if (_isQuizNode) {
      if (_isPractice &&
          _starCharged &&
          !_starRefunded &&
          WalletStarGate.isHighGradeAccuracy(correct: correct, total: total)) {
        _starRefunded = true;
        unawaited(
          WalletStarGate.refundBlueLessonOnHighGrade(
            ref,
            labelKo: '과학 학습 A/S 환급',
          ),
        );
      }
      await scores.savePracticeBest(
        levelId: widget.levelId,
        correct: correct,
        total: total,
      );
      MechEnergyCatalog.onPracticeCompleted?.call(
        widget.levelId,
        correct,
        total,
      );
    } else {
      await scores.saveTheoryBest(
        levelId: widget.levelId,
        correct: correct,
        total: total,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    final blueStars = ref.watch(gamificationRepositoryProvider).blueStars;
    if (!_passAllowed) {
      return const Scaffold(body: SizedBox.shrink());
    }
    if (_isPractice &&
        !_starCharged &&
        !_practiceWaived &&
        !_ownsGroupPass() &&
        blueStars < StarEconomy.lessonAttemptCost) {
      return const Scaffold(
        body: BlueStarDepletedPanel(
          homeRoute: AppRoutes.classroomScience,
          leaveRoute: AppRoutes.scienceTraining,
        ),
      );
    }
    final base = Theme.of(context);
    if (_isMock && !_mockPaid) {
      return Theme(
        data: EyChrome.theme(base),
        child: Scaffold(
          backgroundColor: EyChrome.paper,
          body: SafeArea(
            child: Center(
              child: _mockDeclined
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '통합 모의를 시작하지 않았어요.',
                          style: TextStyle(
                            color: EyChrome.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OutlinedButton(
                              key: const ValueKey('ey-mock-leave'),
                              style: EyChrome.outlined(),
                              onPressed: _leave,
                              child: const Text('목록으로'),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              key: const ValueKey('ey-mock-retry'),
                              style: EyChrome.filled(),
                              onPressed: () {
                                setState(() {
                                  _mockAsked = false;
                                  _mockDeclined = false;
                                });
                                _payMock();
                              },
                              child: const Text('다시 시작'),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ),
      );
    }
    return Theme(
      data: EyChrome.theme(base),
      child: Scaffold(
        backgroundColor: EyChrome.paper,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: unit == null
                ? const Center(
                    child: Text(
                      '이 단원은 아직 준비 중이에요.',
                      style: TextStyle(color: EyChrome.ink),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(unit),
                      const SizedBox(height: 6),
                      Expanded(child: _body(unit)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _header(EyUnit unit) {
    final kind = switch (_kind) {
      EyNodeKind.basic => '기본 연습',
      EyNodeKind.type => '유형 연습',
      EyNodeKind.mock => '통합 모의',
      _ => '개념',
    };
    final String right;
    switch (_stage) {
      case _Stage.reading:
        final turns = unit.sections[_section].turns.length;
        right =
            '${_section + 1}/${unit.sections.length}쪽 · ${turns == 0 ? 0 : _beat + 1}/$turns';
      case _Stage.quiz:
        right = switch (_kind) {
          EyNodeKind.basic => '기본 문제',
          EyNodeKind.type => '유형 문제',
          EyNodeKind.mock =>
            '대단원 ${MechEnergyCatalog.groupOf(widget.levelId)?.roman ?? ''} 통합',
          _ => '개념 문제',
        };
      case _Stage.result:
        right = '결과';
    }
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          IconButton(
            tooltip: '뒤로',
            onPressed: _leave,
            icon: const Icon(Icons.arrow_back, color: EyChrome.ink),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              '$kind · ${unit.title}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: EyChrome.ink,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            right,
            style: const TextStyle(
              color: EyChrome.inkSoft,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _body(EyUnit unit) {
    switch (_stage) {
      case _Stage.reading:
        return EyConceptReader(
          unit: unit,
          section: _section,
          beat: _beat,
          onPosition: (section, beat) => setState(() {
            _section = section;
            _beat = beat;
          }),
          onStartQuiz: () => setState(() {
            _resetQuiz();
            _stage = _Stage.quiz;
          }),
        );
      case _Stage.quiz:
        final items = _items;
        if (items.isEmpty) {
          return const Center(child: Text('문제가 없어요.'));
        }
        return EyQuizView(
          unit: unit,
          item: items[_qIndex],
          index: _qIndex,
          total: items.length,
          selected: _selected,
          answered: _answered,
          onSelect: (i) => setState(() => _selected = i),
          onPrimary: _onPrimary,
          onPrev: _qIndex == 0
              ? (_isQuizNode
                    ? null
                    : () => setState(() => _stage = _Stage.reading))
              : () => setState(() {
                  _qIndex -= 1;
                  _selected = null;
                  _answered = false;
                }),
        );
      case _Stage.result:
        final correct = _results.values.where((v) => v).length;
        return EyResultView(
          title: switch (_kind) {
            EyNodeKind.basic => '기본 연습 결과',
            EyNodeKind.type => '유형 연습 결과',
            EyNodeKind.mock => '통합 모의 결과',
            _ => '개념 문제 결과',
          },
          correct: correct,
          total: _items.length,
          onRetry: () => setState(() {
            _resetQuiz();
            _recorded = true; // 다시 풀기는 기록·별을 바꾸지 않는다.
            _stage = _Stage.quiz;
          }),
          onNext: _nextLevelId == null ? null : _goNext,
          nextLabel: _nextLabel,
          onList: _leave,
        );
    }
  }
}

/// 개념 읽기: 위에 요점|문답, 아래 한 줄 버튼(이전 · 쪽 번호 · 다음/개념 문제).
class EyConceptReader extends StatelessWidget {
  const EyConceptReader({
    super.key,
    required this.unit,
    required this.section,
    required this.beat,
    required this.onPosition,
    required this.onStartQuiz,
  });

  final EyUnit unit;
  final int section;
  final int beat;
  final void Function(int, int) onPosition;
  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final n = unit.sections.length;
    if (n == 0) return const Center(child: Text('아직 준비 중이에요.'));
    final current = unit.sections[section];
    final lastBeat = beat >= current.turns.length - 1;
    final last = section >= n - 1 && lastBeat;
    void previous() {
      if (beat > 0) {
        onPosition(section, beat - 1);
      } else if (section > 0) {
        final count = unit.sections[section - 1].turns.length;
        onPosition(section - 1, count == 0 ? 0 : count - 1);
      }
    }

    void next() {
      if (!lastBeat) {
        onPosition(section, beat + 1);
      } else if (section < n - 1) {
        onPosition(section + 1, 0);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: EyConceptPage(
            key: ValueKey('ey-section-$section'),
            unit: unit,
            section: current,
            beat: beat,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            OutlinedButton(
              key: const ValueKey('ey-prev'),
              style: EyChrome.outlined(),
              onPressed: section == 0 && beat == 0 ? null : previous,
              child: const Text('이전'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < n; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _PageChip(
                          key: ValueKey('ey-page-$i'),
                          label: '${i + 1}',
                          current: i == section,
                          onTap: () => onPosition(i, 0),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (last)
              FilledButton(
                key: const ValueKey('ey-start-quiz'),
                style: EyChrome.filled(),
                onPressed: onStartQuiz,
                child: const Text('개념 문제'),
              )
            else
              FilledButton(
                key: const ValueKey('ey-next'),
                style: EyChrome.filled(),
                onPressed: next,
                child: const Text('다음'),
              ),
          ],
        ),
      ],
    );
  }
}

class _PageChip extends StatelessWidget {
  const _PageChip({
    super.key,
    required this.label,
    required this.current,
    required this.onTap,
  });

  final String label;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: current ? scheme.primary : EyChrome.paperDeep,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 30,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: current ? scheme.onPrimary : EyChrome.ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
