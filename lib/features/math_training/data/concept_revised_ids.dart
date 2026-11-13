import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 새로 개념 정리를 마친 단원 ID 집합.
///
/// 트리 맵 칸과 단원 팝업의 표식은 [showsFor]로 판단한다.
/// 집합에 없어도 레벨 정의의 `conceptRevised` 플래그가 켜져 있으면 보여 준다
/// (고등 함수·중등 기하·중등 확률 등 기존 표식).
abstract final class ConceptRevisedIds {
  /// 적분 26 신판 이식분(01~20-1 전체).
  static const Set<String> integralPorted = {
    'H-INT-01',
    'H-INT-02',
    'H-INT-03',
    'H-INT-04',
    'H-INT-05',
    'H-INT-06',
    'H-INT-07',
    'H-INT-08',
    'H-INT-09',
    'H-INT-10',
    'H-INT-11',
    'H-INT-12',
    'H-INT-13',
    'H-INT-14',
    'H-INT-14-1',
    'H-INT-15',
    'H-INT-15-1',
    'H-INT-16',
    'H-INT-17',
    'H-INT-17-1',
    'H-INT-18',
    'H-INT-18-1',
    'H-INT-19',
    'H-INT-19-1',
    'H-INT-20',
    'H-INT-20-1',
  };

  /// 미분 신판 이식 완료분(P1, Word 1~7에 해당하는 7개).
  static const Set<String> derivativePorted = {
    'H-DER-01',
    'H-DER-02',
    'H-DER-03',
    'H-DER-17',
    'H-DER-18',
    'H-DER-04',
    'H-DER-05',
  };

  /// 이미 개념 문체를 다듬어 표식을 켜 둔 고등 함수 단원.
  static const Set<String> functionRevised = {
    'H-FN-23',
    'H-FN-24',
    'H-FN-25',
    'H-FN-01',
    'H-FN-02',
    'H-FN-47',
    'H-FN-48',
    'H-FN-03',
    'H-FN-04',
    'H-FN-05',
    'H-FN-06',
    'H-FN-07',
    'H-FN-49',
    'H-FN-08',
    'H-FN-09',
    'H-FN-10',
    'H-FN-50',
    'H-FN-11',
    'H-FN-51',
  };

  static const Set<String> all = {
    ...integralPorted,
    ...derivativePorted,
    ...functionRevised,
  };

  static bool contains(String levelId) => all.contains(levelId);

  /// [levelId]가 집합에 있거나, 기존 [flag]가 켜져 있으면 표식을 보여 준다.
  static bool showsFor(String levelId, {bool flag = false}) =>
      contains(levelId) || flag;

  static bool showsForLevel(SkillLevelDefinition level) =>
      showsFor(level.id, flag: level.conceptRevised);
}
