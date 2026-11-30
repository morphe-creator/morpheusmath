import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_philosopher_card.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 한 문항씩 푸는 사지선다. 다 풀면 결과 화면으로 바뀐다.
class StagedReadingQuizScreen extends StatefulWidget {
  const StagedReadingQuizScreen({
    super.key,
    required this.fieldId,
    required this.unitId,
  });

  final String fieldId;
  final String unitId;

  @override
  State<StagedReadingQuizScreen> createState() =>
      _StagedReadingQuizScreenState();
}

class _PreparedItem {
  _PreparedItem({
    required this.question,
    required this.choices,
    required this.answerIndex,
  });

  final StagedReadingQuestion question;
  final List<String> choices;
  final int answerIndex;
}

class _StagedReadingQuizScreenState extends State<StagedReadingQuizScreen> {
  late final StagedReadingUnit? _unit;
  late final List<_PreparedItem> _items;
  final List<int?> _picked = [];
  var _index = 0;
  var _showResult = false;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    final unit = StagedReadingCatalog.byId(widget.unitId);
    _unit = unit != null && unit.field == widget.fieldId ? unit : null;
    _items = [
      for (final question in _unit?.questions ?? const <StagedReadingQuestion>[])
        _prepare(question),
    ];
    _picked.addAll(List<int?>.filled(_items.length, null));
  }

  _PreparedItem _prepare(StagedReadingQuestion question) {
    final order = List<int>.generate(question.choices.length, (i) => i)
      ..shuffle(_random);
    return _PreparedItem(
      question: question,
      choices: [for (final i in order) question.choices[i]],
      answerIndex: order.indexOf(question.answerIndex),
    );
  }

  int get _correctCount {
    var n = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_picked[i] != null && _picked[i] == _items[i].answerIndex) n++;
    }
    return n;
  }

  void _select(int choice) {
    if (_showResult) return;
    setState(() => _picked[_index] = choice);
  }

  void _next() {
    if (_picked[_index] == null) return;
    if (_index < _items.length - 1) {
      setState(() => _index++);
      return;
    }
    setState(() => _showResult = true);
  }

  void _goWritingOrList() {
    final unit = _unit;
    if (unit == null) return;
    if (unit.writings.isNotEmpty) {
      context.push(
        StagedReadingRoutes.writingOf(widget.fieldId, widget.unitId),
      );
      return;
    }
    context.go(StagedReadingRoutes.stageOf(widget.fieldId, unit.stage));
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    if (unit == null || _items.isEmpty) {
      return const StagedReadingScaffold(
        title: '문제',
        body: Center(child: Text('문제를 찾지 못했어요.')),
      );
    }
    if (_showResult) {
      return _ResultView(
        unit: unit,
        items: _items,
        picked: _picked,
        correctCount: _correctCount,
        onContinue: _goWritingOrList,
        onRetry: () {
          setState(() {
            _index = 0;
            _showResult = false;
            for (var i = 0; i < _picked.length; i++) {
              _picked[i] = null;
            }
          });
        },
      );
    }

    final item = _items[_index];
    final passage = unit.passageFor(item.question);
    final picked = _picked[_index];
    return StagedReadingScaffold(
      title: '${unit.displayTitle}  ·  ${_index + 1}/${_items.length}',
      body: ListView(
        key: ValueKey('staged-reading-quiz-${unit.id}-$_index'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (passage.isNotEmpty) ...[
            StagedReadingCard(
              child: StagedReadingParagraphs(
                title: item.question.passageTitle.trim().isEmpty
                    ? null
                    : item.question.passageTitle,
                paragraphs: passage,
              ),
            ),
            const SizedBox(height: 12),
          ],
          StagedReadingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.question.prompt,
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < item.choices.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ChoiceChip(
                      key: ValueKey(
                        'staged-reading-choice-$_index-$i',
                      ),
                      selected: picked == i,
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          '${['①', '②', '③', '④'][i]}  ${item.choices[i]}',
                          style: const TextStyle(
                            color: SocialStudyChrome.ink,
                            height: 1.4,
                          ),
                        ),
                      ),
                      selectedColor: SocialStudyChrome.paperDeep,
                      backgroundColor: SocialStudyChrome.paper,
                      side: const BorderSide(color: SocialStudyChrome.line),
                      onSelected: (_) => _select(i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: ValueKey('staged-reading-quiz-next-$_index'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: picked == null ? null : _next,
            child: Text(_index < _items.length - 1 ? '다음' : '결과 보기'),
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.unit,
    required this.items,
    required this.picked,
    required this.correctCount,
    required this.onContinue,
    required this.onRetry,
  });

  final StagedReadingUnit unit;
  final List<_PreparedItem> items;
  final List<int?> picked;
  final int correctCount;
  final VoidCallback onContinue;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final showPhilosophers =
        unit.introPlacement == StagedReadingIntroPlacement.afterQuestions &&
            (unit.philosophers.isNotEmpty ||
                unit.afterQuestionPhilosophers.isNotEmpty);
    return StagedReadingScaffold(
      title: '${unit.displayTitle} 결과',
      body: ListView(
        key: ValueKey('staged-reading-result-${unit.id}'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          StagedReadingCard(
            highlighted: true,
            child: Text(
              '${items.length}문제 가운데 $correctCount문제를 맞혔어요.',
              style: const TextStyle(
                color: SocialStudyChrome.ink,
                fontWeight: FontWeight.w900,
                fontSize: 18,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++) ...[
            _ResultItem(
              index: i,
              item: items[i],
              picked: picked[i],
            ),
            const SizedBox(height: 10),
          ],
          if (showPhilosophers) ...[
            const SizedBox(height: 8),
            StagedReadingPhilosopherBlock(
              philosophers: unit.philosophers,
              passages: unit.afterQuestionPhilosophers,
            ),
            const SizedBox(height: 8),
          ],
          if (unit.connect.isNotEmpty &&
              unit.introPlacement ==
                  StagedReadingIntroPlacement.afterQuestions) ...[
            StagedReadingParagraphs(
              title: '이어서 생각하기',
              paragraphs: unit.connect,
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            key: ValueKey('staged-reading-result-continue-${unit.id}'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: onContinue,
            child: Text(unit.writings.isEmpty ? '목록으로' : '생각 쓰러 가기'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onRetry,
            child: const Text('다시 풀기'),
          ),
        ],
      ),
    );
  }
}

class _ResultItem extends StatelessWidget {
  const _ResultItem({
    required this.index,
    required this.item,
    required this.picked,
  });

  final int index;
  final _PreparedItem item;
  final int? picked;

  @override
  Widget build(BuildContext context) {
    final correct = picked != null && picked == item.answerIndex;
    final marks = const ['①', '②', '③', '④'];
    return StagedReadingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${index + 1}. ${correct ? '맞았어요' : '다시 살펴봐요'}',
            style: TextStyle(
              color: correct ? SocialStudyChrome.peace : SocialStudyChrome.justice,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.question.prompt,
            style: const TextStyle(
              color: SocialStudyChrome.ink,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '정답  ${marks[item.answerIndex]}  ${item.choices[item.answerIndex]}',
            style: const TextStyle(color: SocialStudyChrome.ink, height: 1.4),
          ),
          if (picked != null && picked != item.answerIndex)
            Text(
              '내가 고른 답  ${marks[picked!]}  ${item.choices[picked!]}',
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                height: 1.4,
              ),
            ),
          if (item.question.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.question.explanation,
              style: const TextStyle(
                color: SocialStudyChrome.inkSoft,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
