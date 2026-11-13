import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 개념 설명용 좌표기하 실험소.
///
/// - [division]: 내분·외분 — A·B 좌표, 비 m:n 조절 → P 위치 실시간
/// - [circle]: 원 — 중심 (h,k), 반지름 r 조절 → 원 실시간
enum CoordLabMode { division, circle }

/// 정수 분자·분모를 약분해 기약분수/정수 문자열로 (좌표 라벨용).
String formatCoordRational(int numerator, int denominator) {
  if (denominator == 0) return '?';
  var num = numerator;
  var den = denominator;
  if (den < 0) {
    num = -num;
    den = -den;
  }
  final g = num.gcd(den);
  if (g != 0) {
    num ~/= g;
    den ~/= g;
  }
  if (den == 1) return '$num';
  return '$num/$den';
}

/// 고등 도형 이론 칠판 안 인터랙티브 실험소.
class CoordinateGeometryLab extends StatefulWidget {
  const CoordinateGeometryLab({
    super.key,
    this.initialMode = CoordLabMode.division,
    this.initialExternal = false,
    this.showModeSwitch = true,
  });

  final CoordLabMode initialMode;
  /// true면 시작 시 외분 모드
  final bool initialExternal;
  final bool showModeSwitch;

  @override
  State<CoordinateGeometryLab> createState() => _CoordinateGeometryLabState();
}

class _CoordinateGeometryLabState extends State<CoordinateGeometryLab> {
  late CoordLabMode _mode;

  // 내분/외분
  late bool _external;
  var _ax = 0;
  var _ay = 0;
  var _bx = 6;
  var _by = 0;
  var _m = 2;
  var _n = 1;

  // 원
  var _h = 0;
  var _k = 0;
  var _r = 3;

  static const _min = -8;
  static const _max = 10;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _external = widget.initialExternal;
    if (_external) _clampRatio();
  }

  void _clampRatio() {
    if (_m < 1) _m = 1;
    if (_n < 1) _n = 1;
    if (_m > 8) _m = 8;
    if (_n > 8) _n = 8;
    // 외분 시 m=n 불가
    if (_external && _m == _n) {
      if (_m < 8) {
        _m++;
      } else {
        _n = math.max(1, _n - 1);
      }
    }
  }

  (double, double)? get _divisionP {
    final frac = _divisionPFrac;
    if (frac == null) return null;
    return (frac.$1, frac.$2);
  }

  /// 내분·외분 P 좌표 (double). 외분 m=n 이면 null.
  (double, double)? get _divisionPFrac {
    if (_external) {
      final den = _m - _n;
      if (den == 0) return null;
      final px = (-_n * _ax + _m * _bx) / den;
      final py = (-_n * _ay + _m * _by) / den;
      return (px, py);
    }
    final den = _m + _n;
    final px = (_n * _ax + _m * _bx) / den;
    final py = (_n * _ay + _m * _by) / den;
    return (px, py);
  }

  /// P의 x(또는 y) 좌표 표시용 기약분수.
  String _fmtPCoord(bool isX) {
    final ax = isX ? _ax : _ay;
    final bx = isX ? _bx : _by;
    if (_external) {
      final den = _m - _n;
      if (den == 0) return '?';
      final num = -_n * ax + _m * bx;
      return formatCoordRational(num, den);
    }
    final den = _m + _n;
    final num = _n * ax + _m * bx;
    return formatCoordRational(num, den);
  }

  String get _pLabel {
    if (_divisionP == null) return 'P(?, ?)';
    return 'P(${_fmtPCoord(true)}, ${_fmtPCoord(false)})';
  }

  /// 그래프 옆 계산식 패널 텍스트.
  List<String> get _divisionFormulaLines {
    if (_external) {
      final den = _m - _n;
      if (den == 0) {
        return [
          '외분 m:n (m≠n)',
          '',
          'm = n 이면',
          '분모 m−n = 0',
          '→ 정의되지 않음',
        ];
      }
      final nx = -_n * _ax + _m * _bx;
      final ny = -_n * _ay + _m * _by;
      return [
        '외분 $_m:$_n',
        '',
        'Pₓ = (−n·Aₓ + m·Bₓ)/(m−n)',
        '   = (−$_n·$_ax + $_m·$_bx)/($_m−$_n)',
        '   = $nx/$den = ${formatCoordRational(nx, den)}',
        '',
        'Pᵧ = (−n·Aᵧ + m·Bᵧ)/(m−n)',
        '   = (−$_n·$_ay + $_m·$_by)/($_m−$_n)',
        '   = $ny/$den = ${formatCoordRational(ny, den)}',
        '',
        '$_pLabel',
      ];
    }
    final den = _m + _n;
    final nx = _n * _ax + _m * _bx;
    final ny = _n * _ay + _m * _by;
    return [
      '내분 $_m:$_n',
      '',
      'Pₓ = (n·Aₓ + m·Bₓ)/(m+n)',
      '   = ($_n·$_ax + $_m·$_bx)/($_m+$_n)',
      '   = $nx/$den = ${formatCoordRational(nx, den)}',
      '',
      'Pᵧ = (n·Aᵧ + m·Bᵧ)/(m+n)',
      '   = ($_n·$_ay + $_m·$_by)/($_m+$_n)',
      '   = $ny/$den = ${formatCoordRational(ny, den)}',
      '',
      '$_pLabel',
    ];
  }

  Widget _stepper({
    required String label,
    required int value,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    Color? accent,
  }) {
    final c = accent ?? Colors.lightBlueAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: c,
              fontSize: scaledFont(context, 11),
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: onMinus,
            icon: Icon(Icons.remove_circle_outline, color: c, size: 20),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: scaledFont(context, 13),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            onPressed: onPlus,
            icon: Icon(Icons.add_circle_outline, color: c, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _modeChip(String text, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? Colors.amberAccent.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.amberAccent : Colors.white30,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.amberAccent : Colors.white70,
            fontWeight: FontWeight.w700,
            fontSize: scaledFont(context, 12),
          ),
        ),
      ),
    );
  }

  /// 그래프 오른쪽: 내분·외분 P 좌표 계산식
  Widget _buildFormulaPanel(BuildContext context, TextStyle bodyStyle) {
    final lines = _divisionFormulaLines;
    final fs = scaledFont(context, 10.5);
    return Container(
      padding: EdgeInsets.fromLTRB(
        scaledSpacing(context, 8),
        scaledSpacing(context, 8),
        scaledSpacing(context, 6),
        scaledSpacing(context, 6),
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF7DD3FC).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'P 좌표 계산',
            style: TextStyle(
              color: const Color(0xFF7DD3FC),
              fontSize: scaledFont(context, 12),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: lines[i].isEmpty ? 4 : 2,
                      ),
                      child: Text(
                        lines[i].isEmpty ? ' ' : lines[i],
                        style: bodyStyle.copyWith(
                          fontSize: fs,
                          height: 1.3,
                          fontWeight: i == lines.length - 1
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: i == 0 || i == lines.length - 1
                              ? Colors.amberAccent
                              : Colors.white.withValues(alpha: 0.92),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _divisionP;
    final titleStyle = TextStyle(
      color: Colors.amberAccent,
      fontSize: scaledFont(context, 14),
      fontWeight: FontWeight.bold,
    );
    final bodyStyle = TextStyle(
      color: Colors.white,
      fontSize: scaledFont(context, 12),
      height: 1.35,
    );

    String infoLine;
    if (_mode == CoordLabMode.division) {
      if (p == null) {
        infoLine = '외분에서 m=n 이면 정의되지 않습니다. 비를 바꿔 보세요.';
      } else {
        final kind = _external ? '외분' : '내분';
        infoLine =
            'A(${_ax},${_ay}) · B(${_bx},${_by}) · $_m:$_n $kind\n'
            '$_pLabel'
            '${_external ? '  (선분 밖)' : '  (A–B 사이)'}';
      }
    } else {
      infoLine =
          '중심 C(${_h},${_k}) · 반지름 r=$_r\n'
          '(x−${_h})²+(y−${_k})² = ${_r * _r}';
    }

    final graphPaint = CustomPaint(
      painter: _CoordLabPainter(
        mode: _mode,
        external: _external,
        ax: _ax.toDouble(),
        ay: _ay.toDouble(),
        bx: _bx.toDouble(),
        by: _by.toDouble(),
        m: _m,
        n: _n,
        px: p?.$1,
        py: p?.$2,
        pLabel: _mode == CoordLabMode.division ? _pLabel : null,
        h: _h.toDouble(),
        k: _k.toDouble(),
        r: _r.toDouble(),
      ),
      child: const SizedBox.expand(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.science, color: Colors.amberAccent, size: scaled(context, 18)),
            const SizedBox(width: 6),
            Text('좌표기하 실험소', style: titleStyle),
            const Spacer(),
            if (widget.showModeSwitch) ...[
              _modeChip('내분·외분', _mode == CoordLabMode.division, () {
                setState(() => _mode = CoordLabMode.division);
              }),
              const SizedBox(width: 6),
              _modeChip('원', _mode == CoordLabMode.circle, () {
                setState(() => _mode = CoordLabMode.circle);
              }),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '버튼을 눌러 값을 바꿔 보세요. 그래프가 바로 따라 변합니다.',
          style: bodyStyle.copyWith(color: Colors.white60, fontSize: scaledFont(context, 11)),
        ),
        const SizedBox(height: 6),
        Expanded(
          flex: 5,
          child: _mode == CoordLabMode.division
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: graphPaint,
                      ),
                    ),
                    SizedBox(width: scaledSpacing(context, 6)),
                    Expanded(
                      flex: 4,
                      child: _buildFormulaPanel(context, bodyStyle),
                    ),
                  ],
                )
              : Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: graphPaint,
                ),
        ),
        const SizedBox(height: 6),
        Text(infoLine, style: bodyStyle, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        if (_mode == CoordLabMode.division) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              _modeChip('내분', !_external, () {
                setState(() {
                  _external = false;
                  _clampRatio();
                });
              }),
              _modeChip('외분', _external, () {
                setState(() {
                  _external = true;
                  _clampRatio();
                });
              }),
              _stepper(
                label: 'm ',
                value: _m,
                accent: Colors.amberAccent,
                onMinus: () => setState(() {
                  _m--;
                  _clampRatio();
                }),
                onPlus: () => setState(() {
                  _m++;
                  _clampRatio();
                }),
              ),
              _stepper(
                label: 'n ',
                value: _n,
                accent: Colors.lightGreenAccent,
                onMinus: () => setState(() {
                  _n--;
                  _clampRatio();
                }),
                onPlus: () => setState(() {
                  _n++;
                  _clampRatio();
                }),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              _stepper(
                label: 'Ax',
                value: _ax,
                onMinus: () => setState(() => _ax = (_ax - 1).clamp(_min, _max)),
                onPlus: () => setState(() => _ax = (_ax + 1).clamp(_min, _max)),
              ),
              _stepper(
                label: 'Ay',
                value: _ay,
                onMinus: () => setState(() => _ay = (_ay - 1).clamp(_min, _max)),
                onPlus: () => setState(() => _ay = (_ay + 1).clamp(_min, _max)),
              ),
              _stepper(
                label: 'Bx',
                value: _bx,
                onMinus: () => setState(() => _bx = (_bx - 1).clamp(_min, _max)),
                onPlus: () => setState(() => _bx = (_bx + 1).clamp(_min, _max)),
              ),
              _stepper(
                label: 'By',
                value: _by,
                onMinus: () => setState(() => _by = (_by - 1).clamp(_min, _max)),
                onPlus: () => setState(() => _by = (_by + 1).clamp(_min, _max)),
              ),
            ],
          ),
        ] else ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              _stepper(
                label: 'h ',
                value: _h,
                accent: Colors.cyanAccent,
                onMinus: () => setState(() => _h = (_h - 1).clamp(_min, _max)),
                onPlus: () => setState(() => _h = (_h + 1).clamp(_min, _max)),
              ),
              _stepper(
                label: 'k ',
                value: _k,
                accent: Colors.cyanAccent,
                onMinus: () => setState(() => _k = (_k - 1).clamp(_min, _max)),
                onPlus: () => setState(() => _k = (_k + 1).clamp(_min, _max)),
              ),
              _stepper(
                label: 'r ',
                value: _r,
                accent: Colors.orangeAccent,
                onMinus: () => setState(() => _r = (_r - 1).clamp(1, 8)),
                onPlus: () => setState(() => _r = (_r + 1).clamp(1, 8)),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Text(
          _mode == CoordLabMode.division
              ? '팁: m을 키우면 P가 B 쪽으로, n을 키우면 A 쪽으로 갑니다. 외분은 선분 밖으로 나갑니다.'
              : '팁: (h,k)는 원의 중심, r은 반지름입니다. 방정식 (x−h)²+(y−k)²=r²',
          style: bodyStyle.copyWith(
            color: const Color(0xFF80DEEA),
            fontSize: scaledFont(context, 10.5),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CoordLabPainter extends CustomPainter {
  _CoordLabPainter({
    required this.mode,
    required this.external,
    required this.ax,
    required this.ay,
    required this.bx,
    required this.by,
    required this.m,
    required this.n,
    required this.px,
    required this.py,
    this.pLabel,
    required this.h,
    required this.k,
    required this.r,
  });

  final CoordLabMode mode;
  final bool external;
  final double ax, ay, bx, by;
  final int m, n;
  final double? px, py;
  /// 예: P(4/3, 2) — null이면 정수 round 표기
  final String? pLabel;
  final double h, k, r;

  @override
  void paint(Canvas canvas, Size size) {
    // 데이터 범위
    final pts = <(double, double)>[];
    if (mode == CoordLabMode.division) {
      pts.addAll([(ax, ay), (bx, by)]);
      if (px != null && py != null) pts.add((px!, py!));
    } else {
      pts.addAll([
        (h, k),
        (h + r, k),
        (h - r, k),
        (h, k + r),
        (h, k - r),
      ]);
    }
    var minX = pts.map((e) => e.$1).reduce(math.min);
    var maxX = pts.map((e) => e.$1).reduce(math.max);
    var minY = pts.map((e) => e.$2).reduce(math.min);
    var maxY = pts.map((e) => e.$2).reduce(math.max);
    if (minX > -1) minX = math.min(minX, 0);
    if (maxX < 1) maxX = math.max(maxX, 0);
    if (minY > -1) minY = math.min(minY, 0);
    if (maxY < 1) maxY = math.max(maxY, 0);
    minX = minX.floor() - 1.0;
    maxX = maxX.ceil() + 1.0;
    minY = minY.floor() - 1.0;
    maxY = maxY.ceil() + 1.0;
    var cellsX = maxX - minX;
    var cellsY = maxY - minY;
    if (cellsX < 6) {
      final mid = (minX + maxX) / 2;
      minX = mid - 3;
      maxX = mid + 3;
      cellsX = 6;
    }
    if (cellsY < 6) {
      final mid = (minY + maxY) / 2;
      minY = mid - 3;
      maxY = mid + 3;
      cellsY = 6;
    }
    final cells = math.max(cellsX, cellsY);
    final midCX = (minX + maxX) / 2;
    final midCY = (minY + maxY) / 2;
    minX = midCX - cells / 2;
    maxX = midCX + cells / 2;
    minY = midCY - cells / 2;
    maxY = midCY + cells / 2;
    final span = cells;

    const margin = 18.0;
    final side = math.min(size.width - margin * 2, size.height - margin * 2);
    final ox = (size.width - side) / 2;
    final oy = (size.height - side) / 2;
    final unit = side / span;

    Offset toS(double x, double y) => Offset(
          ox + (x - minX) * unit,
          oy + side - (y - minY) * unit,
        );

    // 배경
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(ox, oy, side, side),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF1A2E24),
    );

    // 격자
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    for (var i = minX.ceil(); i <= maxX.floor(); i++) {
      canvas.drawLine(
        toS(i.toDouble(), minY),
        toS(i.toDouble(), maxY),
        grid,
      );
    }
    for (var j = minY.ceil(); j <= maxY.floor(); j++) {
      canvas.drawLine(
        toS(minX, j.toDouble()),
        toS(maxX, j.toDouble()),
        grid,
      );
    }

    // 축
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    if (0 >= minX && 0 <= maxX) {
      canvas.drawLine(toS(0, minY), toS(0, maxY), axis);
    }
    if (0 >= minY && 0 <= maxY) {
      canvas.drawLine(toS(minX, 0), toS(maxX, 0), axis);
    }

    void label(String t, Offset p, Color c, {double fs = 11}) {
      final tp = TextPainter(
        text: TextSpan(
          text: t,
          style: TextStyle(color: c, fontSize: fs, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p);
    }

    String fmtIntOrNear(double v) {
      if ((v - v.roundToDouble()).abs() < 1e-9) return '${v.round()}';
      // 분수 라벨이 별도로 올 때만 사용 — 소수 2자리
      return v.toStringAsFixed(2);
    }

    void drawPt(
      String name,
      double x,
      double y,
      Color c, {
      bool big = false,
      String? labelOverride,
    }) {
      final p = toS(x, y);
      canvas.drawCircle(p, big ? 7 : 5.5, Paint()..color = c);
      canvas.drawCircle(
        p,
        big ? 7 : 5.5,
        Paint()
          ..color = Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      final text = labelOverride ??
          '$name(${fmtIntOrNear(x)},${fmtIntOrNear(y)})';
      // 라벨이 그래프 밖으로 덜 나가도록 약간 안쪽
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: c,
            fontSize: text.length > 14 ? 9.5 : 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      var lx = p.dx + 6;
      var ly = p.dy - 16;
      if (lx + tp.width > ox + side - 2) {
        lx = p.dx - tp.width - 6;
      }
      if (ly < oy + 2) ly = p.dy + 8;
      tp.paint(canvas, Offset(lx, ly));
    }

    if (mode == CoordLabMode.circle) {
      final c = toS(h, k);
      final rr = r * unit;
      canvas.drawCircle(
        c,
        rr,
        Paint()
          ..color = Colors.cyanAccent.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        c,
        rr,
        Paint()
          ..color = Colors.cyanAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      // 반지름
      canvas.drawLine(
        c,
        toS(h + r, k),
        Paint()
          ..color = Colors.orangeAccent.withValues(alpha: 0.85)
          ..strokeWidth = 2,
      );
      drawPt('C', h, k, Colors.amberAccent, big: true);
      label('r=$r', toS(h + r / 2, k) + const Offset(-6, -14), Colors.orangeAccent);
      return;
    }

    // 내분·외분
    final a = toS(ax, ay);
    final b = toS(bx, by);
    // AB 직선 연장
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final ext = external ? 0.35 : 0.1;
    canvas.drawLine(
      Offset(a.dx - dx * ext, a.dy - dy * ext),
      Offset(b.dx + dx * ext, b.dy + dy * ext),
      Paint()
        ..color = Colors.white30
        ..strokeWidth = 1.4,
    );

    if (px != null && py != null) {
      final p = toS(px!, py!);
      canvas.drawLine(
        a,
        p,
        Paint()
          ..color = Colors.amberAccent
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        p,
        b,
        Paint()
          ..color = Colors.lightGreenAccent
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
      drawPt(
        'P',
        px!,
        py!,
        Colors.amberAccent,
        big: true,
        labelOverride: pLabel,
      );
      // 비 라벨 (내분: AP:PB = m:n, 외분: 방향 포함 비)
      final midAp = Offset((a.dx + p.dx) / 2, (a.dy + p.dy) / 2);
      final midPb = Offset((p.dx + b.dx) / 2, (p.dy + b.dy) / 2);
      label('m=$m', midAp + const Offset(0, -12), Colors.amberAccent, fs: 10);
      label('n=$n', midPb + const Offset(0, -12), Colors.lightGreenAccent, fs: 10);
    }

    drawPt('A', ax, ay, Colors.lightBlueAccent);
    drawPt('B', bx, by, Colors.pinkAccent);
    label(
      external ? '외분' : '내분',
      Offset(ox + 6, oy + 4),
      Colors.white70,
      fs: 12,
    );
  }

  @override
  bool shouldRepaint(covariant _CoordLabPainter old) =>
      mode != old.mode ||
      external != old.external ||
      ax != old.ax ||
      ay != old.ay ||
      bx != old.bx ||
      by != old.by ||
      m != old.m ||
      n != old.n ||
      px != old.px ||
      py != old.py ||
      pLabel != old.pLabel ||
      h != old.h ||
      k != old.k ||
      r != old.r;
}
