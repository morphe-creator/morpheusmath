/// 초등 연습 화면: 연산 반복 · 문장제 3단계 · 응용·심화 공통.
///
/// 한 회 10·20·30문항(고를 수 있음), 문항마다 시간을 재고, 90%(9·18·27개) 이상 + 평균 시간이
/// 단계 기준 이하이면 통과.
/// 숫자 입력은 아래 한 줄 숫자판, 보기 문항은 아래 한 줄 보기 버튼으로 답한다.
///
/// 읽어주기: 상단 「사운드 설정」에서 켜고 끈다(기존 키 `elem_course_v1:read_aloud`).
/// 켜면 문제가 나올 때 문제를 읽어 주고([elemSpeechText]로 수식·단위를 우리말로 바꿔 읽는다),
/// 보기는 한 번 누르면 읽어 주며 고른 표시만 하고 같은 보기를 한 번 더 눌러야 답으로 정한다.
/// 끄면 예전처럼 한 번 누르면 바로 답이 된다. 읽어 주는 동안은 문제 시간을 멈춘다.
///
/// 결과: 기존 통과 판정·진도 저장은 그대로 두고 등급(S·A·B·C·D)과 호롱 대사를 얹는다.
/// 같은 대단원 D가 누적 2번 이상이면 아랫단계(선수 단원)를 팝업으로 권한다([ElemPrereqMap]).
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/horong_mission/data/mid_mission_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_grade_lines.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_stage_flow.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_fraction_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_grade_result_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_pass_view.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_synthetic_board.dart';
import 'package:morpheusmath/core/learning_nudge/mid_exit_support_dialog.dart' show LearningExitFlag;
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_final_shard_rewards.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_ladder_view.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_paren_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_paren_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';

class ElemPracticeScreen extends ConsumerStatefulWidget {
  const ElemPracticeScreen({
    super.key,
    required this.tree,
    required this.stageIndex,
    this.random,
    this.store,
    this.enableSound = true,
    this.autoAdvance = const Duration(milliseconds: 800),
    this.questionCount,
    this.onRunReward,
    this.mirrorStageId,
    this.subunitShardContentGrade,
    this.offerFinalWhenDone = false,
    this.nextLevel,
    this.nextLevelLabel,
    this.mockGrade,
    this.skipTypeGuidance = false,
    this.problemSet,
    this.contentGrade,
    this.exitFlag,
  });

  final ElemTree tree;
  final int stageIndex;
  final Random? random;
  final ElemProgressStore? store;
  final bool enableSound;

  /// 맞힌 뒤 다음 문항으로 넘어가기까지 기다리는 시간.
  final Duration autoAdvance;

  /// 한 회 문항 수(10·20·30). 없으면 저장된 값, 그것도 없으면 10.
  final int? questionCount;

  /// 한 회가 끝나면 통과 여부를 넘겨 부른다. 글을 돌려주면 결과 화면에 보상 배지로 보여 준다
  /// (예: 심화 Lv 3·4 최초 클리어 「별빛 결정 +N 획득!」). 진도 저장은 그대로다.
  final Future<String?> Function(bool passed)? onRunReward;

  /// 종합 평가 결과를 기존 /advN 레벨 진도·등급 키에도 함께 기록할 때 쓴다.
  final String? mirrorStageId;

  /// Only the real subunit assessment route opts into shard rewards.
  final int? subunitShardContentGrade;

  /// 소단원 유형을 모두 통과하면 결과 화면에 「총괄평가로」 버튼을 보여 준다(누르면 [ElemGoFinal]을 돌려준다).
  final bool offerFinalWhenDone;

  /// 심화 한 회를 통과하면 이어서 열 다음 레벨 번호(누르면 [ElemGoNextLevel]을 돌려준다). 없으면 null.
  final int? nextLevel;

  /// [nextLevel] 버튼 글(예: 「다음: 심화 Lv 3」).
  final String? nextLevelLabel;

  /// Opt-in independent mock: no guidance, live grading feedback or writes.
  final int? mockGrade;
  final bool skipTypeGuidance;
  final List<ElemProblem> Function(Random)? problemSet;
  final int? contentGrade;

  /// 중도 이탈 안내용: 한 회를 끝까지 마쳐 결과 화면이 나오면 완료로 표시한다.
  final LearningExitFlag? exitFlag;

  @override
  ConsumerState<ElemPracticeScreen> createState() => _ElemPracticeScreenState();
}

class _ElemPracticeScreenState extends ConsumerState<ElemPracticeScreen> {
  late final Random _random = widget.random ?? Random();
  late List<ElemProblem> _problems;
  final _mockAnswers = <String>[];
  Timer? _mockCountdown;
  int _mockRemaining = 0;
  bool _mockTimedOut = false;
  bool get _isMock => widget.mockGrade != null;
  // OX learning routes also supply a custom problem set; that does not make them exams.
  bool get _isLearningOx => _stage.kind == ElemStageKind.conceptCheck && _stage.id.endsWith('/ox');
  bool get _deferredFeedback => _isMock || (widget.problemSet != null && !_isLearningOx);
  var _index = 0;
  var _input = '';
  var _fracNum = '';
  var _fracDen = '';
  var _fracField = 1;
  var _fracNeg = false;

  /// 괄호 두 곳 고르기 문항([ElemParenProblem])에서 고른 여는 · 닫는 자리(항 번호).
  int? _parenOpen;
  int? _parenClose;
  String? _picked;
  var _answered = false;
  final List<bool> _results = [];

  /// 호롱이 「두 번 풀이」 안내([ElemProblem.twoPass])를 이미 본(또는 건너뛴) 문제 번호.
  final Set<int> _guided = {};
  final Set<String> _guidedKinds = {};

  /// O/X 문항에서 「잘 모르겠다」를 고른 문항 번호. 고른 즉시 오답노트에 남겼으므로
  /// 한 회 끝([_finish])에는 다시 넘기지 않는다.
  final Set<int> _unsureIdx = {};

  /// 「잘 모르겠다」 보기 · 피드백 바탕(맞음 · 틀림과 다른 차분한 색).
  static const Color _unsureFill = Color(0xFFFFF1CC);
  static const Color _unsureInk = Color(0xFF7A5200);
  final List<double> _times = [];
  final Stopwatch _watch = Stopwatch();
  Timer? _advance;
  var _finished = false;
  ElemVerdict? _verdict;
  String? _rewardText;
  ElemProgressStore? _store;
  late int _count;

  // 읽어주기
  var _readAloud = false;
  String? _pending;
  var _sayToken = 0;
  var _pausedForSpeech = false;
  WordTtsService? _tts;

  // 등급
  ElemGrade? _grade;
  var _gradeLine = '';
  List<ElemUnitRef> _lowerRefs = const [];
  var _suggestLower = false;
  final Random _lineRandom = Random();

  ElemStage get _stage => widget.tree.stages[widget.stageIndex];
  ElemProblem get _problem => _problems[_index];

  @override
  void initState() {
    super.initState();
    _store = widget.store;
    _count = widget.questionCount ?? _store?.questionCount ?? 10;
    _readAloud = _store?.readAloud ?? false;
    try {
      _readAloud = ref.read(elemReadAloudEnabledProvider);
    } catch (_) {}
    if (_store == null && !_isMock) {
      ElemProgressStore.open().then((s) {
        if (!mounted) return;
        _store = s;
        if (s.readAloud && !_readAloud) {
          setState(() => _readAloud = true);
          _speakPrompt();
        }
      });
    }
    _start();
  }

  @override
  void dispose() {
    _advance?.cancel();
    _mockCountdown?.cancel();
    unawaited(_tts?.stop());
    super.dispose();
  }

  // ---- 읽어주기 ----

  WordTtsService? get _ttsService {
    if (_tts != null) return _tts;
    try {
      _tts = ref.read(wordTtsServiceProvider);
    } catch (_) {
      // 음성 엔진이 없어도 문제는 풀 수 있다.
    }
    return _tts;
  }

  void _speakPrompt() {
    if (!_readAloud || _finished || !mounted) return;
    unawaited(_say(_spokenPrompt));
  }

  /// 읽어 주는 동안 문제 시간을 멈추고, 다 읽으면 다시 잰다.
  Future<void> _say(String text) async {
    final token = ++_sayToken;
    final index = _index;
    if (_watch.isRunning && !_answered) {
      _watch.stop();
      _pausedForSpeech = true;
    }
    try {
      double? volume;
      try {
        volume = ref.read(hollongTtsVolumeProvider);
      } catch (_) {}
      await _ttsService?.speakKorean(elemSpeechText(text), volume: volume);
    } catch (_) {
      // 읽기 실패는 조용히 넘긴다.
    }
    if (!mounted || token != _sayToken) return;
    _resumeAfterSpeech(index);
  }

  void _resumeAfterSpeech(int index) {
    if (_pausedForSpeech && index == _index && !_answered && !_finished) _watch.start();
    _pausedForSpeech = false;
  }

  void _stopSpeech() {
    _sayToken++;
    unawaited(_tts?.stop());
    _resumeAfterSpeech(_index);
  }

  void _listenReadAloud() {
    try {
      ref.listen<bool>(elemReadAloudEnabledProvider, (prev, next) {
        if (next == _readAloud) return;
        setState(() {
          _readAloud = next;
          _pending = null;
        });
        unawaited(_store?.setReadAloud(next));
        if (next) {
          _speakPrompt();
        } else {
          _stopSpeech();
        }
      });
    } catch (_) {}
  }

  /// 보기 누르기: 읽어주기가 켜져 있으면 첫 번째는 읽고 고르기만, 같은 보기를 다시 누르면 확정.
  void _tapChoice(String c) {
    if (_answered) return;
    // 「잘 모르겠다」는 읽어주기 중에도 한 번에 확정한다(고민을 길게 끌지 않게).
    if (!_readAloud || _pending == c || _problem.isUnsure(c)) {
      _submit(c);
      return;
    }
    setState(() => _pending = c);
    unawaited(_say(c));
  }

  List<Widget> _topActions() => [
        if (_readAloud && !_finished)
          IconButton(
            key: const ValueKey('elem-read-replay'),
            tooltip: '문제 다시 듣기',
            onPressed: () => unawaited(_say(_spokenPrompt)),
            icon: const Icon(Icons.replay_rounded, color: EyChrome.seal),
          ),
      ];

  void _start() {
    _problems = widget.problemSet?.call(_random) ?? _stage.buildSet(_random, count: _count);
    _index = 0;
    _input = '';
    _clearFrac();
    _clearParen();
    _picked = null;
    _pending = null;
    _answered = false;
    _results.clear();
    _mockAnswers.clear();
    _mockCountdown?.cancel();
    _mockTimedOut = false;
    if (_isMock) {
      final total = 120 * _problems.length;
      final end = DateTime.now().add(Duration(seconds: total));
      _mockRemaining = total;
      _mockCountdown = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_finished) return;
        final elapsed = (end.difference(DateTime.now()).inMilliseconds / 1000).ceil();
        final remaining = total - timer.tick;
        setState(() => _mockRemaining = (elapsed < remaining ? elapsed : remaining).clamp(0, total));
        if (_mockRemaining > 0) return;
        _mockTimedOut = true;
        while (_results.length < _problems.length) {
          _results.add(false);
          _mockAnswers.add('미응답');
        }
        _finish();
      });
    }
    _unsureIdx.clear();
    _guided.clear();
    _guidedKinds.clear();
    _times.clear();
    _finished = false;
    _verdict = null;
    _grade = null;
    _suggestLower = false;
    _lowerRefs = const [];
    _pausedForSpeech = false;
    _watch
      ..reset()
      ..start();
    if (_readAloud) WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  void _sound(bool ok) {
    if (!widget.enableSound) return;
    try {
      if (!ref.read(soundEffectsEnabledProvider)) return;
      final s = ref.read(quizSoundServiceProvider);
      unawaited(ok ? s.playCorrect() : s.playWrong());
    } catch (_) {
      // 효과음이 없어도 연습은 이어간다.
    }
  }

  /// 이 트리의 학년(초1~6, 중1=7 …). 분수 답 채점 정책에 쓴다.
  int? get _treeGrade => widget.mockGrade ?? widget.contentGrade ?? ElemPrereqMap.unitOfTree(widget.tree.id)?.unit.grade;

  /// 읽어 주는 문제 글: 중등은 화면처럼 분수 답 끝에 「(기약분수로)」를 붙인다.
  String get _spokenPrompt => elemUpperTreeId(widget.tree.id) ? ElemFractionPolicy.notedPrompt(_problem) : _problem.prompt;

  void _submit(String value) {
    if (_answered || value.isEmpty) return;
    _watch.stop();
    _pausedForSpeech = false;
    _pending = null;
    if (_readAloud) {
      _sayToken++;
      unawaited(_tts?.stop());
    }
    // O/X 「잘 모르겠다」는 오답으로 센다. 풀이(반례)는 바로 아래 피드백에서 보여 준다.
    final unsure = _problem.isUnsure(value);
    final ok = !unsure && ElemFractionPolicy.accepts(grade: _treeGrade, problem: _problem, input: value);
    setState(() {
      _answered = true;
      _picked = value;
      _results.add(ok);
      if (_isMock || widget.problemSet != null) _mockAnswers.add(value);
      if (unsure) _unsureIdx.add(_results.length - 1);
      _times.add(_watch.elapsedMilliseconds / 1000);
    });
    if (_deferredFeedback) return;
    if (unsure) {
      // 틀림 효과음 대신 조용히 넘기고, 고른 즉시 오답노트(미션함)에 남긴다.
      unawaited(
        MidMissionRecorder.recordWrongNow(
          prefs: _prefsOrNull(),
          treeId: widget.tree.id,
          stageId: _stage.id,
          prompt: _problem.prompt,
          unsure: true,
        ),
      );
      return;
    }
    _sound(ok);
    ElemPageSfx.play(ok ? ElemSfxEvent.correct : ElemSfxEvent.wrong);
    if (ok && !_isLearningOx) {
      _advance = Timer(widget.autoAdvance, _next);
    }
  }

  void _next() {
    _advance?.cancel();
    // 마지막 문제에서 「다음」을 빠르게 두 번 눌러도 결과(등급·D 누적)는 한 번만 낸다.
    if (!mounted || _finished || (_isLearningOx && !_answered)) return;
    if (_index >= _problems.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _index += 1;
      _input = '';
      _clearFrac();
      _clearParen();
      _picked = null;
      _pending = null;
      _answered = false;
    });
    _pausedForSpeech = false;
    _watch
      ..reset()
      ..start();
    _speakPrompt();
  }

  double get _avg => _times.isEmpty ? 0 : _times.reduce((a, b) => a + b) / _times.length;
  int get _correct => _results.where((v) => v).length;

  void _finish() {
    if (_finished) return;
    widget.exitFlag?.completed = true;
    if (_isMock) {
      _mockCountdown?.cancel();
      _stopSpeech();
      setState(() => _finished = true);
      return;
    }
    final verdict = ElemPassPolicy.judge(
      correct: _correct,
      total: _results.length,
      averageSeconds: _avg,
      stage: _stage,
      hasLowerStage: _lowerIndex != null,
    );
    final grade = ElemGradePolicy.judge(
      correct: _correct,
      total: _results.length,
      averageSeconds: _avg,
      limitSeconds: _stage.seconds,
    );
    final unitRef = ElemPrereqMap.unitOfTree(widget.tree.id);
    var dCount = 0;
    if (grade == ElemGrade.d && unitRef != null) {
      dCount = (_store?.gradeDCount(unitRef.unit.id) ?? 0) + 1;
      unawaited(_store?.addGradeD(unitRef.unit.id));
    }
    final suggest = ElemGradePolicy.suggestLower(grade: grade, dCountIncludingThis: dCount);
    final lower = suggest && unitRef != null ? ElemPrereqMap.lowerOf(unitRef.unit.id) : const <ElemUnitRef>[];
    _stopSpeech();
    setState(() {
      _finished = true;
      _verdict = verdict;
      _grade = grade;
      _suggestLower = suggest;
      _lowerRefs = lower;
      _gradeLine = !suggest
          ? ElemGradeLines.pick(grade, _lineRandom)
          : lower.isNotEmpty
              ? ElemGradeLines.lower(lower.first.label, _lineRandom)
              : ElemGradeLines.noLower(_lineRandom);
    });
    // 순서를 건너뛰어 뒤 유형을 먼저 풀었어도 이 회의 등급을 그 유형에 그대로 남긴다.
    unawaited(_store?.saveRun(
      _stage.id,
      passed: verdict == ElemVerdict.passed,
      correct: _correct,
      averageSeconds: _avg,
      grade: grade,
    ));
    final mirrorId = widget.mirrorStageId;
    if (mirrorId != null && mirrorId != _stage.id) {
      unawaited(_store?.saveRun(
        mirrorId,
        passed: verdict == ElemVerdict.passed,
        correct: _correct,
        averageSeconds: _avg,
        grade: grade,
      ));
    }
    // 내 학년보다 아래 학년 콘텐츠: 학습은 자유, 구슬·별빛 결정 보상은 없음(학년 미설정·선생님·개발자는 제외).
    final rewardEligible = GradeRewardPolicy.eligibleForId(_prefsOrNull(), widget.tree.id);
    _rewardText = rewardEligible ? null : GradeRewardPolicy.reviewOnlyNote;
    final contentGrade = widget.subunitShardContentGrade;
    final shardPrefs = contentGrade == null ? null : _prefsOrNull();
    if (contentGrade != null && shardPrefs != null &&
        _stage.kind == ElemStageKind.finalAssessment) {
      unawaited(_claimFinalShard(shardPrefs, contentGrade, grade));
    }
    final reward = widget.onRunReward;
    if (reward != null) {
      unawaited(() async {
        final text = await reward(verdict == ElemVerdict.passed);
        if (mounted && text != null && text.isNotEmpty) setState(() => _rewardText = text);
      }());
    }
    unawaited(
      ElemHomework.notifyIfAssigned(
        ref,
        treeId: widget.tree.id,
        correct: _correct,
        total: _results.length,
      ),
    );
    // 오늘의 미션함(매일학습 횟수 · 새 학습소 오답)에 남긴다. 진도·별 키는 건드리지 않는다.
    unawaited(
      MidMissionRecorder.recordPracticeFinished(
        prefs: _prefsOrNull(),
        treeId: widget.tree.id,
        stageId: _stage.id,
        passed: verdict == ElemVerdict.passed,
        rewardEligible: rewardEligible,
        // 「잘 모르겠다」 문항은 고른 순간 이미 남겼으니 빼고, 그 수만 알려 준다(두 번 세지 않기).
        wrongPrompts: [
          for (var i = 0; i < _results.length && i < _problems.length; i++)
            if (!_results[i] && (_deferredFeedback || !_unsureIdx.contains(i))) _problems[i].prompt,
        ],
        loggedLive: _deferredFeedback ? 0 : _unsureIdx.length,
      ),
    );
  }

  Future<void> _claimFinalShard(
    SharedPreferences prefs,
    int contentGrade,
    ElemGrade grade,
  ) async {
    try {
      final wallet = ref.read(starlightShardControllerProvider.notifier);
      final amount = await ElemFinalShardRewards.claim(
        prefs: prefs,
        contentGrade: contentGrade,
        stageId: _stage.id,
        isS: grade == ElemGrade.s,
        submitted: _results.length,
        questionCount: _problems.length,
        roll: (key) => wallet.claimDrop(
          grade: grade.label,
          reason: '수학 소단원 총괄평가',
          dedupeKey: key,
          contentGrade: contentGrade,
        ),
      );
      if (mounted && amount != null) {
        setState(() => _rewardText = amount > 0
            ? '별빛 파편 +$amount 획득!'
            : '별빛 파편 미당첨');
      }
    } catch (error) {
      debugPrint('Math subunit shard reward: $error');
    }
  }

  SharedPreferences? _prefsOrNull() {
    try {
      return ref.read(sharedPreferencesProvider);
    } catch (_) {
      return null;
    }
  }

  /// 문장제 2·3단계에서 한 단계 아래(그림이 더 많은 단계).
  int? get _lowerIndex {
    if (!_stage.kind.isWord || _stage.kind == ElemStageKind.wordPicture) return null;
    final i = widget.stageIndex - 1;
    return i >= 0 && widget.tree.stages[i].kind.isWord ? i : null;
  }

  bool _passedId(String id) => _store?.passed(id) ?? false;

  bool get _passedNow => _verdict == ElemVerdict.passed;

  /// 이어서 할 유형: 아직 통과하지 않은 다음 유형(뒤 → 앞 순). 모두 통과면 바로 다음 칸(복습).
  int? get _nextIndex => ElemStageFlow.nextStage(
        widget.tree.stages,
        widget.stageIndex,
        _passedId,
        currentPassed: _passedNow,
      );

  /// 소단원 유형을 이번 회로 모두 통과했고, 총괄평가가 아직이면 「총괄평가로」를 권한다.
  bool get _offerFinal =>
      widget.offerFinalWhenDone &&
      _passedNow &&
      _stage.kind != ElemStageKind.finalAssessment &&
      ElemFinalAssessment.exists(widget.tree) &&
      ElemStageFlow.allPassed(widget.tree.stages, widget.stageIndex, _passedId, currentPassed: true) &&
      !_passedId(ElemFinalAssessment.stageId(widget.tree));

  /// 다른 단계로 가기: 이 화면을 닫으며 단계 번호를 돌려준다(목록 화면이 연다).
  void _goStage(int i) => Navigator.of(context).pop(i);

  /// 등급이 나타난 뒤: 읽어주기가 켜져 있으면 호롱 대사를 읽는다.
  void _onGradeShown() {
    if (_readAloud && _gradeLine.isNotEmpty) unawaited(_say(_gradeLine));
  }

  /// 결과 애니메이션이 끝난 뒤: D가 쌓였으면 아랫단계 팝업.
  Future<void> _onResultShown() async {
    if (!_suggestLower || _lowerRefs.isEmpty || !mounted) return;
    final go = await showDialog<ElemUnitRef>(
      context: context,
      builder: (ctx) => Theme(
        data: EyChrome.theme(Theme.of(ctx)),
        child: AlertDialog(
          key: const ValueKey('elem-lower-dialog'),
          backgroundColor: EyChrome.paperCard,
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ElemHollongAvatar(size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: elemMathText(
                  '「${widget.tree.title}」 단원이 자꾸 어렵게 느껴지면 아랫단계부터 다시 다져 봐요.\n'
                  '기초를 연습하고 오면 훨씬 쉬워질 거예요!',
                  style: const TextStyle(color: EyChrome.ink, fontSize: 18, fontWeight: FontWeight.w800, height: 1.4),
                ),
              ),
            ],
          ),
          actions: [
            OutlinedButton(
              key: const ValueKey('elem-lower-later'),
              style: elemOutlined(),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('다음에 할게요'),
            ),
            for (final (i, r) in _lowerRefs.take(2).indexed)
              FilledButton(
                key: ValueKey('elem-lower-go-$i'),
                style: elemFilled(),
                onPressed: () => Navigator.of(ctx).pop(r),
                child: Text('${r.label} 하러 가기'),
              ),
          ],
        ),
      ),
    );
    if (go == null || !mounted) return;
    Navigator.of(context).pop(ElemGoUnit(grade: go.grade, unitId: go.unit.id));
  }

  @override
  Widget build(BuildContext context) {
    _listenReadAloud();
    final title = '${widget.tree.title} · ${_stage.title}';
    if (_finished && _isMock) return _mockResult(title);
    if (_finished) {
      return ElemPageScaffold(
        title: title,
        right: '결과',
        actions: _topActions(),
        showRightScale: false,
        body: ElemTextScalePane.left(child: _resultBody()),
        bottom: _resultButtons(),
      );
    }
    final guide = _problem.twoPass;
    final exampleId = guide?.workedExample?.id;
    if (!_isMock && !widget.skipTypeGuidance && guide != null && !_guided.contains(_index) &&
        (exampleId == null || !_guidedKinds.contains(exampleId))) {
      return ElemPageScaffold(
        title: title,
        right: '${_index + 1} / ${_problems.length} · 호롱이와 먼저',
        actions: _topActions(),
        showRightScale: exampleId == null || MediaQuery.sizeOf(context).width >= 620,
        body: ElemTwoPassView(
          key: ValueKey('elem-twopass-$_index'),
          problem: _problem,
          guide: guide,
          explainFirst: exampleId != null,
          onDone: () {
            setState(() {
              _guided.add(_index);
              if (exampleId != null) _guidedKinds.add(exampleId);
            });
            // 안내를 보는 시간은 풀이 시간에 넣지 않는다.
            _watch
              ..reset()
              ..start();
            _speakPrompt();
          },
        ),
      );
    }
    final mid = elemUpperTreeId(widget.tree.id);
    return ElemPageScaffold(
      title: title,
      right: _isMock
          ? '${_index + 1} / ${_problems.length} · 남은 시간 ${_mockRemaining ~/ 60}:${(_mockRemaining % 60).toString().padLeft(2, '0')}'
          : '${_index + 1} / ${_problems.length} · 기준 ${_stage.seconds.toStringAsFixed(0)}초',
      actions: _topActions(),
      showRightScale: !mid,
      body: mid
          ? ElemProblemPracticeBody(
              problem: _problem,
              padKey: '$_index',
              // 중등은 「연산 반복」 대신 단계 제목을 보여 준다(stage id·진도 키는 그대로).
              kindLabel: _stage.kind == ElemStageKind.compute ? _stage.title : _stage.kind.labelKo,
              answerBox: _problem.isChoice ? null : _answerBox(),
              choiceBox: _problem.isChoice ? _choiceBox() : null,
              feedback: _answered && !_deferredFeedback ? _feedback() : null,
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 52, child: ElemTextScalePane.left(child: _questionCard())),
                const SizedBox(width: 10),
                Expanded(
                  flex: 48,
                  child: ElemTextScalePane.right(
                    child: _problem is ElemParenProblem && _problem.figure == null
                        ? _parenPane(_problem as ElemParenProblem)
                        : ElemFigurePanel(
                      key: ValueKey('elem-practice-figure-$_index'),
                      figure: _problem.figure,
                      label: _stage.kind == ElemStageKind.wordHint ? '힌트 그림' : '그림',
                      emptyText: _stage.kind == ElemStageKind.wordText
                          ? '그림 없이 문장만 읽고 풀어요.'
                          : '머릿속으로 빠르게 계산해요.',
                    ),
                  ),
                ),
              ],
            ),
      bottom: _answered && (_deferredFeedback || _isLearningOx || !_results.last)
          ? _nextRow()
          : (mid && _problem.isChoice ? null : _answerRow()),
    );
  }


  void _clearParen() {
    _parenOpen = null;
    _parenClose = null;
  }

  void _pickParenOpen(int i) {
    if (_answered) return;
    final p = _problem;
    if (p is! ElemParenProblem) return;
    setState(() {
      _parenOpen = i;
      final c = _parenClose;
      if (c != null && !ElemParenProblem.isValidPair(p.terms.length, i, c)) _parenClose = null;
    });
  }

  void _pickParenClose(int i) {
    if (_answered) return;
    final p = _problem;
    final o = _parenOpen;
    if (p is! ElemParenProblem || o == null || !ElemParenProblem.isValidPair(p.terms.length, o, i)) return;
    setState(() => _parenClose = i);
  }

  Widget _parenPicker(ElemParenProblem p) => ElemParenPicker(
        key: ValueKey('elem-paren-$_index'),
        problem: p,
        open: _parenOpen,
        close: _parenClose,
        enabled: !_answered,
        onOpen: _pickParenOpen,
        onClose: _pickParenClose,
      );

  /// 괄호 문항 오른쪽 판: 그림 대신 괄호 자리 고르기를 크게 보여 준다(가로 화면에서도 가려지지 않게).
  Widget _parenPane(ElemParenProblem p) => EyPaperCard(
        key: const ValueKey('elem-paren-pane'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: ElemScrollHint(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const Align(alignment: Alignment.centerLeft, child: ElemPaneLabel('괄호 넣기')),
              const SizedBox(height: 10),
              _parenPicker(p),
            ],
          ),
        ),
      );

  /// 괄호 문항 아래 줄: 다시 고르기 · 확인.
  Widget _parenRow(ElemParenProblem p) {
    final o = _parenOpen, c = _parenClose;
    return Row(
      children: [
        const Spacer(),
        OutlinedButton(
          key: const ValueKey('elem-paren-clear'),
          style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(110, 50))),
          onPressed: _answered || (o == null && c == null) ? null : () => setState(_clearParen),
          child: const Text('다시 고르기'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('elem-paren-ok'),
          style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(96, 50))),
          onPressed: !_answered && o != null && c != null ? () => _submit(p.submission(o, c)) : null,
          child: const Text('확인'),
        ),
      ],
    );
  }

  void _clearFrac() {
    _fracNum = '';
    _fracDen = '';
    _fracField = 1;
    _fracNeg = false;
  }

  String get _fracAnswer => '${_fracNeg ? '-' : ''}$_fracNum/$_fracDen';

  void _typeFrac(String k) {
    if (_answered) return;
    setState(() {
      if (k == '-') {
        _fracNeg = !_fracNeg;
        return;
      }
      if (k == '/') {
        _fracField = _fracField == 1 ? 2 : 1;
        return;
      }
      if (_fracField == 1) {
        if (_fracNum.length < 3) _fracNum += k;
      } else if (_fracDen.length < 3) {
        _fracDen += k;
      }
    });
  }

  void _deleteFrac() {
    if (_answered) return;
    setState(() {
      String cut(String s) => s.isEmpty ? s : s.substring(0, s.length - 1);
      if (_fracField == 1) {
        _fracNum = cut(_fracNum);
      } else {
        _fracDen = cut(_fracDen);
      }
    });
  }

  void _nextFracField() {
    if (_answered) return;
    setState(() => _fracField = _fracField == 1 ? 2 : 1);
  }

  KeyEventResult _fracKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _answered || !_problem.isFraction) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.slash || k == LogicalKeyboardKey.numpadDivide) {
      _nextFracField();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.backspace) {
      _deleteFrac();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.minus || k == LogicalKeyboardKey.numpadSubtract) {
      _typeFrac('-');
      return KeyEventResult.handled;
    }
    final label = k.keyLabel;
    if (label.length == 1 && '0123456789'.contains(label)) {
      _typeFrac(label);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  Widget _answerBox() {
    if (_problem.isFraction) return _fractionBox();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const ValueKey('elem-answer-box'),
        constraints: const BoxConstraints(minWidth: 120),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: EyChrome.seal, width: 2.5),
        ),
        // 근호 답(중3)은 친 그대로 `2√3` 이 아니라 가로 막대가 있는 근호로 보여 준다. 근호가 없으면 예전처럼 글자 그대로.
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: EyChrome.ink, fontSize: 36, fontWeight: FontWeight.w900),
          child: elemMathText(
            _input.isEmpty ? '?' : elemRadicalInput(_input),
            textAlign: TextAlign.center,
            style: const TextStyle(color: EyChrome.ink, fontSize: 36, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }

  Widget _fractionBox() {
    Widget box(int field, String value, String name) => GestureDetector(
          key: ValueKey('elem-frac-box-$name'),
          onTap: _answered ? null : () => setState(() => _fracField = field),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56),
            height: 40,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _fracField == field && !_answered ? EyChrome.seal : EyChrome.line,
                width: _fracField == field && !_answered ? 2.5 : 1,
              ),
            ),
            child: Text(value.isEmpty ? ' ' : value, style: const TextStyle(color: EyChrome.ink, fontSize: 24, fontWeight: FontWeight.w900)),
          ),
        );
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            key: const ValueKey('elem-frac-sign'),
            onTap: _answered ? null : () => _typeFrac('-'),
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(_fracNeg ? '−' : '+', style: TextStyle(color: _fracNeg ? EyChrome.ink : EyChrome.inkSoft, fontSize: 32, fontWeight: FontWeight.w900)),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              box(1, _fracNum, 'num'),
              Container(key: const ValueKey('elem-frac-bar'), width: 72, height: 3, margin: const EdgeInsets.symmetric(vertical: 3), color: EyChrome.ink),
              box(2, _fracDen, 'den'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _questionCard() {
    final p = _problem;
    return EyPaperCard(
      key: ValueKey('elem-question-$_index'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: ElemScrollHint(
        child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Align(alignment: Alignment.centerLeft, child: ElemPaneLabel(_stage.kind.labelKo)),
          const SizedBox(height: 10),
          elemMathText(
            p.prompt,
            key: const ValueKey('elem-prompt'),
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: ElemText.prompt + 2,
              height: 1.4,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (p is ElemParenProblem) ...[
            // 그림이 있는 괄호 문항만 문제 카드 안에서 고른다(보통은 오른쪽 판).
            if (p.figure != null) ...[
              const SizedBox(height: 12),
              _parenPicker(p),
            ],
          ] else if (!p.isChoice) ...[
            const SizedBox(height: 12),
            _answerBox(),
          ],
          if (_answered && !_deferredFeedback) ...[
            const SizedBox(height: 12),
            _feedback(),
          ],
        ],
      ),
      ),
    );
  }

  bool get _lastUnsure => _results.isNotEmpty && _unsureIdx.contains(_results.length - 1);

  Widget _feedback() {
    final ok = _results.last;
    final unsure = _lastUnsure;
    final reduceHint = unsure
        ? null
        : ElemFractionPolicy.feedbackHint(grade: _treeGrade, problem: _problem, input: _picked ?? '', correct: ok);
    return Container(
      key: ValueKey(unsure ? 'elem-feedback-unsure' : 'elem-feedback'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: unsure ? _unsureFill : ok ? EyChrome.choiceCorrect : EyChrome.choiceWrong,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          elemMathText(
            unsure
                ? '솔직하게 골라 줘서 좋아요! 정답은 ${_problem.answer}예요. 오답노트에 담아 두었어요.'
                : ok
                    ? '맞았어요!'
                    : '정답은 ${_problem.answer}',
            style: TextStyle(
              color: unsure ? _unsureInk : ok ? EyChrome.correctInk : EyChrome.wrongInk,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (reduceHint != null) ...[
            const SizedBox(height: 4),
            elemMathText(
              reduceHint,
              key: const ValueKey('elem-reduce-hint'),
              style: const TextStyle(color: EyChrome.ink, fontSize: 19, height: 1.35, fontWeight: FontWeight.w900),
            ),
          ],
          const SizedBox(height: 4),
          ElemExplanationText(
            _problem.explanation,
            style: const TextStyle(color: EyChrome.ink, fontSize: 19, height: 1.35, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  /// 그림 객관식 보기 단추 안: 번호와 그림(보기 글은 보이지 않는다).
  /// 그래프 · 도형을 읽을 수 있게 화면 높이의 40%(112~200)까지 키우고, 번호는 그림 왼쪽 위에 겹쳐 그림 칸을 넓힌다.
  Widget _figureChoice(int i, ElemFigure figure, {required bool pending}) {
    const marks = ['①', '②', '③', '④', '⑤'];
    final height = (MediaQuery.sizeOf(context).height * 0.4).clamp(112.0, 200.0);
    return SizedBox(
      key: ValueKey('elem-choice-figure-$i'),
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(color: Colors.white, child: ElemFigureView(figure, showCaption: false)),
          ),
          Positioned(
            left: 2,
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: pending ? EyChrome.paper : const Color(0xD9FFFFFF),
              child: Text(
                pending ? '${marks[i % marks.length]}  한 번 더 누르면 답!' : marks[i % marks.length],
                key: pending ? const ValueKey('elem-choice-confirm-hint') : null,
                style: TextStyle(
                  color: pending ? EyChrome.keyTitle : EyChrome.ink,
                  fontSize: pending ? 13 : 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// O/X 문항: O · X · 잘 모르겠다 세 단추(번호 없음). 위 학년 카드 안 · 초등 아래 줄 모두 이 줄을 쓴다.
  Widget _oxRow() {
    final p = _problem;
    Widget button(String c, String key, {required bool unsure}) {
      final pending = !_answered && c == _pending;
      return Expanded(
        flex: unsure ? 4 : 3,
        child: OutlinedButton(
          key: ValueKey(key),
          style: elemOutlined().copyWith(
            minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
            backgroundColor: WidgetStatePropertyAll(_choiceFill(c)),
            foregroundColor: WidgetStatePropertyAll(unsure ? _unsureInk : EyChrome.ink),
            side: pending ? const WidgetStatePropertyAll(BorderSide(color: EyChrome.keyBorder, width: 3)) : null,
          ),
          onPressed: _answered ? null : () => _tapChoice(c),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  c,
                  style: TextStyle(fontSize: unsure ? 18 : 28, fontWeight: FontWeight.w900),
                ),
                if (pending)
                  const Text(
                    '한 번 더 누르면 답!',
                    key: ValueKey('elem-choice-confirm-hint'),
                    style: TextStyle(color: EyChrome.keyTitle, fontSize: 12, fontWeight: FontWeight.w800),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      key: const ValueKey('elem-ox-row'),
      children: [
        for (final (i, c) in p.choices!.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          button(
            c,
            c == ElemProblem.oxO
                ? 'elem-ox-o'
                : c == ElemProblem.oxX
                    ? 'elem-ox-x'
                    : 'elem-ox-unsure',
            unsure: p.isUnsure(c),
          ),
        ],
      ],
    );
  }

  /// 중등 객관식: 왼쪽 카드 안, 문제 글 아래의 ①~⑤ 보기(아래 줄 단추 없음).
  Widget _choiceBox() {
    final p = _problem;
    if (p.isOx) return _oxRow();
    const marks = ['①', '②', '③', '④', '⑤'];
    return Column(
      key: const ValueKey('elem-choice-box'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < p.choices!.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          OutlinedButton(
            key: ValueKey('elem-choice-$i'),
            style: elemOutlined().copyWith(
              alignment: Alignment.centerLeft,
              padding: WidgetStatePropertyAll(
                p.choiceFigures != null ? const EdgeInsets.all(4) : const EdgeInsets.fromLTRB(12, 10, 12, 10),
              ),
              backgroundColor: WidgetStatePropertyAll(_choiceFill(p.choices![i])),
              foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
              side: !_answered && p.choices![i] == _pending
                  ? const WidgetStatePropertyAll(BorderSide(color: EyChrome.keyBorder, width: 3))
                  : null,
            ),
            onPressed: _answered ? null : () => _tapChoice(p.choices![i]),
            child: p.choiceFigures != null
                ? _figureChoice(i, p.choiceFigures![i], pending: !_answered && p.choices![i] == _pending)
                : Row(
                    children: [
                      Text(
                        marks[i % marks.length],
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: !_answered && p.choices![i] == _pending
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    elemMathText(p.choices![i]),
                                    const Text(
                                      '한 번 더 누르면 답!',
                                      key: ValueKey('elem-choice-confirm-hint'),
                                      style: TextStyle(color: EyChrome.keyTitle, fontSize: 12, fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                )
                              : elemMathText(p.choices![i]),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ],
    );
  }

  Widget _answerRow() {
    final p = _problem;
    if (p is ElemParenProblem) return _parenRow(p);
    if (p.isOx) return _oxRow();
    if (p.isChoice) {
      return Row(
        children: [
          for (var i = 0; i < p.choices!.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                key: ValueKey('elem-choice-$i'),
                style: elemOutlined().copyWith(
                  // 그림 보기는 단추 안 여백을 줄여 그림을 크게 보인다.
                  padding: p.choiceFigures != null ? const WidgetStatePropertyAll(EdgeInsets.all(4)) : null,
                  backgroundColor: WidgetStatePropertyAll(_choiceFill(p.choices![i])),
                  foregroundColor: const WidgetStatePropertyAll(EyChrome.ink),
                  side: !_answered && p.choices![i] == _pending
                      ? const WidgetStatePropertyAll(BorderSide(color: EyChrome.keyBorder, width: 3))
                      : null,
                ),
                onPressed: _answered ? null : () => _tapChoice(p.choices![i]),
                child: p.choiceFigures != null
                    ? _figureChoice(i, p.choiceFigures![i], pending: !_answered && p.choices![i] == _pending)
                    : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: !_answered && p.choices![i] == _pending
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            elemMathText(p.choices![i]),
                            const Text(
                              '한 번 더 누르면 답!',
                              key: ValueKey('elem-choice-confirm-hint'),
                              style: TextStyle(color: EyChrome.keyTitle, fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        )
                      : elemMathText(p.choices![i]),
                ),
              ),
            ),
          ],
        ],
      );
    }
    final frac = p.isFraction;
    final extra = [...p.extraKeys];
    if (frac && !extra.contains('/')) extra.add('/');
    if ((frac || p.signed) && !extra.contains('-')) extra.add('-');
    final keys = [for (var d = 1; d <= 10; d++) '${d % 10}', ...extra];
    final pad = Row(
      children: [
        for (final (i, k) in keys.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: OutlinedButton(
              key: ValueKey('elem-key-${k == '.' ? 'dot' : k == '/' ? 'slash' : k}'),
              style: elemOutlined().copyWith(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: const WidgetStatePropertyAll(Size(40, 50)),
              ),
              onPressed: _answered || (!frac && _input.length >= p.inputLimit)
                  ? null
                  : () => frac ? _typeFrac(k) : setState(() => _input = elemTypeKey(_input, k)),
              child: Text(k, style: const TextStyle(fontSize: 22)),
            ),
          ),
        ],
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('elem-key-del'),
          style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(64, 50))),
          onPressed: _answered || (frac ? _fracNum.isEmpty && _fracDen.isEmpty : _input.isEmpty)
              ? null
              : () => frac ? _deleteFrac() : setState(() => _input = _input.substring(0, _input.length - 1)),
          child: const Text('지우기'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const ValueKey('elem-key-ok'),
          style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(72, 50))),
          onPressed: _answered || (frac ? _fracNum.isEmpty || _fracDen.isEmpty : _input.isEmpty)
              ? null
              : () => _submit(frac ? _fracAnswer : _input),
          child: const Text('확인'),
        ),
      ],
    );
    if (!frac) return pad;
    return Focus(autofocus: true, onKeyEvent: _fracKey, child: pad);
  }

  Color _choiceFill(String c) {
    if (!_answered) return c == _pending ? EyChrome.keyFill : EyChrome.paperCard;
    if (_deferredFeedback) return c == _picked ? EyChrome.keyFill : EyChrome.paperCard;
    if (c == _problem.answer) return EyChrome.choiceCorrect;
    if (c == _picked) return _problem.isUnsure(c) ? _unsureFill : EyChrome.choiceWrong;
    return EyChrome.paperCard;
  }

  Widget _nextRow() => Row(
        children: [
          const Spacer(),
          FilledButton(
            key: const ValueKey('elem-next'),
            style: elemFilled(),
            onPressed: _next,
            child: Text(_index >= _problems.length - 1 ? '결과 보기' : '다음 문제'),
          ),
        ],
      );

  String get _verdictText => switch (_verdict!) {
        ElemVerdict.passed => '통과! 아주 잘했어요.',
        ElemVerdict.accurateButSlow => '정확해요! 조금 더 빠르게 한 번 더 해 봐요.',
        ElemVerdict.retry => '조금만 더! 같은 단계를 다시 해 봐요.',
        ElemVerdict.stepDown => '그림이 있는 단계에서 다시 연습해 봐요.',
      };

  Widget _mockResult(String title) {
    return ElemPageScaffold(
      title: title,
      right: '결과',
      showRightScale: false,
      body: ListView(
        key: const ValueKey('math-range-mock-result'),
        padding: const EdgeInsets.all(12),
        children: [
          Text('정답 $_correct / ${_results.length}문항',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text('결과는 학습 진도나 보상에 반영되지 않아요.'),
          if (_mockTimedOut) const Text('제한시간이 끝나 자동 제출됐어요.'),
          for (var i = 0; i < _results.length; i++)
            ExpansionTile(
              key: ValueKey('math-range-mock-review-$i'),
              title: Text('${i + 1}번 · ${_results[i] ? '정답' : '오답'}'),
              subtitle: elemMathText(_problems[i].prompt),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_problems[i].figure case final figure?)
                  SizedBox(height: 220, child: ElemFigureView(figure, showCaption: true)),
                if (_problems[i].choiceFigures case final figures?)
                  if (_problems[i].choices?.indexOf(_problems[i].answer)
                      case final int answerIndex when answerIndex >= 0 && answerIndex < figures.length)
                    SizedBox(height: 220, child: ElemFigureView(figures[answerIndex], showCaption: true)),
                elemMathText('내 답: ${_mockAnswers[i]}'),
                elemMathText('정답: ${_problems[i].answer}'),
                const SizedBox(height: 6),
                ElemExplanationText(_problems[i].explanation),
                if (_problems[i].solutionFigure case final figure?)
                  SizedBox(height: 220, child: ElemFigureView(figure, showCaption: true)),
              ],
            ),
        ],
      ),
      bottom: Align(
        alignment: Alignment.centerRight,
        child: FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('목록으로'),
        ),
      ),
    );
  }

  Widget _resultBody() {
    return ElemGradeResultView(
      key: ValueKey('elem-grade-result-${_grade!.name}'),
      grade: _grade!,
      line: _gradeLine,
      total: _results.length,
      correct: _correct,
      averageSeconds: _avg,
      limitSeconds: _stage.seconds,
      passRule: '통과 기준: ${_results.length}문제 중 ${ElemPassPolicy.needFor(_results.length)}개 이상',
      verdict: Text(
        _verdictText,
        key: ValueKey('elem-verdict-${_verdict!.name}'),
        style: TextStyle(
          color: _verdict == ElemVerdict.passed ? EyChrome.correctInk : EyChrome.wrongInk,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_rewardText != null) ElemCrystalRewardBadge(text: _rewardText!),
          if (widget.problemSet != null)
            OutlinedButton(
              key: const ValueKey('elem-advanced-review'),
              onPressed: () => showDialog<void>(context: context, builder: (ctx) => AlertDialog(
                title: const Text('문항별 정답과 풀이'),
                content: SizedBox(width: 590, child: ListView(shrinkWrap: true, children: [
                  for (var i = 0; i < _results.length; i++)
                    ExpansionTile(
                      title: Text('${i + 1}번 · ${_results[i] ? '정답' : '오답'}'),
                      subtitle: elemMathText(_problems[i].prompt),
                      children: [
                        elemMathText('내 답: ${_mockAnswers[i]}'),
                        elemMathText('정답: ${_problems[i].answer}'),
                        ElemExplanationText(_problems[i].explanation),
                      ],
                    ),
                ])),
                actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('닫기'))],
              )),
              child: const Text('문항별 정답과 풀이'),
            ),
          if (widget.problemSet == null && _stage.maxUniqueQuestions != null)
            Text('고유 문항 최대 개'),
          if (widget.problemSet == null && _stage.maxUniqueQuestions == null) ElemCountPicker(
            label: '다음 회 문제 수',
            value: _count,
            onChanged: (n) {
              setState(() => _count = n);
              unawaited(_store?.setQuestionCount(n));
            },
          ),
        ],
      ),
      onGradeShown: _onGradeShown,
      onFinished: () => unawaited(_onResultShown()),
    );
  }

  Widget _resultButtons() {
    final lower = _lowerIndex;
    final next = _nextIndex;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton(
          key: const ValueKey('elem-result-list'),
          style: elemOutlined(),
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('목록으로'),
        ),
        const SizedBox(width: 10),
        if (_verdict == ElemVerdict.stepDown && lower != null) ...[
          OutlinedButton(
            key: const ValueKey('elem-result-down'),
            style: elemOutlined(),
            onPressed: () => _goStage(lower),
            child: const Text('한 단계 아래로'),
          ),
          const SizedBox(width: 10),
        ],
        FilledButton(
          key: const ValueKey('elem-result-retry'),
          style: _verdict == ElemVerdict.passed ? elemOutlined() : elemFilled(),
          onPressed: () => setState(_start),
          child: const Text('다시 하기'),
        ),
        if (_offerFinal) ...[
          const SizedBox(width: 10),
          FilledButton(
            key: const ValueKey('elem-result-final'),
            style: elemFilled(),
            onPressed: () => Navigator.of(context).pop(const ElemGoFinal()),
            child: const Text('다음: ${ElemFinalAssessment.title}'),
          ),
        ] else if (_passedNow && next != null) ...[
          const SizedBox(width: 10),
          FilledButton(
            key: const ValueKey('elem-result-next'),
            style: elemFilled(),
            onPressed: () => _goStage(next),
            child: elemMathText('다음: ${widget.tree.stages[next].title}'),
          ),
        ] else if (_passedNow && widget.nextLevel != null) ...[
          const SizedBox(width: 10),
          FilledButton(
            key: const ValueKey('elem-result-next-level'),
            style: elemFilled(),
            onPressed: () => Navigator.of(context).pop(ElemGoNextLevel(widget.nextLevel!)),
            child: elemMathText(widget.nextLevelLabel ?? '다음 레벨'),
          ),
        ],
      ],
    );
  }
}
