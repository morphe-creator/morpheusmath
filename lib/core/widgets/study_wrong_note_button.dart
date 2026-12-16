import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_source.dart';

class StudyWrongNoteButton extends StatelessWidget {
  const StudyWrongNoteButton({
    super.key,
    required this.subject,
    required this.title,
    required this.accent,
    this.iconOnly = false,
  });
  final String subject, title;
  final Color accent;
  final bool iconOnly;

  void _open(BuildContext context) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => _Note(
        subject: subject,
        title: title,
        accent: studyNoteAccent(accent),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => iconOnly
      ? IconButton(
          key: ValueKey('studyWrongNote_$subject'),
          tooltip: '오답노트',
          color: const Color(0xFF202B3A),
          onPressed: () => _open(context),
          icon: const Icon(Icons.history_edu),
        )
      : OutlinedButton.icon(
          key: ValueKey('studyWrongNote_$subject'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF202B3A),
            side: BorderSide(color: accent),
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.history_edu, size: 17),
          label: const Text('오답노트'),
          onPressed: () => _open(context),
        );
}

// Keep light course accents from producing white-on-light action buttons.
Color studyNoteAccent(Color accent) =>
    PaperTokens.contrast(accent, Colors.white) >= 4.5
    ? accent
    : PaperTokens.socialAccent;

class _Note extends StatefulWidget {
  const _Note({
    required this.subject,
    required this.title,
    required this.accent,
  });
  final String subject, title;
  final Color accent;
  @override
  State<_Note> createState() => _NoteState();
}

class _NoteState extends State<_Note> {
  late final _store = StudyWrongNoteStore.open();
  List<Map<String, dynamic>>? _round;
  int _index = 0;
  int? _selected;
  bool? _correct;
  int? _streak;
  bool _busy = false;
  final _answer = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _answer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _advance() => setState(() {
    _index++;
    _selected = null;
    _correct = null;
    _streak = null;
    _answer.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  });

  Future<void> _check(
    StudyWrongNoteStore store,
    Map<String, dynamic> q,
    bool correct,
  ) async {
    if (_busy || _correct != null) return;
    setState(() => _busy = true);
    try {
      final streak = await store.review(
        widget.subject,
        q['id'] as String,
        correct: correct,
      );
      if (mounted)
        setState(() {
          _correct = correct;
          _streak = streak;
        });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('복습 결과를 저장하지 못했어요. 다시 눌러 주세요.')),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _text(String text, {bool math = false}) => math
      ? BoxAwareMathText(
          text: text,
          style: const TextStyle(fontSize: 16, height: 1.5),
        )
      : Text(text, style: const TextStyle(fontSize: 16, height: 1.5));

  @override
  Widget build(BuildContext context) => Theme(
    data: PaperTheme.of(context, accent: widget.accent),
    child: Scaffold(
      backgroundColor: PaperTokens.bg,
      appBar: AppBar(
        title: Text('${widget.title} · 오답노트', overflow: TextOverflow.ellipsis),
        foregroundColor: PaperTokens.ink,
        backgroundColor: PaperTokens.bg,
        titleTextStyle: const TextStyle(
          color: PaperTokens.ink,
          fontSize: 19,
          fontWeight: FontWeight.w900,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: FutureBuilder<StudyWrongNoteStore>(
              future: _store,
              builder: (context, snap) {
                if (snap.hasError)
                  return const Center(child: Text('오답노트를 불러오지 못했어요.'));
                final store = snap.data;
                if (store == null)
                  return const Center(child: CircularProgressIndicator());
                final round = _round;
                if (round != null && _index < round.length)
                  return _question(store, round[_index], round.length);
                return ValueListenableBuilder<int>(
                  valueListenable: StudyWrongNoteStore.changed,
                  builder: (context, _, _) {
                    final pending = store.pending(widget.subject);
                    final playable = pending
                        .where(
                          (q) =>
                              q['needsMaterial'] != true ||
                              q['material'] is String,
                        )
                        .toList();
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (round != null) const Text('이번 복습을 마쳤어요.'),
                        _paperCard(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '남은 오답 ${pending.length}개',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '3번 연속 맞히면 목록에서 빠져요. 틀리면 0회부터 다시 시작해요.',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          key: const ValueKey('startWrongNoteReview'),
                          onPressed: playable.isEmpty
                              ? null
                              : () => setState(() {
                                  _round = playable;
                                  _index = 0;
                                  _selected = null;
                                  _correct = null;
                                  _streak = null;
                                  _answer.clear();
                                }),
                          child: Text('몰아서 풀기 (${playable.length}문제)'),
                        ),
                        if (pending.isEmpty) const Text('아직 틀린 문제가 없어요.'),
                        for (final q in pending)
                          _paperCard(
                            child: ListTile(
                              leading: const Icon(Icons.history_edu_outlined),
                              trailing:
                                  q['needsMaterial'] != true ||
                                      q['material'] is String
                                  ? const Icon(Icons.chevron_right)
                                  : null,
                              title: Text(
                                q['prompt'] as String,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                q['needsMaterial'] == true &&
                                        q['material'] == null
                                    ? '${q['unit']} · 자료를 저장하지 못해 원래 단원에서 복습해 주세요.'
                                    : '${q['unit']} · 연속 정답 ${q['streak']}/3',
                              ),
                              onTap:
                                  q['needsMaterial'] == true &&
                                      q['material'] == null
                                  ? null
                                  : () => setState(() {
                                      _round = [q];
                                      _index = 0;
                                      _selected = null;
                                      _correct = null;
                                      _streak = null;
                                      _answer.clear();
                                    }),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  Widget _paperCard({required Widget child, Color color = PaperTokens.card}) =>
      Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: color,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: PaperTokens.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );

  Widget _question(
    StudyWrongNoteStore store,
    Map<String, dynamic> q,
    int total,
  ) {
    final options = (q['options'] as List).cast<String>();
    final solution = q['answer'];
    final math = q['math'] == true;
    final img = q['material'] as String?;
    final optionImages = q['choiceAssets'] as List?;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      children: [
        _paperCard(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_index + 1}/$total · ${q['unit']} · 연속 정답 ${q['streak']}/3',
                ),
                const SizedBox(height: 8),
                _text(q['prompt'] as String, math: math),
              ],
            ),
          ),
        ),
        if (img != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Image.memory(base64Decode(img), fit: BoxFit.contain),
          ),
        if (q['midSocialSource'] case final Map source)
          MidSocSourceCard(
            compact: true,
            source: MidSocSource(
              kind: source['kind'] as String,
              title: source['title'] as String,
              body: source['body'] as String,
              figure: source['figure'] as String?,
            ),
          ),
        for (final asset
            in (q['assets'] as List? ?? const []).whereType<String>())
          Image.asset(asset, fit: BoxFit.contain),
        for (final entry
            in (q['sources'] as List? ?? const []).whereType<Map>()) ...[
          if (entry['text'] case final String text when text.isNotEmpty)
            _text(text),
          if (entry['table'] case final Map table) ...[
            if (table['caption'] case final String caption
                when caption.isNotEmpty)
              _text(caption),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                border: TableBorder.all(color: const Color(0xFFBBC6D5)),
                children: [
                  for (final row in table['rows'] as List)
                    TableRow(
                      children: [
                        for (final cell in row as List)
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: _text(cell as String),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
        if (options.isEmpty)
          TextField(
            controller: _answer,
            enabled: _correct == null && !_busy,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: '정답 입력'),
          ),
        for (final (i, option) in options.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              key: ValueKey('wrongNoteChoice$i'),
              onPressed: _correct != null || _busy
                  ? null
                  : () => setState(() => _selected = i),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                foregroundColor: PaperTokens.ink,
                disabledForegroundColor: PaperTokens.ink,
                backgroundColor: _selected == i
                    ? PaperTokens.selectedBg
                    : PaperTokens.card,
                disabledBackgroundColor: _correct != null && i == solution
                    ? PaperTokens.correctBg
                    : _correct == false && _selected == i
                    ? PaperTokens.wrongBg
                    : PaperTokens.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _text(option, math: math),
                  if ((optionImages != null && i < optionImages.length
                          ? optionImages[i]
                          : null)
                      case final String asset)
                    Image.asset(asset, fit: BoxFit.contain, height: 120),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        if (_correct == null)
          FilledButton(
            key: const ValueKey('submitWrongNoteAnswer'),
            onPressed:
                _busy ||
                    (options.isEmpty
                        ? _answer.text.trim().isEmpty
                        : _selected == null)
                ? null
                : () => _check(
                    store,
                    q,
                    options.isNotEmpty
                        ? _selected == solution
                        : [
                            solution as String,
                            ...(q['alt'] as List? ?? []).cast<String>(),
                          ].any(
                            (answer) =>
                                _normalize(answer) == _normalize(_answer.text),
                          ),
                  ),
            child: const Text('채점하기'),
          )
        else ...[
          Text(
            _correct! ? '맞았어요! 연속 정답 $_streak/3' : '다시 풀어봐요. 연속 정답이 0회로 돌아갔어요.',
          ),
          if (_streak == 3) const Text('복습 완료! 오답 목록에서 빠졌어요.'),
          _text(
            '정답: ${options.isEmpty ? solution : options[solution as int]}',
            math: math,
          ),
          _text(q['explanation'] as String, math: math),
          FilledButton(
            key: const ValueKey('nextWrongNoteQuestion'),
            onPressed: _advance,
            child: Text(_index + 1 == total ? '복습 결과 보기' : '다음 문제'),
          ),
        ],
      ],
    );
  }

  String _normalize(String text) =>
      text.replaceAll(RegExp(r'\s+'), '').toLowerCase();
}
