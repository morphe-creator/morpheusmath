import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/science_wrong_note.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_popup.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_practice_book.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 한 문제씩 풀고, 끝나면 점수와 틀린 문항 해설을 보여 준다.
class CurriculumExamSessionScreen extends StatefulWidget {
  const CurriculumExamSessionScreen({super.key, required this.args});

  final CurriculumExamSessionArgs args;

  @override
  State<CurriculumExamSessionScreen> createState() =>
      _CurriculumExamSessionScreenState();
}

class _CurriculumExamSessionScreenState
    extends State<CurriculumExamSessionScreen> {
  var _index = 0;
  int? _selected;
  var _answered = false;
  var _showResult = false;
  late final List<int?> _answers;
  Timer? _examTimer;
  int? _secondsLeft;
  var _timedOut = false;

  CurriculumExamSessionArgs get _args => widget.args;
  List<SciencePredictItem> get _items => _args.items;
  bool get _paper => _args.theme == CurriculumExamTheme.paper;

  Color get _scaffold => _paper
      ? SocialStudyChrome.paper
      : _args.theme == CurriculumExamTheme.cosmic
      ? LabChrome.navyDeep
      : const Color(0xFF120C08);

  Color get _titleColor => _paper ? SocialStudyChrome.ink : Colors.white;

  Color get _bodyColor =>
      _paper ? SocialStudyChrome.inkSoft : Colors.white.withValues(alpha: 0.78);

  @override
  void initState() {
    super.initState();
    _answers = List<int?>.filled(_items.length, null);
    final limit = _args.timeLimit?.inSeconds;
    if (_items.isNotEmpty && limit != null && limit > 0) {
      _secondsLeft = limit;
      _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _showResult) {
          timer.cancel();
          return;
        }
        final remaining = limit - timer.tick;
        if (remaining <= 0) {
          _secondsLeft = 0;
          _timedOut = true;
          _openResult();
        } else {
          setState(() => _secondsLeft = remaining);
        }
      });
    }
  }

  @override
  void dispose() {
    _examTimer?.cancel();
    super.dispose();
  }

  String get _clockLabel {
    final seconds = _secondsLeft ?? 0;
    final part = (seconds % 60).toString().padLeft(2, '0');
    return '남은 시간 ${seconds ~/ 60}:$part';
  }

  int get _correctCount {
    var n = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_answers[i] != null && _answers[i] == _items[i].correctIndex) n++;
    }
    return n;
  }

  List<int> get _wrongIndexes => [
    for (var i = 0; i < _items.length; i++)
      if (_answers[i] != _items[i].correctIndex) i,
  ];

  void _select(int choice) {
    if (_answered) return;
    setState(() {
      _selected = choice;
      _answered = true;
      _answers[_index] = choice;
    });
  }

  void _prev() {
    if (_index <= 0) return;
    setState(() {
      _index -= 1;
      _selected = _answers[_index];
      _answered = _selected != null;
    });
  }

  void _next() {
    if (_index >= _items.length - 1) {
      _openResult();
      return;
    }
    setState(() {
      _index += 1;
      _selected = _answers[_index];
      _answered = _selected != null;
    });
  }

  var _finishedNotified = false;

  void _openResult() {
    if (_showResult) return;
    _examTimer?.cancel();
    setState(() => _showResult = true);
    if (_finishedNotified) return;
    _finishedNotified = true;
    _args.onFinished?.call(_items, List<int?>.of(_answers));
    if (_args.wrongNoteSubjectOf != null) unawaited(_saveWrong());
  }

  Future<void> _saveWrong() async {
    final args = _args;
    final answers = List<int?>.of(_answers);
    try {
      for (final (index, item) in args.items.indexed) {
        final subject = args.wrongNoteSubjectOf?.call(item);
        if (subject == null || answers[index] == null || answers[index] == item.correctIndex) continue;
        await savePredictWrong(subject, item.id.split('-').take(2).join('-'), item,
          extraFigure: args.reviewFigureAssets[item.id]);
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('오답 기록을 저장하지 못했어요.')),
      );
    }
  }

  void _goMap() => context.go(_args.mapRoute);

  void _goSetup() {
    final setup = _args.setupExtra;
    if (setup != null) {
      context.go(AppRoutes.curriculumExam, extra: setup);
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_args.mapRoute);
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_args.mapRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _items.isEmpty
        ? '모의시험'
        : _showResult
        ? '${_args.titleKo} 결과'
        : _args.titleKo;
    final subtitle = _items.isEmpty
        ? '출제된 문항이 없어요.'
        : _showResult
        ? (_timedOut ? '제한 시간이 끝났어요. 점수와 해설을 확인하세요.' : '점수와 틀린 문항의 해설입니다.')
        : '한 문제씩 풀고, 끝나면 점수와 해설을 봅니다.';
    final backdrop = _args.backdropAsset;

    return Scaffold(
      backgroundColor: _scaffold,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (backdrop != null && backdrop.isNotEmpty)
            Positioned.fill(
              child: Image.asset(
                backdrop,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    ColoredBox(color: _scaffold),
              ),
            ),
          if (!_paper)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xDD120C08),
                      Color(0xA6120C08),
                      Color(0xE6120C08),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _goBack,
                        icon: const Icon(Icons.arrow_back_rounded),
                        color: _titleColor,
                        style: IconButton.styleFrom(
                          backgroundColor: _paper
                              ? SocialStudyChrome.paperCard
                              : Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _titleColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _bodyColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: _items.isEmpty
                      ? Center(
                          child: Text(
                            '출제된 문항이 없어요.',
                            style: TextStyle(
                              color: _titleColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      : _showResult
                      ? _result()
                      : _question(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _question() {
    final total = _items.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Text(
            '${_index + 1} / $total',
            key: const ValueKey('curriculum-exam-progress'),
            style: TextStyle(
              color: _args.accent,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ),
        if (_secondsLeft != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              _clockLabel,
              key: const ValueKey('range-mock-clock'),
              style: TextStyle(color: _titleColor, fontWeight: FontWeight.w700),
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: SciencePracticeBook(
              title:
                  _args.revealAnswersDuringExam && !_args.showItemReviewDetails
                  ? '모의시험'
                  : _args.titleKo,
              items: _items,
              itemIndex: _index,
              selected: _selected,
              answered: _answered,
              revealAnswers: _args.revealAnswersDuringExam,
              choicesInSecondPane: _args.showItemReviewDetails,
              onSelect: _select,
              onPrev: _index > 0 ? _prev : () {},
              onNext: _answered ? _next : () {},
              onShowResult: _answered && _index == total - 1
                  ? () => _openResult()
                  : null,
              nextUnitLabel: '결과 보기',
            ),
          ),
        ),
      ],
    );
  }

  Widget _result() {
    final total = _items.length;
    final correct = _correctCount;
    final wrongs = _wrongIndexes;
    final percent = total == 0 ? 0 : ((correct * 100) / total).round();
    final cardColor = _paper
        ? SocialStudyChrome.paperCard
        : Colors.black.withValues(alpha: 0.45);
    final border = _paper
        ? SocialStudyChrome.line
        : LabChrome.cream.withValues(alpha: 0.45);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '점수 $correct / $total ($percent점)',
                    key: const ValueKey('curriculum-exam-score'),
                    style: TextStyle(
                      color: _args.accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    wrongs.isEmpty
                        ? '틀린 문제가 없어요.'
                        : '틀린 문제 ${wrongs.length}문항과 해설입니다.',
                    style: TextStyle(color: _bodyColor),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: wrongs.length,
            itemBuilder: (context, i) {
              final index = wrongs[i];
              final item = _items[index];
              final picked = _answers[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DecoratedBox(
                  key: ValueKey('curriculum-exam-wrong-${item.id}'),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${item.question}',
                          style: TextStyle(
                            color: _titleColor,
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                        if (item.hasPopupFigure) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ScienceFigureButton(
                              key: ValueKey(
                                'curriculum-exam-figure-${item.id}',
                              ),
                              asset: item.popupFigureAsset!,
                              caption: item.popupFigureCaption,
                              foreground: _titleColor,
                              border: border,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          '내가 고른 답: ${picked == null ? '없음' : item.choices[picked]}',
                          style: TextStyle(color: _bodyColor),
                        ),
                        Text(
                          '정답: ${item.choices[item.correctIndex]}',
                          style: TextStyle(
                            color: _args.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.why,
                          style: TextStyle(color: _bodyColor, height: 1.45),
                        ),
                        if (_args.showItemReviewDetails &&
                            picked != null &&
                            item.wrongReasons != null &&
                            picked < item.wrongReasons!.length &&
                            (item.wrongReasons![picked]?.isNotEmpty ??
                                false)) ...[
                          const SizedBox(height: 8),
                          Text(
                            '이 보기를 다시 볼까요? ${item.wrongReasons![picked]}',
                            style: TextStyle(color: _bodyColor, height: 1.45),
                          ),
                        ],
                        if (_args.reviewFigureAssets[item.id]
                            case final asset?) ...[
                          const SizedBox(height: 8),
                          ScienceFigureButton(
                            key: ValueKey(
                              'curriculum-exam-review-figure-${item.id}',
                            ),
                            asset: asset,
                            caption: '해설 그림',
                            foreground: _titleColor,
                            border: border,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _goMap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _paper
                        ? SocialStudyChrome.seal
                        : LabChrome.cream,
                    backgroundColor: _paper
                        ? SocialStudyChrome.paperCard
                        : Colors.black.withValues(alpha: 0.35),
                    side: BorderSide(color: border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    '학습 지도로',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _goSetup,
                  style: FilledButton.styleFrom(
                    backgroundColor: _paper
                        ? SocialStudyChrome.seal
                        : const Color(0xFF6D4C41),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: _args.accent),
                  ),
                  child: const Text(
                    '범위 다시 선택',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
