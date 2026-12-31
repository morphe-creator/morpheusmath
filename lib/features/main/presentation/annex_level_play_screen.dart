import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/layout/annex_choice_font.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_lab_entry_screen.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_sound_settings_sheet.dart';
import 'package:morpheusmath/features/main/data/annex_path_curriculum.dart';
import 'package:morpheusmath/features/main/data/annex_path_progress.dart';
import 'package:morpheusmath/features/main/presentation/widgets/annex_hangul_trace_panel.dart';
import 'package:morpheusmath/features/main/presentation/widgets/annex_notebook_chrome.dart';

/// 별관 한글 길·숫자 길 레벨 안 학습 화면 (시안 3).
///
/// 5단계 흐름: ① 호롱이 도입 → ② 만나기 → ③ 따라 하기/따라쓰기 → ④ 놀이 퀴즈 → ⑤ 결과.
/// 미니 보스([miniBossIndex])는 8문항 혼합 확인 → 결과로 바로 진행한다.
class AnnexLevelPlayScreen extends ConsumerStatefulWidget {
  const AnnexLevelPlayScreen({
    super.key,
    required this.path,
    required this.level,
    this.initialStep = 0,
    this.miniBossIndex,
    this.onSwitchOtherPath,
  });

  final AnnexPathKind path;
  final int level;
  final int initialStep;
  final int? miniBossIndex;
  final VoidCallback? onSwitchOtherPath;

  @override
  ConsumerState<AnnexLevelPlayScreen> createState() =>
      _AnnexLevelPlayScreenState();
}

class _AnnexLevelPlayScreenState extends ConsumerState<AnnexLevelPlayScreen> {
  final WordTtsService _tts = WordTtsService();

  late final AnnexLevelSpec _spec;
  late final List<AnnexQuizQuestion> _questions;

  late int _step; // 0: 도입, 1: 만나기, 2: 따라 하기, 3: 놀이 퀴즈, 4: 결과
  bool _leftHanded = false;
  bool _soundOn = true;

  // ② 만나기
  int _meetIndex = 0;

  // ③ 따라 하기 / 따라쓰기
  int _traceTargetIndex = 0;
  int _traceCount = 0;
  final List<List<Offset>> _strokes = [];
  List<Offset>? _activeStroke;

  // 한글 길 따라쓰기: 판정·교정 결과를 호롱이 말풍선과 표정에 반영한다.
  String? _hangulFeedback;
  AnnexHangulMood _hangulMood = AnnexHangulMood.idle;

  // ④ 놀이 퀴즈 (두 번 눌러 확정)
  int _quizIndex = 0;
  String? _previewChoice;
  int _correctCount = 0;
  bool _hadWrongOnCurrent = false;
  String? _quizHint;
  final Set<int> _missedLevels = {};

  // ⑤ 결과
  bool _resultSaved = false;
  bool _newlyUnlocked = false;

  bool get _isBoss => widget.miniBossIndex != null;

  @override
  void initState() {
    super.initState();
    _spec = AnnexPathCurriculum.levelOf(widget.path, widget.level);
    _questions = _isBoss
        ? AnnexPathCurriculum.miniBossQuestions(widget.miniBossIndex!)
        : _spec.questions;
    _step = _isBoss ? 3 : widget.initialStep.clamp(0, 4);
    _loadPrefs();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakCurrent());
    if (widget.path == AnnexPathKind.hangul &&
        widget.level > kElementaryFreeUnits) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _gateHangulPass());
    }
  }


  /// 한글 길 Lv.3부터: 그 레벨 이용권이나 전단원 이용권이 있어야 한다.
  /// 숫자 길(유아 수학)은 무료라 확인하지 않는다.
  Future<void> _gateHangulPass() async {
    if (!mounted) return;
    final ok = await ensureLearningPassUnit(
      context,
      subject: annexHangulPass,
      unitId: annexHangulLevelUnit(widget.level),
    );
    if (!mounted || ok) return;
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _leftHanded = prefs.getBool('left_handed') ?? false;
      });
    } catch (_) {}
  }

  Future<void> _speak(String text) async {
    if (!_soundOn || text.trim().isEmpty) return;
    try {
      await _tts.speakKorean(text);
    } catch (_) {}
  }

  void _speakCurrent() {
    if (!mounted) return;
    switch (_step) {
      case 0:
        unawaited(_speak(_spec.introScene));
      case 1:
        if (_spec.meetCards.isNotEmpty) {
          unawaited(_speak(_spec.meetCards[_meetIndex].speech));
        }
      case 2:
        final target = _currentTraceTarget;
        unawaited(
          _speak(
            _spec.traceUsesDrawing
                ? '$target 글자를 따라 써 보세요.'
                : '$target, 호롱이와 함께 따라 말해 보세요.',
          ),
        );
      case 3:
        if (_quizIndex < _questions.length) {
          unawaited(_speak(_questions[_quizIndex].spokenPrompt));
        }
      case 4:
        final passed = _isBoss ||
            AnnexPathProgress.passes(
              correct: _correctCount,
              total: _questions.length,
            );
        unawaited(
          _speak(
            passed
                ? '참 잘했어요! 다음 레벨로 나아갈 수 있어요.'
                : '아쉬워요! 한 번 더 해 볼까요?',
          ),
        );
    }
  }

  String get _currentTraceTarget {
    if (_spec.traceTargets.isEmpty) return _spec.nodeLabel;
    return _spec.traceTargets[_traceTargetIndex.clamp(
      0,
      _spec.traceTargets.length - 1,
    )];
  }

  Future<void> _saveResumeStep(int step) async {
    if (_isBoss || step >= 4) return;
    try {
      final progress = await AnnexPathProgress.load();
      await progress.saveResumeStep(
        path: widget.path,
        level: widget.level,
        step: step,
      );
    } catch (_) {}
  }

  void _goToStep(int nextStep) {
    final target = nextStep.clamp(0, 4);
    setState(() {
      _step = target;
      _hangulFeedback = null;
      _hangulMood = AnnexHangulMood.idle;
      _quizHint = null;
      _previewChoice = null;
    });
    unawaited(_saveResumeStep(target));
    if (target == 4) {
      unawaited(_finishAndSave());
    }
    _speakCurrent();
  }

  Future<void> _finishAndSave() async {
    if (_resultSaved) return;
    _resultSaved = true;
    try {
      final progress = await AnnexPathProgress.load();
      if (_isBoss) {
        await progress.recordBossPlayed(
          path: widget.path,
          bossIndex: widget.miniBossIndex!,
        );
        return;
      }
      final unlocked = await progress.recordLevelResult(
        path: widget.path,
        level: widget.level,
        correct: _correctCount,
        total: _questions.length,
      );
      if (mounted) {
        setState(() => _newlyUnlocked = unlocked);
      }
    } catch (_) {}
  }

  void _onChoiceTap(AnnexQuizQuestion q, String choice) {
    if (_previewChoice != choice) {
      setState(() {
        _previewChoice = choice;
        _quizHint = null;
      });
      unawaited(_speak(choice));
      return;
    }
    if (choice == q.answer) {
      if (!_hadWrongOnCurrent) {
        _correctCount++;
      }
      if (_quizIndex + 1 < _questions.length) {
        setState(() {
          _quizIndex++;
          _previewChoice = null;
          _hadWrongOnCurrent = false;
          _quizHint = null;
        });
        _speakCurrent();
      } else {
        _goToStep(4);
      }
    } else {
      setState(() {
        _hadWrongOnCurrent = true;
        _missedLevels.add(q.sourceLevel);
        _quizHint = q.hint;
        _previewChoice = null;
      });
      unawaited(_speak('힌트를 볼까요? ${q.hint}'));
    }
  }

  void _completeOneTrace() {
    setState(() {
      _strokes.clear();
      _traceCount++;
      if (_traceCount >= 3) {
        if (_traceTargetIndex + 1 < _spec.traceTargets.length) {
          _traceTargetIndex++;
          _traceCount = 0;
        } else {
          _goToStep(3);
          return;
        }
      }
    });
    _speakCurrent();
  }

  String get _headerTitle {
    if (_isBoss) return '미니 보스 ${widget.miniBossIndex}';
    final prefix = widget.path == AnnexPathKind.hangul ? '한글 길' : '숫자 길';
    return '$prefix ${widget.level}';
  }

  @override
  Widget build(BuildContext context) {
    final choiceScale = ref.watch(annexChoiceFontScaleProvider);
    return Scaffold(
      backgroundColor: AnnexTheme.paper,
      appBar: AppBar(
        backgroundColor: AnnexTheme.paper,
        foregroundColor: AnnexTheme.ink,
        iconTheme: const IconThemeData(color: AnnexTheme.ink),
        titleTextStyle: const TextStyle(
          color: AnnexTheme.ink,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        elevation: 0,
        centerTitle: true,
        leadingWidth: 146,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnnexBarIconButton(
                key: const Key('annex-level-back'),
                icon: Icons.chevron_left_rounded,
                tooltip: '길로 돌아가기',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 6),
              AnnexBarIconButton(
                key: const Key('annex-level-prev'),
                icon: Icons.arrow_left_rounded,
                tooltip: '이전 단계',
                onPressed: (!_isBoss && _step > 0)
                    ? () => _goToStep(_step - 1)
                    : null,
              ),
              const SizedBox(width: 6),
              AnnexBarIconButton(
                key: const Key('annex-level-next'),
                icon: Icons.arrow_right_rounded,
                tooltip: '다음 단계',
                onPressed: (!_isBoss && _step < 3)
                    ? () => _goToStep(_step + 1)
                    : null,
              ),
            ],
          ),
        ),
        title: Text(_headerTitle),
        actions: [
          const AnnexChoiceFontControls(),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: AnnexBarIconButton(
              key: const Key('annex-level-sound'),
              icon: _soundOn
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              tooltip: _soundOn ? '소리 끄기' : '소리 켜기',
              onPressed: () {
                setState(() => _soundOn = !_soundOn);
                if (_soundOn) _speakCurrent();
              },
            ),
          ),
          IconButton(
            tooltip: '소리 설정',
            icon: const Icon(Icons.settings_rounded, color: AnnexTheme.ink),
            onPressed: () => showElementarySoundSettings(context),
          ),
        ],
      ),
      body: AnnexNotebookBackground(
        child: SafeArea(
          left: false,
          right: false,
          bottom: false,
          child: Column(
            children: [
              _buildStepDots(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: _buildSplitContent(choiceScale),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepDots() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0)
              Container(
                width: 24,
                height: 3,
                color: i <= _step ? AnnexTheme.teal : AnnexTheme.pathLine,
              ),
            Container(
              key: Key('annex-step-dot-$i'),
              width: i == _step ? 18 : 14,
              height: i == _step ? 18 : 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _step
                    ? AnnexTheme.teal
                    : i == _step
                    ? const Color(0xFFFFEEAA)
                    : const Color(0xFFEBE6D9),
                border: Border.all(
                  color: i == _step
                      ? AnnexTheme.goldBorder
                      : i < _step
                      ? AnnexTheme.teal
                      : AnnexTheme.pathLine,
                  width: 2.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSplitContent(double choiceScale) {
    final activityPane = Expanded(
      flex: 65,
      child: _buildActivityCard(choiceScale),
    );
    final horongPane = Expanded(
      flex: 35,
      child: _buildHorongCard(),
    );

    // 필기(따라쓰기) 단계에서는 왼손잡이·오른손잡이 설정을 따른다.
    // 오른손잡이: 필기 칸 오른쪽, 호롱이 왼쪽 / 왼손잡이: 필기 칸 왼쪽, 호롱이 오른쪽.
    final swapForRightHandedTrace =
        _step == 2 && _spec.traceUsesDrawing && !_leftHanded;

    return Row(
      key: Key(
        swapForRightHandedTrace
            ? 'annex-split-horong-left'
            : 'annex-split-activity-left',
      ),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: swapForRightHandedTrace
          ? [horongPane, const SizedBox(width: 14), activityPane]
          : [activityPane, const SizedBox(width: 14), horongPane],
    );
  }

  Widget _buildActivityCard(double choiceScale) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDAD3C3), width: 2),
      ),
      padding: const EdgeInsets.all(14),
      child: switch (_step) {
        0 => _buildIntroActivity(),
        1 => _buildMeetActivity(),
        2 => _buildTraceActivity(),
        3 => _buildQuizActivity(choiceScale),
        _ => _buildResultActivity(),
      },
    );
  }

  Widget _buildIntroActivity() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF9EE),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFC2E1BF), width: 2),
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _spec.introVisual,
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: AnnexTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lv.${_spec.level} ${_spec.title}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AnnexTheme.teal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _circleActionButton(
              icon: Icons.volume_up_rounded,
              bg: const Color(0xFFF6C453),
              fg: AnnexTheme.ink,
              tooltip: '다시 듣기',
              onTap: _speakCurrent,
            ),
            _circleActionButton(
              key: const Key('annex-step-advance'),
              icon: Icons.play_arrow_rounded,
              bg: AnnexTheme.teal,
              fg: Colors.white,
              tooltip: '만나기로 가기',
              onTap: () => _goToStep(1),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMeetActivity() {
    final card = _spec.meetCards[_meetIndex.clamp(0, _spec.meetCards.length - 1)];
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF9EE),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFC2E1BF), width: 2),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      card.visualCue,
                      style: const TextStyle(fontSize: 64),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AnnexTheme.creamBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AnnexTheme.teal, width: 2),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            card.symbol,
                            style: const TextStyle(
                              fontSize: 88,
                              fontWeight: FontWeight.w900,
                              color: AnnexTheme.ink,
                            ),
                          ),
                        ),
                      ),
                      if (card.strokeHints.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < card.strokeHints.length; i++)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE25A48),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _circleActionButton(
              icon: Icons.volume_up_rounded,
              bg: const Color(0xFFF6C453),
              fg: AnnexTheme.ink,
              tooltip: '소리 듣기',
              onTap: () => _speak(card.speech),
            ),
            Text(
              '${_meetIndex + 1} / ${_spec.meetCards.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: AnnexTheme.ink,
              ),
            ),
            _circleActionButton(
              key: const Key('annex-meet-next'),
              icon: Icons.play_arrow_rounded,
              bg: AnnexTheme.teal,
              fg: Colors.white,
              tooltip: '다음',
              onTap: () {
                if (_meetIndex + 1 < _spec.meetCards.length) {
                  setState(() => _meetIndex++);
                  _speakCurrent();
                } else {
                  _goToStep(2);
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTraceActivity() {
    final target = _currentTraceTarget;
    if (!_spec.traceUsesDrawing) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '호롱이 소리를 듣고 따라 말해 보세요 (${_traceCount + 1}/3)',
            key: const Key('annex-trace-guide-outside'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AnnexTheme.teal,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AnnexTheme.creamBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AnnexTheme.goldBorder, width: 2),
              ),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    target,
                    style: const TextStyle(
                      fontSize: 54,
                      fontWeight: FontWeight.w900,
                      color: AnnexTheme.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _circleActionButton(
                icon: Icons.volume_up_rounded,
                bg: const Color(0xFFF6C453),
                fg: AnnexTheme.ink,
                tooltip: '소리 듣기',
                onTap: () => _speak(target),
              ),
              FilledButton.icon(
                key: const Key('annex-trace-done-btn'),
                onPressed: _completeOneTrace,
                icon: const Icon(Icons.check_rounded),
                label: const Text('따라 했어요'),
                style: FilledButton.styleFrom(
                  backgroundColor: AnnexTheme.teal,
                  foregroundColor: Colors.white,
                ),
              ),
              TextButton(
                onPressed: () => _goToStep(3),
                child: const Text('건너뛰기'),
              ),
            ],
          ),
        ],
      );
    }

    // 한글 길은 세 번 똑같이 쓰지 않고, 단계마다 판정하고 교정해 준다.
    if (widget.path == AnnexPathKind.hangul) {
      return AnnexHangulTracePanel(
        key: ValueKey('annex-hangul-trace-${widget.level}'),
        targets: _spec.traceTargets,
        onFinished: () => _goToStep(3),
        onSpeak: (text) => unawaited(_speak(text)),
        onFeedback: (message, mood) {
          if (!mounted) return;
          setState(() {
            _hangulFeedback = message;
            _hangulMood = mood;
          });
        },
        wordCueOf: (target) {
          for (final card in _spec.meetCards) {
            if (card.symbol == target) return card.visualCue;
          }
          return null;
        },
      );
    }

    // 따라쓰기 안내는 글씨판 위가 아니라 글씨판 바깥 위쪽에 둔다.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '점선 따라 써 보세요 (${_traceCount + 1}/3)',
                  key: const Key('annex-trace-guide-outside'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AnnexTheme.teal,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _strokes.clear()),
                child: const Text('지우기'),
              ),
              TextButton(
                onPressed: () => _goToStep(3),
                child: const Text('건너뛰기'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            key: const Key('annex-trace-pad'),
            decoration: BoxDecoration(
              color: AnnexTheme.creamBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AnnexTheme.teal, width: 2.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GestureDetector(
                onPanStart: (d) {
                  setState(() {
                    _activeStroke = [d.localPosition];
                    _strokes.add(_activeStroke!);
                  });
                },
                onPanUpdate: (d) {
                  setState(() {
                    _activeStroke?.add(d.localPosition);
                  });
                },
                onPanEnd: (_) => _activeStroke = null,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          target,
                          style: TextStyle(
                            fontSize: 132,
                            fontWeight: FontWeight.w900,
                            color: AnnexTheme.ink.withValues(alpha: 0.16),
                          ),
                        ),
                      ),
                    ),
                    CustomPaint(painter: _TraceStrokePainter(_strokes)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _circleActionButton(
              icon: Icons.volume_up_rounded,
              bg: const Color(0xFFF6C453),
              fg: AnnexTheme.ink,
              tooltip: '소리 듣기',
              onTap: () => _speak(target),
            ),
            FilledButton.icon(
              key: const Key('annex-trace-done-btn'),
              onPressed: _completeOneTrace,
              icon: const Icon(Icons.check_rounded),
              label: Text(_traceCount >= 2 ? '다 썼어요!' : '한 번 완성 (${_traceCount + 1}/3)'),
              style: FilledButton.styleFrom(
                backgroundColor: AnnexTheme.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuizActivity(double choiceScale) {
    final q = _questions[_quizIndex.clamp(0, _questions.length - 1)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _circleActionButton(
              icon: Icons.volume_up_rounded,
              bg: const Color(0xFFF6C453),
              fg: AnnexTheme.ink,
              tooltip: '문제 듣기',
              onTap: () => _speak(q.spokenPrompt),
              size: 44,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                q.prompt,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: (18 * choiceScale).clamp(16, 26),
                  fontWeight: FontWeight.w900,
                  color: AnnexTheme.ink,
                ),
              ),
            ),
            Text(
              '${_quizIndex + 1} / ${_questions.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AnnexTheme.teal,
              ),
            ),
          ],
        ),
        if (q.visualCue != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AnnexTheme.creamBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AnnexTheme.goldBorder, width: 1.5),
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                q.visualCue!,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AnnexTheme.ink,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < q.choices.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _buildChoiceTile(q, q.choices[i], i, choiceScale),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceTile(
    AnnexQuizQuestion q,
    String choice,
    int index,
    double choiceScale,
  ) {
    final selected = _previewChoice == choice;
    return Material(
      color: selected ? const Color(0xFFFFF3C4) : AnnexTheme.skyBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('annex-quiz-choice-$index'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => _onChoiceTap(q, choice),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AnnexTheme.goldBorder : AnnexTheme.skyBorder,
              width: selected ? 3.5 : 2,
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    choice,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: (26 * choiceScale).clamp(20, 40),
                      fontWeight: FontWeight.w900,
                      color: AnnexTheme.ink,
                    ),
                  ),
                ),
              ),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    '한 번 더 눌러 확인!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AnnexTheme.teal,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultActivity() {
    final total = _questions.length;
    final stars = AnnexPathProgress.starsFor(correct: _correctCount, total: total);
    final passed = _isBoss || AnnexPathProgress.passes(correct: _correctCount, total: total);
    final maxLv = AnnexPathProgress.maxLevelOf(widget.path);
    final isHangulLast = widget.path == AnnexPathKind.hangul && widget.level == maxLv && !_isBoss;

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  Icons.star_rounded,
                  size: 48,
                  color: i < stars ? AnnexTheme.goldStar : const Color(0xFFDAD5C8),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$_correctCount / $total 맞혔어요!',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: AnnexTheme.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isBoss
                ? (_missedLevels.isEmpty
                    ? '모든 문제를 척척 맞혔어요!'
                    : '틀린 레벨을 다시 놀아 볼까요?')
                : passed
                ? (_newlyUnlocked ? '다음 레벨이 열렸어요!' : '레벨을 멋지게 통과했어요!')
                : '80% 이상 맞히면 다음 레벨이 열려요. 한 번 더 해 볼까요?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AnnexTheme.teal,
            ),
          ),
          if (_isBoss && _missedLevels.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final lv in _missedLevels.toList()..sort())
                  ActionChip(
                    label: Text('Lv.$lv 다시 보기'),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => AnnexLevelPlayScreen(
                            path: widget.path,
                            level: lv,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => AnnexLevelPlayScreen(
                        path: widget.path,
                        level: widget.level,
                        miniBossIndex: widget.miniBossIndex,
                        onSwitchOtherPath: widget.onSwitchOtherPath,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('다시 하기'),
              ),
              if (!_isBoss && passed && widget.level < maxLv)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => AnnexLevelPlayScreen(
                          path: widget.path,
                          level: widget.level + 1,
                          onSwitchOtherPath: widget.onSwitchOtherPath,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text('다음 레벨 (Lv.${widget.level + 1})'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AnnexTheme.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              if (isHangulLast && passed)
                FilledButton.icon(
                  key: const Key('annex-go-elem-ko-1-1'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ElemKoLabEntryScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.menu_book_rounded),
                  label: const Text('초등 국어 1-1로 가기'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                  ),
                ),
              if (widget.onSwitchOtherPath != null)
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onSwitchOtherPath!();
                  },
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(
                    widget.path == AnnexPathKind.hangul ? '숫자 길 가기' : '한글 길 가기',
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.map_rounded),
                label: const Text('길로 돌아가기'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHorongCard() {
    String bubbleText;
    if (_step == 1 && _spec.meetCards.isNotEmpty) {
      final c = _spec.meetCards[_meetIndex.clamp(0, _spec.meetCards.length - 1)];
      bubbleText = c.equationCue ?? '${c.visualCue} = ${c.symbol}';
    } else if (_step == 2 &&
        widget.path == AnnexPathKind.hangul &&
        _hangulFeedback != null) {
      bubbleText = _hangulFeedback!;
    } else if (_step == 2) {
      bubbleText = _spec.traceUsesDrawing
          ? '$_currentTraceTarget · 차근차근!'
          : '큰 소리로 따라해요!';
    } else if (_step == 3) {
      bubbleText = _quizHint ?? '한 번 눌러 듣고,\n두 번 눌러 골라요!';
    } else if (_step == 4) {
      bubbleText = '오늘의 스티커 ⭐';
    } else {
      bubbleText = _spec.title;
    }

    return Container(
      decoration: BoxDecoration(
        color: AnnexTheme.horongPaneBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AnnexTheme.horongPaneBorder, width: 2),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AnnexTheme.teal, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              bubbleText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AnnexTheme.ink,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedScale(
                scale: _step == 2 && _hangulMood == AnnexHangulMood.happy
                    ? 1.12
                    : 1.0,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: AnnexHorongiOwl(
                  size: 112,
                  happy: _step == 4 ||
                      (_step == 2 && _hangulMood != AnnexHangulMood.idle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleActionButton({
    Key? key,
    required IconData icon,
    required Color bg,
    required Color fg,
    required String tooltip,
    required VoidCallback onTap,
    double size = 52,
  }) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: bg,
          shape: const CircleBorder(),
          child: InkWell(
            key: key,
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: fg, size: size * 0.56),
            ),
          ),
        ),
      ),
    );
  }
}

class _TraceStrokePainter extends CustomPainter {
  const _TraceStrokePainter(this.strokes);

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AnnexTheme.teal
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TraceStrokePainter oldDelegate) => true;
}