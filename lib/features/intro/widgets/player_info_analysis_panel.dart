import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_report_service.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/intro/data/player_stats_provider.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/learning_status/presentation/learning_status_radar_chart.dart';
import 'package:morpheusmath/features/math_diagnostic/data/learner_grade_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 로비 「내 학습 기록」 팝업 본문.
///
/// 보호자 학습 분석 리포트·생활기록부와 같은 새 분석(6과목 육각형 레이더:
/// 진도율·평균 정답률·종합 완성도 + 권장 평균, 과목별 세부 진단, 학습 습관,
/// 날짜별 최근 학습)을 현재 기기의 학생 기록으로 계산해 3개 탭으로 보여 준다.
/// 기존 단원별 S·A 성취는 「성적·도형」 탭의 참고 정보로 남긴다.
class PlayerInfoAnalysisPanel extends ConsumerStatefulWidget {
  const PlayerInfoAnalysisPanel({super.key, required this.stats, this.clock});

  final PlayerStats stats;

  /// 테스트용 기준 시각(null이면 DateTime.now()).
  final DateTime? clock;

  @override
  ConsumerState<PlayerInfoAnalysisPanel> createState() =>
      _PlayerInfoAnalysisPanelState();
}

class _PlayerInfoAnalysisPanelState
    extends ConsumerState<PlayerInfoAnalysisPanel> {
  static const _tabs = <(IconData, String)>[
    (Icons.hexagon_outlined, '성적·도형'),
    (Icons.insights_rounded, '진단·습관'),
    (Icons.history_edu_rounded, '최근 학습'),
  ];

  GuardianChildReport? _report;
  bool _failed = false;
  int _tab = 0;
  StatusSubject _selectedSubject = StatusSubject.math;

  DateTime get _now => widget.clock ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final saved = LearnerGradeRepository(prefs).load();
      final grade = (saved == null || saved == LearnerGradeChoice.none)
          ? LearnerGradeChoice.m1
          : saved;
      // 저장하지 않는 임시 프로필: 현재 기기 학생 본인의 기록만 읽는다.
      final me = GuardianChildProfile(
        id: 'my-record-local',
        name: '나',
        grade: grade,
        isLocalDevice: true,
        createdAt: _now,
      );
      final report = await ref
          .read(guardianReportServiceProvider)
          .loadReportForChild(me, now: _now);
      if (!mounted) return;
      setState(() => _report = report);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTabs(),
        const SizedBox(height: 8),
        Expanded(
          child: KeyedSubtree(
            key: ValueKey('player-info-tab-body-$_tab'),
            child: _buildBody(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      key: const ValueKey('player-info-tabs'),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0x5520100A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x66D4A574)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: InkWell(
                key: ValueKey('player-info-tab-$i'),
                borderRadius: BorderRadius.circular(9),
                onTap: () => setState(() => _tab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: _tab == i
                        ? const Color(0xFFFFD76A)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _tabs[i].$1,
                          size: 15,
                          color: _tab == i
                              ? const Color(0xFF3D2A16)
                              : const Color(0xFFF3E3C3),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _tabs[i].$2,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: _tab == i
                                ? const Color(0xFF3D2A16)
                                : const Color(0xFFF3E3C3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_failed) {
      return const Center(
        child: Text(
          '학습 분석을 불러올 수 없어요',
          style: TextStyle(color: _RecordPalette.cream),
        ),
      );
    }
    final report = _report;
    if (report == null) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFFFD76A),
          ),
        ),
      );
    }
    void select(StatusSubject s) => setState(() => _selectedSubject = s);
    switch (_tab) {
      case 1:
        return _DiagnosisTab(
          report: report,
          selectedSubject: _selectedSubject,
          onSelectSubject: select,
        );
      case 2:
        return _RecentTab(
          report: report,
          legacyRecent: widget.stats.recent,
          now: _now,
        );
      default:
        return _ScoresTab(
          report: report,
          stats: widget.stats,
          selectedSubject: _selectedSubject,
          onSelectSubject: select,
        );
    }
  }
}

abstract final class _RecordPalette {
  static const cream = Color(0xFFF6EED4);
  static const gold = Color(0xFFFFD76A);
  static const muted = Color(0xFFDCC9A6);
  static const card = Color(0x4020100A);
  static const cardBorder = Color(0x66D4A574);
  static const progress = Color(0xFF5FD3D0);
  static const accuracy = Color(0xFFFFB067);
  static const completion = Color(0xFFA9B4FF);
  static const track = Color(0x33FFFFFF);
}

/// 다크 브라운 배경 위에서 과목 고유색이 묻히지 않도록 밝게 바꾼 색.
Color _brightSubjectColor(StatusSubject s) => switch (s) {
      StatusSubject.math => const Color(0xFF8FD3E8),
      StatusSubject.science => const Color(0xFFD3B3F0),
      StatusSubject.social => const Color(0xFFBFE08F),
      StatusSubject.english => const Color(0xFF9CC3F0),
      StatusSubject.korean => const Color(0xFF86D9CF),
      StatusSubject.informatics => const Color(0xFFF0B98A),
    };

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: _RecordPalette.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _RecordPalette.cardBorder),
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: _RecordPalette.gold,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// 가로로 넓으면 [left]/[right] 2단, 좁으면 1단(스크롤).
class _TwoPane extends StatelessWidget {
  const _TwoPane({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 520) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 10, child: left),
              const SizedBox(width: 10),
              Expanded(flex: 11, child: right),
            ],
          );
        }
        return ListView(
          children: [
            SizedBox(height: 300, child: left),
            const SizedBox(height: 10),
            right,
          ],
        );
      },
    );
  }
}

// ───────────────────────── 성적·도형 ─────────────────────────

class _ScoresTab extends StatelessWidget {
  const _ScoresTab({
    required this.report,
    required this.stats,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GuardianChildReport report;
  final PlayerStats stats;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    return _TwoPane(
      left: _RadarPane(
        report: report,
        selectedSubject: selectedSubject,
        onSelectSubject: onSelectSubject,
      ),
      right: _SubjectSummaryPane(
        report: report,
        stats: stats,
        selectedSubject: selectedSubject,
        onSelectSubject: onSelectSubject,
      ),
    );
  }
}

class _RadarPane extends StatelessWidget {
  const _RadarPane({
    required this.report,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GuardianChildReport report;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    final s = report.status;
    return _RecordCard(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle(
            '6과목 육각형 학습 도형',
            trailing: Text(
              '꼭짓점 = 종합 완성도',
              style: TextStyle(fontSize: 10, color: _RecordPalette.muted),
            ),
          ),
          const SizedBox(height: 4),
          const Wrap(
            spacing: 9,
            runSpacing: 2,
            children: [
              _LegendItem(color: _RecordPalette.progress, label: '진도율'),
              _LegendItem(
                color: _RecordPalette.accuracy,
                label: '평균 정답률',
                dashed: true,
              ),
              _LegendItem(
                color: _RecordPalette.completion,
                label: '종합 완성도',
                thick: true,
              ),
            ],
          ),
          Wrap(
            spacing: 9,
            children: [
              _LegendItem(
                color: const Color(0xFFFFC04D),
                label: '권장 평균 ${s.benchmarkPercent.round()}% (점선)',
                dashed: true,
              ),
            ],
          ),
          Expanded(
            child: LearningStatusRadarChart(
              status: s,
              selectedSubject: selectedSubject,
              onSelectSubject: onSelectSubject,
              guardianMetrics: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.dashed = false,
    this.thick = false,
  });

  final Color color;
  final String label;
  final bool dashed;
  final bool thick;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 16,
          height: 6,
          child: CustomPaint(
            painter: _LegendLinePainter(
              color: color,
              dashed: dashed,
              thick: thick,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: _RecordPalette.cream,
          ),
        ),
      ],
    );
  }
}

class _LegendLinePainter extends CustomPainter {
  const _LegendLinePainter({
    required this.color,
    required this.dashed,
    required this.thick,
  });

  final Color color;
  final bool dashed;
  final bool thick;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thick ? 3.2 : 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    if (!dashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      return;
    }
    for (var x = 0.0; x < size.width; x += 5) {
      canvas.drawLine(Offset(x, y), Offset(x + 3, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LegendLinePainter old) =>
      old.color != color || old.dashed != dashed || old.thick != thick;
}

String _gradeLetter(SubjectStatusSnapshot snap) {
  if (!snap.hasAnyStudy) return '측정 전';
  if (!snap.accuracyConfirmed) return '측정 중';
  final m = snap.completionPercent;
  if (m >= 90) return 'S';
  if (m >= 80) return 'A';
  if (m >= 65) return 'B';
  return 'C';
}

class _SubjectSummaryPane extends StatelessWidget {
  const _SubjectSummaryPane({
    required this.report,
    required this.stats,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GuardianChildReport report;
  final PlayerStats stats;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    final s = report.status;
    return SingleChildScrollView(
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecordCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardTitle('${s.grade.labelKo} 과목별 성취'),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      label: '진도율',
                      value: '${s.overallProgressPercent.round()}%',
                      color: _RecordPalette.progress,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MetricTile(
                      label: '평균 정답률',
                      value: s.totalStudiedUnits == 0
                          ? '측정 전'
                          : s.overallAccuracyLabelKo,
                      color: _RecordPalette.accuracy,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _MetricTile(
                      label: '종합 완성도',
                      value: '${s.overallCompletionPercent.round()}%',
                      color: _RecordPalette.completion,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final subj in StatusSubject.values)
                _SubjectRow(
                  snapshot: s.subjects[subj]!,
                  selected: subj == selectedSubject,
                  onTap: () => onSelectSubject(subj),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _LegacySaCard(stats: stats),
      ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: _RecordPalette.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.snapshot,
    required this.selected,
    required this.onTap,
  });

  final SubjectStatusSnapshot snapshot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final snap = snapshot;
    final subj = snap.subject;
    final color = _brightSubjectColor(subj);
    final detail = !snap.hasAnyStudy
        ? '측정 전'
        : '진도 ${snap.progressPercent.round()}% · 정답 '
            "${snap.accuracyConfirmed ? snap.reportAccuracyPercent.round() : snap.accuracyLabelKo}${snap.accuracyConfirmed ? '%' : ''}"
            ' · 완성 ${snap.completionPercent.round()}%';
    return InkWell(
      key: ValueKey('player-info-subject-${subj.id}'),
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                subj.labelKo,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: snap.hasAnyStudy
                      ? (snap.completionPercent / 100).clamp(0.0, 1.0)
                      : 0,
                  minHeight: 6,
                  color: color,
                  backgroundColor: _RecordPalette.track,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 7,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  detail,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: _RecordPalette.cream,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 40,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 1),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _gradeLetter(snap),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 기존 「과목별 성취」의 단원별 S·A 개수(수학·영단어)를 참고 정보로 유지.
class _LegacySaCard extends StatelessWidget {
  const _LegacySaCard({required this.stats});

  final PlayerStats stats;

  static (int, int) _sum(PlayerAreaStats a) {
    var s = 0;
    var c = 0;
    for (final band in GradeBand.values) {
      s += a.countsFor(band).s;
      c += a.countsFor(band).a;
    }
    return (s, c);
  }

  static String _band(GradeBand b) => switch (b) {
        GradeBand.elementary => '초등',
        GradeBand.middle => '중등',
        GradeBand.high => '고등',
      };

  @override
  Widget build(BuildContext context) {
    final items = <(String, PlayerAreaStats)>[
      ('수학', stats.math),
      ('영단어', stats.word),
    ];
    return _RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle('단원별 S·A 성취 (참고)'),
          const SizedBox(height: 4),
          for (final (label, area) in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: _RecordPalette.cream,
                      ),
                    ),
                  ),
                  _SaChip(
                    label: 'S등급 ${_sum(area).$1}개',
                    color: _RecordPalette.gold,
                  ),
                  const SizedBox(width: 5),
                  _SaChip(
                    label: 'A등급 ${_sum(area).$2}개',
                    color: const Color(0xFFA8E6CF),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        [
                          for (final band in GradeBand.values)
                            '${_band(band)} S ${area.countsFor(band).s} A ${area.countsFor(band).a}',
                        ].join('  '),
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: _RecordPalette.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SaChip extends StatelessWidget {
  const _SaChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ───────────────────────── 진단·습관 ─────────────────────────

class _DiagnosisTab extends StatelessWidget {
  const _DiagnosisTab({
    required this.report,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GuardianChildReport report;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    return _TwoPane(
      left: _AxesPane(
        report: report,
        selectedSubject: selectedSubject,
        onSelectSubject: onSelectSubject,
      ),
      right: SingleChildScrollView(
        child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FocusPane(report: report),
          const SizedBox(height: 8),
          _PreferencePane(report: report),
          if (report.quadrantPoints.isNotEmpty) ...[
            const SizedBox(height: 8),
            _QuadrantPane(report: report),
          ],
        ],
        ),
      ),
    );
  }
}

class _SubjectChips extends StatelessWidget {
  const _SubjectChips({required this.selected, required this.onSelect});

  final StatusSubject selected;
  final ValueChanged<StatusSubject> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 5,
      runSpacing: 4,
      children: [
        for (final s in StatusSubject.values)
          InkWell(
            key: ValueKey('player-info-axis-subject-${s.id}'),
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelect(s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: s == selected
                    ? _RecordPalette.gold
                    : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: s == selected
                      ? _RecordPalette.gold
                      : _brightSubjectColor(s).withValues(alpha: 0.55),
                ),
              ),
              child: Text(
                s.labelKo,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: s == selected
                      ? const Color(0xFF3D2A16)
                      : _brightSubjectColor(s),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AxesPane extends StatelessWidget {
  const _AxesPane({
    required this.report,
    required this.selectedSubject,
    required this.onSelectSubject,
  });

  final GuardianChildReport report;
  final StatusSubject selectedSubject;
  final ValueChanged<StatusSubject> onSelectSubject;

  @override
  Widget build(BuildContext context) {
    final snap = report.status.subjects[selectedSubject]!;
    final color = _brightSubjectColor(selectedSubject);
    return _RecordCard(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _CardTitle('과목별 세부 진단 척도'),
          const SizedBox(height: 6),
          _SubjectChips(selected: selectedSubject, onSelect: onSelectSubject),
          const SizedBox(height: 10),
          Text(
            '${selectedSubject.labelKo} 진단',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          for (final ax in snap.axes)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      ax.spec.labelKo,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _RecordPalette.cream,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ax.score == null
                            ? 0
                            : (ax.score! / 100).clamp(0.0, 1.0),
                        minHeight: 7,
                        color:
                            ax.needsFocus ? const Color(0xFFFF9A7A) : color,
                        backgroundColor: _RecordPalette.track,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 42,
                    child: Text(
                      ax.score == null ? '측정 전' : '${ax.score!.round()}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ax.score == null
                            ? _RecordPalette.muted
                            : _RecordPalette.cream,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (snap.weakUnits.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '보완하면 좋은 단원: ${snap.weakUnits.take(2).map((w) => w.unitTitle).join(', ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: _RecordPalette.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FocusPane extends StatelessWidget {
  const _FocusPane({required this.report});

  final GuardianChildReport report;

  @override
  Widget build(BuildContext context) {
    final bars = report.dailyFocus7d;
    final maxMin = bars.fold<int>(
      10,
      (m, d) => d.focusedMinutes > m ? d.focusedMinutes : m,
    );
    final total = bars.fold<int>(0, (s, d) => s + d.focusedMinutes);
    return _RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            '최근 7일 집중 학습시간',
            trailing: Text(
              report.avgSolveSeconds == null
                  ? '문항당 풀이 측정 전'
                  : '문항당 평균 ${report.avgSolveSeconds!.round()}초',
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: _RecordPalette.muted,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '합계 $total분 · 하루 평균 ${report.avgDailyFocusedMinutes7d.toStringAsFixed(total > 0 ? 1 : 0)}분',
            style: const TextStyle(fontSize: 10.5, color: _RecordPalette.muted),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 74,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final bar in bars)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          bar.focusedMinutes > 0
                              ? '${bar.focusedMinutes}분'
                              : '-',
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: _RecordPalette.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 14,
                          height: (bar.focusedMinutes / maxMin * 36)
                              .clamp(3.0, 36.0),
                          decoration: BoxDecoration(
                            color: bar.focusedMinutes > 0
                                ? _RecordPalette.progress
                                : Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          bar.weekdayKo,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _RecordPalette.cream,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferencePane extends StatelessWidget {
  const _PreferencePane({required this.report});

  final GuardianChildReport report;

  @override
  Widget build(BuildContext context) {
    final prefs = report.preferences;
    return _RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle('선호 과목 (최근 30일 집중 시간)'),
          const SizedBox(height: 6),
          if (prefs.isEmpty)
            const Text(
              '아직 집중 학습시간 기록이 없어 측정 전이에요.',
              style: TextStyle(fontSize: 11, color: _RecordPalette.muted),
            )
          else
            for (final p in prefs)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        p.subject.labelKo,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: _brightSubjectColor(p.subject),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: p.ratio.clamp(0.0, 1.0),
                          minHeight: 7,
                          color: _brightSubjectColor(p.subject),
                          backgroundColor: _RecordPalette.track,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${(p.ratio * 100).round()}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: _RecordPalette.cream,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        p.tagKo ?? '',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: p.tagKo == '선호 과목'
                              ? _RecordPalette.gold
                              : const Color(0xFFFFB59E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _QuadrantPane extends StatelessWidget {
  const _QuadrantPane({required this.report});

  final GuardianChildReport report;

  @override
  Widget build(BuildContext context) {
    return _RecordCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle('풀이시간 × 정답률 진단'),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              for (final p in report.quadrantPoints)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          _brightSubjectColor(p.subject).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    '${p.labelKo} · ${p.quadrant.labelKo} (${p.avgSeconds.round()}초, ${p.accuracyPercent.round()}%)',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: _RecordPalette.cream,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── 최근 학습 ─────────────────────────

class _RecentTab extends StatelessWidget {
  const _RecentTab({
    required this.report,
    required this.legacyRecent,
    required this.now,
  });

  final GuardianChildReport report;
  final List<RecentPlayRecord> legacyRecent;
  final DateTime now;

  List<GuardianRecentActivity> _merged() {
    final out = [...report.recentActivities];
    final titles = {for (final a in out) a.titleKo.trim()};
    for (final r in legacyRecent) {
      if (titles.contains(r.title.trim())) continue;
      out.add(GuardianRecentActivity(
        at: r.playedAt,
        subject:
            r.subject == '영단어' ? StatusSubject.english : StatusSubject.math,
        unitId: r.title,
        titleKo: r.title,
        resultKo: [
          if (r.grade != null) '${r.grade!.name.toUpperCase()}등급',
          '${r.score}점',
        ].join(' · '),
      ));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final groups = GuardianRecentActivityCollector.groupByDay(
      _merged(),
      now: now,
    );
    if (groups.isEmpty) {
      return const _RecordCard(
        child: Center(
          child: Text(
            '아직 학습 기록이 없어요. 첫 문제를 시작해 보세요!',
            style: TextStyle(fontSize: 13, color: _RecordPalette.cream),
          ),
        ),
      );
    }
    return _RecordCard(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      child: ListView(
        key: const ValueKey('player-info-recent-list'),
        padding: EdgeInsets.zero,
        children: [
          for (final g in groups) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 14,
                    decoration: BoxDecoration(
                      color: _RecordPalette.gold,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    g.headerKo,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _RecordPalette.gold,
                    ),
                  ),
                ],
              ),
            ),
            for (final item in g.items) _RecentRow(item: item),
          ],
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.item});

  final GuardianRecentActivity item;

  @override
  Widget build(BuildContext context) {
    final color = _brightSubjectColor(item.subject);
    final at = item.at;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              at == null
                  ? '--:--'
                  : GuardianRecentActivityCollector.clockLabel(at),
              style: const TextStyle(fontSize: 11, color: _RecordPalette.muted),
            ),
          ),
          Container(
            width: 40,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              item.subject.labelKo,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.titleKo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                color: _RecordPalette.cream,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              item.resultKo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _RecordPalette.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
