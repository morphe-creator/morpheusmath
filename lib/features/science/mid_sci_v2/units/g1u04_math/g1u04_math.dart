/// 중1 (4) 물질의 상태 변화 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g1u04_sources.g.dart (content/g1u04_*.md 에서 생성). 진입 O/X: g1u04_prereq.g.dart. 그림: g1u04_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u04_figures.dart';
import 'g1u04_prereq.g.dart';
import 'g1u04_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u4_warm', topic: '뜨거운 물에서 잉크가 더 빨리 퍼질까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u04Plan(kG1u04BranchWarm)));
  midSciRegisterBranch(MidSciBranch(id: 'u4_pipe', topic: '겨울에 수도관이 터지는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u04Plan(kG1u04BranchPipe)));
  midSciRegisterBranch(MidSciBranch(id: 'u4_flat', topic: '녹는 동안 온도가 멈추는 까닭', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u04Plan(kG1u04BranchFlat)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g1u04Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG1u04Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g1u04Plan(kG1u04Lesson1);
ElemLessonPlan _lesson2() => g1u04Plan(kG1u04Lesson2);
ElemLessonPlan _lesson3() => g1u04Plan(kG1u04Lesson3);
ElemLessonPlan _lesson4() => g1u04Plan(kG1u04Lesson4);
ElemLessonPlan _wrap() => g1u04Plan(kG1u04Wrap);

final g1u04MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG1u04Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g1u04Prereq,
    route: '입자의 운동 → 세 가지 상태 → 상태 변화와 입자 배열 → 상태 변화와 열에너지',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '입자의 운동', sub: '개념 · 갈림 · 빠른 확인', hint: '확산 · 증발 · 온도와 입자 운동', icon: Icons.blur_on_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '온도별 증발량', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 입자 운동', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '물질의 세 가지 상태', sub: '개념 · 갈림 · 빠른 확인', hint: '고체 · 액체 · 기체의 입자 배열', icon: Icons.category_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '상태 변화와 입자 배열', sub: '개념 · 갈림 · 빠른 확인', hint: '융해 · 응고 · 기화 · 액화 · 승화 · 질량과 부피', icon: Icons.autorenew_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '물이 얼 때 질량과 부피', sub: '자료 소통 → 변형 풀이', hint: '표 · 질량 보존', icon: Icons.table_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '상태 변화와 열에너지', sub: '개념 · 갈림 · 빠른 확인', hint: '가열 곡선 · 녹는점 · 열의 흡수와 방출', icon: Icons.thermostat_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '고체 가열 곡선 읽기', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 녹는점', icon: Icons.show_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '물의 상태 온도계', sub: '조작 놀이 + 맛보기', hint: '온도를 바꿔 상태 확인', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '입자로 보는 상태 변화', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 실험 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g1u04Branches].
const g1u04Sources = {
  'lesson1': kG1u04Lesson1,
  'lesson2': kG1u04Lesson2,
  'lesson3': kG1u04Lesson3,
  'lesson4': kG1u04Lesson4,
  'wrap': kG1u04Wrap,
};

const g1u04Branches = {
  'u4_warm': kG1u04BranchWarm,
  'u4_pipe': kG1u04BranchPipe,
  'u4_flat': kG1u04BranchFlat,
};
