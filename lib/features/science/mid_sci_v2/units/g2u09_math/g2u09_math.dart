/// 중2 (9) 지권의 변화 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g2u09_sources.g.dart (content/g2u09_*.md 에서 생성). 진입 O/X: g2u09_prereq.g.dart. 그림: g2u09_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u09_figures.dart';
import 'g2u09_prereq.g.dart';
import 'g2u09_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u9_core', topic: '내핵은 가장 뜨거운데 왜 고체일까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u09Plan(kG2u09BranchCore)));
  midSciRegisterBranch(MidSciBranch(id: 'u9_rock', topic: '같은 마그마인데 현무암과 화강암은 왜 다를까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u09Plan(kG2u09BranchRock)));
  midSciRegisterBranch(MidSciBranch(id: 'u9_atlantic', topic: '1년에 3 cm씩이면 바다가 얼마나 넓어질까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u09Plan(kG2u09BranchAtlantic)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g2u09Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u09Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g2u09Plan(kG2u09Lesson1);
ElemLessonPlan _lesson2() => g2u09Plan(kG2u09Lesson2);
ElemLessonPlan _lesson3() => g2u09Plan(kG2u09Lesson3);
ElemLessonPlan _lesson4() => g2u09Plan(kG2u09Lesson4);
ElemLessonPlan _wrap() => g2u09Plan(kG2u09Wrap);

final g2u09MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG2u09Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g2u09Prereq,
    route: '지권의 구조 → 광물과 암석 → 대륙 이동과 판 → 판의 경계와 지진 · 화산',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '지권의 구조', sub: '개념 · 갈림 · 빠른 확인', hint: '지각 · 맨틀 · 외핵 · 내핵', icon: Icons.layers_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '지권의 깊이 표 → 지구 모형 만들기', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 축척 계산', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '광물과 암석', sub: '개념 · 갈림 · 빠른 확인', hint: '광물 구별 · 3가지 암석 · 암석의 순환', icon: Icons.terrain_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '대륙 이동과 판', sub: '개념 · 갈림 · 빠른 확인', hint: '판게아 · 대륙 이동 증거 · 판의 이동 속도', icon: Icons.public_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '대륙이 벌어지는 속도 그래프', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 1년에 벌어지는 거리', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '판의 경계와 지진 · 화산', sub: '개념 · 갈림 · 빠른 확인', hint: '판의 세 가지 경계 · 지진대와 화산대', icon: Icons.landscape_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '판의 경계와 지진 분포 막대그래프', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 비율(%)', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '지구 모형 만들기 실험실', sub: '조작 놀이 + 맛보기', hint: '축척을 바꿔 층의 크기 구하기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '움직이는 땅을 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g2u09Branches].
const g2u09Sources = {
  'lesson1': kG2u09Lesson1,
  'lesson2': kG2u09Lesson2,
  'lesson3': kG2u09Lesson3,
  'lesson4': kG2u09Lesson4,
  'wrap': kG2u09Wrap,
};

const g2u09Branches = {
  'u9_core': kG2u09BranchCore,
  'u9_rock': kG2u09BranchRock,
  'u9_atlantic': kG2u09BranchAtlantic,
};
