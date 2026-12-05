/// 중1 (2) 생물의 구성과 다양성 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g1u02_sources.g.dart (content/g1u02_*.md 에서 생성). 진입 O/X: g1u02_prereq.g.dart. 그림: g1u02_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u02_figures.dart';
import 'g1u02_prereq.g.dart';
import 'g1u02_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u2_onion', topic: '양파 표피 세포에는 왜 엽록체가 안 보일까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u02Plan(kG1u02BranchOnion)));
  midSciRegisterBranch(MidSciBranch(id: 'u2_ladybug', topic: '같은 무당벌레인데 무늬가 다른 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u02Plan(kG1u02BranchLadybug)));
  midSciRegisterBranch(MidSciBranch(id: 'u2_mule', topic: '노새는 왜 새끼를 낳지 못할까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u02Plan(kG1u02BranchMule)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g1u02Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG1u02Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g1u02Plan(kG1u02Lesson1);
ElemLessonPlan _lesson2() => g1u02Plan(kG1u02Lesson2);
ElemLessonPlan _lesson3() => g1u02Plan(kG1u02Lesson3);
ElemLessonPlan _lesson4() => g1u02Plan(kG1u02Lesson4);
ElemLessonPlan _wrap() => g1u02Plan(kG1u02Wrap);

final g1u02MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG1u02Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g1u02Prereq,
    route: '세포 → 생물의 구성 단계 → 생물다양성 → 생물의 분류와 보전',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '생물을 이루는 세포', sub: '개념 · 갈림 · 빠른 확인', hint: '세포의 구조 · 식물 세포와 동물 세포', icon: Icons.bubble_chart_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '현미경 배율과 보이는 세포 수', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 배율 계산', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '생물의 구성 단계', sub: '개념 · 갈림 · 빠른 확인', hint: '세포 → 조직 → 기관 → 개체', icon: Icons.account_tree_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '생물다양성', sub: '개념 · 갈림 · 빠른 확인', hint: '종 · 유전적 · 생태계 다양성', icon: Icons.forest_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '습지 복원 뒤 새의 종 수', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 변화량', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '습지 동물 개체 수와 비율', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 비율(%)', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '생물의 분류와 보전', sub: '개념 · 갈림 · 빠른 확인', hint: '종 · 분류 단계 · 5계 · 보전', icon: Icons.category_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '세포 구조 · 5계 분류 놀이', sub: '조작 놀이 + 맛보기', hint: '식물/동물 세포 · 5계 직접 해 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '세포에서 생물다양성까지', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 조사 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g1u02Branches].
const g1u02Sources = {
  'lesson1': kG1u02Lesson1,
  'lesson2': kG1u02Lesson2,
  'lesson3': kG1u02Lesson3,
  'lesson4': kG1u02Lesson4,
  'wrap': kG1u02Wrap,
};

const g1u02Branches = {
  'u2_onion': kG1u02BranchOnion,
  'u2_ladybug': kG1u02BranchLadybug,
  'u2_mule': kG1u02BranchMule,
};
