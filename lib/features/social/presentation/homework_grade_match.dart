import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

/// 학년에 맞는 숙제 트리 고르기. 같은 숙제 트리에서 그 학년 갈래만 남긴다.
abstract final class HomeworkGradeMatch {
  /// 수학 학년별 카탈로그([MathHomeworkCatalog.byGrade])에서 학년에 맞는 갈래 이름.
  static List<String> mathGroupTitles(SchoolGrade grade) => switch (grade) {
    SchoolGrade.e1 || SchoolGrade.e2 => const ['초등 1~2학년'],
    SchoolGrade.e3 || SchoolGrade.e4 => const ['초등 3~4학년'],
    SchoolGrade.e5 || SchoolGrade.e6 => const [
      '초등 5~6학년',
      MathHomeworkCatalog.elementaryMixedGrade,
    ],
    SchoolGrade.m1 => const ['중1'],
    SchoolGrade.m2 => const ['중2'],
    SchoolGrade.m3 => const ['중3'],
    SchoolGrade.h1 => const ['공통수학1', '공통수학2'],
    SchoolGrade.h2 => const ['대수', '미적분Ⅰ', '확률과 통계'],
    SchoolGrade.h3 => const ['미적분Ⅱ', '기하'],
  };

  static String bandTitle(GradeBand band) => switch (band) {
    GradeBand.elementary => '초등',
    GradeBand.middle => '중등',
    GradeBand.high => '고등',
  };

  /// 학년에 맞는 뿌리들과, 실제로 좁혔는지(false면 전체 트리).
  ///
  /// - 수학: 학년별 카탈로그에서 그 학년 갈래.
  /// - 초등·중등·고등 갈래가 있는 트리(영단어 등): 같은 학교급 갈래.
  /// - 그 밖의 과목: 전체 트리 그대로.
  static ({List<HomeworkTreeNode> roots, bool matched}) rootsFor({
    required HomeworkSubject subject,
    required SchoolGrade? grade,
    required List<HomeworkTreeNode> subjectRoots,
    List<HomeworkTreeNode>? mathGradeRoots,
    MathHomeworkMode mathMode = MathHomeworkMode.byGrade,
    List<HomeworkTreeNode>? mathModeRoots,
  }) {
    if (grade == null) return (roots: subjectRoots, matched: false);
    if (subject == HomeworkSubject.math) {
      final all =
          mathModeRoots ??
          (mathMode == MathHomeworkMode.byGrade ? mathGradeRoots : null) ??
          MathHomeworkCatalog.rootsFor(mathMode);
      if (mathMode == MathHomeworkMode.byConcept) {
        final gradeGroups = mathGroupTitles(grade);
        final gradeStageIds = <String>{
          for (final group in mathGradeRoots ?? MathHomeworkCatalog.byGrade())
            if (gradeGroups.contains(group.titleKo)) ...group.leafIds,
        };
        HomeworkTreeNode? prune(HomeworkTreeNode node) {
          if (node.isLeaf) return gradeStageIds.contains(node.id) ? node : null;
          final children = node.children
              .map(prune)
              .whereType<HomeworkTreeNode>()
              .toList();
          return children.isEmpty
              ? null
              : HomeworkTreeNode(
                  id: node.id,
                  titleKo: node.titleKo,
                  detailKo: node.detailKo,
                  children: children,
                );
        }

        final picked = all.map(prune).whereType<HomeworkTreeNode>().toList();
        return (
          roots: picked.isEmpty ? all : picked,
          matched: picked.isNotEmpty,
        );
      }
      if (mathMode == MathHomeworkMode.byCenter) {
        final id = 'mathl:${grade.index + 1}';
        final picked = all.where((r) => r.id == id).toList();
        return (
          roots: picked.isEmpty ? all : picked,
          matched: picked.isNotEmpty,
        );
      }
      final want = mathGroupTitles(grade);
      final picked = [
        for (final r in all)
          if (want.contains(r.titleKo)) r,
      ];
      if (picked.isNotEmpty) return (roots: picked, matched: true);
      return (roots: all, matched: false);
    }
    if (subject == HomeworkSubject.science) {
      final want = switch (grade) {
        SchoolGrade.m1 => const ['중1 과학'],
        SchoolGrade.m2 => const ['중2 과학'],
        SchoolGrade.m3 => const ['중3 과학'],
        SchoolGrade.h1 => const ['통합과학1', '통합과학2'],
        SchoolGrade.h2 || SchoolGrade.h3 => const ['물리학', '화학'],
        _ => const <String>[],
      };
      final roots = subjectRoots
          .where((r) => want.contains(r.titleKo))
          .toList();
      if (roots.isNotEmpty) return (roots: roots, matched: true);
    }
    if (subject == HomeworkSubject.social) {
      final want = switch (grade) {
        SchoolGrade.m1 ||
        SchoolGrade.m2 ||
        SchoolGrade.m3 => const ['중등 사회① · 사회②'],
        SchoolGrade.h1 => const ['통합사회1', '통합사회2'],
        SchoolGrade.h2 ||
        SchoolGrade.h3 => const ['사회와 문화', '경제', '동아시아 역사 기행', '세계사'],
        _ => const <String>[],
      };
      final roots = subjectRoots
          .where((r) => want.contains(r.titleKo))
          .toList();
      if (roots.isNotEmpty) return (roots: roots, matched: true);
    }
    final band = bandTitle(grade.band);
    final picked = [
      for (final r in subjectRoots)
        if (r.titleKo.trim() == band) r,
    ];
    if (picked.isNotEmpty) return (roots: picked, matched: true);
    return (roots: subjectRoots, matched: false);
  }
}
