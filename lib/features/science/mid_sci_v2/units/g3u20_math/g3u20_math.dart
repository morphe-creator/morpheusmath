/// 중과 (20) 자극과 반응 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g3u20_sources.g.dart (content/g3u20_*.md 에서 생성). 진입 O/X: g3u20_prereq.g.dart. 그림: g3u20_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u20_figures.dart';
import 'g3u20_prereq.g.dart';
import 'g3u20_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u20_reflex', topic: '뜨거운 것에 닿으면 왜 생각 전에 손이 움직일까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u20Plan(kG3u20BranchReflex)));
  midSciRegisterBranch(MidSciBranch(id: 'u20_horm', topic: '신경과 호르몬은 무엇이 다를까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u20Plan(kG3u20BranchHorm)));
  midSciRegisterBranch(MidSciBranch(id: 'u20_cold', topic: '추우면 왜 몸이 떨릴까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u20Plan(kG3u20BranchCold)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g3u20Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG3u20Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g3u20Plan(kG3u20Lesson1);
ElemLessonPlan _lesson2() => g3u20Plan(kG3u20Lesson2);
ElemLessonPlan _lesson3() => g3u20Plan(kG3u20Lesson3);
ElemLessonPlan _lesson4() => g3u20Plan(kG3u20Lesson4);
ElemLessonPlan _wrap() => g3u20Plan(kG3u20Wrap);

final g3u20MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG3u20Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u20Prereq,
    route: '감각 기관과 자극의 전달 → 신경계와 반응 → 호르몬 → 항상성',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '감각 기관과 자극의 전달', sub: '개념 · 갈림 · 빠른 확인', hint: '눈 · 귀 · 코 · 혀 · 피부', icon: Icons.visibility_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '피부 감각점의 분포', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 통점 · 압점 · 냉점 · 온점', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '신경계와 반응의 경로', sub: '개념 · 갈림 · 빠른 확인', hint: '뉴런 · 중추 신경계 · 반사', icon: Icons.account_tree_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '떨어지는 자 잡기 실험', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 반응 시간', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '호르몬', sub: '개념 · 갈림 · 빠른 확인', hint: '내분비샘 · 혈액 · 표적 기관', icon: Icons.bloodtype_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '항상성', sub: '개념 · 갈림 · 빠른 확인', hint: '혈당 조절 · 체온 조절', icon: Icons.device_thermostat_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '식사 후 혈당량 변화', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 인슐린', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '반응 속도 실험실', sub: '조작 놀이 + 맛보기', hint: '연습 전후의 반응 거리 비교하기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '자극과 반응을 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g3u20Branches].
const g3u20Sources = {
  'lesson1': kG3u20Lesson1,
  'lesson2': kG3u20Lesson2,
  'lesson3': kG3u20Lesson3,
  'lesson4': kG3u20Lesson4,
  'wrap': kG3u20Wrap,
};

const g3u20Branches = {
  'u20_reflex': kG3u20BranchReflex,
  'u20_horm': kG3u20BranchHorm,
  'u20_cold': kG3u20BranchCold,
};
