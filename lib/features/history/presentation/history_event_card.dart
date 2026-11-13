import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/history/data/history_timeline.dart';
import 'package:morpheusmath/features/history/data/history_timeline_explanations.dart';

Future<void> showHistoryEventCard(
  BuildContext context, {
  required HistoryTimelineEra era,
  required HistoryTimelineEvent event,
}) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '역사 카드 닫기',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: Duration(milliseconds: reduceMotion ? 0 : 600),
    pageBuilder: (context, animation, secondaryAnimation) =>
        HistoryEventCard(era: era, event: event),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final progress = Curves.easeInOutCubic.transform(animation.value);
      final showingBack = progress < 0.5;
      final angle = showingBack ? progress * math.pi : (progress - 1) * math.pi;
      return Opacity(
        opacity: (animation.value * 5).clamp(0.0, 1.0),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: IgnorePointer(
            ignoring: animation.status != AnimationStatus.completed,
            child: showingBack
                ? ExcludeSemantics(
                    child: HistoryEventCard(
                      era: era,
                      event: event,
                      cover: true,
                    ),
                  )
                : child,
          ),
        ),
      );
    },
  );
}

class HistoryEventCard extends StatelessWidget {
  const HistoryEventCard({
    super.key,
    required this.era,
    required this.event,
    this.cover = false,
  });

  final HistoryTimelineEra era;
  final HistoryTimelineEvent event;
  final bool cover;

  @override
  Widget build(BuildContext context) {
    final explanation = HistoryTimelineExplanations.forEvent(event);
    return SafeArea(
      child: Dialog(
        backgroundColor: const Color(0xFFFFF6E4),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFBD945D), width: 2),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
          child: DefaultTextStyle(
            style: const TextStyle(
              color: Color(0xFF35251C),
              fontSize: 15,
              height: 1.6,
              fontFamilyFallback: AppTypography.fontFallback,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: const Color(0xFF493127),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_stories_rounded,
                          color: Color(0xFFFFD58B),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '역사 카드 · ${era.titleKo}',
                            style: const TextStyle(
                              color: Color(0xFFFFF6E4),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: '역사 카드 닫기',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFFFFF6E4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: cover
                      ? Center(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.history_edu_rounded,
                                    size: 72,
                                    color: Color(0xFF8B603C),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    event.yearKo,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    event.titleKo,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Scrollbar(
                          child: SingleChildScrollView(
                            key: const ValueKey('history-card-scroll'),
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.yearKo,
                                  style: const TextStyle(
                                    color: Color(0xFF855323),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    event.titleKo,
                                    style: const TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w900,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                if (event.noteKo.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    event.noteKo,
                                    style: const TextStyle(
                                      color: Color(0xFF665448),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 24),
                                _section('01  배경과 원인', explanation.cause),
                                _section('02  전개와 결과', explanation.flow),
                                _section('03  역사적 의미', explanation.meaning),
                                const Divider(color: Color(0xFFDCC8AE)),
                                const Text(
                                  '연표 참고: 국사편찬위원회 우리역사넷\n해설은 학습을 위해 쉽게 풀어 쓴 요약입니다.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF786758),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF855323),
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Text(body),
      ],
    ),
  );
}
