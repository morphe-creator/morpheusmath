import 'package:flutter/material.dart';
import 'package:morpheusmath/features/korean/elementary_v2/src/widgets/layout.dart';

/// Matches the elementary Korean wide-screen policy while preserving an
/// accessibility fallback for very narrow windows.
class ElementaryEnglishSplit extends StatelessWidget {
  const ElementaryEnglishSplit({
    super.key,
    required this.material,
    required this.activity,
    required this.activityScrollKey,
    required this.materialKey,
    required this.activityKey,
  });

  final Widget material, activity;
  final Key activityScrollKey, materialKey, activityKey;

  @override
  Widget build(BuildContext context) {
    final profile = ElemKoBreak.of(context);
    final left = KeyedSubtree(key: materialKey, child: material);
    final right = KeyedSubtree(key: activityKey, child: activity);
    return LayoutBuilder(
      builder: (context, frame) {
        final split = profile.splitSideBySide && frame.maxWidth >= 680;
        if (!split) {
          return SingleChildScrollView(
            key: activityScrollKey,
            primary: false,
            padding: profile.stackInset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                left,
                SizedBox(height: profile.spaceMd),
                right,
              ],
            ),
          );
        }
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Row(
              key: const ValueKey('english-reading-landscape-split'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: profile.isPhoneLandscape ? 10 : 12,
                  child: SingleChildScrollView(
                    primary: false,
                    padding: profile.artInset,
                    child: left,
                  ),
                ),
                Expanded(
                  flex: 11,
                  child: SingleChildScrollView(
                    key: activityScrollKey,
                    primary: false,
                    padding: profile.panelInset,
                    child: right,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
