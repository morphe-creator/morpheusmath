import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/history/data/history_timeline.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 시대 연표를 year → title → note 순으로 페이드 암기하는 팝업.
Future<void> showHistoryTimelineMemorizeDialog(
  BuildContext context, {
  required HistoryTimelineEra era,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) {
      return HistoryTimelineMemorizeDialog(era: era);
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class HistoryTimelineMemorizeDialog extends StatefulWidget {
  const HistoryTimelineMemorizeDialog({
    super.key,
    required this.era,
  });

  final HistoryTimelineEra era;

  @override
  State<HistoryTimelineMemorizeDialog> createState() =>
      _HistoryTimelineMemorizeDialogState();
}

class _HistoryTimelineMemorizeDialogState
    extends State<HistoryTimelineMemorizeDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  var _index = 0;
  var _paused = false;
  var _chromeVisible = true;

  HistoryTimelineEra get _era => widget.era;

  List<HistoryTimelineEvent> get _events => _era.events;

  // Motif: HunminSpiritFadeBand — year/title/note sequential fade.
  // 0.00–0.12 year in | 0.12–0.28 title in | 0.28–0.44 note in
  // 0.44–0.78 hold | 0.78–0.95 all out | 0.95–1.00 beat → next
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9000),
    )..addStatusListener((status) {
        if (status != AnimationStatus.completed) return;
        if (!mounted || _events.isEmpty) return;
        setState(() {
          _index = (_index + 1) % _events.length;
        });
        if (!_paused) {
          _ctrl.forward(from: 0);
        }
      });
    if (_events.isNotEmpty) {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _togglePause() {
    if (_events.isEmpty) return;
    setState(() => _paused = !_paused);
    if (_paused) {
      _ctrl.stop(canceled: false);
    } else {
      if (_ctrl.status == AnimationStatus.completed) {
        setState(() {
          _index = (_index + 1) % _events.length;
        });
        _ctrl.forward(from: 0);
      } else {
        _ctrl.forward();
      }
    }
  }

  void _onStageTap() {
    // Empty stage tap: pause/resume (chrome stays). Double duty with button.
    _togglePause();
  }

  void _toggleChrome() {
    setState(() => _chromeVisible = !_chromeVisible);
  }

  double _seg(double t, double a, double b) {
    if (t <= a) return 0;
    if (t >= b) return 1;
    return ((t - a) / (b - a)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final era = _era;
    final events = _events;
    final media = MediaQuery.of(context);
    final maxW = media.size.width.clamp(280.0, 520.0);

    final dialogH = (media.size.height * 0.88).clamp(420.0, 720.0);

    return SafeArea(
      child: Center(
        child: SizedBox(
          width: maxW,
          height: dialogH,
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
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
                            Color(0xD9120C08),
                            Color(0xB3120C08),
                            Color(0xE6120C08),
                          ],
                          stops: [0, 0.45, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: LabChrome.cream.withValues(alpha: 0.35),
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_chromeVisible)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: '닫기',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.close_rounded),
                                color: LabChrome.creamSoft,
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      '연표 암기',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        inherit: false,
                                        color: LabChrome.creamSoft,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        fontFamilyFallback:
                                            AppTypography.fontFallback,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${era.titleKo} · ${era.spanKo}',
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        inherit: false,
                                        color: LabChrome.cream
                                            .withValues(alpha: 0.72),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        fontFamilyFallback:
                                            AppTypography.fontFallback,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: _paused ? '이어하기' : '일시정지',
                                onPressed: events.isEmpty ? null : _togglePause,
                                icon: Icon(
                                  _paused
                                      ? Icons.play_arrow_rounded
                                      : Icons.pause_rounded,
                                ),
                                color: LabChrome.creamSoft,
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _onStageTap,
                          onLongPress: _toggleChrome,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                            child: events.isEmpty
                                ? Center(
                                    child: Text(
                                      '이 시대에 암기할 항목이 없습니다',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        inherit: false,
                                        color: LabChrome.cream
                                            .withValues(alpha: 0.8),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        fontFamilyFallback:
                                            AppTypography.fontFallback,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  )
                                : AnimatedBuilder(
                                    animation: _ctrl,
                                    builder: (context, _) {
                                      final event = events[_index];
                                      final t = _ctrl.value;
                                      final out = 1 - _seg(t, 0.78, 0.95);
                                      final yearO = _seg(t, 0.00, 0.12) * out;
                                      final titleO = _seg(t, 0.12, 0.28) * out;
                                      final hasNote = event.noteKo.isNotEmpty;
                                      final noteO = hasNote
                                          ? _seg(t, 0.28, 0.44) * out
                                          : 0.0;
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            '${_index + 1} / ${events.length}'
                                            '${_paused ? '  ·  일시정지' : ''}',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              inherit: false,
                                              color: LabChrome.cream
                                                  .withValues(alpha: 0.55),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              fontFamilyFallback:
                                                  AppTypography.fontFallback,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                          const Spacer(flex: 2),
                                          Opacity(
                                            opacity: yearO,
                                            child: Text(
                                              event.yearKo,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                inherit: false,
                                                color: Color(0xFFFFE082),
                                                fontSize: 22,
                                                fontWeight: FontWeight.w900,
                                                height: 1.25,
                                                letterSpacing: 0.6,
                                                fontFamilyFallback:
                                                    AppTypography.fontFallback,
                                                decoration: TextDecoration.none,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 18),
                                          Opacity(
                                            opacity: titleO,
                                            child: Text(
                                              event.titleKo,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                inherit: false,
                                                color: Color(0xFFFFF6E4),
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                                height: 1.35,
                                                fontFamilyFallback:
                                                    AppTypography.fontFallback,
                                                decoration: TextDecoration.none,
                                              ),
                                            ),
                                          ),
                                          if (hasNote) ...[
                                            const SizedBox(height: 16),
                                            Opacity(
                                              opacity: noteO,
                                              child: Text(
                                                event.noteKo,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  inherit: false,
                                                  color: LabChrome.cream
                                                      .withValues(alpha: 0.82),
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.4,
                                                  fontFamilyFallback:
                                                      AppTypography
                                                          .fontFallback,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              ),
                                            ),
                                          ],
                                          const Spacer(flex: 3),
                                          if (_chromeVisible)
                                            Text(
                                              '탭: 일시정지/이어하기 · 길게 눌러 버튼 숨기기',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                inherit: false,
                                                color: LabChrome.cream
                                                    .withValues(alpha: 0.42),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                fontFamilyFallback:
                                                    AppTypography.fontFallback,
                                                decoration: TextDecoration.none,
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                      if (_chromeVisible)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      Navigator.of(context).pop(),
                                  icon: const Icon(Icons.close_rounded,
                                      size: 18),
                                  label: const Text('닫기'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: LabChrome.cream,
                                    side: BorderSide(
                                      color: LabChrome.cream
                                          .withValues(alpha: 0.45),
                                    ),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontFamilyFallback:
                                          AppTypography.fontFallback,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed:
                                      events.isEmpty ? null : _togglePause,
                                  icon: Icon(
                                    _paused
                                        ? Icons.play_arrow_rounded
                                        : Icons.pause_rounded,
                                    size: 18,
                                  ),
                                  label: Text(_paused ? '이어하기' : '일시정지'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF6D4C41),
                                    foregroundColor: LabChrome.creamSoft,
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontFamilyFallback:
                                          AppTypography.fontFallback,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
