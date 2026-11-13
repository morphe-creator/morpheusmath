import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/history/data/history_timeline.dart';
import 'package:morpheusmath/features/history/presentation/history_event_card.dart';
import 'package:morpheusmath/features/history/presentation/history_timeline_memorize_dialog.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 시대별 한국사 연표. 우리역사넷 주요 연표를 교실 읽기로 옮긴 화면.
class HistoryTimelineScreen extends StatefulWidget {
  const HistoryTimelineScreen({super.key});

  @override
  State<HistoryTimelineScreen> createState() => _HistoryTimelineScreenState();
}

class _HistoryTimelineScreenState extends State<HistoryTimelineScreen> {
  var _index = 0;

  HistoryTimelineEra get _era => HistoryTimeline.eras[_index];

  @override
  Widget build(BuildContext context) {
    final era = _era;
    return PopScope(
      // 단독 위젯 테스트와 일반 Navigator에서도 안전하게 동작하도록
      // GoRouter 컨텍스트 대신 현재 Navigator의 pop 가능 여부를 사용한다.
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.classroomHistory);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF120C08),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Image.asset(
                era.backdrop,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    const ColoredBox(color: Color(0xFF1A140C)),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xCC120C08),
                      Color(0x66120C08),
                      Color(0xE0120C08),
                    ],
                    stops: [0, 0.38, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.classroomHistory);
                            }
                          },
                          icon: const Icon(Icons.arrow_back_rounded),
                          color: Colors.white,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.1,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            '한국사 연표',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              inherit: false,
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              fontFamilyFallback: AppTypography.fontFallback,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => showHistoryTimelineMemorizeDialog(
                            context,
                            era: _era,
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: LabChrome.creamSoft,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.1,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 40),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: BorderSide(
                                color: LabChrome.cream.withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                          child: const Text(
                            '연표 암기',
                            style: TextStyle(
                              inherit: false,
                              color: Color(0xFFFFF6E4),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              fontFamilyFallback: AppTypography.fontFallback,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                        const WalletStarAppBarAction(focus: StarKind.blue),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      scrollDirection: Axis.horizontal,
                      itemCount: HistoryTimeline.eras.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final item = HistoryTimeline.eras[i];
                        final on = i == _index;
                        return Material(
                          color: on ? const Color(0xFF6D4C41) : LabChrome.navy,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: () => setState(() => _index = i),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: on
                                      ? LabChrome.cream
                                      : LabChrome.cream.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                item.titleKo,
                                style: TextStyle(
                                  inherit: false,
                                  color: on
                                      ? LabChrome.creamSoft
                                      : LabChrome.cream,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  height: 1.0,
                                  fontFamilyFallback:
                                      AppTypography.fontFallback,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      '${era.spanKo}\n항목을 터치해 역사 카드를 펼쳐 보세요',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        inherit: false,
                        color: LabChrome.cream.withValues(alpha: 0.78),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        fontFamilyFallback: AppTypography.fontFallback,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      itemCount: era.events.length,
                      itemBuilder: (context, i) {
                        final e = era.events[i];
                        const highSchoolBorder = Color(0xFFA98274);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => showHistoryEventCard(
                                context,
                                era: era,
                                event: e,
                              ),
                              child: Ink(
                                decoration: BoxDecoration(
                                  color: const Color(0xCC1A140C),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: e.isHighSchool
                                        ? highSchoolBorder
                                        : LabChrome.cream.withValues(
                                            alpha: 0.28,
                                          ),
                                    width: e.isHighSchool ? 2 : 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    10,
                                    12,
                                    10,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 108,
                                        child: Text(
                                          e.yearKo,
                                          maxLines: 3,
                                          style: const TextStyle(
                                            inherit: false,
                                            color: Color(0xFFFFE082),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            height: 1.25,
                                            fontFamilyFallback:
                                                AppTypography.fontFallback,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    e.titleKo,
                                                    style: const TextStyle(
                                                      inherit: false,
                                                      color: Color(0xFFFFF6E4),
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      height: 1.3,
                                                      fontFamilyFallback:
                                                          AppTypography
                                                              .fontFallback,
                                                      decoration:
                                                          TextDecoration.none,
                                                    ),
                                                  ),
                                                ),
                                                if (e.isHighSchool) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: highSchoolBorder
                                                          .withValues(
                                                            alpha: 0.2,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            999,
                                                          ),
                                                      border: Border.all(
                                                        color: highSchoolBorder,
                                                      ),
                                                    ),
                                                    child: const Text(
                                                      '고등',
                                                      style: TextStyle(
                                                        inherit: false,
                                                        color: Color(
                                                          0xFFFFE4D7,
                                                        ),
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        height: 1.2,
                                                        fontFamilyFallback:
                                                            AppTypography
                                                                .fontFallback,
                                                        decoration:
                                                            TextDecoration.none,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            if (e.noteKo.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                e.noteKo,
                                                style: TextStyle(
                                                  inherit: false,
                                                  color: LabChrome.cream
                                                      .withValues(alpha: 0.78),
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.35,
                                                  fontFamilyFallback:
                                                      AppTypography
                                                          .fontFallback,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Text(
                      HistoryTimeline.sourceKo,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        inherit: false,
                        color: LabChrome.cream.withValues(alpha: 0.55),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        fontFamilyFallback: AppTypography.fontFallback,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
