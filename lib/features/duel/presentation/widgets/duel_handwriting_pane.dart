import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';

/// 필기 대결의 오른쪽 답 칸.
///
/// 3·4학년 쓰기와 같은 ML Kit 필기 인식(한국어 `ko`, 영어 `en-US`)을 쓰고,
/// 인식한 글자와 다른 후보를 보여 준 뒤 학생이 고치고 나서 제출하게 한다.
/// 필기를 못 쓰는 기기이거나 학생이 자판을 고르면 입력칸으로 쓴다.
/// 문항이 바뀌면 [key]를 바꿔 새로 만든다.
class DuelHandwritingPane extends StatefulWidget {
  const DuelHandwritingPane({
    super.key,
    required this.korean,
    required this.enabled,
    required this.onSubmit,
    this.inkAvailable,
  });

  /// true면 한국어 필기 모델, false면 영어(알파벳) 모델.
  final bool korean;

  /// 답을 확인했거나 제출 중이면 false.
  final bool enabled;
  final ValueChanged<String> onSubmit;

  /// 테스트용. null이면 기기 지원 여부([digitalInkSupported])를 따른다.
  final bool? inkAvailable;

  /// 이 높이보다 낮으면 후보 줄을 숨기고 필기판을 넓힌다.
  static const double candidateRowMinHeight = 200;

  /// 칸 안쪽 너비가 이보다 좁으면(세로 폰) 단추를 아이콘만 남긴다.
  static const double compactBelowWidth = 250;

  @override
  State<DuelHandwritingPane> createState() => _DuelHandwritingPaneState();
}

class _DuelHandwritingPaneState extends State<DuelHandwritingPane> {
  final _inkKey = GlobalKey<AnswerInkPadState>();
  final _controller = TextEditingController();
  List<String> _candidates = const [];
  late bool _useKeyboard = !_inkAvailable;
  bool _compact = false;

  bool get _inkAvailable => widget.inkAvailable ?? digitalInkSupported;

  InkRecognitionMode get _mode =>
      widget.korean ? InkRecognitionMode.korean : InkRecognitionMode.letters;

  @override
  void initState() {
    super.initState();
    if (_inkAvailable && digitalInkSupported) {
      unawaited(
        widget.korean
            ? DigitalInkService.instance.ensureKoreanReady()
            : DigitalInkService.instance.ensureReady(),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setText(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {});
  }

  void _clearInk() {
    _inkKey.currentState?.clear();
    setState(() {
      _candidates = const [];
      _controller.clear();
    });
  }

  void _submit() {
    if (!widget.enabled) return;
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    FocusScope.of(context).unfocus();
    widget.onSubmit(value);
  }

  void _toggleKeyboard() {
    setState(() {
      _useKeyboard = !_useKeyboard;
      _candidates = const [];
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _compact = c.maxWidth < DuelHandwritingPane.compactBelowWidth;
        if (_useKeyboard) return _keyboardBody(c);
        final showCandidates =
            c.maxHeight >= DuelHandwritingPane.candidateRowMinHeight;
        return Column(
          key: const Key('duel-hw-ink-mode'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _topRow(ink: true),
            const SizedBox(height: 4),
            Expanded(
              child: AnswerInkPad(
                key: _inkKey,
                enabled: widget.enabled,
                expand: true,
                hideHeaderBar: true,
                recognitionMode: _mode,
                strokeColor: DuelTheme.ink,
                onRecognized: (_) {},
                onRecognizedCandidates: (list) {
                  if (!mounted || !widget.enabled) return;
                  _candidates = list;
                  _setText(list.isEmpty ? '' : list.first);
                },
                onInkChanged: () {
                  if (mounted) setState(() {});
                },
              ),
            ),
            if (showCandidates) ...[
              const SizedBox(height: 4),
              SizedBox(height: 34, child: _candidateRow()),
            ],
            const SizedBox(height: 6),
            _answerRow(hint: '인식한 글자를 확인해요'),
          ],
        );
      },
    );
  }

  Widget _keyboardBody(BoxConstraints c) {
    return SingleChildScrollView(
      key: const Key('duel-hw-keyboard-mode'),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: c.maxHeight),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _topRow(ink: false),
            if (!_inkAvailable)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  '이 기기에서는 필기 인식을 쓸 수 없어 자판으로 써요.',
                  key: Key('duel-hw-keyboard-note'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
            const SizedBox(height: 8),
            _answerRow(hint: widget.korean ? '낱말을 써요' : '영어 단어를 써요'),
          ],
        ),
      ),
    );
  }

  Widget _topRow({required bool ink}) {
    final recognizing = _inkKey.currentState?.recognizing ?? false;
    final hasInk = _inkKey.currentState?.hasInk ?? false;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Icon(
            ink ? Icons.draw_outlined : Icons.keyboard_outlined,
            size: 16,
            color: DuelTheme.gold,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              _compact ? '' : (ink ? '필기 입력' : '자판 입력'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DuelTheme.ink,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          if (ink) ...[
            _smallButton(
              key: const Key('duel-hw-recognize'),
              icon: recognizing ? Icons.hourglass_top : Icons.spellcheck,
              label: '인식',
              onPressed: widget.enabled && hasInk && !recognizing
                  ? () async {
                      await _inkKey.currentState?.recognizeNow();
                      if (mounted) setState(() {});
                    }
                  : null,
            ),
            _smallButton(
              key: const Key('duel-hw-clear'),
              icon: Icons.backspace_outlined,
              label: '지우기',
              onPressed: widget.enabled ? _clearInk : null,
            ),
          ],
          if (_inkAvailable)
            _smallButton(
              key: const Key('duel-hw-toggle'),
              icon: _useKeyboard ? Icons.draw_outlined : Icons.keyboard_outlined,
              label: _useKeyboard ? '필기' : '자판',
              onPressed: widget.enabled ? _toggleKeyboard : null,
            ),
        ],
      ),
    );
  }

  Widget _smallButton({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
  }) {
    if (_compact) {
      return IconButton(
        key: key,
        onPressed: onPressed,
        tooltip: label,
        icon: Icon(icon, size: 18),
        color: DuelTheme.gold,
        disabledColor: Colors.white30,
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 34, height: 30),
      );
    }
    return TextButton.icon(
      key: key,
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: TextButton.styleFrom(
        foregroundColor: DuelTheme.gold,
        disabledForegroundColor: Colors.white30,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 30),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _candidateRow() {
    if (_candidates.length < 2) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '다른 후보가 있으면 여기에 나와요',
          key: Key('duel-hw-candidates-empty'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white38, fontSize: 12),
        ),
      );
    }
    return ListView.separated(
      key: const Key('duel-hw-candidates'),
      scrollDirection: Axis.horizontal,
      itemCount: _candidates.length,
      separatorBuilder: (_, _) => const SizedBox(width: 6),
      itemBuilder: (context, i) {
        final text = _candidates[i];
        final picked = _controller.text == text;
        return ChoiceChip(
          key: Key('duel-hw-candidate-$i'),
          label: Text(text),
          selected: picked,
          onSelected: widget.enabled ? (_) => _setText(text) : null,
          selectedColor: DuelTheme.gold,
          backgroundColor: DuelTheme.slotEmpty,
          labelStyle: TextStyle(
            color: picked ? DuelTheme.bg : DuelTheme.ink,
            fontWeight: FontWeight.w800,
          ),
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
      },
    );
  }

  Widget _answerRow({required String hint}) {
    final canSubmit = widget.enabled && _controller.text.trim().isNotEmpty;
    return SizedBox(
      height: 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TextField(
              key: const Key('duel-hw-field'),
              controller: _controller,
              enabled: widget.enabled,
              textAlignVertical: TextAlignVertical.center,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              style: const TextStyle(
                color: DuelTheme.ink,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                filled: true,
                fillColor: DuelTheme.slotEmpty,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: DuelTheme.gold.withValues(alpha: 0.4),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: DuelTheme.gold.withValues(alpha: 0.4),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: DuelTheme.gold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const Key('duel-hw-submit'),
            onPressed: canSubmit ? _submit : null,
            style: FilledButton.styleFrom(
              backgroundColor: DuelTheme.crimson,
              foregroundColor: Colors.white,
              disabledBackgroundColor: DuelTheme.slotEmpty,
              disabledForegroundColor: Colors.white38,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: DuelTheme.gold, width: 1),
              ),
            ),
            child: const Text(
              '제출',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

/// 필기 대결 칸 크기. 역사 대결(발문 2 : 보기 3)처럼 왼쪽 발문 2 : 오른쪽
/// 필기 칸 3으로 나눈다. 세로 폰에서도 위아래로 쌓지 않고 항상 좌우로 두며,
/// 좁은 화면에서는 필기 칸 최소 너비를 지키고 발문은 스크롤로 읽는다.
abstract final class DuelHandwritingLayout {
  /// 오른쪽 필기 칸 비율(발문 2 : 필기 3).
  static const double padFraction = 0.6;

  /// 필기 칸(테두리 포함) 너비 범위. 아주 좁은 세로 폰에서도 [minPadWidth]는 지킨다.
  static const double minPadWidth = 200;
  static const double maxPadWidth = 760;

  /// 왼쪽 발문이 적어도 가질 너비(좁은 세로 폰).
  static const double minQuestionWidth = 110;

  /// 필기 칸 높이 상한. 태블릿에서 너무 커지지 않게 한다.
  static const double maxPaneHeight = 420;

  /// 좁은 필기 칸도 쓸 만하게 확보하는 높이(칸 너비가 이보다 작을 때).
  static const double narrowPaneHeight = 340;

  /// 오른쪽 필기 칸 너비(가로·세로 모두 좌우 배치).
  static double sideWidth(double width, double gap) {
    final inner = math.max(0.0, width - gap);
    final want = (inner * padFraction).clamp(minPadWidth, maxPadWidth);
    final room = inner - minQuestionWidth;
    return math.max(0.0, math.min(want, room));
  }

  /// 필기 칸 높이. 넓은 칸은 가로로 긴 모양(높이 ≤ 너비), 좁은 칸(세로 폰)은
  /// [narrowPaneHeight]까지 키워 필기판이 납작해지지 않게 한다.
  static double sideHeight(double height, double width) => math.min(
    math.min(height, maxPaneHeight),
    math.max(width, narrowPaneHeight),
  );
}

/// 필기 대결 본문 배치: 어느 방향이든 왼쪽 발문·오른쪽 필기 칸(2:3).
/// 필기 칸 크기는 [DuelHandwritingLayout]을 따른다.
class DuelHandwritingArena extends StatelessWidget {
  const DuelHandwritingArena({
    super.key,
    required this.question,
    required this.pad,
    required this.gap,
  });

  final Widget question;
  final Widget pad;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final sideW = DuelHandwritingLayout.sideWidth(c.maxWidth, gap);
        return Row(
          key: const Key('duel-hw-arena-side'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: KeyedSubtree(
                key: const Key('duel-hw-question-box'),
                child: question,
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: sideW,
              child: Center(
                child: SizedBox(
                  key: const Key('duel-hw-pad-box'),
                  height: DuelHandwritingLayout.sideHeight(c.maxHeight, sideW),
                  child: pad,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
