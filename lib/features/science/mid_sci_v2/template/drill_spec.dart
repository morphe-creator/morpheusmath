/// 차시 문제 노드([MathNodeKind.drill]) 데이터: 자료마다 호롱이 읽기 → 유형별 O/X 연습 → 호롱이 예제 → 실전.
///
/// O/X 문장은 유형마다 「생성기」가 만든다. 수(매개변수)를 고른 뒤 참 · 거짓을 그 수로 계산하므로
/// 같은 유형을 되풀이해도 문장이 달라지고, 답과 풀이가 늘 맞는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

/// O/X 문장 하나. [explain] 은 답한 뒤 늘 보여 주는 짧은 풀이(왜 O인지 · 왜 X인지).
class DrillOx {
  const DrillOx(this.text, this.isTrue, this.explain, {this.figure});
  final String text;
  final bool isTrue;
  final String explain;

  /// 이 문장에서만 바꿔 보여 줄 그림(없으면 유형 그림).
  final ElemFigure? figure;
}

/// O/X 유형 하나(연속 정답은 유형마다 센다).
class DrillOxType {
  const DrillOxType({required this.id, required this.label, required this.example, required this.figure, required this.next});
  final String id;

  /// 유형 이름(예: 「층별 수지 빈칸 구하기」).
  final String label;

  /// 보고서 · 원고용 한 줄 예시.
  final String example;

  /// 왼쪽에 놓는 자료.
  final ElemFigure figure;

  /// 새 문장 하나(난수로 수와 참 · 거짓을 고른다).
  final DrillOx Function(Random r) next;
}

/// 자료 하나: 호롱이가 읽어 주는 한 쪽 + 그 자료로 연습하는 O/X 유형들.
class DrillData {
  const DrillData({required this.id, required this.title, required this.read, required this.types});
  final String id;
  final String title;
  final ElemLessonPlan Function() read;
  final List<DrillOxType> types;
}

/// 실전 한 덩어리: 개념 틀 문제 묶음 또는 두 번 풀이(어려운 문제).
sealed class DrillPart {
  const DrillPart(this.title);
  final String title;
}

class DrillPlanPart extends DrillPart {
  const DrillPlanPart(super.title, this.plan);
  final ElemLessonPlan plan;
}

class DrillTwoPassPart extends DrillPart {
  const DrillTwoPassPart(super.title, {required this.problem, required this.guide});
  final ElemProblem problem;
  final ElemTwoPass guide;
}

class MathDrillSpec {
  const MathDrillSpec({required this.data, required this.warmup, required this.practice, this.streakGoal = 5});
  final List<DrillData> data;

  /// 실전 1번: 호롱이 예제.
  final ElemLessonPlan Function() warmup;

  /// 실전(같은 은행에서 수를 바꿔 만든다).
  final List<DrillPart> Function(Random r) practice;

  /// 이만큼 연속으로 맞히면 「다음 유형으로 / 더 연습할게요」를 묻는다.
  final int streakGoal;
}

final _josa = RegExp(r'(\d)(이에요|예요|으로|로|이|가|은|는|을|를|과|와)(?=[\s.,!?()」]|$)');

/// 숫자 바로 뒤 조사를 읽는 소리에 맞춘다(예: 「25이 되면」 → 「25가 되면」, 「100로」 → 「100으로」, 「70예요」 → 「70이에요」).
/// 끝자리 0 · 1 · 3 · 6 · 7 · 8(영 · 일 · 삼 · 육 · 칠 · 팔, 십 · 백)은 받침이 있다.
String drillJosa(String s) => s.replaceAllMapped(_josa, (m) {
      final d = m[1]!, p = m[2]!;
      final b = '013678'.contains(d);
      final q = switch (p) {
        '이에요' || '예요' => b ? '이에요' : '예요',
        '으로' || '로' => b && d != '8' && d != '7' && d != '1' ? '으로' : '로',
        '이' || '가' => b ? '이' : '가',
        '은' || '는' => b ? '은' : '는',
        '을' || '를' => b ? '을' : '를',
        _ => b ? '과' : '와',
      };
      return '$d$q';
    });
