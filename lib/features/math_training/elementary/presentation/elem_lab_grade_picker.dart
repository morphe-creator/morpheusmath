/// 초등·중등·고등 학습소 학년 선택(시안 C).
///
/// 왼쪽: 호롱 인사, 최근 학습(없으면 시작 안내), 「이어서 하기」, 진도 막대.
/// 오른쪽: 초등은 학년 카드 2×3, 「중고등 학습소」([combined])는 위 줄 중1~중3 · 아래 줄 고1~고3의 2×3,
/// 예전 중등 · 고등 단독 화면은 3장 한 줄. 은설·흑설 자산은 쓰지 않는다.
/// 버튼 키(`elem-lab-grade-N`, `mid-lab-grade-N`, `high-lab-grade-N`)와 진도 키(`elem_course_v1`)는
/// 그대로 두고, 최근 위치만 `elem_ui_v1` 키로 읽는다.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 「중고등 학습소」에서 마지막으로 연 학교급(`mid` | `high`). 진도·최근 위치 키와 겹치지 않는다.
const String _kCombinedLastBandKey = 'elem_ui_v1:last_lab_secondary_band';

/// 학년 카드 강조색(초1~초6, 중1~중3, 고1~고3).
Color elemLabGradeAccent(int grade) => switch (grade) {
      1 => const Color(0xFFE07A5F),
      2 => const Color(0xFFD28C1E),
      3 => const Color(0xFF2D8C5F),
      4 => const Color(0xFF3276A0),
      5 => const Color(0xFFBA5476),
      6 => const Color(0xFF6B5B95),
      7 => const Color(0xFF1F4E5F),
      8 => const Color(0xFF1E4D8C),
      9 => const Color(0xFF783A32),
      10 => const Color(0xFF2B3A67),
      11 => const Color(0xFF5A2E6E),
      _ => const Color(0xFF7A2E2E),
    };

String elemLabGradeLabel(int grade) => elemGradeLabel(grade);

String elemLabGradeKey(int grade) => '${ElemLabBand.of(grade).keyPart}-lab-grade-${elemGradeInBand(grade)}';

/// 한 학년의 소단원(트리) 통과 수. 진도 키는 읽기만 한다.
(int done, int total) elemLabGradeCounts(ElemProgressStore store, ElemGradeCourse course) {
  var done = 0;
  var total = 0;
  for (final unit in course.units) {
    for (final tree in unit.allTrees) {
      total++;
      if (tree.stages.isEmpty) {
        if (store.conceptSeen(tree.id)) done++;
      } else if (tree.stages.every((s) => store.passed(s.id))) {
        done++;
      }
    }
  }
  return (done, total);
}

bool elemLabHasProgress(ElemProgressStore store, ElemGradeCourse course) {
  for (final unit in course.units) {
    for (final tree in unit.allTrees) {
      if (store.conceptSeen(tree.id)) return true;
      if (store.drill(tree.id) != null || store.drill(unit.id) != null) return true;
      if (tree.stages.any((s) => store.passed(s.id) || store.stage(s.id) != null)) {
        return true;
      }
    }
  }
  return false;
}

/// 기록이 없을 때 진도로 최근 단원을 가린다. 저장된 `elem_ui_v1` 키가 있으면 그걸 우선한다.
ElemLabRecent? elemLabInferRecent(ElemProgressStore store, {bool middle = false, ElemLabBand? band}) {
  final b = band ?? (middle ? ElemLabBand.middle : ElemLabBand.elementary);
  final grades = switch (b) {
    ElemLabBand.elementary => ElemCourses.readyGrades,
    ElemLabBand.middle => ElemCourses.middleGrades,
    ElemLabBand.high => ElemCourses.highGrades,
  };
  ElemLabRecent? lastTouched;
  ElemLabRecent? firstIncomplete;
  for (final grade in grades) {
    final course = ElemCourses.forGrade(grade);
    if (course == null) continue;
    for (final unit in course.units) {
      for (final tree in unit.allTrees) {
        final touched = store.conceptSeen(tree.id) ||
            store.drill(tree.id) != null ||
            store.drill(unit.id) != null ||
            tree.stages.any((s) => store.passed(s.id) || store.stage(s.id) != null);
        if (!touched) {
          if (lastTouched != null && firstIncomplete == null) {
            firstIncomplete = ElemLabRecent(
              grade: grade,
              unitId: unit.id,
              treeId: tree.id,
              activity: '이어서',
            );
          }
          continue;
        }
        lastTouched = ElemLabRecent(
          grade: grade,
          unitId: unit.id,
          treeId: tree.id,
          activity: tree.stages.any((s) => store.passed(s.id)) ? '유형 연습' : '개념정리',
        );
      }
    }
  }
  return firstIncomplete ?? lastTouched;
}


extension ElemLabRecentTitles on ElemLabRecent {
  String get unitTitle {
    final course = ElemCourses.forGrade(grade);
    if (course == null) return '';
    for (final u in course.units) {
      if (u.id == unitId) return u.title;
    }
    return '';
  }

  String get treeTitle {
    final course = ElemCourses.forGrade(grade);
    if (course == null) return '';
    return course.treeById(treeId)?.title ?? '';
  }

  /// 카드에 쓰는 한 줄. 단원 이름이 있으면 `초2  ·  곱셈구구`.
  String get headline {
    final unit = unitTitle;
    if (unit.isNotEmpty) return '$gradeLabel  ·  $unit';
    return gradeLabel;
  }
}

/// 초등·중등·고등 학습소 학년 선택 화면.
class ElemLabGradePicker extends StatefulWidget {
  const ElemLabGradePicker({
    super.key,
    this.middle = false,
    this.high = false,
    this.enableSound = true,
    this.store,
    this.corner,
    this.combined = false,
    this.showSubjectPickerOnEntry = false,
  }) : assert(!(middle && high) && !(combined && (middle || high)));

  /// true 이면 중1~중3.
  final bool middle;

  /// true 이면 고1~고3(준비된 학년만 열림).
  final bool high;

  /// [combined] 는 저장 키 · 위젯 키를 중등과 그대로 쓴다.
  ElemLabBand get band => high
      ? ElemLabBand.high
      : (middle || combined)
          ? ElemLabBand.middle
          : ElemLabBand.elementary;

  final bool enableSound;

  /// 테스트에서 진도 저장소를 직접 넣을 때.
  final ElemProgressStore? store;

  /// 중등 관리자 「문제 틀 미리보기」처럼 오른쪽 아래에 붙이는 단추.
  final Widget? corner;

  /// true 이면 「중고등 학습소」: 위 줄 중1~중3, 아래 줄 고1~고3(2×3).
  /// 고1은 모든 사용자가 열 수 있고, 아직 과정이 없는 고2·고3은 「준비중」이다.
  final bool combined;
  /// Legacy caller compatibility only. Entry always shows grade cards.
  final bool showSubjectPickerOnEntry;

  @override
  State<ElemLabGradePicker> createState() => _ElemLabGradePickerState();
}

class _ElemLabGradePickerState extends State<ElemLabGradePicker> {
  ElemProgressStore? _store;
  ElemLabBand get _band => widget.band;

  /// 중등 · 고등은 카드 3장 한 줄, 초등 · 중고등은 2×3.
  bool get _upper => _band != ElemLabBand.elementary;

  bool get _combined => widget.combined;
  bool get _hasSubjectPicker => _combined || widget.high;
  bool _showSubjects = false;

  /// 2행 3열 격자로 그리는 화면(초등 · 중고등).
  bool get _grid => _combined || _band == ElemLabBand.elementary;

  List<int> get _grades => _combined ? const [7, 8, 9, 10, 11, 12] : _band.grades;

  /// 중고등 학습소에서 마지막으로 연 학교급.
  ElemLabBand? _lastCombinedBand;

  /// 과정이 등록된 학년만 연다. 고1은 관리자와 상관없이 열려 있고, 고2·고3은 과정이 없어 준비 중이다.
  bool _gradeReady(int grade) => ElemCourses.forGrade(grade) != null;

  String get _keyPart => _band.keyPart;

  @override
  void initState() {
    super.initState();
    if (widget.store != null) {
      _store = widget.store;
    } else {
      unawaited(_load());
    }
    if (_combined) {
      unawaited(_loadCombinedPrefs());
    }
  }

  Future<void> _loadCombinedPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final saved = prefs.getString(_kCombinedLastBandKey);
      setState(() {
        _lastCombinedBand = saved == 'high' ? ElemLabBand.high : (saved == 'mid' ? ElemLabBand.middle : null);
      });
    } on Object {
      // 저장소를 못 읽으면 최근 학교급만 비운다.
    }
  }

  Future<void> _rememberCombinedBand(int grade) async {
    final band = ElemLabBand.of(grade);
    _lastCombinedBand = band;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kCombinedLastBandKey, band == ElemLabBand.high ? 'high' : 'mid');
    } on Object {
      // 최근 학교급 기록은 없어도 동작에 지장이 없다.
    }
  }

  void _showSoon(int grade) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final label = elemLabGradeLabel(grade);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: ValueKey('$_keyPart-lab-soon-$grade'),
          duration: const Duration(milliseconds: 1800),
          content: Text('$label은 준비중이에요. 조금만 기다려 주세요!'),
        ),
      );
  }

  Future<void> _load() async {
    final store = await ElemProgressStore.open();
    if (!mounted) return;
    setState(() => _store = store);
  }

  ElemLabRecent? get _recent {
    final store = _store;
    if (store == null) return null;
    if (_combined) {
      final mid = store.lastLab(band: ElemLabBand.middle) ??
          elemLabInferRecent(store, band: ElemLabBand.middle);
      final highRaw = store.lastLab(band: ElemLabBand.high) ??
          elemLabInferRecent(store, band: ElemLabBand.high);
      final high = (highRaw != null && _gradeReady(highRaw.grade)) ? highRaw : null;
      if (high != null && (_lastCombinedBand == ElemLabBand.high || mid == null)) return high;
      return mid ?? high;
    }
    final saved = store.lastLab(band: _band);
    if (saved != null && _grades.contains(saved.grade)) return saved;
    return elemLabInferRecent(store, band: _band);
  }

  void _toggleSubjects() {
    setState(() => _showSubjects = !_showSubjects);
  }

  void _openSubject(ElemHighSubject subject) {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    // Return to the grade cards after a subject route, just as before.
    setState(() => _showSubjects = false);
    unawaited(_openGrade(subject.grade, subject: subject, rememberGrade: false));
  }

  Future<void> _openGrade(
    int grade, {
    String? unitId,
    bool rememberGrade = true,
    ElemHighSubject? subject,
  }) async {
    if (ElemCourses.forGrade(grade) == null) return;
    if (_combined && !_gradeReady(grade)) {
      _showSoon(grade);
      return;
    }
    if (_combined) unawaited(_rememberCombinedBand(grade));
    if (rememberGrade) {
      final prev = _recent;
      final next = ElemLabRecent(
        grade: grade,
        unitId: unitId ?? (prev?.grade == grade ? prev!.unitId : ''),
        treeId: unitId == null && prev?.grade == grade ? prev!.treeId : '',
        activity: unitId == null && prev?.grade == grade ? prev!.activity : '',
      );
      await _store?.saveLastLab(next);
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ElemCourseScreen(
          grade: grade,
          store: _store,
          enableSound: widget.enableSound,
          subject: subject,
          initialUnitId: (unitId != null && unitId.isNotEmpty) ? unitId : null,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _continue() async {
    final recent = _recent;
    if (recent == null) return;
    await _openGrade(recent.grade, unitId: recent.unitId, rememberGrade: true);
  }

  @override
  Widget build(BuildContext context) {
    return ElemPageScaffold(
      title: switch (_band) {
        ElemLabBand.elementary => '초등 학습소',
        ElemLabBand.middle => _combined ? '중고등 학습소' : '중등 수학학습소',
        ElemLabBand.high => '고등 수학학습소',
      },
      showLeftScale: false,
      showRightScale: false,
      trailing: _hasSubjectPicker
          ? TextButton.icon(
              key: ValueKey(_showSubjects ? 'math-lab-subject-all' : 'math-lab-subject-open'),
              onPressed: _toggleSubjects,
              icon: Icon(_showSubjects ? Icons.school_outlined : Icons.category_outlined, size: 18),
              label: Text(_showSubjects ? '학년별 보기' : '과목 선택'),
            )
          : null,
      body: Stack(
        children: [
          Padding(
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
          if (widget.corner != null && !_combined)
            Positioned(
              right: 0,
              bottom: 0,
              child: widget.corner!,
            ),
        ],
      ),
    );
  }

  Widget _leftPane(bool compact) {
    final recent = _recent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _greeting(recent, compact),
        SizedBox(height: compact ? 8 : 10),
        if (recent == null)
          _welcome(compact)
        else
          _recentCard(recent, compact),
        const Spacer(),
        if (recent != null) ...[
          _PressScale(
            key: ValueKey('$_keyPart-lab-continue'),
            onPressed: _continue,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: EyChrome.seal,
                borderRadius: BorderRadius.circular(12),
              ),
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

  Widget _greeting(ElemLabRecent? recent, bool compact) {
    final size = compact ? 56.0 : 72.0;
    final body = recent == null
        ? (_showSubjects ? '안녕! 오른쪽에서 공부할 과목을 골라 보세요.' : '안녕! 오늘은 어느 학년부터 볼까요? 오른쪽 카드를 눌러 시작해 보세요.')
        : '${recent.gradeLabel}에서 「${recent.unitTitle.isEmpty ? recent.gradeLabel : recent.unitTitle}」 공부를 하고 있었어요. 이어서 할까요?';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: ElemHollongAvatar(size: size),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TeacherBubble(text: body, compact: compact),
        ),
      ],
    );
  }

  Widget _welcome(bool compact) {
    return DecoratedBox(
      key: ValueKey('$_keyPart-lab-welcome'),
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
              _showSubjects
                  ? '고등 선택 과목을 고르면 그 과목에 해당하는 단원만 볼 수 있어요.'
                  : _combined
                  ? '위 줄은 중등, 아래 줄은 고등이에요. 학년을 고르면 원리부터 짚는 개념학습으로 가요.'
                  : _upper
                  ? '학년을 고르면 원리부터 짚는 개념학습으로 가요. 오른쪽 카드를 눌러 시작해 보세요.'
                  : '학년을 고르면 그 학년 개념정리·연산으로 가요. 오른쪽 카드를 눌러 시작해 보세요.',
              style: TextStyle(
                color: EyChrome.ink,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 15 : 16,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentCard(ElemLabRecent recent, bool compact) {
    final accent = elemLabGradeAccent(recent.grade);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0B000), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, compact ? 10 : 12, 14, compact ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '최근에 한 학습',
              style: TextStyle(
                color: EyChrome.teacherName,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 13 : 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              recent.headline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: EyChrome.ink,
                fontWeight: FontWeight.w900,
                fontSize: compact ? 18 : 20,
              ),
            ),
            if (recent.activity.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                recent.activity,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: EyChrome.inkSoft,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 13 : 14,
                ),
              ),
            ],
            const SizedBox(height: 2),
            Text(
              recent.gradeLabel,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 12 : 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentProgress(ElemLabRecent recent, bool compact) {
    final course = ElemCourses.forGrade(recent.grade);
    final store = _store;
    if (course == null || store == null) return const SizedBox.shrink();
    final (done, total) = elemLabGradeCounts(store, course);
    final ratio = total == 0 ? 0.0 : done / total;
    return Column(
      children: [
        _ProgressBar(ratio: ratio, color: elemLabGradeAccent(recent.grade)),
        const SizedBox(height: 4),
        Text(
          total == 0
              ? '${recent.gradeLabel} 진도'
              : '${recent.gradeLabel} 진도  $done/$total 소단원',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: EyChrome.inkSoft,
            fontWeight: FontWeight.w700,
            fontSize: compact ? 12 : 13,
          ),
        ),
      ],
    );
  }

  Widget _rightPane(bool compact) {
    if (_showSubjects && _hasSubjectPicker) return _subjectPane(compact);
    if (!_grid) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _grades.length; i++) ...[
            if (i > 0) SizedBox(width: compact ? 8 : 12),
            Expanded(child: _gradeCard(_grades[i], compact: false)),
          ],
        ],
      );
    }
    const cols = 3;
    final rows = <Widget>[];
    for (var r = 0; r < 2; r++) {
      rows.add(
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < cols; c++) ...[
                if (c > 0) SizedBox(width: compact ? 8 : 12),
                Expanded(
                  child: _gradeCard(
                    _grades[r * cols + c],
                    // 중고등은 태블릿에서 큰 카드, 작은 가로 화면에서는 작은 카드.
                    compact: _combined ? compact : true,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
      if (r == 0) rows.add(SizedBox(height: compact ? 8 : 12));
    }
    if (_combined && widget.corner != null) {
      rows.add(Align(alignment: Alignment.centerRight, child: widget.corner));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  /// Four electives are a normal 2 x 2 note-card pane, never a modal route.
  Widget _subjectPane(bool compact) {
    final options = ElemHighSubject.values;
    return Column(
      key: const ValueKey('math-lab-subject-pane'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) SizedBox(height: compact ? 8 : 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _subjectCard(options[row * 2], compact)),
                SizedBox(width: compact ? 8 : 12),
                Expanded(child: _subjectCard(options[row * 2 + 1], compact)),
              ],
            ),
          ),
        ],
        if (_combined && widget.corner != null)
          Align(alignment: Alignment.centerRight, child: widget.corner),
      ],
    );
  }

  Widget _subjectCard(ElemHighSubject option, bool compact) {
    final (icon, accent) = switch (option) {
      ElemHighSubject.calculus1 => (Icons.show_chart, elemLabGradeAccent(11)),
      ElemHighSubject.calculus2 => (Icons.timeline, elemLabGradeAccent(12)),
      ElemHighSubject.probability => (Icons.bar_chart, const Color(0xFF1E4D8C)),
      ElemHighSubject.geometry => (Icons.category_outlined, const Color(0xFF2D8C5F)),
    };
    return _PressScale(
      key: ValueKey('math-lab-subject-' + option.name),
      onPressed: () => _openSubject(option),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: EyChrome.paperCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: EyChrome.line),
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 6 : 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 5, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(5))),
              const SizedBox(height: 4),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: math.max(1.0, box.maxWidth),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: compact ? 28 : 38, color: accent),
                            const SizedBox(height: 4),
                            Text(option.label, textAlign: TextAlign.center, style: TextStyle(color: EyChrome.ink, fontWeight: FontWeight.w900, fontSize: compact ? 18 : 24)),
                            const SizedBox(height: 3),
                            Text(option.description, textAlign: TextAlign.center, style: TextStyle(color: EyChrome.inkSoft, fontWeight: FontWeight.w700, fontSize: compact ? 12 : 14, height: 1.2)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradeCard(int grade, {required bool compact}) {
    final course = ElemCourses.forGrade(grade);
    final store = _store;
    var done = 0;
    var total = 0;
    if (course != null && store != null) {
      final c = elemLabGradeCounts(store, course);
      done = c.$1;
      total = c.$2;
    }
    final recent = _recent;
    final ready = _gradeReady(grade);
    final high = _combined && grade >= 10;
    return ElemLabGradeCard(
      key: ValueKey(elemLabGradeKey(grade)),
      grade: grade,
      accent: elemLabGradeAccent(grade),
      done: ready ? done : 0,
      total: ready ? total : 0,
      recent: ready && recent?.grade == grade,
      ready: ready,
      compact: compact,
      bandTag: _combined ? (high ? '고등' : '중등') : null,
      tint: high ? const Color(0xFFF1EFF8) : null,
      badge: (_combined && !ready) ? '준비중' : null,
      lockedMessage: ready ? null : '준비중이에요',
      onPressed: !ready ? null : () => unawaited(_openGrade(grade)),
      onLockedTap: (_combined && !ready) ? () => _showSoon(grade) : null,
    );
  }
}

/// 학년 카드. 테스트는 [onPressed]로 열림 여부를 확인한다. 키는 기존 `elem-lab-grade-N` 을 쓴다.
class ElemLabGradeCard extends StatelessWidget {
  const ElemLabGradeCard({
    super.key,
    required this.grade,
    required this.accent,
    required this.done,
    required this.total,
    required this.onPressed,
    this.recent = false,
    this.ready = true,
    this.compact = false,
    this.bandTag,
    this.tint,
    this.badge,
    this.lockedMessage,
    this.onLockedTap,
  });

  final int grade;
  final Color accent;
  final int done;
  final int total;
  final bool recent;
  final bool ready;
  final bool compact;

  /// 준비된 학년이면 과정 화면을 연다. 없으면 null.
  final VoidCallback? onPressed;

  /// 왼쪽 위 작은 학교급 표시(중고등 학습소의 「중등」 · 「고등」).
  final String? bandTag;

  /// 카드 바탕색(없으면 기본 종이색). 고등 줄을 살짝 구분한다.
  final Color? tint;

  /// 오른쪽 위 배지(아직 과정이 없는 학년의 「준비중」). 「이어서」 배지가 우선한다.
  final String? badge;

  /// 준비 전 카드 아래 안내 문구(없으면 「준비 중」).
  final String? lockedMessage;

  /// 준비 전 카드를 눌렀을 때(안내 메시지). [onPressed] 는 계속 null 이다.
  final VoidCallback? onLockedTap;

  @override
  Widget build(BuildContext context) {
    final label = elemLabGradeLabel(grade);
    final ratio = total == 0 ? 0.0 : done / total;
    final msg = !ready
        ? (lockedMessage ?? '준비 중')
        : (done == 0 || total == 0)
            ? '아직 시작 전'
            : '$done/$total 소단원';
    return _PressScale(
      onPressed: onPressed ?? (ready ? null : onLockedTap),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ready ? (tint ?? EyChrome.paperCard) : (tint ?? EyChrome.paperCard).withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: recent ? accent : EyChrome.line,
            width: recent ? 3 : 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, compact ? 6 : 8, 8, compact ? 6 : 10),
          child: Stack(
            children: [
              Column(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: ready ? accent : EyChrome.line,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 6 : 10),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElemLabGradeIcon(
                              grade: grade,
                              color: ready ? accent : EyChrome.disabledInk,
                              size: compact ? 44 : 54,
                            ),
                            SizedBox(height: compact ? 4 : 8),
                            Text(
                              ready || badge != null ? label : '$label · 준비 중',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ready ? EyChrome.ink : EyChrome.disabledInk,
                                fontWeight: FontWeight.w900,
                                fontSize: compact ? 22 : 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _ProgressBar(ratio: ready ? ratio : 0, color: accent),
                  const SizedBox(height: 4),
                  Text(
                    msg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EyChrome.inkSoft,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (bandTag != null)
                Positioned(
                  top: 10,
                  left: 0,
                  child: Text(
                    bandTag!,
                    style: TextStyle(
                      color: ready ? accent : EyChrome.disabledInk,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                ),
              if (!recent && badge != null)
                Positioned(
                  top: 10,
                  right: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ready ? accent : EyChrome.line,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: Text(
                        badge!,
                        style: TextStyle(
                          color: ready ? Colors.white : EyChrome.inkSoft,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
              if (recent)
                Positioned(
                  top: 10,
                  right: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      child: Text(
                        '이어서',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 터치하면 0.96배로 줄어든다.
class _PressScale extends StatefulWidget {
  const _PressScale({super.key, required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  var _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return AnimatedScale(
      scale: _down && enabled ? 0.96 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPressed,
          onHighlightChanged: enabled
              ? (v) {
                  if (mounted) setState(() => _down = v);
                }
              : null,
          borderRadius: BorderRadius.circular(16),
          child: widget.child,
        ),
      ),
    );
  }
}

class _TeacherBubble extends StatelessWidget {
  const _TeacherBubble({required this.text, required this.compact});

  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
              style: TextStyle(
                color: EyChrome.teacherName,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              text,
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
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final fill = (w * ratio.clamp(0.0, 1.0)).clamp(0.0, w);
        return SizedBox(
          height: 10,
          width: w,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFECE4D6),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: EyChrome.line),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: fill < 2
                  ? const SizedBox.shrink()
                  : Container(
                      width: fill,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// 학년을 나타내는 작은 그림. 은설·흑설은 쓰지 않는다.
class ElemLabGradeIcon extends StatelessWidget {
  const ElemLabGradeIcon({super.key, required this.grade, required this.color, this.size = 48});

  final int grade;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GradeIconPainter(grade: grade, color: color),
    );
  }
}

class _GradeIconPainter extends CustomPainter {
  const _GradeIconPainter({required this.grade, required this.color});

  final int grade;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final bg = Paint()..color = Color.lerp(color, Colors.white, 0.86)!;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, s * 0.04);
    canvas.drawCircle(c, s / 2 - 1, bg);
    canvas.drawCircle(c, s / 2 - 1, ring);
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, s * 0.06)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (grade) {
      case 1:
        _text(canvas, size, '123', s * 0.34);
      case 2:
        for (var r = 0; r < 2; r++) {
          for (var col = 0; col < 3; col++) {
            final o = Offset(
              c.dx + (col - 1) * s * 0.18,
              c.dy + (r - 0.5) * s * 0.2,
            );
            canvas.drawCircle(o, s * 0.055, fill);
          }
        }
      case 3:
        _text(canvas, size, '½', s * 0.42);
      case 4:
        final p = Path()
          ..moveTo(c.dx - s * 0.22, c.dy + s * 0.16)
          ..lineTo(c.dx + s * 0.24, c.dy + s * 0.16)
          ..moveTo(c.dx - s * 0.22, c.dy + s * 0.16)
          ..lineTo(c.dx + s * 0.08, c.dy - s * 0.22);
        canvas.drawPath(p, ink);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(c.dx - s * 0.22, c.dy + s * 0.16), radius: s * 0.16),
          -0.15,
          -0.85,
          false,
          ink,
        );
      case 5:
        final a = s * 0.16;
        final path = Path()
          ..moveTo(c.dx - a, c.dy - a * 0.2)
          ..lineTo(c.dx + a, c.dy - a * 0.2)
          ..lineTo(c.dx + a, c.dy + a * 1.1)
          ..lineTo(c.dx - a, c.dy + a * 1.1)
          ..close()
          ..moveTo(c.dx - a, c.dy - a * 0.2)
          ..lineTo(c.dx - a * 0.2, c.dy - a * 1.0)
          ..lineTo(c.dx + a * 1.5, c.dy - a * 1.0)
          ..lineTo(c.dx + a, c.dy - a * 0.2)
          ..moveTo(c.dx + a, c.dy - a * 0.2)
          ..lineTo(c.dx + a * 1.5, c.dy - a * 1.0)
          ..lineTo(c.dx + a * 1.5, c.dy + a * 0.3)
          ..lineTo(c.dx + a, c.dy + a * 1.1);
        canvas.drawPath(path, ink);
      case 6:
        _text(canvas, size, '%', s * 0.42);
      case 7:
        _text(canvas, size, '±x', s * 0.32);
      case 8:
        canvas.drawLine(
          Offset(c.dx - s * 0.22, c.dy + s * 0.16),
          Offset(c.dx + s * 0.24, c.dy + s * 0.16),
          ink,
        );
        canvas.drawLine(
          Offset(c.dx - s * 0.16, c.dy + s * 0.22),
          Offset(c.dx - s * 0.16, c.dy - s * 0.22),
          ink,
        );
        canvas.drawLine(
          Offset(c.dx - s * 0.2, c.dy + s * 0.12),
          Offset(c.dx + s * 0.2, c.dy - s * 0.18),
          ink,
        );
      default:
        _text(canvas, size, 'x²', s * 0.36);
    }
  }

  void _text(Canvas canvas, Size size, String t, double fs) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: fs,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _GradeIconPainter old) =>
      old.grade != grade || old.color != color;
}
