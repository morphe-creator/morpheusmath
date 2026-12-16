
import 'dart:math' as math;
import 'package:flutter/material.dart';

typedef _Cell = (int, int);

enum _Move { slide, flip }

class H1MovementBonusScreen extends StatefulWidget {
  const H1MovementBonusScreen({super.key});

  @override
  State<H1MovementBonusScreen> createState() => _H1MovementBonusScreenState();
}

class _H1MovementBonusScreenState extends State<H1MovementBonusScreen> {
  static const _boards = [
    (start: (2, 1), vector: (3, -2), goal: (5, 1), mirror: 'x축'),
    (start: (-1, 2), vector: (-2, 1), goal: (-1, 3), mirror: 'y축'),
    (start: (3, -1), vector: (1, 2), goal: (1, 4), mirror: 'y = x'),
  ];
  int _index = 0;
  final _moves = <_Move>[];
  late _Cell _at = _boards.first.start;
  final _trail = <_Cell>[];
  bool get _solved => _moves.length == 2 && _at == _boards[_index].goal;
  bool get _tried => _moves.length == 2;

  void _reset(int board) {
    setState(() {
      _index = board;
      _moves.clear();
      _trail.clear();
      _at = _boards[_index].start;
    });
  }

  void _play(_Move move) {
    if (_moves.contains(move)) return;
    setState(() {
      final board = _boards[_index];
      final (x, y) = _at;
      final (a, b) = board.vector;
      _at = move == _Move.slide ? (x + a, y + b) : switch (board.mirror) {
        'x축' => (x, -y),
        'y축' => (-x, y),
        _ => (y, x),
      };
      _moves.add(move);
      _trail.add(_at);
    });
  }

  String _coords(_Cell p) => '(${p.$1}, ${p.$2})';

  @override
  Widget build(BuildContext context) {
    final board = _boards[_index];
    final finalBoard = _index == _boards.length - 1;
    return Scaffold(
      appBar: AppBar(title: const Text('보너스 게임 · 호롱이 좌표 구조대')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('구조 작전 ${_index + 1} / ${_boards.length}',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text('호롱이 ${_coords(board.start)}를 구조 지점 ${_coords(board.goal)}로 보내요. 두 기술은 한 번씩만 쓸 수 있어요.'),
                  const SizedBox(height: 10),
                  Center(
                    child: SizedBox.square(
                      dimension: math.min(MediaQuery.sizeOf(context).width - 32, 290),
                      child: Semantics(
                        label: '좌표판, 현재 위치 ${_coords(_at)}, 목표 ${_coords(board.goal)}',
                        child: CustomPaint(
                          painter: _RescueGrid(
                            start: board.start, goal: board.goal,
                            trail: List.unmodifiable(_trail),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '현재 좌표 ${_coords(_at)}',
                    key: const ValueKey('movement-bonus-position'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      FilledButton(
                        key: const ValueKey('movement-bonus-slide'),
                        onPressed: _moves.contains(_Move.slide) ? null : () => _play(_Move.slide),
                        child: Text('평행이동 ${_coords(board.vector)}'),
                      ),
                      FilledButton.tonal(
                        key: const ValueKey('movement-bonus-flip'),
                        onPressed: _moves.contains(_Move.flip) ? null : () => _play(_Move.flip),
                        child: Text('대칭이동 · ${board.mirror}'),
                      ),
                      TextButton(onPressed: _moves.isEmpty ? null : () => _reset(_index),
                        child: const Text('처음 위치로')),
                    ],
                  ),
                  if (_tried) ...[
                    const SizedBox(height: 10),
                    Text(_solved
                      ? (finalBoard ? '구조 작전 완료!' : '구조 성공!')
                      : '목표와 다른 곳에 도착했어요. 처음 위치로 돌아가 순서를 바꿔 보세요.',
                      key: const ValueKey('movement-bonus-result'),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      [board.start, ..._trail].map(_coords).join(' → '),
                      textAlign: TextAlign.center,
                    ),
                    if (_solved)
                      Text(
                        board.mirror == 'x축'
                          ? '평행이동 뒤 대칭하면 세로 이동량의 부호도 바뀌어요.'
                          : board.mirror == 'y축'
                            ? '평행이동 뒤 대칭하면 가로 이동량의 부호도 바뀌어요.'
                            : '평행이동 뒤 대칭하면 이동량도 가로와 세로가 서로 바뀌어요.',
                        textAlign: TextAlign.center,
                      ),
                    if (_solved)
                      FilledButton(
                        key: const ValueKey('movement-bonus-next'),
                        onPressed: () => _reset(finalBoard ? 0 : _index + 1),
                        child: Text(finalBoard ? '다시 플레이' : '다음 작전'),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RescueGrid extends CustomPainter {
  const _RescueGrid({required this.start, required this.goal, required this.trail});
  final _Cell start;
  final _Cell goal;
  final List<_Cell> trail;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final scale = size.width / 14;
    final thin = Paint()..color = const Color(0xFFE5DFD2);
    final axis = Paint()..color = const Color(0xFF786E5D)..strokeWidth = 1.5;
    Offset locate(_Cell p) => center + Offset(p.$1 * scale, -p.$2 * scale);
    for (var i = -6; i <= 6; i++) {
      final v = i * scale;
      canvas.drawLine(Offset(center.dx + v, 0), Offset(center.dx + v, size.height), i == 0 ? axis : thin);
      canvas.drawLine(Offset(0, center.dy + v), Offset(size.width, center.dy + v), i == 0 ? axis : thin);
    }
    final route = Paint()..color = const Color(0xFF225A83)..strokeWidth = 3;
    var previous = start;
    for (final point in trail) {
      canvas.drawLine(locate(previous), locate(point), route);
      previous = point;
    }
    final aim = Paint()..color = const Color(0xFF168055)..style = PaintingStyle.stroke..strokeWidth = 3;
    canvas.drawCircle(locate(goal), 12, aim);
    canvas.drawCircle(locate(previous), 7, Paint()..color = const Color(0xFF225A83));
  }

  @override
  bool shouldRepaint(_RescueGrid oldDelegate) =>
      oldDelegate.start != start || oldDelegate.goal != goal || oldDelegate.trail != trail;
}
