/// 새 초·중등 학습소 숙제(`elem:` 유형) 도우미.
///
/// - 숙제 기록의 단계 ID는 `elem:<트리ID>` 이다. 기존 연산 레벨 ID·이미 나간
///   숙제·진도 키·별은 바꾸지 않는다.
/// - 학생 앱이 이 화면을 아직 모르거나, 지정한 최소 버전보다 낮으면
///   「앱을 업데이트해 주세요」를 보여 준다.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/services/app_update_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_legacy_links.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/social/data/assignment_repository.dart';

/// 새 학습소 숙제 ID와 최소 버전, 트리 찾기, 숙제 완료 알림.
abstract final class ElemHomework {
  static const prefix = 'elem:';

  /// 이 화면이 처음 들어가는 앱 버전. 이보다 낮은 앱은 안내만 보여 준다.
  static const minAppVersion = '0.1.4';

  /// 1.1.0(44) 수신기는 설치 버전 대신 당시 앱 상수 0.1.8+43을 읽는다.
  /// 기존 수신기와 호환되도록 문서 필드에는 그 값을 사용한다.
  static const highMinAppVersion = '0.1.8+43';

  static bool isHighStage(String stageId) {
    final treeId = treeIdOf(stageId);
    return treeId != null && RegExp(r'^고[1-3]-').hasMatch(treeId);
  }

  static String requiredVersionFor(String stageId) =>
      isHighStage(stageId) ? highMinAppVersion : minAppVersion;

  static const updateMessage = '앱을 업데이트해 주세요';

  static bool isElemStage(String stageId) => stageId.startsWith(prefix);

  static String stageIdOf(String treeId) => '$prefix$treeId';

  static String? treeIdOf(String stageId) {
    if (!isElemStage(stageId)) return null;
    final id = stageId.substring(prefix.length).trim();
    return id.isEmpty ? null : id;
  }

  /// 트리를 찾을 학년: 기존 레벨이 걸린 초1~중3 + 준비된 고등 학년(고1 …).
  static List<int> get _lookupGrades => [
    ...ElemLegacyLinks.grades,
    ...ElemCourses.highGrades,
  ];

  static ElemTree? treeOf(String stageId) {
    final treeId = treeIdOf(stageId);
    if (treeId == null) return null;
    for (final grade in _lookupGrades) {
      final tree = ElemCourses.forGrade(grade)?.treeById(treeId);
      if (tree != null) return tree;
    }
    return null;
  }

  /// 학년(1~9, 고등 10~)과 단원을 함께 찾는다. 없으면 null. 오답노트(미션함) 이름표에도 쓴다.
  static ({int grade, ElemUnit unit, ElemTree tree})? locate(String treeId) {
    for (final grade in _lookupGrades) {
      final course = ElemCourses.forGrade(grade);
      if (course == null) continue;
      for (final unit in course.units) {
        for (final tree in unit.allTrees) {
          if (tree.id == treeId) {
            return (grade: grade, unit: unit, tree: tree);
          }
        }
      }
    }
    return null;
  }

  /// 이 트리에 기존 연산 레벨이 하나도 없으면 숙제·대결 새 연결 대상이다.
  static bool isUnlinkedTree(ElemTree tree) =>
      ElemLegacyLinks.levelIdsOf(tree).isEmpty;

  static List<({int grade, ElemUnit unit, ElemTree tree})> unlinkedTrees() {
    final out = <({int grade, ElemUnit unit, ElemTree tree})>[];
    for (final grade in ElemLegacyLinks.grades) {
      final course = ElemCourses.forGrade(grade);
      if (course == null) continue;
      for (final unit in course.units) {
        for (final tree in unit.allTrees) {
          if (isUnlinkedTree(tree)) {
            out.add((grade: grade, unit: unit, tree: tree));
          }
        }
      }
    }
    return out;
  }

  static bool meetsMinVersion({
    String? requiredVersion,
    int requiredBuild = 0,
    String? currentVersion,
    int? currentBuild,
  }) {
    final need = (requiredVersion ?? minAppVersion).trim();
    if (need.isEmpty) return true;
    final curV = currentVersion ?? AppLaunchConfig.appVersion;
    final curB =
        currentBuild ??
        (currentVersion == null ? AppLaunchConfig.buildNumber : 0);
    return AppVersion.parse(
          curV,
          curB,
        ).compareTo(AppVersion.parse(need, requiredBuild)) >=
        0;
  }

  /// 이 앱에서 해당 숙제를 열 수 있는지. 트리가 없거나 버전이 낮으면 false.
  static bool isAvailable(
    String stageId, {
    String? minAppVersion,
    int minAppBuild = 0,
  }) {
    if (!meetsMinVersion(
      requiredVersion: minAppVersion ?? requiredVersionFor(stageId),
      requiredBuild: minAppBuild,
    )) {
      return false;
    }
    return treeOf(stageId) != null;
  }

  /// 실제 설치 버전으로 검증한 뒤 현재 앱에서 열 수 있는 트리만 반환한다.
  static ElemTree? playableTree(
    String stageId, {
    required String installedVersion,
    String? assignmentMinVersion,
  }) {
    if (!meetsMinVersion(
      currentVersion: installedVersion,
      requiredVersion: assignmentMinVersion ?? requiredVersionFor(stageId),
    ))
      return null;
    final tree = treeOf(stageId);
    return tree == null || tree.stages.isEmpty ? null : tree;
  }

  /// 맞힌 비율을 0~100점 점수로 바꾼다.
  static int score100(int correct, int total) {
    if (total <= 0) return 0;
    return ((correct * 100) / total).round();
  }

  static Future<void> notifyIfAssigned(
    WidgetRef ref, {
    required String treeId,
    required int correct,
    required int total,
  }) async {
    try {
      await ref
          .read(assignmentRepositoryProvider)
          .checkOpenAssignmentsAndNotify(
            stageId: stageIdOf(treeId),
            subject: 'math',
            score: score100(correct, total),
          );
    } catch (_) {}
  }
}
