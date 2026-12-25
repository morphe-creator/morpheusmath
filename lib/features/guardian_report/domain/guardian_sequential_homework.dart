import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_homework.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_legacy_links.dart';
import 'package:morpheusmath/features/social/domain/homework_bulk_plan.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_grade_match.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';
import 'package:morpheusmath/features/social/presentation/math_homework_catalog.dart';

/// 보호자 순차 진도 숙제에서 고를 수 있는 과목.
enum GuardianHomeworkSubjectChoice {
  math,
  science,
  social,
  korean,
  informatics,
  english,
}

extension GuardianHomeworkSubjectChoiceX on GuardianHomeworkSubjectChoice {
  String get labelKo => switch (this) {
        GuardianHomeworkSubjectChoice.math => '수학',
        GuardianHomeworkSubjectChoice.science => '과학',
        GuardianHomeworkSubjectChoice.social => '사회',
        GuardianHomeworkSubjectChoice.korean => '국어',
        GuardianHomeworkSubjectChoice.informatics => '정보',
        GuardianHomeworkSubjectChoice.english => '영어',
      };

  /// 기존 숙제 전송에 쓰는 과목. 준비 중 과목은 null.
  HomeworkSubject? get homeworkSubject => switch (this) {
        GuardianHomeworkSubjectChoice.math => HomeworkSubject.math,
        GuardianHomeworkSubjectChoice.science => HomeworkSubject.science,
        GuardianHomeworkSubjectChoice.social => HomeworkSubject.social,
        GuardianHomeworkSubjectChoice.korean => HomeworkSubject.korean,
        GuardianHomeworkSubjectChoice.informatics => null,
        GuardianHomeworkSubjectChoice.english => null,
      };
}

/// 추천 단원 하나와 그 안에서 보낼 세부 학습.
class GuardianRecommendedUnit {
  const GuardianRecommendedUnit({
    required this.unitId,
    required this.titleKo,
    required this.stages,
  });

  final String unitId;
  final String titleKo;
  final List<({String stageId, String titleKo})> stages;
}

class GuardianHomeworkRecommendation {
  const GuardianHomeworkRecommendation({
    required this.units,
    required this.allCompleted,
    required this.contentPreparing,
    this.messageKo,
  });

  final List<GuardianRecommendedUnit> units;
  final bool allCompleted;
  final bool contentPreparing;
  final String? messageKo;

  int get stageCount =>
      units.fold<int>(0, (sum, u) => sum + u.stages.length);
}

/// 자녀의 학년·완료 진도·진행 중 숙제를 보고 다음 N개 단원을 순서대로 고른다.
abstract final class GuardianSequentialHomeworkPlanner {
  static const countOptions = <int>[1, 2, 3, 5];

  static SchoolGrade? schoolGradeOf(LearnerGradeChoice grade) {
    if (grade == LearnerGradeChoice.none) return SchoolGrade.m1;
    for (final g in SchoolGrade.values) {
      if (g.name == grade.name) return g;
    }
    return null;
  }

  static Future<List<GuardianRecommendedUnit>> orderedUnits({
    required GuardianHomeworkSubjectChoice subject,
    required LearnerGradeChoice grade,
    MathHomeworkMode mathMode = MathHomeworkMode.byCenter,
  }) async {
    final hw = subject.homeworkSubject;
    if (hw == null) return const [];
    final List<HomeworkTreeNode> roots;
    if (hw == HomeworkSubject.math) {
      final schoolGrade = schoolGradeOf(grade);
      final match = HomeworkGradeMatch.rootsFor(
        subject: hw,
        grade: schoolGrade,
        subjectRoots: MathHomeworkCatalog.rootsFor(mathMode),
        mathMode: mathMode,
      );
      roots = mathMode == MathHomeworkMode.byCenter && !match.matched
          ? HomeworkGradeMatch.rootsFor(
              subject: hw,
              grade: schoolGrade,
              subjectRoots: MathHomeworkCatalog.byGrade(),
            ).roots
          : match.roots;
    } else {
      final all = await HomeworkCurriculumTrees.forSubject(hw);
      roots = HomeworkGradeMatch.rootsFor(
        subject: hw,
        grade: schoolGradeOf(grade),
        subjectRoots: all,
      ).roots;
    }
    final units = <GuardianRecommendedUnit>[];
    void walk(HomeworkTreeNode node, String parentTitle) {
      if (node.isLeaf) {
        units.add(GuardianRecommendedUnit(
          unitId: node.id,
          titleKo: parentTitle.isEmpty
              ? node.titleKo
              : '$parentTitle · ${node.titleKo}',
          stages: [(stageId: node.id, titleKo: node.titleKo)],
        ));
        return;
      }
      final leavesOnly = node.children.every((c) => c.isLeaf);
      if (leavesOnly) {
        units.add(GuardianRecommendedUnit(
          unitId: node.id,
          titleKo: node.titleKo,
          stages: [
            for (final c in node.children)
              (stageId: c.id, titleKo: c.titleKo),
          ],
        ));
        return;
      }
      for (final c in node.children) {
        walk(c, node.titleKo);
      }
    }

    for (final r in roots) {
      // 학년 갈래 제목은 단원명에 붙이지 않는다.
      if (r.isLeaf) {
        walk(r, '');
      } else if (r.children.every((c) => c.isLeaf)) {
        for (final c in r.children) {
          units.add(GuardianRecommendedUnit(
            unitId: c.id,
            titleKo: c.titleKo,
            stages: [(stageId: c.id, titleKo: c.titleKo)],
          ));
        }
      } else {
        for (final c in r.children) {
          walk(c, '');
        }
      }
    }
    return units;
  }

  /// 이미 완료한 단원과, 남은 학습이 모두 진행 중 숙제인 단원을 건너뛰고 다음 [count]개.
  static GuardianHomeworkRecommendation recommend({
    required GuardianHomeworkSubjectChoice subject,
    required List<GuardianRecommendedUnit> ordered,
    required Set<String> completedStageIds,
    required Set<String> openHomeworkStageIds,
    required int count,
  }) {
    if (subject.homeworkSubject == null) {
      return GuardianHomeworkRecommendation(
        units: const [],
        allCompleted: false,
        contentPreparing: true,
        messageKo: '${subject.labelKo} 단원은 콘텐츠 준비 중이에요.',
      );
    }
    if (ordered.isEmpty) {
      return GuardianHomeworkRecommendation(
        units: const [],
        allCompleted: false,
        contentPreparing: true,
        messageKo: '이 학년 ${subject.labelKo} 단원 목록이 아직 준비되지 않았어요.',
      );
    }
    List<String> linkedLegacyStages(String id) {
      if (subject != GuardianHomeworkSubjectChoice.math || !ElemHomework.isElemStage(id)) return const [];
      final tree = ElemHomework.treeOf(id);
      return tree == null ? const [] : ElemLegacyLinks.levelIdsOf(tree);
    }
    bool isDone(String id) {
      if (completedStageIds.contains(id)) return true;
      final linked = linkedLegacyStages(id);
      return linked.isNotEmpty && linked.every(completedStageIds.contains);
    }
    bool isOpen(String id) => openHomeworkStageIds.contains(id) ||
        linkedLegacyStages(id).any(openHomeworkStageIds.contains);

    final picked = <GuardianRecommendedUnit>[];
    for (final unit in ordered) {
      if (picked.length >= count) break;
      final remaining = [
        for (final s in unit.stages)
          if (!isDone(s.stageId)) s,
      ];
      if (remaining.isEmpty) continue;
      final notYetAssigned = [
        for (final s in remaining)
          if (!isOpen(s.stageId)) s,
      ];
      if (notYetAssigned.isEmpty) continue;
      picked.add(GuardianRecommendedUnit(
        unitId: unit.unitId,
        titleKo: unit.titleKo,
        stages: notYetAssigned,
      ));
    }
    if (picked.isEmpty) {
      return const GuardianHomeworkRecommendation(
        units: [],
        allCompleted: true,
        contentPreparing: false,
        messageKo: '이 학년 과목 진도를 모두 마쳤어요',
      );
    }
    return GuardianHomeworkRecommendation(
      units: picked,
      allCompleted: false,
      contentPreparing: false,
    );
  }
}
