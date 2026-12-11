import 'package:flutter/material.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_recaps.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart'
    show EyPaperCard;

class InformaticsRecapCard extends StatelessWidget {
  const InformaticsRecapCard({super.key, required this.recap});

  final InformaticsRecap recap;

  void _open(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (routeContext) => ElemPageScaffold(
          title: '한눈에 정리',
          onBack: () => Navigator.of(routeContext).pop(),
          body: _RecapPoster(recap: recap),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => EyPaperCard(
    padding: EdgeInsets.zero,
    child: Material(
      color: EyChrome.paperCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('informatics-recap-open'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(context),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final bodyScale = MediaQuery.textScalerOf(context).scale(16);
            final compact =
                bounds.maxHeight < 290 ||
                bounds.maxWidth < 325 ||
                bodyScale > 20;
            final pointLimit = bounds.maxHeight < 175 || bounds.maxWidth < 175
                ? 0
                : compact
                ? 1
                : 2;
            final points = recap.keyPoints.entries.take(pointLimit).toList();
            final sideBySide = points.length == 2 && bounds.maxWidth >= 465;
            final preview = [
              for (final (index, point) in points.indexed)
                _RecapPreviewTile(
                  index: index,
                  label: point.key,
                  body: point.value,
                ),
            ];
            return Center(
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.dashboard_customize_outlined,
                      color: EyChrome.seal,
                      size: compact ? 22 : 32,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      recap.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: EyChrome.seal,
                        fontSize: compact ? 16 : 21,
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (preview.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      if (sideBySide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: preview.first),
                            const SizedBox(width: 8),
                            Expanded(child: preview.last),
                          ],
                        )
                      else
                        for (final tile in preview)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: tile,
                          ),
                    ],
                    const SizedBox(height: 6),
                    const Text(
                      '눌러서 전체 보기',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: EyChrome.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _RecapPreviewTile extends StatelessWidget {
  const _RecapPreviewTile({
    required this.index,
    required this.label,
    required this.body,
  });

  final int index;
  final String label;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey('informatics-recap-preview-$index'),
    width: double.infinity,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: index == 0 ? EyChrome.choiceSelected : EyChrome.whyFill,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(
        color: index == 0 ? EyChrome.seal : EyChrome.whyBorder,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${index + 1}. $label',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: index == 0 ? EyChrome.seal : EyChrome.whyTitle,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: EyChrome.ink),
        ),
      ],
    ),
  );
}

class _RecapPoster extends StatelessWidget {
  const _RecapPoster({required this.recap});

  final InformaticsRecap recap;
  static const _icons = [
    Icons.lightbulb_outline,
    Icons.account_tree_outlined,
    Icons.compare_arrows,
    Icons.extension_outlined,
    Icons.checklist_rtl,
  ];
  static const _inks = [
    EyChrome.seal,
    EyChrome.whyTitle,
    EyChrome.keyTitle,
    EyChrome.coreTitle,
    EyChrome.seal,
  ];
  static const _fills = [
    EyChrome.choiceSelected,
    EyChrome.whyFill,
    EyChrome.keyFill,
    EyChrome.coreFill,
    EyChrome.choiceSelected,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final twoColumns =
          bounds.maxWidth >= 680 &&
          MediaQuery.textScalerOf(context).scale(16) <= 21;
      final itemWidth = twoColumns
          ? (bounds.maxWidth - 44) / 2
          : bounds.maxWidth - 32;
      return ListView(
        key: const ValueKey('informatics-recap-scroll'),
        padding: const EdgeInsets.all(16),
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: EyChrome.seal,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                recap.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (index, point) in recap.keyPoints.entries.indexed)
                SizedBox(
                  width: itemWidth,
                  child: _RecapTile(
                    label: '핵심 ${index + 1}',
                    icon: _icons[index % _icons.length],
                    ink: _inks[index % _inks.length],
                    fill: _fills[index % _fills.length],
                    heading: point.key,
                    body: point.value,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _RecapTile(
            key: const ValueKey('informatics-recap-trap'),
            label: '주의',
            icon: Icons.tips_and_updates_outlined,
            ink: EyChrome.keyTitle,
            fill: EyChrome.keyFill,
            heading: '헷갈리기 쉬워요',
            body: recap.trap,
          ),
        ],
      );
    },
  );
}

class _RecapTile extends StatelessWidget {
  const _RecapTile({
    super.key,
    required this.label,
    required this.icon,
    required this.ink,
    required this.fill,
    required this.heading,
    required this.body,
  });
  final String label;
  final IconData icon;
  final Color ink;
  final Color fill;
  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      border: Border.all(color: ink.withValues(alpha: .42)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: ink, size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: ink, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            heading,
            style: TextStyle(
              color: ink,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            body,
            style: const TextStyle(
              color: EyChrome.ink,
              fontSize: 17,
              height: 1.4,
            ),
          ),
        ],
      ),
    ),
  );
}
