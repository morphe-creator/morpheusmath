/// 중등 사회 — 수학학습소 흐름으로 다시 쓴 단원의 노드 목록(데이터만).
///
/// 노드 종류
/// - [MidSocMathKind.concept]: 수학 개념 틀([ElemStepConceptView]) 그대로 — 핵심 먼저 → 곳별 호롱이 설명 · 예상 → 확인 → 호롱이 예제 풀이.
/// - [MidSocMathKind.problem]: 수학 「두 번 풀이」([ElemTwoPassView]) → 같은 문제 직접 풀기(개념 틀).
/// - [MidSocMathKind.wrap]: 최종정리(연관관계) — 개념 틀 그대로.
///
/// 연습 1~4 · 마무리 인터랙션은 기존 단원 데이터 그대로 쓴다. 예전 「개념 5단계」 대화는 「빠른 복습」 칸으로 남긴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import 'mid_soc_quiz.dart';

import '../units/ms101_math/ms101_math.dart' show ms101MathStyle;
import '../units/ms102_math/ms102_math.dart' show ms102MathStyle;
import '../units/ms103_math/ms103_math.dart' show ms103MathStyle;
import '../units/ms105_math/ms105_math.dart' show ms105MathStyle;
import '../units/ms107_math/ms107_math.dart' show ms107MathStyle;
import '../units/ms109_math/ms109_math.dart' show ms109MathStyle;
import '../units/ms203_math/ms203_math.dart' show ms203MathStyle;
import '../units/ms204_math/ms204_math.dart' show ms204MathStyle;
import '../units/ms104_math/ms104_math.dart' show ms104MathStyle;
import '../units/ms108_math/ms108_math.dart' show ms108MathStyle;
import '../units/ms205_math/ms205_math.dart' show ms205MathStyle;
import '../units/ms207_math/ms207_math.dart' show ms207MathStyle;
import '../units/ms209_math/ms209_math.dart' show ms209MathStyle;
import '../units/ms208_math/ms208_math.dart' show ms208MathStyle;
import '../units/ms210_math/ms210_math.dart' show ms210MathStyle;
import '../units/ms106_math/ms106_math.dart' show ms106MathStyle;
import '../units/ms110_math/ms110_math.dart' show ms110MathStyle;
import '../units/ms201_math/ms201_math.dart' show ms201MathStyle;
import '../units/ms202_math/ms202_math.dart' show ms202MathStyle;
import '../units/ms206_math/ms206_math.dart' show ms206MathStyle;

/// quiz = 단원 마무리 문제(문제 DB, 10 · 15 · 20문항, wrap 앞), practice = 개념별 연습(작은 칸, O/X · 5지선다 5~6문항).
enum MidSocMathKind { concept, problem, wrap, quiz, practice }

/// 과목(사회① · 사회②)마다 한 색. 수학 흐름 단원의 단원 지도 · 노드 · 인과 장치 둘레 색으로 쓴다
/// (단원마다 다른 색 대신 과목으로만 구분 — 2026-12-05 장휘님 말씀).
int midSocCourseAccent(int course) => course == 1 ? 0xFF2E6B4F : 0xFF2F5D8A;

/// 어려운 문제의 두 번 풀이 + 직접 풀기.
class MidSocTwoPassSpec {
  const MidSocTwoPassSpec({required this.problem, required this.guide, required this.solve});

  final ElemProblem problem;
  final ElemTwoPass guide;

  /// 안내가 끝난 뒤 같은 문제를 직접 푸는 쪽(개념 틀의 물음 · 보기 · 힌트 · 풀이).
  final ElemLessonPlan Function() solve;
}

class MidSocMathNode {
  const MidSocMathNode({
    required this.kind,
    required this.session,
    required this.label,
    required this.title,
    required this.sub,
    required this.icon,
    this.lesson,
    this.twoPass,
    this.bank,
    this.concept,
  }) : assert(kind == MidSocMathKind.problem
            ? twoPass != null
            : (kind == MidSocMathKind.quiz || kind == MidSocMathKind.practice ? bank != null : lesson != null));

  final MidSocMathKind kind;

  /// 차시 이름(예: 「1차시」).
  final String session;

  /// 노드 이름(짧게, 예: 「개념 ①」 「문제 ①」).
  final String label;
  final String title;

  /// 노드 아래 작은 띠.
  final String sub;
  final IconData icon;

  /// concept · wrap: 원고를 읽어 만든 개념 계획.
  final ElemLessonPlan Function()? lesson;

  /// problem: 두 번 풀이 + 직접 풀기.
  final MidSocTwoPassSpec? twoPass;

  /// quiz · practice: 단원 문제 DB.
  final MidSocQuizBank Function()? bank;

  /// practice: 개념(차시) 태그.
  final String? concept;

  bool get isSmall => kind == MidSocMathKind.practice;

  /// 진도 저장용 고유 id(2026-12-05 midsoc_progress_v2). 노드를 끼우거나 순서를 바꿔도 그대로다.
  /// quiz → `quiz` · practice → `practice_<개념 태그>` · 나머지 → `<종류>_<label>`(예: `concept_개념 ①`). 단원 안에서 겹치지 않아야 한다(시험).
  String get id => switch (kind) {
        MidSocMathKind.quiz => 'quiz',
        MidSocMathKind.practice => 'practice_$concept',
        _ => '${kind.name}_$label',
      };

  /// 개념 칸(`:concept`)을 끝내려면 마쳐야 하는 노드인지. 개념별 연습 · 단원 마무리는 고를 수 있는 덤이라 넣지 않는다
  /// (예전에 7노드를 다 마쳐 개념 칸을 받은 학생과 기준이 같게).
  bool get requiredForConcept => kind != MidSocMathKind.practice && kind != MidSocMathKind.quiz;
}

/// 단원 노드 목록에 마무리 · 개념별 연습을 끼운다(공용 규칙).
/// - 마무리: wrap 바로 앞.
/// - 개념별 연습: [practiceAfter] 의 개념 노드 label → 개념 태그. 그 개념 노드 바로 뒤(두 번 풀이 문제는 원래 자리 그대로).
List<MidSocMathNode> midSocWithQuiz(List<MidSocMathNode> nodes, MidSocQuizBank Function() bank, {Map<String, String> practiceAfter = const {}}) {
  final out = <MidSocMathNode>[];
  for (final n in nodes) {
    if (n.kind == MidSocMathKind.wrap) {
      out.add(MidSocMathNode(
          kind: MidSocMathKind.quiz, session: '마무리', label: '단원 마무리 문제', title: '5지선다 · <보기> · 주관식', sub: '10 · 15 · 20문항 골라 풀기', icon: Icons.quiz_rounded, bank: bank));
    }
    out.add(n);
    final c = n.kind == MidSocMathKind.concept ? practiceAfter[n.label] : null;
    if (c != null) {
      out.add(MidSocMathNode(
          kind: MidSocMathKind.practice, session: n.session, label: '${n.label} 연습', title: 'O/X · 5지선다', sub: '이 개념만 5~6문항', icon: Icons.edit_note_rounded, bank: bank, concept: c));
    }
  }
  return out;
}

class MidSocMathStyle {
  const MidSocMathStyle({required this.unitId, required this.course, required this.nodes, required this.route, this.prereq});

  final String unitId;
  final int course;
  final List<MidSocMathNode> nodes;

  /// 단원 지도 띠 글.
  final String route;

  /// (선택) 들어가기 연관 개념 O/X(앞 단원 · 앞 학년, 10개 이하). 단원 지도 맨 위 「들어가기」 칸으로 연다(진도에는 세지 않음).
  final ElemLessonPlan Function()? prereq;

  int get accent => midSocCourseAccent(course);
}

/// 수학 흐름으로 바꾼 단원(지금: 중사1-01 · 중사1-02 · 중사1-03 · 중사1-05 · 중사1-06 · 중사1-10 · 중사2-01 · 중사2-02 · 중사2-06, 없으면 null → 예전 「개념 5단계」 그대로).
MidSocMathStyle? midSocMathStyleFor(String unitId) => switch (unitId) {
      'ms1-01' => ms101MathStyle,
      'ms1-02' => ms102MathStyle,
      'ms1-03' => ms103MathStyle,
      'ms1-05' => ms105MathStyle,
      'ms2-06' => ms206MathStyle,
      'ms1-06' => ms106MathStyle,
      'ms1-07' => ms107MathStyle,
      'ms1-09' => ms109MathStyle,
      'ms2-03' => ms203MathStyle,
      'ms2-04' => ms204MathStyle,
      'ms1-04' => ms104MathStyle,
      'ms2-08' => ms208MathStyle,
      'ms2-05' => ms205MathStyle,
      'ms1-08' => ms108MathStyle,
      'ms2-09' => ms209MathStyle,
      'ms2-07' => ms207MathStyle,
      'ms2-10' => ms210MathStyle,
      'ms1-10' => ms110MathStyle,
      'ms2-01' => ms201MathStyle,
      'ms2-02' => ms202MathStyle,
      _ => null,
    };
