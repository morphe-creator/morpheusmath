import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../domain/induction_energy_run.dart';

Future<void> showInductionEnergyLab(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const InductionEnergyDialog(),
);

class InductionEnergyDialog extends StatefulWidget {
  const InductionEnergyDialog({super.key});

  @override
  State<InductionEnergyDialog> createState() => _InductionEnergyDialogState();
}

class _InductionEnergyDialogState extends State<InductionEnergyDialog>
    with SingleTickerProviderStateMixin {
  bool _closed = true;
  bool _driven = false;
  bool _started = false;
  Duration _last = Duration.zero;
  late final Ticker _ticker;
  late InductionEnergyRun _run;

  @override
  void initState() {
    super.initState();
    _run = InductionEnergyRun(closed: _closed, driven: _driven);
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      setState(() => _run.advance(dt.clamp(0.0, .05).toDouble()));
      if (_run.finished) _ticker.stop();
    });
  }

  void _reset() {
    _ticker.stop();
    _started = false;
    _run = InductionEnergyRun(closed: _closed, driven: _driven);
  }

  void _play() {
    setState(() {
      _reset();
      _started = true;
      _last = Duration.zero;
      _ticker.start();
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Widget _energy(String name, double value, Color color) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$name  ${(100 * value / InductionEnergyRun.initialK).round()}'),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          minHeight: 8,
          value: (value / (2 * InductionEnergyRun.initialK))
              .clamp(0.0, 1.0)
              .toDouble(),
          color: color,
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final live = _started && _closed;
    final message = !_started
        ? '같은 지점에서 같은 속력으로 출발해요. 회로를 열 때와 닫을 때를 비교해 보세요.'
        : !_closed
        ? '자기선속이 변해 유도 전압은 생겨요. 열린 회로라 전류와 저항 발열은 없어요.'
        : _driven
        ? '자석이 느려지지 않도록 손이 계속 일을 해요. 그 에너지가 저항에서 열로 바뀌어요.'
        : '유도 전류가 만드는 힘이 자석의 접근을 방해해요. 자석의 운동 에너지가 줄어든 만큼 저항에서 열이 생겨요.';
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '자석은 왜 느려질까?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: const ValueKey('induction-energy-close'),
                  tooltip: '실험 닫기',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Text('수평 레일 · 마찰과 코일에 잠시 저장되는 에너지를 무시한 모형'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: const ValueKey('induction-energy-closed'),
                  label: const Text('회로 닫기'),
                  selected: _closed,
                  onSelected: (_) => setState(() {
                    _closed = true;
                    _reset();
                  }),
                ),
                ChoiceChip(
                  key: const ValueKey('induction-energy-open'),
                  label: const Text('회로 열기'),
                  selected: !_closed,
                  onSelected: (_) => setState(() {
                    _closed = false;
                    _reset();
                  }),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: const ValueKey('induction-energy-coast'),
                  label: const Text('밀고 손 떼기'),
                  selected: !_driven,
                  onSelected: (_) => setState(() {
                    _driven = false;
                    _reset();
                  }),
                ),
                ChoiceChip(
                  key: const ValueKey('induction-energy-driven'),
                  label: const Text('같은 속력으로 계속 밀기'),
                  selected: _driven,
                  onSelected: (_) => setState(() {
                    _driven = true;
                    _reset();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Semantics(
                label: '왼쪽 자석이 오른쪽 코일을 향해 움직이는 모형',
                child: SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _InductionScene(
                      progress: _run.position,
                      live: live,
                      driven: _driven && _started,
                      ink: cs.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(message, key: const ValueKey('induction-energy-observation')),
            const SizedBox(height: 10),
            Text(
              _started
                  ? '유도 전압 ${_run.emf.toStringAsFixed(2)} · 전류 ${_run.current.toStringAsFixed(2)} (모형 단위)'
                  : '출발 전: 유도 전압과 전류 없음',
              key: const ValueKey('induction-energy-readout'),
            ),
            const SizedBox(height: 8),
            const Text('에너지 표시: 처음 자석의 운동 에너지를 100으로 봐요.'),
            _energy('자석의 운동 에너지', _run.kinetic, cs.primary),
            _energy('저항에서 생긴 열', _run.heat, Colors.deepOrange),
            _energy('손이 더한 에너지', _run.work, cs.tertiary),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('induction-energy-play'),
              onPressed: _play,
              icon: Icon(_started ? Icons.replay : Icons.play_arrow),
              label: Text(_started ? '다시 비교하기' : '실험 시작'),
            ),
            ExpansionTile(
              key: const ValueKey('induction-direction-expand'),
              title: const Text('극·접근·감은 방향 비교'),
              childrenPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              children: const [InductionDirectionPanel()],
            ),
          ],
        ),
      ),
    );
  }
}

class _InductionScene extends CustomPainter {
  const _InductionScene({
    required this.progress,
    required this.live,
    required this.driven,
    required this.ink,
  });
  final double progress;
  final bool live;
  final bool driven;
  final Color ink;
  void _arrow(Canvas canvas, Offset a, Offset b, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(a, b, p);
    final step = b.dx > a.dx ? -7.0 : 7.0;
    canvas.drawLine(b, b + Offset(step, -5), p);
    canvas.drawLine(b, b + Offset(step, 5), p);
  }

  void _text(Canvas c, String label, Offset position, Color color) {
    final p = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    p.paint(c, position - Offset(p.width / 2, p.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * .59;
    final x = size.width * (.20 + .40 * progress);
    final coil = size.width * .80;
    canvas.drawLine(
      Offset(12, y + 24),
      Offset(size.width - 12, y + 24),
      Paint()
        ..color = ink.withAlpha(80)
        ..strokeWidth = 2,
    );
    for (var j = -2; j <= 2; j++) {
      final color = live ? Colors.deepOrange : const Color(0xff4f7994);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(coil + j * 5, y), width: 16, height: 48),
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    final half = size.width < 330 ? 22.0 : 30.0;
    canvas.drawRRect(
      RRect.fromLTRBR(
        x - half,
        y - 13,
        x + half,
        y + 13,
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xff205d91),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(x, y - 13, x + half, y + 13, const Radius.circular(4)),
      Paint()..color = const Color(0xffa43136),
    );
    _text(canvas, 'S', Offset(x - half / 2, y), Colors.white);
    _text(canvas, 'N', Offset(x + half / 2, y), Colors.white);
    _text(canvas, '코일', Offset(coil, y + 37), ink);
    if (live)
      _arrow(
        canvas,
        Offset(x + 16, y - 32),
        Offset(x - 16, y - 32),
        Colors.deepOrange,
      );
    if (driven)
      _arrow(
        canvas,
        Offset(x - 16, y - 49),
        Offset(x + 16, y - 49),
        Colors.blue,
      );
    if (live) _text(canvas, '유도력이 자석을 밀어요', Offset(size.width / 2, 12), ink);
  }

  @override
  bool shouldRepaint(covariant _InductionScene old) =>
      progress != old.progress ||
      live != old.live ||
      driven != old.driven ||
      ink != old.ink;
}

class InductionDirectionPanel extends StatefulWidget {
  const InductionDirectionPanel({super.key});

  @override
  State<InductionDirectionPanel> createState() =>
      _InductionDirectionPanelState();
}

class _InductionDirectionPanelState extends State<InductionDirectionPanel> {
  bool _north = true;
  bool _approach = true;
  bool _abIsClockwise = true;
  bool _fast = false;
  bool _many = false;
  bool _strong = false;

  Widget _toggle(
    String name,
    String a,
    String b,
    bool first,
    ValueChanged<bool> set,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(name),
      Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text(a),
            selected: first,
            onSelected: (_) => setState(() => set(true)),
          ),
          ChoiceChip(
            label: Text(b),
            selected: !first,
            onSelected: (_) => setState(() => set(false)),
          ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final faceNorth = _north == _approach;
    final clockwise = !faceNorth;
    final aToB = clockwise == _abIsClockwise;
    final ratio = (_fast ? 2 : 1) * (_many ? 2 : 1) * (_strong ? 2 : 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('자석 쪽에서 코일 정면을 바라봐요. A와 B는 코일 양끝의 단자예요. 회로는 닫혀 있다고 가정해요.'),
        _toggle('마주 보는 자석의 극', 'N극', 'S극', _north, (b) => _north = b),
        _toggle('자석의 운동', '접근', '멀어짐', _approach, (b) => _approach = b),
        _toggle(
          '코일의 감은 방향: A에서 B로 따라갈 때',
          '시계 방향으로 감김',
          '반시계 방향으로 감김',
          _abIsClockwise,
          (b) => _abIsClockwise = b,
        ),
        _toggle('같은 위치를 지나는 속력', '기준 속력', '두 배 속력', !_fast, (b) => _fast = !b),
        _toggle(
          '같은 모양의 코일 감은 수',
          '기준 감은 수',
          '두 배 감은 수',
          !_many,
          (b) => _many = !b,
        ),
        _toggle(
          '같은 모양 자석의 자기장',
          '기준 자기장',
          '두 배 자기장',
          !_strong,
          (b) => _strong = !b,
        ),
        const SizedBox(height: 8),
        Text(
          '${faceNorth ? 'N' : 'S'}극이 되는 코일 면 · ${clockwise ? '↻ 시계' : '↺ 반시계'} 방향\n'
          '코일 내부 전류: ${aToB ? 'A → B' : 'B → A'} · 유도 전압: 기준의 ${ratio}배',
          key: const ValueKey('induction-direction-result'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Text(
          '감은 방향만 뒤집으면 같은 면을 향하는 자기장과 원을 도는 방향은 같지만, A·B로 읽는 전류 방향은 바뀌어요.',
        ),
        const Text(
          '같은 모양과 위치에서 자기장 분포 전체가 두 배인 자석을 가정해요. 속력·감은 수·자기장 세기가 각각 전압에 영향을 주며, 저항이 일정할 때만 전류 크기도 같은 비율로 바뀌어요.',
        ),
      ],
    );
  }
}
