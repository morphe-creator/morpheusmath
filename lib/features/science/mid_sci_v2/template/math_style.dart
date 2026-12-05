/// 수학학습소 흐름으로 다시 쓴 단원의 노드 목록(데이터만).
///
/// 노드 종류
/// - [MathNodeKind.concept]: 수학 개념 틀([ElemStepConceptView]) 그대로 — 핵심 먼저 → 곳별 호롱이 설명 · 예상 → 확인 → 호롱이 예제 풀이.
/// - [MathNodeKind.problem]: (있으면) 수학 「두 번 풀이」([ElemTwoPassView]) → 같은 문제 직접 풀기 → 기존 Step 노드(자료 소통 → 변형 풀이).
/// - [MathNodeKind.play]: 기존 인터랙션 · 심화 노드.
/// - [MathNodeKind.wrap]: 최종정리(연관관계) — 개념 틀 그대로.
/// - [MathNodeKind.drill]: 차시 문제 — 자료 읽기 → 유형별 O/X(5번 연속 정답이면 넘길지 고름) → 호롱이 예제 → 실전([MathDrillSpec]).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import 'drill_spec.dart';
import 'spec.dart' show UnitSpec;

export 'drill_spec.dart';

enum MathNodeKind { concept, problem, play, wrap, drill }

/// 어려운 문제의 두 번 풀이 + 직접 풀기.
class MathTwoPassSpec {
  const MathTwoPassSpec({required this.problem, required this.guide, required this.solve});

  /// 안내에 쓰는 문제(그림 · 문장).
  final ElemProblem problem;
  final ElemTwoPass guide;

  /// 안내가 끝난 뒤 같은 문제를 직접 푸는 한 쪽(개념 틀의 물음 · 보기 · 힌트 · 풀이).
  final ElemLessonPlan Function() solve;
}

class MathNode {
  const MathNode({
    required this.kind,
    required this.session,
    required this.label,
    required this.title,
    required this.sub,
    required this.hint,
    required this.icon,
    this.lesson,
    this.step,
    this.twoPass,
    this.drill,
  });

  final MathNodeKind kind;

  /// 차시 이름(예: 「1차시 · 밀도」). 단원 지도 위 칩.
  final String session;

  /// 노드 이름(짧게, 예: 「개념」 「문제 ①」).
  final String label;
  final String title;

  /// 노드 아래 작은 띠(예: 「8쪽 · 직접 해 보기 3」).
  final String sub;
  final String hint;
  final IconData icon;

  /// concept · wrap: 원고를 읽어 만든 개념 계획.
  final ElemLessonPlan Function()? lesson;

  /// problem: 기존 Step 번호(0부터).
  final int? step;

  /// problem: (선택) 두 번 풀이.
  final MathTwoPassSpec? twoPass;

  /// [MathNodeKind.drill] 노드의 자료 · 유형 · 실전.
  final MathDrillSpec Function()? drill;
}

class MathStyleSpec {
  const MathStyleSpec({required this.nodes, required this.route, this.wideChoices = false, this.prereq});

  final List<MathNode> nodes;

  /// (선택) 단원 들어가기 전 연관 개념 O/X 확인([MathPrereq]). 없으면 단원은 예전처럼 바로 열린다.
  final MathPrereq? prereq;

  /// 문장형 보기(8자 넘는 보기)를 한 줄에 하나씩, 칸 너비로 크게 보인다(사회 수학 틀과 같은 방식).
  /// 기본은 꺼 둠: 켜 둔 단원만 바뀐다(2026-12-05, 중과 (21) 생식과 유전부터).
  final bool wideChoices;

  /// 단원 지도 띠 글(예: 「1차시 밀도 → 2차시 끓는점·용해도 → 실험·심화 → 최종정리」).
  final String route;
}

// ───────────────────────── 단원 들어가기 전 연관 개념 O/X 확인 ─────────────────────────
//
// 처음 단원 지도에서 첫 노드를 열 때 한 번만 묻는다(결과 저장). 그 뒤에는 단원 지도 띠의 「연관 개념 확인」 칩으로 다시 연다.
// 흐름: 호롱 소개 + O/X 문장 1~N개(단원에 필요한 만큼, 원칙 10개 이하 · 건너뛰기 가능) → 문장마다 한 줄 반응 → 60 % 이상(올림) 맞히면 「준비 완료!」 → 단원 시작.
// 덜 맞히면 틀린 개념만 묶어 3~5줄 복습 + 앞 단원 개념 전체 보기 단추(권하기만) + 「그냥 시작」.

/// 앞 단원 개념 하나(복습 묶음 단위).
class MathPrereqConcept {
  const MathPrereqConcept({required this.id, required this.unitLabel, required this.name, required this.review, this.linkLabel, this.linkUnit});

  /// 문장([MathPrereqItem.conceptId])과 잇는 이름(예: 'radiation').
  final String id;

  /// 앞 단원 이름표(예: '중1 「열」').
  final String unitLabel;

  /// 개념 이름(예: '복사').
  final String name;

  /// 틀렸을 때 호롱이 다시 설명하는 줄(1~2줄, 틀린 개념 것만 모아 3~5줄이 된다).
  final List<String> review;

  /// (선택) 앞 단원 개념 흐름 전체 보기 단추 글(예: '중1 「열」 개념정리 전체 보기')과 그 단원.
  final String? linkLabel;
  final UnitSpec Function()? linkUnit;
}

/// O/X 문장 하나.
class MathPrereqItem {
  const MathPrereqItem({required this.statement, required this.isTrue, required this.explain, required this.conceptId});

  /// 앞 단원 말로 쓴 문장.
  final String statement;

  /// O 이면 true.
  final bool isTrue;

  /// 답한 뒤 호롱 한 줄(왜 O/X 인지).
  final String explain;

  /// [MathPrereqConcept.id].
  final String conceptId;
}

class MathPrereq {
  const MathPrereq({required this.items, required this.concepts, this.intro});

  final List<MathPrereqItem> items;
  final List<MathPrereqConcept> concepts;

  /// (선택) 호롱 소개. 비우면 「이번 단원은 중1 「열」의 복사와 대류, …을 이어서 배워요. 먼저 O/X로 가볍게 확인해 볼까요?」
  final String? intro;

  MathPrereqConcept? concept(String id) {
    for (final c in concepts) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// 통과 기준: 60 % 이상(올림, 예: 3개 중 2개 · 5개 중 3개 · 4개 중 3개).
  int get passMark => (items.length * 6 + 9) ~/ 10;
  bool passed(int right) => right >= passMark;
}
