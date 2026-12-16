import 'dart:math' as math;

import 'package:flutter/material.dart';

/// CHEM22-06: native offline version of the reviewed molecule mobile.
class Chemistry22MoleculeLab extends StatefulWidget {
  const Chemistry22MoleculeLab({super.key});

  @override
  State<Chemistry22MoleculeLab> createState() => _Chemistry22MoleculeLabState();
}

class _Chemistry22MoleculeLabState extends State<Chemistry22MoleculeLab> {
  var _index = 0;
  var _showPairs = true;
  var _yaw = .26;
  var _pitch = .37;

  void _turn(double yaw, double pitch) => setState(() {
    _yaw = (_yaw + yaw) % (2 * math.pi);
    _pitch = (_pitch + pitch) % (2 * math.pi);
  });

  @override
  Widget build(BuildContext context) {
    final model = _models[_index];
    final count = model.ends.length;
    final pairs = model.directions.length - count;
    final caption = '${model.name} · 결합 ${count}방향 · 중심의 비공유 전자쌍 ${pairs}개';
    return Scaffold(
      appBar: AppBar(title: const Text('호롱이의 분자 모빌')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('먼저 모양을 예상해 봐요. 돌려도 바깥 원자와 전자 영역의 수는 같을까요?'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DropdownButton<int>(
                      value: _index,
                      hint: const Text('분자 고르기'),
                      items: [
                        for (var i = 0; i < _models.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text(_models[i].name),
                          ),
                      ],
                      onChanged: (index) {
                        if (index != null && index != _index) {
                          setState(() => _index = index);
                        }
                      },
                    ),
                    FilterChip(
                      label: const Text('비공유 전자쌍 보기'),
                      selected: _showPairs,
                      onSelected: (value) => setState(() => _showPairs = value),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xfff7f9ff),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xffa8bbd8)),
                  ),
                  child: AspectRatio(
                    aspectRatio: 500 / 350,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanUpdate: (event) =>
                          _turn(event.delta.dx * .012, event.delta.dy * .012),
                      child: CustomPaint(
                        painter: _MoleculePainter(
                          model,
                          _yaw,
                          _pitch,
                          _showPairs,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(liveRegion: true, child: Text(caption)),
                const Text('모형을 끌어서 돌리거나 아래 버튼으로 방향을 바꿔요.'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    IconButton(
                      tooltip: '왼쪽으로 돌리기',
                      onPressed: () => _turn(-.25, 0),
                      icon: const Icon(Icons.rotate_left),
                    ),
                    IconButton(
                      tooltip: '오른쪽으로 돌리기',
                      onPressed: () => _turn(.25, 0),
                      icon: const Icon(Icons.rotate_right),
                    ),
                    IconButton(
                      tooltip: '기울이기',
                      onPressed: () => _turn(0, .25),
                      icon: const Icon(Icons.swap_vert),
                    ),
                    IconButton(
                      tooltip: '처음 각도로',
                      onPressed: () => setState(() {
                        _yaw = .26;
                        _pitch = .37;
                      }),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('예상한 뒤 호롱이 설명 보기'),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '전자 영역은 ${count + pairs}개예요. 그중 다른 원자가 있는 방향만 가지고 '
                        '이름을 붙이면 ${model.shape}이에요. 비공유 전자쌍을 숨겨도 '
                        '분자의 원자 위치는 변하지 않아요.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  '입체 연결을 확인하는 모형이며 실제 크기·결합 길이·정확한 결합각은 표시하지 않아요. '
                  '끝 원자의 비공유 전자쌍은 생략했어요.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Vector = (double, double, double);

class _Model {
  const _Model(
    this.name,
    this.center,
    this.ends,
    this.directions,
    this.shape, {
    this.bondOrder = 1,
  });
  final String name, center, shape;
  final List<String> ends;
  final List<_Vector> directions;
  final int bondOrder;
}

const _d = 0.5773502691896258;
const _tetra = <_Vector>[
  (_d, _d, _d),
  (-_d, -_d, _d),
  (-_d, _d, -_d),
  (_d, -_d, -_d),
];
const _models = [
  _Model('CO₂', 'C', ['O', 'O'], [(-1, 0, 0), (1, 0, 0)], '직선형', bondOrder: 2),
  _Model('H₂O', 'O', ['H', 'H'], _tetra, '굽은형'),
  _Model(
    'BF₃',
    'B',
    ['F', 'F', 'F'],
    [(1, 0, 0), (-.5, .8660254037844386, 0), (-.5, -.8660254037844386, 0)],
    '평면 삼각형',
  ),
  _Model('NH₃', 'N', ['H', 'H', 'H'], _tetra, '삼각뿔형'),
  _Model('CH₄', 'C', ['H', 'H', 'H', 'H'], _tetra, '정사면체형'),
];

class _MoleculePainter extends CustomPainter {
  const _MoleculePainter(this.model, this.yaw, this.pitch, this.showPairs);

  final _Model model;
  final double yaw, pitch;
  final bool showPairs;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 500, size.height / 350);
    const center = Offset(250, 175);
    final c = math.cos(yaw);
    final s = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);
    final nodes =
        <({String? label, Offset point, double depth, bool central})>[];
    final line = Paint()
      ..color = const Color(0xff305689)
      ..strokeWidth = 4;
    canvas.save();
    canvas.translate(
      (size.width - 500 * scale) / 2,
      (size.height - 350 * scale) / 2,
    );
    canvas.scale(scale);
    for (var i = 0; i < model.directions.length; i++) {
      final (x, y, z) = model.directions[i];
      final isBond = i < model.ends.length;
      if (!isBond && !showPairs) continue;
      final px = x * c + z * s;
      final pz = -x * s + z * c;
      final py = y * cp - pz * sp;
      final point = center + Offset(px * 110, py * 110);
      nodes.add((
        label: isBond ? model.ends[i] : null,
        point: point,
        depth: y * sp + pz * cp,
        central: false,
      ));
      final delta = point - center;
      if (!isBond || delta.distance < 8) continue;
      final normal = Offset(-delta.dy, delta.dx) / delta.distance;
      for (final shift in model.bondOrder == 2 ? [-4.0, 4.0] : [0.0]) {
        final offset = normal * shift;
        canvas.drawLine(center + offset, point + offset, line);
      }
    }
    nodes.add((label: model.center, point: center, depth: 0, central: true));
    nodes.sort((a, b) => a.depth.compareTo(b.depth));
    final dot = Paint()..color = const Color(0xff8e4027);
    final border = Paint()
      ..color = const Color(0xff264776)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final fill = Paint();
    for (final node in nodes) {
      final label = node.label;
      if (label == null) {
        canvas.drawCircle(node.point - const Offset(5, 0), 3.8, dot);
        canvas.drawCircle(node.point + const Offset(5, 0), 3.8, dot);
        continue;
      }
      fill.color = node.central
          ? const Color(0xffdce9fc)
          : const Color(0xfff4dfba);
      canvas.drawCircle(node.point, 23, fill);
      canvas.drawCircle(node.point, 23, border);
      final text = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Color(0xff192d4c), fontSize: 18),
        ),
      )..layout();
      text.paint(canvas, node.point - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoleculePainter old) =>
      old.model != model ||
      old.yaw != yaw ||
      old.pitch != pitch ||
      old.showPairs != showPairs;
}
