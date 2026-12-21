import 'dart:async';
import 'package:flutter/material.dart';

import 'elementary_english_split.dart';

class ReadingTransferChoice {
  ReadingTransferChoice.fromJson(Map<String, dynamic> json)
    : question = _text(json['question']),
      choices = _texts(json['choices']),
      answer = json['answer'] as int {
    if (choices.length < 2 ||
        choices.toSet().length != choices.length ||
        answer < 0 ||
        answer >= choices.length) {
      throw const FormatException('Invalid clarification');
    }
  }
  final String question;
  final List<String> choices;
  final int answer;
}

class ReadingTransferStep {
  ReadingTransferStep.fromJson(Map<String, dynamic> json)
    : question = _text(json['question']),
      choices = _texts(json['choices']),
      answer = json['answer'] as int,
      outcome = _text(json['outcome']),
      clarify = Map<int, ReadingTransferChoice>.unmodifiable(
        ((json['clarify'] ?? const <String, dynamic>{}) as Map<String, dynamic>)
            .map(
              (key, value) => MapEntry(
                int.parse(key),
                ReadingTransferChoice.fromJson(value as Map<String, dynamic>),
              ),
            ),
      ) {
    if (choices.length < 2 ||
        choices.toSet().length != choices.length ||
        answer < 0 ||
        answer >= choices.length ||
        clarify.keys.any((i) => i < 0 || i >= choices.length || i == answer)) {
      throw const FormatException('Invalid transfer choices');
    }
  }

  final String question, outcome;
  final Map<int, ReadingTransferChoice> clarify;
  final List<String> choices;
  final int answer;
}

String _text(dynamic value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Missing reading text');
  }
  return value.trim();
}

List<String> _texts(dynamic value) =>
    List<String>.unmodifiable((value as List).map(_text));

List<List<String>> _readingGrid(dynamic value) {
  if (value == null) return const [];
  final rows = (value as List)
      .map((row) => List<String>.unmodifiable((row as List).cast<String>()))
      .toList();
  if (rows.isEmpty ||
      rows.first.isEmpty ||
      rows.first.length > 8 ||
      rows.any((row) => row.length != rows.first.length)) {
    throw const FormatException('Invalid reading map');
  }
  return List.unmodifiable(rows);
}

class ReadingMapPanel extends StatelessWidget {
  const ReadingMapPanel({super.key, required this.grid});
  final List<List<String>> grid;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            const Text('↑ 북쪽'),
            for (final row in grid)
              Row(
                children: [
                  for (final cell in row)
                    Expanded(
                      child: Center(
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          alignment: Alignment.center,
                          height: 28,
                          decoration: BoxDecoration(
                            color: cell.isEmpty
                                ? colors.surface
                                : colors.secondaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(cell),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class ReadingTransfer {
  ReadingTransfer.fromJson(Map<String, dynamic> json)
    : scene = _texts(json['scene']),
      practicePanel = _texts(json['panel']),
      map = _readingGrid(json['map']),
      practiceMap = _readingGrid(json['practiceMap']),
      readableLines = List<int>.unmodifiable(
        (json['readableLines'] as List).cast<int>(),
      ),
      stepPanels = Map<int, List<String>>.unmodifiable(
        (json['panelsByStep'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(int.parse(key), _texts(value)),
        ),
      ),
      steps = List<ReadingTransferStep>.unmodifiable(
        (json['steps'] as List).map(
          (step) => ReadingTransferStep.fromJson(step as Map<String, dynamic>),
        ),
      ) {
    if (scene.length < 2 ||
        practicePanel.isEmpty ||
        steps.isEmpty ||
        readableLines.any((index) => index <= 0 || index >= scene.length) ||
        stepPanels.keys.any((index) => index <= 0 || index >= steps.length)) {
      throw const FormatException('Invalid transfer scene');
    }
  }
  final List<String> scene, practicePanel;
  final List<List<String>> map, practiceMap;
  final List<int> readableLines;
  final Map<int, List<String>> stepPanels;
  final List<ReadingTransferStep> steps;
}

/// A new scenario, not another question on the model dialogue.
class ReadingTransferScreen extends StatefulWidget {
  const ReadingTransferScreen({
    super.key,
    required this.exercise,
    required this.speak,
    required this.stopSpeaking,
    required this.correctSound,
    required this.onCompleted,
  });
  final ReadingTransfer exercise;
  final Future<void> Function(String) speak;
  final Future<void> Function() stopSpeaking, correctSound;
  final VoidCallback onCompleted;

  @override
  State<ReadingTransferScreen> createState() => _ReadingTransferScreenState();
}

class _ReadingTransferScreenState extends State<ReadingTransferScreen> {
  int _index = 0, _audioToken = 0;
  ReadingTransferChoice? _clarification;
  int? _clarificationFrom;
  bool _correct = false, _retry = false, _finished = false, _reading = false;

  Future<void> _try(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // The text and choice route remains available without audio.
    }
  }

  Future<void> _listen() async {
    if (_reading) {
      _audioToken++;
      setState(() => _reading = false);
      await _try(widget.stopSpeaking);
      return;
    }
    final token = ++_audioToken;
    setState(() => _reading = true);
    try {
      for (final index in widget.exercise.readableLines) {
        if (!mounted || token != _audioToken) return;
        await widget.speak(widget.exercise.scene[index]);
      }
    } catch (_) {
      // Keep the text route available if the speech service fails.
    } finally {
      if (mounted && token == _audioToken) setState(() => _reading = false);
    }
  }

  @override
  void dispose() {
    _audioToken++;
    if (_reading) unawaited(_try(widget.stopSpeaking));
    super.dispose();
  }

  void _answer(int choice) {
    final step = widget.exercise.steps[_index];
    setState(() {
      final current = _clarification;
      _correct = choice == (current?.answer ?? step.answer);
      if (!_correct && current == null) {
        _clarification = step.clarify[choice];
        if (_clarification != null) _clarificationFrom = choice;
      }
      _retry = !_correct && (current != null || _clarification == null);
    });
    if (_correct) unawaited(_try(widget.correctSound));
  }

  void _next() {
    if (_index + 1 == widget.exercise.steps.length) {
      setState(() => _finished = true);
      widget.onCompleted();
    } else {
      setState(() {
        _index++;
        _clarification = null;
        _clarificationFrom = null;
        _correct = false;
        _retry = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.exercise;
    final step = info.steps[_index];
    final panel = info.stepPanels[_index] ?? info.scene.skip(1);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final choices = _clarification?.choices ?? step.choices;
    final answer = _clarification?.answer ?? step.answer;

    final material = Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(info.scene.first, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final line in panel)
              Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Text(line),
              ),
            if (info.map.isNotEmpty) ReadingMapPanel(grid: info.map),
            if (info.readableLines.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('english-transfer-listen'),
                  onPressed: _listen,
                  icon: Icon(_reading ? Icons.stop : Icons.volume_up_outlined),
                  label: Text(_reading ? '읽기 멈추기' : '자료 듣기'),
                ),
              ),
          ],
        ),
      ),
    );

    final activity = Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_finished) ...[
              const Text(
                '새 장면 미션 완료!',
                key: ValueKey('english-transfer-complete'),
              ),
              const SizedBox(height: 8),
              Text(step.outcome),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('수업으로 돌아가기'),
              ),
            ] else ...[
              Text(
                '문제 ${_index + 1} / ${info.steps.length}',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              if (_clarificationFrom != null) ...[
                Text(
                  '내 답: ${step.choices[_clarificationFrom!]}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 5),
              ],
              Text(
                _clarification?.question ?? step.question,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final (i, choice) in choices.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: OutlinedButton(
                    key: ValueKey('english-transfer-answer-$i'),
                    onPressed: _correct ? null : () => _answer(i),
                    style: OutlinedButton.styleFrom(
                      alignment: AlignmentDirectional.centerStart,
                      minimumSize: const Size.fromHeight(48),
                      disabledBackgroundColor: i == answer && _correct
                          ? colors.primaryContainer
                          : null,
                      disabledForegroundColor: i == answer && _correct
                          ? colors.onPrimaryContainer
                          : null,
                    ),
                    child: Text(choice),
                  ),
                ),
              if (_retry)
                Semantics(
                  liveRegion: true,
                  child: const Text('장면에 나온 단서를 보고 다시 골라 봐요.'),
                ),
              if (_correct) ...[
                Semantics(liveRegion: true, child: Text(step.outcome)),
                const SizedBox(height: 8),
                FilledButton(
                  key: const ValueKey('english-transfer-next'),
                  onPressed: _next,
                  child: Text(
                    _index + 1 == info.steps.length ? '미션 마치기' : '다음 행동',
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('새 장면에서 써보기')),
      body: SafeArea(
        child: ElementaryEnglishSplit(
          material: material,
          activity: activity,
          activityScrollKey: const ValueKey('english-transfer-scroll'),
          materialKey: const ValueKey('english-transfer-material'),
          activityKey: const ValueKey('english-transfer-activity'),
        ),
      ),
    );
  }
}
