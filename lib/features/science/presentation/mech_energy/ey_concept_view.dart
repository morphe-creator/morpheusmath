import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_math_text.dart';

/// 그림 팝업. 본문에는 그림을 그리지 않고 [도형 보기]로만 연다.
Future<void> showEyFigure(BuildContext context, EyFigure figure) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      return Dialog(
        backgroundColor: EyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: size.width * 0.8,
            maxHeight: size.height * 0.92,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: ColoredBox(
                    color: Colors.white,
                    child: Image.asset(
                      figure.asset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          '그림을 불러오지 못했어요.',
                          style: TextStyle(color: EyChrome.ink),
                        ),
                      ),
                    ),
                  ),
                ),
                if (figure.caption.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  EyMathText(
                    figure.caption,
                    style: const TextStyle(
                      color: EyChrome.ink,
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    style: EyChrome.filled(),
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('닫기'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// [도형 보기] 버튼.
class EyFigureButton extends StatelessWidget {
  const EyFigureButton({super.key, required this.figure});

  final EyFigure figure;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: ValueKey('ey-figure-${figure.id}'),
      style: EyChrome.outlined(),
      onPressed: () => showEyFigure(context, figure),
      icon: const Icon(Icons.grid_on_outlined, size: 18),
      label: const Text('도형 보기'),
    );
  }
}

/// 종이 카드(사회 노트와 같은 면·테두리).
class EyPaperCard extends StatelessWidget {
  const EyPaperCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: EyChrome.paperCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EyChrome.line, width: 1.2),
      ),
      child: child,
    );
  }
}

/// 개념 한 쪽: 왼쪽 요점, 오른쪽 학생–선생님 문답.
class EyConceptPage extends StatelessWidget {
  const EyConceptPage({super.key, required this.unit, required this.section});

  final EyUnit unit;
  final EySection section;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 42,
          child: EyPaperCard(
            key: const ValueKey('ey-points'),
            child: EyPointsPane(section: section),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 58,
          child: EyPaperCard(
            key: const ValueKey('ey-dialogue'),
            child: EyDialoguePane(unit: unit, section: section),
          ),
        ),
      ],
    );
  }
}

class EyPointsPane extends StatelessWidget {
  const EyPointsPane({super.key, required this.section});

  final EySection section;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Row(
          children: [
            const _PaneLabel('요점'),
            const SizedBox(width: 8),
            Expanded(
              child: EyMathText(
                section.title,
                style: const TextStyle(
                  color: EyChrome.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final b in section.points) ...[
          EyPointBox(block: b),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class EyPointBox extends StatelessWidget {
  const EyPointBox({super.key, required this.block});

  final EyPointBlock block;

  @override
  Widget build(BuildContext context) {
    final icon = switch (block.kind) {
      EyPointKind.core => Icons.star_rounded,
      EyPointKind.why => Icons.help_outline_rounded,
      EyPointKind.key => Icons.push_pin_rounded,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: BoxDecoration(
        color: EyChrome.pointFill(block.kind),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: EyChrome.pointBorder(block.kind), width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: EyChrome.pointTitle(block.kind)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  block.title,
                  style: TextStyle(
                    color: EyChrome.pointTitle(block.kind),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final l in block.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1, right: 5),
                    child: Text(
                      '·',
                      style: TextStyle(
                        color: EyChrome.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Expanded(
                    child: EyMathText(
                      l,
                      style: const TextStyle(
                        color: EyChrome.ink,
                        fontSize: 13.5,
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

class EyDialoguePane extends StatelessWidget {
  const EyDialoguePane({super.key, required this.unit, required this.section});

  final EyUnit unit;
  final EySection section;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final bubbleMax = c.maxWidth * 0.86;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            _PaneLabel(section.isSummary ? '단원 정리' : '문답'),
            const SizedBox(height: 8),
            for (final t in section.turns) ...[
              _turn(context, t, bubbleMax),
              const SizedBox(height: 8),
            ],
            if (section.formula != null) EyFormulaCard(note: section.formula!),
          ],
        );
      },
    );
  }

  Widget _turn(BuildContext context, EyTurn t, double bubbleMax) {
    switch (t.kind) {
      case EyTurnKind.student:
      case EyTurnKind.teacher:
        final student = t.kind == EyTurnKind.student;
        const r = Radius.circular(14);
        const tight = Radius.circular(4);
        return Align(
          alignment: student ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            constraints: BoxConstraints(maxWidth: bubbleMax),
            padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
            decoration: BoxDecoration(
              color: student ? EyChrome.studentBubble : EyChrome.teacherBubble,
              borderRadius: BorderRadius.only(
                topLeft: r,
                topRight: r,
                bottomLeft: student ? tight : r,
                bottomRight: student ? r : tight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  student ? '학생' : '선생님',
                  style: TextStyle(
                    color: student ? EyChrome.studentName : EyChrome.teacherName,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                EyMathText(
                  t.text,
                  style: TextStyle(
                    color: student ? EyChrome.studentInk : EyChrome.teacherInk,
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      case EyTurnKind.figure:
        final fig = unit.figures[t.figureId];
        if (fig == null) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.center,
          child: EyFigureButton(figure: fig),
        );
      case EyTurnKind.summary:
        return EyPointBox(
          block: EyPointBlock(
            kind: EyPointKind.key,
            title: t.text,
            lines: t.lines,
          ),
        );
    }
  }
}

/// 「빠른 계산을 위한 공식 정리」 — 눌러서 펼친다.
class EyFormulaCard extends StatefulWidget {
  const EyFormulaCard({super.key, required this.note});

  final EyFormulaNote note;

  @override
  State<EyFormulaCard> createState() => _EyFormulaCardState();
}

class _EyFormulaCardState extends State<EyFormulaCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EyChrome.whyFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: EyChrome.whyBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.functions_rounded,
                    size: 18,
                    color: EyChrome.whyTitle,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.note.title,
                      style: const TextStyle(
                        color: EyChrome.whyTitle,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    _open ? '접기' : '눌러서 보기',
                    style: const TextStyle(
                      color: EyChrome.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: EyChrome.ink,
                  ),
                ],
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final l in widget.note.lines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: EyMathText(
                        l,
                        style: const TextStyle(
                          color: EyChrome.ink,
                          fontSize: 13.5,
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

class _PaneLabel extends StatelessWidget {
  const _PaneLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: EyChrome.seal,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
