import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/presentation/word_speech_input.dart';

import 'elementary_reading_speaking.dart';

enum _ChoiceStyle {
  pictureKorean,
  pictureBilingual,
  pictureEnglish,
  picture,
  english,
}

enum _Stationery {
  pinkEraser('분홍 지우개', 'a pink eraser', 'pink_eraser', Color(0xffad416c)),
  blueEraser('파란 지우개', 'a blue eraser', 'blue_eraser', Color(0xff2664ad)),
  bluePencil('파란 연필', 'a blue pencil', 'blue_pencil', Color(0xff2664ad));

  const _Stationery(this.korean, this.english, this.file, this.color);
  final String korean, english, file;
  final Color color;
}

typedef _Round = ({
  _ChoiceStyle style,
  List<_Stationery> choices,
  _Stationery answer,
  String? transferPrompt,
  String? helper,
});

const _rounds = <_Round>[
  (
    style: _ChoiceStyle.pictureKorean,
    choices: [
      _Stationery.pinkEraser,
      _Stationery.blueEraser,
      _Stationery.bluePencil,
    ],
    answer: _Stationery.blueEraser,
    transferPrompt: null,
    helper: '그림 아래의 우리말을 단서로 써 봐요.',
  ),
  (
    style: _ChoiceStyle.pictureBilingual,
    choices: [
      _Stationery.blueEraser,
      _Stationery.bluePencil,
      _Stationery.pinkEraser,
    ],
    answer: _Stationery.blueEraser,
    transferPrompt: null,
    helper: '우리말과 영어를 그림에 붙여서 읽어요.',
  ),
  (
    style: _ChoiceStyle.pictureEnglish,
    choices: [
      _Stationery.bluePencil,
      _Stationery.pinkEraser,
      _Stationery.blueEraser,
    ],
    answer: _Stationery.blueEraser,
    transferPrompt: null,
    helper: '이번엔 우리말 없이 그림과 영어를 보고 골라요.',
  ),
  (
    style: _ChoiceStyle.picture,
    choices: [
      _Stationery.blueEraser,
      _Stationery.pinkEraser,
      _Stationery.bluePencil,
    ],
    answer: _Stationery.pinkEraser,
    transferPrompt: 'A pink eraser, please.',
    helper: '새 손님의 부탁이에요. 맞는 그림만 골라요.',
  ),
  (
    style: _ChoiceStyle.english,
    choices: [
      _Stationery.bluePencil,
      _Stationery.blueEraser,
      _Stationery.pinkEraser,
    ],
    answer: _Stationery.bluePencil,
    transferPrompt: 'I need a blue pencil.',
    helper: '다른 손님의 부탁이에요. 맞는 영어 보기만 골라요.',
  ),
];

class EnglishStationeryChoiceLadder extends StatefulWidget {
  const EnglishStationeryChoiceLadder({
    super.key,
    required this.dialogueQuestion,
    required this.dialogueFeedback,
    required this.onFinished,
    required this.onRestart,
    required this.correctSound,
    required this.speak,
    required this.readingActive,
    required this.onMicOpen,
    this.speakingPrompt,
    this.speakingAnswers = const [],
    this.speechInput,
  });

  final String dialogueQuestion, dialogueFeedback;
  final String? speakingPrompt;
  final List<String> speakingAnswers;
  final VoidCallback onFinished, onRestart, onMicOpen;
  final Future<void> Function() correctSound;
  final Future<void> Function(String) speak;
  final bool readingActive;
  final WordSpeechInput? speechInput;

  @override
  State<EnglishStationeryChoiceLadder> createState() =>
      _EnglishStationeryChoiceLadderState();
}

class _EnglishStationeryChoiceLadderState
    extends State<EnglishStationeryChoiceLadder> {
  int _index = 0;
  bool _correct = false, _retry = false, _mic = false;

  _Round get _round => _rounds[_index];
  bool get _last => _index == _rounds.length - 1;

  @override
  void didUpdateWidget(covariant EnglishStationeryChoiceLadder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.readingActive) _mic = false;
  }

  Future<void> _audio(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Sound is optional and cannot block advancement.
    }
  }

  void _choose(_Stationery value) {
    if (_correct) return;
    final matched = value == _round.answer;
    setState(() {
      _correct = matched;
      _retry = !matched;
      _mic = false;
    });
    if (matched) {
      unawaited(_audio(widget.correctSound));
      if (_last) widget.onFinished();
    }
  }

  void _jump(int index) {
    setState(() {
      _index = index;
      _correct = false;
      _retry = false;
      _mic = false;
    });
  }

  static String _title(_ChoiceStyle style) => switch (style) {
    _ChoiceStyle.pictureKorean => '그림 + 한글',
    _ChoiceStyle.pictureBilingual => '그림 + 한글·영어',
    _ChoiceStyle.pictureEnglish => '그림 + 영어',
    _ChoiceStyle.picture => '혼자 풀기 · 그림만',
    _ChoiceStyle.english => '혼자 풀기 · 영어만',
  };

  Widget _tile(_Stationery item, double width) {
    final style = _round.style;
    final showKorean =
        style == _ChoiceStyle.pictureKorean ||
        style == _ChoiceStyle.pictureBilingual;
    final showEnglish =
        style == _ChoiceStyle.pictureEnglish ||
        style == _ChoiceStyle.pictureBilingual ||
        style == _ChoiceStyle.english;
    final visual = style != _ChoiceStyle.english;
    final semanticLabel = [
      if (showKorean || !showEnglish) item.korean,
      if (showEnglish) item.english,
    ].join(', ');
    final action = _correct ? null : () => _choose(item);
    return SizedBox(
      width: width,
      child: Semantics(
        label: semanticLabel,
        button: true,
        enabled: !_correct,
        onTap: action,
        excludeSemantics: true,
        child: OutlinedButton(
          key: ValueKey('stationery-choice-${item.file}'),
          onPressed: action,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 54),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (visual)
                SizedBox(
                  height: 58,
                  width: 84,
                  child: Image.asset(
                    'assets/english_reading/grade2_${item.file}.webp',
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) =>
                        CustomPaint(painter: _ObjectFallback(item)),
                  ),
                ),
              if (showKorean) Text(item.korean, textAlign: TextAlign.center),
              if (showEnglish) Text(item.english, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final transfer = _round.transferPrompt;
    return Column(
      key: const ValueKey('stationery-ladder'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_index + 1} / 5 · ${_title(_round.style)}',
          key: const ValueKey('stationery-step'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(_round.helper!),
        const SizedBox(height: 4),
        if (transfer == null)
          Text(
            widget.dialogueQuestion,
            style: const TextStyle(fontWeight: FontWeight.w700),
          )
        else
          Row(
            children: [
              Expanded(
                child: Text(
                  transfer,
                  key: const ValueKey('stationery-transfer-prompt'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('stationery-transfer-listen'),
                tooltip: '새 부탁 영어로 듣기',
                onPressed: widget.readingActive
                    ? null
                    : () => unawaited(_audio(() => widget.speak(transfer))),
                icon: const Icon(Icons.volume_up_outlined),
              ),
            ],
          ),
        const SizedBox(height: 7),
        LayoutBuilder(
          builder: (context, layout) {
            final count = layout.maxWidth >= 315 ? 3 : 2;
            final width = (layout.maxWidth - (count - 1) * 6) / count;
            return Wrap(
              alignment: WrapAlignment.start,
              spacing: 6,
              runSpacing: 7,
              children: [for (final item in _round.choices) _tile(item, width)],
            );
          },
        ),
        if (_retry)
          Semantics(
            liveRegion: true,
            child: Text('괜찮아요. 색깔과 물건을 각각 확인해 다시 골라요.'),
          ),
        if (_correct)
          Semantics(
            liveRegion: true,
            child: TweenAnimationBuilder<double>(
              key: ValueKey('stationery-correct-$_index'),
              duration: reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 330),
              curve: Curves.easeOutBack,
              tween: Tween(begin: reduced ? 1 : .9, end: 1),
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                margin: const EdgeInsets.only(top: 7),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xffe1f4e9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  transfer == null
                      ? '정답이에요! ${widget.dialogueFeedback}'
                      : '정답이에요! 새 부탁도 맞게 읽었어요.',
                ),
              ),
            ),
          ),
        if (_correct && !_last)
          FilledButton(
            key: const ValueKey('stationery-next'),
            onPressed: () => _jump(_index + 1),
            child: const Text('다음 단계'),
          ),
        if (_index < 3 && !_correct && widget.speakingPrompt != null)
          if (_mic)
            ElementaryReadingSpeaking(
              prompt: widget.speakingPrompt!,
              accepted: widget.speakingAnswers,
              onCorrect: () => _choose(_round.answer),
              onClose: () => setState(() => _mic = false),
              speechInput: widget.speechInput,
            )
          else
            TextButton.icon(
              key: const ValueKey('english-reading-open-speech'),
              onPressed: () {
                widget.onMicOpen();
                setState(() => _mic = true);
              },
              icon: const Icon(Icons.mic_none),
              label: const Text('영어로 말해보기 (선택)'),
            ),
        if (_index < 3 && !_correct)
          TextButton(
            key: const ValueKey('stationery-skip-hints'),
            onPressed: () => _jump(3),
            child: const Text('도움 없이 혼자 풀기'),
          ),
        if (_index > 0)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const ValueKey('stationery-replay'),
              onPressed: () {
                _jump(0);
                widget.onRestart();
              },
              child: const Text('1단계부터 다시'),
            ),
          ),
      ],
    );
  }
}

class _ObjectFallback extends CustomPainter {
  const _ObjectFallback(this.item);
  final _Stationery item;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = size.center(Offset.zero);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(-.15);
    final fill = Paint()..color = item.color;
    final border = Paint()
      ..color = const Color(0xff283745)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    if (item == _Stationery.bluePencil) {
      final shape = Path()
        ..moveTo(-32, -5)
        ..lineTo(24, -5)
        ..lineTo(33, 0)
        ..lineTo(24, 5)
        ..lineTo(-32, 5)
        ..close();
      canvas.drawPath(shape, fill);
      canvas.drawPath(shape, border);
      final tip = Path()
        ..moveTo(21, -5)
        ..lineTo(33, 0)
        ..lineTo(21, 5)
        ..close();
      canvas.drawPath(tip, Paint()..color = const Color(0xfff8d8a1));
      canvas.drawLine(const Offset(29, 0), const Offset(33, 0), border);
    } else {
      final shape = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-29, -16, 58, 32),
        const Radius.circular(7),
      );
      canvas.drawRRect(shape, fill);
      canvas.drawRRect(shape, border);
      canvas.drawRect(
        const Rect.fromLTWH(-12, -14, 19, 28),
        Paint()..color = const Color(0xfffaf3df),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ObjectFallback oldDelegate) => item != oldDelegate.item;
}
