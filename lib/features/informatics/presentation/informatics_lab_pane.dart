import 'package:flutter/material.dart';

import '../domain/informatics_lab_model.dart';
import '../domain/informatics_lab_specs.dart';

class InformaticsLabPane extends StatefulWidget {
  const InformaticsLabPane({super.key, required this.spec});
  final InformaticsLabSpec spec;

  @override
  State<InformaticsLabPane> createState() => _InformaticsLabPaneState();
}

class _InformaticsLabPaneState extends State<InformaticsLabPane> {
  late List<String> _input = widget.spec.initialInputs();
  var _phase = InformaticsLabPhase.ready;
  List<String> _trace = [];
  int _visible = 0;

  void _configure(int index, String value) {
    setState(() {
      _input[index] = value;
      _clear();
    });
  }

  void _reset() {
    setState(() {
      _input = widget.spec.initialInputs();
      _clear();
    });
  }

  void _clear() {
    _trace = [];
    _visible = 0;
    _phase = InformaticsLabPhase.ready;
  }

  void _advance({required bool all}) {
    setState(() {
      if (_phase == InformaticsLabPhase.ready) {
        try {
          _trace = runInformaticsLab(widget.spec, _input);
        } on FormatException catch (e) {
          _trace = [e.message.toString()];
          _visible = 1;
          _phase = InformaticsLabPhase.error;
          return;
        }
      }
      if (_phase == InformaticsLabPhase.error) return;
      if (all) {
        _visible = _trace.length;
      } else if (_visible < _trace.length) {
        _visible++;
      }
      _phase = _visible == _trace.length
          ? InformaticsLabPhase.completed
          : InformaticsLabPhase.running;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled =
        _phase == InformaticsLabPhase.completed ||
        _phase == InformaticsLabPhase.error;
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainer,
      child: ListView(
        key: ValueKey('informat-lab-scroll-${widget.spec.id}'),
        padding: const EdgeInsets.all(12),
        children: [
          Text(widget.spec.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('가상 실습 · ${widget.spec.id}', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          for (final (index, schema) in widget.spec.controls.indexed) ...[
            Text(schema.first, style: theme.textTheme.titleSmall),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                for (final (option, value) in schema.skip(1).indexed)
                  ChoiceChip(
                    key: ValueKey('informat-lab-input-$index-$option'),
                    label: Text(value),
                    selected: _input[index] == value,
                    onSelected: (_) => _configure(index, value),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton(
                key: const ValueKey('informat-lab-run'),
                onPressed: disabled ? null : () => _advance(all: true),
                child: const Text('실행'),
              ),
              OutlinedButton(
                key: const ValueKey('informat-lab-step'),
                onPressed: disabled ? null : () => _advance(all: false),
                child: const Text('한 단계'),
              ),
              TextButton(
                key: const ValueKey('informat-lab-reset'),
                onPressed: _reset,
                child: const Text('초기화'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(switch (_phase) {
            InformaticsLabPhase.ready => '조건을 바꾸고 결과를 예상해 보세요.',
            InformaticsLabPhase.running => '관찰 기록 · $_visible/${_trace.length}',
            InformaticsLabPhase.completed => '실행 완료 · 다른 조건으로 다시 비교해 보세요.',
            InformaticsLabPhase.error => '입력을 확인해 주세요.',
          }, style: theme.textTheme.labelLarge),
          Semantics(
            liveRegion: true,
            child: Column(
              key: const ValueKey('informat-lab-results'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in _trace.take(_visible))
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(line),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
