/// 중2 (15) 별과 우주 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g2u15_sources.g.dart (content/g2u15_*.md 에서 생성). 진입 O/X: g2u15_prereq.g.dart. 그림: g2u15_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g2u15_figures.dart';
import 'g2u15_prereq.g.dart';
import 'g2u15_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u15_pc', topic: '광년과 파섹은 어떻게 다를까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u15Plan(kG2u15BranchPc)));
  midSciRegisterBranch(MidSciBranch(id: 'u15_mag', topic: '등급은 왜 작을수록 밝을까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u15Plan(kG2u15BranchMag)));
  midSciRegisterBranch(MidSciBranch(id: 'u15_center', topic: '우주가 팽창하면 우주의 중심은 어디일까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g2u15Plan(kG2u15BranchCenter)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g2u15Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG2u15Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g2u15Plan(kG2u15Lesson1);
ElemLessonPlan _lesson2() => g2u15Plan(kG2u15Lesson2);
ElemLessonPlan _lesson3() => g2u15Plan(kG2u15Lesson3);
ElemLessonPlan _lesson4() => g2u15Plan(kG2u15Lesson4);
ElemLessonPlan _wrap() => g2u15Plan(kG2u15Wrap);

final g2u15MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG2u15Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g2u15Prereq,
    route: '별까지의 거리 → 별의 밝기와 색 → 우리은하와 성운 · 성단 → 팽창하는 우주',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '별까지의 거리', sub: '개념 · 갈림 · 빠른 확인', hint: '연주 시차 · 파섹 · 광년', icon: Icons.star_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '연주 시차와 별까지의 거리', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 거리 = 1 ÷ 시차', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '별의 밝기와 색', sub: '개념 · 갈림 · 빠른 확인', hint: '거리와 밝기 · 등급 · 표면 온도', icon: Icons.brightness_6_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '거리에 따른 별의 밝기', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 밝기의 변화', icon: Icons.bar_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '우리은하와 성운 · 성단', sub: '개념 · 갈림 · 빠른 확인', hint: '은하 · 성운 · 성단', icon: Icons.blur_on_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '팽창하는 우주', sub: '개념 · 갈림 · 빠른 확인', hint: '외부 은하 · 허블 법칙', icon: Icons.open_in_full_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '은하의 거리와 멀어지는 속력', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 허블 법칙', icon: Icons.show_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '연주 시차 실험실', sub: '조작 놀이 + 맛보기', hint: '시차를 바꿔 별까지의 거리 구하기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '별에서 우주까지 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g2u15Branches].
const g2u15Sources = {
  'lesson1': kG2u15Lesson1,
  'lesson2': kG2u15Lesson2,
  'lesson3': kG2u15Lesson3,
  'lesson4': kG2u15Lesson4,
  'wrap': kG2u15Wrap,
};

const g2u15Branches = {
  'u15_pc': kG2u15BranchPc,
  'u15_mag': kG2u15BranchMag,
  'u15_center': kG2u15BranchCenter,
};
