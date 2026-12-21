import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_recent_activity.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_extras.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/social/presentation/teacher_student_insight.dart';

/// 학생관리 상세: 성취도 요약 · 날짜별 최근 학습 · 오답/약점 진단 · 추천 보충 숙제.
class TeacherStudentInsightPanel extends ConsumerStatefulWidget {
  const TeacherStudentInsightPanel({
    super.key,
    required this.studentUid,
    required this.progress,
    required this.canAssign,
    this.now,
    this.insightOverride,
  });

  final String studentUid;
  final ProgressSummary progress;
  final bool canAssign;
  final DateTime? now;

  /// 테스트용 진단 결과 주입.
  final TeacherStudentInsight? insightOverride;

  @override
  ConsumerState<TeacherStudentInsightPanel> createState() =>
      _TeacherStudentInsightPanelState();
}

class _TeacherStudentInsightPanelState
    extends ConsumerState<TeacherStudentInsightPanel> {
  TeacherStudentInsight? _insight;
  final Set<String> _selected = {};
  bool _sending = false;
  String? _message;
  bool _messageOk = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant TeacherStudentInsightPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress ||
        oldWidget.studentUid != widget.studentUid) {
      _load();
    }
  }

  Future<void> _load() async {
    final override = widget.insightOverride;
    TeacherStudentInsight insight;
    if (override != null) {
      insight = override;
    } else {
      String? me;
      try {
        me = ref.read(cloudSyncServiceProvider).currentUid;
      } catch (_) {
        me = null;
      }
      final local = me != null && me.isNotEmpty && me == widget.studentUid;
      insight = await TeacherStudentInsightService(
        ref.read(sharedPreferencesProvider),
      ).build(progress: widget.progress, includeLocalRecords: local);
    }
    if (!mounted) return;
    setState(() {
      _insight = insight;
      _selected
        ..clear()
        ..addAll(insight.recommendations.map((r) => r.stageId));
    });
  }

  Future<void> _send() async {
    final insight = _insight;
    if (insight == null) return;
    final picked = [
      for (final r in insight.recommendations)
        if (_selected.contains(r.stageId)) r,
    ];
    if (picked.isEmpty) return;
    setState(() {
      _sending = true;
      _message = null;
    });
    final repo = ref.read(assignmentRepositoryProvider);
    final errors = <String>[];
    var sent = 0;
    final bySubject = <HomeworkSubject, List<TeacherWeaknessItem>>{};
    for (final r in picked) {
      bySubject.putIfAbsent(r.homeworkSubject, () => []).add(r);
    }
    if (!repo.isAvailable) {
      errors.add('로그인·온라인 연결 후 숙제를 보낼 수 있어요.');
    } else {
      for (final e in bySubject.entries) {
        try {
          final err = await repo.assignHomeworkBatch(
            studentUids: [widget.studentUid],
            subject: e.key,
            stages: [
              for (final r in e.value)
                (stageId: r.stageId, titleKo: r.titleKo),
            ],
          );
          if (err == null) {
            sent += e.value.length;
          } else {
            errors.add(err);
          }
        } catch (_) {
          errors.add('전송 중 오류가 발생했어요. 연결 상태를 확인해 주세요.');
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _messageOk = errors.isEmpty && sent > 0;
      _message = errors.isEmpty
          ? '추천 보충 숙제 $sent건을 보냈어요.'
          : '${sent > 0 ? '$sent건 전송 · ' : ''}보내지 못했어요: ${errors.toSet().join(', ')}';
    });
  }

  Widget _paper(String title, Widget child) => Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFD6D0C2)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF214D46),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const Divider(height: 22),
            child,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final insight = _insight;
    if (insight == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final now = widget.now ?? DateTime.now();
    final groups = GuardianRecentActivityCollector.groupByDay(
      insight.recentActivities,
      now: now,
    );
    return Column(
      key: const ValueKey('teacher-student-insight'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _paper(
          '과목별 성취도 요약',
          Wrap(
            key: const ValueKey('teacher-achievement-summary'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in insight.achievements)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F0E6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    a.hasRecord
                        ? '${a.labelKo} · ${a.levelsCompleted}단원 · 평균 ${a.bestAvgScore}점'
                        : '${a.labelKo} · 기록 없음',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        _paper(
          '날짜별 최근 학습 내역',
          groups.isEmpty
              ? const Text(
                  '최근 학습 기록이 아직 없어요',
                  key: ValueKey('teacher-recent-empty'),
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                )
              : Column(
                  key: const ValueKey('teacher-recent-timeline'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final g in groups) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 4),
                        child: Text(
                          g.headerKo,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      for (final item in g.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(
                                  item.at == null
                                      ? '-'
                                      : GuardianRecentActivityCollector
                                          .clockLabel(item.at!),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              Text(
                                '[${item.subject.labelKo}] ',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: GuardianRecentActivityCard
                                      .subjectColor(item.subject),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  item.titleKo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              if (item.resultKo.isNotEmpty)
                                Text(
                                  item.resultKo,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.black54,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
        ),
        _paper(
          '오답 유형 분석 · 부족 개념 진단',
          Column(
            key: const ValueKey('teacher-weakness-diagnosis'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (insight.weaknesses.isEmpty)
                const Text(
                  '아직 분석할 오답·약점 기록이 없어요.',
                  key: ValueKey('teacher-weakness-empty'),
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                )
              else
                for (final w in insight.weaknesses.take(8))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '[${w.subject.labelKo}] ${w.titleKo} · ${w.reasonKo}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (w.conceptKo != null)
                          Text(
                            '부족 개념: ${w.conceptKo}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.black54,
                            ),
                          ),
                      ],
                    ),
                  ),
              const SizedBox(height: 4),
              Text(
                insight.usedLocalWrongNotes
                    ? '수학 오답노트와 풀이 기록을 우선 분석했어요. 영어는 콘텐츠 작성 중이라 진단에서 제외했어요.'
                    : '원격 학생은 동기화된 단원별 최고 기록(70점 미만)으로 약점을 진단해요. 오답노트·문항별 풀이 기록은 학생 기기에만 저장되어 원격에서는 볼 수 없어요. 영어는 콘텐츠 작성 중이라 제외했어요.',
                style: const TextStyle(fontSize: 11, color: Colors.black45),
              ),
            ],
          ),
        ),
        _paper(
          '추천 보충 숙제',
          Column(
            key: const ValueKey('teacher-recommend-homework'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (insight.recommendations.isEmpty)
                const Text(
                  '추천할 보충 숙제가 아직 없어요.',
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                )
              else ...[
                if (insight.recommendationSourceKo.isNotEmpty)
                  Text(
                    insight.recommendationSourceKo,
                    style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                  ),
                for (final r in insight.recommendations)
                  InkWell(
                    key: ValueKey('teacher-recommend-${r.stageId}'),
                    onTap: widget.canAssign
                        ? () => setState(() {
                            if (_selected.contains(r.stageId)) {
                              _selected.remove(r.stageId);
                            } else {
                              _selected.add(r.stageId);
                            }
                          })
                        : null,
                    child: Row(
                      children: [
                        Checkbox(
                          value: _selected.contains(r.stageId),
                          onChanged: widget.canAssign
                              ? (v) => setState(() {
                                  if (v == true) {
                                    _selected.add(r.stageId);
                                  } else {
                                    _selected.remove(r.stageId);
                                  }
                                })
                              : null,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '[${r.homeworkSubject.labelKo}] ${r.titleKo}',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              Text(r.reasonKo, style: const TextStyle(fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.canAssign)
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      key: const ValueKey('teacher-recommend-send-btn'),
                      onPressed: _sending || _selected.isEmpty ? null : _send,
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: Text('선택한 ${_selected.length}개 보충 숙제 보내기'),
                    ),
                  )
                else
                  const Text(
                    '내 학생으로 연결된 경우에만 보충 숙제를 보낼 수 있어요.',
                    style: TextStyle(fontSize: 11.5, color: Colors.black54),
                  ),
              ],
              if (_message != null) ...[
                const SizedBox(height: 6),
                Text(
                  _message!,
                  key: const ValueKey('teacher-recommend-message'),
                  style: TextStyle(
                    fontSize: 12,
                    color: _messageOk
                        ? const Color(0xFF047857)
                        : const Color(0xFFB91C1C),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
