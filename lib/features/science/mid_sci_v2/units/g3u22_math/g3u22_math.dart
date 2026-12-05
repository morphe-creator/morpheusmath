/// 중과 (22) 재해·재난과 안전 — 수학학습소 개념 흐름(rest, 2026-12-05). 문제 노드는 아직 기존 Step(새 자료 문제 노드는 공용 생성기 뒤에).
///
/// 원고: g3u22_sources.g.dart (content/g3u22_*.md 에서 생성). 진입 O/X: g3u22_prereq.g.dart. 그림: g3u22_figures.dart.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

import '../../template/branch.dart';
import '../../template/math_style.dart';
import 'g3u22_figures.dart';
import 'g3u22_prereq.g.dart';
import 'g3u22_sources.g.dart';

final _cache = <String, ElemLessonPlan>{};
bool _branchesDone = false;

/// 「알아요 / 잘 모르겠어요」 · 「궁금해요 / 넘어갈게요」 갈림(원고 `그림: ext:msci_branch:<id>`).
void _registerBranches() {
  if (_branchesDone) return;
  _branchesDone = true;
  registerMidSciBranches();
  midSciRegisterBranch(MidSciBranch(id: 'u22_tsu', topic: '쓰나미는 왜 해안에서 더 높아질까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u22Plan(kG3u22BranchTsu)));
  midSciRegisterBranch(MidSciBranch(id: 'u22_typ', topic: '태풍은 왜 바다 위에서 힘이 셀까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u22Plan(kG3u22BranchTyp)));
  midSciRegisterBranch(MidSciBranch(id: 'u22_elev', topic: '지진이 나면 왜 승강기를 타면 안 될까?', ask: '더 알아볼까요?', knowLabel: '넘어갈게요', unsureLabel: '궁금해요', learnedLabel: '알아봤어요', backLabel: '원래 흐름으로', enterFirst: true, plan: () => g3u22Plan(kG3u22BranchElev)));
}

/// 원고 하나를 읽어 개념 계획으로(그림 · 갈림 등록 뒤에 읽는다).
ElemLessonPlan g3u22Plan(String raw) => _cache.putIfAbsent(raw, () {
      registerMidSciG3u22Figures();
      _registerBranches();
      return ElemConceptMarkdown.parseDocument(raw).single.plan!;
    });

ElemLessonPlan _lesson1() => g3u22Plan(kG3u22Lesson1);
ElemLessonPlan _lesson2() => g3u22Plan(kG3u22Lesson2);
ElemLessonPlan _lesson3() => g3u22Plan(kG3u22Lesson3);
ElemLessonPlan _lesson4() => g3u22Plan(kG3u22Lesson4);
ElemLessonPlan _wrap() => g3u22Plan(kG3u22Wrap);

final g3u22MathStyle = _build();

MathStyleSpec _build() {
  registerMidSciG3u22Figures();
  return MathStyleSpec(
    wideChoices: true,
    prereq: g3u22Prereq,
    route: '재해 · 재난의 종류 → 지진과 지진파 → 태풍과 집중 호우 → 쓰나미와 안전 대처',
    nodes: [
      MathNode(kind: MathNodeKind.concept, session: '1차시', label: '개념', title: '재해 · 재난의 종류와 특징', sub: '개념 · 갈림 · 빠른 확인', hint: '자연 재난 · 사회 재난', icon: Icons.warning_amber_rounded, lesson: _lesson1),
      MathNode(kind: MathNodeKind.concept, session: '2차시', label: '개념', title: '지진과 지진파', sub: '개념 · 갈림 · 빠른 확인', hint: '진원 · 진앙 · P파 · S파', icon: Icons.vibration_rounded, lesson: _lesson2),
      MathNode(kind: MathNodeKind.problem, session: '2차시', label: '문제', title: '지진파 도착 시간과 진앙 거리', sub: '자료 소통 → 변형 풀이', hint: '표 자료 · PS시 × 6 = 진앙 거리', icon: Icons.table_chart_rounded, step: 0),
      MathNode(kind: MathNodeKind.concept, session: '3차시', label: '개념', title: '태풍과 집중 호우', sub: '개념 · 갈림 · 빠른 확인', hint: '태풍 · 홍수 · 수위', icon: Icons.thunderstorm_rounded, lesson: _lesson3),
      MathNode(kind: MathNodeKind.problem, session: '3차시', label: '문제', title: '집중 호우 때 하천 수위', sub: '자료 소통 → 변형 풀이', hint: '선그래프 · 수위의 상승', icon: Icons.show_chart_rounded, step: 1),
      MathNode(kind: MathNodeKind.concept, session: '4차시', label: '개념', title: '쓰나미와 안전한 대처', sub: '개념 · 갈림 · 빠른 확인', hint: '쓰나미 속력 · 대피', icon: Icons.tsunami_rounded, lesson: _lesson4),
      MathNode(kind: MathNodeKind.problem, session: '4차시', label: '문제', title: '수심과 쓰나미 속력', sub: '자료 소통 → 변형 풀이', hint: '막대그래프 · 수심이 깊을수록 빠름', icon: Icons.bar_chart_rounded, step: 2),
      MathNode(kind: MathNodeKind.play, session: '실험', label: '실험 · 심화', title: '지진파 실험실', sub: '조작 놀이 + 맛보기', hint: 'PS시로 진앙 거리 구하기', icon: Icons.sports_esports_rounded),
      MathNode(kind: MathNodeKind.wrap, session: '정리', label: '최종정리', title: '재해와 안전을 한 흐름으로', sub: '연관관계 · 첫 질문에 답하기', hint: '연관 지도 · 탐구 설계 · 첫 질문', icon: Icons.hub_rounded, lesson: _wrap),
    ],
  );
}

/// 원고 전체(테스트 · 미리보기 용). 갈림 원고는 [g3u22Branches].
const g3u22Sources = {
  'lesson1': kG3u22Lesson1,
  'lesson2': kG3u22Lesson2,
  'lesson3': kG3u22Lesson3,
  'lesson4': kG3u22Lesson4,
  'wrap': kG3u22Wrap,
};

const g3u22Branches = {
  'u22_tsu': kG3u22BranchTsu,
  'u22_typ': kG3u22BranchTyp,
  'u22_elev': kG3u22BranchElev,
};
