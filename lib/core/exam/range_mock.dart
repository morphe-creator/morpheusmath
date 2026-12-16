import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum MockBand {
  low('하'),
  middle('중'),
  high('상');

  const MockBand(this.label);
  final String label;
}

class MockQuota {
  const MockQuota({
    required this.low,
    required this.middle,
    required this.high,
  });
  final int low;
  final int middle;
  final int high;

  int forBand(MockBand band) => switch (band) {
    MockBand.low => low,
    MockBand.middle => middle,
    MockBand.high => high,
  };

  int get total => low + middle + high;

  bool fits(MockQuota capacity) =>
      total > 0 &&
      MockBand.values.every((band) {
        final n = forBand(band);
        return n >= 0 && n <= capacity.forBand(band);
      });
}

class MockUnit {
  const MockUnit({required this.id, required this.label});
  final String id;
  final String label;
}

class MockSelection {
  MockSelection({required Set<String> unitIds, required this.quota})
    : unitIds = Set.unmodifiable(unitIds);
  final Set<String> unitIds;
  final MockQuota quota;
}

/// Materialize exact, disjoint records. Give the same key to copies of a
/// question. If a key is in multiple bands, do not let it silently satisfy
/// a different band. Course-specific generators can substitute a stricter
/// sampler while still sharing the same selection UI.
List<T>? pickStrictRangeMock<T>({
  required Map<MockBand, List<T>> pools,
  required MockQuota quota,
  required String Function(T) keyOf,
  Random? random,
}) {
  final rng = random ?? Random();
  if (quota.total <= 0) return null;
  final owner = <String, MockBand>{};
  final ambiguous = <String>{};
  for (final band in MockBand.values) {
    for (final item in pools[band] ?? <T>[]) {
      final key = keyOf(item);
      final previous = owner.putIfAbsent(key, () => band);
      if (previous != band) ambiguous.add(key);
    }
  }
  final result = <T>[];
  for (final band in MockBand.values) {
    final n = quota.forBand(band);
    if (n < 0) return null;
    final unique = <String, T>{};
    for (final item in pools[band] ?? <T>[]) {
      final key = keyOf(item);
      if (key.isNotEmpty && !ambiguous.contains(key)) {
        unique.putIfAbsent(key, () => item);
      }
    }
    if (unique.length < n) return null;
    final shuffled = unique.values.toList()..shuffle(rng);
    result.addAll(shuffled.take(n));
  }
  result.shuffle(rng);
  return List.unmodifiable(result);
}

Future<MockSelection?> showRangeMockSetup(
  BuildContext context, {
  required String title,
  required List<MockUnit> units,
  required MockQuota Function(Set<String>) capacity,
  String? detail,
}) => Navigator.of(context).push<MockSelection>(
  MaterialPageRoute(
    builder: (_) => _RangeMockSetup(
      title: title,
      units: units,
      capacityOf: capacity,
      detail: detail,
    ),
  ),
);

class _RangeMockSetup extends StatefulWidget {
  const _RangeMockSetup({
    required this.title,
    required this.units,
    required this.capacityOf,
    this.detail,
  });
  final String title;
  final List<MockUnit> units;
  final MockQuota Function(Set<String>) capacityOf;
  final String? detail;

  @override
  State<_RangeMockSetup> createState() => _RangeMockSetupState();
}

class _RangeMockSetupState extends State<_RangeMockSetup> {
  final _selected = <String>{};
  final _controllers = {
    MockBand.low: TextEditingController(text: '3'),
    MockBand.middle: TextEditingController(text: '4'),
    MockBand.high: TextEditingController(text: '3'),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  int _count(MockBand band) => int.tryParse(_controllers[band]!.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final quota = MockQuota(
      low: _count(MockBand.low),
      middle: _count(MockBand.middle),
      high: _count(MockBand.high),
    );
    final capacity = _selected.isEmpty
        ? const MockQuota(low: 0, middle: 0, high: 0)
        : widget.capacityOf(Set.unmodifiable(_selected));
    final mayStart = _selected.isNotEmpty && quota.fits(capacity);
    final palette = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              children: [
                Text('시험 범위', style: palette.textTheme.titleLarge),
                Text('시험에 넣을 단원을 선택하세요. ${_selected.length}개 선택'),
                if (widget.detail != null) ...[
                  const SizedBox(height: 8),
                  Text(widget.detail!),
                ],
                if (widget.units.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('아직 모의시험에 사용할 수 있는 단원이 없어요.'),
                  ),
                for (final u in widget.units)
                  CheckboxListTile(
                    key: ValueKey('range-mock-unit-${u.id}'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _selected.contains(u.id),
                    title: Text(u.label),
                    onChanged: (value) => setState(() {
                      if (value == true) {
                        _selected.add(u.id);
                      } else {
                        _selected.remove(u.id);
                      }
                    }),
                  ),
                const SizedBox(height: 16),
                Text('난이도별 문제 수', style: palette.textTheme.titleLarge),
                const Text('문항당 2분이며 제한시간이 끝나면 자동 제출돼요.'),
                const SizedBox(height: 8),
                for (final band in MockBand.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: TextField(
                      key: ValueKey('range-mock-count-${band.name}'),
                      controller: _controllers[band],
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: '${band.label} 문제 수',
                        helperText: '선택한 범위에서 최대 ${capacity.forBand(band)}문항',
                        errorText:
                            _selected.isNotEmpty &&
                                quota.forBand(band) > capacity.forBand(band)
                            ? '${quota.forBand(band) - capacity.forBand(band)}문항이 부족해요.'
                            : null,
                        border: const OutlineInputBorder(),
                        counterText: '',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          key: const ValueKey('range-mock-start'),
          onPressed: mayStart
              ? () => Navigator.of(
                  context,
                ).pop(MockSelection(unitIds: _selected, quota: quota))
              : null,
          child: Text('총 ${quota.total}문항 · 시험 시작'),
        ),
      ),
    );
  }
}
