import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_session.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_store.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_appeal.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';
import 'package:morpheusmath/features/english_combo_writing/presentation/combo_writing_appeal_runner.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_study_theme.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_paper.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 실전영작훈련 한 판. 국어학습실 학습지 테마(우주 테마·캐릭터 말풍선 없음).
///
/// 한글 문장 → 덩어리와 「이 부분은 어떤 문법?」(첫 시도만 문법 이름) →
/// 세 묶음 카드로 조립 → 확인(문장 + 문법 슬롯 피드백) → 오답이면 이의 제기.
class ComboWritingPlayScreen extends ConsumerStatefulWidget {
  const ComboWritingPlayScreen({
    super.key,
    required this.level,
    this.items,
    this.random,
    this.appealRunner,
    this.onFinished,
  });

  final ComboWritingLevel level;

  /// 테스트용 고정 문항. null이면 은행에서 뽑는다.
  final List<ComboWritingItem>? items;
  final Random? random;

  /// null이면 지문생산소와 같은 AI 경로를 쓴다.
  final ComboAppealRunner? appealRunner;
  final void Function(int correct, int total, int stars)? onFinished;

  @override
  ConsumerState<ComboWritingPlayScreen> createState() =>
      _ComboWritingPlayScreenState();
}

class _ComboWritingPlayScreenState
    extends ConsumerState<ComboWritingPlayScreen> {
  late List<ComboWritingItem> _items;
  var _index = 0;
  final List<ComboCard> _built = [];
  Map<ComboCardGroup, List<ComboCard>> _groups = const {};
  ComboWritingAttempt? _attempt;
  final List<ComboWritingAttempt?> _results = [];
  var _firstTry = true;
  var _hintRevealed = false;
  var _appealBusy = false;
  var _appealUsed = false;
  ComboAppealReview? _appealReview;
  var _finished = false;
  var _saving = false;

  ComboWritingStore get _store => ref.read(comboWritingStoreProvider);
  ComboWritingItem get _current => _items[_index];

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    _items =
        widget.items ??
        sampleComboRound(
          widget.level,
          seenItemIds: _store.seenItemIds(),
          random: widget.random,
        );
    _index = 0;
    _results
      ..clear()
      ..addAll(List<ComboWritingAttempt?>.filled(_items.length, null));
    _finished = false;
    _saving = false;
    _prepareItem();
  }

  void _prepareItem() {
    _built.clear();
    _attempt = null;
    _appealBusy = false;
    _appealUsed = false;
    _appealReview = null;
    _hintRevealed = false;
    if (_items.isEmpty) return;
    _firstTry = _store.isFirstTry(_current.id);
    _groups = _current.shuffledGroups(widget.random);
  }

  int get _correctCount =>
      _results.where((r) => r != null && r.sentenceCorrect).length;

  bool get _showHints => _firstTry || _hintRevealed;

  void _place(ComboCard card) {
    if (_attempt != null || _built.any((c) => c.id == card.id)) return;
    setState(() => _built.add(card));
  }

  void _removeAt(int i) {
    if (_attempt != null) return;
    setState(() => _built.removeAt(i));
  }

  void _undo() {
    if (_attempt != null || _built.isEmpty) return;
    setState(() => _built.removeLast());
  }

  void _clear() {
    if (_attempt != null || _built.isEmpty) return;
    setState(_built.clear);
  }

  Future<void> _submit() async {
    if (_attempt != null || _built.isEmpty) return;
    final item = _current;
    final attempt = item.grade([
      for (final c in _built) c.text,
    ], extraAccepted: _store.acceptedAnswersFor(item.id));
    _playSound(attempt.sentenceCorrect);
    setState(() {
      _attempt = attempt;
      _results[_index] = attempt;
    });
    await _store.markSeen([item.id]);
    await _store.addSlotResults([
      for (final c in item.chunks)
        (c.grammarId, attempt.slotResults[c.id] ?? false),
    ]);
  }

  void _playSound(bool ok) {
    if (!ref.read(soundEffectsEnabledProvider)) return;
    final sound = ref.read(quizSoundServiceProvider);
    unawaited(ok ? sound.playCorrect() : sound.playWrong());
  }

  Future<void> _appeal() async {
    final attempt = _attempt;
    if (attempt == null || attempt.sentenceCorrect || _appealUsed) return;
    final runner = widget.appealRunner ?? runComboAppealWithCloudAi;
    setState(() => _appealBusy = true);
    final item = _current;
    final review = await runner(context, ref, item, attempt.builtText);
    if (!mounted) return;
    if (review == null) {
      setState(() => _appealBusy = false);
      return;
    }
    if (review.verdict == ComboAppealVerdict.accepted) {
      await _store.addCandidate(
        ComboAcceptedCandidate(
          itemId: item.id,
          answer: attempt.builtText,
          reason: review.reason,
          at: DateTime.now(),
        ),
      );
    }
    if (!mounted) return;
    setState(() {
      _appealBusy = false;
      _appealUsed = true;
      _appealReview = review;
      if (review.verdict == ComboAppealVerdict.accepted) {
        final accepted = attempt.acceptByAppeal();
        _attempt = accepted;
        _results[_index] = accepted;
      }
    });
  }

  Future<void> _next() async {
    if (_attempt == null || _appealBusy) return;
    if (_index + 1 < _items.length) {
      setState(() {
        _index++;
        _prepareItem();
      });
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final total = _items.length;
    final correct = _correctCount;
    final stars = comboStarsFor(correct: correct, total: total);
    await _store.recordBest(widget.level.id, stars);
    widget.onFinished?.call(correct, total, stars);
    if (!mounted) return;
    setState(() {
      _finished = true;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: elementaryLightStudyTheme(),
      child: Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        appBar: KoreanVocabularyPaper.appBar(
          '실전영작훈련 · ${widget.level.number}단계 ${widget.level.titleKo}',
          onBack: () => Navigator.of(context).maybePop(),
          trailingAction: !_finished && _items.isNotEmpty && _attempt == null
              ? _topAnswerActions()
              : null,
        ),
        body: KoreanVocabularyPaper(
          child: SafeArea(
            child: _items.isEmpty
                ? const Center(child: Text('이 단계의 문항을 불러오지 못했어요.'))
                : _finished
                ? _ResultView(
                    level: widget.level,
                    correct: _correctCount,
                    total: _items.length,
                    // 다시 하기는 목록에서 다시 연다(3단계부터는 입장료를 다시 확인).
                    onRestart: () => Navigator.of(context).maybePop(true),
                    onClose: () => Navigator.of(context).maybePop(false),
                  )
                : _lesson(context),
          ),
        ),
      ),
    );
  }

  Widget _lesson(BuildContext context) {
    final item = _current;
    final attempt = _attempt;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxPinned = (constraints.maxHeight * 0.42).clamp(
              120.0,
              280.0,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  key: const Key('combo-prompt-pin'),
                  constraints: BoxConstraints(maxHeight: maxPinned),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${_index + 1}/${_items.length}',
                              key: const Key('combo-progress'),
                              style: const TextStyle(
                                color: SocialStudyChrome.seal,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                '한글 뜻을 덩어리로 나누어 읽고, 카드를 놓아 영어 문장을 세워 봐요.',
                                style: TextStyle(
                                  color: SocialStudyChrome.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _Panel(
                          child: Text(
                            item.promptKo,
                            key: const Key('combo-prompt'),
                            style: const TextStyle(
                              color: SocialStudyChrome.ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    key: const Key('combo-lesson-scroll'),
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    children: [
                      _chunkPanel(item),
                      const SizedBox(height: 10),
                      _answerLine(),
                      const SizedBox(height: 10),
                      if (attempt == null)
                        ..._cardGroups()
                      else
                        _feedback(item, attempt),
                      const SizedBox(height: 12),
                      _actions(attempt),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _chunkPanel(ComboWritingItem item) {
    return _Panel(
      key: const Key('combo-chunks'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '이 부분은 어떤 문법?',
                  style: TextStyle(
                    color: SocialStudyChrome.seal,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (!_showHints)
                TextButton.icon(
                  key: const Key('combo-reveal-hint'),
                  onPressed: () => setState(() => _hintRevealed = true),
                  icon: const Icon(Icons.lightbulb_outline, size: 18),
                  label: const Text('힌트 보기'),
                ),
            ],
          ),
          for (final c in item.chunks)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: SocialStudyChrome.paperDeep,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '[${c.textKo}]',
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _showHints
                          ? '${c.grammar.nameKo} · ${c.hintKo}'
                          : '어떤 문법일지 먼저 떠올려 봐요.',
                      style: TextStyle(
                        color: _showHints
                            ? SocialStudyChrome.ink
                            : SocialStudyChrome.inkSoft,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _answerLine() {
    return Container(
      key: const Key('combo-answer-line'),
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SocialStudyChrome.seal, width: 1.5),
      ),
      child: _built.isEmpty
          ? const Text(
              '아래 카드를 눌러 문장을 만들어요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft),
            )
          : Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < _built.length; i++)
                  InkWell(
                    onTap: _attempt == null ? () => _removeAt(i) : null,
                    borderRadius: BorderRadius.circular(8),
                    child: _CardChip(text: _built[i].text, used: false),
                  ),
              ],
            ),
    );
  }

  List<Widget> _cardGroups() {
    return [
      for (final group in const [
        ComboCardGroup.content,
        ComboCardGroup.grammar,
      ])
        if ((_groups[group] ?? const []).isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.labelKo,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final card in _groups[group]!)
                      InkWell(
                        key: ValueKey('combo-card-${card.id}'),
                        onTap: () => _place(card),
                        borderRadius: BorderRadius.circular(8),
                        child: _CardChip(
                          text: card.text,
                          used: _built.any((c) => c.id == card.id),
                          group: group,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
    ];
  }

  Widget _feedback(ComboWritingItem item, ComboWritingAttempt attempt) {
    final ok = attempt.sentenceCorrect;
    final review = _appealReview;
    return _Panel(
      key: const Key('combo-feedback'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ok ? '정답이에요!' : '조금 달라요.',
            style: TextStyle(
              color: ok ? SocialStudyChrome.peace : SocialStudyChrome.justice,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            comboSlotFeedback(item, attempt),
            key: const Key('combo-slot-feedback'),
            style: const TextStyle(color: SocialStudyChrome.ink, height: 1.45),
          ),
          if (!ok || attempt.acceptedByAppeal) ...[
            const SizedBox(height: 6),
            Text(
              '만든 문장: ${attempt.builtText}',
              style: const TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            '정답: ${item.correct}',
            style: const TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
            ),
          ),
          for (final a in item.accepted)
            Text(
              '인정: $a',
              style: const TextStyle(color: SocialStudyChrome.inkSoft),
            ),
          const SizedBox(height: 8),
          Text(
            item.explanation,
            style: const TextStyle(color: SocialStudyChrome.ink, height: 1.5),
          ),
          if (review != null) ...[
            const SizedBox(height: 10),
            Container(
              key: const Key('combo-appeal-result'),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3D6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE0A106)),
              ),
              child: Text(
                'AI 판정: ${review.verdict.labelKo}\n${review.reason}'
                '${review.verdict == ComboAppealVerdict.accepted ? '\n노랑별 1개를 돌려받았어요.' : ''}',
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  height: 1.4,
                ),
              ),
            ),
          ],
          if (!ok) ...[
            const SizedBox(height: 6),
            const Text(
              '헷갈린 문법은 영문법훈련소의 그 단원 연습으로 다시 익혀 봐요.',
              style: TextStyle(color: SocialStudyChrome.inkSoft, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _topAnswerActions() {
    final hasAnswer = _built.isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('combo-undo'),
          onPressed: hasAnswer ? _undo : null,
          tooltip: '되돌리기',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.undo, size: 20),
        ),
        IconButton(
          key: const Key('combo-reset'),
          onPressed: hasAnswer ? _clear : null,
          tooltip: '리셋',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.refresh, size: 20),
        ),
        const SizedBox(width: 2),
        FilledButton.icon(
          key: const Key('combo-submit'),
          onPressed: hasAnswer ? _submit : null,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            minimumSize: const Size(0, 36),
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.check, size: 18),
          label: const Text('확인'),
        ),
      ],
    );
  }

  Widget _actions(ComboWritingAttempt? attempt) {
    if (attempt == null) {
      return const SizedBox.shrink();
    }
    final last = _index + 1 >= _items.length;
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (!attempt.sentenceCorrect && !_appealUsed)
          OutlinedButton.icon(
            key: const Key('combo-appeal'),
            onPressed: _appealBusy ? null : _appeal,
            icon: _appealBusy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.gavel_outlined),
            label: Text(_appealBusy ? 'AI 판정 중…' : '이의 제기 (노랑별 1 · 인정되면 환급)'),
          ),
        FilledButton.icon(
          key: const Key('combo-next'),
          onPressed: _appealBusy || _saving ? null : _next,
          icon: Icon(last ? Icons.flag_outlined : Icons.chevron_right),
          label: Text(last ? '결과 보기' : '다음'),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: SocialStudyChrome.paperCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: SocialStudyChrome.line),
    ),
    child: child,
  );
}

class _CardChip extends StatelessWidget {
  const _CardChip({required this.text, required this.used, this.group});

  final String text;
  final bool used;
  final ComboCardGroup? group;

  @override
  Widget build(BuildContext context) {
    final accent = switch (group) {
      ComboCardGroup.grammar => SocialStudyChrome.rights,
      _ => SocialStudyChrome.seal,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: used ? SocialStudyChrome.paperDeep : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: used ? SocialStudyChrome.line : accent,
          width: 1.5,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: used ? SocialStudyChrome.inkSoft : SocialStudyChrome.ink,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.level,
    required this.correct,
    required this.total,
    required this.onRestart,
    required this.onClose,
  });

  final ComboWritingLevel level;
  final int correct;
  final int total;
  final VoidCallback onRestart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final stars = comboStarsFor(correct: correct, total: total);
    final passed = comboPassed(level, correct);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _Panel(
            key: const Key('combo-result'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  passed ? '통과!' : '한 번 더 해 봐요',
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$total문장 중 $correct문장을 맞혔어요.',
                  style: const TextStyle(color: SocialStudyChrome.ink),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: const Color(0xFFE0A106),
                        size: 34,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${level.passCount}개 맞히면 1별·통과, 다 맞히면 3별이에요.',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: onClose,
                      child: const Text('목록으로'),
                    ),
                    FilledButton(
                      key: const Key('combo-restart'),
                      onPressed: onRestart,
                      child: const Text('다시 하기'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
