import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

const _referenceLabel = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w800,
  height: 1.1,
);

/// 개념 정리와 문제 화면에서 한눈에 보기·용어 정리를 작게 연다.
class SocialReferenceButtons extends StatelessWidget {
  const SocialReferenceButtons({super.key, required this.unit});

  final SocialIntegratedUnit? unit;

  @override
  Widget build(BuildContext context) {
    final current = unit;
    if (current == null) return const SizedBox.shrink();
    final glance = _glanceSection(current);
    final hasGlossary = current.glossary.isNotEmpty;
    if (glance == null && !hasGlossary) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (glance != null)
          _ReferenceButton(
            label: '한눈에 보기',
            onPressed: () => showSocialGlanceDialog(context, current, glance),
          ),
        if (hasGlossary)
          _ReferenceButton(
            label: '용어 정리',
            onPressed: () => showSocialGlossaryDialog(context, current),
          ),
      ],
    );
  }
}

class _ReferenceButton extends StatelessWidget {
  const _ReferenceButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: SocialStudyChrome.seal,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        minimumSize: const Size(0, 28),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label, style: _referenceLabel),
    );
  }
}

SocialConceptSection? _glanceSection(SocialIntegratedUnit unit) {
  for (final section in unit.sections) {
    if (section.title == '한눈에 보기') return section;
  }
  return null;
}

Future<void> showSocialGlanceDialog(
  BuildContext context,
  SocialIntegratedUnit unit,
  SocialConceptSection section,
) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF2A241C).withValues(alpha: 0.46),
    builder: (context) {
      final size = MediaQuery.sizeOf(context);
      final width = math.min(440.0, size.width - 36);
      return Dialog(
        backgroundColor: SocialStudyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: SocialStudyChrome.line),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: width,
            maxHeight: math.min(520, size.height - 72),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 8, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        '한눈에 보기',
                        style: TextStyle(
                          color: SocialStudyChrome.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '닫기',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: SocialStudyChrome.inkSoft,
                    ),
                  ],
                ),
                Text(
                  '${unit.number}단원 · ${unit.title}',
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  [
                    if (section.points.trim().isNotEmpty) section.points.trim(),
                    if (section.body.trim().isNotEmpty) section.body.trim(),
                  ].join('\n\n'),
                  style: const TextStyle(
                    color: SocialStudyChrome.ink,
                    height: 1.5,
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

class GlossaryDialogItem {
  const GlossaryDialogItem({required this.term, required this.explanation});

  final String term;
  final String explanation;
}

Future<void> showGlossaryDialogFor(
  BuildContext context, {
  required String title,
  required String subtitle,
  required List<GlossaryDialogItem> items,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xFF2A241C).withValues(alpha: 0.46),
    builder: (context) {
      final size = MediaQuery.sizeOf(context);
      final width = math.min(440.0, size.width - 36);
      final height = math.min(560.0, size.height - 72);
      return Dialog(
        backgroundColor: SocialStudyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: SocialStudyChrome.line),
        ),
        child: SizedBox(
          width: width,
          height: height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 8, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: SocialStudyChrome.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '닫기',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: SocialStudyChrome.inkSoft,
                    ),
                  ],
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: SocialStudyChrome.inkSoft,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          color: SocialStudyChrome.paper,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: SocialStudyChrome.line),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.term,
                                style: const TextStyle(
                                  color: SocialStudyChrome.seal,
                                  fontWeight: FontWeight.w900,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.explanation,
                                style: const TextStyle(
                                  color: SocialStudyChrome.ink,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

Future<void> showSocialGlossaryDialog(
  BuildContext context,
  SocialIntegratedUnit unit,
) {
  return showGlossaryDialogFor(
    context,
    title: '용어 정리',
    subtitle: '${unit.number}단원 · ${unit.title}',
    items: [
      for (final item in unit.glossary)
        GlossaryDialogItem(term: item.term, explanation: item.explanation),
    ],
  );
}
