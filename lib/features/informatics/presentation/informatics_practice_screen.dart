import 'dart:math' as math;

import 'package:morpheusmath/features/informatics/data/informatics_progress.dart';

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_readable_choice.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

String informaticsStageTitle(InformaticsPracticeStage stage) => switch (stage) {
  InformaticsPracticeStage.ox => '개념 확인 OX',
  InformaticsPracticeStage.evidence => '자료해석',
  InformaticsPracticeStage.practicalOne => '실전 1 · 내신형',
  InformaticsPracticeStage.practicalTwo => '실전 2 · 새 자료 적용',
};

class InformaticsPracticeScreen extends StatefulWidget {
  const InformaticsPracticeScreen({
    super.key,
    required this.practice,
    required this.stage,
    this.onSubmitted,
  });

  final InformaticsPractice practice;
  final InformaticsPracticeStage stage;
  final Future<String?> Function(InformaticsScore)? onSubmitted;

  @override
  State<InformaticsPracticeScreen> createState() =>
      _InformaticsPracticeScreenState();
}

typedef _Answer = ({int choice, int? clause});

class _InformaticsPracticeScreenState extends State<InformaticsPracticeScreen> {
  late final _questions = widget.practice
      .pool(widget.stage)
      .toList(growable: false);
  final _answers = <int, _Answer>{};
  final _checked = <int>{};
  var _index = 0;
  var _done = false;
  Future<String?>? _submission;

  bool get _ox => widget.stage == InformaticsPracticeStage.ox;
  bool get _exam =>
      widget.stage == InformaticsPracticeStage.practicalOne ||
      widget.stage == InformaticsPracticeStage.practicalTwo;
  bool get _last => _index == _questions.length - 1;
  bool get _locked => !_exam && _checked.contains(_index);
  _Answer? get _selected => _answers[_index];
  bool get _ready =>
      _selected != null &&
      (!_ox || _selected!.choice == 0 || _selected!.clause != null);

  void _choose(int choice, {int? clause}) {
    if (_locked || _done) return;
    setState(() => _answers[_index] = (choice: choice, clause: clause));
  }

  bool _correct(int i) {
    final a = _answers[i];
    if (a == null) return false;
    final q = _questions[i];
    if (!_ox) return a.choice == int.parse(q.answer) - 1;
    return q.answer == (a.choice == 0 ? 'O' : 'X') &&
        (a.choice == 0 || a.clause == q.errorClause! - 1);
  }

  void _advance() {
    if ((_exam && !_ready) || (!_exam && !_locked)) return;
    if (_last) {
      if (_answers.length == _questions.length && !_done) {
        final score = (
          correct: List.generate(
            _questions.length,
            _correct,
          ).where((v) => v).length,
          total: _questions.length,
        );
        setState(() {
          _done = true;
          if (widget.onSubmitted case final submit?) {
            _submission = Future.sync(() => submit(score));
          }
        });
      }
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];
    final title = informaticsStageTitle(widget.stage);
    final source = widget.practice.sources[question.sourceId];
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      appBar: AppBar(
        backgroundColor: SocialStudyChrome.paperCard,
        foregroundColor: SocialStudyChrome.ink,
        title: Text(_done ? '$title 결과' : title),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _done
                ? _results()
                : ListView(
                    key: ValueKey(question.id),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        '${_index + 1} / ${_questions.length}',
                        key: const ValueKey('information-question-number'),
                      ),
                      if (_exam) const Text('모든 답안을 제출한 뒤 정답과 해설을 볼 수 있어요.'),
                      if (_ox)
                        const Text('O 또는 X를 고르세요. X라면 문장에서 잘못된 부분을 눌러 주세요.'),
                      if (source != null) InformaticsSourceCard(source: source),
                      const SizedBox(height: 12),
                      if (_ox) ...[
                        _oxSentence(question),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('informatics-ox-o'),
                              label: const Text('O · 맞아요'),
                              selected: _selected?.choice == 0,
                              onSelected: _locked ? null : (_) => _choose(0),
                            ),
                            ChoiceChip(
                              key: const ValueKey('informatics-ox-x'),
                              label: const Text('X · 틀렸어요'),
                              selected: _selected?.choice == 1,
                              onSelected: _locked
                                  ? null
                                  : (_) =>
                                        _choose(1, clause: _selected?.clause),
                            ),
                          ],
                        ),
                      ] else ...[
                        Text(
                          question.prompt,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: SocialStudyChrome.ink),
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < question.options.length; i++)
                          _choiceCard(i, question.options[i]),
                      ],
                      if (_locked) _explanation(_index),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.end,
                        children: [
                          if (_index > 0)
                            OutlinedButton(
                              onPressed: () => setState(() => _index--),
                              child: const Text('이전'),
                            ),
                          if (!_exam && !_locked)
                            FilledButton(
                              key: const ValueKey('informatics-check'),
                              onPressed: _ready
                                  ? () => setState(() => _checked.add(_index))
                                  : null,
                              child: const Text('정답 확인'),
                            )
                          else
                            FilledButton(
                              key: const ValueKey('informatics-next'),
                              onPressed: _exam && !_ready ? null : _advance,
                              child: Text(
                                _last ? (_exam ? '답안 제출' : '결과 보기') : '다음',
                              ),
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

  Widget _choiceCard(int i, String choice) {
    final selected = _selected?.choice == i;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: ElemReadableChoice(
        text: choice,
        style: const TextStyle(
          color: SocialStudyChrome.ink,
          fontSize: 16,
          height: 1.3,
          fontWeight: FontWeight.w600,
        ),
        horizontalSpace: 72,
        buildOption: (label) => Material(
          color: selected
              ? SocialStudyChrome.paperDeep
              : SocialStudyChrome.paperCard,
          borderRadius: BorderRadius.circular(12),
          child: Semantics(
            selected: selected,
            button: true,
            child: InkWell(
              key: ValueKey('informatics-choice-$i'),
              borderRadius: BorderRadius.circular(12),
              onTap: _locked ? null : () => _choose(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: SocialStudyChrome.paperDeep,
                      foregroundColor: SocialStudyChrome.ink,
                      child: Text('${i + 1}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: label),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _oxSentence(InformaticsQuestion question) {
    final span = [
      for (var i = 0; i < question.options.length; i++)
        (
          index: i,
          start: question.prompt.indexOf(question.options[i]),
          text: question.options[i],
        ),
    ]..sort((a, b) => a.start.compareTo(b.start));
    final parts = <Widget>[];
    var offset = 0;
    for (final item in span) {
      if (item.start > offset) {
        final chunk = question.prompt.substring(offset, item.start).trim();
        if (chunk.isNotEmpty) parts.add(Text(chunk));
      }
      parts.add(
        ChoiceChip(
          key: ValueKey('informatics-clause-${item.index}'),
          label: Text(
            item.text,
            style: const TextStyle(color: SocialStudyChrome.ink),
          ),
          selected: _selected?.choice == 1 && _selected?.clause == item.index,
          onSelected: _locked || _selected?.choice != 1
              ? null
              : (_) => _choose(1, clause: item.index),
        ),
      );
      offset = item.start + item.text.length;
    }
    final tail = question.prompt.substring(offset).trim();
    if (tail.isNotEmpty) parts.add(Text(tail));
    return Wrap(
      spacing: 6,
      runSpacing: 3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts,
    );
  }

  Widget _explanation(int index) {
    final q = _questions[index];
    final answer = !_ox
        ? '${q.answer}. ${q.options[int.parse(q.answer) - 1]}'
        : q.answer == 'O'
        ? 'O'
        : 'X · ${q.options[q.errorClause! - 1]} → ${q.correction}';
    return Card(
      color: SocialStudyChrome.paperCard,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          key: ValueKey('informatics-feedback-$index'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_correct(index) ? '맞았어요' : '다시 확인해요'),
            Text('정답: $answer'),
            Text(q.explanation),
          ],
        ),
      ),
    );
  }

  Widget _results() {
    final correct = List.generate(
      _questions.length,
      _correct,
    ).where((v) => v).length;
    return ListView(
      key: const ValueKey('informatics-results'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '$correct / ${_questions.length}문항 정답',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (_submission case final submission?)
          FutureBuilder<String?>(
            future: submission,
            builder: (_, result) {
              if (result.hasError) return const Text('진도 또는 보상을 저장하지 못했어요.');
              if (result.connectionState != ConnectionState.done) {
                return const Text('결과 저장 중…');
              }
              return Text(result.data ?? '학습 기록을 저장했어요.');
            },
          ),
        for (var i = 0; i < _questions.length; i++)
          ExpansionTile(
            title: Text('${i + 1}. ${_questions[i].prompt}'),
            subtitle: Text(_correct(i) ? '정답' : '오답'),
            initiallyExpanded: !_correct(i),
            children: [
              if (widget.practice.sources[_questions[i].sourceId]
                  case final source?)
                InformaticsSourceCard(source: source),
              _explanation(i),
            ],
          ),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('정보교실로 돌아가기'),
          ),
        ),
      ],
    );
  }
}

class InformaticsSourceCard extends StatelessWidget {
  const InformaticsSourceCard({super.key, required this.source});

  final InformaticsSource source;

  @override
  Widget build(BuildContext context) {
    final rows = source.rows;
    return Card(
      key: ValueKey('informatics-source-${source.id}'),
      color: SocialStudyChrome.paperCard,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(source.title, style: Theme.of(context).textTheme.titleMedium),
            for (final line in source.body)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(line),
              ),
            if (source.image case final image?)
              Image.asset(
                image,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Text('이미지를 열지 못했어요.'),
              ),
            if (source.graph == '막대') ...[
              const SizedBox(height: 10),
              _BarChart(
                key: ValueKey('informatics-chart-${source.id}'),
                rows: rows,
              ),
            ],
            if (rows.isNotEmpty) ...[
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  key: ValueKey('informatics-table-${source.id}'),
                  horizontalMargin: 10,
                  columnSpacing: 18,
                  columns: [
                    for (final header in rows.first)
                      DataColumn(label: Text(header)),
                  ],
                  rows: [
                    for (final row in rows.skip(1))
                      DataRow(
                        cells: [for (final value in row) DataCell(Text(value))],
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({super.key, required this.rows});

  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final values = rows
        .skip(1)
        .map((r) => double.parse(r[1]))
        .toList(growable: false);
    final min = values.fold<double>(0, math.min);
    final max = values.fold<double>(0, math.max);
    final range = max - min;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('막대그래프 · ${rows.first[1]}'),
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${rows[i + 1][0]} · ${rows[i + 1][1]}'),
                SizedBox(
                  height: 9,
                  child: LayoutBuilder(
                    builder: (_, box) {
                      final width = box.maxWidth;
                      final zero = range == 0 ? 0.0 : (-min / range) * width;
                      final point = range == 0
                          ? 0.0
                          : ((values[i] - min) / range) * width;
                      return Stack(
                        children: [
                          const Positioned.fill(
                            child: ColoredBox(
                              color: SocialStudyChrome.paperDeep,
                            ),
                          ),
                          if (point != zero)
                            Positioned(
                              left: math.min(zero, point),
                              width: (point - zero).abs(),
                              top: 0,
                              bottom: 0,
                              child: const ColoredBox(
                                color: SocialStudyChrome.seal,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
