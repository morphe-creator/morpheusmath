import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/popup_figure_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/theory_scroll_more_hint.dart';

/// 좌우 대화형 개념 쪽: 학생(왼쪽) · 선생님(오른쪽) 말풍선과
/// 요점정리 카드, 눌러서 펼치는 "왜 그럴까?" 카드, 그림.
///
/// 수식은 앱 공용 수식 위젯([BoxAwareMathText])으로 그린다.
class TheoryChatView extends StatelessWidget {
  const TheoryChatView({super.key, required this.page, this.figureBuilder});

  final TheoryChatPage page;

  /// `__DIAGRAM:…__` 형태의 그림 참조를 위젯으로 바꿔 주는 콜백(선택).
  final Widget Function(String ref)? figureBuilder;

  static const Color _studentBg = Color(0xFFE6F0FA);
  static const Color _studentFg = Color(0xFF16293B);
  static const Color _teacherBg = Color(0xFFFFF3D0);
  static const Color _teacherFg = Color(0xFF3A2A00);
  static const Color _emphasis = Color(0xFFD32F2F);

  @override
  Widget build(BuildContext context) {
    final bodySize = scaledFont(context, 16);
    return TheoryScrollMoreHint(
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 6),
        vertical: scaledSpacing(context, 6),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.hasBoundedWidth ? constraints.maxWidth : 600.0;
          final bubbleMax = (w * 0.86).clamp(200.0, 760.0);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (page.title.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: scaledSpacing(context, 8)),
                  child: _richLine(
                    page.title,
                    TextStyle(
                      color: const Color(0xFFFFF59D),
                      fontSize: scaledFont(context, 17),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              for (final t in page.turns)
                Padding(
                  padding: EdgeInsets.only(bottom: scaledSpacing(context, 8)),
                  child: _turn(context, t, bubbleMax, bodySize),
                ),
              SizedBox(height: scaledSpacing(context, 14)),
            ],
          );
        },
      ),
    );
  }

  Widget _turn(
    BuildContext context,
    TheoryChatTurn t,
    double bubbleMax,
    double bodySize,
  ) {
    switch (t.kind) {
      case TheoryChatTurnKind.student:
        return _bubble(
          context,
          text: t.text,
          left: true,
          maxWidth: bubbleMax,
          bodySize: bodySize,
        );
      case TheoryChatTurnKind.teacher:
        return _bubble(
          context,
          text: t.text,
          left: false,
          maxWidth: bubbleMax,
          bodySize: bodySize,
        );
      case TheoryChatTurnKind.key:
        return _KeyCard(
          title: t.title,
          text: t.text,
          bodySize: bodySize,
        );
      case TheoryChatTurnKind.why:
        return _WhyCard(title: t.title, text: t.text, bodySize: bodySize);
      case TheoryChatTurnKind.figure:
        return _figure(context, t);
    }
  }

  Widget _bubble(
    BuildContext context, {
    required String text,
    required bool left,
    required double maxWidth,
    required double bodySize,
  }) {
    final bg = left ? _studentBg : _teacherBg;
    final fg = left ? _studentFg : _teacherFg;
    final name = left ? '학생' : '선생님';
    final nameColor = left ? const Color(0xFF1565C0) : const Color(0xFF8D5A00);
    final radius = Radius.circular(scaled(context, 16));
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 12),
        vertical: scaledSpacing(context, 9),
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.only(
          topLeft: radius,
          topRight: radius,
          bottomLeft: left ? Radius.circular(scaled(context, 4)) : radius,
          bottomRight: left ? radius : Radius.circular(scaled(context, 4)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            style: TextStyle(
              color: nameColor,
              fontSize: scaledFont(context, 12),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 3)),
          ..._richLines(
            text,
            TextStyle(
              color: fg,
              fontSize: bodySize,
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    return Align(
      alignment: left ? Alignment.centerLeft : Alignment.centerRight,
      child: bubble,
    );
  }

  Widget _figure(BuildContext context, TheoryChatTurn t) {
    var ref = t.title.trim();
    final isPopup = ref.startsWith('popup:');
    if (isPopup) ref = ref.substring('popup:'.length).trim();
    Widget? child;
    if (ref.startsWith('asset:')) {
      child = Image.asset(
        ref.substring('asset:'.length),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    } else if (ref.startsWith('__DIAGRAM:') && figureBuilder != null) {
      child = SizedBox(height: 260, child: figureBuilder!(ref));
    }
    if (isPopup) {
      return PopupFigureButton(figureRef: ref, caption: t.text);
    }
    if (child == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(scaledSpacing(context, 6)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: child,
            ),
          ),
        ),
        if (t.text.trim().isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: scaledSpacing(context, 4)),
            child: Center(
              child: _richLine(
                t.text,
                TextStyle(
                  color: Colors.white70,
                  fontSize: scaledFont(context, 13),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 여러 줄 본문을 줄마다 수식 위젯으로. 빈 줄은 문단 간격.
  static List<Widget> _richLines(String text, TextStyle style) {
    final out = <Widget>[];
    final lines = text.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) {
        out.add(SizedBox(height: (style.fontSize ?? 16) * 0.35));
        continue;
      }
      if (out.isNotEmpty && lines[i - 1].trim().isNotEmpty) {
        out.add(SizedBox(height: (style.fontSize ?? 16) * 0.2));
      }
      out.add(_richLine(line, style));
    }
    return out;
  }

  static final RegExp _mathTrigger = RegExp(r'[√^/|]');

  /// 한 줄: `**…**` 는 빨간 굵은 글씨. 수식 기호가 없는 줄은 한 문단으로 흘려 쓰고,
  /// 수식이 섞인 줄은 조각마다 수식 위젯으로 그려 이어 붙인다.
  static Widget _richLine(String line, TextStyle style) {
    if (!line.contains('**')) {
      return BoxAwareMathText(text: line, style: style);
    }
    final parts = line.split('**');
    final emphStyle = style.copyWith(
      color: _emphasis,
      fontWeight: FontWeight.w900,
    );
    if (!_mathTrigger.hasMatch(line)) {
      return Text.rich(
        TextSpan(
          style: style,
          children: [
            for (var i = 0; i < parts.length; i++)
              if (parts[i].isNotEmpty)
                TextSpan(text: parts[i], style: i.isOdd ? emphStyle : style),
          ],
        ),
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < parts.length; i++)
          if (parts[i].isNotEmpty)
            BoxAwareMathText(
              text: parts[i],
              style: i.isOdd ? emphStyle : style,
            ),
      ],
    );
  }
}

/// 요점정리(기억할 것) 카드. 제목이 ★ 로 시작하면 "핵심 문답" 강조색.
class _KeyCard extends StatelessWidget {
  const _KeyCard({
    required this.title,
    required this.text,
    required this.bodySize,
  });

  final String title;
  final String text;
  final double bodySize;

  @override
  Widget build(BuildContext context) {
    final core = title.trimLeft().startsWith('★');
    final accent = core ? const Color(0xFFFF8A80) : const Color(0xFFFFD54F);
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    return Container(
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.push_pin_rounded, size: scaled(context, 16), color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: TheoryChatView._richLine(
                  title,
                  TextStyle(
                    color: accent,
                    fontSize: scaledFont(context, 15),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 5)),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: TheoryChatView._richLine(
                l,
                TextStyle(
                  color: const Color(0xFFFFF9C4),
                  fontSize: bodySize,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "왜 그럴까?" — 눌러서 펼치는 증명 카드.
class _WhyCard extends StatefulWidget {
  const _WhyCard({
    required this.title,
    required this.text,
    required this.bodySize,
  });

  final String title;
  final String text;
  final double bodySize;

  @override
  State<_WhyCard> createState() => _WhyCardState();
}

class _WhyCardState extends State<_WhyCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF80CBC4);
    final lines =
        widget.text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: EdgeInsets.all(scaledSpacing(context, 10)),
              child: Row(
                children: [
                  Icon(
                    Icons.help_outline_rounded,
                    size: scaled(context, 18),
                    color: accent,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TheoryChatView._richLine(
                      widget.title,
                      TextStyle(
                        color: accent,
                        fontSize: scaledFont(context, 15),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    _open ? '접기' : '눌러서 보기',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: scaledFont(context, 12),
                    ),
                  ),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white70,
                  ),
                ],
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: EdgeInsets.fromLTRB(
                scaledSpacing(context, 12),
                0,
                scaledSpacing(context, 12),
                scaledSpacing(context, 10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final l in lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: TheoryChatView._richLine(
                        l,
                        TextStyle(
                          color: const Color(0xFFE0F2F1),
                          fontSize: widget.bodySize,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
