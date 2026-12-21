/// 수학 학습소 템플릿(ElemStepConceptView) 구조를 따른 제2외국어 문자 학습 레이아웃.
///
/// - 상단 불필요한 중복 탭·칩을 제거하고 하단 Step 바([이전] [Step 1 あ] ... [마무리 테스트] [다음])로 통합.
/// - 기본(오른손잡이): 왼쪽 필기/핵심 카드 · 오른쪽 호롱이 순차 말풍선 (왼손잡이면 좌우 반전).
/// - 한 글자당 그림자 따라쓰기 3회 → 그림자 없이 필기 인식 2회 → 행 마무리 순차 필기 테스트로 진행.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/speaking_practice_panel.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/stroke_tracing_canvas.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';

const _horongAsset = 'assets/images/elem_social/common/horong_avatar.webp';

/// 문자 학습 화면의 단어 예시 한 줄.
class SecondLanguageExampleItem {
  const SecondLanguageExampleItem({
    required this.word,
    required this.meaningKo,
    required this.reading,
    required this.speakText,
  });

  final String word;
  final String meaningKo;
  final String reading;
  final String speakText;
}

/// 가나·한자 공용 문자 학습 단위 항목.
class SecondLanguageCharItem {
  const SecondLanguageCharItem({
    required this.id,
    required this.char,
    required this.shortReading,
    required this.readingLine,
    required this.metaLine,
    required this.strokes,
    required this.mnemonicTitle,
    required this.mnemonicText,
    required this.speakTarget,
    required this.testPrompt,
    this.extraNote,
    this.examples = const [],
  });

  final String id;
  final String char;
  final String shortReading;
  final String readingLine;
  final String metaLine;
  final List<StrokeGuide> strokes;
  final String mnemonicTitle;
  final String mnemonicText;
  final String speakTarget;
  final String testPrompt;
  final String? extraNote;
  final List<SecondLanguageExampleItem> examples;
}

/// 수학 템플릿형 문자 순차 학습 + 행 마무리 필기 테스트 위젯.
class SecondLanguageStepTemplate extends StatefulWidget {
  const SecondLanguageStepTemplate({
    super.key,
    required this.items,
    required this.stepIndex,
    required this.onStepChanged,
    required this.leftHanded,
    required this.accentColor,
    required this.ttsClient,
    required this.recorderService,
    required this.inkRecognizer,
    required this.onSpeakNormal,
    required this.onSpeakSlow,
    this.onCharacterCompleted,
    this.onFinalTestCompleted,
    this.onCompleteUnit,
    this.shadowGoal = 3,
    this.freehandGoal = 2,
  });

  final List<SecondLanguageCharItem> items;

  /// 0 .. items.length - 1 은 각 글자 Step, items.length 는 행 마무리 테스트.
  final int stepIndex;
  final ValueChanged<int> onStepChanged;
  final bool leftHanded;
  final Color accentColor;
  final JapaneseTtsClient ttsClient;
  final PronunciationRecorderService recorderService;
  final JapaneseInkRecognizer inkRecognizer;
  final ValueChanged<String> onSpeakNormal;
  final ValueChanged<String> onSpeakSlow;
  final ValueChanged<int>? onCharacterCompleted;
  final VoidCallback? onFinalTestCompleted;
  final VoidCallback? onCompleteUnit;
  final int shadowGoal;
  final int freehandGoal;

  @override
  State<SecondLanguageStepTemplate> createState() =>
      _SecondLanguageStepTemplateState();
}

class _SecondLanguageStepTemplateState
    extends State<SecondLanguageStepTemplate> {
  final Map<int, int> _shadowCounts = {};
  final Map<int, int> _freehandCounts = {};
  final Set<int> _completedChars = {};
  final Set<int> _testPassed = {};
  int _testCursor = 0;
  bool _finalTestDone = false;
  int _canvasResetNonce = 0;
  int _portraitTab = 0;
  bool _showRecorder = false;
  String? _stepToast;

  bool get _isFinalTest => widget.stepIndex >= widget.items.length;

  int _shadowOf(int i) => _shadowCounts[i] ?? 0;
  int _freehandOf(int i) => _freehandCounts[i] ?? 0;

  bool _isCharDone(int i) => _completedChars.contains(i);

  bool _isFreehandStage(int i) =>
      _shadowOf(i) >= widget.shadowGoal && _freehandOf(i) < widget.freehandGoal;

  @override
  void didUpdateWidget(covariant SecondLanguageStepTemplate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stepIndex != widget.stepIndex) {
      _stepToast = null;
      _showRecorder = false;
      _canvasResetNonce++;
    }
  }

  void _handleGuidedCompleted(int charIdx) {
    final next = _shadowOf(charIdx) + 1;
    setState(() {
      _shadowCounts[charIdx] = next;
      _canvasResetNonce++;
      if (next < widget.shadowGoal) {
        _stepToast =
            '그림자 따라쓰기 $next / ${widget.shadowGoal} 완료! 한 번 더 따라 써 볼까요?';
      } else {
        _stepToast =
            '그림자 따라쓰기 ${widget.shadowGoal}회 완료! 이제 그림자 없이 혼자 써 봐요.';
      }
    });
  }

  void _handleFreehandRecognition(int charIdx, bool matched) {
    if (!matched) {
      setState(() {
        _stepToast = '아쉬워요! 지우고 모양을 떠올리며 한 번 더 써 볼까요?';
      });
      return;
    }
    final next = _freehandOf(charIdx) + 1;
    final justCompleted = next >= widget.freehandGoal;
    setState(() {
      _freehandCounts[charIdx] = next;
      _canvasResetNonce++;
      if (justCompleted) {
        _completedChars.add(charIdx);
        _stepToast =
            '「${widget.items[charIdx].char}」 학습 완료! 다음 Step으로 넘어가 보세요.';
      } else {
        _stepToast =
            '그림자 없이 쓰기 $next / ${widget.freehandGoal} 성공! 한 번 더 써서 완전히 익혀요.';
      }
    });
    if (justCompleted) {
      widget.onCharacterCompleted?.call(charIdx);
    }
  }

  void _handleFinalTestRecognition(bool matched) {
    if (_finalTestDone || widget.items.isEmpty) return;
    final currentIdx = _testCursor.clamp(0, widget.items.length - 1);
    if (!matched) {
      setState(() {
        _stepToast =
            '「${widget.items[currentIdx].shortReading}」 소리에 맞는 글자를 다시 떠올려 써 보세요.';
      });
      return;
    }
    setState(() {
      _testPassed.add(currentIdx);
      _canvasResetNonce++;
      if (_testPassed.length >= widget.items.length) {
        _finalTestDone = true;
        _stepToast =
            '행 마무리 테스트 통과! (${widget.items.length} / ${widget.items.length})';
      } else {
        var nextIdx = (currentIdx + 1) % widget.items.length;
        while (_testPassed.contains(nextIdx)) {
          nextIdx = (nextIdx + 1) % widget.items.length;
        }
        _testCursor = nextIdx;
        _stepToast =
            '정답! 「${widget.items[currentIdx].char}」 통과 · 다음 글자를 써 보세요.';
      }
    });
    if (_finalTestDone) {
      widget.onFinalTestCompleted?.call();
    }
  }

  void _restartFinalTest() {
    setState(() {
      _testPassed.clear();
      _testCursor = 0;
      _finalTestDone = false;
      _stepToast = null;
      _canvasResetNonce++;
    });
  }

  void _goPrevious() {
    if (widget.stepIndex > 0) {
      widget.onStepChanged(widget.stepIndex - 1);
    }
  }

  void _goNext() {
    if (widget.stepIndex < widget.items.length) {
      widget.onStepChanged(widget.stepIndex + 1);
    } else if (_finalTestDone) {
      widget.onCompleteUnit?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 680) {
                return _buildPortraitBody();
              }
              return _buildLandscapeBody();
            },
          ),
        ),
        _buildBottomStepBar(),
      ],
    );
  }

  Widget _buildLandscapeBody() {
    final tracingCard = KeyedSubtree(
      key: const ValueKey('second-lang-tracing-panel'),
      child: _buildTracingCard(),
    );
    final explainCard = KeyedSubtree(
      key: const ValueKey('second-lang-explain-panel'),
      child: _buildExplainCard(),
    );

    final children = widget.leftHanded
        ? <Widget>[
            Expanded(flex: 45, child: explainCard),
            const SizedBox(width: 12),
            Expanded(flex: 55, child: tracingCard),
          ]
        : <Widget>[
            Expanded(flex: 55, child: tracingCard),
            const SizedBox(width: 12),
            Expanded(flex: 45, child: explainCard),
          ];

    return Padding(
      key: ValueKey(
        widget.leftHanded
            ? 'second-lang-layout-left-handed'
            : 'second-lang-layout-right-handed',
      ),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildPortraitBody() {
    return Padding(
      key: const ValueKey('second-lang-layout-portrait'),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _PortraitTabButton(
                  label: _isFinalTest ? '필기 테스트' : '필기 연습',
                  selected: _portraitTab == 0,
                  onTap: () => setState(() => _portraitTab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PortraitTabButton(
                  label: '호롱이 설명 · 단어',
                  selected: _portraitTab == 1,
                  onTap: () => setState(() => _portraitTab = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _portraitTab == 0
                ? KeyedSubtree(
                    key: const ValueKey('second-lang-tracing-panel'),
                    child: _buildTracingCard(),
                  )
                : KeyedSubtree(
                    key: const ValueKey('second-lang-explain-panel'),
                    child: _buildExplainCard(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTracingCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paperCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SecondLanguageChrome.line, width: 1.3),
      ),
      child: _isFinalTest ? _buildFinalTestLeft() : _buildCharPracticeLeft(),
    );
  }

  Widget _buildCharPracticeLeft() {
    final idx = widget.stepIndex.clamp(0, widget.items.length - 1);
    final item = widget.items[idx];
    final shadow = _shadowOf(idx);
    final freehand = _freehandOf(idx);
    final freehandStage = _isFreehandStage(idx);
    final done = _isCharDone(idx);

    final bannerText = done
        ? '${item.char} (${item.shortReading}) · 글자 학습 완료!'
        : freehandStage
        ? '「${item.shortReading}」 · 그림자 없이 필기 인식 (${freehand + 1} / ${widget.freehandGoal})'
        : '${item.char} (${item.shortReading}) · 그림자 따라쓰기 (${shadow + 1} / ${widget.shadowGoal})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneBanner(
          text: bannerText,
          color: done ? SecondLanguageChrome.doneInk : SecondLanguageChrome.seal,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: SecondLanguageChrome.paperDeep,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SecondLanguageChrome.line),
              ),
              child: Text(
                freehandStage
                    ? '?  ·  ${item.readingLine}'
                    : '${item.char}  ·  ${item.readingLine}',
                key: const ValueKey('second-lang-core-strip'),
                style: const TextStyle(
                  color: SecondLanguageChrome.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.metaLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SecondLanguageChrome.inkSoft,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _MiniAudioButton(
              tooltip: '발음 듣기',
              label: '듣기',
              onTap: () => widget.onSpeakNormal(item.speakTarget),
            ),
            const SizedBox(width: 4),
            _MiniAudioButton(
              tooltip: '느리게 듣기',
              label: '느리게',
              onTap: () => widget.onSpeakSlow(item.speakTarget),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StrokeTracingCanvas(
            character: item.char,
            strokes: item.strokes,
            accentColor: widget.accentColor,
            inkRecognizer: widget.inkRecognizer,
            expand: true,
            compactControls: true,
            mode: freehandStage
                ? StrokePracticeMode.freehandRecognition
                : StrokePracticeMode.guidedShadow,
            allowHintPeek: freehandStage,
            resetNonce: _canvasResetNonce,
            recognitionButtonLabel: freehandStage ? '필기 인식 확인' : '필기 인식',
            onStrokeGoalReached: freehandStage
                ? null
                : () => _handleGuidedCompleted(idx),
            onRecognitionResult: freehandStage
                ? (matched, _) => _handleFreehandRecognition(idx, matched)
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildFinalTestLeft() {
    if (_finalTestDone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PaneBanner(
            text:
                '행 마무리 필기 테스트 통과! (${widget.items.length} / ${widget.items.length})',
            color: SecondLanguageChrome.doneInk,
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 54,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '암기한 글자를 모두 직접 써냈어요!',
                    key: ValueKey('second-lang-final-test-passed'),
                    style: TextStyle(
                      color: SecondLanguageChrome.ink,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final item in widget.items)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: SecondLanguageChrome.doneBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: SecondLanguageChrome.doneInk.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Text(
                            '${item.char} (${item.shortReading})',
                            style: const TextStyle(
                              color: SecondLanguageChrome.doneInk,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    children: [
                      OutlinedButton.icon(
                        style: SecondLanguageChrome.outlinedButtonStyle(),
                        onPressed: _restartFinalTest,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('다시 테스트'),
                      ),
                      if (widget.onCompleteUnit != null)
                        FilledButton.icon(
                          key: const ValueKey('second-lang-final-complete-btn'),
                          style: SecondLanguageChrome.filledButtonStyle(
                            background: SecondLanguageChrome.doneInk,
                          ),
                          onPressed: widget.onCompleteUnit,
                          icon: const Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                          ),
                          label: const Text('단원 학습 완료'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final idx = _testCursor.clamp(0, widget.items.length - 1);
    final target = widget.items[idx];
    final currentNum = _testPassed.length + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneBanner(
          text:
              '행 마무리 필기 테스트 · 문제 $currentNum / ${widget.items.length}',
          color: SecondLanguageChrome.seal,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: SecondLanguageChrome.teacherBubble,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFE0B000).withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  '출제: ${target.testPrompt}',
                  key: const ValueKey('second-lang-final-test-prompt'),
                  style: const TextStyle(
                    color: SecondLanguageChrome.teacherInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _MiniAudioButton(
              tooltip: '문제 발음 듣기',
              label: '발음 듣기',
              onTap: () => widget.onSpeakNormal(target.speakTarget),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StrokeTracingCanvas(
            character: target.char,
            strokes: target.strokes,
            accentColor: widget.accentColor,
            inkRecognizer: widget.inkRecognizer,
            expand: true,
            compactControls: true,
            mode: StrokePracticeMode.freehandRecognition,
            allowHintPeek: false,
            resetNonce: _canvasResetNonce,
            recognitionButtonLabel: '정답 확인',
            onListen: () => widget.onSpeakNormal(target.speakTarget),
            onRecognitionResult: (matched, _) =>
                _handleFinalTestRecognition(matched),
          ),
        ),
      ],
    );
  }

  Widget _buildExplainCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paperCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SecondLanguageChrome.line, width: 1.3),
      ),
      child: SingleChildScrollView(
        child: _isFinalTest ? _buildFinalTestRight() : _buildCharPracticeRight(),
      ),
    );
  }

  Widget _buildCharPracticeRight() {
    final idx = widget.stepIndex.clamp(0, widget.items.length - 1);
    final item = widget.items[idx];
    final shadow = _shadowOf(idx);
    final freehand = _freehandOf(idx);
    final freehandStage = _isFreehandStage(idx);
    final done = _isCharDone(idx);

    final stageMessage = done
        ? '「${item.char}」를 완벽하게 익혔어요! 아래 단어 발음을 들어 보고, 하단의 다음 Step으로 넘어가 볼까요?'
        : freehandStage
        ? '그림자 따라쓰기 ${widget.shadowGoal}회를 마쳤어요! 이제 그림자 없이 직접 써서 필기 인식으로 ${widget.freehandGoal}번 확인해 볼게요. (현재 $freehand / ${widget.freehandGoal}회)'
        : '먼저 왼쪽 칸의 그림자 위를 번호 순서대로 ${widget.shadowGoal}번 따라 써 볼까요? (현재 $shadow / ${widget.shadowGoal}회)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HorongSpeechBubble(
          title: item.mnemonicTitle,
          accentColor: widget.accentColor,
          child: Text(
            item.mnemonicText,
            style: const TextStyle(
              color: SecondLanguageChrome.teacherInk,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.48,
            ),
          ),
        ),
        const SizedBox(height: 10),
        HorongSpeechBubble(
          title: '호롱 · 지금 할 일',
          accentColor: widget.accentColor,
          showAvatar: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _stepToast ?? stageMessage,
                key: const ValueKey('second-lang-stage-guide'),
                style: const TextStyle(
                  color: SecondLanguageChrome.teacherInk,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _ProgressPill(
                    label:
                        '1단계 그림자 ${shadow.clamp(0, widget.shadowGoal)}/${widget.shadowGoal}',
                    done: shadow >= widget.shadowGoal,
                    active: !freehandStage && !done,
                  ),
                  _ProgressPill(
                    label:
                        '2단계 혼자쓰기 ${freehand.clamp(0, widget.freehandGoal)}/${widget.freehandGoal}',
                    done: freehand >= widget.freehandGoal,
                    active: freehandStage,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (item.extraNote != null && item.extraNote!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: SecondLanguageChrome.paper,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: SecondLanguageChrome.line),
            ),
            child: Text(
              item.extraNote!,
              style: const TextStyle(
                color: SecondLanguageChrome.ink,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
        ],
        if (item.examples.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            decoration: BoxDecoration(
              color: SecondLanguageChrome.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SecondLanguageChrome.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '대표 단어 · 발음 듣기',
                  style: TextStyle(
                    color: SecondLanguageChrome.inkSoft,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                for (final ex in item.examples.take(2))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${ex.word}  —  ${ex.meaningKo}',
                                style: const TextStyle(
                                  color: SecondLanguageChrome.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                ex.reading,
                                style: const TextStyle(
                                  color: SecondLanguageChrome.inkSoft,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: '단어 듣기',
                          visualDensity: VisualDensity.compact,
                          color: SecondLanguageChrome.seal,
                          onPressed: () => widget.onSpeakNormal(ex.speakText),
                          icon: const Icon(Icons.volume_up_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: SecondLanguageChrome.textButtonStyle(
              color: SecondLanguageChrome.seal,
            ),
            onPressed: () => setState(() => _showRecorder = !_showRecorder),
            icon: Icon(
              _showRecorder
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.mic_none_rounded,
              size: 18,
            ),
            label: Text(_showRecorder ? '따라 말하기 접기' : '따라 말하기 · 녹음'),
          ),
        ),
        if (_showRecorder) ...[
          const SizedBox(height: 4),
          SpeakingPracticePanel(
            clipId: item.id,
            targetJapanese: item.speakTarget,
            pronunciationGuide: item.readingLine,
            ttsClient: widget.ttsClient,
            recorderService: widget.recorderService,
            accentColor: widget.accentColor,
          ),
        ],
      ],
    );
  }

  Widget _buildFinalTestRight() {
    final idx = _testCursor.clamp(0, widget.items.length - 1);
    final target = widget.items[idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HorongSpeechBubble(
          title: '호롱 · 행 마무리 필기 테스트',
          accentColor: widget.accentColor,
          child: Text(
            _finalTestDone
                ? '멋져요! 이 행의 ${widget.items.length}글자를 모두 기억해서 직접 써냈어요. 이제 단원 학습 완료를 눌러 기록해 봐요!'
                : (_stepToast ??
                      '이번 행에서 배운 ${widget.items.length}글자를 순서대로 테스트해요. 「${target.shortReading}」 소리를 듣고 빈 칸에 직접 쓴 뒤 「정답 확인」을 눌러 주세요!'),
            style: const TextStyle(
              color: SecondLanguageChrome.teacherInk,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.48,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SecondLanguageChrome.paper,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SecondLanguageChrome.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '테스트 진행 현황 (${_testPassed.length} / ${widget.items.length})',
                style: const TextStyle(
                  color: SecondLanguageChrome.inkSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < widget.items.length; i++)
                    _TestItemBadge(
                      index: i + 1,
                      label: _testPassed.contains(i)
                          ? '${widget.items[i].char} (${widget.items[i].shortReading})'
                          : '? (${widget.items[i].shortReading})',
                      passed: _testPassed.contains(i),
                      current: !_finalTestDone && i == idx,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 수학 템플릿 하단 Step 바: [이전] [Step 1 あ] [Step 2 い] ... [마무리 테스트] [다음].
  Widget _buildBottomStepBar() {
    final canPrev = widget.stepIndex > 0;
    final canNext = widget.stepIndex < widget.items.length || _finalTestDone;
    final nextLabel = _isFinalTest ? '완료' : '다음';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      color: SecondLanguageChrome.paper,
      child: Row(
        children: [
          OutlinedButton(
            key: const ValueKey('second-lang-prev-item'),
            style: SecondLanguageChrome.outlinedButtonStyle(
              foreground: SecondLanguageChrome.seal,
            ).copyWith(
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: canPrev ? _goPrevious : null,
            child: const Text('이전', style: TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < widget.items.length; i++) ...[
                    _BottomStepChip(
                      key: ValueKey('second-lang-step-chip-$i'),
                      label: 'Step ${i + 1} ${widget.items[i].char}',
                      selected: widget.stepIndex == i,
                      completed: _isCharDone(i),
                      onTap: () => widget.onStepChanged(i),
                    ),
                    const SizedBox(width: 6),
                  ],
                  _BottomStepChip(
                    key: const ValueKey('second-lang-step-chip-test'),
                    label: '마무리 테스트',
                    selected: _isFinalTest,
                    completed: _finalTestDone,
                    onTap: () => widget.onStepChanged(widget.items.length),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const ValueKey('second-lang-next-item'),
            style: SecondLanguageChrome.filledButtonStyle(
              background: SecondLanguageChrome.seal,
            ).copyWith(
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              minimumSize: const WidgetStatePropertyAll(Size(84, 40)),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: canNext ? _goNext : null,
            child: Text(nextLabel, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class _PaneBanner extends StatelessWidget {
  const _PaneBanner({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _BottomStepChip extends StatelessWidget {
  const _BottomStepChip({
    super.key,
    required this.label,
    required this.selected,
    required this.completed,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? SecondLanguageChrome.seal
        : completed
        ? SecondLanguageChrome.doneBg
        : SecondLanguageChrome.paperDeep;
    final fg = selected
        ? Colors.white
        : completed
        ? SecondLanguageChrome.doneInk
        : SecondLanguageChrome.ink;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? SecondLanguageChrome.seal
                  : completed
                  ? SecondLanguageChrome.doneInk.withValues(alpha: 0.45)
                  : SecondLanguageChrome.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (completed) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: selected ? Colors.white : SecondLanguageChrome.doneInk,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAudioButton extends StatelessWidget {
  const _MiniAudioButton({
    required this.tooltip,
    required this.label,
    required this.onTap,
  });

  final String tooltip;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: OutlinedButton.icon(
        style: SecondLanguageChrome.outlinedButtonStyle(
          foreground: SecondLanguageChrome.ink,
        ).copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          ),
          minimumSize: const WidgetStatePropertyAll(Size(0, 30)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onTap,
        icon: const Icon(Icons.volume_up_rounded, size: 15),
        label: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({
    required this.label,
    required this.done,
    required this.active,
  });

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final bg = done
        ? SecondLanguageChrome.doneBg
        : active
        ? SecondLanguageChrome.seal
        : SecondLanguageChrome.paperCard;
    final fg = done
        ? SecondLanguageChrome.doneInk
        : active
        ? Colors.white
        : SecondLanguageChrome.inkSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: done
              ? SecondLanguageChrome.doneInk.withValues(alpha: 0.4)
              : active
              ? SecondLanguageChrome.seal
              : SecondLanguageChrome.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            const Icon(
              Icons.check_rounded,
              size: 13,
              color: SecondLanguageChrome.doneInk,
            ),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TestItemBadge extends StatelessWidget {
  const _TestItemBadge({
    required this.index,
    required this.label,
    required this.passed,
    required this.current,
  });

  final int index;
  final String label;
  final bool passed;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final bg = passed
        ? SecondLanguageChrome.doneBg
        : current
        ? SecondLanguageChrome.seal
        : SecondLanguageChrome.paperCard;
    final fg = passed
        ? SecondLanguageChrome.doneInk
        : current
        ? Colors.white
        : SecondLanguageChrome.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: passed
              ? SecondLanguageChrome.doneInk.withValues(alpha: 0.5)
              : current
              ? SecondLanguageChrome.seal
              : SecondLanguageChrome.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$index. $label',
            style: TextStyle(
              color: fg,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (passed) ...[
            const SizedBox(width: 4),
            const Icon(
              Icons.check_circle_rounded,
              size: 15,
              color: SecondLanguageChrome.doneInk,
            ),
          ],
        ],
      ),
    );
  }
}

class _PortraitTabButton extends StatelessWidget {
  const _PortraitTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: selected
          ? SecondLanguageChrome.filledButtonStyle()
          : SecondLanguageChrome.tonalButtonStyle(),
      onPressed: onTap,
      child: Text(label, style: const TextStyle(fontSize: 13.5)),
    );
  }
}

/// 수학 템플릿과 동일한 따뜻한 노란색 호롱이 원형 아바타 + 말풍선.
class HorongSpeechBubble extends StatelessWidget {
  const HorongSpeechBubble({
    super.key,
    required this.title,
    required this.accentColor,
    required this.child,
    this.showAvatar = true,
  });

  final String title;
  final Color accentColor;
  final Widget child;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAvatar) ...[
          ClipOval(
            child: Image.asset(
              _horongAsset,
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 44,
                height: 44,
                color: SecondLanguageChrome.paperDeep,
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 24,
                  color: SecondLanguageChrome.teacherName,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ] else
          const SizedBox(width: 54),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: BoxDecoration(
              color: SecondLanguageChrome.teacherBubble,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFE6C87A),
                width: 1.1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: SecondLanguageChrome.teacherName,
                  ),
                ),
                const SizedBox(height: 5),
                DefaultTextStyle.merge(
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.48,
                    color: SecondLanguageChrome.teacherInk,
                  ),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
