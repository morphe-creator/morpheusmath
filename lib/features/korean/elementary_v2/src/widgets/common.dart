/// 초1~2 시범 챕터 공용 위젯: 글자 스타일, 큰 버튼, 읽어주기(TTS) 버튼, 호롱이 말풍선, 반짝 연출.
library;

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/models.dart';
import 'layout.dart';
import 'tap_fx.dart';

export 'layout.dart' show ElemKoBreak;
export 'tap_fx.dart';

const Color kBg = Color(0xFFFFF8E7);
const Color kText = Color(0xFF2B2118);
const Color kSubText = Color(0xFF6B5646);
const Color kGreen = Color(0xFF3F9E5A);
const Color kGreenSoft = Color(0xFFDDF5D8);
const Color kSun = Color(0xFFFFC53D);
const Color kSunSoft = Color(0xFFFFEFC2);
const Color kCoralSoft = Color(0xFFFFE3D6);
const Color kSky = Color(0xFF4DABF7);

TextStyle kStyle(double size, {FontWeight weight = FontWeight.w700, Color color = kText, double height = 1.4}) =>
    TextStyle(fontFamily: 'ElemKoK', fontSize: size, fontWeight: weight, color: color, height: height);

/// 챕터 전체가 공유하는 환경(읽어주기·효과음·읽기 상태 콜백).
class ChapterEnv {
  const ChapterEnv({this.speaker = const ElemKoSilentSpeaker(), this.onSfx, this.onTtsState});
  final ElemKoSpeaker speaker;
  final ElemKoSfxCallback? onSfx;
  final ElemKoTtsStateCallback? onTtsState;
  void sfx(ElemKoSfx s, [String detail = '']) => onSfx?.call(s, detail);
}

/// 터치 영역이 넉넉한 둥근 버튼.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    this.borderColor = const Color(0xFFE0CBA8),
    this.minHeight = 64,
    this.minWidth = 0,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.shadow = true,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double minHeight;
  final double minWidth;
  final EdgeInsets padding;
  final bool shadow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: PressScale(
        enabled: enabled,
        child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight, minWidth: minWidth),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: borderColor, width: 2.5),
                  boxShadow: shadow ? [BoxShadow(color: borderColor.withValues(alpha: 0.7), offset: const Offset(0, 4))] : null,
                ),
                child: Padding(padding: padding, child: Center(widthFactor: 1, child: child)),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class ElemKoNarrationScope extends InheritedWidget {
  const ElemKoNarrationScope({super.key, required this.enabled, required super.child});
  final bool enabled;

  static bool isEnabled(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ElemKoNarrationScope>()?.enabled ?? true;

  @override
  bool updateShouldNotify(ElemKoNarrationScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// 읽어주기(TTS) 토글 버튼. 눌러서 읽기 시작 → 다시 누르면 멈춤. 상태 콜백 연동.
class TtsButton extends StatefulWidget {
  const TtsButton({super.key, required this.text, required this.env, this.compact = false});
  final String text;
  final ChapterEnv env;
  final bool compact;

  @override
  State<TtsButton> createState() => _TtsButtonState();
}

class _TtsButtonState extends State<TtsButton> {
  bool _playing = false;
  int _token = 0;

  Future<void> _toggle() async {
    final env = widget.env;
    if (_playing) {
      _token++;
      setState(() => _playing = false);
      env.onTtsState?.call(widget.text, false);
      await env.speaker.stop();
      return;
    }
    final my = ++_token;
    final text = widget.text;
    setState(() => _playing = true);
    env.onTtsState?.call(text, true);
    env.sfx(ElemKoSfx.tap, 'tts');
    try {
      await env.speaker.speak(text);
    } finally {
      if (mounted && my == _token) {
        setState(() => _playing = false);
        env.onTtsState?.call(text, false);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!ElemKoNarrationScope.isEnabled(context) && _playing) {
      _token++;
      _playing = false;
    }
  }

  @override
  void didUpdateWidget(TtsButton old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text && _playing) {
      _token++;
      _playing = false;
      widget.env.onTtsState?.call(old.text, false);
      widget.env.speaker.stop();
    }
  }

  @override
  void dispose() {
    if (_playing) {
      _token++;
      widget.env.onTtsState?.call(widget.text, false);
      widget.env.speaker.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    final enabled = ElemKoNarrationScope.isEnabled(context);
    final label = !enabled ? '읽어주기 꺼짐' : (_playing ? '멈춤' : '읽어 줘요');
    final icon = !enabled ? Icons.volume_off_rounded : (_playing ? Icons.stop_rounded : Icons.volume_up_rounded);
    final min = b.ttsMin;
    final iconSize = b.icon;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: BigButton(
        semanticLabel: label,
        key: const ValueKey('elem-ko-read-aloud'),
        onTap: enabled ? _toggle : null,
        color: _playing ? kSunSoft : const Color(0xFFE4F3FF),
        borderColor: _playing ? const Color(0xFFE5A92B) : const Color(0xFF8CC4F0),
        minHeight: min,
        minWidth: min,
        padding: EdgeInsets.all(b.isTablet ? 12 : 8),
        child: Icon(icon, size: iconSize, color: const Color(0xFF1E6FB8)),
      ),
    );
  }
}

/// 호롱이 아바타(원형 초상). 고양이 귀·은설/흑설은 쓰지 않는다.
class HorongAvatar extends StatelessWidget {
  const HorongAvatar({super.key, this.size = 56});
  final double size;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '호롱이',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: Image.asset(
            'assets/images/elem_social/common/horong_avatar.webp',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: const Color(0xFFF7F1E3), alignment: Alignment.center, child: Icon(Icons.pets_rounded, size: size * 0.5)),
          ),
        ),
      ),
    );
  }
}

/// 호롱이 말풍선 (아바타 + 말)
class HorongSays extends StatelessWidget {
  const HorongSays({super.key, required this.text, this.fontSize = 20, this.tint = Colors.white, this.maxLines});
  final String text;
  final double fontSize;
  final Color tint;
  final int? maxLines;
  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      HorongAvatar(size: b.avatar),
      SizedBox(width: b.spaceSm),
      Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: b.isPhone ? 10 : (b.isTablet ? 20 : 16),
            vertical: b.isPhone ? 8 : (b.isTablet ? 14 : 12),
          ),
          decoration: BoxDecoration(
            color: tint,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(22), bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22)),
            border: Border.all(color: const Color(0xFFE0CBA8), width: 2),
          ),
          child: Text(text, maxLines: maxLines, overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis, style: kStyle(b.type(fontSize), weight: FontWeight.w700, height: b.bodyHeight)),
        ),
      ),
    ]);
  }
}

/// 말풍선(꼬리 포함) — 장면 위에 얹는 용도
class SceneBubble extends StatelessWidget {
  const SceneBubble({super.key, required this.child, this.tailLeft = true, this.color = Colors.white});
  final Widget child;
  final bool tailLeft;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubblePainter(tailLeft, color),
      child: Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 20), child: child),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.tailLeft, this.color);
  final bool tailLeft;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final body = Rect.fromLTWH(0, 0, size.width, size.height - 12);
    final rr = RRect.fromRectAndRadius(body, const Radius.circular(18));
    final tx = tailLeft ? size.width * 0.22 : size.width * 0.78;
    final tail = Path()
      ..moveTo(tx - 9, body.bottom - 1)
      ..lineTo(tx + (tailLeft ? 4 : -4), size.height)
      ..lineTo(tx + 9, body.bottom - 1)
      ..close();
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = const Color(0xFF8A6A50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round;
    final union = Path.combine(PathOperation.union, Path()..addRRect(rr), tail);
    canvas.drawShadow(union, const Color(0x33000000), 3, false);
    canvas.drawPath(union, fill);
    canvas.drawPath(union, line);
    // 꼬리 윗부분 선 가리기
    canvas.drawLine(Offset(tx - 7, body.bottom), Offset(tx + 7, body.bottom), Paint()..color = color..strokeWidth = 3.5);
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.tailLeft != tailLeft || old.color != color;
}

/// 짧게 반짝이는 별 연출 (끝나면 사라짐, 반복 없음)
class SparkleBurst extends StatelessWidget {
  const SparkleBurst({super.key, this.count = 12});
  final int count;
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOut,
        builder: (context, t, _) => CustomPaint(painter: _BurstPainter(t, count), size: Size.infinite),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.count);
  final double t;
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final ctr = size.center(Offset.zero);
    final maxR = math.min(size.width, size.height) * 0.5 + 24;
    for (var i = 0; i < count; i++) {
      final a = i * math.pi * 2 / count + 0.3;
      final r = maxR * (0.35 + 0.65 * t) * (i.isEven ? 1 : 0.7);
      final p = ctr + Offset(math.cos(a), math.sin(a)) * r;
      final s = (i % 3 + 1) * 4.0 * (1 - t * 0.5);
      final paint = Paint()..color = (i % 2 == 0 ? kSun : const Color(0xFFFF8FB1)).withValues(alpha: (1 - t).clamp(0, 1));
      final path = Path()
        ..moveTo(p.dx, p.dy - s * 1.6)
        ..quadraticBezierTo(p.dx, p.dy, p.dx + s * 1.6, p.dy)
        ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + s * 1.6)
        ..quadraticBezierTo(p.dx, p.dy, p.dx - s * 1.6, p.dy)
        ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - s * 1.6);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// 가로 화면이면 [art] | [panel] 두 칸, 세로 화면이면 위아래로 쌓는 단계 공통 틀.
/// 폰/태블릿 분기는 [ElemKoBreak]을 따른다.
class StepLayout extends StatelessWidget {
  const StepLayout({
    super.key,
    required this.art,
    required this.panel,
    this.artFooter,
    this.artFlex = 11,
    this.panelFlex = 10,
    this.panelScroll = true,
  });
  final Widget art;

  /// 그림 바로 아래에 붙는 위젯(문장 조립판 등)
  final Widget? artFooter;
  final Widget panel;
  final int artFlex;
  final int panelFlex;

  /// false면 패널에 남은 높이를 그대로 넘겨, [StepDialoguePanel]처럼 Expanded를 쓸 수 있다.
  final bool panelScroll;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final b = ElemKoBreak.fromConstraints(c, textScaler: MediaQuery.textScalerOf(context));
      final artF = b.artFlexFor(artFlex);
      final panelF = b.panelFlexFor(panelFlex);
      Widget pane() {
        if (panelScroll) return SingleChildScrollView(padding: b.panelInset, child: panel);
        return Padding(padding: b.panelInset, child: panel);
      }

      if (b.splitSideBySide) {
        final artPad = b.isTablet ? const EdgeInsets.fromLTRB(12, 4, 8, 8) : b.artInset;
        final artColumn = artFooter == null
            ? art
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: art),
                SizedBox(height: b.spaceMd),
                artFooter!,
              ]);
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(flex: artF, child: Padding(padding: artPad, child: artColumn)),
          Expanded(flex: panelF, child: pane()),
        ]);
      }
      if (!panelScroll) {
        final footer = artFooter;
        final frac = footer != null
            ? (b.textScale >= 1.25 ? 0.16 : 0.22)
            : (b.textScale >= 1.25 ? 0.26 : 0.34);
        final artMax = (c.maxHeight * frac).clamp(80.0, 220.0);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: artMax,
            child: Padding(
              padding: EdgeInsets.fromLTRB(b.stackInset.left, b.stackInset.top, b.stackInset.right, 0),
              child: art,
            ),
          ),
          if (footer != null) Padding(padding: EdgeInsets.fromLTRB(b.stackInset.left, b.spaceMd, b.stackInset.right, 0), child: footer),
          Expanded(child: Padding(padding: b.stackInset, child: panel)),
        ]);
      }
      return SingleChildScrollView(
        padding: b.stackInset,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(aspectRatio: b.isTablet ? 1.5 : 1.6, child: art),
          if (artFooter != null) ...[SizedBox(height: b.spaceMd), artFooter!],
          SizedBox(height: b.spaceLg),
          panel,
        ]),
      );
    });
  }
}

/// 둥근 카드 상자
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.color = Colors.white, this.border = const Color(0xFFE8D6B5), this.padding});
  final Widget child;
  final Color color;
  final Color border;
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding ?? ElemKoBreak.of(context).cardPad,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22), border: Border.all(color: border, width: 2.5)),
        child: child,
      );
}
