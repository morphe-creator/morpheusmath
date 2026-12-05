/// 중2 (13) 동물과 에너지 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g2u13_sources.g.dart (content/g2u13_*.md 에서 생성). 진입 O/X: g2u13_prereq.g.dart. 그림: g2u13_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u13_figures.dart';
import 'g2u13_prereq.g.dart';
import 'g2u13_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u13_villi', topic: '소장 안쪽은 왜 주름투성이일까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u13Plan(kG2u13BranchVilli)));
  midSciRegisterBranch(MidSciBranch(id: 'u13_valve', topic: '혈액이 거꾸로 흐르지 않는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u13Plan(kG2u13BranchValve)));
  midSciRegisterBranch(MidSciBranch(id: 'u13_exercise', topic: '운동하면 심장이 빨리 뛰는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u13Plan(kG2u13BranchExercise)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g2u13Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u13Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g2u13Plan(kG2u13Lesson1);
ElemLessonPlan _lesson2() => g2u13Plan(kG2u13Lesson2);
ElemLessonPlan _lesson3() => g2u13Plan(kG2u13Lesson3);
ElemLessonPlan _lesson4() => g2u13Plan(kG2u13Lesson4);
ElemLessonPlan _wrap() => g2u13Plan(kG2u13Wrap);

final g2u13MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG2u13Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g2u13Prereq,
    route: '영양소와 소화 → 순환 → 호흡 → 배설 · 세포 호흡과 기관계',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '영양소와 소화', sub: '개념 · 갈림 · 빠른 확인', hint: '영양소 검출 · 소화 효소 · 융털 흡수', icon: Icons.restaurant_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '온도에 따른 녹말 분해', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 소화 효소', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '순환', sub: '개념 · 갈림 · 빠른 확인', hint: '심장 · 혈관 · 혈액 · 온몸 순환과 폐순환', icon: Icons.favorite_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '심장 박동과 혈액량', sub: '자료 소통 → 변형 풀이', hint: '표로 박동 수 × 1회 혈액량', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '호흡', sub: '개념 · 갈림 · 빠른 확인', hint: '호흡 기관 · 들숨과 날숨 · 폐포의 기체 교환', icon: Icons.air_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '들숨과 날숨의 기체', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 흡수한 산소', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '배설과 세포 호흡', sub: '개념 · 갈림 · 빠른 확인', hint: '콩팥 · 오줌 생성 · 세포 호흡 · 기관계', icon: Icons.hub_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '심장 박동 실험실', sub: '조작 놀이 + 맛보기', hint: '운동 전후 박동 수 바꿔 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '네 기관계를 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 실험 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g2u13Branches].
const g2u13Sources = {
  'lesson1': kG2u13Lesson1,
  'lesson2': kG2u13Lesson2,
  'lesson3': kG2u13Lesson3,
  'lesson4': kG2u13Lesson4,
  'wrap': kG2u13Wrap,
};

const g2u13Branches = {
  'u13_villi': kG2u13BranchVilli,
  'u13_valve': kG2u13BranchValve,
  'u13_exercise': kG2u13BranchExercise,
};
