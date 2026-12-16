/// 새 초·중등 학습소 트리와 기존 연산 레벨(숙제·대결·진도에 쓰는 레벨 ID)을
/// 잇는 별칭표.
///
/// - 기존 레벨 ID·이미 내려진 숙제 기록·별은 그대로 둔다. 이 표는 "어느 학습소
///   트리가 어떤 기존 레벨과 같은 유형인지"만 알려 준다.
/// - 기본 연결은 각 트리의 [ElemTree.legacyLevelIds] 이다.
/// - [ElemLegacyLinks.supplemental] 은 트리 데이터에 빠져 있던 명백한 연결이다.
///   학습소 화면의 '기존 연산' 버튼이 바뀌지 않도록 트리 데이터가 아니라 여기에 둔다.
/// - 화면에 보이는 이름([ElemLegacyLink.labelKo])에는 내부 ID를 넣지 않는다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';

export 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart' show elemGradeLabel;

/// 기존 레벨 하나가 걸린 학습소 트리 한 곳.
class ElemLegacyLink {
  const ElemLegacyLink({
    required this.grade,
    required this.term,
    required this.unitId,
    required this.unitTitle,
    required this.treeId,
    required this.treeTitle,
    required this.cycle,
    this.supplemental = false,
  });

  /// 1~6 초등, 7~9 중1~중3.
  final int grade;
  final int term;
  final String unitId;
  final String unitTitle;
  final String treeId;
  final String treeTitle;
  final ElemCycle cycle;

  /// 트리 데이터가 아니라 [ElemLegacyLinks.supplemental] 에서 온 연결인지.
  final bool supplemental;

  String get gradeLabel => elemGradeLabel(grade);

  /// '중3 · 근호를 포함한 식의 계산 · 근호를 포함한 식의 덧셈과 뺄셈'
  String get labelKo =>
      '$gradeLabel · ${plainMathTitle(unitTitle)} · ${plainMathTitle(treeTitle)}';
}

// '초3', '중2', '고1' 같은 짧은 학년 이름은 domain/elem_grade_label.dart 의 [elemGradeLabel]을 쓴다.

const _superDigits = {
  '0': '⁰',
  '1': '¹',
  '2': '²',
  '3': '³',
  '4': '⁴',
  '5': '⁵',
  '6': '⁶',
  '7': '⁷',
  '8': '⁸',
  '9': '⁹',
};

final _superscript = RegExp(r'\^\{([^{}]*)\}');

/// 학습소 제목의 수식 표기(`x^{2}`)를 일반 글자(`x²`)로 바꾼다.
/// 숫자 지수만 위 첨자로, 나머지는 `^(…)` 로 둔다.
String plainMathTitle(String s) => s.replaceAllMapped(_superscript, (m) {
  final body = m.group(1)!;
  if (body.isNotEmpty && body.split('').every(_superDigits.containsKey)) {
    return body.split('').map((c) => _superDigits[c]!).join();
  }
  return '^($body)';
});

abstract final class ElemLegacyLinks {
  /// 트리 데이터에 빠져 있던 명백한 연결(트리 ID → 기존 레벨 ID).
  ///
  /// 표본 문항으로 확인한 같은 유형만 넣었다. 고교 범위(a⁰·음의 지수·근과 계수)나
  /// 터치 활동 레벨은 넣지 않는다.
  static const supplemental = <String, List<String>>{
    // (−2)², −2² 처럼 부호와 거듭제곱.
    '중1-정유-03': ['M-EXP-11'],
    // 계수·부호가 있는 단항식의 지수법칙.
    '중2-식-01': ['M-EXP-08', 'M-EXP-09', 'M-EXP-10'],
    // (x+1)(2x+3) 같은 다항식의 곱.
    '중2-식-03': ['M-POLY-10'],
    // √ 곱셈·나눗셈.
    '중3-근호계산-01': [
      'M-MUL-08',
      'M-MUL-09',
      'M-MUL-10',
      'M-MUL-11',
      'M-DIV-08',
      'M-DIV-09',
      'M-DIV-10',
      'M-DIV-11',
    ],
    // √ 덧셈·뺄셈.
    '중3-근호계산-03': [
      'M-ADD-08',
      'M-ADD-09',
      'M-ADD-10',
      'M-ADD-11',
      'M-SUB-08',
      'M-SUB-09',
      'M-SUB-10',
      'M-SUB-11',
    ],
    // √117 + √52, √240 ÷ √135 처럼 간단히 한 뒤 계산.
    '중3-근호계산-04': ['M-ADD-07', 'M-SUB-07', 'M-MUL-07', 'M-DIV-07'],
  };

  /// 준비된 학년(초1~중3) 순서. 기존 연산 레벨이 걸린 학년만이다
  /// (고등은 기존 레벨이 없어 숙제 · 대결 별칭표에 넣지 않는다. 고등 트리 찾기는 [ElemHomework.locate]).
  static List<int> get grades => [
    ...ElemCourses.readyGrades,
    ...ElemCourses.middleGrades,
  ];

  /// 트리에 걸린 기존 레벨 ID. 트리 데이터 순서 → 보충 연결 순서, 중복 없음.
  static List<String> levelIdsOf(ElemTree tree) {
    final out = <String>[...tree.legacyLevelIds];
    for (final id in supplemental[tree.id] ?? const <String>[]) {
      if (!out.contains(id)) out.add(id);
    }
    return out;
  }

  static Map<String, List<ElemLegacyLink>>? _byLevel;

  /// 기존 레벨 ID → 걸린 학습소 트리들(학년·학기·단원·트리 순).
  static Map<String, List<ElemLegacyLink>> get byLevel => _byLevel ??= _build();

  static Map<String, List<ElemLegacyLink>> _build() {
    final out = <String, List<ElemLegacyLink>>{};
    for (final grade in grades) {
      final course = ElemCourses.forGrade(grade);
      if (course == null) continue;
      for (final unit in course.units) {
        for (final tree in unit.allTrees) {
          for (final id in levelIdsOf(tree)) {
            out
                .putIfAbsent(id, () => [])
                .add(
                  ElemLegacyLink(
                    grade: grade,
                    term: unit.term,
                    unitId: unit.id,
                    unitTitle: unit.title,
                    treeId: tree.id,
                    treeTitle: tree.title,
                    cycle: tree.cycle,
                    supplemental: !tree.legacyLevelIds.contains(id),
                  ),
                );
          }
        }
      }
    }
    return out;
  }

  /// 이 기존 레벨이 걸린 학습소 트리들. 없으면 빈 목록.
  static List<ElemLegacyLink> forLevel(String levelId) =>
      byLevel[levelId] ?? const [];

  /// 대표 연결: 1순환(기초) 트리가 있으면 그중 첫째, 없으면 첫 연결.
  static ElemLegacyLink? primaryFor(String levelId) {
    final links = forLevel(levelId);
    if (links.isEmpty) return null;
    for (final l in links) {
      if (l.cycle == ElemCycle.foundation) return l;
    }
    return links.first;
  }
}
