/// 고2 「지수함수와 로그함수」 · 「삼각함수」 그래프 개편(예전 소단원 하나 → 새 소단원 다섯)에 맞춰 학생의 예전 진도를 새 소단원으로 옮긴다.
///
/// - 고2-지수로-04 「지수함수와 로그함수의 그래프」 → 06 지수 기본형 · 07 지수 평행이동 · 08 로그 기본형 · 09 로그 평행이동 · 10 최대 · 최소와 대소 비교
/// - 고2-삼각-03 「삼각함수의 그래프와 각의 변환」 → 06 y = sin x · 07 sin 상수 하나씩 · 08 y = cos x · 09 y = tan x · 10 각의 변환
///
/// 예전 id는 그대로 두고(지우지 않는다) 새 id에 기록을 **복사**만 하므로 잃는 진도가 없고, 되돌려도 안전하다.
/// - 단계 기록 `elem_course_v1:stage:<트리>/<단계>`: 같은 종류의 새 단계(개념 이해 → 개념 이해, 연산 → 연산)로 복사(새 기록이 이미 있으면 그대로 둔다)
/// - 개념 본 기록 `elem_course_v1:seen:<트리>`, 연산 연습 최고 기록 `elem_course_v1:drill:<트리>`도 같은 대응으로 복사
/// - 학습소 입구의 「이어서 하기」 위치(`elem_ui_v1:last_lab_high`)가 예전 트리면 새 첫 트리(06)로 바꾼다
/// 한 번 끝내면 `elem_course_v1:migrated:h2_explog_trig_graph_v1`을 켜서 다시 하지 않는다(여러 번 불러도 결과가 같다).
/// 고1 함수 개편의 이전([ElemH1FnMigration])과 키가 겹치지 않아 어느 쪽을 먼저 돌려도 결과가 같다.
library;

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class ElemH2GraphMigration {
  const ElemH2GraphMigration._();

  /// 끝냈다는 표시 키.
  static const String doneKey = 'elem_course_v1:migrated:h2_explog_trig_graph_v1';

  static const String _stage = 'elem_course_v1:stage:';
  static const String _seen = 'elem_course_v1:seen:';
  static const String _drill = 'elem_course_v1:drill:';
  static const String _lastLabHigh = 'elem_ui_v1:last_lab_high';

  static const List<String> _explogNew = ['고2-지수로-06', '고2-지수로-07', '고2-지수로-08', '고2-지수로-09', '고2-지수로-10'];
  static const List<String> _trigNew = ['고2-삼각-06', '고2-삼각-07', '고2-삼각-08', '고2-삼각-09', '고2-삼각-10'];

  /// 예전 트리 → 새 트리(개념 본 기록 · 연습 최고 기록 · 최근 위치에 쓴다. 최근 위치는 첫 트리).
  static const Map<String, List<String>> trees = {
    '고2-지수로-04': _explogNew,
    '고2-삼각-03': _trigNew,
  };

  /// 예전 단계 → 새 단계(트리 id 뒤 `/단계`까지). 예전 한 트리의 내용을 새 다섯 트리가 나눠 가지므로
  /// 개념 이해는 다섯 개념 이해로, 연산 1 · 2는 다섯 트리의 같은 연산 단계로 복사한다.
  static final Map<String, List<String>> stages = {
    for (final e in trees.entries)
      for (final s in const ['check', 'compute', 'compute2']) '${e.key}/$s': [for (final t in e.value) '$t/$s'],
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
