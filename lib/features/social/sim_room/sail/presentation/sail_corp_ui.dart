/// 2차 핵심 기능 화면:
/// - 품목별 「시세 분석」 수요·공급 곡선 팝업(CustomPaint).
/// - 지역 분쟁 기업 의사결정 팝업 · 브랜드 이미지 카드.
/// - 호롱의 구슬 전문가(회계사 · 항해·무역 전문가) 카드 · 항해 아이템 칩.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../domain/sail_corp.dart';
import '../domain/sail_curve.dart';
import '../domain/sail_engine.dart';
import '../domain/sail_models.dart';
import '../domain/sail_pricing.dart';
import '../domain/sail_world.dart';
import 'sail_art.dart';
import 'sail_controller.dart';
import 'sail_dialogs.dart';
import 'sail_info_button.dart';
import 'sail_panels.dart';
import 'sail_theme.dart';

void _toast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
}

Widget _box(Widget child, {Color border = SailColors.holoDim, Key? key}) => Container(
      key: key,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: child,
    );

Widget _kv(String k, String v, {Color? color, bool bold = false, String? keyName}) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(k, style: kSailBody.copyWith(fontSize: 12.5))),
        const SizedBox(width: 8),
        Flexible(
          child: Text(v,
              key: keyName == null ? null : ValueKey(keyName),
              textAlign: TextAlign.right,
              style: kSailBody.copyWith(
                  fontSize: 12.5, color: color ?? SailColors.text, fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
        ),
      ]),
    );

// ───────────────────────── 수요·공급 곡선 ─────────────────────────

/// 시장 품목 행의 작은 「시세 분석」 버튼.
class SailCurveButton extends StatelessWidget {
  const SailCurveButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0x2243E0FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SailColors.holo),
          ),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.show_chart_rounded, size: 13, color: SailColors.holo),
            SizedBox(width: 3),
            Text('시세 분석', style: TextStyle(color: SailColors.holo, fontSize: 11.5, fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
    );
  }
}

/// 지금 이 항구·품목의 곡선 모델.
SailCurveModel? sailCurveModelOf(SailController c, String goodId) {
  final e = c.engine;
  final now = c.now();
  final q = e.quote(c.portId, goodId, now);
  if (q.parts == null) return null;
  final day = e.dayAt(now);
  final conflict = e.activeConflict(now);
  return sailCurveFor(
    goodId: goodId,
    goodName: sailGood(goodId).name,
    portName: sailPort(c.portId).name,
    role: q.role,
    season: e.seasonAt(now),
    parts: q.parts!,
    pressure: c.state.cell(c.portId, goodId).pressureAt(day),
    news: e.newsAt(now),
    conflict: conflict,
    conflictPortName: conflict == null ? null : sailPort(conflict.portId).name,
  );
}

Future<void> showSailCurveDialog(BuildContext context, SailController c, String goodId) =>
    showSailDialog<void>(context, builder: (_) => SailCurveDialog(c: c, goodId: goodId));

class SailCurveDialog extends StatelessWidget {
  const SailCurveDialog({super.key, required this.c, required this.goodId});
  final SailController c;
  final String goodId;

  @override
  Widget build(BuildContext context) {
    final good = sailGood(goodId);
    final port = sailPort(c.portId);
    final m = sailCurveModelOf(c, goodId);
    final q = c.engine.quote(c.portId, goodId, c.now());
    if (m == null) {
      return SailDialogFrame(
        keyName: 'sail-curve-dialog',
        title: '${good.name} 시세 분석 · ${port.name}',
        icon: Icons.show_chart_rounded,
        children: const [Padding(padding: EdgeInsets.all(8), child: Text('상관이 있는 항구에서만 실시간 곡선을 볼 수 있어요.', style: kSailBody))],
      );
    }
    final ex = m.explain;
    final up = m.changePct > 0, down = m.changePct < 0;
    return SailDialogFrame(
      keyName: 'sail-curve-dialog',
      title: '${good.name} 시세 분석 · ${port.name}',
      icon: Icons.show_chart_rounded,
      maxWidth: 640,
      children: [
        _box(
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              SailGoodBadge(goodId, size: 28),
              const SizedBox(width: 6),
              Expanded(
                child: Text(ex.first,
                    key: const ValueKey('sail-curve-headline'),
                    style: kSailBody.copyWith(
                        fontWeight: FontWeight.w900,
                        color: up ? SailColors.danger : (down ? SailColors.good : SailColors.text))),
              ),
            ]),
            if (ex.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(ex[1], key: const ValueKey('sail-curve-explain'), style: kSailBody.copyWith(fontSize: 12.5)),
              ),
          ]),
          border: up ? SailColors.danger : (down ? SailColors.good : SailColors.holoDim),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, box) {
          final h = (box.maxWidth * 0.48).clamp(150.0, 230.0);
          return SizedBox(
            height: h,
            child: CustomPaint(
              key: const ValueKey('sail-curve-graph'),
              painter: SailCurvePainter(m, fontFamily: DefaultTextStyle.of(context).style.fontFamily),
              size: Size(box.maxWidth, h),
            ),
          );
        }),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 4, children: [
          const SailChip('D 수요', color: SailColors.gold, icon: Icons.trending_down_rounded),
          const SailChip('S 공급', color: SailColors.holo, icon: Icons.trending_up_rounded),
          const SailChip('점선 = 기본 곡선', color: SailColors.textDim),
          SailChip('E0 기본 균형 ${sailFmt(m.p0.round())}', color: SailColors.textDim),
          SailChip('E1 지금 균형 ${sailFmt(m.p1.round())}', color: up ? SailColors.danger : (down ? SailColors.good : SailColors.text)),
        ]),
        if (m.factors.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('곡선을 움직인 일', style: kSailDim.copyWith(color: SailColors.holo, fontWeight: FontWeight.w800)),
          for (final f in m.factors)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SailChip(f.source, color: f.side == SailCurveSide.demand ? SailColors.gold : SailColors.holo),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${f.side == SailCurveSide.demand ? '수요' : '공급'} ${f.arrow} · 값 ${f.mul >= 1 ? '▲' : '▼'}${((f.mul - 1).abs() * 100).round()}%\n${f.text}',
                    style: kSailBody.copyWith(fontSize: 12.5),
                  ),
                ),
              ]),
            ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '균형가격 = 수요와 공급이 만나는 값 ≈ 지금 사는 값 ${sailFmt(q.buy ?? 0)}두캇 (파는 값 ${sailFmt(q.sell ?? 0)}두캇은 상인 몫 10%를 빼요).',
            style: kSailDim,
          ),
        ),
      ],
    );
  }
}

/// 수요(D)·공급(S) 곡선 그래프.
class SailCurvePainter extends CustomPainter {
  SailCurvePainter(this.m, {this.fontFamily});
  final SailCurveModel m;

  /// 앱 글꼴(그래프 안 글자도 같은 글꼴로).
  final String? fontFamily;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 40.0, bottom = 22.0, top = 10.0, right = 12.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    if (w <= 10 || h <= 10) return;
    final qMax = m.qMax, pMax = m.pMax;
    Offset pt(double q, double p) => Offset(left + q / qMax * w, top + h - p / pMax * h);

    // 배경 · 축
    final bg = Paint()..color = const Color(0x14FFFFFF);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top, w, h), const Radius.circular(6)), bg);
    final axis = Paint()
      ..color = SailColors.textDim
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(left, top), Offset(left, top + h), axis);
    canvas.drawLine(Offset(left, top + h), Offset(left + w, top + h), axis);
    _text(canvas, '가격', Offset(4, top), SailColors.textDim, 10);
    _text(canvas, '거래량 →', Offset(left + w - 44, top + h + 5), SailColors.textDim, 10);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(left, top - 2, w + 2, h + 2));
    void line(double Function(double) f, Color color, {bool dashed = false, double width = 2.6}) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final a = pt(0, f(0)), b = pt(qMax, f(qMax));
      if (!dashed) {
        canvas.drawLine(a, b, paint);
        return;
      }
      final len = (b - a).distance;
      final dir = (b - a) / len;
      for (var s = 0.0; s < len; s += 10) {
        canvas.drawLine(a + dir * s, a + dir * math.min(len, s + 5), paint);
      }
    }

    final dMoved = m.demandMoved, sMoved = m.supplyMoved;
    if (dMoved) line((q) => m.demandAt(q, shifted: false), SailColors.gold.withValues(alpha: 0.55), dashed: true, width: 1.8);
    if (sMoved) line((q) => m.supplyAt(q, shifted: false), SailColors.holo.withValues(alpha: 0.55), dashed: true, width: 1.8);
    line((q) => m.demandAt(q), SailColors.gold);
    line((q) => m.supplyAt(q), SailColors.holo);

    // 이동 화살표
    void arrow(double fromQ, double toQ, double p, Color color) {
      if ((toQ - fromQ).abs() < 3) return;
      final a = pt(fromQ, p), b = pt(toQ, p);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(a, b, paint);
      final dir = (b - a) / (b - a).distance;
      final n = Offset(-dir.dy, dir.dx);
      final path = Path()
        ..moveTo(b.dx, b.dy)
        ..lineTo((b - dir * 8 + n * 5).dx, (b - dir * 8 + n * 5).dy)
        ..lineTo((b - dir * 8 - n * 5).dx, (b - dir * 8 - n * 5).dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    // 화살표 두 끝이 모두 그래프 안(거래량 8%~92%)에 오도록 시작점을 고른다.
    double arrowStart(double shift, double pref) {
      final lo = qMax * 0.08 + math.max(0, -shift), hi = qMax * 0.92 - math.max(0, shift);
      return lo > hi ? (lo + hi) / 2 : pref.clamp(lo, hi);
    }

    if (dMoved) {
      final q0 = arrowStart(m.shiftD, qMax * 0.12);
      arrow(q0, q0 + m.shiftD, m.demandAt(q0, shifted: false), SailColors.gold);
    }
    if (sMoved) {
      final q0 = arrowStart(m.shiftS, 0);
      arrow(q0, q0 + m.shiftS, m.supplyAt(q0, shifted: false), SailColors.holo);
    }

    // 균형점
    final e0 = pt(SailCurveModel.q0, m.p0);
    final e1 = pt(m.q1, m.p1);
    final guide = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var x = left; x < e1.dx; x += 7) {
      canvas.drawLine(Offset(x, e1.dy), Offset(math.min(e1.dx, x + 3.5), e1.dy), guide);
    }
    for (var y = e1.dy; y < top + h; y += 7) {
      canvas.drawLine(Offset(e1.dx, y), Offset(e1.dx, math.min(top + h, y + 3.5)), guide);
    }
    if (dMoved || sMoved) {
      canvas.drawCircle(
          e0,
          5,
          Paint()
            ..color = Colors.white70
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6);
    }
    final up = m.p1 > m.p0 + 0.5, down = m.p1 < m.p0 - 0.5;
    final eColor = up ? SailColors.danger : (down ? SailColors.good : Colors.white);
    canvas.drawCircle(e1, 6.5, Paint()..color = eColor);
    canvas.drawCircle(
        e1,
        6.5,
        Paint()
          ..color = SailColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);
    canvas.restore();

    // 라벨
    _text(canvas, 'E1', e1 + const Offset(8, -16), eColor, 12, bold: true);
    if (dMoved || sMoved) _text(canvas, 'E0', e0 + const Offset(-20, 4), Colors.white70, 11);
    _text(canvas, sailFmt(m.p1.round()), Offset(2, (e1.dy - 7).clamp(top, top + h - 12)), eColor, 10, bold: true, maxW: left - 4);
    final dEnd = pt(qMax * 0.86, m.demandAt(qMax * 0.86));
    final sEnd = pt(qMax * 0.86, m.supplyAt(qMax * 0.86));
    _text(canvas, dMoved ? 'D1' : 'D', dEnd + const Offset(4, 2), SailColors.gold, 12, bold: true);
    _text(canvas, sMoved ? 'S1' : 'S', sEnd + const Offset(4, -16), SailColors.holo, 12, bold: true);
  }

  void _text(Canvas canvas, String s, Offset at, Color color, double size, {bool bold = false, double maxW = 120}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(fontFamily: fontFamily, color: color, fontSize: size, fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: maxW);
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant SailCurvePainter old) =>
      old.m.p1 != m.p1 || old.m.shiftD != m.shiftD || old.m.shiftS != m.shiftS || old.m.p0 != m.p0;
}

// ───────────────────────── 지역 분쟁 · 브랜드 ─────────────────────────

Color sailBrandColor(int b) => b >= 70 ? SailColors.good : (b >= 40 ? SailColors.holo : (b >= 20 ? SailColors.warn : SailColors.danger));

/// 분쟁이 터지면 뜨는 기업 의사결정 팝업(화면 위 모달).
class SailConflictSheet extends StatelessWidget {
  const SailConflictSheet({super.key, required this.c, required this.conflict});
  final SailController c;
  final SailConflict conflict;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final port = sailPort(conflict.portId).name;
    final near = conflict.nearPorts.map((p) => sailPort(p).name).join('·');
    final left = math.max(0, conflict.endDay - e.dayAt(now)).ceil();
    final b = c.state.brand;
    final g = e.brandGrade;
    Widget choice(SailConflictChoice ch, IconData icon, Color color, List<String> lines, {bool enabled = true}) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _box(
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(ch.label, style: kSailBody.copyWith(fontWeight: FontWeight.w900, color: color))),
              ]),
              for (final l in lines) Text('• $l', style: kSailBody.copyWith(fontSize: 12.5)),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: SailHoloButton(
                  key: ValueKey('sail-conflict-pick-${ch.name}'),
                  dense: true,
                  color: color,
                  label: '이걸로 결정',
                  onPressed: enabled
                      ? () {
                          final r = c.decideConflict(ch);
                          if (!r.ok) _toast(context, r.message);
                        }
                      : null,
                ),
              ),
            ]),
            border: color.withValues(alpha: 0.8),
            key: ValueKey('sail-conflict-${ch.name}'),
          ),
        );
    return Positioned.fill(
      key: const ValueKey('sail-conflict-sheet'),
      child: ColoredBox(
        color: const Color(0x99000814),
        child: Center(
          child: LayoutBuilder(builder: (context, box) {
            return ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 680, maxHeight: box.maxHeight - 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SailPanelFrame(
                  title: '${conflict.title} · 기업 의사결정',
                  icon: Icons.local_fire_department_rounded,
                  onClose: c.closeConflict,
                  footer: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const ValueKey('sail-conflict-later'),
                      onPressed: c.closeConflict,
                      child: const Text('나중에 결정할게요 (상단 「분쟁 결정」)', style: TextStyle(color: SailColors.textDim)),
                    ),
                  ),
                  children: [
                    Text(conflict.headline, style: kSailBody.copyWith(color: SailColors.warn, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    _box(
                      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('영향 (끝까지 $left일)', style: kSailDim.copyWith(color: SailColors.holo, fontWeight: FontWeight.w800)),
                        Text('• $port: 식량·필수품(설탕·차·모직물·목재) ▲${((kSailConflictEssentialMul - 1) * 100).round()}%, 사치품 ▼${((1 - kSailConflictLuxuryMul) * 100).round()}%',
                            style: kSailBody.copyWith(fontSize: 12.5)),
                        if (near.isNotEmpty)
                          Text('• 이웃 항구($near): 필수품 ▲${((kSailConflictNearEssentialMul - 1) * 100).round()}%', style: kSailBody.copyWith(fontSize: 12.5)),
                        Text('• $port에 닿는 항로: 습격 위험 +${(kSailConflictRaidAdd * 100).round()}%p (우회하면 위험 대신 시간 +${((kSailDetourDaysMul - 1) * 100).round()}%)',
                            style: kSailBody.copyWith(fontSize: 12.5)),
                      ]),
                    ),
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.workspace_premium_rounded, color: sailBrandColor(b), size: 18),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text('지금 브랜드 이미지 $b · ${g.label}', style: kSailBody.copyWith(fontWeight: FontWeight.w800, color: sailBrandColor(b))),
                      ),
                    ]),
                    choice(SailConflictChoice.aid, Icons.volunteer_activism_rounded, SailColors.good, [
                      '지금: 지원금 ${sailFmt(kSailAidCost)}두캇 (식량·물자 보내기)',
                      '브랜드 이미지 +$kSailAidBrand → 70 이상이면 프리미엄 판매율↑ · 파는 값↑ · 입항세↓ · 흥정↑',
                      '$port 신뢰도 +$kSailAidTrust',
                    ], enabled: c.state.gold >= kSailAidCost),
                    choice(SailConflictChoice.profiteer, Icons.trending_up_rounded, SailColors.danger, [
                      '지금: 분쟁 특수 고가 납품 +${sailFmt(kSailProfiteerGain)}두캇',
                      '브랜드 이미지 $kSailProfiteerBrand → 40 미만이면 프리미엄 판매율↓ · 파는 값↓ (불매 위기면 입항세↑)',
                      if (near.isNotEmpty) '이웃 항구($near) 신뢰도 $kSailProfiteerTrust',
                    ]),
                    choice(SailConflictChoice.neutral, Icons.alt_route_rounded, SailColors.holo, [
                      '브랜드 이미지 그대로',
                      '$port에 닿는 항로는 돌아가요: 습격 위험 대신 항해 시간 +${((kSailDetourDaysMul - 1) * 100).round()}% (급여·보급품 ↑)',
                    ]),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// 항구 정보 패널의 브랜드 이미지 카드.
class SailBrandCard extends StatelessWidget {
  const SailBrandCard({super.key, required this.c});
  final SailController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final b = c.state.brand;
    final g = e.brandGrade;
    final day = e.dayAt(now);
    final seen = c.state.conflictsOn ? [for (final x in e.seasonConflicts) if (x.startDay <= day) x] : const <SailConflict>[];
    return _box(
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.workspace_premium_rounded, color: sailBrandColor(b), size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text('브랜드 이미지 $b / 100 · ${g.label}',
                key: const ValueKey('sail-brand-value'), style: kSailBody.copyWith(fontWeight: FontWeight.w900, color: sailBrandColor(b))),
          ),
          const SailInfoButton(
            key: ValueKey('sail-info-brand'),
            title: '브랜드 이미지',
            lines: [
              '등급: 0~19 불매 위기 · 20~39 평판 주의 · 40~69 보통 · 70~84 믿음직한 상단 · 85~ 존경받는 상단',
              '70 이상이면 프리미엄 판매율↑ · 파는 값↑ · 입항세↓ · 흥정 성공률↑이에요.',
              '40 미만이면 프리미엄 판매율↓ · 파는 값↓이고, 불매 위기(20 미만)에는 입항세가 올라가요.',
              '지역 분쟁 때 고른 기업 결정(인도적 지원·고가 판매·중립)이 브랜드 이미지를 바꿔요. 브랜드는 다음 시즌으로 이어져요.',
            ],
          ),
        ]),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: b / 100, color: sailBrandColor(b), backgroundColor: SailColors.holoDim, minHeight: 6),
        const SizedBox(height: 4),
        Text('효과: ${g.effect}', style: kSailBody.copyWith(fontSize: 12.5)),
        if (!c.state.conflictsOn)
          const Text('이번 시즌은 지역 분쟁 이벤트가 꺼져 있어요.', style: kSailDim)
        else if (seen.isEmpty)
          const Text('이번 시즌에는 아직 지역 분쟁이 없었어요.', style: kSailDim)
        else
          for (final x in seen)
            Text(
              '• ${x.title} · ${x.activeAt(day) ? '진행 중' : '끝남'} · '
              '${c.state.conflictChoices[x.id]?.label ?? (x.activeAt(day) ? '결정 전' : '결정 안 함')}',
              style: kSailBody.copyWith(fontSize: 12.5),
            ),
      ]),
      border: sailBrandColor(b).withValues(alpha: 0.7),
      key: const ValueKey('sail-brand-card'),
    );
  }
}

// ───────────────────────── 전문가 · 항해 아이템 ─────────────────────────

/// 항해 아이템 선택 칩.
class SailItemChip extends StatelessWidget {
  const SailItemChip({super.key, required this.kind, required this.count, required this.selected, required this.onChanged});
  final SailItemKind kind;
  final int count;
  final bool selected;
  final ValueChanged<bool> onChanged;

  static IconData iconOf(SailItemKind k) => switch (k) {
        SailItemKind.shield => Icons.shield_rounded,
        SailItemKind.tailwind => Icons.air_rounded,
        SailItemKind.compass => Icons.explore_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(iconOf(kind), size: 16, color: count > 0 ? SailColors.gold : SailColors.textDim),
      label: Text('${kind.label} ×$count'),
      tooltip: kind.help,
      selected: selected && count > 0,
      onSelected: count > 0 ? onChanged : null,
    );
  }
}

/// 출항 계획 패널의 「⑥ 전문가 · 항해 아이템」.
class SailAdvisorSection extends StatelessWidget {
  const SailAdvisorSection({
    super.key,
    required this.c,
    required this.plan,
    required this.est,
    required this.items,
    required this.onItems,
    required this.onApplyAdvice,
  });

  final SailController c;
  final SailPlan plan;
  final SailEstimate est;
  final Set<SailItemKind> items;
  final ValueChanged<Set<SailItemKind>> onItems;
  final void Function(String dest, String routeId) onApplyAdvice;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    final acct = e.advisorActive(SailAdvisor.accountant, now);
    final nav = e.advisorActive(SailAdvisor.navigator, now);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Expanded(child: Text('⑥ 전문가 · 항해 아이템', style: kSailDim)),
        SailChip('${c.wallet.currencyLabel} ${c.orbs}개', color: SailColors.gold, icon: Icons.blur_circular_rounded),
      ]),
      const SizedBox(height: 4),
      if (acct) _accountant(e, now) else _hire(context, SailAdvisor.accountant, 'sail-hire-accountant'),
      const SizedBox(height: 6),
      if (nav) _navigator(e, now) else _hire(context, SailAdvisor.navigator, 'sail-hire-navigator'),
      const SizedBox(height: 6),
      Wrap(spacing: 6, runSpacing: 4, children: [
        for (final k in const [SailItemKind.shield, SailItemKind.tailwind])
          SailItemChip(
            key: ValueKey('sail-item-${k.name}'),
            kind: k,
            count: c.itemCounts[k] ?? 0,
            selected: items.contains(k),
            onChanged: (v) => onItems(v ? ({...items, k}) : ({...items}..remove(k))),
          ),
      ]),
      Text(
        items.isEmpty
            ? '항해 전용 아이템: 보호막 = 폭풍·해적 피해 50% 경감, 순풍 = 항해 시간 25% 단축 (출항할 때 1개씩 써요).'
            : '이번 항해에 쓸 아이템: ${items.map((k) => k.label).join(', ')} (출항할 때 1개씩 써요)',
        style: kSailDim,
      ),
    ]);
  }

  Widget _hire(BuildContext context, SailAdvisor a, String key) => _box(
        Row(children: [
          SailCrewPortrait(
            a == SailAdvisor.accountant ? 'accountant' : 'trade_advisor',
            size: 52,
            elite: true,
            semanticLabel: '${a.label} 대표 초상화',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.label, style: kSailBody.copyWith(fontWeight: FontWeight.w800)),
              Text(a.help, style: kSailDim),
            ]),
          ),
          const SizedBox(width: 6),
          SailHoloButton(
            key: ValueKey(key),
            dense: true,
            color: SailColors.gold,
            label: '고용 (구슬 ${a.orbCost})',
            onPressed: () async {
              final err = await c.hireAdvisor(a);
              if (err != null && context.mounted) _toast(context, err);
            },
          ),
        ]),
      );

  Widget _accountant(SailEngine e, int now) {
    final l = est.ledger;
    final crates = plan.crates;
    final breakEven = crates > 0 ? (l.totalCost / crates).ceil() : null;
    return _box(
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const SailCrewPortrait('accountant', size: 38, elite: true, semanticLabel: '회계사 대표 초상화'),
          const SizedBox(width: 6),
          const Expanded(child: Text('회계사 분석', style: TextStyle(color: SailColors.good, fontWeight: FontWeight.w900, fontSize: 13.5))),
          SailChip('남은 ${sailDuration(e.advisorRemainingMs(SailAdvisor.accountant, now))}', color: SailColors.textDim),
        ]),
        _kv('총비용(원가 + 운송)', '${sailFmt(l.totalCost)}두캇', keyName: 'sail-acct-cost'),
        _kv('예상 매출', est.revenueKnown ? '${sailFmt(l.totalRevenue)}두캇' : '도착 항구 시세를 몰라요'),
        _kv('예상 순이익', est.revenueKnown ? '${sailSigned(l.net)}두캇' : '-',
            bold: true, color: !est.revenueKnown ? null : (l.net >= 0 ? SailColors.good : SailColors.danger), keyName: 'sail-acct-net'),
        if (breakEven != null) _kv('손익분기 판매가(상자당)', '${sailFmt(breakEven)}두캇 이상'),
        const Text('회계사가 계산해 줬으니 이번 출항은 계산 미션 보너스가 없어요.', style: kSailDim),
      ]),
      border: SailColors.good.withValues(alpha: 0.7),
      key: const ValueKey('sail-acct-voyage'),
    );
  }

  Widget _navigator(SailEngine e, int now) {
    final adv = e.adviseVoyage(plan, now);
    final best = adv.best;
    return _box(
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const SailCrewPortrait('trade_advisor', size: 38, elite: true, semanticLabel: '항해·무역 전문가 대표 초상화'),
          const SizedBox(width: 6),
          const Expanded(child: Text('항해·무역 전문가 조언', style: TextStyle(color: SailColors.holo, fontWeight: FontWeight.w900, fontSize: 13.5))),
          SailChip('남은 ${sailDuration(e.advisorRemainingMs(SailAdvisor.navigator, now))}', color: SailColors.textDim),
        ]),
        if (adv.warnings.isEmpty) const Text('• 지금은 분쟁·폭풍 경보가 없어요.', style: kSailBody),
        for (final w in adv.warnings) Text('• $w', style: kSailBody.copyWith(color: SailColors.warn, fontSize: 12.5)),
        if (best != null) ...[
          const SizedBox(height: 4),
          Text(
            '추천 목적지: ${sailPort(best.dest).name} · 안전 최적 항로: ${best.option.route.name}',
            key: const ValueKey('sail-nav-recommend'),
            style: kSailBody.copyWith(fontWeight: FontWeight.w900, color: SailColors.gold),
          ),
          Text(
            '위험 ${best.option.riskLevel.label} · ${best.option.baseDays.toStringAsFixed(1)}일'
            '${best.net == null ? ' · 화물을 실으면 예상 순이익도 알려 줘요' : ' · 예상 순이익 ${sailSigned(best.net!)} (습격 손실 감안 ${sailSigned(best.riskAdjustedNet!)})'}',
            style: kSailBody.copyWith(fontSize: 12.5),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: SailHoloButton(
              key: const ValueKey('sail-apply-advice'),
              dense: true,
              icon: Icons.check_rounded,
              label: '추천대로 설정',
              onPressed: best.dest == plan.dest && best.option.route.id == plan.routeId
                  ? null
                  : () => onApplyAdvice(best.dest, best.option.route.id),
            ),
          ),
        ],
      ]),
      border: SailColors.holo.withValues(alpha: 0.7),
      key: const ValueKey('sail-nav-voyage'),
    );
  }
}

/// 판매 팝업의 회계사 카드(추천 판매가 · 추천 전략 · 예상 최대 순이익).
class SailAccountantSaleCard extends StatelessWidget {
  const SailAccountantSaleCard({super.key, required this.c, required this.goodId, required this.qty, required this.onApply, required this.onHired});
  final SailController c;
  final String goodId;
  final int qty;
  final void Function(SailPriceTier tier, SailDiffStrategy diff) onApply;
  final VoidCallback onHired;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final now = c.now();
    if (!e.advisorActive(SailAdvisor.accountant, now)) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: _box(
          Row(children: [
            const SailCrewPortrait('accountant', size: 42, elite: true, semanticLabel: '회계사 대표 초상화'),
            const SizedBox(width: 7),
            Expanded(child: Text('회계사를 고용하면 추천 판매가·전략·최대 순이익을 바로 알려 줘요. (구슬 ${c.orbs}개 보유)', style: kSailDim)),
            const SizedBox(width: 6),
            SailHoloButton(
              key: const ValueKey('sail-hire-accountant-sell'),
              dense: true,
              color: SailColors.gold,
              label: '고용 (구슬 ${SailAdvisor.accountant.orbCost})',
              onPressed: () async {
                final err = await c.hireAdvisor(SailAdvisor.accountant);
                if (err != null && context.mounted) _toast(context, err);
                onHired();
              },
            ),
          ]),
        ),
      );
    }
    final rec = e.recommendSale(c.portId, goodId, qty, now);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: _box(
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Row(children: [
            Icon(Icons.calculate_rounded, color: SailColors.good, size: 18),
            SizedBox(width: 4),
            Expanded(child: Text('회계사 추천', style: TextStyle(color: SailColors.good, fontWeight: FontWeight.w900, fontSize: 13.5))),
          ]),
          if (rec == null)
            const Text('지금은 팔 수 있는 조합이 없어요.', style: kSailBody)
          else ...[
            _kv('추천 판매가', '${rec.tier.label} (${sailFmt(rec.listUnit)}두캇)', keyName: 'sail-acct-tier'),
            _kv('추천 차별화 전략', rec.diff.label, keyName: 'sail-acct-diff'),
            _kv('예상 최대 순이익', '${sailSigned(rec.netProfit)}두캇',
                bold: true, color: rec.netProfit >= 0 ? SailColors.good : SailColors.danger, keyName: 'sail-acct-best'),
            Align(
              alignment: Alignment.centerRight,
              child: SailHoloButton(
                key: const ValueKey('sail-acct-apply'),
                dense: true,
                icon: Icons.check_rounded,
                label: '추천대로 설정',
                onPressed: () => onApply(rec.tier, rec.diff),
              ),
            ),
          ],
        ]),
        border: SailColors.good.withValues(alpha: 0.7),
      ),
    );
  }
}
