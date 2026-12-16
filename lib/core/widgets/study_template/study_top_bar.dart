/// 공용 학습 템플릿 상단 막대: 뒤로 · 제목(부제) · (다시 듣기) · 설정(⚙️).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_colors.dart';
import 'package:morpheusmath/core/widgets/study_template/study_settings_sheet.dart';
import 'package:morpheusmath/core/widgets/study_template/study_text_scale.dart';

class StudyTopBar extends StatelessWidget {
  const StudyTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.accent = StudyColors.accent,
    this.replayFill,
    this.onReplay,
    this.onBack,
    this.trailing,
    this.backKey = const ValueKey('study-back'),
    this.replayKey = const ValueKey('study-replay'),
    this.showSettings = true,
    this.showTextScale = true,
    this.showSound = true,
  });

  final String title;
  final String? subtitle;

  /// 다시 듣기 단추 면의 바탕색. [studyButtonFill]로 대비를 맞춘다.
  final Color accent;

  /// 면색을 이미 맞춰 둔 경우(예: 과목 크롬의 고대비 규칙) 그대로 쓴다.
  final Color? replayFill;
  final VoidCallback? onReplay;

  /// 없으면 `Navigator.maybePop`.
  final VoidCallback? onBack;
  final Widget? trailing;
  final Key backKey;
  final Key replayKey;
  final bool showSettings;
  final bool showTextScale;
  final bool showSound;

  @override
  Widget build(BuildContext context) {
    final fill = replayFill ?? studyButtonFill(accent);
    final scope = StudyScope.maybeOf(context);
    final titleSize = (scope?.layout.titleFontSize ?? 26) <= 22 ? 18.0 : 20.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 10, 4),
      child: Row(
        children: [
          IconButton(
            key: backKey,
            iconSize: 30,
            color: StudyColors.ink,
            tooltip: '뒤로',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: StudyColors.ink, fontSize: titleSize, fontWeight: FontWeight.w900),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: StudyColors.inkSoft, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
              ],
            ),
          ),
          ?trailing,
          if (onReplay != null) ...[
            const SizedBox(width: 6),
            FilledButton.icon(
              key: replayKey,
              onPressed: onReplay,
              style: FilledButton.styleFrom(
                backgroundColor: fill,
                foregroundColor: studyOnFill(fill),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              icon: const Icon(Icons.volume_up_rounded, size: 22),
              label: const Text('다시 듣기', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            ),
          ],
          if (showSettings) ...[
            const SizedBox(width: 8),
            StudySettingsButton(showTextScale: showTextScale, showSound: showSound),
          ],
        ],
      ),
    );
  }
}
