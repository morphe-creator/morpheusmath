import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/study_wrong_note.dart';

import 'paper_tokens.dart';
import 'response_effects.dart';
import 'response_engine.dart';

export 'paper_tokens.dart'
    show
        PaperChoiceState,
        PaperTextScale,
        PaperTextScaleButtons,
        PaperTheme,
        PaperTokens;

/// 과학·사회·정보 공용 O/X · 자료해석 · 실전 화면.
///
/// 넓은 화면: 왼쪽 문제·자료(고정 스크롤) | 오른쪽 [보기 | 해설] 탭.
/// 같은 보기를 두 번 누르면 확정되고, 제한시간이 없으면 약 0.4초 뒤 오른쪽이
/// 「해설」 탭으로 바뀐다. 제한시간이 있으면 제출 후 결과에서만 해설을 연다.
enum AssessmentMode { ox, practice1, practice2 }

extension AssessmentModeName on AssessmentMode {
  String get title => switch (this) {
    AssessmentMode.ox => '개념 OX',
    AssessmentMode.practice1 => '실전문제 1',
    AssessmentMode.practice2 => '실전문제 2',
  };
  String get purpose => switch (this) {
    AssessmentMode.ox => '문장 전체를 읽고 옳고 그름을 판단해요',
    AssessmentMode.practice1 => '배운 원리를 자료에 적용해요',
    AssessmentMode.practice2 => '처음 보는 자료로 근거를 찾아요',
  };
}

class AssessmentItem {
  const AssessmentItem({
    required this.id,
    required this.prompt,
    required this.explanation,
    this.clauses = const [],
    this.falseClause,
    this.correction,
    this.options = const [],
    this.correctOption,
    this.material,
    this.wholeStatementOx = false,
    this.optionFeedback = const [],
    this.hint,
    this.wideMaterial = false,
    this.statementContext,
    this.phraseChoices = const [],
    this.falsePhrase,
    this.canonicalSource,
  });

  final String id, prompt, explanation;
  final String? statementContext;

  String get promptWithContext =>
      statementContext == null ? prompt : '$statementContext\n$prompt';
  final List<String> clauses, options;
  final int? falseClause, correctOption;
  final String? correction;
  final WidgetBuilder? material;
  final bool wholeStatementOx, wideMaterial;
  final List<String> optionFeedback;
  final String? hint;

  /// O/X에서 X를 고른 뒤 고를 「문장 속 틀린 부분」(정보 학습소 구절 방식).
  /// 비어 있으면 기존처럼 문장 단위로 고른다.
  final List<String> phraseChoices;

  /// [phraseChoices] 중 틀린 부분의 위치(0부터). 맞는 문장이면 null.
  final int? falsePhrase;

  /// Original authoring order when a caller permutes options for presentation.
  final AssessmentItem? canonicalSource;

  bool get isTrue => falseClause == null;

  bool get choosesPhrase => phraseChoices.isNotEmpty;

  List<String> get sentences =>
      prompt.split(RegExp(r'(?<=[.!?。！？])\s+')).map((s) => s.trim()).toList();

  // Keep the original marker for authoring; resolve it to a complete sentence.
  int? get falseSentence {
    final index = falseClause;
    if (wholeStatementOx ||
        index == null ||
        index < 0 ||
        index >= clauses.length ||
        clauses.join(' ') != prompt) {
      return null;
    }
    final start = index == 0 ? 0 : clauses.take(index).join(' ').length + 1;
    final end = start + clauses[index].length;
    var offset = 0;
    for (final (i, sentence) in sentences.indexed) {
      final at = prompt.indexOf(sentence, offset);
      if (at < 0) return null;
      offset = at + sentence.length;
      if (start >= at && end <= offset) return i;
    }
    return null;
  }

  bool get canChooseSentence =>
      !choosesPhrase &&
      !wholeStatementOx &&
      sentences.length > 1 &&
      (isTrue || falseSentence != null);

  /// X를 고른 뒤 틀린 부분(문장 또는 구절)을 한 번 더 고르는가.
  bool get asksWhichPart => canChooseSentence || choosesPhrase;

  List<String> get partChoices => choosesPhrase ? phraseChoices : sentences;

  int? get falsePart => choosesPhrase ? falsePhrase : falseSentence;
}

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.unit,
    required this.mode,
    required this.items,
    this.heading,
    this.timeLimit,
    this.onCompleted,
    this.subjectAccent,
    this.subjectBadge,
    this.deferExplanation,
    this.onSubmitted,
    this.exitLabel,
    this.wrongNoteSubject,
  }) : assert(items.length > 0);

  final String unit;
  final String? heading;
  final Duration? timeLimit;
  final void Function(int correct, int total)? onCompleted;
  final AssessmentMode mode;
  final List<AssessmentItem> items;

  /// 과목 포인트 색(진행 막대 · 탭 밑줄 · 배지 · 다음 버튼). 기본은 과학.
  final Color? subjectAccent;

  /// 상단 과목 배지(예: '정보'). null이면 숨긴다.
  final String? subjectBadge;

  /// 해설을 제출 후에만 보여 줄지. null이면 제한시간이 있을 때만 미룬다.
  final bool? deferExplanation;

  /// 결과 화면에서 기다렸다 보여 줄 저장 · 보상 안내. null을 돌려주면 기본 문구.
  final Future<String?> Function(int correct, int total)? onSubmitted;

  /// 결과 화면 아래 돌아가기 버튼 글자. null이면 버튼을 두지 않는다.
  final String? exitLabel;
  final String? wrongNoteSubject;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

typedef _AssessmentAnswer = ({bool ok, String label, int? choice, int? part});

class _AssessmentScreenState extends State<AssessmentScreen>
    with SingleTickerProviderStateMixin {
  static const _ink = PaperTokens.ink;
  static const _muted = PaperTokens.inkMuted;
  static const _line = PaperTokens.border;
  static const _card = PaperTokens.card;

  late final List<_AssessmentAnswer?> _answers = List.filled(
    widget.items.length,
    null,
  );
  final _scroll = ScrollController();
  final _questionScroll = ScrollController();
  final _noteMaterialKey = GlobalKey();
  int _index = 0;
  int? _armed, _phrase;
  bool _pickSentence = false, _done = false;
  bool _questionOpen = true;
  int _tab = 0; // 0 보기 · 1 해설
  int _attempt = 0;
  double _scale = PaperTextScale.normal;
  int? _revealFor;
  late final AnimationController _reveal =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      )..addStatusListener((status) {
        if (status != AnimationStatus.completed || !mounted) return;
        if (_revealFor == _index && _locked && _canExplain) {
          setState(() => _tab = 1);
          if (_scroll.hasClients) _scroll.jumpTo(0);
        }
      });

  AssessmentItem get _item => widget.items[_index];
  bool get _isOx => widget.mode == AssessmentMode.ox;
  bool get _locked => _answers[_index] != null;
  bool get _defer => widget.deferExplanation ?? widget.timeLimit != null;
  bool get _canExplain => _locked && !_defer;
  Color get _accent => widget.subjectAccent ?? PaperTokens.scienceAccent;

  List<_AssessmentAnswer> get _results => [
    for (final a in _answers)
      a ?? (ok: false, label: '미응답', choice: null, part: null),
  ];

  Timer? _countdown;
  int _remaining = 0;
  bool _timedOut = false;
  Future<String?>? _submission;

  @override
  void initState() {
    super.initState();
    unawaited(
      PaperTextScale.load().then((value) {
        if (mounted && value != _scale) setState(() => _scale = value);
      }),
    );
    final limit = widget.timeLimit;
    if (limit == null) return;
    final end = DateTime.now().add(limit);
    _remaining = limit.inSeconds;
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      final elapsed = (end.difference(DateTime.now()).inMilliseconds / 1000)
          .ceil();
      final remaining = limit.inSeconds - timer.tick;
      setState(() {
        _remaining = (elapsed < remaining ? elapsed : remaining).clamp(
          0,
          limit.inSeconds,
        );
        if (_remaining > 0) return;
        timer.cancel();
        _timedOut = _done = true;
      });
      if (_done) _reportCompletion();
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _reveal.dispose();
    _scroll.dispose();
    _questionScroll.dispose();
    super.dispose();
  }

  void _setScale(double value) {
    setState(() => _scale = PaperTextScale.sanitize(value));
    unawaited(PaperTextScale.save(_scale));
  }

  void _complete(bool ok, String label, {int? choice, int? part}) {
    if (_locked) return;
    _answers[_index] = (ok: ok, label: label, choice: choice, part: part);
    _attempt++;
    if (!ok && widget.wrongNoteSubject != null) {
      unawaited(_saveWrong(widget.wrongNoteSubject!, _item.canonicalSource ?? _item));
    }
    if (!_defer) {
      _revealFor = _index;
      _reveal.forward(from: 0);
    }
  }

  Future<void> _saveWrong(String subject, AssessmentItem item) async {
    try {
      final parts =
          _isOx &&
          item.asksWhichPart &&
          (item.isTrue || item.falsePart != null);
      final options = _isOx
          ? [
              'O · 맞는 문장',
              if (parts)
                ...item.partChoices.map((part) => 'X · $part')
              else
                'X · 틀린 문장',
            ]
          : item.options;
      final answer = _isOx
          ? (item.isTrue ? 0 : (parts ? item.falsePart! + 1 : 1))
          : item.correctOption;
      if (answer == null || answer < 0 || answer >= options.length) return;
      final unit = widget.unit;
      final material = item.material == null
          ? null
          : await studyWrongMaterial(_noteMaterialKey);
      final store = await StudyWrongNoteStore.open();
      await store.wrong(subject, {
        'id': item.id,
        'unit': unit,
        'prompt': item.promptWithContext,
        'options': options,
        'answer': answer,
        'explanation': [
          item.explanation,
          if (item.correction case final correction?) '바르게 고치면: $correction',
        ].join('\n'),
        'needsMaterial': item.material != null,
        'material': material,
      });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('이 문항의 오답 기록을 저장하지 못했어요.')),
        );
    }
  }

  void _choose(int index) {
    if (_locked) return;
    setState(() {
      if (_armed != index) {
        _armed = index;
        return;
      }
      if (!_isOx) {
        _complete(
          index == _item.correctOption,
          _item.options[index],
          choice: index,
        );
      } else if (index == 0) {
        _complete(
          _item.isTrue,
          _item.canChooseSentence ? 'O · 모두 맞음' : 'O · 맞는 문장',
          choice: 0,
        );
      } else if (!_item.asksWhichPart) {
        _complete(!_item.isTrue, 'X · 틀린 문장', choice: 1);
      } else {
        _pickSentence = true;
        _phrase = null;
      }
    });
  }

  void _chooseSentence(int index) {
    if (_locked) return;
    setState(() {
      if (_phrase != index) {
        _phrase = index;
        return;
      }
      _complete(
        !_item.isTrue && _item.falsePart == index,
        'X · ${_item.partChoices[index]}',
        choice: 1,
        part: index,
      );
    });
  }

  bool _reported = false;

  void _reportCompletion() {
    if (_reported) return;
    _reported = true;
    final correct = _results.where((result) => result.ok).length;
    widget.onCompleted?.call(correct, widget.items.length);
    if (widget.onSubmitted case final submit?) {
      setState(() {
        _submission = Future.sync(() => submit(correct, widget.items.length));
      });
    }
  }

  void _goTo(int index) {
    _reveal.stop();
    _index = index;
    final answer = _answers[index];
    _armed = answer?.choice;
    _phrase = answer?.part;
    _pickSentence = answer?.part != null;
    _tab = answer != null && !_defer ? 1 : 0;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (_questionScroll.hasClients) _questionScroll.jumpTo(0);
  }

  void _next() {
    if (!_locked) return;
    setState(() {
      if (_index + 1 == widget.items.length) {
        _done = true;
        _countdown?.cancel();
        _reveal.stop();
      } else {
        _goTo(_index + 1);
      }
    });
    if (_done) _reportCompletion();
  }

  void _previous() {
    if (_index == 0) return;
    setState(() => _goTo(_index - 1));
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: PaperTheme.of(context, accent: _accent),
    child: Builder(builder: _scaffold),
  );

  Widget _scaffold(BuildContext context) {
    final media = MediaQuery.of(context);
    final scaled = media.copyWith(
      textScaler: TextScaler.linear(media.textScaler.scale(1) * _scale),
    );
    final wideBar = media.size.width >= 600;
    return Scaffold(
      backgroundColor: PaperTokens.bg,
      appBar: AppBar(
        title: Text(
          widget.heading ?? widget.mode.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (widget.subjectBadge case final badge? when wideBar)
            Center(child: _badge(badge)),
          PaperTextScaleButtons(value: _scale, onChanged: _setScale),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _done
            ? MediaQuery(data: scaled, child: _summary())
            : Column(
                children: [
                  _progress(showNavigation: !_isOx),
                  Expanded(
                    child: MediaQuery(
                      data: scaled,
                      child: LayoutBuilder(builder: _layout),
                    ),
                  ),
                  if (_isOx) _footer(),
                ],
              ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints box) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final wide = box.maxWidth >= 840 && textScale <= 1.5;
    if (wide) {
      final left = _item.wideMaterial ? 55 : 50;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: left,
            child: SingleChildScrollView(
              key: const ValueKey('assessment-question-pane'),
              controller: _questionScroll,
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _questionContent(),
              ),
            ),
          ),
          const VerticalDivider(width: 1, color: PaperTokens.divider),
          Expanded(flex: 100 - left, child: _answerPane()),
        ],
      );
    }
    if (box.maxHeight < 460) {
      // 가로 폰처럼 낮은 화면: 문제 → 탭 → 내용을 한 줄로 스크롤한다.
      return ResponseFeedbackLayer(
        outcome: _outcome,
        attempt: _attempt,
        stampSize: 52,
        child: ListView(
          key: const ValueKey('assessment-scroll'),
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          children: [
            ..._questionContent(),
            const SizedBox(height: 10),
            _tabs(),
            const SizedBox(height: 10),
            ..._tabContent(),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: PaperTokens.subtleSurface,
            border: Border(bottom: BorderSide(color: PaperTokens.divider)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                key: const ValueKey('assessment-question-toggle'),
                onTap: () => setState(() => _questionOpen = !_questionOpen),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '문항 ${_index + 1} · 문제와 자료',
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        _questionOpen ? '접기' : '펼치기',
                        style: const TextStyle(color: _muted, fontSize: 13),
                      ),
                      Icon(
                        _questionOpen ? Icons.expand_less : Icons.expand_more,
                        color: _muted,
                      ),
                    ],
                  ),
                ),
              ),
              if (_questionOpen)
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * .4),
                  child: SingleChildScrollView(
                    key: const ValueKey('assessment-question-pane'),
                    controller: _questionScroll,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _questionContent(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: _answerPane()),
      ],
    );
  }

  ResponseOutcome? get _outcome {
    final answer = _answers[_index];
    if (answer == null || _defer) return null;
    return ResponseOutcome(
      verdict: answer.ok ? ResponseVerdict.correct : ResponseVerdict.wrong,
      mark: answer.ok ? ResponseMark.circle : ResponseMark.slash,
      feedback: '',
      next: ResponseNext.proceed,
      tries: answer.ok ? 0 : 1,
      streak: 0,
    );
  }

  Widget _answerPane() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: _tabs(),
      ),
      Expanded(
        child: ResponseFeedbackLayer(
          outcome: _outcome,
          attempt: _attempt,
          stampSize: 52,
          child: ListView(
            key: const ValueKey('assessment-scroll'),
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: _tabContent(),
          ),
        ),
      ),
    ],
  );

  List<Widget> _tabContent() =>
      _tab == 1 && _canExplain ? _explainContent() : _choiceContent();

  Widget _tabs() {
    Widget tab(int i, String label, {required bool enabled}) {
      final active = _tab == i;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          enabled: enabled,
          child: InkWell(
            key: ValueKey(
              i == 0 ? 'assessment-tab-choices' : 'assessment-tab-explain',
            ),
            borderRadius: BorderRadius.circular(10),
            onTap: enabled && !active ? () => setState(() => _tab = i) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              constraints: const BoxConstraints(minHeight: 46),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: active ? _card : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  bottom: BorderSide(
                    color: active ? _accent : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!enabled) ...[
                    const Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: PaperTokens.inkDisabled,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: !enabled
                            ? PaperTokens.inkDisabled
                            : active
                            ? _ink
                            : _muted,
                        fontSize: 16,
                        fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('assessment-tabs'),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: PaperTokens.tableHeader,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          tab(0, '보기', enabled: true),
          const SizedBox(width: 3),
          tab(1, _defer ? '해설 · 제출 후' : '해설', enabled: _canExplain),
        ],
      ),
    );
  }

  Widget _badge(String label) => Container(
    key: const ValueKey('assessment-subject-badge'),
    margin: const EdgeInsets.symmetric(horizontal: 4),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _accent, width: 1.5),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: _accent,
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  Widget _progress({required bool showNavigation}) {
    final answered = _answers.where((a) => a != null).length;
    final unit = Text(
      widget.unit,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
    );
    final counter = Text(
      '${_index + 1} / ${widget.items.length}',
      key: const ValueKey('assessment-progress-label'),
      style: const TextStyle(color: _ink, fontWeight: FontWeight.w900),
    );
    final timer = widget.timeLimit == null
        ? null
        : Text(
            '남은 시간 ${_remaining ~/ 60}:${(_remaining % 60).toString().padLeft(2, '0')}',
            key: const ValueKey('assessment-timer'),
            style: TextStyle(
              color: _remaining <= 30 ? PaperTokens.wrongInk : _ink,
              fontWeight: FontWeight.w800,
            ),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: LayoutBuilder(
        builder: (context, box) {
          final largeText = MediaQuery.textScalerOf(context).scale(14) > 22;
          final compact = box.maxWidth < 520;
          final split =
              showNavigation &&
              box.maxWidth < 460 &&
              (timer != null || largeText);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (split)
                Row(
                  children: [
                    Expanded(child: unit),
                    if (timer != null) ...[const SizedBox(width: 8), timer],
                  ],
                ),
              Row(
                key: showNavigation
                    ? const ValueKey('assessment-top-navigation')
                    : null,
                children: [
                  Expanded(child: split ? const SizedBox.shrink() : unit),
                  if (!split && timer != null) ...[
                    const SizedBox(width: 8),
                    timer,
                    const SizedBox(width: 12),
                  ],
                  counter,
                  if (showNavigation) ...[
                    SizedBox(width: compact ? 8 : 12),
                    _navigationButtons(compact: compact),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: answered / widget.items.length,
                  color: _accent,
                  backgroundColor: PaperTokens.divider,
                  minHeight: 5,
                  semanticsLabel: '응답 진행',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _questionContent() => [
    _panel(
      key: const ValueKey('assessment-question'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '문항 ${_index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _eyebrow(_isOx ? '문장 판단' : widget.mode.purpose)),
            ],
          ),
          const SizedBox(height: 10),
          if (_isOx && _item.canChooseSentence) ...[
            const Text(
              '다음 문장 중 틀린 문장이 있나요?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            const SizedBox(height: 10),
            if (_item.statementContext case final situation?) ...[
              Text(
                situation,
                key: const ValueKey('assessment-statement-context'),
                style: const TextStyle(fontSize: 17, height: 1.45, color: _ink),
              ),
              const SizedBox(height: 10),
            ],
            for (final (i, sentence) in _item.sentences.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${i + 1}. $sentence',
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.45,
                    color: _ink,
                  ),
                ),
              ),
          ] else ...[
            if (_isOx) ...[
              const Text(
                '다음 문장은 옳은가요, 틀린가요?',
                style: TextStyle(fontSize: 16, color: _muted),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              _item.prompt,
              style: const TextStyle(
                fontSize: 20,
                height: 1.45,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ],
        ],
      ),
    ),
    if (_item.material case final material?) ...[
      const SizedBox(height: 10),
      RepaintBoundary(key: _noteMaterialKey, child: _material(material)),
    ],
  ];

  PaperChoiceState _optionState(int i) {
    final answer = _answers[_index];
    if (answer == null) {
      return _armed == i ? PaperChoiceState.selected : PaperChoiceState.idle;
    }
    if (_defer) {
      return answer.choice == i
          ? PaperChoiceState.recorded
          : PaperChoiceState.idle;
    }
    final right = _isOx ? (i == 0) == _item.isTrue : i == _item.correctOption;
    if (right) return PaperChoiceState.correct;
    if (answer.choice == i) return PaperChoiceState.wrong;
    return PaperChoiceState.idle;
  }

  PaperChoiceState _partState(int i) {
    final answer = _answers[_index];
    if (answer == null) {
      return _phrase == i ? PaperChoiceState.selected : PaperChoiceState.idle;
    }
    if (_defer) {
      return answer.part == i
          ? PaperChoiceState.recorded
          : PaperChoiceState.idle;
    }
    if (!_item.isTrue && _item.falsePart == i) return PaperChoiceState.correct;
    if (answer.part == i) return PaperChoiceState.wrong;
    return PaperChoiceState.idle;
  }

  List<Widget> _choiceContent() {
    final answer = _answers[_index];
    final showParts = _pickSentence || answer?.part != null;
    return [
      if (_isOx)
        _eyebrow('판정 · O/X 고르기')
      else
        Wrap(
          spacing: 10,
          runSpacing: 3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _eyebrow('보기 · 답안 선택'),
            if (!_locked)
              const Text(
                '같은 보기를 한 번 더 누르면 확정돼요.',
                key: ValueKey('assessment-status'),
                style: TextStyle(color: _muted, fontSize: 12, height: 1.25),
              ),
          ],
        ),
      const SizedBox(height: 8),
      if (_isOx) ...[
        Row(
          children: [
            for (var i = 0; i < 2; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _oxCard(
                  i,
                  onTap: _locked || _pickSentence ? null : () => _choose(i),
                ),
              ),
            ],
          ],
        ),
        if (showParts) ...[
          const SizedBox(height: 12),
          _eyebrow(
            _item.choosesPhrase ? '문장 속 틀린 부분을 고르세요.' : '다음 문장 중 틀린 문장을 고르세요.',
          ),
          const SizedBox(height: 4),
          for (final (i, part) in _item.partChoices.indexed)
            _tile(
              id: _item.choosesPhrase
                  ? 'assessment-phrase-$i'
                  : 'assessment-sentence-$i',
              marker: '${i + 1}',
              text: part,
              state: _partState(i),
              onTap: _locked ? null : () => _chooseSentence(i),
            ),
        ],
      ] else
        for (var i = 0; i < _item.options.length; i++)
          _tile(
            id: 'assessment-choice-$i',
            marker: '${i + 1}',
            text: _item.options[i],
            state: _optionState(i),
            onTap: _locked ? null : () => _choose(i),
          ),
      if (_item.hint case final String hint
          when hint.trim().isNotEmpty &&
              !_locked &&
              widget.timeLimit == null) ...[
        const SizedBox(height: 10),
        _panel(
          child: ExpansionTile(
            key: ValueKey('assessment-hint-${_item.id}'),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            leading: const Icon(Icons.lightbulb_outline, color: _muted),
            title: const Text(
              '힌트 보기',
              style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
            ),
            expandedAlignment: Alignment.centerLeft,
            children: [
              Text(hint, style: const TextStyle(color: _ink, height: 1.45)),
            ],
          ),
        ),
      ],
      if (_canExplain) ...[
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: const ValueKey('assessment-open-explain'),
            onPressed: () => setState(() => _tab = 1),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('해설 보기'),
          ),
        ),
      ] else if (_locked && _defer) ...[
        const SizedBox(height: 10),
        Text(
          '답안을 기록했어요. 정답과 해설은 제출한 뒤 결과에서 볼 수 있어요.',
          style: const TextStyle(color: _muted, height: 1.4),
        ),
      ],
    ];
  }

  List<Widget> _explainContent() {
    final answer = _answers[_index];
    if (answer == null) return const [];
    return [_feedback(_item, answer)];
  }

  Widget _material(WidgetBuilder build) => _panel(
    key: const ValueKey('assessment-material'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _eyebrow('자료'),
        const SizedBox(height: 8),
        DefaultTextStyle.merge(
          style: const TextStyle(color: _ink, height: 1.45),
          child: Builder(builder: build),
        ),
      ],
    ),
  );

  Widget _eyebrow(String value) => Text(
    value,
    style: const TextStyle(
      color: PaperTokens.selectedInk,
      fontSize: 15,
      fontWeight: FontWeight.w900,
    ),
  );

  Widget _panel({Key? key, required Widget child, Color? fill, Color? edge}) =>
      Container(
        key: key,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: fill ?? _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: edge ?? _line),
        ),
        child: child,
      );

  Widget _chip(PaperChoiceState state) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: state.edge),
    ),
    child: Text(
      state.chip!,
      style: TextStyle(
        color: state.tone,
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    ),
  );

  Widget _oxCard(int i, {required VoidCallback? onTap}) {
    final state = _optionState(i);
    final active = state != PaperChoiceState.idle;
    final label = i == 0
        ? (_item.canChooseSentence ? '모두 맞음' : '맞는 문장')
        : (_item.asksWhichPart ? '틀린 부분 있음' : '틀린 문장');
    return Semantics(
      button: true,
      selected: state == PaperChoiceState.selected,
      enabled: onTap != null,
      child: Material(
        color: state.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: state.edge, width: active ? 2 : 1),
        ),
        child: InkWell(
          key: ValueKey('assessment-choice-$i'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    i == 0 ? 'O' : 'X',
                    style: TextStyle(
                      color: active ? state.tone : _ink,
                      fontSize: 44,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (state.chip != null) ...[
                    const SizedBox(height: 6),
                    _chip(state),
                  ],
                  if (state == PaperChoiceState.selected && !_pickSentence)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        '한 번 더 누르면 확정돼요',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required String id,
    required String marker,
    required String text,
    required PaperChoiceState state,
    required VoidCallback? onTap,
  }) {
    final active = state != PaperChoiceState.idle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Semantics(
        button: true,
        selected: state == PaperChoiceState.selected,
        enabled: onTap != null,
        child: Material(
          color: state.fill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
            side: BorderSide(color: state.edge, width: active ? 2 : 1),
          ),
          child: InkWell(
            key: ValueKey(id),
            borderRadius: BorderRadius.circular(13),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 30),
                      decoration: BoxDecoration(
                        color: active ? state.edge : PaperTokens.tableHeader,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 3,
                        horizontal: 5,
                      ),
                      child: Text(
                        marker,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: active ? Colors.white : _ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            text,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 17,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (state == PaperChoiceState.selected)
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Text(
                                '한 번 더 누르면 확정돼요',
                                style: TextStyle(color: _muted, fontSize: 13),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (state.chip != null) ...[
                      const SizedBox(width: 8),
                      _chip(state),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navigationButtons({bool compact = false}) {
    final last = _index + 1 == widget.items.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          key: const ValueKey('assessment-prev'),
          style: compact
              ? OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(50, 44),
                )
              : null,
          onPressed: _index > 0 ? _previous : null,
          child: const Text('이전'),
        ),
        SizedBox(width: compact ? 4 : 8),
        FilledButton(
          key: const ValueKey('assessment-next'),
          style: FilledButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: _accent,
            disabledForegroundColor: _muted,
            disabledBackgroundColor: PaperTokens.tableHeader,
            padding: compact
                ? const EdgeInsets.symmetric(horizontal: 10)
                : null,
            minimumSize: compact ? const Size(62, 44) : const Size(96, 48),
          ),
          onPressed: _locked ? _next : null,
          child: Text(last ? '결과 보기' : '다음'),
        ),
      ],
    );
  }

  Widget _footer() {
    final status = Text(
      _locked
          ? (_defer ? '답안 기록 완료 · 정답과 해설은 제출 후에 봐요.' : '해설을 확인하고 다음 문항으로 가요.')
          : _pickSentence
          ? '틀린 부분을 고르고 같은 보기를 한 번 더 누르세요.'
          : '같은 보기를 한 번 더 누르면 확정돼요.',
      key: const ValueKey('assessment-status'),
      style: const TextStyle(color: _muted, height: 1.25),
    );
    final buttons = Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (_pickSentence && !_locked)
          TextButton(
            key: const ValueKey('assessment-ox-reset'),
            onPressed: () => setState(() {
              _pickSentence = false;
              _armed = _phrase = null;
            }),
            child: const Text('O/X 다시 선택'),
          ),
        _navigationButtons(),
      ],
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: _card,
        border: Border(top: BorderSide(color: PaperTokens.divider)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth < 520
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [status, const SizedBox(height: 6), buttons],
                )
              : Row(
                  children: [
                    Expanded(child: status),
                    const SizedBox(width: 10),
                    buttons,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _fact(String text, {Color color = _ink, bool strong = false}) =>
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            height: 1.45,
            fontWeight: strong ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      );

  Widget _feedback(AssessmentItem item, _AssessmentAnswer answer) {
    final tone = answer.ok ? PaperTokens.correctInk : PaperTokens.wrongInk;
    final chosen = answer.choice;
    final perChoice =
        !_isOx && item.options.isNotEmpty && item.correctOption != null;
    return Column(
      key: const ValueKey('assessment-feedback'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          fill: answer.ok ? PaperTokens.correctBg : PaperTokens.wrongBg,
          edge: answer.ok ? PaperTokens.correctBorder : PaperTokens.wrongBorder,
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      answer.ok ? Icons.check_circle : Icons.cancel,
                      color: tone,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        answer.ok ? '정답이에요 ✓' : '오답이에요 ✕',
                        style: TextStyle(
                          color: tone,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _fact('내 답: ${answer.label}', strong: true),
                _fact(
                  _isOx
                      ? '판정: ${item.isTrue ? 'O · 맞는 문장' : 'X · 틀린 문장'}'
                      : '정답: ${item.correctOption! + 1}. ${item.options[item.correctOption!]}',
                  color: PaperTokens.correctInk,
                  strong: true,
                ),
                if (_isOx &&
                    item.canChooseSentence &&
                    item.falseSentence != null)
                  _fact('고칠 문장: ${item.sentences[item.falseSentence!]}'),
                if (_isOx &&
                    item.choosesPhrase &&
                    !item.isTrue &&
                    item.falsePhrase != null)
                  _fact('고칠 부분: ${item.phraseChoices[item.falsePhrase!]}'),
                if (item.correction case final correction?)
                  _fact('바르게 고치면: $correction', strong: true),
              ],
            ),
          ),
        ),
        if (perChoice) ...[
          const SizedBox(height: 10),
          _panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _eyebrow('보기별 확인'),
                for (final (i, option) in item.options.indexed)
                  _choiceReview(item, i, option, chosen),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _eyebrow('핵심 정리 · 호롱이 해설'),
              const SizedBox(height: 6),
              Text(
                item.explanation,
                style: const TextStyle(color: _ink, height: 1.5, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _choiceReview(AssessmentItem item, int i, String option, int? chosen) {
    final right = i == item.correctOption;
    final mine = i == chosen;
    final state = right
        ? PaperChoiceState.correct
        : mine
        ? PaperChoiceState.wrong
        : PaperChoiceState.idle;
    final note = item.optionFeedback.length == item.options.length
        ? item.optionFeedback[i]
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              right ? '✓' : (mine ? '✕' : '${i + 1}'),
              style: TextStyle(
                color: state.tone,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1}. $option',
                  style: TextStyle(
                    color: right || mine ? state.tone : _ink,
                    fontWeight: right || mine
                        ? FontWeight.w800
                        : FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                if (note != null && note.trim().isNotEmpty)
                  Text(
                    note,
                    style: const TextStyle(color: _muted, height: 1.4),
                  ),
              ],
            ),
          ),
          if (state.chip != null) _chip(state),
        ],
      ),
    );
  }

  Widget _review(AssessmentItem item, _AssessmentAnswer answer) =>
      LayoutBuilder(
        builder: (context, box) {
          final source = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _panel(
                child: Text(
                  item.promptWithContext,
                  style: const TextStyle(color: _ink, height: 1.45),
                ),
              ),
              if (item.material case final material?) ...[
                const SizedBox(height: 8),
                _material(material),
              ],
            ],
          );
          final response = _feedback(item, answer);
          return box.maxWidth < 810
              ? Column(children: [source, const SizedBox(height: 8), response])
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: item.wideMaterial ? 55 : 50, child: source),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: item.wideMaterial ? 45 : 50,
                      child: response,
                    ),
                  ],
                );
        },
      );

  Widget _summary() {
    final results = _results;
    final correct = results.where((r) => r.ok).length;
    return ListView(
      key: const ValueKey('assessment-result'),
      padding: const EdgeInsets.all(16),
      children: [
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _eyebrow(_timedOut ? '제한시간 종료 · 자동 제출' : '학습 결과'),
              Text(
                '$correct / ${widget.items.length}',
                style: TextStyle(
                  color: _accent,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                '문항을 펼쳐 처음 판단과 해설을 비교해요.',
                style: TextStyle(color: _muted),
              ),
              if (_submission case final submission?)
                FutureBuilder<String?>(
                  future: submission,
                  builder: (_, result) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      result.hasError
                          ? '진도 또는 보상을 저장하지 못했어요.'
                          : result.connectionState != ConnectionState.done
                          ? '결과 저장 중…'
                          : result.data ?? '학습 기록을 저장했어요.',
                      key: const ValueKey('assessment-submit-status'),
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < widget.items.length; i++)
          Card(
            child: ExpansionTile(
              key: ValueKey('assessment-review-$i'),
              initiallyExpanded: false,
              leading: Icon(
                results[i].ok ? Icons.check_circle : Icons.cancel,
                color: results[i].ok
                    ? PaperTokens.correctInk
                    : PaperTokens.wrongInk,
              ),
              title: Text(
                '${i + 1}번 · ${results[i].ok ? '맞음' : '오답'}',
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              childrenPadding: const EdgeInsets.all(12),
              children: [_review(widget.items[i], results[i])],
            ),
          ),
        if (widget.exitLabel case final exit?) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              key: const ValueKey('assessment-exit'),
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(exit),
            ),
          ),
        ],
      ],
    );
  }
}
