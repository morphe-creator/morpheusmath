/// 학습 중도 이탈 팝업에 보여 줄 「연관 저학년 · 아랫단원」 추천을 찾는다.
///
/// 수학: 기존 아랫단계 지도 [ElemPrereqMap.lowerOf] (초1~고3, 결과 화면 D등급 안내와 같은 자료)를 먼저 쓰고,
///       거기 없는 단원(학년 첫 단원 등)은 같은 학년 과정의 바로 앞 대단원, 그것도 없으면 이전 학년의 마지막 대단원.
/// 중등 과학: 단원 들어가기 전 「연관 개념 확인」 자료([MathPrereq])의 앞 단원을 먼저 쓴다.
///       앱 안 단원으로 바로 가는 연결([MathPrereqConcept.linkUnit])이 있으면 그 중등 단원,
///       없으면 이름표(예: 초등 5 「용해와 용액」)의 「 」 안 단원 이름으로 초등·중등 과학 단원을 찾는다.
///       그래도 없으면 같은 흐름의 바로 앞 단원.
/// 고등 과학: 선수 자료가 따로 없어, 과목별 연관 중등 단원 표 + 같은 과목의 바로 앞 단원.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_course_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_unit_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart' as mid;
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart' as mid_catalog;
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_unit_screen.dart';
import 'package:morpheusmath/templates/node_v2/spec.dart' as high;
import 'package:morpheusmath/features/science/high_sci_v2/units/catalog.dart' as high_catalog;

enum LowerTargetKind { mathUnit, elemScienceUnit, midScienceUnit, highScienceUnit }

/// 추천 카드 하나.
class LowerContentTarget {
  const LowerContentTarget({
    required this.kind,
    required this.id,
    required this.label,
    required this.reason,
    required this.open,
  });

  final LowerTargetKind kind;

  /// 대상 단원 id(수학·초등 과학) 또는 목록 번호 문자열(중등 과학) 또는 badge(고등 과학).
  final String id;

  /// 카드 제목. 예: 「중1 정수와 유리수」, 「초5 과학 · 용해와 용액」.
  final String label;

  /// 왜 이어지는지 한 줄.
  final String reason;

  final Future<void> Function(BuildContext context) open;
}

String _mathGradeLabel(int grade) => grade >= 7 ? elemGradeLabel(grade) : '초$grade';

abstract final class LowerContentMapper {
  static const int maxTargets = 2;

  // ───────────────────────── 수학 ─────────────────────────

  /// [treeId] 는 연습·개념 트리 id, [unitId] 는 대단원 id. 둘 중 아는 쪽을 준다.
  static List<LowerContentTarget> forMath({String? treeId, String? unitId, int? grade}) {
    ElemUnitRef? ref;
    if (unitId != null) ref = ElemPrereqMap.unitById(unitId);
    if (ref == null && treeId != null) {
      ref = ElemPrereqMap.unitOfTree(treeId) ?? ElemPrereqMap.unitById(treeId);
      // 심화·총괄평가처럼 뒤에 꼬리가 붙은 id는 앞부분이 원래 트리 id다.
      if (ref == null) {
        var id = treeId;
        while (ref == null && id.contains('/')) {
          id = id.substring(0, id.lastIndexOf('/'));
          ref = ElemPrereqMap.unitOfTree(id);
        }
      }
    }
    if (ref == null) return const [];
    final out = <LowerContentTarget>[];
    for (final lower in ElemPrereqMap.lowerOf(ref.unit.id)) {
      if (lower.unit.id == ref.unit.id) continue;
      out.add(_mathTarget(
        lower,
        lower.grade < ref.grade
            ? '${_mathGradeLabel(lower.grade)} 때 배운 「${lower.unit.title}」 위에 쌓는 내용이에요.'
            : '바로 앞에서 배운 「${lower.unit.title}」 위에 쌓는 내용이에요.',
      ));
    }
    if (out.isEmpty) {
      final prev = _previousMathUnit(ref);
      if (prev != null) {
        out.add(_mathTarget(
          prev,
          prev.grade < ref.grade
              ? '${_mathGradeLabel(prev.grade)} 마지막 단원부터 차근차근 이어 볼 수 있어요.'
              : '바로 앞 단원 「${prev.unit.title}」부터 다시 이어 볼 수 있어요.',
        ));
      }
    }
    return out.take(maxTargets).toList();
  }

  static ElemUnitRef? _previousMathUnit(ElemUnitRef ref) {
    final course = ElemCourses.forGrade(ref.grade);
    final units = course?.units ?? const <ElemUnit>[];
    final i = units.indexWhere((u) => u.id == ref.unit.id);
    if (i > 0) return ElemUnitRef(ref.grade, units[i - 1]);
    for (var g = ref.grade - 1; g >= 1; g--) {
      final prev = ElemCourses.forGrade(g);
      if (prev != null && prev.units.isNotEmpty) return ElemUnitRef(g, prev.units.last);
    }
    return null;
  }

  static LowerContentTarget _mathTarget(ElemUnitRef r, String reason) => LowerContentTarget(
        kind: LowerTargetKind.mathUnit,
        id: r.unit.id,
        label: '${_mathGradeLabel(r.grade)} ${r.unit.title}',
        reason: reason,
        open: (context) => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ElemCourseScreen(grade: r.grade, initialUnitId: r.unit.id),
          ),
        ),
      );

  // ───────────────────────── 중등 과학 ─────────────────────────

  /// 예전 교육과정 이름 등, 지금 초등 과학 단원 이름과 다른 이름표 → 초등 과학 단원 id.
  static const Map<String, String> elemScienceAliases = {
    '물질의 상태': 'g3-matter',
    '화산과 지진': 'g4-earth',
    '지층과 화석': 'g4-earth',
    '그림자와 거울': 'g6-lens',
    '열 전달과 우리 생활': 'g5-heat',
    '생물과 환경': 'g4-eco',
    '다양한 생물과 우리 생활': 'g4-micro',
  };

  static int midScienceGradeOfIndex(int index) => index < 7 ? 1 : (index < 15 ? 2 : 3);

  static List<LowerContentTarget> forMidScience(mid.UnitSpec unit) {
    final units = mid_catalog.allUnits;
    final index = units.indexWhere((u) => identical(u, unit) || (u.badge == unit.badge && u.title == unit.title));
    final out = <LowerContentTarget>[];
    final seen = <String>{};

    void add(LowerContentTarget? t) {
      if (t == null) return;
      if (t.kind == LowerTargetKind.midScienceUnit && index >= 0 && t.id == '$index') return;
      if (seen.add('${t.kind.name}:${t.id}')) out.add(t);
    }

    final concepts = unit.mathStyle?.prereq?.concepts ?? const [];
    for (final c in concepts) {
      if (out.length >= maxTargets) break;
      final linked = c.linkUnit?.call();
      if (linked != null) {
        add(_midScienceTarget(linked, '이 단원에서 이어 쓰는 「${c.name}」을 먼저 배운 단원이에요.'));
        continue;
      }
      for (final t in _targetsFromLabel(c.unitLabel, c.name)) {
        if (out.length >= maxTargets) break;
        add(t);
      }
    }
    if (out.isEmpty && index > 0) {
      add(_midScienceTarget(units[index - 1], '바로 앞 단원부터 차근차근 이어 볼 수 있어요.', previous: true));
    }
    if (out.isEmpty && index == 0) {
      // 중1 첫 단원: 초등 과학 6학년 과정으로.
      final course = ElemScienceCourses.byGrade(6);
      if (course != null && course.units.isNotEmpty) {
        add(_elemScienceTarget(6, course.units.first.id, '초등 과학에서 배운 탐구 방법을 다시 떠올려 볼 수 있어요.'));
      }
    }
    return out.take(maxTargets).toList();
  }

  static final RegExp _quoted = RegExp('「([^」]+)」');

  static List<LowerContentTarget> _targetsFromLabel(String label, String conceptName) {
    final out = <LowerContentTarget>[];
    final names = [for (final m in _quoted.allMatches(label)) m.group(1)!.trim()];
    final elemGrade = RegExp('초(?:등)?\\s*([1-6])').firstMatch(label);
    final midGrade = RegExp('중([1-3])').firstMatch(label);
    for (final name in names) {
      if (midGrade != null) {
        final t = _findMidScienceByTitle(name);
        if (t != null) {
          out.add(_midScienceTarget(t, '이 단원에서 이어 쓰는 「$conceptName」을 먼저 배운 단원이에요.'));
          continue;
        }
      }
      final elem = _findElemScience(name, elemGrade == null ? null : int.parse(elemGrade.group(1)!));
      final elemTarget = elem == null
          ? null
          : _elemScienceTarget(elem.$1, elem.$2, '초등 때 배운 「$name」 위에 쌓는 내용이에요.');
      if (elemTarget != null) {
        out.add(elemTarget);
        continue;
      }
      final t = _findMidScienceByTitle(name);
      if (t != null) {
        out.add(_midScienceTarget(t, '이 단원에서 이어 쓰는 「$conceptName」을 먼저 배운 단원이에요.'));
      }
    }
    return out;
  }

  static (int, String)? _findElemScience(String name, int? gradeHint) {
    final alias = elemScienceAliases[name];
    if (alias != null) {
      for (final c in ElemScienceCourses.all) {
        for (final u in c.units) {
          if (u.id == alias) return (c.grade, u.id);
        }
      }
    }
    // 이름표의 학년이 지금 교육과정과 다를 수 있어, 이름이 같으면 학년은 따지지 않는다.
    (int, String)? hinted;
    for (final c in ElemScienceCourses.all) {
      for (final u in c.units) {
        if (u.title == name) {
          if (gradeHint != null && c.grade == gradeHint) hinted = (c.grade, u.id);
          return hinted ?? (c.grade, u.id);
        }
      }
    }
    return null;
  }

  static mid.UnitSpec? _findMidScienceByTitle(String name) {
    for (final u in mid_catalog.allUnits) {
      if (u.title == name) return u;
    }
    return null;
  }

  static LowerContentTarget? _elemScienceTarget(int grade, String unitId, String reason) {
    final course = ElemScienceCourses.byGrade(grade);
    if (course == null) return null;
    String? title;
    for (final u in course.units) {
      if (u.id == unitId) title = u.title;
    }
    if (title == null) return null;
    final t = title;
    return LowerContentTarget(
      kind: LowerTargetKind.elemScienceUnit,
      id: unitId,
      label: '초$grade 과학 · $t',
      reason: reason,
      open: (context) => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ElemScienceCourseScreen(course: course, focusUnitId: unitId),
        ),
      ),
    );
  }

  static LowerContentTarget _midScienceTarget(mid.UnitSpec u, String reason, {bool previous = false}) {
    final units = mid_catalog.allUnits;
    var index = units.indexWhere((x) => identical(x, u) || (x.badge == u.badge && x.title == u.title));
    if (index < 0) index = 0;
    final grade = midScienceGradeOfIndex(index);
    return LowerContentTarget(
      kind: LowerTargetKind.midScienceUnit,
      id: '$index',
      label: '중$grade 과학 · ${u.title}',
      reason: previous ? reason : reason,
      open: (context) => MidSciV2UnitScreen.open(context, index),
    );
  }

  // ───────────────────────── 고등 과학 ─────────────────────────

  /// 고등 선택과학 badge → 연관 중등 과학 단원 이름(먼저 다지면 좋은 것).
  static const Map<String, List<String>> highScienceLower = {
    '물리1-01': ['운동과 에너지', '힘의 작용'],
    '물리1-02': ['운동과 에너지'],
    '물리1-03': ['운동과 에너지'],
    '물리1-04': ['전기와 자기'],
    '물리1-05': ['전기와 자기'],
    '물리1-06': ['빛과 파동'],
    '화학1-01': ['물질의 구성'],
    '화학1-02': ['화학 반응의 규칙성'],
    '화학1-03': ['물질의 구성', '물질의 특성'],
    '화학1-04': ['물질의 구성'],
    '화학1-05': ['화학 반응의 규칙성'],
    '화학1-06': ['화학 반응의 규칙성'],
    '생명1-01': ['동물과 에너지', '생물의 구성과 다양성'],
    '생명1-02': ['자극과 반응'],
    '생명1-03': ['자극과 반응', '동물과 에너지'],
    '생명1-04': ['자극과 반응'],
    '생명1-05': ['생식과 유전', '생물의 구성과 다양성'],
    '생명1-06': ['생물의 구성과 다양성'],
    '지구1-01': ['지권의 변화'],
    '지구1-02': ['지권의 변화'],
    '지구1-03': ['수권과 해수의 순환'],
    '지구1-04': ['날씨와 기후변화'],
    '지구1-05': ['별과 우주', '태양계'],
    '지구1-06': ['별과 우주'],
  };

  static List<LowerContentTarget> forHighScience(high.UnitSpec unit) {
    final out = <LowerContentTarget>[];
    for (final name in highScienceLower[unit.badge] ?? const <String>[]) {
      final t = _findMidScienceByTitle(name);
      if (t != null) {
        out.add(_midScienceTarget(t, '중학교 때 배운 「$name」 위에 쌓는 내용이에요.'));
      }
      if (out.length >= maxTargets) break;
    }
    if (out.isEmpty) {
      final all = high_catalog.allUnits;
      final i = all.indexWhere((u) => u.badge == unit.badge);
      if (i > 0 && all[i - 1].area == unit.area) {
        final prev = all[i - 1];
        out.add(LowerContentTarget(
          kind: LowerTargetKind.highScienceUnit,
          id: prev.badge,
          label: '${prev.area.label} · ${prev.title}',
          reason: '같은 과목의 바로 앞 단원부터 이어 볼 수 있어요.',
          open: (context) => HighSciV2UnitScreen.open(context, prev),
        ));
      }
    }
    return out.take(maxTargets).toList();
  }
}
