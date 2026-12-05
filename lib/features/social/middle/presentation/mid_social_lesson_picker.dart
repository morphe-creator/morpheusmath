/// 중등 사회 공통: 상단 바의 「현재 차시만」 고르기 칩(2026-12-05 t3232u).
///
/// 예전에는 화면 아래에 차시 순서 목록을 모두 늘어놓아 폰 가로 화면에서 스크롤이 필요했어요.
/// 이제 상단 바(뒤로가기와 설정 사이)에 「2/5 헌법과 기본권 보장 ▾」만 짧게 보이고,
/// 누르면 전체 차시 목록이 팝업으로 열려 고른 차시로 바로 가요. 긴 이름은 말줄임(…).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';

class MidSocLessonPicker extends StatelessWidget {
  const MidSocLessonPicker({
    super.key,
    required this.titles,
    required this.index,
    required this.accent,
    required this.onPick,
    this.doneUpTo,
  });

  /// 차시(단계) 이름들.
  final List<String> titles;

  /// 지금 차시(0부터). 목록 밖이면(예: 마무리) 칩에 「정리」로 보여요.
  final int index;
  final int accent;
  final ValueChanged<int> onPick;

  /// 이 번호 앞의 차시는 ✓(끝냄)로 보여요.
  final int? doneUpTo;

  @override
  Widget build(BuildContext context) {
    final n = titles.length;
    final inRange = index >= 0 && index < n;
    final w = MediaQuery.sizeOf(context).width;
    // 뒤로 · 다시 듣기 · 설정 자리를 빼고 남는 만큼만(좁은 세로 화면에서는 「2/5 ▾」만).
    final maxW = math.min(math.min(w * .34, 380.0), math.max(64.0, w - 360));
    final short = maxW < 130;
    final label = inRange ? (short ? '${index + 1}/$n' : '${index + 1}/$n ${titles[index]}') : (short ? '정리' : '정리 · 전체 $n차시');
    final fill = MidSocColors.tint(accent);
    final ink = MidSocColors.inkOn(accent);
    return PopupMenuButton<int>(
      key: const ValueKey('mid-soc-lesson-picker'),
      tooltip: '차시 고르기',
      position: PopupMenuPosition.under,
      constraints: BoxConstraints(minWidth: 220, maxWidth: (w * .5).clamp(260.0, 440.0)),
      initialValue: inRange ? index : null,
      onSelected: onPick,
      itemBuilder: (context) => [
        for (var i = 0; i < n; i++)
          PopupMenuItem<int>(
            key: ValueKey('mid-soc-lesson-item-$i'),
            value: i,
            height: 40,
            child: Row(children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == index ? MidSocColors.fill(accent) : ((doneUpTo ?? index) > i ? MidSocColors.goodInk : StudyColors.line),
                ),
                child: Text((doneUpTo ?? index) > i && i != index ? '✓' : '${i + 1}',
                    textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(titles[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: i == index ? FontWeight.w900 : FontWeight.w600, color: StudyColors.ink)),
              ),
            ]),
          ),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(18), border: Border.all(color: ink.withValues(alpha: .35))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(
              child: Text(label,
                  key: const ValueKey('mid-soc-lesson-current'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: ink)),
            ),
            Icon(Icons.arrow_drop_down_rounded, color: ink, size: 24),
          ]),
        ),
      ),
    );
  }
}
