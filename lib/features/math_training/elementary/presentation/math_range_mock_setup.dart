import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/exam/range_mock.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

enum MathMockFormat {
  choice('객관식'),
  written('주관식');

  const MathMockFormat(this.label);
  final String label;
}

class MathMockScopeGroup {
  const MathMockScopeGroup({
    required this.id,
    required this.label,
    required this.subunits,
  });
  final String id;
  final String label;
  final List<MockUnit> subunits;
}

typedef MathMockConfiguration = ({
  Set<String> treeIds,
  MockQuota quota,
  MathMockFormat format,
});

Future<MathMockConfiguration?> showMathRangeMockSetup(
  BuildContext context, {
  required List<MathMockScopeGroup> groups,
  required MockQuota Function(Set<String>, MathMockFormat) capacity,
}) => Navigator.of(context).push<MathMockConfiguration>(
  MaterialPageRoute(
    builder: (_) => MathRangeMockSetup(groups: groups, capacity: capacity),
  ),
);

class MathRangeMockSetup extends StatefulWidget {
  const MathRangeMockSetup({
    super.key,
    required this.groups,
    required this.capacity,
  });
  final List<MathMockScopeGroup> groups;
  final MockQuota Function(Set<String>, MathMockFormat) capacity;

  @override
  State<MathRangeMockSetup> createState() => _MathRangeMockSetupState();
}

class _MathRangeMockSetupState extends State<MathRangeMockSetup> {
  final _selected = <String>{};
  final _edited = <MockBand>{};
  static const _defaults = MockQuota(low: 3, middle: 4, high: 3);
  static const _empty = MockQuota(low: 0, middle: 0, high: 0);
  final _counts = {
    for (final band in MockBand.values)
      band: TextEditingController(text: '${_defaults.forBand(band)}'),
  };
  MathMockFormat _format = MathMockFormat.choice;

  @override
  void dispose() {
    for (final count in _counts.values) {
      count.dispose();
    }
    super.dispose();
  }

  MockQuota get _capacity => _selected.isEmpty
      ? _empty
      : widget.capacity(Set.unmodifiable(_selected), _format);

  MockQuota get _quota => MockQuota(
    low: int.tryParse(_counts[MockBand.low]!.text) ?? 0,
    middle: int.tryParse(_counts[MockBand.middle]!.text) ?? 0,
    high: int.tryParse(_counts[MockBand.high]!.text) ?? 0,
  );

  void _change(VoidCallback change) {
    setState(() {
      change();
      final cap = _capacity;
      for (final band in MockBand.values) {
        if (_edited.contains(band)) continue;
        final n = _selected.isEmpty
            ? _defaults.forBand(band)
            : _defaults.forBand(band).clamp(0, cap.forBand(band));
        _counts[band]!.text = '$n';
      }
    });
  }

  static const _heading = TextStyle(
    fontSize: 18,
    color: EyChrome.ink,
    fontWeight: FontWeight.w900,
  );
  static const _note = TextStyle(
    fontSize: 13,
    color: EyChrome.inkSoft,
    height: 1.35,
  );

  Widget _card(Widget child) => Card(
    color: EyChrome.paperCard,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: EyChrome.line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );

  Widget _scope() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('시험 범위 · 소단원 ${_selected.length}개 선택', style: _heading),
      const SizedBox(height: 4),
      const Text('대단원을 펼쳐 시험에 넣을 소단원을 고르세요.', style: _note),
      const SizedBox(height: 10),
      if (widget.groups.isEmpty)
        const Text('출제할 수 있는 소단원이 아직 없어요.', style: _note),
      for (final group in widget.groups)
        _card(
          ExpansionTile(
            key: PageStorageKey('math-mock-group-${group.id}'),
            title: elemMathText(
              group.label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: EyChrome.ink,
              ),
            ),
            subtitle: Text(
              '${group.subunits.where((unit) => _selected.contains(unit.id)).length} / ${group.subunits.length}개 선택',
              style: _note,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: ValueKey('math-mock-group-all-${group.id}'),
                  onPressed: () => _change(() {
                    final ids = group.subunits.map((u) => u.id).toList();
                    if (ids.every(_selected.contains)) {
                      _selected.removeAll(ids);
                    } else {
                      _selected.addAll(ids);
                    }
                  }),
                  child: Text(
                    group.subunits.every((u) => _selected.contains(u.id))
                        ? '이 단원 전체 해제'
                        : '이 단원 전체 선택',
                  ),
                ),
              ),
              for (final u in group.subunits)
                CheckboxListTile(
                  key: ValueKey('range-mock-unit-${u.id}'),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _selected.contains(u.id),
                  activeColor: EyChrome.seal,
                  title: elemMathText(
                    u.label,
                    style: const TextStyle(color: EyChrome.ink),
                  ),
                  onChanged: (value) => _change(() {
                    if (value == true) {
                      _selected.add(u.id);
                    } else {
                      _selected.remove(u.id);
                    }
                  }),
                ),
            ],
          ),
        ),
    ],
  );

  Widget _options(MockQuota cap) => _card(
    Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('문항 형식', style: _heading),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final format in MathMockFormat.values)
                ChoiceChip(
                  key: ValueKey('math-mock-format-${format.name}'),
                  label: Text(format.label),
                  selected: _format == format,
                  onSelected: (_) => _change(() => _format = format),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _format == MathMockFormat.written
                ? '정답을 숫자·소수·분수로 입력해요. 보기를 읽어야 풀 수 있는 문항은 제외해요.'
                : '보기를 골라 제출해요. 정답과 해설은 시험을 마친 뒤에 볼 수 있어요.',
            style: _note,
          ),
          const SizedBox(height: 14),
          const Text('난이도별 문제 수', style: _heading),
          const SizedBox(height: 4),
          const Text(
            '상 난이도는 소단원에 연결된 심화 문항만 출제해요. 대단원 통합 심화는 그 대단원의 소단원을 모두 골랐을 때만 포함돼요.',
            style: _note,
          ),
          for (final band in MockBand.values)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: TextField(
                key: ValueKey('range-mock-count-${band.name}'),
                controller: _counts[band],
                maxLength: 3,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() => _edited.add(band)),
                decoration: InputDecoration(
                  labelText: '${band.label} 문제 수',
                  counterText: '',
                  helperText: _selected.isEmpty
                      ? null
                      : '출제 가능 ${cap.forBand(band)}문항',
                  errorText:
                      _selected.isNotEmpty &&
                          _quota.forBand(band) > cap.forBand(band)
                      ? '${_quota.forBand(band) - cap.forBand(band)}문항이 부족해요.'
                      : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Text(
            '문항당 2분 · 시간이 끝나면 자동 제출돼요. 진도나 보상은 바뀌지 않아요.',
            style: _note,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cap = _capacity;
    final quota = _quota;
    return ElemPageScaffold(
      title: '수학 모의시험',
      showLeftScale: false,
      showRightScale: false,
      body: LayoutBuilder(
        builder: (context, limits) {
          if (limits.maxWidth >= 830) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: ListView(children: [_scope()])),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: ListView(children: [_options(cap)])),
              ],
            );
          }
          return ListView(children: [_options(cap), _scope()]);
        },
      ),
      bottom: FilledButton(
        key: const ValueKey('range-mock-start'),
        style: elemFilled(),
        onPressed: _selected.isNotEmpty && quota.fits(cap)
            ? () => Navigator.of(context).pop((
                treeIds: Set<String>.unmodifiable(_selected),
                quota: quota,
                format: _format,
              ))
            : null,
        child: Text('총 ${quota.total}문항 · 시험 시작'),
      ),
    );
  }
}
