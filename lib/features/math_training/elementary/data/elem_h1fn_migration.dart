/// 고1 「함수」 개편(예전 소단원 04 · 05 · 06 → 새 07 ~ 15)에 맞춰 학생의 예전 진도를 새 소단원으로 옮긴다.
///
/// 예전 id는 그대로 두고(지우지 않는다) 새 id에 기록을 **복사**만 하므로 잃는 진도가 없고, 되돌려도 안전하다.
/// - 단계 기록 `elem_course_v1:stage:<트리>/<단계>`: 예전 단계가 이어받던 새 단계로 복사(새 기록이 이미 있으면 그대로 둔다)
/// - 개념 본 기록 `elem_course_v1:seen:<트리>`, 연산 연습 최고 기록 `elem_course_v1:drill:<트리>`도 같은 대응으로 복사
/// - 학습소 입구의 「이어서 하기」 위치(`elem_ui_v1:last_lab_high`)가 예전 트리면 새 첫 트리로 바꾼다
/// 한 번 끝내면 `elem_course_v1:migrated:h1fn_graph_v1`을 켜서 다시 하지 않는다(여러 번 불러도 결과가 같다).
library;

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class ElemH1FnMigration {
  const ElemH1FnMigration._();

  /// 끝냈다는 표시 키.
  static const String doneKey = 'elem_course_v1:migrated:h1fn_graph_v1';

  static const String _stage = 'elem_course_v1:stage:';
  static const String _seen = 'elem_course_v1:seen:';
  static const String _drill = 'elem_course_v1:drill:';
  static const String _lastLabHigh = 'elem_ui_v1:last_lab_high';

  /// 예전 트리 → 새 트리(개념 본 기록 · 연습 최고 기록 · 최근 위치에 쓴다).
  static const Map<String, List<String>> trees = {
    '고1-함수-04': ['고1-함수-07', '고1-함수-08', '고1-함수-09'],
    '고1-함수-05': ['고1-함수-10', '고1-함수-11'],
    '고1-함수-06': ['고1-함수-12', '고1-함수-13', '고1-함수-14', '고1-함수-15'],
  };

  /// 예전 단계 → 새 단계(트리 id 뒤 `/단계`까지).
  /// 04: 개념 이해는 유리식 · 기본형 · 평행이동 셋 모두, 유리식 계산은 07, 그래프 읽기 · 평행이동은 08 · 09.
  /// 05: 일반형 · 정의역 · 역함수 · 직선 모두 10 · 11이 나눠 이어받는다.
  /// 06: 무리식 계산은 12, 그래프 · 역함수 · 교점은 13 ~ 15.
  static const Map<String, List<String>> stages = {
    '고1-함수-04/check': ['고1-함수-07/check', '고1-함수-08/check', '고1-함수-09/check'],
    '고1-함수-04/compute': ['고1-함수-07/compute', '고1-함수-07/compute2'],
    '고1-함수-04/compute2': ['고1-함수-08/compute', '고1-함수-08/compute2', '고1-함수-09/compute', '고1-함수-09/compute2'],
    '고1-함수-05/check': ['고1-함수-10/check', '고1-함수-11/check'],
    '고1-함수-05/compute': ['고1-함수-10/compute', '고1-함수-11/compute'],
    '고1-함수-05/compute2': ['고1-함수-10/compute2', '고1-함수-11/compute2'],
    '고1-함수-06/check': ['고1-함수-12/check', '고1-함수-13/check', '고1-함수-14/check', '고1-함수-15/check'],
    '고1-함수-06/compute': ['고1-함수-12/compute', '고1-함수-12/compute2'],
    '고1-함수-06/compute2': [
      '고1-함수-13/compute', '고1-함수-13/compute2',
      '고1-함수-14/compute', '고1-함수-14/compute2',
      '고1-함수-15/compute', '고1-함수-15/compute2',
    ],
  };

  /// 아직 안 했으면 옮긴다. 옮긴 기록 수를 돌려준다(이미 했으면 0). 동기로 읽고, 쓰기는 기다리지 않는다.
  static int run(SharedPreferences prefs) {
    if (prefs.getBool(doneKey) == true) return 0;
    var moved = 0;
    for (final e in stages.entries) {
      final raw = prefs.getString('$_stage${e.key}');
      if (raw == null) continue;
      for (final to in e.value) {
        if (prefs.getString('$_stage$to') != null) continue;
        unawaited(prefs.setString('$_stage$to', raw));
        moved++;
      }
    }
    for (final e in trees.entries) {
      final seen = prefs.getBool('$_seen${e.key}');
      if (seen != null) {
        for (final to in e.value) {
          if (prefs.getBool('$_seen$to') != null) continue;
          unawaited(prefs.setBool('$_seen$to', seen));
          moved++;
        }
      }
      final drill = prefs.getString('$_drill${e.key}');
      if (drill != null) {
        for (final to in e.value) {
          if (prefs.getString('$_drill$to') != null) continue;
          unawaited(prefs.setString('$_drill$to', drill));
          moved++;
        }
      }
    }
    final recent = prefs.getString(_lastLabHigh);
    if (recent != null) {
      final p = recent.split('|');
      if (p.length > 2 && trees.containsKey(p[2])) {
        p[2] = trees[p[2]]!.first;
        unawaited(prefs.setString(_lastLabHigh, p.join('|')));
        moved++;
      }
    }
    unawaited(prefs.setBool(doneKey, true));
    return moved;
  }
}
