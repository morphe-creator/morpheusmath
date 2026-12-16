import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/korean/domain/korean_passage_markup.dart';

enum KoreanPassageTool { none, underline, highlight, erase }

/// 비문학 풀이 왼쪽 지문: 문단 번호, 밑줄·형광펜, 근거 강조, 글자 크기.
class KoreanQuizPassagePanel extends ConsumerStatefulWidget {
  const KoreanQuizPassagePanel({
    super.key,
    required this.passageId,
    required this.text,
    required this.label,
    this.showEvidence = false,
    this.evidenceSentenceNumbers = const [],
    this.evidenceScrollToken,
    this.underlineWords = const [],
    this.setHeader,
    this.showParagraphNumbers = true,
    this.onToggleParagraphNumbers,
  });

  final String passageId;
  final String text;
  final String label;
  final bool showEvidence;
  final List<int> evidenceSentenceNumbers;
  final String? evidenceScrollToken;
  final List<String> underlineWords;
  final String? setHeader;
  final bool showParagraphNumbers;
  final VoidCallback? onToggleParagraphNumbers;

  @override
  ConsumerState<KoreanQuizPassagePanel> createState() =>
      _KoreanQuizPassagePanelState();
}

class _KoreanQuizPassagePanelState
    extends ConsumerState<KoreanQuizPassagePanel> {
  late KoreanPassageDocument _document;
  final List<KoreanPassageMark> _marks = [];
  KoreanPassageTool _tool = KoreanPassageTool.none;
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _paragraphKeys = {};
  final Map<int, GlobalKey> _sentenceKeys = {};
  String? _lastScrollToken;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _document = KoreanPassageDocument.parse(widget.text);
    _prepareKeys();
    _loadMarks();
  }

  @override
  void didUpdateWidget(covariant KoreanQuizPassagePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _document = KoreanPassageDocument.parse(widget.text);
      _prepareKeys();
    }
    if (oldWidget.passageId != widget.passageId) {
      _marks.clear();
      _loaded = false;
      _loadMarks();
    }
    _maybeScrollToEvidence();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _prepareKeys() {
    _paragraphKeys
      ..clear()
      ..addEntries([
        for (final paragraph in _document.paragraphs)
          MapEntry(paragraph.index, GlobalKey()),
      ]);
    _sentenceKeys
      ..clear()
      ..addEntries([
        for (final sentence in _document.sentences)
          MapEntry(sentence.number, GlobalKey()),
      ]);
  }

  Future<void> _loadMarks() async {
    final loaded = await KoreanPassageAnnotationStore.load(widget.passageId);
    if (!mounted) return;
    setState(() {
      _marks
        ..clear()
        ..addAll(loaded);
      _loaded = true;
    });
    _maybeScrollToEvidence();
  }

  Future<void> _persistMarks() async {
    await KoreanPassageAnnotationStore.save(widget.passageId, _marks);
  }

  void _maybeScrollToEvidence() {
    if (!widget.showEvidence || widget.evidenceSentenceNumbers.isEmpty) return;
    final token = widget.evidenceScrollToken ??
        widget.evidenceSentenceNumbers.join(',');
    if (token == _lastScrollToken) return;
    _lastScrollToken = token;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToEvidence();
    });
  }

  void _scrollToEvidence() {
    final first = widget.evidenceSentenceNumbers.first;
    final sentence = _document.sentenceByNumber(first);
    final key = _sentenceKeys[first] ??
        (sentence == null ? null : _paragraphKeys[sentence.paragraphIndex]);
    final context = key?.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      alignment: 0.15,
      duration: const Duration(milliseconds: 280),
    );
  }

  void _applyToolToSentence(int sentenceNumber, {KoreanPassageTool? tool}) {
    final used = tool ?? _tool;
    if (used == KoreanPassageTool.none) return;
    setState(() {
      if (used == KoreanPassageTool.erase) {
        _marks.removeWhere((mark) => mark.sentenceNumber == sentenceNumber);
      } else {
        final kind =
            used == KoreanPassageTool.underline ? 'underline' : 'highlight';
        _marks.removeWhere(
          (mark) =>
              mark.sentenceNumber == sentenceNumber && mark.kind == kind,
        );
        _marks.add(
          KoreanPassageMark(sentenceNumber: sentenceNumber, kind: kind),
        );
      }
    });
    _persistMarks();
  }

  int? _sentenceNumberAt(Offset globalPosition) {
    for (final entry in _sentenceKeys.entries) {
      final box = entry.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final origin = box.localToGlobal(Offset.zero);
      final rect = origin & box.size;
      if (rect.contains(globalPosition)) return entry.key;
    }
    return null;
  }

  bool _hasMark(int sentenceNumber, String kind) {
    return _marks.any(
      (mark) => mark.sentenceNumber == sentenceNumber && mark.kind == kind,
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = englishPassageTextStyle(context, ref, base: 13, height: 1.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if ((widget.setHeader ?? '').trim().isNotEmpty) ...[
          Text(
            widget.setHeader!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
        ],
        PassagePanelHeader(widget.label, compact: true),
        const SizedBox(height: 6),
        _buildToolRow(),
        const SizedBox(height: 6),
        Expanded(
          child: Listener(
            onPointerMove: (event) {
              if (_tool == KoreanPassageTool.none) return;
              final number = _sentenceNumberAt(event.position);
              if (number != null) _applyToolToSentence(number);
            },
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: _loaded
                    ? _buildDocument(baseStyle)
                    : const Padding(
                        padding: EdgeInsets.all(12),
                        child: Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolRow() {
    Widget button(KoreanPassageTool tool, IconData icon, String label, Color color) {
      final selected = _tool == tool;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() {
            _tool = selected ? KoreanPassageTool.none : tool;
          }),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.28) : Colors.white10,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected ? color : Colors.white24,
              ),
            ),
            child: Column(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(color: color, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(
          KoreanPassageTool.underline,
          Icons.format_underline,
          '밑줄',
          Colors.lightBlueAccent,
        ),
        const SizedBox(width: 6),
        button(
          KoreanPassageTool.highlight,
          Icons.highlight,
          '형광펜',
          Colors.amberAccent,
        ),
        const SizedBox(width: 6),
        button(
          KoreanPassageTool.erase,
          Icons.auto_fix_off,
          '지우기',
          Colors.white70,
        ),
        if (widget.onToggleParagraphNumbers != null) ...[
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              onTap: widget.onToggleParagraphNumbers,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: widget.showParagraphNumbers
                      ? Colors.amberAccent.withValues(alpha: 0.28)
                      : Colors.white10,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: widget.showParagraphNumbers
                        ? Colors.amberAccent
                        : Colors.white24,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.format_list_numbered,
                      size: 14,
                      color: widget.showParagraphNumbers
                          ? Colors.amberAccent
                          : Colors.white70,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '번호',
                      style: TextStyle(
                        color: widget.showParagraphNumbers
                            ? Colors.amberAccent
                            : Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDocument(TextStyle baseStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final paragraph in _document.paragraphs) ...[
          Padding(
            key: _paragraphKeys[paragraph.index],
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showParagraphNumbers)
                  SizedBox(
                    width: 26,
                    child: Text(
                      paragraph.label,
                      style: baseStyle.copyWith(
                        color: Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: (baseStyle.fontSize ?? 13) * 0.92,
                      ),
                    ),
                  ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        for (var i = 0; i < paragraph.sentences.length; i++) ...[
                          _sentenceSpan(paragraph.sentences[i], baseStyle),
                          if (i < paragraph.sentences.length - 1)
                            TextSpan(text: ' ', style: baseStyle),
                        ],
                      ],
                    ),
                    textScaler: englishPassageTextScaler,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  InlineSpan _sentenceSpan(KoreanPassageSentence sentence, TextStyle baseStyle) {
    final isEvidence = widget.showEvidence &&
        widget.evidenceSentenceNumbers.contains(sentence.number);
    final highlighted = _hasMark(sentence.number, 'highlight');
    final underlined = _hasMark(sentence.number, 'underline');
    Color? background;
    if (isEvidence) {
      background = const Color(0xFFFFC107).withValues(alpha: 0.38);
    } else if (highlighted) {
      background = const Color(0xFFFFF59D).withValues(alpha: 0.42);
    }
    final style = baseStyle.copyWith(
      backgroundColor: background,
      decoration: underlined ? TextDecoration.underline : TextDecoration.none,
      decorationColor: Colors.lightBlueAccent,
      decorationThickness: underlined ? 1.6 : 1,
    );
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.ideographic,
      child: GestureDetector(
        key: _sentenceKeys[sentence.number],
        behavior: HitTestBehavior.translucent,
        onLongPress: () => _applyToolToSentence(
          sentence.number,
          tool: _tool == KoreanPassageTool.none
              ? KoreanPassageTool.highlight
              : _tool,
        ),
        child: Text.rich(
          TextSpan(children: _wordSpans(sentence.text, style)),
          textScaler: englishPassageTextScaler,
        ),
      ),
    );
  }

  List<InlineSpan> _wordSpans(String text, TextStyle style) {
    if (widget.underlineWords.isEmpty) {
      return [TextSpan(text: text, style: style)];
    }
    final pattern = RegExp(
      widget.underlineWords
          .where((word) => word.trim().isNotEmpty)
          .map(RegExp.escape)
          .join('|'),
    );
    if (pattern.pattern.isEmpty) {
      return [TextSpan(text: text, style: style)];
    }
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start), style: style));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: style.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: Colors.amberAccent,
            decorationThickness: 2,
            fontWeight: FontWeight.w600,
            color: Colors.amberAccent,
          ),
        ),
      );
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start), style: style));
    }
    return spans.isEmpty ? [TextSpan(text: text, style: style)] : spans;
  }
}
