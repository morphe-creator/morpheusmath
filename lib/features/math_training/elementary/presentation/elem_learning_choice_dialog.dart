import 'package:flutter/material.dart';

import 'elem_math_text.dart';
import 'elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

/// Common visual shell for learning choices. Each course owns its progression
/// and decides which choices are enabled.
class ElemLearningChoiceDialog extends StatelessWidget {
  const ElemLearningChoiceDialog({
    super.key,
    required this.dialogKey,
    required this.child,
  });

  final Key dialogKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: EyChrome.theme(Theme.of(context)),
    child: Dialog(
      key: dialogKey,
      backgroundColor: EyChrome.paperCard,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: EyChrome.line),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: child,
      ),
    ),
  );
}

class ElemLearningChoiceRow extends StatelessWidget {
  const ElemLearningChoiceRow({
    super.key,
    required this.buttonKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.label,
    required this.onPick,
    this.current = false,
    this.done = false,
    this.locked = false,
    this.iconColor,
    this.gradeLabel,
    this.gradeKey,
  });

  final Key buttonKey;
  final IconData icon;
  final String title, subtitle, label;
  final bool current, done, locked;
  final Color? iconColor;
  final String? gradeLabel;
  final Key? gradeKey;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? EyChrome.seal
        : (locked ? EyChrome.inkSoft : EyChrome.ink);
    final button = current && !locked
        ? FilledButton(
            key: buttonKey,
            style: elemFilled().copyWith(minimumSize: const WidgetStatePropertyAll(Size(72, 48))),
            onPressed: onPick,
            child: Text(label),
          )
        : OutlinedButton(
            key: buttonKey,
            style: elemOutlined().copyWith(minimumSize: const WidgetStatePropertyAll(Size(64, 48))),
            onPressed: onPick,
            child: Text(label),
          );
    final description = Row(
        children: [
          if (gradeLabel case final grade?)
            Tooltip(
              message: '최고 등급 $grade',
              child: Container(
                key: gradeKey,
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: EyChrome.seal, width: 1.5),
                  color: EyChrome.paperCard,
                ),
                child: Text(grade, style: const TextStyle(color: EyChrome.seal, fontSize: 17, fontWeight: FontWeight.w900)),
              ),
            )
          else
            Icon(icon, color: iconColor ?? color, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                elemMathText(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: current ? FontWeight.w900 : FontWeight.w800,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: EyChrome.inkSoft,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: LayoutBuilder(builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        if (constraints.maxWidth < 300 || scale > 1.3) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            description,
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: button),
          ]);
        }
        return Row(children: [Expanded(child: description), const SizedBox(width: 8), button]);
      }),
    );
  }
}
