/// 마지막 정리 화면 — 물음 없는 별도 정리 화면.
///
/// 넓은 화면: 왼쪽 = 모은 핵심(마지막엔 정리 그림), 오른쪽 = 호롱 되묻기 대화.
/// 좁은 화면: 대화만 보이고 정리 그림은 대화 끝에 열린다.
/// 점수 · 보상 콜백이 없다. 틀려도 재시도 없이 정답과 핵심을 바로 보여 준다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';

class ConceptRecapView extends StatefulWidget {
  const ConceptRecapView({
    super.key,
    required this.title,
    required this.recap,
    required this.onFinish,
    this.finishLabel = '마치기',
    this.onBack,
    this.imageBuilder,
  });

  final String title;
  final ConceptRecap recap;
  final VoidCallback onFinish;
  final String finishLabel;

  /// 본편으로 돌아가기(없으면 뒤로 단추를 숨긴다).
  final VoidCallback? onBack;

  /// 정리 그림을 그리는 법(없으면 Image.asset).
  final Widget Function(BuildContext context, String path)? imageBuilder;

  @override
  State<ConceptRecapView> createState() => _ConceptRecapViewState();
}

class _ConceptRecapViewState extends State<ConceptRecapView> {
  static const _ink = Color(0xFF1A2332);
  static const _soft = Color(0xFF4A5566);
  static const _accent = Color(0xFF2F6FDE);
  static const _ok = Color(0xFF1E7B4A);
  static const _paper = Color(0xFFF7F4EC);

  final _scroll = ScrollController();

  /// 답한 되묻기의 학생 답(보기 글 또는 null = 생각해 봤어요).
  final _answers = <({String? picked})>[];
  var _figureOpen = false;

  ConceptRecap get _r => widget.recap;
  int get _current => _answers.length;
  bool get _allAnswered => _current >= _r.items.length;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _answer(String? picked) {
    if (_allAnswered) return;
    setState(() => _answers.add((picked: picked)));
    _toEnd();
  }

  void _openFigure() {
    setState(() => _figureOpen = true);
    _toEnd();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  Widget _image(BuildContext context) {
    final b = widget.imageBuilder;
    if (b != null) return b(context, _r.imagePath);
    return Image.asset(
      _r.imagePath,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined, size: 40)),
    );
  }

  Widget _bubble(String text, {required bool horong, Key? key}) => Align(
        key: key,
        alignment: horong ? Alignment.centerLeft : Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: const BoxConstraints(maxWidth: 520),
          decoration: BoxDecoration(
            color: horong ? Colors.white : const Color(0xFFE3EEFF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: horong ? const Color(0xFFD5DCE5) : const Color(0xFFB7CCF2)),
          ),
          child: Text(
            horong ? '호롱: $text' : text,
            style: const TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w600, color: _ink),
          ),
        ),
      );

  Widget _pointCard(int i) => Container(
        key: ValueKey('recap-point-$i'),
        margin: const EdgeInsets.only(top: 4, bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6D8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5C76B)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFB98900)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '핵심 ${i + 1}  ${_r.items[i].point}',
                style: const TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w800, color: _ink),
              ),
            ),
          ],
        ),
      );

  String _reply(ConceptRecapItem item, String? picked) {
    if (!item.hasChoices) return '좋아요. 핵심을 확인해 봐요.';
    if (picked == item.answer) return '맞아요!';
    return '정답은 「${item.answer}」예요. 핵심을 같이 볼게요.';
  }

  List<Widget> _chat(BuildContext context, {required bool wide}) {
    final out = <Widget>[
      for (final line in _r.intro) _bubble(line, horong: true),
    ];
    for (var i = 0; i < _r.items.length && i <= _current; i++) {
      final item = _r.items[i];
      out.add(_bubble(item.question, horong: true, key: ValueKey('recap-question-$i')));
      if (i < _current) {
        final picked = _answers[i].picked;
        out.add(_bubble(picked ?? '생각해 봤어요', horong: false));
        out.add(_bubble(_reply(item, picked), horong: true));
        out.add(_pointCard(i));
      } else {
        out.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (item.hasChoices) ...[
                for (var c = 0; c < item.choices.length; c++)
                  OutlinedButton(
                    key: ValueKey('recap-choice-$i-$c'),
                    onPressed: () => _answer(item.choices[c]),
                    child: Text(item.choices[c], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
              ] else
                FilledButton.tonal(
                  key: ValueKey('recap-think-$i'),
                  onPressed: () => _answer(null),
                  child: const Text('생각해 봤어요', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                ),
            ],
          ),
        ));
      }
    }
    if (_allAnswered) {
      if (!_figureOpen) {
        out.add(_bubble('마지막으로 한 장에 정리해 볼게요.', horong: true));
        out.add(Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            key: const ValueKey('recap-open-figure'),
            onPressed: _openFigure,
            child: const Text('정리 그림 보기'),
          ),
        ));
      } else {
        if (!wide) out.add(_figure(context, height: 320));
        out.add(const SizedBox(height: 8));
        out.add(Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            key: const ValueKey('recap-finish'),
            onPressed: widget.onFinish,
            child: Text(widget.finishLabel),
          ),
        ));
      }
    }
    return out;
  }

  Widget _figure(BuildContext context, {double? height}) => Column(
        key: const ValueKey('recap-figure'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_r.imageCaption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
              child: Text(_r.imageCaption, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _soft)),
            ),
          if (height != null) SizedBox(height: height, child: _image(context)) else Expanded(child: _image(context)),
        ],
      );

  Widget _board(BuildContext context) {
    if (_figureOpen) return _figure(context);
    return ListView(
      key: const ValueKey('recap-board'),
      children: [
        const Text('마지막 정리', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _ink)),
        const SizedBox(height: 10),
        if (_current == 0)
          const Text('질문에 답하면 핵심이 여기에 모여요.', style: TextStyle(fontSize: 16, color: _soft)),
        for (var i = 0; i < _current; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_rounded, color: _answers[i].picked == null || _answers[i].picked == _r.items[i].answer ? _ok : _accent, size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(_r.items[i].point, style: const TextStyle(fontSize: 17, height: 1.35, fontWeight: FontWeight.w700, color: _ink))),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('concept-recap-view'),
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: _ink),
        titleTextStyle: (Theme.of(context).appBarTheme.titleTextStyle ??
                Theme.of(context).textTheme.titleMedium ?? const TextStyle())
            .copyWith(color: _ink, fontWeight: FontWeight.w700),
        title: Text('${widget.title} · $kConceptRecapHeading',
          maxLines: 1, overflow: TextOverflow.ellipsis),
        automaticallyImplyLeading: false,
        leading: widget.onBack == null
            ? null
            : IconButton(key: const ValueKey('recap-back'), icon: const Icon(Icons.arrow_back_rounded), onPressed: widget.onBack),
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 760;
          final chat = ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            children: _chat(context, wide: wide),
          );
          if (!wide) return chat;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD5DCE5)),
                  ),
                  child: _board(context),
                ),
              ),
              Expanded(flex: 6, child: chat),
            ],
          );
        }),
      ),
    );
  }
}
