/// 학습 중간에 나왔을 때 가끔 띄우는 「아직 조금 어렵나요?」 팝업과 연결 함수.
///
/// 가로모드 전용: 왼쪽에는 호롱이와 다정한 질문, 오른쪽에는 추천 아랫단원 카드(최대 2개),
/// 아래에는 「괜찮아요, 나중에 볼게요」 · 「오늘은 안 보기」.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_nudge/lower_content_mapper.dart';
import 'package:morpheusmath/core/learning_nudge/mid_exit_nudge_store.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

export 'package:morpheusmath/core/learning_nudge/lower_content_mapper.dart';
export 'package:morpheusmath/core/learning_nudge/mid_exit_nudge_store.dart';

/// 연습 화면처럼 끝났는지 결과값으로 알 수 없는 화면에서 완료 여부를 받아 오는 표시.
class LearningExitFlag {
  bool completed = false;
}

enum MidExitChoice { later, muteToday, moved }

class MidExitDialogResult {
  const MidExitDialogResult(this.choice, [this.target]);
  final MidExitChoice choice;
  final LowerContentTarget? target;
}

/// 학습 화면에서 돌아온 직후 부른다.
///
/// [completed] 가 true 이거나 [stayed] 가 너무 짧으면 아무것도 하지 않는다.
/// 간헐 규칙을 통과하고 추천할 아랫단원이 있을 때만 팝업을 띄운다.
/// 추천 카드를 누르면 그 단원으로 이동한다. 팝업을 띄웠으면 true.
Future<bool> maybeShowMidExitSupportDialog(
  BuildContext context, {
  required bool completed,
  required Duration stayed,
  required List<LowerContentTarget> Function() recommendations,
  MidExitNudgeStore? store,
}) async {
  if (completed || !context.mounted) return false;
  final MidExitNudgeStore s;
  try {
    s = store ?? await MidExitNudgeStore.open();
  } catch (_) {
    return false;
  }
  if (stayed < s.policy.minStay) return false;
  final targets = recommendations().take(LowerContentMapper.maxTargets).toList();
  if (targets.isEmpty) return false;
  final show = await s.registerExit(completed: completed, stayed: stayed);
  if (!show || !context.mounted) return false;
  await s.markShown();
  if (!context.mounted) return false;
  final result = await showMidExitSupportDialog(context, targets: targets);
  if (result == null) return true;
  if (result.choice == MidExitChoice.muteToday) {
    await s.muteToday();
  } else if (result.choice == MidExitChoice.moved && result.target != null && context.mounted) {
    await result.target!.open(context);
  }
  return true;
}

Future<MidExitDialogResult?> showMidExitSupportDialog(
  BuildContext context, {
  required List<LowerContentTarget> targets,
}) {
  return showDialog<MidExitDialogResult>(
    context: context,
    barrierColor: const Color(0x99000000),
    builder: (ctx) => MidExitSupportDialog(targets: targets),
  );
}

class MidExitSupportDialog extends StatelessWidget {
  const MidExitSupportDialog({super.key, required this.targets});

  final List<LowerContentTarget> targets;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shown = targets.take(LowerContentMapper.maxTargets).toList();
    return Theme(
      data: EyChrome.theme(Theme.of(context)),
      child: Dialog(
        key: const ValueKey('mid-exit-nudge-dialog'),
        backgroundColor: EyChrome.paperCard,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: EyChrome.line, width: 1.4),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 720, maxHeight: size.height - 24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 42, child: _QuestionPane()),
                      const SizedBox(width: 14),
                      Container(width: 1.2, height: 150, color: EyChrome.line),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 58,
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                '먼저 다져 보면 좋은 곳',
                                style: TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              for (final (i, t) in shown.indexed) ...[
                                if (i > 0) const SizedBox(height: 8),
                                _TargetCard(index: i, target: t),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      key: const ValueKey('mid-exit-nudge-mute'),
                      style: TextButton.styleFrom(foregroundColor: EyChrome.inkSoft),
                      onPressed: () => Navigator.of(context).pop(const MidExitDialogResult(MidExitChoice.muteToday)),
                      child: const Text('오늘은 안 보기', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const ValueKey('mid-exit-nudge-later'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: EyChrome.ink,
                        side: const BorderSide(color: EyChrome.seal, width: 1.4),
                        minimumSize: const Size(0, 42),
                      ),
                      onPressed: () => Navigator.of(context).pop(const MidExitDialogResult(MidExitChoice.later)),
                      child: const Text('괜찮아요, 나중에 볼게요', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionPane extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ElemHollongAvatar(size: 64),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: EyChrome.teacherBubble,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: EyChrome.keyBorder.withValues(alpha: 0.6)),
            ),
            child: const Text(
              '혹시 지금 내용이 조금 어렵게 느껴졌나요?',
              key: ValueKey('mid-exit-nudge-question'),
              textAlign: TextAlign.center,
              style: TextStyle(color: EyChrome.teacherInk, fontSize: 17, fontWeight: FontWeight.w900, height: 1.35),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '그렇다면 이어지는 앞 단원부터 가볍게 다시 봐도 좋아요.',
            textAlign: TextAlign.center,
            style: TextStyle(color: EyChrome.inkSoft, fontSize: 13, fontWeight: FontWeight.w600, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.index, required this.target});

  final int index;
  final LowerContentTarget target;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EyChrome.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: EyChrome.seal, width: 1.4),
      ),
      child: InkWell(
        key: ValueKey('mid-exit-nudge-target-$index'),
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).pop(MidExitDialogResult(MidExitChoice.moved, target)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      target.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: EyChrome.ink, fontSize: 16, fontWeight: FontWeight.w900, height: 1.25),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      target.reason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: EyChrome.inkSoft, fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded, color: EyChrome.seal),
            ],
          ),
        ),
      ),
    );
  }
}
