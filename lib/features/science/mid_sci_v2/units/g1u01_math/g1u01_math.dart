/// 중1 (1) 과학과 인류의 지속가능한 삶 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g1u01_sources.g.dart (content/g1u01_*.md 에서 생성). 진입 O/X: g1u01_prereq.g.dart. 그림: g1u01_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g1u01_figures.dart';
import 'g1u01_prereq.g.dart';
import 'g1u01_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u1_retry', topic: '결과가 가설과 다르면 실패일까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u01Plan(kG1u01BranchRetry)));
  midSciRegisterBranch(MidSciBranch(id: 'u1_mean', topic: '왜 세 번씩 재서 평균을 낼까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u01Plan(kG1u01BranchMean)));
  midSciRegisterBranch(MidSciBranch(id: 'u1_reduce', topic: '재활용보다 먼저 할 일이 있을까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g1u01Plan(kG1u01BranchReduce)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g1u01Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG1u01Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g1u01Plan(kG1u01Lesson1);
ElemLessonPlan _lesson2() => g1u01Plan(kG1u01Lesson2);
ElemLessonPlan _lesson3() => g1u01Plan(kG1u01Lesson3);
ElemLessonPlan _lesson4() => g1u01Plan(kG1u01Lesson4);
ElemLessonPlan _wrap() => g1u01Plan(kG1u01Wrap);

final g1u01MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG1u01Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g1u01Prereq,
    route: '과학적 탐구 과정 → 변인 통제와 반복 측정 → 과학 기술과 인류의 삶 → 지속가능한 삶',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '과학적 탐구 과정', sub: '개념 · 갈림 · 빠른 확인', hint: '문제 인식 · 가설 · 결론', icon: Icons.search_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '물 온도와 각설탕이 녹는 시간', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 규칙성 예측', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '변인 통제와 반복 측정', sub: '개념 · 갈림 · 빠른 확인', hint: '독립 · 종속 · 통제 변인 · 평균', icon: Icons.tune_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '콩나물 키 측정 표 → 평균 구하기', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 반복 측정', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '과학 기술과 인류의 삶', sub: '개념 · 갈림 · 빠른 확인', hint: '좋은 점과 문제점 함께 보기', icon: Icons.precision_manufacturing_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '지속가능한 삶', sub: '개념 · 갈림 · 빠른 확인', hint: '재생 에너지 · 자원 순환 · 실천', icon: Icons.recycling_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '플라스틱 컵 줄이기 막대그래프', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 감소율(%)', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '물의 양 실험실 · 변인 분류 놀이', sub: '조작 놀이 + 맛보기', hint: '변인 통제 직접 해 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '탐구로 여는 지속가능한 삶', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g1u01Branches].
const g1u01Sources = {
  'lesson1': kG1u01Lesson1,
  'lesson2': kG1u01Lesson2,
  'lesson3': kG1u01Lesson3,
  'lesson4': kG1u01Lesson4,
  'wrap': kG1u01Wrap,
};

const g1u01Branches = {
  'u1_retry': kG1u01BranchRetry,
  'u1_mean': kG1u01BranchMean,
  'u1_reduce': kG1u01BranchReduce,
};
