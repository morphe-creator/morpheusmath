import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_homework_repository.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_report_models.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_score_policy.dart';
import 'package:morpheusmath/features/guardian_report/domain/guardian_sequential_homework.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_extras.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

const _ink = Color(0xFF1D3557);
const _sub = Color(0xFF475569);
const _line = Color(0xFFE2DDD0);

/// 「최근학습·숙제」 탭: 왼쪽(좁은 폭은 상단) 서브 탭 + 콘텐츠.
class GuardianRecentHomeworkPanel extends ConsumerStatefulWidget {
  const GuardianRecentHomeworkPanel({
    super.key,
    required this.report,
    required this.homework,
    required this.now,
    required this.twoColumns,
    required this.onOpenSequentialSheet,
    required this.onHomeworkSent,
    this.teacherMode = false,
    this.previewOnly = false,
  });

  final GuardianChildReport report;
  final List<GuardianHomeworkRecord> homework;
  final DateTime now;
  final bool twoColumns;
  final VoidCallback onOpenSequentialSheet;
  final Future<void> Function() onHomeworkSent;

  /// 선생님 학생관리에서 연 리포트: 안내 문구를 '학생' 기준으로 바꾼다.
  final bool teacherMode;

  /// 개발자 보호자 체험: 숙제 전송을 저장·발송하지 않고 안내만 보여 준다.
  final bool previewOnly;

  @override
  ConsumerState<GuardianRecentHomeworkPanel> createState() =>
      _GuardianRecentHomeworkPanelState();
}

class _GuardianRecentHomeworkPanelState
    extends ConsumerState<GuardianRecentHomeworkPanel> {
  int _subIndex = 0;
  StatusSubject? _recommendFilter;
  bool _sequentialMode = false;
  final Set<String> _selected = <String>{};
  bool _sending = false;
  String? _sendMessage;

  static const _labels = <(IconData, String)>[
    (Icons.history_rounded, '최근 학습 목록'),
    (Icons.bar_chart_rounded, '오답률 순위'),
    (Icons.favorite_rounded, '선호 과목 순위'),
    (Icons.replay_rounded, '반복 단원 순위'),
    (Icons.auto_awesome_rounded, '맞춤 추천 숙제'),
  ];

  void _goRecommend(StatusSubject? subject) {
    setState(() {
      _subIndex = 4;
      _sequentialMode = false;
      _recommendFilter = subject;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();
    if (widget.twoColumns) {
      return Row(
        key: const ValueKey('guardian-subtabs-layout'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 168, child: _buildVerticalTabs()),
          const SizedBox(width: 10),
          Expanded(child: content),
        ],
      );
    }
    return Column(
      key: const ValueKey('guardian-subtabs-layout'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHorizontalTabs(),
        const SizedBox(height: 8),
        Expanded(child: content),
      ],
    );
  }

  Widget _tabButton(int i, {required bool vertical}) {
    final selected = _subIndex == i;
    return Padding(
      padding: vertical
          ? const EdgeInsets.only(bottom: 6)
          : const EdgeInsets.only(right: 6),
      child: InkWell(
        key: ValueKey('guardian-subtab-$i'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _subIndex = i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? _ink : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? _ink : _line),
          ),
          child: Row(
            mainAxisSize: vertical ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Icon(
                _labels[i].$1,
                size: 15,
                color: selected ? Colors.white : _ink,
              ),
              const SizedBox(width: 6),
              Text(
                _labels[i].$2,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : _ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalTabs() {
    return ListView(
      key: const ValueKey('guardian-subtabs-vertical'),
      children: [for (var i = 0; i < _labels.length; i++) _tabButton(i, vertical: true)],
    );
  }

  Widget _buildHorizontalTabs() {
    return SingleChildScrollView(
      key: const ValueKey('guardian-subtabs-horizontal'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _labels.length; i++) _tabButton(i, vertical: false),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final Widget child;
    switch (_subIndex) {
      case 1:
        child = _buildWrongRate();
      case 2:
        child = _buildPreference();
      case 3:
        child = _buildRepeat();
      case 4:
        child = _buildRecommend();
      default:
        child = _buildRecent();
    }
    return ListView(
      key: ValueKey('guardian-subtab-body-$_subIndex'),
      children: [child],
    );
  }

  // ---------- 공통 카드 ----------
  Widget _card({Key? key, required String title, IconData? icon, List<Widget> children = const [], Widget? trailing}) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: _ink),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _note(String text, {Key? key}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          text,
          key: key,
          style: const TextStyle(fontSize: 12, color: _sub, height: 1.35),
        ),
      );

  Widget _rankBadge(int rank) => Container(
        width: 30,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: rank == 1 ? const Color(0xFFFEF3C7) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '$rank위',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: rank == 1 ? const Color(0xFFB45309) : _sub,
          ),
        ),
      );

  Widget _bar(double fraction, Color color) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: fraction.clamp(0.0, 1.0),
          minHeight: 12,
          color: color,
          backgroundColor: const Color(0xFFECEFF3),
        ),
      );

  // ---------- ① 최근 학습 목록 ----------
  Widget _summaryBadge(String label, String value, {Key? key}) => Expanded(
        child: Container(
          key: key,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F6F0),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 10.5, fontWeight: FontWeight.w700, color: _sub)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w900, color: _ink)),
              ),
            ],
          ),
        ),
      );

  Widget _buildRecent() {
    final ins = widget.report.insights;
    final last = ins.lastStudyAt;
    final dated = ins.hasDatedRecords;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          key: const ValueKey('guardian-activity-summary'),
          children: [
            _summaryBadge(
              '최근 학습일',
              last == null ? (dated ? '측정 중' : '기록 없음') : '${last.month}/${last.day}',
              key: const ValueKey('guardian-summary-last'),
            ),
            _summaryBadge(
              '이번 주 완료 단원',
              dated ? '${ins.weekCompletedUnits}개' : '기록 없음',
              key: const ValueKey('guardian-summary-week'),
            ),
            _summaryBadge(
              '연속 학습일',
              dated ? '${ins.streakDays}일' : '기록 없음',
              key: const ValueKey('guardian-summary-streak'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GuardianRecentActivityCard(
          activities: widget.report.recentActivities,
          now: widget.now,
        ),
      ],
    );
  }

  // ---------- ② 오답률 순위 ----------
  Widget _buildWrongRate() {
    final subjects = [
      for (final s in StatusSubject.values)
        if ((widget.report.status.subjects[s]?.completedCount ?? 0) > 0) s,
    ]..sort((a, b) {
        final wa = 100 - widget.report.status.subjects[a]!.reportAccuracyPercent;
        final wb = 100 - widget.report.status.subjects[b]!.reportAccuracyPercent;
        return wb.compareTo(wa);
      });
    return _card(
      key: const ValueKey('guardian-wrong-rate-card'),
      title: '오답률 순위 (높은 순)',
      icon: Icons.bar_chart_rounded,
      children: [
        if (subjects.isEmpty)
          _note('아직 학습 기록이 있는 과목이 없어요.',
              key: const ValueKey('guardian-wrong-rate-empty'))
        else
          for (var i = 0; i < subjects.length; i++)
            Builder(builder: (context) {
              final s = subjects[i];
              final snap = widget.report.status.subjects[s]!;
              final wrong =
                  (100 - snap.reportAccuracyPercent).clamp(0.0, 100.0);
              final confirmed = snap.accuracyConfirmed;
              return InkWell(
                key: ValueKey('guardian-wrong-rate-row-${s.id}'),
                borderRadius: BorderRadius.circular(8),
                onTap: () => _goRecommend(s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      _rankBadge(i + 1),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 36,
                        child: Text(s.labelKo,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: s.accentColor)),
                      ),
                      Expanded(child: _bar(wrong / 100.0, const Color(0xFFC2410C))),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 92,
                        child: Text(
                          '${wrong.round()}%${confirmed ? '' : ' · 참고용'}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: confirmed ? _ink : _sub,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        key: ValueKey('guardian-wrong-rate-homework-${s.id}'),
                        onPressed: () => _goRecommend(s),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: _ink,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text('보충 숙제',
                            style: TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
              );
            }),
        const SizedBox(height: 4),
        _note('오답률 = 100 − 반복 보정 평균 정답률. ${GuardianScorePolicy.minUnitsForAccuracy}단원 미만 과목은 참고용이에요. 과목이나 보충 숙제를 누르면 맞춤 추천 숙제로 이동해요.'),
      ],
    );
  }

  // ---------- ③ 선호 과목 순위 ----------
  Widget _buildPreference() {
    final ins = widget.report.insights;
    final shares = ins.shares;
    final studied = shares.where((s) => s.amount > 0).toList();
    return _card(
      key: const ValueKey('guardian-preference-rank-card'),
      title: '선호 과목 순위',
      icon: Icons.favorite_rounded,
      children: [
        if (studied.isEmpty)
          _note('아직 과목별 학습 비중을 계산할 기록이 없어요.',
              key: const ValueKey('guardian-preference-empty'))
        else
          for (var i = 0; i < shares.length; i++)
            Padding(
              key: ValueKey('guardian-preference-row-${shares[i].subject.id}'),
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  _rankBadge(i + 1),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 36,
                    child: Text(shares[i].subject.labelKo,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: shares[i].subject.accentColor)),
                  ),
                  Expanded(
                    child: _bar(
                      shares[i].share,
                      shares[i].amount > 0
                          ? shares[i].subject.accentColor
                          : const Color(0xFFECEFF3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 92,
                    child: Text(
                      shares[i].amount <= 0
                          ? '0% · 회피 주의'
                          : '${(shares[i].share * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: shares[i].amount <= 0
                            ? const Color(0xFFB45309)
                            : _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        if (ins.shareBasisKo.isNotEmpty) ...[
          const SizedBox(height: 4),
          _note(ins.shareBasisKo),
        ],
      ],
    );
  }

  // ---------- ④ 반복 단원 순위 ----------
  Widget _buildRepeat() {
    final ins = widget.report.insights;
    final list = ins.repeatedUnits;
    final maxRepeat = list.isEmpty
        ? 1
        : list.map((u) => u.repeatCount ?? 0).reduce((a, b) => a > b ? a : b);
    return _card(
      key: const ValueKey('guardian-repeat-card'),
      title: '반복 단원 순위',
      icon: Icons.replay_rounded,
      children: [
        if (!ins.repeatDataAvailable)
          _note(
            widget.report.isRemoteData
                ? '원격 기록에는 단원별 반복 학습 횟수가 올라오지 않아 반복 순위를 표시할 수 없어요.'
                : '아직 단원별 반복 학습 횟수 기록이 쌓이지 않았어요. 같은 단원을 여러 날 다시 풀면 여기에 순위가 표시돼요.',
            key: const ValueKey('guardian-repeat-unavailable'),
          )
        else if (list.isEmpty)
          _note('2회 이상 반복 학습한 단원이 아직 없어요.',
              key: const ValueKey('guardian-repeat-empty'))
        else
          for (var i = 0; i < list.length; i++)
            Padding(
              key: ValueKey('guardian-repeat-row-$i'),
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  _rankBadge(i + 1),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 120,
                    child: Text(
                      '[${list[i].subject.labelKo}] ${list[i].titleKo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _ink),
                    ),
                  ),
                  Expanded(
                    child: _bar((list[i].repeatCount ?? 0) / maxRepeat,
                        const Color(0xFF3F4FA8)),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${list[i].repeatCount}회 · 오답 ${list[i].wrongRatePercent.round()}%',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800, color: _ink),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  // ---------- ⑤ 맞춤 추천 숙제 ----------
  List<GuardianRecommendResult> _recommendations() {
    final ins = widget.report.insights;
    final inputs = [
      for (final u in ins.units)
        if (_recommendFilter == null || u.subject == _recommendFilter)
          GuardianRecommendInput(
            subjectId: u.subject.id,
            unitId: u.unitId,
            titleKo: '[${u.subject.labelKo}] ${u.titleKo}',
            scorePercent: u.scorePercent,
            repeatCount: u.repeatCount,
            avgSeconds: u.avgSeconds,
          ),
    ];
    return GuardianRecommendPolicy.rank(inputs,
        baselineSeconds: ins.baselineSeconds);
  }

  static GuardianHomeworkSubjectChoice? _choiceOf(String subjectId) =>
      switch (subjectId) {
        'math' => GuardianHomeworkSubjectChoice.math,
        'science' => GuardianHomeworkSubjectChoice.science,
        'social' => GuardianHomeworkSubjectChoice.social,
        'korean' => GuardianHomeworkSubjectChoice.korean,
        _ => null,
      };

  String _keyOf(GuardianRecommendInput i) => '${i.subjectId}|${i.unitId}';

  Future<void> _sendSelected(List<GuardianRecommendResult> recs) async {
    if (widget.previewOnly) {
      // 저장·발송 없이, 실제 보호자 화면과 같은 완료 안내만 보여 준다.
      final chosen = [
        for (final r in recs)
          if (_selected.contains(_keyOf(r.input))) r.input,
      ];
      if (chosen.isEmpty) return;
      final sendable = chosen
          .where((c) => _choiceOf(c.subjectId)?.homeworkSubject != null)
          .length;
      final skipped = chosen.length - sendable;
      setState(() {
        if (sendable == 0) {
          _sendMessage = '영어·정보 단원은 숙제 전송이 아직 준비 중이에요.';
          return;
        }
        _selected.clear();
        _sendMessage = [
          '$sendable개 보충 숙제를 보냈어요.',
          if (skipped > 0) '전송 준비 중인 과목 $skipped개는 제외했어요.',
        ].join(' ');
      });
      return;
    }
    final chosen = [
      for (final r in recs)
        if (_selected.contains(_keyOf(r.input))) r.input,
    ];
    if (chosen.isEmpty) return;
    setState(() {
      _sending = true;
      _sendMessage = null;
    });
    final child = widget.report.child;
    final now = widget.now;
    final sendable = [
      for (final c in chosen)
        if (_choiceOf(c.subjectId)?.homeworkSubject != null) c,
    ];
    final skipped = chosen.length - sendable.length;
    if (sendable.isEmpty) {
      setState(() {
        _sending = false;
        _sendMessage = '영어·정보 단원은 숙제 전송이 아직 준비 중이에요.';
      });
      return;
    }

    final who = widget.teacherMode ? '학생' : '자녀';
    var remoteUid = '';
    if (!child.isLocalDevice) {
      String? note;
      final knownUid = child.remoteUid?.trim() ?? '';
      try {
        final code = child.inviteCode?.trim() ?? '';
        final cloud = ref.read(cloudSyncServiceProvider);
        if (knownUid.isNotEmpty) {
          // 선생님 담당 학생: uid를 이미 알고 있어 아이디코드 조회가 필요 없다.
          if (!cloud.isCloudAvailable) {
            note = '로그인·온라인 연결 후 $who에게 숙제를 보낼 수 있어요.';
          } else {
            remoteUid = knownUid;
          }
        } else if (code.isEmpty) {
          note = '$who의 아이디코드가 없어 원격으로 보낼 수 없어요.';
        } else if (!cloud.isCloudAvailable) {
          note = '로그인·온라인 연결 후 원격 $who에게 숙제를 보낼 수 있어요.';
        } else {
          final profile = await cloud
              .fetchByInviteCodeOrEmail(code)
              .timeout(const Duration(seconds: 8));
          if (profile == null) {
            note = '아이디코드($code)에 해당하는 학생 계정을 찾지 못했어요.';
          } else {
            remoteUid = profile.uid;
          }
        }
      } catch (_) {
        note = '오프라인이라 원격 $who에게 숙제를 보내지 못했어요.';
      }
      if (note != null) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _sendMessage = note;
        });
        return;
      }
    }

    final records = <GuardianHomeworkRecord>[];
    var remoteFail = 0;
    for (var i = 0; i < sendable.length; i++) {
      final c = sendable[i];
      final subject = _choiceOf(c.subjectId)!.homeworkSubject!;
      if (!child.isLocalDevice) {
        try {
          final err = await ref.read(assignmentRepositoryProvider).assignHomeworkBatch(
            studentUids: [remoteUid],
            subject: subject,
            stages: [(stageId: c.unitId, titleKo: c.titleKo)],
          );
          if (err != null) {
            remoteFail++;
            continue;
          }
        } catch (_) {
          remoteFail++;
          continue;
        }
      }
      records.add(GuardianHomeworkRecord(
        id: 'ghw-rec-${now.microsecondsSinceEpoch}-$i',
        childId: child.id,
        subject: subject,
        stageId: c.unitId,
        titleKo: c.titleKo,
        unitTitleKo: c.titleKo,
        status: HomeworkStatus.assigned,
        assignedAt: now,
        deliveredRemotely: !child.isLocalDevice,
      ));
    }
    if (records.isNotEmpty) {
      await ref.read(guardianHomeworkRepositoryProvider).addAll(records);
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _selected.clear();
      _sendMessage = [
        '${records.length}개 보충 숙제를 보냈어요.',
        if (skipped > 0) '전송 준비 중인 과목 $skipped개는 제외했어요.',
        if (remoteFail > 0) '원격 전달 실패 $remoteFail개.',
      ].join(' ');
    });
    await widget.onHomeworkSent();
  }

  Widget _segment(String label, bool selected, VoidCallback onTap, Key key) =>
      Expanded(
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              color: selected ? _ink : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : _ink,
              ),
            ),
          ),
        ),
      );

  Widget _buildRecommend() {
    final done = widget.homework
        .where((h) => h.status == HomeworkStatus.completed)
        .length;
    final left = widget.homework
        .where((h) => h.status == HomeworkStatus.assigned)
        .length;
    final recs = _recommendations();
    final selectedCount =
        recs.where((r) => _selected.contains(_keyOf(r.input))).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _summaryBadge('완료한 숙제', '$done건',
                key: const ValueKey('guardian-hw-done-badge')),
            _summaryBadge('남은 숙제', '$left건',
                key: const ValueKey('guardian-hw-left-badge')),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _line),
          ),
          child: Row(
            children: [
              _segment('AI 가중치 추천', !_sequentialMode,
                  () => setState(() => _sequentialMode = false),
                  const ValueKey('guardian-rec-mode-weighted')),
              _segment('과목별 순차 추천', _sequentialMode,
                  () => setState(() => _sequentialMode = true),
                  const ValueKey('guardian-rec-mode-sequential')),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_sequentialMode)
          GuardianHomeworkStatusCard(
            child: widget.report.child,
            records: widget.homework,
            onSend: widget.onOpenSequentialSheet,
          )
        else
          _card(
            key: const ValueKey('guardian-recommend-card'),
            title: '가중치 추천 순위',
            icon: Icons.auto_awesome_rounded,
            trailing: _recommendFilter == null
                ? null
                : InputChip(
                    key: const ValueKey('guardian-rec-filter-chip'),
                    label: Text('${_recommendFilter!.labelKo} 필터',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _ink)),
                    backgroundColor: const Color(0xFFF1F5F9),
                    deleteIconColor: _sub,
                    onDeleted: () => setState(() => _recommendFilter = null),
                    visualDensity: VisualDensity.compact,
                  ),
            children: [
              _note(
                '추천 점수 = 오답률 ${(GuardianRecommendPolicy.wrongRateWeight * 100).round()}% · 반복 횟수 ${(GuardianRecommendPolicy.repeatWeight * 100).round()}% · 풀이 속도 ${(GuardianRecommendPolicy.speedWeight * 100).round()}% (측정 전 지표는 제외하고 계산)',
              ),
              if (recs.isEmpty)
                _note('추천할 단원 기록이 아직 없어요.',
                    key: const ValueKey('guardian-recommend-empty'))
              else
                for (final r in recs)
                  Builder(builder: (context) {
                    final key = _keyOf(r.input);
                    final sendable =
                        _choiceOf(r.input.subjectId)?.homeworkSubject != null;
                    return Container(
                      key: ValueKey('guardian-recommend-row-${r.rank}'),
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            key: ValueKey('guardian-recommend-check-${r.rank}'),
                            value: _selected.contains(key),
                            visualDensity: VisualDensity.compact,
                            activeColor: _ink,
                            onChanged: (v) => setState(() {
                              if (v == true) {
                                _selected.add(key);
                              } else {
                                _selected.remove(key);
                              }
                            }),
                          ),
                          _rankBadge(r.rank),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.input.titleKo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: _ink),
                                ),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 4,
                                  runSpacing: 3,
                                  children: [
                                    for (final t in r.tagsKo)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF7ED),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(t,
                                            style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFB45309))),
                                      ),
                                    if (!sendable)
                                      const Text('전송 준비 중',
                                          style: TextStyle(
                                              fontSize: 10.5, color: _sub)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '추천 ${r.score.round()}점',
                            style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: _ink),
                          ),
                        ],
                      ),
                    );
                  }),
              const SizedBox(height: 4),
              FilledButton.icon(
                key: const ValueKey('guardian-recommend-send-btn'),
                onPressed: selectedCount == 0 || _sending
                    ? null
                    : () => _sendSelected(recs),
                icon: const Icon(Icons.send_rounded, size: 15),
                label: Text(
                  selectedCount == 0
                      ? '보충 숙제로 보낼 단원을 선택하세요'
                      : '선택한 $selectedCount개 보충 숙제 보내기',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
              if (_sendMessage != null)
                _note(_sendMessage!,
                    key: const ValueKey('guardian-recommend-send-message')),
            ],
          ),
      ],
    );
  }
}
