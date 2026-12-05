/// 중2 (10) 빛과 파동 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g2u10_sources.g.dart (content/g2u10_*.md 에서 생성). 진입 O/X: g2u10_prereq.g.dart. 그림: g2u10_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u10_figures.dart';
import 'g2u10_prereq.g.dart';
import 'g2u10_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u10_diffuse', topic: '난반사도 반사 법칙을 지킬까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u10Plan(kG2u10BranchDiffuse)));
  midSciRegisterBranch(MidSciBranch(id: 'u10_bend', topic: '빛이 꺾이는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u10Plan(kG2u10BranchBend)));
  midSciRegisterBranch(MidSciBranch(id: 'u10_pixel', topic: '화면 속 노란색의 비밀', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u10Plan(kG2u10BranchPixel)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g2u10Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u10Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g2u10Plan(kG2u10Lesson1);
ElemLessonPlan _lesson2() => g2u10Plan(kG2u10Lesson2);
ElemLessonPlan _lesson3() => g2u10Plan(kG2u10Lesson3);
ElemLessonPlan _lesson4() => g2u10Plan(kG2u10Lesson4);
ElemLessonPlan _wrap() => g2u10Plan(kG2u10Wrap);

final g2u10MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG2u10Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g2u10Prereq,
    route: '물체를 보는 과정 · 반사 → 굴절 · 거울과 렌즈 → 색과 빛의 합성 → 파동과 소리',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '물체를 보는 과정과 빛의 반사', sub: '개념 · 갈림 · 빠른 확인', hint: '광원 · 반사 법칙 · 정반사와 난반사', icon: Icons.visibility_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '평면거울의 입사각과 반사각', sub: '자료 소통 → 변형 풀이', hint: '표로 반사 법칙 확인', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '빛의 굴절, 거울과 렌즈', sub: '개념 · 갈림 · 빠른 확인', hint: '굴절 · 평면거울의 상 · 볼록/오목', icon: Icons.lens_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '물체의 색과 빛의 합성', sub: '개념 · 갈림 · 빠른 확인', hint: '반사한 빛의 색 · 삼원색 · 화소', icon: Icons.palette_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '파동과 소리', sub: '개념 · 갈림 · 빠른 확인', hint: '매질 · 진폭 · 파장 · 진동수 · 소리의 특성', icon: Icons.graphic_eq_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '파동 그래프 읽기', sub: '자료 소통 → 변형 풀이', hint: '진폭과 진동수', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '매질에 따른 소리의 속력', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 거리 계산', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '거울 반사 실험실', sub: '조작 놀이 + 맛보기', hint: '입사각을 바꿔 반사각 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '빛과 소리를 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 실험 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g2u10Branches].
const g2u10Sources = {
  'lesson1': kG2u10Lesson1,
  'lesson2': kG2u10Lesson2,
  'lesson3': kG2u10Lesson3,
  'lesson4': kG2u10Lesson4,
  'wrap': kG2u10Wrap,
};

const g2u10Branches = {
  'u10_diffuse': kG2u10BranchDiffuse,
  'u10_bend': kG2u10BranchBend,
  'u10_pixel': kG2u10BranchPixel,
};
