/// 과학학습실 「초등 과학학습소」 입구.
///
/// 수학 「초등 학습소」([ElemLabGradePicker])와 같은 종이 틀·호롱 인사·
/// 2×3 학년 카드 디자인을 쓴다. 초1·초2가 열려 있고, 초3~초6은 준비 중이다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_progress.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_course_screen.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 과학학습실 칠판·기존 호출부에서 초등 과학학습소를 연다.
Future<void> openElemScienceHub(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(builder: (_) => const ElemScienceLabEntryScreen()),
);

class ElemScienceLabEntryScreen extends ConsumerStatefulWidget {
  const ElemScienceLabEntryScreen({super.key});

  @override
  ConsumerState<ElemScienceLabEntryScreen> createState() =>
      _ElemScienceLabEntryScreenState();
}

class _ElemScienceLabEntryScreenState extends ConsumerState<ElemScienceLabEntryScreen> {
  ElemScienceProgress? _progress;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<SharedPreferences> _prefs() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      return prefs;
    } catch (_) {
      // 시험처럼 설정 저장소가 없으면 기기 기본값을 쓴다.
    }
    return SharedPreferences.getInstance();
  }

  Future<void> _load() async {
    final prefs = await _prefs();
    await _seedReadAloud(prefs);
    if (mounted) setState(() => _progress = ElemScienceProgress(prefs));
  }

  /// 초1은 글자보다 소리가 먼저라, 처음 들어올 때 한 번만 읽어주기를 켠다.
  Future<void> _seedReadAloud(SharedPreferences prefs) async {
    try {
      if (prefs.getBool(ElemScienceProgress.readAloudSeedKey) == true) return;
      await prefs.setBool(ElemScienceProgress.readAloudSeedKey, true);
      if (!ref.read(elemReadAloudEnabledProvider)) {
        await ref.read(elemReadAloudEnabledProvider.notifier).setEnabled(true);
      }
    } catch (_) {}
  }

  Future<void> _openGrade(int grade, {String? unitId}) async {
    final course = ElemScienceCourses.byGrade(grade);
    if (course == null || !course.open) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('초$grade 과학은 곧 열려요!')),
      );
      return;
    }
    await _progress?.rememberLast(grade, unitId ?? course.units.first.id);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ElemScienceCourseScreen(course: course, focusUnitId: unitId),
      ),
    );
    if (mounted) unawaited(_load());
  }

  Future<void> _continue() async {
    final recent = _progress?.lastResume();
    if (recent == null) return;
    await _openGrade(recent.grade, unitId: recent.unitId);
  }

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: '초등 과학학습소',
      showLeftScale: false,
      showRightScale: false,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxHeight < 420 || box.maxWidth < 900;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: _leftPane(compact)),
                SizedBox(width: compact ? 8 : 12),
                Expanded(flex: 7, child: _rightPane(compact)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _leftPane(bool compact) {
    final recent = _progress?.lastResume();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _greeting(recent, compact),
        SizedBox(height: compact ? 8 : 10),
        if (recent == null) _welcome(compact) else _recentCard(recent, compact),
        const Spacer(),
        if (recent != null) ...[
          Material(
            color: EyChrome.seal,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: const ValueKey('elem-sci-lab-continue'),
              borderRadius: BorderRadius.circular(12),
              onTap: _continue,
              child: SizedBox(
                height: compact ? 46 : 52,
                child: Center(
                  child: Text(
                    '이어서 하기',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: compact ? 18 : 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 10),
          _recentProgress(recent, compact),
        ],
      ],
    );
  }

  Widget _greeting(ElemScienceResume? recent, bool compact) {
    final size = compact ? 56.0 : 72.0;
    final unitTitle = recent?.unit?.title ?? '';
    final body = recent == null
        ? '안녕! 오늘은 어느 학년부터 볼까요? 오른쪽 카드를 눌러 시작해 보세요.'
        : '초${recent.grade}에서 「${unitTitle.isEmpty ? '초${recent.grade}' : unitTitle}」 공부를 하고 있었어요. 이어서 할까요?';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: ElemHollongAvatar(size: size),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: EyChrome.teacherBubble,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, compact ? 6 : 8, 12, compact ? 8 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '호롱',
                    style: TextStyle(color: EyChrome.teacherName, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: TextStyle(
                      color: EyChrome.teacherInk,
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 14 : 16,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _welcome(bool compact) {
    return DecoratedBox(
      key: const ValueKey('elem-sci-lab-welcome'),
      decoration: BoxDecoration(
        color: EyChrome.paperCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EyChrome.line),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, compact ? 10 : 14, 14, compact ? 10 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '시작 안내',
              style: TextStyle(
                color: EyChrome.teacherName,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 13 : 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '학년을 고르면 그 학년 기초 과학 트리로 가요. 일상 장면을 보며 개념을 익히고, 미니게임과 연습 문제로 이어집니다.',
              style: TextStyle(
                color: EyChrome.ink,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 14 : 16,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentCard(ElemScienceResume recent, bool compact) {
    final unit = recent.unit;
    final p = _progress;
    final done = unit == null || p == null ? 0 : p.doneCount(unit);
    final total = unit == null ? 0 : ElemScienceProgress.stageCount(unit);
    return DecoratedBox(
      key: const ValueKey('elem-sci-lab-recent'),
      decoration: BoxDecoration(
        color: EyChrome.paperCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: elemLabGradeAccent(recent.grade), width: 2),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, compact ? 10 : 14, 14, compact ? 10 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '최근 학습',
              style: TextStyle(
                color: EyChrome.teacherName,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 13 : 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '초${recent.grade}  ·  ${unit?.title ?? ''}',
              style: TextStyle(
                color: EyChrome.ink,
                fontWeight: FontWeight.w900,
                fontSize: compact ? 16 : 18,
              ),
            ),
            if (total > 0)
              Text(
                '$done/$total 단계',
                style: TextStyle(
                  color: EyChrome.inkSoft,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 13 : 14,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _recentProgress(ElemScienceResume recent, bool compact) {
    final course = recent.course;
    final p = _progress;
    final counts = course == null || p == null ? (0, 1) : p.courseCounts(course);
    final ratio = counts.$2 == 0 ? 0.0 : counts.$1 / counts.$2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: compact ? 8 : 10,
            color: elemLabGradeAccent(recent.grade),
            backgroundColor: EyChrome.line,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '초${recent.grade} 진도  ${counts.$1}/${counts.$2}',
          style: TextStyle(
            color: EyChrome.inkSoft,
            fontWeight: FontWeight.w800,
            fontSize: compact ? 12 : 13,
          ),
        ),
      ],
    );
  }

  Widget _rightPane(bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) SizedBox(height: compact ? 8 : 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < 3; col++) ...[
                  if (col > 0) SizedBox(width: compact ? 8 : 12),
                  Expanded(child: _gradeCard(row * 3 + col + 1, compact: compact)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _gradeCard(int grade, {required bool compact}) {
    final course = ElemScienceCourses.byGrade(grade);
    final ready = course != null && course.open;
    final p = _progress;
    final counts = ready && p != null ? p.courseCounts(course) : (0, 0);
    final recent = p?.lastResume()?.grade == grade;
    return KeyedSubtree(
      key: ValueKey('elem-sci-lab-grade-$grade'),
      child: ElemLabGradeCard(
        grade: grade,
        accent: elemLabGradeAccent(grade),
        done: counts.$1,
        total: counts.$2,
        recent: recent,
        ready: ready,
        compact: compact,
        badge: ready ? (recent ? '이어서' : null) : '준비중',
        lockedMessage: '준비 중',
        onPressed: ready ? () => unawaited(_openGrade(grade)) : null,
        onLockedTap: ready
            ? null
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('초$grade 과학은 곧 열려요!')),
                );
              },
      ),
    );
  }
}
