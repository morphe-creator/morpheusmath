/// 중과 (18) 수권과 해수의 순환 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g3u18_sources.g.dart (content/g3u18_*.md 에서 생성). 진입 O/X: g3u18_prereq.g.dart. 그림: g3u18_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u18_figures.dart';
import 'g3u18_prereq.g.dart';
import 'g3u18_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u18_salt', topic: '홍해는 짜고 발트해는 싱거운 까닭은?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u18Plan(kG3u18BranchSalt)));
  midSciRegisterBranch(MidSciBranch(id: 'u18_wind', topic: '바람이 세면 혼합층은 어떻게 달라질까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u18Plan(kG3u18BranchWind)));
  midSciRegisterBranch(MidSciBranch(id: 'u18_cur', topic: '난류와 한류는 무엇으로 구분할까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u18Plan(kG3u18BranchCur)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g3u18Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG3u18Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g3u18Plan(kG3u18Lesson1);
ElemLessonPlan _lesson2() => g3u18Plan(kG3u18Lesson2);
ElemLessonPlan _lesson3() => g3u18Plan(kG3u18Lesson3);
ElemLessonPlan _lesson4() => g3u18Plan(kG3u18Lesson4);
ElemLessonPlan _wrap() => g3u18Plan(kG3u18Wrap);

final g3u18MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG3u18Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u18Prereq,
    route: '수권의 물 분포 → 해수의 염분 → 해수의 연직 수온 분포 → 해류와 해수의 순환',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '수권의 분포와 물 자원', sub: '개념 · 갈림 · 빠른 확인', hint: '해수 · 빙하 · 지하수', icon: Icons.water_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.problem, session: '1차시', label: '문제', title: '수권의 물 분포와 물 자원', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 해수 · 빙하 · 지하수', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '해수의 염분', sub: '개념 · 갈림 · 빠른 확인', hint: '염분 · 염분비 일정 법칙', icon: Icons.grain_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '염분과 염분비 일정 법칙', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · 염화 나트륨 : 나머지 = 4 : 1', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '해수의 연직 수온 분포', sub: '개념 · 갈림 · 빠른 확인', hint: '혼합층 · 수온 약층 · 심해층', icon: Icons.thermostat_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '해수의 연직 수온 분포', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 혼합층 · 수온 약층 · 심해층', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '해류와 해수의 순환', sub: '개념 · 갈림 · 빠른 확인', hint: '난류 · 한류 · 순환', icon: Icons.waves_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '바람과 혼합층 실험실', sub: '조작 놀이 + 맛보기', hint: '바람 세기에 따라 혼합층 두께 보기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '바다의 물을 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g3u18Branches].
const g3u18Sources = {
  'lesson1': kG3u18Lesson1,
  'lesson2': kG3u18Lesson2,
  'lesson3': kG3u18Lesson3,
  'lesson4': kG3u18Lesson4,
  'wrap': kG3u18Wrap,
};

const g3u18Branches = {
  'u18_salt': kG3u18BranchSalt,
  'u18_wind': kG3u18BranchWind,
  'u18_cur': kG3u18BranchCur,
};
